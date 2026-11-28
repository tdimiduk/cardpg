{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}

module Design.CitationTrace
  ( TraceOptions (..)
  , PlanOptions (..)
  , defaultTraceOptions
  , defaultPlanOptions
  , CitationUsage (..)
  , LineWindow (..)
  , Hop2Resolution (..)
  , HopResolution (..)
  , AuditBucket (..)
  , normalizeCiteId
  , scanCitationUsages
  , scanCitationIdsInRange
  , mergeWindows
  , mergeLineWindows
  , collectPrimaryWindows
  , planAuditBuckets
  , planDocumentBuckets
  , traceCitations
  , renderPlan
  , renderManifest
  , renderSlices
  ) where

import Control.Applicative ((<|>))
import Control.Monad (forM)
import Data.ByteString qualified as BS
import Data.Char (isAlphaNum, isAscii, toLower)
import Data.List (sort, sortOn)
import Data.Map.Strict (Map)
import Data.Map.Strict qualified as Map
import Data.Maybe (fromMaybe, mapMaybe, maybeToList)
import Data.Set (Set)
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as T
import Data.Text.Encoding qualified as TE
import Data.Text.Encoding.Error (lenientDecode)
import Design.Citations
  ( CitationFootnote (..)
  , ResolvedCitationSource (..)
  , isVetted
  , parseSidecarCitations
  , relativePathTo
  , resolveCitationSource
  , sidecarPathFor
  , splitSourceLines
  )
import System.Directory (doesFileExist)
import System.FilePath (takeExtension, takeFileName)

-- ---------------------------------------------------------------------------
-- Configuration & Data Types
-- ---------------------------------------------------------------------------

data TraceOptions = TraceOptions
  { repoRoot :: !FilePath
  , sourcesRoot :: !FilePath
  , padLines :: !Int
  }
  deriving stock (Show, Eq)

defaultTraceOptions :: FilePath -> FilePath -> TraceOptions
defaultTraceOptions root srcs =
  TraceOptions
    { repoRoot = root
    , sourcesRoot = srcs
    , padLines = 40
    }

data PlanOptions = PlanOptions
  { maxBucket :: !Int
  , excludeVetted :: !Bool
  , excludeGaps :: !Bool
  }
  deriving stock (Show, Eq)

defaultPlanOptions :: PlanOptions
defaultPlanOptions =
  PlanOptions
    { maxBucket = 4
    , excludeVetted = False
    , excludeGaps = False
    }

data CitationUsage = CitationUsage
  { citeId :: !Text
  , citingLines :: ![Int]
  , sectionHeading :: !(Maybe Text)
  , coCitedIds :: ![Text]
  }
  deriving stock (Show, Eq)

data LineWindow = LineWindow
  { filePath :: !FilePath
  , relPath :: !FilePath
  , startLine :: !Int
  , endLine :: !Int
  , totalLines :: !Int
  , citeIds :: ![Text]
  }
  deriving stock (Show, Eq)

data Hop2Resolution = Hop2Resolution
  { subCiteId :: !Text
  , subFootnote :: !(Maybe CitationFootnote)
  , resolved :: !(Maybe ResolvedCitationSource)
  , paddedWindow :: !(Maybe LineWindow)
  , warnings :: ![Text]
  }
  deriving stock (Show, Eq)

data HopResolution = HopResolution
  { citeId :: !Text
  , footnote :: !(Maybe CitationFootnote)
  , usage :: !(Maybe CitationUsage)
  , hop1Resolved :: !(Maybe ResolvedCitationSource)
  , hop1Window :: !(Maybe LineWindow)
  , hop2Resolutions :: ![Hop2Resolution]
  , warnings :: ![Text]
  }
  deriving stock (Show, Eq)

data AuditBucket = AuditBucket
  { bucketIndex :: !Int
  , sourceKeys :: ![Text]
  , citeIds :: ![Text]
  , targetLines :: ![Int]
  , sectionHeadings :: ![Text]
  }
  deriving stock (Show, Eq)

-- ---------------------------------------------------------------------------
-- Small Utilities
-- ---------------------------------------------------------------------------

normalizeCiteId :: Text -> Text
normalizeCiteId raw =
  let stripped = T.strip raw
   in case T.stripPrefix "[^" stripped of
        Just rest -> fromMaybe stripped (T.stripSuffix "]" rest)
        Nothing -> stripped

ordNub :: (Ord a) => [a] -> [a]
ordNub = go Set.empty
  where
    go _ [] = []
    go seen (x : xs)
      | x `Set.member` seen = go seen xs
      | otherwise = x : go (Set.insert x seen) xs

isAsciiAlphaNum :: Char -> Bool
isAsciiAlphaNum c = isAscii c && isAlphaNum c

isFootnoteIdChar :: Char -> Bool
isFootnoteIdChar c = isAsciiAlphaNum c || c == '_' || c == '-'

readUtf8Lenient :: FilePath -> IO Text
readUtf8Lenient p = TE.decodeUtf8With lenientDecode <$> BS.readFile p

-- ---------------------------------------------------------------------------
-- Markdown Usage & Range Sub-Citation Scanners
-- ---------------------------------------------------------------------------

skipYamlFrontmatter :: [(Int, Text)] -> [(Int, Text)]
skipYamlFrontmatter allLines@((_, firstLine) : rest)
  | T.strip firstLine == "---" =
      case dropWhile (\(_, l) -> T.strip l /= "---") rest of
        (_ : bodyLines) -> bodyLines
        [] -> allLines
skipYamlFrontmatter allLines = allLines

stripUpToThreeSpaces :: Text -> Text
stripUpToThreeSpaces t =
  let (sp, rest) = T.span (== ' ') t
   in if T.length sp <= 3 then rest else t

matchFenceOpen :: Text -> Maybe (Char, Int)
matchFenceOpen line =
  let trimmed = stripUpToThreeSpaces line
   in case T.uncons trimmed of
        Just (c, _)
          | c == '`' || c == '~' ->
              let (fenceRun, after) = T.span (== c) trimmed
                  len = T.length fenceRun
               in if len >= 3 && (c /= '`' || not ('`' `T.elem` after))
                    then Just (c, len)
                    else Nothing
        _ -> Nothing

matchFenceClose :: (Char, Int) -> Text -> Bool
matchFenceClose (fc, minLen) line =
  let trimmed = stripUpToThreeSpaces line
      (fenceRun, after) = T.span (== fc) trimmed
   in T.length fenceRun >= minLen && T.null (T.strip after)

isDefStart :: Text -> Bool
isDefStart line =
  let trimmed = stripUpToThreeSpaces line
   in case T.stripPrefix "[^" trimmed of
        Nothing -> False
        Just afterPrefix ->
          let (fnId, afterId) = T.span isFootnoteIdChar afterPrefix
           in not (T.null fnId) && "]:" `T.isPrefixOf` afterId

isContLine :: [(Int, Text)] -> Text -> Bool
isContLine rest line
  | T.null (T.strip line) =
      case rest of
        ((_, nxt) : _) -> "    " `T.isPrefixOf` nxt || "\t" `T.isPrefixOf` nxt
        [] -> False
  | otherwise =
      "    " `T.isPrefixOf` line || "\t" `T.isPrefixOf` line || "  " `T.isPrefixOf` line

matchAtxHeading :: Text -> Maybe Text
matchAtxHeading line =
  let trimmed = stripUpToThreeSpaces line
      (hashes, rest) = T.span (== '#') trimmed
      hLen = T.length hashes
   in if hLen >= 1 && hLen <= 6
        then case T.uncons rest of
          Just (' ', _) -> Just (T.strip trimmed)
          Just ('\t', _) -> Just (T.strip trimmed)
          Nothing -> Just (T.strip trimmed)
          _ -> Nothing
        else Nothing

findClosingTicks :: Int -> Text -> Maybe Text
findClosingTicks k txt
  | T.null txt = Nothing
  | T.head txt == '`' =
      let (run, after) = T.span (== '`') txt
       in if T.length run == k
            then Just after
            else findClosingTicks k after
  | otherwise =
      let (_, after) = T.break (== '`') txt
       in findClosingTicks k after

scanLineRefs :: Text -> [Text]
scanLineRefs txt
  | T.null txt = []
  | T.head txt == '`' =
      let (run, after) = T.span (== '`') txt
       in case findClosingTicks (T.length run) after of
            Just afterSpan -> scanLineRefs afterSpan
            Nothing -> scanLineRefs after
  | Just afterOpen <- T.stripPrefix "[^" txt =
      let (fnId, afterId) = T.span isFootnoteIdChar afterOpen
       in case T.uncons afterId of
            Just (']', afterClose)
              | not (T.null fnId) ->
                  fnId : scanLineRefs afterClose
            _ -> scanLineRefs afterOpen
  | otherwise =
      let (_, after) = T.break (\c -> c == '`' || c == '[') (T.drop 1 txt)
       in scanLineRefs after

-- | Scan a Markdown document for all [^id] usages, skipping YAML frontmatter,
-- fenced code blocks, inline backtick spans, and inline footnote definitions.
-- Tracks enclosing ATX heading, ALL citing line numbers, and co-cited neighbor IDs.
scanCitationUsages :: Text -> Map Text CitationUsage
scanCitationUsages rawContent =
  let indexedLines = skipYamlFrontmatter (zip [1 ..] (splitSourceLines rawContent))
      finalMap = go indexedLines Nothing False Nothing Map.empty
   in Map.map finalizeUsage finalMap
  where
    finalizeUsage :: CitationUsage -> CitationUsage
    finalizeUsage u =
      u
        { citingLines = sort (ordNub u.citingLines)
        , coCitedIds = ordNub u.coCitedIds
        }

    recordLine :: Int -> Maybe Text -> [Text] -> Map Text CitationUsage -> Map Text CitationUsage
    recordLine ln mHead rawRefs acc =
      let uniqueLineRefs = ordNub rawRefs
       in foldl' (insertRef uniqueLineRefs) acc uniqueLineRefs
      where
        insertRef lineRefs m cid =
          let neighbors = filter (/= cid) lineRefs
              newUsage =
                CitationUsage
                  { citeId = cid
                  , citingLines = [ln]
                  , sectionHeading = mHead
                  , coCitedIds = neighbors
                  }
              mergeUsage _ old =
                CitationUsage
                  { citeId = cid
                  , citingLines = old.citingLines ++ [ln]
                  , sectionHeading = old.sectionHeading Control.Applicative.<|> mHead
                  , coCitedIds = old.coCitedIds ++ neighbors
                  }
           in Map.insertWith mergeUsage cid newUsage m

    go
      :: [(Int, Text)]
      -> Maybe (Char, Int)
      -> Bool
      -> Maybe Text
      -> Map Text CitationUsage
      -> Map Text CitationUsage
    go [] _ _ _ acc = acc
    go ((ln, line) : rest) mFence inDef mHead acc =
      case mFence of
        Just fenceInfo ->
          let mFence' = if matchFenceClose fenceInfo line then Nothing else mFence
           in go rest mFence' False mHead acc
        Nothing ->
          case matchFenceOpen line of
            Just fenceInfo -> go rest (Just fenceInfo) False mHead acc
            Nothing
              | isDefStart line -> go rest Nothing True mHead acc
              | inDef && isContLine rest line -> go rest Nothing True mHead acc
              | otherwise ->
                  let mHead' = (matchAtxHeading line Control.Applicative.<|> mHead)
                      refs = scanLineRefs line
                      acc' = if null refs then acc else recordLine ln mHead' refs acc
                   in go rest Nothing False mHead' acc'

-- | Slice 1-based inclusive [startLn .. endLn] lines from an intermediate Markdown file
-- and extract all ordered, deduplicated [^sub-id] tags within that range.
scanCitationIdsInRange :: Int -> Int -> Text -> [Text]
scanCitationIdsInRange s e content =
  let lo = max 1 (min s e)
      hi = max 1 (max s e)
      allLines = zip [1 ..] (splitSourceLines content)
      sliced = [line | (ln, line) <- allLines, ln >= lo && ln <= hi, not (isDefStart line)]
   in ordNub (concatMap scanLineRefs sliced)

-- ---------------------------------------------------------------------------
-- Window Padding & Merging
-- ---------------------------------------------------------------------------

-- | Merge overlapping or adjacent (1-based inclusive) line intervals.
mergeWindows :: [(Int, Int)] -> [(Int, Int)]
mergeWindows [] = []
mergeWindows raw =
  let sorted = sortOn fst (map (\(a, b) -> (min a b, max a b)) raw)
   in go sorted
  where
    go [] = []
    go [w] = [w]
    go ((s1, e1) : (s2, e2) : rest)
      | s2 <= e1 + 1 = go ((s1, max e1 e2) : rest)
      | otherwise = (s1, e1) : go ((s2, e2) : rest)

-- | Merge overlapping or adjacent LineWindows per filePath, preserving first-seen file order.
mergeLineWindows :: [LineWindow] -> [LineWindow]
mergeLineWindows wins =
  let fileOrder = ordNub (map (.filePath) wins)
      byFile = foldl' (\m w -> Map.insertWith (flip (++)) w.filePath [w] m) Map.empty wins
   in concatMap (mergeFileGroup byFile) fileOrder
  where
    mergeFileGroup byFile fp =
      case Map.lookup fp byFile of
        Nothing -> []
        Just ws ->
          let sorted = sortOn (\w -> (w.startLine, w.endLine)) ws
           in combine sorted

    combine :: [LineWindow] -> [LineWindow]
    combine [] = []
    combine [w] =
      [ LineWindow
          { filePath = w.filePath
          , relPath = w.relPath
          , startLine = w.startLine
          , endLine = w.endLine
          , totalLines = w.totalLines
          , citeIds = ordNub w.citeIds
          }
      ]
    combine (w1 : w2 : rest)
      | w2.startLine <= w1.endLine + 1 =
          let merged =
                LineWindow
                  { filePath = w1.filePath
                  , relPath = w1.relPath
                  , startLine = w1.startLine
                  , endLine = max w1.endLine w2.endLine
                  , totalLines = max w1.totalLines w2.totalLines
                  , citeIds = ordNub (w1.citeIds ++ w2.citeIds)
                  }
           in combine (merged : rest)
      | otherwise =
          LineWindow
            { filePath = w1.filePath
            , relPath = w1.relPath
            , startLine = w1.startLine
            , endLine = w1.endLine
            , totalLines = w1.totalLines
            , citeIds = ordNub w1.citeIds
            }
            : combine (w2 : rest)

mkPaddedWindow :: FilePath -> FilePath -> Int -> Int -> Int -> Int -> Text -> LineWindow
mkPaddedWindow repoRootPath absPath totalLns pad s e cid =
  let lo = min s e
      hi = max s e
      clampedTotal = max 1 totalLns
      winStart = max 1 (lo - max 0 pad)
      winEnd = min clampedTotal (hi + max 0 pad)
   in LineWindow
        { filePath = absPath
        , relPath = relativePathTo repoRootPath absPath
        , startLine = winStart
        , endLine = winEnd
        , totalLines = clampedTotal
        , citeIds = [cid]
        }

-- | Collect deduplicated primary-source read windows across a list of HopResolutions.
-- For 2-hop citations, uses Hop 2 windows; for 1-hop citations, uses Hop 1 windows.
collectPrimaryWindows :: [HopResolution] -> [LineWindow]
collectPrimaryWindows resolutions =
  mergeLineWindows (concatMap extractPrimary resolutions)
  where
    extractPrimary hr
      | not (null hr.hop2Resolutions) =
          mapMaybe (.paddedWindow) hr.hop2Resolutions
      | otherwise =
          maybeToList hr.hop1Window

-- ---------------------------------------------------------------------------
-- Recursive 2-Hop Resolver
-- ---------------------------------------------------------------------------

requirePairedSidecar :: FilePath -> FilePath -> IO (Either Text (Text, [CitationFootnote]))
requirePairedSidecar repoRootPath targetPath = do
  docExists <- doesFileExist targetPath
  if not docExists
    then pure (Left ("Target document not found: " <> T.pack targetPath))
    else do
      let scPath = sidecarPathFor targetPath
      scExists <- doesFileExist scPath
      if not scExists
        then
          pure
            ( Left
                ( "No paired .citations.yaml sidecar found for '"
                    <> T.pack (relativePathTo repoRootPath targetPath)
                    <> "' (expected: "
                    <> T.pack (relativePathTo repoRootPath scPath)
                    <> "). citation-trace requires a sidecar-backed document."
                )
            )
        else do
          mdContent <- readUtf8Lenient targetPath
          scContent <- readUtf8Lenient scPath
          case parseSidecarCitations scPath scContent of
            Left err -> pure (Left err)
            Right fns -> pure (Right (mdContent, fns))

traceCitations :: TraceOptions -> FilePath -> [Text] -> IO (Either Text [HopResolution])
traceCitations opts targetPath rawIds = do
  eLoaded <- requirePairedSidecar opts.repoRoot targetPath
  case eLoaded of
    Left err -> pure (Left err)
    Right (mdContent, sidecarFns) -> do
      let usages = scanCitationUsages mdContent
          fnMap = Map.fromList [(fn.footnoteId, fn) | fn <- sidecarFns]
          reqIds = map normalizeCiteId rawIds
      resolutions <- forM reqIds $ \cid ->
        resolveOne opts targetPath usages fnMap cid
      pure (Right resolutions)

resolveOne
  :: TraceOptions
  -> FilePath
  -> Map Text CitationUsage
  -> Map Text CitationFootnote
  -> Text
  -> IO HopResolution
resolveOne opts targetPath usages fnMap cid =
  case Map.lookup cid fnMap of
    Nothing ->
      pure
        HopResolution
          { citeId = cid
          , footnote = Nothing
          , usage = Map.lookup cid usages
          , hop1Resolved = Nothing
          , hop1Window = Nothing
          , hop2Resolutions = []
          , warnings =
              [ "Citation ID '"
                  <> cid
                  <> "' not found in "
                  <> T.pack (takeFileName (sidecarPathFor targetPath))
              ]
          }
    Just fn -> do
      let mUsage = Map.lookup cid usages
          usageWarns =
            case mUsage of
              Nothing ->
                [ "Citation ID '[^"
                    <> cid
                    <> "]' is not referenced in "
                    <> T.pack (takeFileName targetPath)
                ]
              Just _ -> []
      mRes1 <- resolveCitationSource opts.repoRoot opts.sourcesRoot targetPath fn
      case mRes1 of
        Nothing ->
          pure
            HopResolution
              { citeId = cid
              , footnote = Just fn
              , usage = mUsage
              , hop1Resolved = Nothing
              , hop1Window = Nothing
              , hop2Resolutions = []
              , warnings =
                  usageWarns
                    ++ [ "Could not resolve source '"
                           <> fromMaybe "<missing>" fn.source
                           <> "' for [^"
                           <> cid
                           <> "]"
                       ]
              }
        Just res1 -> do
          hop1Content <- readUtf8Lenient res1.resolvedPath
          let hop1LineCount = length (splitSourceLines hop1Content)
              relHop1 = T.pack (relativePathTo opts.repoRoot res1.resolvedPath)
              (mWin1, anchorWarns) = case res1.startLine of
                Just s ->
                  let e = fromMaybe s res1.endLine
                   in (Just (mkPaddedWindow opts.repoRoot res1.resolvedPath hop1LineCount opts.padLines s e cid), [])
                Nothing ->
                  ( Nothing
                  ,
                    [ "No #L anchor or verbatim quote match found in "
                        <> relHop1
                        <> " for [^"
                        <> cid
                        <> "]"
                    ]
                  )
              isIntermediateMd = map toLower (takeExtension res1.resolvedPath) == ".md"
              hop1Sidecar = sidecarPathFor res1.resolvedPath
          hasHop1Sidecar <- if isIntermediateMd then doesFileExist hop1Sidecar else pure False
          (hop2List, hop2Warns) <-
            if hasHop1Sidecar
              then resolveHop2 opts res1 hop1Content hop1Sidecar cid
              else pure ([], [])
          pure
            HopResolution
              { citeId = cid
              , footnote = Just fn
              , usage = mUsage
              , hop1Resolved = Just res1
              , hop1Window = mWin1
              , hop2Resolutions = hop2List
              , warnings = usageWarns ++ anchorWarns ++ hop2Warns
              }

resolveHop2
  :: TraceOptions
  -> ResolvedCitationSource
  -> Text
  -> FilePath
  -> Text
  -> IO ([Hop2Resolution], [Text])
resolveHop2 opts res1 hop1Content hop1Sidecar parentCid =
  case res1.startLine of
    Nothing -> pure ([], [])
    Just s -> do
      let e = fromMaybe s res1.endLine
          subIds = scanCitationIdsInRange s e hop1Content
          relHop1 = T.pack (relativePathTo opts.repoRoot res1.resolvedPath)
      if null subIds
        then
          pure
            ( []
            ,
              [ "No sub-citation [^id] tags found in "
                  <> relHop1
                  <> formatAnchorRange s e
                  <> " for [^"
                  <> parentCid
                  <> "]"
              ]
            )
        else do
          scContent <- readUtf8Lenient hop1Sidecar
          case parseSidecarCitations hop1Sidecar scContent of
            Left err -> pure ([], [err])
            Right subFns -> do
              let subMap = Map.fromList [(f.footnoteId, f) | f <- subFns]
              hop2s <- forM subIds $ \subId ->
                case Map.lookup subId subMap of
                  Nothing ->
                    pure
                      Hop2Resolution
                        { subCiteId = subId
                        , subFootnote = Nothing
                        , resolved = Nothing
                        , paddedWindow = Nothing
                        , warnings =
                            [ "Sub-citation ID '"
                                <> subId
                                <> "' not found in "
                                <> T.pack (takeFileName hop1Sidecar)
                            ]
                        }
                  Just subFn -> do
                    mRes2 <- resolveCitationSource opts.repoRoot opts.sourcesRoot res1.resolvedPath subFn
                    case mRes2 of
                      Nothing ->
                        pure
                          Hop2Resolution
                            { subCiteId = subId
                            , subFootnote = Just subFn
                            , resolved = Nothing
                            , paddedWindow = Nothing
                            , warnings =
                                [ "Could not resolve Hop 2 source '"
                                    <> fromMaybe "<missing>" subFn.source
                                    <> "' for [^"
                                    <> subId
                                    <> "]"
                                ]
                            }
                      Just res2 -> do
                        hop2Content <- readUtf8Lenient res2.resolvedPath
                        let hop2Lines = length (splitSourceLines hop2Content)
                            relHop2 = T.pack (relativePathTo opts.repoRoot res2.resolvedPath)
                            (mWin2, w2) = case res2.startLine of
                              Just s2 ->
                                let e2 = fromMaybe s2 res2.endLine
                                 in ( Just
                                        ( mkPaddedWindow
                                            opts.repoRoot
                                            res2.resolvedPath
                                            hop2Lines
                                            opts.padLines
                                            s2
                                            e2
                                            (parentCid <> "->" <> subId)
                                        )
                                    , []
                                    )
                              Nothing ->
                                ( Nothing
                                ,
                                  [ "No #L anchor or verbatim quote match found in "
                                      <> relHop2
                                      <> " for sub-citation [^"
                                      <> subId
                                      <> "]"
                                  ]
                                )
                        pure
                          Hop2Resolution
                            { subCiteId = subId
                            , subFootnote = Just subFn
                            , resolved = Just res2
                            , paddedWindow = mWin2
                            , warnings = w2
                            }
              pure (hop2s, [])

-- ---------------------------------------------------------------------------
-- Shared-Source Bucket Planner (--plan)
-- ---------------------------------------------------------------------------

isGapCitation :: CitationFootnote -> Maybe CitationUsage -> Bool
isGapCitation fn mUsage =
  keyMarksGap fn.footnoteId || maybe False headingMarksGap (mUsage >>= (.sectionHeading))
  where
    keyMarksGap k =
      let toks = T.split (\c -> c == '-' || c == '_') (T.toLower k)
       in "gap" `elem` toks || "gaps" `elem` toks

    headingMarksGap h =
      let low = T.toLower h
          wordsList = T.words (T.map (\c -> if isAlphaNum c then c else ' ') low)
       in "empirical gap" `T.isInfixOf` low
            || "research gap" `T.isInfixOf` low
            || "evidence gap" `T.isInfixOf` low
            || "open gap" `T.isInfixOf` low
            || "known gap" `T.isInfixOf` low
            || "gaps" `elem` wordsList

-- | Group sidecar citations into audit buckets:
--   1. Optionally exclude vetted citations and empirical-gap entries.
--   2. Group by shared `source:` file (preserving first-seen order).
--   3. Within each `source:` group, keep co-cited keys appearing on the same target line
--      together as atomic units (splitting oversized transitive chains at maxBucket) and
--      pack into buckets capped at maxBucket (default 4).
planAuditBuckets :: PlanOptions -> Map Text CitationUsage -> [CitationFootnote] -> [AuditBucket]
planAuditBuckets opts usages fns =
  let maxSz = max 1 opts.maxBucket
      filtered =
        [ fn
        | fn <- fns
        , not (opts.excludeVetted && isVetted fn)
        , not (opts.excludeGaps && isGapCitation fn (Map.lookup fn.footnoteId usages))
        ]
      srcOf fn = fromMaybe "<missing-source>" fn.source
      sourceOrder = ordNub (map srcOf filtered)
      fnsBySource =
        foldl'
          (\m fn -> Map.insertWith (flip (++)) (srcOf fn) [fn] m)
          Map.empty
          filtered

      bucketOneSource :: [CitationFootnote] -> [[CitationFootnote]]
      bucketOneSource groupFns =
        let orderIdx = Map.fromList (zip (map (.footnoteId) groupFns) [(0 :: Int) ..])
            fnById = Map.fromList [(fn.footnoteId, fn) | fn <- groupFns]
            groupSet = Set.fromList (map (.footnoteId) groupFns)

            neighborsOf cid =
              case Map.lookup cid usages of
                Nothing -> []
                Just u -> filter (`Set.member` groupSet) u.coCitedIds

            adjMap :: Map Text (Set Text)
            adjMap =
              foldl'
                ( \m cid ->
                    let ns = neighborsOf cid
                        m1 = Map.insertWith Set.union cid (Set.fromList ns) m
                     in foldl' (\acc n -> Map.insertWith Set.union n (Set.singleton cid) acc) m1 ns
                )
                Map.empty
                (map (.footnoteId) groupFns)

            bfs :: [Text] -> Set Text -> Set Text
            bfs [] vis = vis
            bfs (q : qs) vis =
              let ns = Set.toList (Map.findWithDefault Set.empty q adjMap)
                  unvis = filter (`Set.notMember` vis) ns
               in bfs (qs ++ unvis) (foldl' (flip Set.insert) vis unvis)

            buildComponents :: [Text] -> Set Text -> [[CitationFootnote]]
            buildComponents [] _ = []
            buildComponents (cid : rest) visited
              | cid `Set.member` visited = buildComponents rest visited
              | otherwise =
                  let compSet = bfs [cid] (Set.singleton cid)
                      compIds = sortOn (\k -> Map.findWithDefault maxBound k orderIdx) (Set.toList compSet)
                      compFns = mapMaybe (`Map.lookup` fnById) compIds
                   in chunkAt maxSz compFns ++ buildComponents rest (Set.union visited compSet)

            atomicUnits = buildComponents (map (.footnoteId) groupFns) Set.empty
         in packUnits atomicUnits

      chunkAt :: Int -> [a] -> [[a]]
      chunkAt _ [] = []
      chunkAt n xs =
        let (h, t) = splitAt n xs
         in h : chunkAt n t

      packUnits :: [[CitationFootnote]] -> [[CitationFootnote]]
      packUnits = go []
        where
          go cur [] = [cur | not (null cur)]
          go cur (u : us)
            | null cur = go u us
            | length cur + length u <= maxSz = go (cur ++ u) us
            | otherwise = cur : go u us

      rawBuckets :: [[CitationFootnote]]
      rawBuckets =
        concatMap
          (\src -> bucketOneSource (Map.findWithDefault [] src fnsBySource))
          sourceOrder

      toBucket :: Int -> [CitationFootnote] -> AuditBucket
      toBucket idx bucketFns =
        let cids = map (.footnoteId) bucketFns
            srcs = ordNub [srcOf f | f <- bucketFns]
            tLines = sort (ordNub (concatMap (\c -> maybe [] (.citingLines) (Map.lookup c usages)) cids))
            heads = ordNub (mapMaybe (\c -> Map.lookup c usages >>= (.sectionHeading)) cids)
         in AuditBucket
              { bucketIndex = idx
              , sourceKeys = srcs
              , citeIds = cids
              , targetLines = tLines
              , sectionHeadings = heads
              }
   in zipWith toBucket [1 ..] rawBuckets

planDocumentBuckets :: FilePath -> FilePath -> PlanOptions -> IO (Either Text [AuditBucket])
planDocumentBuckets repoRootPath targetPath opts = do
  eLoaded <- requirePairedSidecar repoRootPath targetPath
  case eLoaded of
    Left err -> pure (Left err)
    Right (mdContent, sidecarFns) ->
      let usages = scanCitationUsages mdContent
       in pure (Right (planAuditBuckets opts usages sidecarFns))

-- ---------------------------------------------------------------------------
-- Renderers (Plan, Compact Pointer Manifest, Optional Context Slices)
-- ---------------------------------------------------------------------------

formatAnchorRange :: Int -> Int -> Text
formatAnchorRange s e
  | s == e = "#L" <> T.pack (show s)
  | otherwise = "#L" <> T.pack (show s) <> "-L" <> T.pack (show e)

formatLineList :: [Int] -> Text
formatLineList [] = "(unreferenced)"
formatLineList ls = T.intercalate ", " (map (\n -> "L" <> T.pack (show n)) ls)

renderPlan :: FilePath -> PlanOptions -> [AuditBucket] -> Text
renderPlan relTarget opts buckets =
  let totalCites = sum (map (length . (.citeIds)) buckets)
      flagsNote =
        T.intercalate
          ", "
          ( ["max-bucket=" <> T.pack (show opts.maxBucket)]
              ++ ["exclude-vetted" | opts.excludeVetted]
              ++ ["exclude-gaps" | opts.excludeGaps]
          )
      headerLines =
        [ "# Citation Audit Plan: " <> T.pack relTarget
        , ""
        , "Buckets: "
            <> T.pack (show (length buckets))
            <> " | Citations: "
            <> T.pack (show totalCites)
            <> " ("
            <> flagsNote
            <> ")"
        , ""
        ]
      bucketLines = concatMap renderOneBucket buckets
   in T.unlines (headerLines ++ bucketLines)
  where
    renderOneBucket b =
      let countLabel =
            T.pack (show (length b.citeIds))
              <> if length b.citeIds == 1 then " citation" else " citations"
          srcLabel = T.intercalate " + " b.sourceKeys
          secLine =
            (["  sections: " <> T.intercalate " | " b.sectionHeadings | not (null b.sectionHeadings)])
          cmdLine =
            "  cmd: `./scripts/citation-trace "
              <> T.pack relTarget
              <> " "
              <> T.unwords b.citeIds
              <> "`"
       in [ "## Bucket "
              <> T.pack (show b.bucketIndex)
              <> " ("
              <> countLabel
              <> ") — "
              <> srcLabel
          , "  target_lines: " <> formatLineList b.targetLines
          ]
            ++ secLine
            ++ [cmdLine, ""]

renderManifest :: FilePath -> FilePath -> Int -> [HopResolution] -> Text
renderManifest repoRootPath targetPath pad resolutions =
  let relTarget = T.pack (relativePathTo repoRootPath targetPath)
      primaryWins = collectPrimaryWindows resolutions
      headerLines =
        [ "# Citation Trace Manifest: " <> relTarget
        , "target_path: " <> T.pack targetPath
        , "pad_lines: " <> T.pack (show pad)
        , ""
        , "## Citations"
        , ""
        ]
      citeBlocks = concatMap (renderHop repoRootPath) resolutions
      winHeader =
        [ "## Primary Source Read Windows (Deduplicated)"
        , ""
        ]
      winLines =
        if null primaryWins
          then ["(none resolved)"]
          else map renderWindowLine primaryWins
   in T.unlines (headerLines ++ citeBlocks ++ winHeader ++ winLines)
  where
    renderWindowLine w =
      "- Path: `"
        <> T.pack w.filePath
        <> "` ("
        <> T.pack w.relPath
        <> ") | StartLine: "
        <> T.pack (show w.startLine)
        <> " | EndLine: "
        <> T.pack (show w.endLine)
        <> " (of "
        <> T.pack (show w.totalLines)
        <> ") | covers: "
        <> T.intercalate ", " w.citeIds

renderHop :: FilePath -> HopResolution -> [Text]
renderHop repoRootPath hr =
  let usageLines = case hr.usage of
        Nothing -> ["target_lines: (unreferenced in markdown)"]
        Just u ->
          ( "target_lines: "
              <> formatLineList u.citingLines
              <> maybe "" (" | section: " <>) u.sectionHeading
          )
            : [ "co_cited: " <> T.intercalate ", " (map (\c -> "[^" <> c <> "]") u.coCitedIds)
              | not (null u.coCitedIds)
              ]
      fnLines = case hr.footnote of
        Nothing -> []
        Just fn ->
          [ "source: " <> fromMaybe "<missing>" fn.source
          ]
            ++ ["locator: " <> loc | Just loc <- [fn.locator]]
            ++ ["epistemic_grade: " <> eg | Just eg <- [fn.epistemicGrade]]
            ++ ["status: " <> fn.status]
            ++ ["quote: \"" <> qt <> "\"" | Just qt <- [fn.quote]]
      hop1Lines = case hr.hop1Resolved of
        Nothing -> []
        Just r1 ->
          let rel1 = T.pack (relativePathTo repoRootPath r1.resolvedPath)
              anc1 = case r1.startLine of
                Just s -> formatAnchorRange s (fromMaybe s r1.endLine)
                Nothing -> ""
              roleLabel = if null hr.hop2Resolutions then "primary" else "intermediate_extraction"
           in [ "hop1 (" <> roleLabel <> "): `" <> rel1 <> anc1 <> "` (`" <> T.pack r1.resolvedPath <> "`)"
              ]
      hop2Lines =
        if null hr.hop2Resolutions
          then []
          else "hop2_primary_citations:" : concatMap (renderHop2 repoRootPath) hr.hop2Resolutions
      warnLines = map ("warning: " <>) hr.warnings
   in ("### [^" <> hr.citeId <> "]")
        : usageLines
        ++ fnLines
        ++ hop1Lines
        ++ hop2Lines
        ++ warnLines
        ++ [""]

renderHop2 :: FilePath -> Hop2Resolution -> [Text]
renderHop2 repoRootPath h2 =
  let ptrPart = case h2.resolved of
        Nothing ->
          " -> <unresolved: "
            <> fromMaybe "<missing>" (h2.subFootnote >>= (.source))
            <> ">"
        Just r2 ->
          let rel2 = T.pack (relativePathTo repoRootPath r2.resolvedPath)
              anc2 = case r2.startLine of
                Just s -> formatAnchorRange s (fromMaybe s r2.endLine)
                Nothing -> ""
           in " -> `" <> rel2 <> anc2 <> "`"
      metaPart = case h2.subFootnote of
        Nothing -> ""
        Just sf ->
          let parts =
                ["epistemic_grade: " <> eg | Just eg <- [sf.epistemicGrade]]
                  ++ ["status: " <> sf.status]
           in " (" <> T.intercalate " | " parts <> ")"
      wLines = map ("    warning: " <>) h2.warnings
   in ("  - [^" <> h2.subCiteId <> "]" <> ptrPart <> metaPart) : wLines

-- | Materialize numbered context slices for all deduplicated primary windows.
-- Intended for `--write-slices <scratch-path>` so coordinator stdout stays compact.
renderSlices :: FilePath -> Int -> [HopResolution] -> IO Text
renderSlices relTarget pad resolutions = do
  let primaryWins = collectPrimaryWindows resolutions
  sections <- forM primaryWins $ \w -> do
    content <- readUtf8Lenient w.filePath
    let allLns = zip [(1 :: Int) ..] (splitSourceLines content)
        sliced = [pair | pair@(ln, _) <- allLns, ln >= w.startLine && ln <= w.endLine]
        width = max 4 (length (show w.endLine))
        fmtLine (ln, txt) =
          let numStr = show ln
              padSp = replicate (max 0 (width - length numStr)) ' '
           in T.pack padSp <> T.pack numStr <> " | " <> txt
    pure $
      T.unlines $
        [ "## "
            <> T.pack w.relPath
            <> formatAnchorRange w.startLine w.endLine
            <> " (covers: "
            <> T.intercalate ", " w.citeIds
            <> ")"
        , ""
        , "```text"
        ]
          ++ map fmtLine sliced
          ++ ["```", ""]
  pure $
    T.unlines
      [ "# Primary Source Context Slices: " <> T.pack relTarget
      , "pad_lines: " <> T.pack (show pad)
      , ""
      ]
      <> T.concat sections
