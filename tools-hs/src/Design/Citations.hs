{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}

module Design.Citations
  ( CitationFootnote (..)
  , CitationAuditOptions (..)
  , CitationPass (..)
  , CitationFailure (..)
  , DocumentAuditResult (..)
  , FailureReason (..)
  , NormalizedSource (..)
  , PreparedSource (..)
  , CachedBundle (..)
  , SourceCache
  , isStructured
  , isVetted
  , normalizeText
  , splitSourceLines
  , buildNormalizedSource
  , mkPreparedSource
  , lookupLineAt
  , decolumnizeLines
  , splitQuoteSegments
  , parseMarkdownFootnotes
  , parseSidecarCitations
  , sidecarPathFor
  , extractMarkdownCitationRefs
  , extractMarkdownCitationRefsWithLines
  , formatLocator
  , buildLocatorLink
  , relativePathTo
  , matchQuoteInSource
  , updateDocumentLocatorsInFile
  , updateSidecarLocatorsInFile
  , ResolvedCitationSource (..)
  , extractLineRange
  , resolveCitationSource
  , loadAllDocumentCitations
  , updateSidecarStatusInFile
  , updateDocumentStatusInFile
  , setCitationStatus
  , auditDocument
  , auditDocuments
  ) where

import Control.Monad (guard, void)
import Data.Aeson (Value (..))
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.ByteString qualified as BS
import Data.Char (isAlphaNum, isAscii, isDigit, isSpace, toLower)
import Data.List (isPrefixOf, sort, sortOn)
import Data.Map.Strict (Map)
import Data.Map.Strict qualified as Map
import Data.Maybe (catMaybes, fromMaybe)
import Data.Set (Set)
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as T
import Data.Text.Encoding qualified as TE
import Data.Text.Encoding.Error (lenientDecode)
import Data.Text.Lazy qualified as TL
import Data.Text.Lazy.Builder qualified as TB
import Data.Vector qualified as V
import Data.Vector.Unboxed qualified as U
import Data.Void (Void)
import Data.Yaml qualified as Yaml
import System.Directory (canonicalizePath, doesDirectoryExist, doesFileExist, getFileSize)
import System.FilePath
  ( dropExtension
  , isAbsolute
  , normalise
  , splitDirectories
  , takeDirectory
  , takeExtension
  , takeFileName
  , (</>)
  )
import Text.Megaparsec
  ( Parsec
  , anySingle
  , eof
  , getSourcePos
  , lookAhead
  , many
  , notFollowedBy
  , optional
  , parseMaybe
  , runParser
  , takeWhile1P
  , takeWhileP
  , try
  , (<|>)
  )
import Text.Megaparsec.Char (char, eol, hspace, string)
import Text.Megaparsec.Pos (sourceLine, unPos)

type Parser = Parsec Void Text

data CitationFootnote = CitationFootnote
  { footnoteId :: !Text
  , docPath :: !FilePath
  , lineNum :: !Int
  , source :: !(Maybe Text)
  , locator :: !(Maybe Text)
  , quote :: !(Maybe Text)
  , epistemicGrade :: !(Maybe Text)
  , status :: !Text
  }
  deriving stock (Show, Eq)

isStructured :: CitationFootnote -> Bool
isStructured fn =
  maybe False (not . T.null) fn.source && maybe False (not . T.null) fn.quote

isVetted :: CitationFootnote -> Bool
isVetted fn =
  let low = T.toLower fn.status
   in "vetted" `T.isInfixOf` low && not ("unverified" `T.isInfixOf` low)

data CitationAuditOptions = CitationAuditOptions
  { repoRoot :: !FilePath
  , sourcesRoot :: !FilePath
  , updateLocators :: !Bool
  }
  deriving stock (Show, Eq)

data CitationPass = CitationPass
  { footnote :: !CitationFootnote
  , sourceFile :: !FilePath
  , sourcePath :: !FilePath
  , startLine :: !(Maybe Int)
  , endLine :: !(Maybe Int)
  , linkStr :: !Text
  , targetLocator :: !Text
  , needsLocatorUpdate :: !Bool
  }
  deriving stock (Show, Eq)

data CitationFailure = CitationFailure
  { footnote :: !CitationFootnote
  , errorMsg :: !Text
  }
  deriving stock (Show, Eq)

data DocumentAuditResult = DocumentAuditResult
  { relFile :: !FilePath
  , docPath :: !FilePath
  , totalFootnotes :: !Int
  , structuredCitations :: !Int
  , passed :: !Int
  , failed :: !Int
  , vetted :: !Int
  , unverified :: !Int
  , passes :: ![CitationPass]
  , failures :: ![CitationFailure]
  , locatorUpdatesNeeded :: !Int
  , locatorUpdatesWritten :: !Int
  }
  deriving stock (Show, Eq)

data FailureReason
  = EmptyQuoteSegments
  | CaseMismatch !Int !Int !Text
  | SegmentNotFound !Int !Int !Text
  deriving stock (Show, Eq)

formatFailureReason :: FailureReason -> Text
formatFailureReason EmptyQuoteSegments =
  "Quote contains no valid search segments"
formatFailureReason (CaseMismatch idx total seg) =
  "Segment "
    <> T.pack (show idx)
    <> "/"
    <> T.pack (show total)
    <> " matched case-insensitively but had case mismatch: '"
    <> T.take 40 seg
    <> "...'"
formatFailureReason (SegmentNotFound idx total seg) =
  "Segment "
    <> T.pack (show idx)
    <> "/"
    <> T.pack (show total)
    <> " not found in source text: '"
    <> T.take 50 seg
    <> "...'"

data NormalizedSource = NormalizedSource
  { normText :: !Text
  , normLower :: Text -- Intentionally lazy: only evaluated if a segment fails exact match
  , lineOffsets :: !(U.Vector Int)
  , lineNumbers :: !(U.Vector Int)
  }
  deriving stock (Show, Eq)

data PreparedSource = PreparedSource
  { bundleDir :: !FilePath
  , textPath :: !FilePath
  , rawLines :: ![(Int, Text)]
  , rawNorm :: !NormalizedSource
  , decolNorm :: !(Maybe NormalizedSource)
  }
  deriving stock (Show, Eq)

mkPreparedSource :: FilePath -> FilePath -> Text -> PreparedSource
mkPreparedSource bundleDir textPath sourceText =
  let rawLns = zip [1 ..] (splitSourceLines sourceText)
   in PreparedSource
        { bundleDir = bundleDir
        , textPath = textPath
        , rawLines = rawLns
        , rawNorm = buildNormalizedSource rawLns
        , decolNorm = Nothing
        }

data CachedBundle
  = BundleMissing
  | BundleNoExtracted
  | BundlePathEscapes
  | BundleReady !PreparedSource
  deriving stock (Show, Eq)

type SourceCache = Map Text CachedBundle

-- ---------------------------------------------------------------------------
-- Text Normalization & Offset Indexing
-- ---------------------------------------------------------------------------

normalizeNewlines :: Text -> Text
normalizeNewlines = T.replace "\r" "\n" . T.replace "\r\n" "\n"

splitSourceLines :: Text -> [Text]
splitSourceLines = T.splitOn "\n" . normalizeNewlines

isWordChar :: Char -> Bool
isWordChar c = isAlphaNum c || c == '_'

isAsciiAlphaNum :: Char -> Bool
isAsciiAlphaNum c = isAscii c && isAlphaNum c

normChar :: Char -> Char
normChar c = case c of
  '‘' -> '\''
  '’' -> '\''
  '‚' -> '\''
  '`' -> '\''
  '“' -> '"'
  '”' -> '"'
  '„' -> '"'
  '«' -> '"'
  '»' -> '"'
  '—' -> '-'
  '–' -> '-'
  '−' -> '-'
  '\x00a0' -> ' '
  '\x200b' -> ' '
  '\x202f' -> ' '
  '\x200a' -> ' '
  _ -> c

needsCharNorm :: Char -> Bool
needsCharNorm c = normChar c /= c

unescapeMd :: Text -> Text
unescapeMd t
  | not ('\\' `T.elem` t) = t
  | otherwise = TL.toStrict . TB.toLazyText $ go t
  where
    go txt = case T.breakOn "\\" txt of
      (before, rest) ->
        case T.uncons rest of
          Nothing -> TB.fromText before
          Just (_, afterBs) ->
            case T.uncons afterBs of
              Just (c, tailTxt)
                | c `elem` ("*_~[]" :: String) ->
                    TB.fromText before <> TB.singleton c <> go tailTxt
              _ ->
                TB.fromText before <> TB.singleton '\\' <> go afterBs

-- | Expand Unicode Latin typographic ligatures (U+FB00–U+FB06) to ASCII.
expandLigatures :: Text -> Text
expandLigatures txt
  | not (T.any isLigatureChar txt) = txt
  | otherwise = TL.toStrict . TB.toLazyText $ T.foldl' step mempty txt
  where
    isLigatureChar c = c >= '\xfb00' && c <= '\xfb06'
    step bld c = case c of
      '\xfb00' -> bld <> TB.fromText "ff"
      '\xfb01' -> bld <> TB.fromText "fi"
      '\xfb02' -> bld <> TB.fromText "fl"
      '\xfb03' -> bld <> TB.fromText "ffi"
      '\xfb04' -> bld <> TB.fromText "ffl"
      '\xfb05' -> bld <> TB.fromText "ft"
      '\xfb06' -> bld <> TB.fromText "st"
      _ -> bld <> TB.singleton c

prepLine :: (Int, Text) -> (Int, Text)
prepLine (ln, txt) =
  let cNorm = if T.any needsCharNorm txt then T.map normChar txt else txt
   in (ln, unescapeMd (expandLigatures cNorm))

data StreamPos = StreamPos
  { curLine :: !Int
  , curText :: !Text
  , atNewline :: !Bool
  , restLines :: ![(Int, Text)]
  }

mkStreamPos :: [(Int, Text)] -> Maybe StreamPos
mkStreamPos [] = Nothing
mkStreamPos ((ln, txt) : rest) =
  Just StreamPos{curLine = ln, curText = txt, atNewline = False, restLines = rest}

unconsStream :: StreamPos -> Maybe (Int, Char, StreamPos)
unconsStream pos
  | pos.atNewline =
      Just (pos.curLine, '\n', pos{atNewline = False})
  | Just (c, txt') <- T.uncons pos.curText =
      Just (pos.curLine, c, pos{curText = txt'})
  | (ln', txt') : rest' <- pos.restLines =
      Just
        (pos.curLine, '\n', StreamPos{curLine = ln', curText = txt', atNewline = False, restLines = rest'})
  | otherwise = Nothing

-- | Check whether an underscore at the current position opens a valid
-- (?<!\w)_([^\s_]+(?:\s+[^\s_]+)*)_(?!\w) span, returning the inner char count.
findClosingEmphasis :: StreamPos -> Maybe Int
findClosingEmphasis = go 0 True
  where
    go !count !prevWasSpace !pos =
      case unconsStream pos of
        Nothing -> Nothing
        Just (_, c, pos')
          | c == '_' ->
              if count > 0 && not prevWasSpace && not nextIsWord
                then Just count
                else Nothing
          | count == 0 && isSpace c ->
              Nothing
          | otherwise ->
              go (count + 1) (isSpace c) pos'
          where
            nextIsWord = case unconsStream pos' of
              Just (_, nc, _) -> isWordChar nc
              Nothing -> False

-- | Normalize lines in a single pass while recording (normCharOffset, origLineNum)
-- transitions for O(log L) line lookup.
buildNormalizedSource :: [(Int, Text)] -> NormalizedSource
buildNormalizedSource inputLines =
  let prepped = map prepLine inputLines
      (builder, _, revOffs, revLines) = case mkStreamPos prepped of
        Nothing -> (mempty, 0, [], [])
        Just s0 -> loop s0 False False False Nothing 0 0 mempty [] []
      outText = TL.toStrict (TB.toLazyText builder)
   in NormalizedSource
        { normText = outText
        , normLower = T.toLower outText
        , lineOffsets = U.fromList (reverse revOffs)
        , lineNumbers = U.fromList (reverse revLines)
        }
  where
    loop
      :: StreamPos
      -> Bool -- prevWasWord
      -> Bool -- emittedAny
      -> Bool -- pendingSpace
      -> Maybe Int -- countdown to closing emphasis '_'
      -> Int -- lastRecordedLine
      -> Int -- normOffset
      -> TB.Builder
      -> [Int]
      -> [Int]
      -> (TB.Builder, Int, [Int], [Int])
    loop !pos !prevWord !emitted !pendSpace !mEmph !lastRec !off !bld !offs !lns =
      case unconsStream pos of
        Nothing -> (bld, off, offs, lns)
        Just (ln, rawC, nextPos) ->
          let (emitC, nextEmph) = case mEmph of
                Just 0 -> ('*', Nothing)
                Just k -> (rawC, Just (k - 1))
                Nothing
                  | rawC == '_' && not prevWord ->
                      case findClosingEmphasis nextPos of
                        Just spanLen -> ('*', Just spanLen)
                        Nothing -> ('_', Nothing)
                  | otherwise -> (rawC, Nothing)
              wordNow = isWordChar emitC
           in if isSpace emitC
                then loop nextPos wordNow emitted True nextEmph lastRec off bld offs lns
                else
                  let (bld', off') =
                        if emitted && pendSpace
                          then (bld <> TB.singleton ' ', off + 1)
                          else (bld, off)
                      (offs', lns', lastRec') =
                        if ln /= lastRec
                          then (off' : offs, ln : lns, ln)
                          else (offs, lns, lastRec)
                   in loop
                        nextPos
                        wordNow
                        True
                        False
                        nextEmph
                        lastRec'
                        (off' + 1)
                        (bld' <> TB.singleton emitC)
                        offs'
                        lns'

normalizeText :: Text -> Text
normalizeText txt =
  let ns = buildNormalizedSource (zip [1 ..] (splitSourceLines txt))
   in ns.normText

lookupLineAt :: NormalizedSource -> Int -> Maybe Int
lookupLineAt ns pos
  | U.null ns.lineOffsets || pos < 0 = Nothing
  | otherwise = go 0 (U.length ns.lineOffsets - 1) Nothing
  where
    go !lo !hi !best
      | lo > hi = fmap (ns.lineNumbers U.!) best
      | otherwise =
          let mid = lo + (hi - lo) `div` 2
              off = ns.lineOffsets U.! mid
           in if off <= pos
                then go (mid + 1) hi (Just mid)
                else go lo (mid - 1) best

-- ---------------------------------------------------------------------------
-- Decolumnization (pdftotext -layout two-column de-interleaving)
-- ---------------------------------------------------------------------------

-- | Split tagged lines on '\x0c' page boundaries while keeping original line numbers.
splitIntoPages :: [(Int, Text)] -> [[(Int, Text)]]
splitIntoPages = finishPage [] []
  where
    finishPage accPages curPage [] =
      reverse (reverse curPage : accPages)
    finishPage accPages curPage ((ln, txt) : rest) =
      case T.splitOn "\x0c" txt of
        [] ->
          finishPage accPages ((ln, txt) : curPage) rest
        [single] ->
          finishPage accPages ((ln, single) : curPage) rest
        (firstPart : moreParts) ->
          let closedPage = reverse ((ln, firstPart) : curPage)
              (midPages, lastPart) = case reverse moreParts of
                (lp : revMids) -> (map (\p -> [(ln, p)]) (reverse revMids), lp)
                [] -> ([], "")
              accPages' = reverse midPages ++ (closedPage : accPages)
           in finishPage accPages' [(ln, lastPart)] rest

-- | Find starting indices of all runs of >= 3 spaces in a line.
findSpaceRunStarts :: Text -> [Int]
findSpaceRunStarts = go 0
  where
    go !idx txt
      | T.null txt = []
      | otherwise =
          let (nonSpaces, rest) = T.span (/= ' ') txt
              idx1 = idx + T.length nonSpaces
              (spaces, rest2) = T.span (== ' ') rest
              spLen = T.length spaces
              idx2 = idx1 + spLen
           in if spLen >= 3
                then idx1 : go idx2 rest2
                else go idx2 rest2

decolumnizeLines :: [(Int, Text)] -> [(Int, Text)]
decolumnizeLines taggedLines =
  concatMap decolumnizePage (splitIntoPages taggedLines)
  where
    decolumnizePage :: [(Int, Text)] -> [(Int, Text)]
    decolumnizePage pageLines
      | length pageLines < 5 = pageLines
      | null gutterCandidates = pageLines
      | Nothing <- bestPos = pageLines
      | fromIntegral maxC < fromIntegral (length pageLines) * (0.18 :: Double) = pageLines
      | Just bp <- bestPos =
          let splitLine (ln, line) =
                let sliceStart = max 0 (bp - 10)
                    sliceEnd = min (T.length line) (bp + 15)
                    slice = T.take (sliceEnd - sliceStart) (T.drop sliceStart line)
                 in case findSpaceRunStarts slice of
                      (mStart : _) ->
                        let actualSplit = max 0 (bp - 8) + mStart
                         in ( (ln, T.stripEnd (T.take actualSplit line))
                            , (ln, T.strip (T.drop actualSplit line))
                            )
                      [] ->
                        ((ln, T.stripEnd line), (ln, ""))
              (leftCol, rightCol) = unzip (map splitLine pageLines)
              lastLn = fst (last pageLines)
           in leftCol ++ [(lastLn, "")] ++ rightCol
      where
        gutterCandidates =
          [ idx
          | (_, line) <- pageLines
          , T.length line > 50
          , idx <- findSpaceRunStarts line
          , idx >= 30 && idx <= 80
          ]
        counts :: Map Int Int
        counts = foldl' (\m k -> Map.insertWith (+) k 1 m) Map.empty gutterCandidates
        scorePos pos =
          sum [Map.findWithDefault 0 p counts | p <- [pos - 3 .. pos + 3]]
        (bestPos, maxC) =
          foldl'
            ( \(bp, mc) pos ->
                let c = scorePos pos
                 in if c > mc then (Just pos, c) else (bp, mc)
            )
            (Nothing, 0)
            [30 .. 85]

-- ---------------------------------------------------------------------------
-- Megaparsec Parsers (Footnotes, Quote Segments, Locator Links)
-- ---------------------------------------------------------------------------

pEllipsis :: Parser ()
pEllipsis =
  try (void (char '[' *> hspace *> (string "..." <|> string "…") *> hspace *> char ']'))
    <|> void (string "..." <|> string "…")

pQuoteSegmentsRaw :: Parser [Text]
pQuoteSegmentsRaw = go [] "" <* eof
  where
    go acc cur = do
      done <- optional eof
      case done of
        Just () -> pure (reverse (cur : acc))
        Nothing -> do
          mEll <- optional (try pEllipsis)
          case mEll of
            Just () -> go (cur : acc) ""
            Nothing -> do
              chunk <-
                takeWhile1P Nothing (\c -> c /= '[' && c /= '.' && c /= '…')
                  <|> (T.singleton <$> anySingle)
              go acc (cur <> chunk)

splitQuoteSegments :: Text -> [Text]
splitQuoteSegments quoteTxt =
  let rawSegs = fromMaybe [quoteTxt] (parseMaybe pQuoteSegmentsRaw quoteTxt)
   in filter (not . T.null) (map normalizeText rawSegs)

pAutoLinkBody :: Parser ()
pAutoLinkBody = do
  _ <- char '['
  fileName <- takeWhile1P Nothing (\c -> c /= '#' && c /= ']' && c /= '[' && c /= '\n')
  let ext = T.toLower (T.takeWhileEnd (/= '.') fileName)
  guard ('.' `T.elem` fileName && ext `elem` ["md", "txt", "yaml"])
  _ <- string "#L"
  _ <- takeWhile1P Nothing isDigit
  _ <- optional (string "-L" *> takeWhile1P Nothing isDigit)
  _ <- string "]("
  _ <- takeWhile1P Nothing (\c -> c /= ')' && c /= '\n')
  _ <- char ')'
  pure ()

pVaultLink :: Parser ()
pVaultLink = do
  hspace
  try (char '(' *> pAutoLinkBody <* char ')') <|> pAutoLinkBody

pStripVaultLinks :: Parser Text
pStripVaultLinks =
  T.strip . T.concat <$> many (try ("" <$ pVaultLink) <|> (T.singleton <$> anySingle)) <* eof

formatLocator :: Maybe Text -> Text -> Text
formatLocator Nothing linkStr = linkStr
formatLocator (Just existing) linkStr =
  let cleaned = fromMaybe (T.strip existing) (parseMaybe pStripVaultLinks existing)
   in if T.null cleaned
        then linkStr
        else cleaned <> " (" <> linkStr <> ")"

pFootnoteHeader :: Parser (Int, Text, Text)
pFootnoteHeader = do
  pos <- getSourcePos
  let ln = unPos (sourceLine pos)
  _ <- string "[^"
  fnId <- takeWhile1P (Just "footnote id") (\c -> isAsciiAlphaNum c || c == '_' || c == '-')
  _ <- string "]:"
  hspace
  firstContent <- T.strip <$> takeWhileP Nothing (/= '\n')
  _ <- optional eol
  pure (ln, fnId, firstContent)

pContinuationLine :: Parser Text
pContinuationLine =
  try pBlankContinuation <|> pIndentedContinuation
  where
    pBlankContinuation = do
      hspace
      _ <- eol
      lookAhead (void (string "    ") <|> void (char '\t'))
      pure ""

    pIndentedContinuation = do
      void (string "    ") <|> void (char '\t') <|> void (string "  ")
      content <- T.strip <$> takeWhileP Nothing (/= '\n')
      _ <- optional eol
      pure content

pFootnote :: FilePath -> Parser CitationFootnote
pFootnote docPath = do
  (ln, fnId, firstContent) <- pFootnoteHeader
  contLines <- many (try pContinuationLine)
  let blockLines = ([firstContent | not (T.null firstContent)]) ++ contLines
  pure (buildFootnoteFromBlock docPath ln fnId blockLines)

pNonFootnoteLine :: Parser ()
pNonFootnoteLine = do
  notFollowedBy eof
  _ <- takeWhileP Nothing (/= '\n')
  _ <- optional eol
  pure ()

pMarkdownFootnotes :: FilePath -> Parser [CitationFootnote]
pMarkdownFootnotes docPath =
  catMaybes <$> many (try (Just <$> pFootnote docPath) <|> (Nothing <$ pNonFootnoteLine)) <* eof

parseMarkdownFootnotes :: FilePath -> Text -> [CitationFootnote]
parseMarkdownFootnotes docPath content =
  case runParser (pMarkdownFootnotes docPath) docPath (normalizeNewlines content) of
    Left _ -> []
    Right fns -> fns

sidecarPathFor :: FilePath -> FilePath
sidecarPathFor docPath
  | map toLower (takeExtension docPath) == ".md" =
      dropExtension docPath <> ".citations.yaml"
  | otherwise = docPath <> ".citations.yaml"

valueToNonEmptyString :: Value -> Maybe Text
valueToNonEmptyString (String s)
  | not (T.null s) = Just s
valueToNonEmptyString _ = Nothing

collectTopLevelYamlKeyLines :: Text -> (Map Text Int, Maybe Text)
collectTopLevelYamlKeyLines normContent =
  go (zip [1 ..] (T.splitOn "\n" normContent)) Map.empty Nothing
  where
    go [] acc dupErr = (acc, dupErr)
    go ((ln, line) : rest) acc dupErr
      | T.null line = go rest acc dupErr
      | isSpace (T.head line) = go rest acc dupErr
      | T.head line == '#' = go rest acc dupErr
      | line == "---" || line == "..." || "--- " `T.isPrefixOf` line || "... " `T.isPrefixOf` line =
          go rest acc dupErr
      | Just keyName <- parseTopKeyName line =
          if Map.member keyName acc
            then
              let errMsg =
                    fromMaybe
                      ( "Duplicate citation key '"
                          <> keyName
                          <> "' at line "
                          <> T.pack (show ln)
                      )
                      dupErr
               in go rest acc (Just errMsg)
            else go rest (Map.insert keyName ln acc) dupErr
      | otherwise = go rest acc dupErr

parseTopKeyName :: Text -> Maybe Text
parseTopKeyName line
  | T.null line || isSpace (T.head line) || T.head line == '#' || T.head line == '-' = Nothing
  | otherwise = case T.breakOn ":" line of
      (rawKey, after)
        | not (T.null after) ->
            let rest = T.drop 1 after
                validRest = T.null rest || isSpace (T.head rest)
                k = stripOuterQuotes (T.strip rawKey)
             in if validRest && not (T.null k) then Just k else Nothing
        | otherwise -> Nothing

parseSidecarCitations :: FilePath -> Text -> Either Text [CitationFootnote]
parseSidecarCitations sidecarPath rawContent =
  let normContent = normalizeNewlines rawContent
      (topKeyLines, mDupErr) = collectTopLevelYamlKeyLines normContent
   in case mDupErr of
        Just dupErr ->
          Left ("Failed to parse citations sidecar '" <> T.pack (takeFileName sidecarPath) <> "': " <> dupErr)
        Nothing ->
          case Yaml.decodeEither' (TE.encodeUtf8 normContent) of
            Left err ->
              Left
                ( "Failed to parse citations sidecar '"
                    <> T.pack (takeFileName sidecarPath)
                    <> "': "
                    <> T.pack (Yaml.prettyPrintParseException err)
                )
            Right Null -> Right []
            Right (Object topObj) ->
              let entries = KM.toList topObj
                  orderedEntries =
                    sortOn (\(k, _) -> Map.findWithDefault maxBound (Key.toText k) topKeyLines) entries
               in mapM (toFootnote topKeyLines) orderedEntries
            Right _ ->
              Left
                ( "Citations sidecar '"
                    <> T.pack (takeFileName sidecarPath)
                    <> "' must be a YAML mapping of footnote-id -> citation object"
                )
  where
    toFootnote keyLines (k, val) =
      let fnId = Key.toText k
          ln = Map.findWithDefault 1 fnId keyLines
       in case val of
            Object obj ->
              let src = KM.lookup "source" obj >>= valueToNonEmptyString
                  loc = KM.lookup "locator" obj >>= valueToLocatorText
                  qt = KM.lookup "quote" obj >>= valueToNonEmptyString
                  eg = KM.lookup "epistemic_grade" obj >>= valueToLocatorText
                  st = fromMaybe "unverified" (KM.lookup "status" obj >>= valueToLocatorText)
               in Right
                    CitationFootnote
                      { footnoteId = fnId
                      , docPath = sidecarPath
                      , lineNum = ln
                      , source = src
                      , locator = loc
                      , quote = qt
                      , epistemicGrade = eg
                      , status = st
                      }
            _ ->
              Left
                ( "Sidecar entry '"
                    <> fnId
                    <> "' (line "
                    <> T.pack (show ln)
                    <> ") must be a YAML mapping"
                )

isFootnoteIdChar :: Char -> Bool
isFootnoteIdChar c = isAsciiAlphaNum c || c == '_' || c == '-'

extractMarkdownCitationRefsWithLines :: Text -> [(Int, Text)]
extractMarkdownCitationRefsWithLines rawContent =
  let indexedLines = skipYamlFrontmatter (zip [1 ..] (T.splitOn "\n" (normalizeNewlines rawContent)))
   in reverse (go indexedLines Nothing False Set.empty [])
  where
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

    recordRefs :: Int -> [Text] -> Set Text -> [(Int, Text)] -> (Set Text, [(Int, Text)])
    recordRefs _ [] seen acc = (seen, acc)
    recordRefs ln (r : rs) seen acc
      | r `Set.member` seen = recordRefs ln rs seen acc
      | otherwise = recordRefs ln rs (Set.insert r seen) ((ln, r) : acc)

    go [] _ _ _ acc = acc
    go ((ln, line) : rest) mFence inDef seen acc =
      case mFence of
        Just fenceInfo ->
          let mFence' = if matchFenceClose fenceInfo line then Nothing else mFence
           in go rest mFence' False seen acc
        Nothing ->
          case matchFenceOpen line of
            Just fenceInfo -> go rest (Just fenceInfo) False seen acc
            Nothing
              | isDefStart line -> go rest Nothing True seen acc
              | inDef && isContLine rest line -> go rest Nothing True seen acc
              | otherwise ->
                  let refs = scanLineRefs line
                      (seen', acc') = recordRefs ln refs seen acc
                   in go rest Nothing False seen' acc'

extractMarkdownCitationRefs :: Text -> [Text]
extractMarkdownCitationRefs = map snd . extractMarkdownCitationRefsWithLines

valueToLocatorText :: Value -> Maybe Text
valueToLocatorText Null = Nothing
valueToLocatorText (String s)
  | T.null s = Nothing
  | otherwise = Just s
valueToLocatorText other =
  let rendered = T.strip (TE.decodeUtf8 (Yaml.encode other))
   in if T.null rendered then Nothing else Just rendered

stripOuterQuotes :: Text -> Text
stripOuterQuotes t =
  let s = T.strip t
   in case (T.uncons s, T.unsnoc s) of
        (Just ('"', _), Just (_, '"')) | T.length s >= 2 -> T.drop 1 (T.dropEnd 1 s)
        (Just ('\'', _), Just (_, '\'')) | T.length s >= 2 -> T.drop 1 (T.dropEnd 1 s)
        _ -> s

buildFootnoteFromBlock :: FilePath -> Int -> Text -> [Text] -> CitationFootnote
buildFootnoteFromBlock docPath ln fnId blockLines =
  let rawBlock = T.intercalate "\n" blockLines
      yamlParsed = case Yaml.decodeEither' (TE.encodeUtf8 rawBlock) of
        Right (Object obj) ->
          let src = case KM.lookup "source" obj of
                Just (String s) -> Just s
                _ -> Nothing
              loc = KM.lookup "locator" obj >>= valueToLocatorText
              qt = case KM.lookup "quote" obj of
                Just (String s) -> Just s
                _ -> Nothing
              st = fromMaybe "unverified" (KM.lookup "status" obj >>= valueToLocatorText)
           in (src, loc, qt, st)
        _ -> (Nothing, Nothing, Nothing, "unverified")

      (finalSrc, finalLoc, finalQt, finalSt) =
        case yamlParsed of
          (Nothing, _, _, _)
            | "source:" `T.isInfixOf` rawBlock ->
                fallbackParse blockLines yamlParsed
          _ -> yamlParsed
   in CitationFootnote
        { footnoteId = fnId
        , docPath = docPath
        , lineNum = ln
        , source = finalSrc
        , locator = finalLoc
        , quote = finalQt
        , epistemicGrade = Nothing
        , status = finalSt
        }
  where
    fallbackParse [] acc = acc
    fallbackParse (bLine : rest) (s, l, q, st)
      | Just val <- T.stripPrefix "source:" bLine =
          fallbackParse rest (Just (T.strip val), l, q, st)
      | Just val <- T.stripPrefix "locator:" bLine =
          fallbackParse rest (s, Just (stripOuterQuotes val), q, st)
      | Just val <- T.stripPrefix "quote:" bLine =
          fallbackParse rest (s, l, Just (stripOuterQuotes val), st)
      | Just val <- T.stripPrefix "status:" bLine =
          fallbackParse rest (s, l, q, T.strip val)
      | otherwise = fallbackParse rest (s, l, q, st)

-- ---------------------------------------------------------------------------
-- Matching Quotes Against Normalized Sources
-- ---------------------------------------------------------------------------

matchSegmentsInNormalized
  :: [Text] -> NormalizedSource -> Either FailureReason (Maybe Int, Maybe Int)
matchSegmentsInNormalized [] _ = Left EmptyQuoteSegments
matchSegmentsInNormalized segments ns =
  go 1 (length segments) 0 ns.normText Nothing 0 segments
  where
    go _ _ _ _ mFirstStart lastEnd [] =
      let startLn = mFirstStart >>= lookupLineAt ns
          endLn = lookupLineAt ns (lastEnd - 1)
          finalStart = startLn <|> endLn
          finalEnd = endLn <|> startLn
       in Right (finalStart, finalEnd)
    go !idx !total !baseOff !remTxt !mFirstStart !_ (seg : rest) =
      case T.breakOn seg remTxt of
        (before, after)
          | T.null after ->
              let lowerSeg = T.toLower seg
                  remLower = T.drop baseOff ns.normLower
               in if lowerSeg `T.isInfixOf` remLower
                    then Left (CaseMismatch idx total seg)
                    else Left (SegmentNotFound idx total seg)
          | otherwise ->
              let matchStart = baseOff + T.length before
                  segLen = T.length seg
                  matchEnd = matchStart + segLen
                  mFirst' = Just (fromMaybe matchStart mFirstStart)
                  rem' = T.drop segLen after
               in go (idx + 1) total matchEnd rem' mFirst' matchEnd rest

matchQuoteInSource :: Text -> PreparedSource -> (Either Text (Maybe Int, Maybe Int), PreparedSource)
matchQuoteInSource quoteTxt prep =
  let segments = splitQuoteSegments quoteTxt
   in if null segments
        then (Left (formatFailureReason EmptyQuoteSegments), prep)
        else case matchSegmentsInNormalized segments prep.rawNorm of
          Right linesPair -> (Right linesPair, prep)
          Left _ ->
            let decol = fromMaybe (buildNormalizedSource (decolumnizeLines prep.rawLines)) prep.decolNorm
                prep' = prep{decolNorm = Just decol}
             in case matchSegmentsInNormalized segments decol of
                  Right linesPair -> (Right linesPair, prep')
                  Left secondErr -> (Left (formatFailureReason secondErr), prep')

-- ---------------------------------------------------------------------------
-- Source Vault Resolution & Caching
-- ---------------------------------------------------------------------------

findSourceBundle :: FilePath -> Text -> IO (Maybe FilePath)
findSourceBundle sourcesRoot slug = go ["verisimilitude", "ludology", "ephemera"]
  where
    slugStr = T.unpack slug
    go [] = pure Nothing
    go (t : ts) = do
      let candidate = sourcesRoot </> t </> slugStr
      isDir <- doesDirectoryExist candidate
      if isDir then pure (Just candidate) else go ts

readSourceExtractedText :: FilePath -> IO (Maybe (FilePath, Text))
readSourceExtractedText bundlePath = go ["extracted.md", "extracted.txt", "source.md", "source.txt"]
  where
    go [] = pure Nothing
    go (c : cs) = do
      let candPath = bundlePath </> c
      exists <- doesFileExist candPath
      if not exists
        then go cs
        else do
          sz <- getFileSize candPath
          if sz <= 0
            then go cs
            else do
              bytes <- BS.readFile candPath
              pure (Just (candPath, TE.decodeUtf8With lenientDecode bytes))

isFilePathSource :: Text -> Bool
isFilePathSource src =
  '/' `T.elem` src
    || any (`T.isSuffixOf` T.toLower src) [".md", ".txt", ".yaml"]

sourceCacheKey :: FilePath -> Text -> Text
sourceCacheKey docPath src
  | isFilePathSource src = T.pack (takeDirectory docPath) <> "\0" <> src
  | otherwise = src

resolveInternalSourcePath
  :: FilePath -> FilePath -> Text -> IO (Either CachedBundle FilePath)
resolveInternalSourcePath repoRoot docPath srcText = do
  let p = T.unpack srcText
  if isAbsolute p
    then pure (Left BundlePathEscapes)
    else do
      canonRoot <- canonicalizePath repoRoot
      let rootParts = splitDirectories canonRoot
          candidates =
            [ repoRoot </> p
            , repoRoot </> "design" </> p
            , takeDirectory docPath </> p
            ]
      tryCandidates rootParts False candidates
  where
    tryCandidates _ True [] = pure (Left BundlePathEscapes)
    tryCandidates _ False [] = pure (Left BundleMissing)
    tryCandidates rootParts sawEscape (cand : rest) = do
      exists <- doesFileExist cand
      if not exists
        then tryCandidates rootParts sawEscape rest
        else do
          canonCand <- canonicalizePath cand
          if not (rootParts `isPrefixOf` splitDirectories canonCand)
            then tryCandidates rootParts True rest
            else do
              sz <- getFileSize canonCand
              if sz <= 0
                then tryCandidates rootParts sawEscape rest
                else pure (Right (normalise cand))

loadOrGetSource
  :: FilePath -> FilePath -> FilePath -> Text -> SourceCache -> IO (Text, CachedBundle, SourceCache)
loadOrGetSource repoRoot sourcesRoot docPath slug cache =
  let cacheKey = sourceCacheKey docPath slug
   in case Map.lookup cacheKey cache of
        Just entry -> pure (cacheKey, entry, cache)
        Nothing
          | isFilePathSource slug -> do
              res <- resolveInternalSourcePath repoRoot docPath slug
              case res of
                Left errBundle ->
                  pure (cacheKey, errBundle, Map.insert cacheKey errBundle cache)
                Right resolvedPath -> do
                  bytes <- BS.readFile resolvedPath
                  let sourceText = TE.decodeUtf8With lenientDecode bytes
                      entry = BundleReady (mkPreparedSource (takeDirectory resolvedPath) resolvedPath sourceText)
                  pure (cacheKey, entry, Map.insert cacheKey entry cache)
          | otherwise -> do
              mBundle <- findSourceBundle sourcesRoot slug
              case mBundle of
                Nothing ->
                  pure (cacheKey, BundleMissing, Map.insert cacheKey BundleMissing cache)
                Just bundleDir -> do
                  mExtracted <- readSourceExtractedText bundleDir
                  case mExtracted of
                    Nothing ->
                      pure (cacheKey, BundleNoExtracted, Map.insert cacheKey BundleNoExtracted cache)
                    Just (textPath, sourceText) -> do
                      let entry = BundleReady (mkPreparedSource bundleDir textPath sourceText)
                      pure (cacheKey, entry, Map.insert cacheKey entry cache)

-- ---------------------------------------------------------------------------
-- Path & Locator Updates
-- ---------------------------------------------------------------------------

-- | Compute a relative path from baseDir to targetPath (like Python's os.path.relpath).
relativePathTo :: FilePath -> FilePath -> FilePath
relativePathTo baseDir targetPath =
  let baseParts = splitClean baseDir
      targetParts = splitClean targetPath
      (remBase, remTarget) = dropCommonPrefix baseParts targetParts
      ups = replicate (length remBase) ".."
      relParts = ups ++ remTarget
   in if null relParts then "." else intercalateSlash relParts
  where
    splitClean p =
      filter (\s -> s /= "." && not (null s)) (splitDirectories (normalise p))

    dropCommonPrefix (x : xs) (y : ys)
      | x == y = dropCommonPrefix xs ys
    dropCommonPrefix xs ys = (xs, ys)

    intercalateSlash [] = ""
    intercalateSlash [x] = x
    intercalateSlash ("/" : xs) = "/" ++ intercalateSlash xs
    intercalateSlash (x : xs) = x ++ "/" ++ intercalateSlash xs

buildLocatorLink :: FilePath -> FilePath -> Maybe Int -> Maybe Int -> Text
buildLocatorLink docPath textPath mStart mEnd =
  let relPath = T.pack (relativePathTo (takeDirectory docPath) textPath)
      anchor = case mStart of
        Just s ->
          case mEnd of
            Just e | e /= s -> "#L" <> T.pack (show s) <> "-L" <> T.pack (show e)
            _ -> "#L" <> T.pack (show s)
        Nothing -> ""
      nameTxt = T.pack (takeFileName textPath)
   in "[" <> nameTxt <> anchor <> "](" <> relPath <> anchor <> ")"

escapeYamlDoubleQuoted :: Text -> Text
escapeYamlDoubleQuoted = T.concatMap escapeChar
  where
    escapeChar '\\' = "\\\\"
    escapeChar '"' = "\\\""
    escapeChar '\n' = "\\n"
    escapeChar '\r' = "\\r"
    escapeChar '\t' = "\\t"
    escapeChar c = T.singleton c

pFootnoteIdPrefix :: Parser Text
pFootnoteIdPrefix =
  string "[^"
    *> takeWhile1P Nothing (\c -> isAsciiAlphaNum c || c == '_' || c == '-')
    <* string "]:"
    <* takeWhileP Nothing (const True)

pIndentedKey :: Text -> Parser Text
pIndentedKey key = do
  indent <- takeWhileP Nothing (\c -> c == ' ' || c == '\t')
  _ <- string key
  _ <- takeWhileP Nothing (const True)
  pure indent

updateDocumentLocatorsInFile :: FilePath -> Map Text Text -> IO Int
updateDocumentLocatorsInFile docPath updates
  | Map.null updates = pure 0
  | otherwise = do
      exists <- doesFileExist docPath
      if not exists
        then pure 0
        else do
          bytes <- BS.readFile docPath
          let content = TE.decodeUtf8With lenientDecode bytes
              rawLines = T.splitOn "\n" (normalizeNewlines content)
              vec0 = V.fromList rawLines
              (updatedVec, count) = applyUpdates vec0 0 0
          if count > 0
            then do
              let newContent = T.intercalate "\n" (V.toList updatedVec)
              BS.writeFile docPath (TE.encodeUtf8 newContent)
              pure count
            else pure 0
  where
    isContinuationBlockLine :: V.Vector Text -> Int -> Maybe Bool
    isContinuationBlockLine vec idx
      | idx >= V.length vec = Nothing
      | T.null (T.strip line) =
          if idx + 1 < V.length vec
            && ( "    " `T.isPrefixOf` (vec V.! (idx + 1))
                   || "\t" `T.isPrefixOf` (vec V.! (idx + 1))
               )
            then Just True
            else Nothing
      | "    " `T.isPrefixOf` line || "\t" `T.isPrefixOf` line || "  " `T.isPrefixOf` line =
          Just True
      | otherwise = Nothing
      where
        line = vec V.! idx

    findBlockEnd :: V.Vector Text -> Int -> Int
    findBlockEnd vec idx = case isContinuationBlockLine vec idx of
      Just True -> findBlockEnd vec (idx + 1)
      _ -> idx

    findFieldIndices :: V.Vector Text -> Int -> Int -> (Maybe (Int, Text), Maybe (Int, Text))
    findFieldIndices vec startI endI = go startI Nothing
      where
        go j mSource
          | j >= endI = (Nothing, mSource)
          | Just indent <- parseMaybe (pIndentedKey "locator:") (vec V.! j) =
              (Just (j, indent), mSource)
          | Just indent <- parseMaybe (pIndentedKey "source:") (vec V.! j) =
              go (j + 1) (Just (j, indent))
          | otherwise = go (j + 1) mSource

    insertAt :: Int -> a -> V.Vector a -> V.Vector a
    insertAt idx x v =
      let (before, after) = V.splitAt idx v
       in before V.++ V.singleton x V.++ after

    applyUpdates :: V.Vector Text -> Int -> Int -> (V.Vector Text, Int)
    applyUpdates vec i !cnt
      | i >= V.length vec = (vec, cnt)
      | Just fnId <- parseMaybe pFootnoteIdPrefix (vec V.! i)
      , Just newLoc <- Map.lookup fnId updates =
          let startI = i + 1
              endI = findBlockEnd vec startI
              (mLoc, mSource) = findFieldIndices vec startI endI
              escLoc = escapeYamlDoubleQuoted newLoc
           in case mLoc of
                Just (locIdx, indent) ->
                  let newLine = indent <> "locator: \"" <> escLoc <> "\""
                   in if vec V.! locIdx /= newLine
                        then applyUpdates (vec V.// [(locIdx, newLine)]) (i + 1) (cnt + 1)
                        else applyUpdates vec (i + 1) cnt
                Nothing -> case mSource of
                  Just (srcIdx, indent) ->
                    let newLine = indent <> "locator: \"" <> escLoc <> "\""
                     in applyUpdates (insertAt (srcIdx + 1) newLine vec) (i + 1) (cnt + 1)
                  Nothing -> applyUpdates vec (i + 1) cnt
      | otherwise = applyUpdates vec (i + 1) cnt

updateSidecarLocatorsInFile :: FilePath -> Map Text Text -> IO Int
updateSidecarLocatorsInFile sidecarPath updates
  | Map.null updates = pure 0
  | otherwise = do
      exists <- doesFileExist sidecarPath
      if not exists
        then pure 0
        else do
          bytes <- BS.readFile sidecarPath
          let content = TE.decodeUtf8With lenientDecode bytes
              rawLines = T.splitOn "\n" (normalizeNewlines content)
              vec0 = V.fromList rawLines
              (updatedVec, count) = applyUpdates vec0 0 0
          if count > 0
            then do
              let newContent = T.intercalate "\n" (V.toList updatedVec)
              BS.writeFile sidecarPath (TE.encodeUtf8 newContent)
              pure count
            else pure 0
  where
    isYamlChildLine :: Text -> Bool
    isYamlChildLine line =
      T.null (T.strip line)
        || "#" `T.isPrefixOf` T.stripStart line
        || " " `T.isPrefixOf` line
        || "\t" `T.isPrefixOf` line

    findYamlBlockEnd :: V.Vector Text -> Int -> Int
    findYamlBlockEnd vec idx
      | idx >= V.length vec = idx
      | isYamlChildLine (vec V.! idx) = findYamlBlockEnd vec (idx + 1)
      | otherwise = idx

    findFieldIndent :: V.Vector Text -> Int -> Int -> Maybe Text
    findFieldIndent vec j endI
      | j >= endI = Nothing
      | T.null (T.strip line) || "#" `T.isPrefixOf` T.stripStart line =
          findFieldIndent vec (j + 1) endI
      | otherwise = Just (T.takeWhile (\c -> c == ' ' || c == '\t') line)
      where
        line = vec V.! j

    matchFieldAtIndent :: Text -> Text -> Text -> Bool
    matchFieldAtIndent targetIndent key line =
      case T.stripPrefix targetIndent line of
        Just afterIndent ->
          case T.stripPrefix key afterIndent of
            Just rest -> T.null rest || isSpace (T.head rest)
            Nothing -> False
        Nothing -> False

    findYamlFieldIndices
      :: V.Vector Text -> Int -> Int -> Text -> (Maybe Int, Maybe Int)
    findYamlFieldIndices vec startI endI fieldIndent = go startI Nothing
      where
        go j mSource
          | j >= endI = (Nothing, mSource)
          | matchFieldAtIndent fieldIndent "locator:" (vec V.! j) =
              (Just j, mSource)
          | matchFieldAtIndent fieldIndent "source:" (vec V.! j) =
              go (j + 1) (Just j)
          | otherwise = go (j + 1) mSource

    insertAt :: Int -> a -> V.Vector a -> V.Vector a
    insertAt idx x v =
      let (before, after) = V.splitAt idx v
       in before V.++ V.singleton x V.++ after

    applyUpdates :: V.Vector Text -> Int -> Int -> (V.Vector Text, Int)
    applyUpdates vec i !cnt
      | i >= V.length vec = (vec, cnt)
      | Just fnId <- parseTopKeyName (vec V.! i)
      , Just newLoc <- Map.lookup fnId updates =
          let startI = i + 1
              endI = findYamlBlockEnd vec startI
              escLoc = escapeYamlDoubleQuoted newLoc
           in case findFieldIndent vec startI endI of
                Nothing -> applyUpdates vec endI cnt
                Just fieldIndent ->
                  let (mLocIdx, mSrcIdx) = findYamlFieldIndices vec startI endI fieldIndent
                   in case mLocIdx of
                        Just locIdx ->
                          let newLine = fieldIndent <> "locator: \"" <> escLoc <> "\""
                           in if vec V.! locIdx /= newLine
                                then applyUpdates (vec V.// [(locIdx, newLine)]) endI (cnt + 1)
                                else applyUpdates vec endI cnt
                        Nothing -> case mSrcIdx of
                          Just srcIdx ->
                            let newLine = fieldIndent <> "locator: \"" <> escLoc <> "\""
                             in applyUpdates (insertAt (srcIdx + 1) newLine vec) (endI + 1) (cnt + 1)
                          Nothing -> applyUpdates vec endI cnt
      | otherwise = applyUpdates vec (i + 1) cnt

-- ---------------------------------------------------------------------------
-- Document Auditing
-- ---------------------------------------------------------------------------

auditDocument
  :: CitationAuditOptions -> FilePath -> SourceCache -> IO (DocumentAuditResult, SourceCache)
auditDocument opts docPath initCache = do
  bytes <- BS.readFile docPath
  let mdContent = TE.decodeUtf8With lenientDecode bytes
      inlineFootnotes = parseMarkdownFootnotes docPath mdContent
      refPairs = extractMarkdownCitationRefsWithLines mdContent
      refIdSet = Set.fromList (map snd refPairs)
      relDoc = relativePathTo opts.repoRoot docPath
      sidecarPath = sidecarPathFor docPath

  hasSidecar <- doesFileExist sidecarPath
  (mSidecarErr, sidecarFootnotes) <-
    if hasSidecar
      then do
        sBytes <- BS.readFile sidecarPath
        let sContent = TE.decodeUtf8With lenientDecode sBytes
        case parseSidecarCitations sidecarPath sContent of
          Left err -> pure (Just err, [])
          Right fns -> pure (Nothing, fns)
      else pure (Nothing, [])

  let inlineIdSet = Set.fromList (map (.footnoteId) inlineFootnotes)
      sidecarIdSet = Set.fromList (map (.footnoteId) sidecarFootnotes)
      allDefinedIds = Set.union inlineIdSet sidecarIdSet
      duplicateIds = Set.intersection inlineIdSet sidecarIdSet

      parseFailures =
        [ CitationFailure
            { footnote =
                CitationFootnote
                  { footnoteId = T.pack (takeFileName sidecarPath)
                  , docPath = sidecarPath
                  , lineNum = 1
                  , source = Nothing
                  , locator = Nothing
                  , quote = Nothing
                  , epistemicGrade = Nothing
                  , status = "unverified"
                  }
            , errorMsg = err
            }
        | Just err <- [mSidecarErr]
        ]

      danglingFailures =
        case mSidecarErr of
          Just _ -> []
          Nothing ->
            [ CitationFailure
                { footnote =
                    CitationFootnote
                      { footnoteId = refId
                      , docPath = docPath
                      , lineNum = refLn
                      , source = Nothing
                      , locator = Nothing
                      , quote = Nothing
                      , epistemicGrade = Nothing
                      , status = "unverified"
                      }
                , errorMsg =
                    "Dangling footnote reference '[^"
                      <> refId
                      <> "]' has no definition in document or .citations.yaml sidecar"
                }
            | (refLn, refId) <- refPairs
            , refId `Set.notMember` allDefinedIds
            ]

      taggedFootnotes =
        map (False,) inlineFootnotes ++ map (True,) sidecarFootnotes
      initialFailuresRev = reverse (parseFailures ++ danglingFailures)
      initialFailCount = length parseFailures + length danglingFailures

  (revPasses, revFailures, inlineUpdates, sidecarUpdates, finalCache, counts) <-
    go
      taggedFootnotes
      refIdSet
      duplicateIds
      initCache
      []
      initialFailuresRev
      Map.empty
      Map.empty
      (0, 0, initialFailCount, 0, 0)

  let passesList = reverse revPasses
      failuresList = reverse revFailures
      (sCnt, pCnt, fCnt, vCnt, uCnt) = counts

  writtenInline <-
    if opts.updateLocators && not (Map.null inlineUpdates)
      then updateDocumentLocatorsInFile docPath inlineUpdates
      else pure 0
  writtenSidecar <-
    if opts.updateLocators && not (Map.null sidecarUpdates)
      then updateSidecarLocatorsInFile sidecarPath sidecarUpdates
      else pure 0

  let totalWritten = writtenInline + writtenSidecar
      totalUpdatesNeeded = Map.size inlineUpdates + Map.size sidecarUpdates

  pure
    ( DocumentAuditResult
        { relFile = relDoc
        , docPath = docPath
        , totalFootnotes = length inlineFootnotes + length sidecarFootnotes
        , structuredCitations = sCnt
        , passed = pCnt
        , failed = fCnt
        , vetted = vCnt
        , unverified = uCnt
        , passes = passesList
        , failures = failuresList
        , locatorUpdatesNeeded = totalUpdatesNeeded
        , locatorUpdatesWritten = totalWritten
        }
    , finalCache
    )
  where
    go [] _ _ cache accP accF accInl accSc counts =
      pure (accP, accF, accInl, accSc, cache, counts)
    go ((fromSidecar, fn) : rest) refIdSet dupIds cache accP accF accInl accSc (sCnt, pCnt, fCnt, vCnt, uCnt)
      | not fromSidecar && not (isStructured fn) =
          go rest refIdSet dupIds cache accP accF accInl accSc (sCnt, pCnt, fCnt, vCnt, uCnt)
      | fromSidecar && fn.footnoteId `Set.member` dupIds =
          let sCnt' = sCnt + 1
              (vCnt', uCnt') = if isVetted fn then (vCnt + 1, uCnt) else (vCnt, uCnt + 1)
              err =
                "Duplicate citation definition '[^"
                  <> fn.footnoteId
                  <> "]' exists in both markdown and .citations.yaml sidecar"
              failEntry = CitationFailure{footnote = fn, errorMsg = err}
           in go
                rest
                refIdSet
                dupIds
                cache
                accP
                (failEntry : accF)
                accInl
                accSc
                (sCnt', pCnt, fCnt + 1, vCnt', uCnt')
      | fromSidecar && not (isStructured fn) =
          let sCnt' = sCnt + 1
              (vCnt', uCnt') = if isVetted fn then (vCnt + 1, uCnt) else (vCnt, uCnt + 1)
              err = "Sidecar citation entry is missing required 'source' or 'quote' field"
              failEntry = CitationFailure{footnote = fn, errorMsg = err}
           in go
                rest
                refIdSet
                dupIds
                cache
                accP
                (failEntry : accF)
                accInl
                accSc
                (sCnt', pCnt, fCnt + 1, vCnt', uCnt')
      | fromSidecar && fn.footnoteId `Set.notMember` refIdSet =
          let sCnt' = sCnt + 1
              (vCnt', uCnt') = if isVetted fn then (vCnt + 1, uCnt) else (vCnt, uCnt + 1)
              err =
                "Unused sidecar citation '"
                  <> fn.footnoteId
                  <> "' in "
                  <> T.pack (takeFileName fn.docPath)
                  <> " is not referenced by [^"
                  <> fn.footnoteId
                  <> "] in "
                  <> T.pack (takeFileName docPath)
              failEntry = CitationFailure{footnote = fn, errorMsg = err}
           in go
                rest
                refIdSet
                dupIds
                cache
                accP
                (failEntry : accF)
                accInl
                accSc
                (sCnt', pCnt, fCnt + 1, vCnt', uCnt')
      | otherwise = do
          let sCnt' = sCnt + 1
              (vCnt', uCnt') = if isVetted fn then (vCnt + 1, uCnt) else (vCnt, uCnt + 1)
              slug = fromMaybe "" fn.source
              qt = fromMaybe "" fn.quote
          (cacheKey, bundleStatus, cache') <-
            loadOrGetSource opts.repoRoot opts.sourcesRoot fn.docPath slug cache
          case bundleStatus of
            BundlePathEscapes ->
              let err = "Source path '" <> slug <> "' escapes repository root"
                  failEntry = CitationFailure{footnote = fn, errorMsg = err}
               in go
                    rest
                    refIdSet
                    dupIds
                    cache'
                    accP
                    (failEntry : accF)
                    accInl
                    accSc
                    (sCnt', pCnt, fCnt + 1, vCnt', uCnt')
            BundleMissing ->
              let err =
                    if isFilePathSource slug
                      then "Source file '" <> slug <> "' not found in repository"
                      else
                        "Source slug '"
                          <> slug
                          <> "' not found in vault (design/research/sources/*/"
                          <> slug
                          <> ")"
                  failEntry = CitationFailure{footnote = fn, errorMsg = err}
               in go
                    rest
                    refIdSet
                    dupIds
                    cache'
                    accP
                    (failEntry : accF)
                    accInl
                    accSc
                    (sCnt', pCnt, fCnt + 1, vCnt', uCnt')
            BundleNoExtracted ->
              let err = "No extracted text found in vault bundle '" <> slug <> "'"
                  failEntry = CitationFailure{footnote = fn, errorMsg = err}
               in go
                    rest
                    refIdSet
                    dupIds
                    cache'
                    accP
                    (failEntry : accF)
                    accInl
                    accSc
                    (sCnt', pCnt, fCnt + 1, vCnt', uCnt')
            BundleReady prep ->
              let (matchRes, prep') = matchQuoteInSource qt prep
                  cache'' = Map.insert cacheKey (BundleReady prep') cache'
               in case matchRes of
                    Left errMsg ->
                      let failEntry = CitationFailure{footnote = fn, errorMsg = errMsg}
                       in go
                            rest
                            refIdSet
                            dupIds
                            cache''
                            accP
                            (failEntry : accF)
                            accInl
                            accSc
                            (sCnt', pCnt, fCnt + 1, vCnt', uCnt')
                    Right (mStart, mEnd) ->
                      let linkStr = buildLocatorLink fn.docPath prep'.textPath mStart mEnd
                          targetLoc = formatLocator fn.locator linkStr
                          needsUpd = fn.locator /= Just targetLoc
                          (accInl', accSc') =
                            if needsUpd
                              then
                                if fromSidecar
                                  then (accInl, Map.insert fn.footnoteId targetLoc accSc)
                                  else (Map.insert fn.footnoteId targetLoc accInl, accSc)
                              else (accInl, accSc)
                          passEntry =
                            CitationPass
                              { footnote = fn
                              , sourceFile = takeFileName prep'.textPath
                              , sourcePath = prep'.textPath
                              , startLine = mStart
                              , endLine = mEnd
                              , linkStr = linkStr
                              , targetLocator = targetLoc
                              , needsLocatorUpdate = needsUpd
                              }
                       in go
                            rest
                            refIdSet
                            dupIds
                            cache''
                            (passEntry : accP)
                            accF
                            accInl'
                            accSc'
                            (sCnt', pCnt + 1, fCnt, vCnt', uCnt')

auditDocuments :: CitationAuditOptions -> [FilePath] -> IO [DocumentAuditResult]
auditDocuments opts docs = go (sort docs) Map.empty []
  where
    go [] _ acc = pure (reverse acc)
    go (d : ds) cache acc = do
      (res, cache') <- auditDocument opts d cache
      go ds cache' (res : acc)

-- ---------------------------------------------------------------------------
-- Source Resolution, Line Extraction, & Status Vetting Helpers
-- ---------------------------------------------------------------------------

data ResolvedCitationSource = ResolvedCitationSource
  { resolvedPath :: !FilePath
  , startLine :: !(Maybe Int)
  , endLine :: !(Maybe Int)
  }
  deriving stock (Show, Eq)

-- | Extract the first #Lstart(-Lend) anchor from a locator string.
extractLineRange :: Text -> Maybe (Int, Int)
extractLineRange = go
  where
    go t = case T.breakOn "#L" t of
      (_, rest)
        | T.null rest -> Nothing
        | otherwise ->
            let afterL = T.drop 2 rest
                (startDigits, afterStart) = T.span isDigit afterL
             in if T.null startDigits
                  then go afterL
                  else
                    let s = read (T.unpack startDigits) :: Int
                     in case T.stripPrefix "-L" afterStart of
                          Just afterDash ->
                            let (endDigits, _) = T.span isDigit afterDash
                             in if T.null endDigits
                                  then Just (s, s)
                                  else Just (s, read (T.unpack endDigits) :: Int)
                          Nothing -> Just (s, s)

-- | Resolve a citation's source file path and (start, end) line range.
resolveCitationSource
  :: FilePath -> FilePath -> FilePath -> CitationFootnote -> IO (Maybe ResolvedCitationSource)
resolveCitationSource repoRoot sourcesRoot docPath fn =
  case fn.source of
    Nothing -> pure Nothing
    Just slug -> do
      mPath <-
        if isFilePathSource slug
          then do
            res <- resolveInternalSourcePath repoRoot docPath slug
            pure $ case res of
              Right p -> Just p
              Left _ -> Nothing
          else do
            mBundle <- findSourceBundle sourcesRoot slug
            case mBundle of
              Nothing -> pure Nothing
              Just bDir -> fmap fst <$> readSourceExtractedText bDir
      case mPath of
        Nothing -> pure Nothing
        Just srcPath -> do
          case fn.locator >>= extractLineRange of
            Just (s, e) ->
              pure $
                Just
                  ResolvedCitationSource
                    { resolvedPath = srcPath
                    , startLine = Just s
                    , endLine = Just e
                    }
            Nothing -> do
              -- Fall back to matching the verbatim quote if no #L anchor is recorded yet
              (mStart, mEnd) <- case fn.quote of
                Nothing -> pure (Nothing, Nothing)
                Just qt -> do
                  bytes <- BS.readFile srcPath
                  let srcTxt = TE.decodeUtf8With lenientDecode bytes
                      prep = mkPreparedSource (takeDirectory srcPath) srcPath srcTxt
                  pure $ case fst (matchQuoteInSource qt prep) of
                    Right pair -> pair
                    Left _ -> (Nothing, Nothing)
              pure $
                Just
                  ResolvedCitationSource
                    { resolvedPath = srcPath
                    , startLine = mStart
                    , endLine = mEnd
                    }

-- | Load both inline and sidecar citations for a Markdown document.
-- The Bool tag is True for sidecar citations and False for inline footnotes.
loadAllDocumentCitations :: FilePath -> IO (Either Text [(Bool, CitationFootnote)])
loadAllDocumentCitations docPath = do
  exists <- doesFileExist docPath
  if not exists
    then pure (Left ("Document not found: " <> T.pack docPath))
    else do
      bytes <- BS.readFile docPath
      let mdContent = TE.decodeUtf8With lenientDecode bytes
          inlineFns = parseMarkdownFootnotes docPath mdContent
          scPath = sidecarPathFor docPath
      hasSc <- doesFileExist scPath
      if hasSc
        then do
          scBytes <- BS.readFile scPath
          let scContent = TE.decodeUtf8With lenientDecode scBytes
          case parseSidecarCitations scPath scContent of
            Left err -> pure (Left err)
            Right scFns -> pure (Right (map (True,) scFns ++ map (False,) inlineFns))
        else pure (Right (map (False,) inlineFns))

formatYamlStatusValue :: Text -> Text
formatYamlStatusValue raw =
  let trimmed = T.strip raw
   in if T.all (\c -> isAsciiAlphaNum c || c == '_' || c == '-') trimmed && not (T.null trimmed)
        then trimmed
        else "\"" <> escapeYamlDoubleQuoted trimmed <> "\""

-- | Surgically update the `status:` field for a single citation in a `.citations.yaml` sidecar.
updateSidecarStatusInFile :: FilePath -> Text -> Text -> IO Bool
updateSidecarStatusInFile sidecarPath targetId newStatus = do
  exists <- doesFileExist sidecarPath
  if not exists
    then pure False
    else do
      bytes <- BS.readFile sidecarPath
      let content = TE.decodeUtf8With lenientDecode bytes
          rawLines = T.splitOn "\n" (normalizeNewlines content)
          vec0 = V.fromList rawLines
          (updatedVec, changed) = applyStatusUpdate vec0 0
      if changed
        then do
          let newContent = T.intercalate "\n" (V.toList updatedVec)
          BS.writeFile sidecarPath (TE.encodeUtf8 newContent)
          pure True
        else pure False
  where
    isYamlChildLine :: Text -> Bool
    isYamlChildLine line =
      T.null (T.strip line)
        || "#" `T.isPrefixOf` T.stripStart line
        || " " `T.isPrefixOf` line
        || "\t" `T.isPrefixOf` line

    findYamlBlockEnd :: V.Vector Text -> Int -> Int
    findYamlBlockEnd vec idx
      | idx >= V.length vec = idx
      | isYamlChildLine (vec V.! idx) = findYamlBlockEnd vec (idx + 1)
      | otherwise = idx

    findFieldIndent :: V.Vector Text -> Int -> Int -> Maybe Text
    findFieldIndent vec j endI
      | j >= endI = Nothing
      | T.null (T.strip line) || "#" `T.isPrefixOf` T.stripStart line =
          findFieldIndent vec (j + 1) endI
      | otherwise = Just (T.takeWhile (\c -> c == ' ' || c == '\t') line)
      where
        line = vec V.! j

    matchFieldAtIndent :: Text -> Text -> Text -> Bool
    matchFieldAtIndent targetIndent key line =
      case T.stripPrefix targetIndent line of
        Just afterIndent ->
          case T.stripPrefix key afterIndent of
            Just rest -> T.null rest || isSpace (T.head rest)
            Nothing -> False
        Nothing -> False

    findStatusIdx :: V.Vector Text -> Int -> Int -> Text -> Maybe Int
    findStatusIdx vec j endI fieldIndent
      | j >= endI = Nothing
      | matchFieldAtIndent fieldIndent "status:" (vec V.! j) = Just j
      | otherwise = findStatusIdx vec (j + 1) endI fieldIndent

    findLastContentIdx :: V.Vector Text -> Int -> Int -> Int
    findLastContentIdx vec startI idx
      | idx <= startI = startI
      | T.null (T.strip (vec V.! (idx - 1))) = findLastContentIdx vec startI (idx - 1)
      | otherwise = idx

    insertAt :: Int -> a -> V.Vector a -> V.Vector a
    insertAt idx x v =
      let (before, after) = V.splitAt idx v
       in before V.++ V.singleton x V.++ after

    applyStatusUpdate :: V.Vector Text -> Int -> (V.Vector Text, Bool)
    applyStatusUpdate vec i
      | i >= V.length vec = (vec, False)
      | Just fnId <- parseTopKeyName (vec V.! i)
      , fnId == targetId =
          let startI = i + 1
              endI = findYamlBlockEnd vec startI
              statusVal = formatYamlStatusValue newStatus
           in case findFieldIndent vec startI endI of
                Nothing -> (vec, False)
                Just fieldIndent ->
                  let newLine = fieldIndent <> "status: " <> statusVal
                   in case findStatusIdx vec startI endI fieldIndent of
                        Just stIdx -> (vec V.// [(stIdx, newLine)], True)
                        Nothing ->
                          let insIdx = findLastContentIdx vec startI endI
                           in (insertAt insIdx newLine vec, True)
      | otherwise = applyStatusUpdate vec (i + 1)

-- | Surgically update the `status:` field for an inline `[^id]:` footnote in a Markdown file.
updateDocumentStatusInFile :: FilePath -> Text -> Text -> IO Bool
updateDocumentStatusInFile docPath targetId newStatus = do
  exists <- doesFileExist docPath
  if not exists
    then pure False
    else do
      bytes <- BS.readFile docPath
      let content = TE.decodeUtf8With lenientDecode bytes
          rawLines = T.splitOn "\n" (normalizeNewlines content)
          vec0 = V.fromList rawLines
          (updatedVec, changed) = applyStatusUpdate vec0 0
      if changed
        then do
          let newContent = T.intercalate "\n" (V.toList updatedVec)
          BS.writeFile docPath (TE.encodeUtf8 newContent)
          pure True
        else pure False
  where
    isContinuationBlockLine :: V.Vector Text -> Int -> Maybe Bool
    isContinuationBlockLine vec idx
      | idx >= V.length vec = Nothing
      | T.null (T.strip line) =
          if idx + 1 < V.length vec
            && ( "    " `T.isPrefixOf` (vec V.! (idx + 1))
                   || "\t" `T.isPrefixOf` (vec V.! (idx + 1))
               )
            then Just True
            else Nothing
      | "    " `T.isPrefixOf` line || "\t" `T.isPrefixOf` line || "  " `T.isPrefixOf` line =
          Just True
      | otherwise = Nothing
      where
        line = vec V.! idx

    findBlockEnd :: V.Vector Text -> Int -> Int
    findBlockEnd vec idx = case isContinuationBlockLine vec idx of
      Just True -> findBlockEnd vec (idx + 1)
      _ -> idx

    findStatusField :: V.Vector Text -> Int -> Int -> Maybe (Int, Text)
    findStatusField vec j endI
      | j >= endI = Nothing
      | Just indent <- parseMaybe (pIndentedKey "status:") (vec V.! j) = Just (j, indent)
      | otherwise = findStatusField vec (j + 1) endI

    findAnyIndent :: V.Vector Text -> Int -> Int -> Text
    findAnyIndent vec j endI
      | j >= endI = "    "
      | T.null (T.strip (vec V.! j)) = findAnyIndent vec (j + 1) endI
      | otherwise = T.takeWhile (\c -> c == ' ' || c == '\t') (vec V.! j)

    insertAt :: Int -> a -> V.Vector a -> V.Vector a
    insertAt idx x v =
      let (before, after) = V.splitAt idx v
       in before V.++ V.singleton x V.++ after

    applyStatusUpdate :: V.Vector Text -> Int -> (V.Vector Text, Bool)
    applyStatusUpdate vec i
      | i >= V.length vec = (vec, False)
      | Just fnId <- parseMaybe pFootnoteIdPrefix (vec V.! i)
      , fnId == targetId =
          let startI = i + 1
              endI = findBlockEnd vec startI
              statusVal = formatYamlStatusValue newStatus
           in case findStatusField vec startI endI of
                Just (stIdx, indent) ->
                  let newLine = indent <> "status: " <> statusVal
                   in (vec V.// [(stIdx, newLine)], True)
                Nothing ->
                  let indent = findAnyIndent vec startI endI
                      newLine = indent <> "status: " <> statusVal
                   in (insertAt endI newLine vec, True)
      | otherwise = applyStatusUpdate vec (i + 1)

-- | Update citation status in either the document's `.citations.yaml` sidecar or inline footnote.
setCitationStatus :: FilePath -> Text -> Text -> IO (Either Text FilePath)
setCitationStatus docPath fnId newStatus = do
  let scPath = sidecarPathFor docPath
  updatedSidecar <- updateSidecarStatusInFile scPath fnId newStatus
  if updatedSidecar
    then pure (Right scPath)
    else do
      updatedDoc <- updateDocumentStatusInFile docPath fnId newStatus
      if updatedDoc
        then pure (Right docPath)
        else
          pure
            ( Left
                ( "Citation '"
                    <> fnId
                    <> "' not found in "
                    <> T.pack (takeFileName docPath)
                    <> " or its .citations.yaml sidecar"
                )
            )
