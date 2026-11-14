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
  , formatLocator
  , buildLocatorLink
  , relativePathTo
  , matchQuoteInSource
  , updateDocumentLocatorsInFile
  , auditDocument
  , auditDocuments
  ) where

import Control.Monad (void)
import Data.Aeson (Value (..))
import Data.Aeson.KeyMap qualified as KM
import Data.ByteString qualified as BS
import Data.Char (isAlphaNum, isAscii, isAsciiLower, isDigit, isSpace)
import Data.List (sort)
import Data.Map.Strict (Map)
import Data.Map.Strict qualified as Map
import Data.Maybe (catMaybes, fromMaybe)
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
import System.Directory (doesDirectoryExist, doesFileExist, getFileSize)
import System.FilePath (normalise, splitDirectories, takeDirectory, takeFileName, (</>))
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

pVaultLink :: Parser ()
pVaultLink = do
  hspace
  _ <- optional (char '(')
  _ <- char '['
  _ <- string "extracted." <|> string "source."
  _ <- takeWhile1P Nothing (\c -> isAsciiLower c || isDigit c)
  _ <- string "#L"
  _ <- takeWhile1P Nothing isDigit
  _ <- optional (string "-L" *> takeWhile1P Nothing isDigit)
  _ <- string "]("
  _ <- takeWhile1P Nothing (/= ')')
  _ <- char ')'
  _ <- optional (char ')')
  pure ()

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

loadOrGetSource :: FilePath -> Text -> SourceCache -> IO (CachedBundle, SourceCache)
loadOrGetSource sourcesRoot slug cache =
  case Map.lookup slug cache of
    Just entry -> pure (entry, cache)
    Nothing -> do
      mBundle <- findSourceBundle sourcesRoot slug
      case mBundle of
        Nothing ->
          pure (BundleMissing, Map.insert slug BundleMissing cache)
        Just bundleDir -> do
          mExtracted <- readSourceExtractedText bundleDir
          case mExtracted of
            Nothing ->
              pure (BundleNoExtracted, Map.insert slug BundleNoExtracted cache)
            Just (textPath, sourceText) -> do
              let entry = BundleReady (mkPreparedSource bundleDir textPath sourceText)
              pure (entry, Map.insert slug entry cache)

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
           in case mLoc of
                Just (locIdx, indent) ->
                  let newLine = indent <> "locator: \"" <> newLoc <> "\""
                   in if vec V.! locIdx /= newLine
                        then applyUpdates (vec V.// [(locIdx, newLine)]) (i + 1) (cnt + 1)
                        else applyUpdates vec (i + 1) cnt
                Nothing -> case mSource of
                  Just (srcIdx, indent) ->
                    let newLine = indent <> "locator: \"" <> newLoc <> "\""
                     in applyUpdates (insertAt (srcIdx + 1) newLine vec) (i + 1) (cnt + 1)
                  Nothing -> applyUpdates vec (i + 1) cnt
      | otherwise = applyUpdates vec (i + 1) cnt

-- ---------------------------------------------------------------------------
-- Document Auditing
-- ---------------------------------------------------------------------------

auditDocument
  :: CitationAuditOptions -> FilePath -> SourceCache -> IO (DocumentAuditResult, SourceCache)
auditDocument opts docPath initCache = do
  bytes <- BS.readFile docPath
  let content = TE.decodeUtf8With lenientDecode bytes
      footnotes = parseMarkdownFootnotes docPath content
      relDoc = relativePathTo opts.repoRoot docPath

  (revPasses, revFailures, locUpdates, finalCache, counts) <-
    go footnotes initCache [] [] Map.empty (0, 0, 0, 0, 0)

  let passesList = reverse revPasses
      failuresList = reverse revFailures
      (sCnt, pCnt, fCnt, vCnt, uCnt) = counts

  written <-
    if opts.updateLocators && not (Map.null locUpdates)
      then updateDocumentLocatorsInFile docPath locUpdates
      else pure 0

  pure
    ( DocumentAuditResult
        { relFile = relDoc
        , docPath = docPath
        , totalFootnotes = length footnotes
        , structuredCitations = sCnt
        , passed = pCnt
        , failed = fCnt
        , vetted = vCnt
        , unverified = uCnt
        , passes = passesList
        , failures = failuresList
        , locatorUpdatesNeeded = Map.size locUpdates
        , locatorUpdatesWritten = written
        }
    , finalCache
    )
  where
    go [] cache accP accF accU counts =
      pure (accP, accF, accU, cache, counts)
    go (fn : rest) cache accP accF accU (sCnt, pCnt, fCnt, vCnt, uCnt)
      | not (isStructured fn) =
          go rest cache accP accF accU (sCnt, pCnt, fCnt, vCnt, uCnt)
      | otherwise = do
          let sCnt' = sCnt + 1
              (vCnt', uCnt') = if isVetted fn then (vCnt + 1, uCnt) else (vCnt, uCnt + 1)
              slug = fromMaybe "" fn.source
              qt = fromMaybe "" fn.quote
          (bundleStatus, cache') <- loadOrGetSource opts.sourcesRoot slug cache
          case bundleStatus of
            BundleMissing ->
              let err =
                    "Source slug '"
                      <> slug
                      <> "' not found in vault (design/research/sources/*/"
                      <> slug
                      <> ")"
                  failEntry = CitationFailure{footnote = fn, errorMsg = err}
               in go rest cache' accP (failEntry : accF) accU (sCnt', pCnt, fCnt + 1, vCnt', uCnt')
            BundleNoExtracted ->
              let err = "No extracted text found in vault bundle '" <> slug <> "'"
                  failEntry = CitationFailure{footnote = fn, errorMsg = err}
               in go rest cache' accP (failEntry : accF) accU (sCnt', pCnt, fCnt + 1, vCnt', uCnt')
            BundleReady prep ->
              let (matchRes, prep') = matchQuoteInSource qt prep
                  cache'' = Map.insert slug (BundleReady prep') cache'
               in case matchRes of
                    Left errMsg ->
                      let failEntry = CitationFailure{footnote = fn, errorMsg = errMsg}
                       in go rest cache'' accP (failEntry : accF) accU (sCnt', pCnt, fCnt + 1, vCnt', uCnt')
                    Right (mStart, mEnd) ->
                      let linkStr = buildLocatorLink docPath prep'.textPath mStart mEnd
                          targetLoc = formatLocator fn.locator linkStr
                          needsUpd = fn.locator /= Just targetLoc
                          accU' =
                            if needsUpd
                              then Map.insert fn.footnoteId targetLoc accU
                              else accU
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
                       in go rest cache'' (passEntry : accP) accF accU' (sCnt', pCnt + 1, fCnt, vCnt', uCnt')

auditDocuments :: CitationAuditOptions -> [FilePath] -> IO [DocumentAuditResult]
auditDocuments opts docs = go (sort docs) Map.empty []
  where
    go [] _ acc = pure (reverse acc)
    go (d : ds) cache acc = do
      (res, cache') <- auditDocument opts d cache
      go ds cache' (res : acc)
