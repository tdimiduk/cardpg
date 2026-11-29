{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}

module Design.Markdown
  ( CitationRenderInfo (..)
  , MarkdownRenderConfig (..)
  , RenderedMarkdown (..)
  , defaultRenderConfig
  , renderMarkdown
  , escapeHtml
  , slugifyHeading
  , renderInlineMath
  ) where

import Data.Char (isAlphaNum, isAscii, isAsciiLower, isAsciiUpper, isDigit, isSpace)
import Data.Map.Strict (Map)
import Data.Map.Strict qualified as Map
import Data.Maybe (fromMaybe)
import Data.Text (Text)
import Data.Text qualified as T
import Data.Text.Lazy qualified as TL
import Data.Text.Lazy.Builder qualified as TB

data CitationRenderInfo = CitationRenderInfo
  { citeNumber :: !Int
  , citeVetted :: !Bool
  , citeStatus :: !Text
  , citeTooltip :: !Text
  }
  deriving stock (Show, Eq)

data MarkdownRenderConfig = MarkdownRenderConfig
  { citations :: !(Map Text CitationRenderInfo)
  , resolveLink :: !(Text -> Text)
  , resolveWikilink :: !(Text -> Text)
  }

defaultRenderConfig :: MarkdownRenderConfig
defaultRenderConfig =
  MarkdownRenderConfig
    { citations = Map.empty
    , resolveLink = id
    , resolveWikilink = \term -> "/doc/design/rules/keyword-glossary.md#" <> slugifyHeading term
    }

data RenderedMarkdown = RenderedMarkdown
  { renderedHtml :: !Text
  , toc :: ![(Int, Text, Text)]
  , frontmatter :: !(Maybe Text)
  , hasMermaid :: !Bool
  }
  deriving stock (Show, Eq)

escapeHtml :: Text -> Text
escapeHtml = T.concatMap esc
  where
    esc '&' = "&amp;"
    esc '<' = "&lt;"
    esc '>' = "&gt;"
    esc '"' = "&quot;"
    esc '\'' = "&#39;"
    esc c = T.singleton c

escapeHtmlBuilder :: Text -> TB.Builder
escapeHtmlBuilder = TB.fromText . escapeHtml

slugifyHeading :: Text -> Text
slugifyHeading raw =
  let stripped = stripInlineMarkup raw
      lowered = T.toLower stripped
      go acc prevDash txt = case T.uncons txt of
        Nothing -> T.pack (reverse acc)
        Just (c, rest)
          | isAlphaNum c -> go (c : acc) False rest
          | c == '-' || isSpace c ->
              if prevDash || null acc
                then go acc True rest
                else go ('-' : acc) True rest
          | otherwise -> go acc prevDash rest
   in T.dropWhileEnd (== '-') (go [] False lowered)

stripInlineMarkup :: Text -> Text
stripInlineMarkup =
  T.replace "**" ""
    . T.replace "__" ""
    . T.replace "`" ""
    . T.replace "[[" ""
    . T.replace "]]" ""
    . T.replace "*" ""
    . T.replace "_" ""

normalizeNewlines :: Text -> Text
normalizeNewlines = T.replace "\r" "\n" . T.replace "\r\n" "\n"

-- | Render a Markdown document to HTML with GFM tables, citation pills, wikilinks, and TOC.
renderMarkdown :: MarkdownRenderConfig -> Text -> RenderedMarkdown
renderMarkdown cfg rawInput =
  let allLines = T.splitOn "\n" (normalizeNewlines rawInput)
      (mFm, bodyLines) = extractFrontmatter allLines
      (htmlB, revToc, _) = renderBlocks cfg Map.empty [] bodyLines
      renderedHtmlTxt = TL.toStrict (TB.toLazyText htmlB)
   in RenderedMarkdown
        { renderedHtml = renderedHtmlTxt
        , toc = reverse revToc
        , frontmatter = mFm
        , hasMermaid = "<div class=\"mermaid-block\">" `T.isInfixOf` renderedHtmlTxt
        }

extractFrontmatter :: [Text] -> (Maybe Text, [Text])
extractFrontmatter (firstLine : rest)
  | T.strip firstLine == "---" =
      case break (\l -> T.strip l == "---") rest of
        (fmLines, _ : afterClose) -> (Just (T.intercalate "\n" fmLines), afterClose)
        _ -> (Nothing, firstLine : rest)
extractFrontmatter lns = (Nothing, lns)

-- ---------------------------------------------------------------------------
-- Block Rendering
-- ---------------------------------------------------------------------------

data Alignment = AlignLeft | AlignCenter | AlignRight | AlignNone
  deriving stock (Show, Eq)

renderBlocks
  :: MarkdownRenderConfig
  -> Map Text Int
  -> [(Int, Text, Text)]
  -> [Text]
  -> (TB.Builder, [(Int, Text, Text)], Map Text Int)
renderBlocks _ slugCounts tocAcc [] = (mempty, tocAcc, slugCounts)
renderBlocks cfg slugCounts tocAcc (line : rest)
  | T.null (T.strip line) =
      renderBlocks cfg slugCounts tocAcc rest
  | isFootnoteDefStart line =
      let rest' = dropFootnoteDefCont rest
       in renderBlocks cfg slugCounts tocAcc rest'
  | Just (fenceChar, fenceLen, lang) <- matchFenceOpen line =
      let (codeLines, afterFence) = takeUntilFenceClose fenceChar fenceLen rest
          rawCode = T.intercalate "\n" codeLines
          blockHtml =
            if T.toLower lang == "mermaid"
              then
                TB.fromText "<div class=\"mermaid-block\"><pre class=\"mermaid\">"
                  <> escapeHtmlBuilder rawCode
                  <> TB.fromText "</pre></div>\n"
              else
                let langAttr =
                      if T.null lang
                        then mempty
                        else TB.fromText " class=\"language-" <> escapeHtmlBuilder lang <> TB.fromText "\""
                 in TB.fromText "<pre><code"
                      <> langAttr
                      <> TB.fromText ">"
                      <> escapeHtmlBuilder rawCode
                      <> TB.fromText "</code></pre>\n"
          (restHtml, toc', slugs') = renderBlocks cfg slugCounts tocAcc afterFence
       in (blockHtml <> restHtml, toc', slugs')
  | Just (lvl, titleTxt) <- parseAtxHeading line =
      let baseSlug = slugifyHeading titleTxt
          (uniqueSlug, slugCounts') = case Map.lookup baseSlug slugCounts of
            Nothing -> (baseSlug, Map.insert baseSlug 1 slugCounts)
            Just n -> (baseSlug <> "-" <> T.pack (show n), Map.insert baseSlug (n + 1) slugCounts)
          tag = TB.fromText ("h" <> T.pack (show lvl))
          blockHtml =
            TB.fromText "<"
              <> tag
              <> TB.fromText " id=\""
              <> escapeHtmlBuilder uniqueSlug
              <> TB.fromText "\"><a class=\"heading-anchor\" href=\"#"
              <> escapeHtmlBuilder uniqueSlug
              <> TB.fromText "\">#</a>"
              <> renderInline cfg titleTxt
              <> TB.fromText "</"
              <> tag
              <> TB.fromText ">\n"
          toc' = (lvl, uniqueSlug, stripInlineMarkup titleTxt) : tocAcc
          (restHtml, toc'', slugs'') = renderBlocks cfg slugCounts' toc' rest
       in (blockHtml <> restHtml, toc'', slugs'')
  | isHorizontalRule line =
      let (restHtml, toc', slugs') = renderBlocks cfg slugCounts tocAcc rest
       in (TB.fromText "<hr />\n" <> restHtml, toc', slugs')
  | Just (hdrCells, aligns, afterSep) <- matchTableHeader line rest =
      let (bodyRows, afterTable) = takeTableRows afterSep
          tableHtml = renderTable cfg hdrCells aligns bodyRows
          (restHtml, toc', slugs') = renderBlocks cfg slugCounts tocAcc afterTable
       in (tableHtml <> restHtml, toc', slugs')
  | isBlockquoteLine line =
      let (bqLines, afterBq) = span isBlockquoteLine (line : rest)
          stripped = map stripBlockquotePrefix bqLines
          blockHtml = renderBlockquote cfg stripped
          (restHtml, toc', slugs') = renderBlocks cfg slugCounts tocAcc afterBq
       in (blockHtml <> restHtml, toc', slugs')
  | Just (isOrd, baseIndent, _) <- parseListMarker line =
      let (listHtml, afterList) = renderList cfg isOrd baseIndent (line : rest)
          (restHtml, toc', slugs') = renderBlocks cfg slugCounts tocAcc afterList
       in (listHtml <> restHtml, toc', slugs')
  | otherwise =
      let (paraLines, afterPara) = takeParagraphLines (line : rest)
          paraTxt = T.intercalate "\n" paraLines
          blockHtml = TB.fromText "<p>" <> renderInline cfg paraTxt <> TB.fromText "</p>\n"
          (restHtml, toc', slugs') = renderBlocks cfg slugCounts tocAcc afterPara
       in (blockHtml <> restHtml, toc', slugs')

isFootnoteIdChar :: Char -> Bool
isFootnoteIdChar c = (isAscii c && isAlphaNum c) || c == '_' || c == '-'

isFootnoteDefStart :: Text -> Bool
isFootnoteDefStart line =
  let trimmed = stripUpToThreeSpaces line
   in case T.stripPrefix "[^" trimmed of
        Nothing -> False
        Just afterPrefix ->
          let (fnId, afterId) = T.span isFootnoteIdChar afterPrefix
           in not (T.null fnId) && "]:" `T.isPrefixOf` afterId

dropFootnoteDefCont :: [Text] -> [Text]
dropFootnoteDefCont [] = []
dropFootnoteDefCont (l : ls)
  | T.null (T.strip l) =
      case ls of
        (nxt : _) | "    " `T.isPrefixOf` nxt || "\t" `T.isPrefixOf` nxt -> dropFootnoteDefCont ls
        _ -> l : ls
  | "    " `T.isPrefixOf` l || "\t" `T.isPrefixOf` l || "  " `T.isPrefixOf` l =
      dropFootnoteDefCont ls
  | otherwise = l : ls

stripUpToThreeSpaces :: Text -> Text
stripUpToThreeSpaces t =
  let (sp, rest) = T.span (== ' ') t
   in if T.length sp <= 3 then rest else t

matchFenceOpen :: Text -> Maybe (Char, Int, Text)
matchFenceOpen line =
  let trimmed = stripUpToThreeSpaces line
   in case T.uncons trimmed of
        Just (c, _)
          | c == '`' || c == '~' ->
              let (run, after) = T.span (== c) trimmed
                  len = T.length run
                  lang = T.takeWhile (not . isSpace) (T.stripStart after)
               in if len >= 3 && (c /= '`' || not ('`' `T.elem` after))
                    then Just (c, len, lang)
                    else Nothing
        _ -> Nothing

takeUntilFenceClose :: Char -> Int -> [Text] -> ([Text], [Text])
takeUntilFenceClose fc minLen = go []
  where
    go acc [] = (reverse acc, [])
    go acc (l : ls) =
      let trimmed = stripUpToThreeSpaces l
          (run, after) = T.span (== fc) trimmed
       in if T.length run >= minLen && T.null (T.strip after)
            then (reverse acc, ls)
            else go (l : acc) ls

parseAtxHeading :: Text -> Maybe (Int, Text)
parseAtxHeading line =
  let trimmed = stripUpToThreeSpaces line
      (hashes, rest) = T.span (== '#') trimmed
      lvl = T.length hashes
   in if lvl >= 1 && lvl <= 6 && (T.null rest || isSpace (T.head rest))
        then
          let cleaned = T.strip (T.dropWhileEnd (== '#') (T.strip rest))
           in Just (lvl, cleaned)
        else Nothing

isHorizontalRule :: Text -> Bool
isHorizontalRule line =
  let noSpace = T.filter (not . isSpace) line
   in T.length noSpace >= 3
        && ( T.all (== '-') noSpace
               || T.all (== '*') noSpace
               || T.all (== '_') noSpace
           )

-- ---------------------------------------------------------------------------
-- GFM Tables
-- ---------------------------------------------------------------------------

splitTableRow :: Text -> [Text]
splitTableRow raw =
  let stripped = T.strip raw
      withoutLead = fromMaybe stripped (T.stripPrefix "|" stripped)
      withoutTrail =
        if "|" `T.isSuffixOf` withoutLead && not ("\\|" `T.isSuffixOf` withoutLead)
          then T.dropEnd 1 withoutLead
          else withoutLead
   in map T.strip (splitUnescapedPipe withoutTrail)
  where
    splitUnescapedPipe :: Text -> [Text]
    splitUnescapedPipe = go ""
      where
        go cur txt = case T.uncons txt of
          Nothing -> [cur]
          Just ('\\', rest) -> case T.uncons rest of
            Just ('|', rest2) -> go (cur <> "|") rest2
            Just (c, rest2) -> go (cur <> "\\" <> T.singleton c) rest2
            Nothing -> [cur <> "\\"]
          Just ('|', rest) -> cur : go "" rest
          Just (c, rest) -> go (cur <> T.singleton c) rest

parseAlignCell :: Text -> Maybe Alignment
parseAlignCell cell =
  let s = T.strip cell
      hasLeft = ":" `T.isPrefixOf` s
      hasRight = ":" `T.isSuffixOf` s
      inner =
        (if hasRight then T.dropEnd 1 else id)
          ((if hasLeft then T.drop 1 else id) s)
   in if not (T.null inner) && T.all (== '-') inner
        then Just $ case (hasLeft, hasRight) of
          (True, True) -> AlignCenter
          (True, False) -> AlignLeft
          (False, True) -> AlignRight
          (False, False) -> AlignNone
        else Nothing

matchTableHeader :: Text -> [Text] -> Maybe ([Text], [Alignment], [Text])
matchTableHeader hdrLine (sepLine : rest)
  | '|' `T.elem` hdrLine && '|' `T.elem` sepLine = do
      let sepCells = splitTableRow sepLine
      aligns <- mapM parseAlignCell sepCells
      if null aligns
        then Nothing
        else Just (splitTableRow hdrLine, aligns, rest)
matchTableHeader _ _ = Nothing

takeTableRows :: [Text] -> ([[Text]], [Text])
takeTableRows = go []
  where
    go acc [] = (reverse acc, [])
    go acc (l : ls)
      | T.null (T.strip l) || not ('|' `T.elem` l) = (reverse acc, l : ls)
      | otherwise = go (splitTableRow l : acc) ls

alignAttr :: Alignment -> TB.Builder
alignAttr AlignLeft = TB.fromText " style=\"text-align:left\""
alignAttr AlignCenter = TB.fromText " style=\"text-align:center\""
alignAttr AlignRight = TB.fromText " style=\"text-align:right\""
alignAttr AlignNone = mempty

renderTable :: MarkdownRenderConfig -> [Text] -> [Alignment] -> [[Text]] -> TB.Builder
renderTable cfg hdrs aligns rows =
  let paddedAligns = aligns ++ repeat AlignNone
      renderHeaderCell (cell, al) =
        TB.fromText "<th" <> alignAttr al <> TB.fromText ">" <> renderInline cfg cell <> TB.fromText "</th>"
      renderDataCell (cell, al) =
        TB.fromText "<td" <> alignAttr al <> TB.fromText ">" <> renderInline cfg cell <> TB.fromText "</td>"
      renderRow cells =
        let padded = take (length hdrs) (cells ++ repeat "")
         in TB.fromText "<tr>"
              <> mconcat (zipWith (curry renderDataCell) padded paddedAligns)
              <> TB.fromText "</tr>\n"
   in TB.fromText "<div class=\"table-wrap\"><table>\n<thead><tr>"
        <> mconcat (zipWith (curry renderHeaderCell) hdrs paddedAligns)
        <> TB.fromText "</tr></thead>\n<tbody>\n"
        <> mconcat (map renderRow rows)
        <> TB.fromText "</tbody>\n</table></div>\n"

-- ---------------------------------------------------------------------------
-- Blockquotes & GitHub Alerts
-- ---------------------------------------------------------------------------

isBlockquoteLine :: Text -> Bool
isBlockquoteLine line = ">" `T.isPrefixOf` T.stripStart line

stripBlockquotePrefix :: Text -> Text
stripBlockquotePrefix line =
  let after = T.drop 1 (T.stripStart line)
   in fromMaybe after (T.stripPrefix " " after)

renderBlockquote :: MarkdownRenderConfig -> [Text] -> TB.Builder
renderBlockquote cfg lns =
  case lns of
    (firstLine : rest)
      | Just (alertType, label) <- matchAlert (T.strip firstLine) ->
          let (innerHtml, _, _) = renderBlocks cfg Map.empty [] rest
           in TB.fromText "<div class=\"callout callout-"
                <> TB.fromText alertType
                <> TB.fromText "\"><div class=\"callout-title\">"
                <> TB.fromText label
                <> TB.fromText "</div>"
                <> innerHtml
                <> TB.fromText "</div>\n"
    _ ->
      let (innerHtml, _, _) = renderBlocks cfg Map.empty [] lns
       in TB.fromText "<blockquote>\n" <> innerHtml <> TB.fromText "</blockquote>\n"
  where
    matchAlert "[!NOTE]" = Just ("note", "Note")
    matchAlert "[!TIP]" = Just ("tip", "Tip")
    matchAlert "[!IMPORTANT]" = Just ("important", "Important")
    matchAlert "[!WARNING]" = Just ("warning", "Warning")
    matchAlert "[!CAUTION]" = Just ("caution", "Caution")
    matchAlert _ = Nothing

-- ---------------------------------------------------------------------------
-- Lists (Unordered & Ordered, Nested)
-- ---------------------------------------------------------------------------

countIndent :: Text -> Int
countIndent = go 0
  where
    go !n t = case T.uncons t of
      Just (' ', rest) -> go (n + 1) rest
      Just ('\t', rest) -> go (n + 2) rest
      _ -> n

parseListMarker :: Text -> Maybe (Bool, Int, Text)
parseListMarker line =
  let ind = countIndent line
      trimmed = T.stripStart line
   in case T.uncons trimmed of
        Just (c, rest)
          | c `elem` ("-*+" :: String) ->
              case T.uncons rest of
                Just (' ', after) -> Just (False, ind, after)
                Just ('\t', after) -> Just (False, ind, after)
                _ -> Nothing
        _ ->
          let (digits, afterDigits) = T.span isDigit trimmed
           in if not (T.null digits)
                then case T.uncons afterDigits of
                  Just (sep, afterSep)
                    | sep == '.' || sep == ')' ->
                        case T.uncons afterSep of
                          Just (' ', after) -> Just (True, ind, after)
                          Just ('\t', after) -> Just (True, ind, after)
                          _ -> Nothing
                  _ -> Nothing
                else Nothing

renderList :: MarkdownRenderConfig -> Bool -> Int -> [Text] -> (TB.Builder, [Text])
renderList cfg isOrd baseIndent inputLines =
  let tag = if isOrd then "ol" else "ul"
      (itemsHtml, remaining) = collectItems inputLines
   in ( TB.fromText "<"
          <> TB.fromText tag
          <> TB.fromText ">\n"
          <> itemsHtml
          <> TB.fromText "</"
          <> TB.fromText tag
          <> TB.fromText ">\n"
      , remaining
      )
  where
    collectItems :: [Text] -> (TB.Builder, [Text])
    collectItems [] = (mempty, [])
    collectItems (l : ls) =
      case parseListMarker l of
        Just (itemOrd, ind, firstTxt)
          | ind == baseIndent && itemOrd == isOrd ->
              let (childLines, afterItem) = takeListItemCont baseIndent ls
                  (itemBodyHtml, nestedHtml) = renderItemBody firstTxt childLines
                  itemHtml =
                    TB.fromText "<li>"
                      <> itemBodyHtml
                      <> nestedHtml
                      <> TB.fromText "</li>\n"
                  (moreItems, restAfter) = collectItems afterItem
               in (itemHtml <> moreItems, restAfter)
        _ -> (mempty, l : ls)

    takeListItemCont :: Int -> [Text] -> ([Text], [Text])
    takeListItemCont parentInd = go []
      where
        go acc [] = (reverse acc, [])
        go acc (l : ls)
          | T.null (T.strip l) =
              case ls of
                (nxt : _)
                  | countIndent nxt > parentInd -> go (l : acc) ls
                _ -> (reverse acc, l : ls)
          | countIndent l > parentInd = go (l : acc) ls
          | otherwise = (reverse acc, l : ls)

    renderItemBody :: Text -> [Text] -> (TB.Builder, TB.Builder)
    renderItemBody firstTxt [] = (renderInline cfg firstTxt, mempty)
    renderItemBody firstTxt children =
      let (contTextLines, nestedBlockLines) =
            span (\l -> not (T.null (T.strip l)) && isNothingListMarker l) children
          combinedFirst = T.intercalate " " (firstTxt : map T.strip contTextLines)
          (nestedHtml, _, _) = renderBlocks cfg Map.empty [] nestedBlockLines
       in ( renderInline cfg combinedFirst
          , if null nestedBlockLines then mempty else TB.fromText "\n" <> nestedHtml
          )

    isNothingListMarker :: Text -> Bool
    isNothingListMarker l = case parseListMarker l of
      Nothing -> True
      Just _ -> False

takeParagraphLines :: [Text] -> ([Text], [Text])
takeParagraphLines [] = ([], [])
takeParagraphLines (firstL : rest) = go [firstL] rest
  where
    go acc [] = (reverse acc, [])
    go acc (l : ls)
      | T.null (T.strip l)
          || isBlockStart l ls =
          (reverse acc, l : ls)
      | otherwise = go (l : acc) ls

    isBlockStart l ls =
      isFootnoteDefStart l
        || isHorizontalRule l
        || isBlockquoteLine l
        || case matchFenceOpen l of Just _ -> True; Nothing -> False
        || case parseAtxHeading l of Just _ -> True; Nothing -> False
        || case parseListMarker l of Just _ -> True; Nothing -> False
        || case matchTableHeader l ls of Just _ -> True; Nothing -> False

-- ---------------------------------------------------------------------------
-- Inline Rendering (Citations, Wikilinks, Links, Math, Emphasis, Code)
-- ---------------------------------------------------------------------------

renderInline :: MarkdownRenderConfig -> Text -> TB.Builder
renderInline cfg = go False
  where
    go :: Bool -> Text -> TB.Builder
    go !prevWord txt
      | T.null txt = mempty
      | Just rest <- T.stripPrefix "\\" txt =
          case T.uncons rest of
            Just (c, tailTxt)
              | c `elem` ("\\`*_{}[]()#+-.!|$~" :: String) ->
                  escapeHtmlBuilder (T.singleton c) <> go (isWordChar c) tailTxt
            _ -> TB.fromText "\\" <> go False rest
      | T.head txt == '`' =
          let (ticks, afterTicks) = T.span (== '`') txt
              k = T.length ticks
           in case findClosingBackticks k afterTicks of
                Just (codeContent, afterClose) ->
                  TB.fromText "<code>"
                    <> escapeHtmlBuilder (T.strip codeContent)
                    <> TB.fromText "</code>"
                    <> go False afterClose
                Nothing ->
                  TB.fromText ticks <> go False afterTicks
      | Just afterOpen <- T.stripPrefix "[^" txt =
          let (fnId, afterId) = T.span isFootnoteIdChar afterOpen
           in case T.uncons afterId of
                Just (']', afterClose)
                  | not (T.null fnId) ->
                      renderCitationBadge cfg fnId <> go False afterClose
                _ -> TB.fromText "[^" <> go False afterOpen
      | Just afterOpen <- T.stripPrefix "[[" txt =
          case T.breakOn "]]" afterOpen of
            (inner, afterClose)
              | not (T.null afterClose) && not ('\n' `T.elem` inner) && not (T.null inner) ->
                  let (target, display) = case T.breakOn "|" inner of
                        (t, afterBar)
                          | not (T.null afterBar) -> (T.strip t, T.strip (T.drop 1 afterBar))
                          | otherwise -> (T.strip inner, T.strip inner)
                      href = cfg.resolveWikilink target
                   in TB.fromText "<a class=\"wikilink\" href=\""
                        <> escapeHtmlBuilder href
                        <> TB.fromText "\">"
                        <> escapeHtmlBuilder display
                        <> TB.fromText "</a>"
                        <> go True (T.drop 2 afterClose)
            _ -> TB.fromText "[[" <> go False afterOpen
      | Just afterBang <- T.stripPrefix "![" txt =
          case parseLinkTail afterBang of
            Just (altTxt, urlTxt, afterLink) ->
              TB.fromText "<img src=\""
                <> escapeHtmlBuilder (cfg.resolveLink urlTxt)
                <> TB.fromText "\" alt=\""
                <> escapeHtmlBuilder altTxt
                <> TB.fromText "\" />"
                <> go False afterLink
            Nothing -> TB.fromText "![" <> go False afterBang
      | Just afterBracket <- T.stripPrefix "[" txt =
          case parseLinkTail afterBracket of
            Just (labelTxt, urlTxt, afterLink) ->
              let resolved = cfg.resolveLink urlTxt
                  isExt = "http://" `T.isPrefixOf` resolved || "https://" `T.isPrefixOf` resolved
                  extraAttrs = if isExt then " target=\"_blank\" rel=\"noopener\"" else ""
               in TB.fromText "<a href=\""
                    <> escapeHtmlBuilder resolved
                    <> TB.fromText "\""
                    <> TB.fromText extraAttrs
                    <> TB.fromText ">"
                    <> renderInline cfg labelTxt
                    <> TB.fromText "</a>"
                    <> go True afterLink
            Nothing -> TB.fromText "[" <> go False afterBracket
      | Just afterDollar <- T.stripPrefix "$" txt
      , not ("$" `T.isPrefixOf` afterDollar)
      , not (T.null afterDollar)
      , not (isSpace (T.head afterDollar)) =
          case findClosingDollar afterDollar of
            Just (mathTxt, afterClose) ->
              TB.fromText "<span class=\"math-inline\">"
                <> renderInlineMath mathTxt
                <> TB.fromText "</span>"
                <> go False afterClose
            Nothing -> TB.fromText "$" <> go False afterDollar
      | Just afterStar2 <- T.stripPrefix "**" txt =
          case findClosingDelim "**" afterStar2 of
            Just (inner, afterClose) ->
              TB.fromText "<strong>"
                <> renderInline cfg inner
                <> TB.fromText "</strong>"
                <> go False afterClose
            Nothing -> TB.fromText "**" <> go False afterStar2
      | Just afterUnd2 <- T.stripPrefix "__" txt
      , not prevWord =
          case findClosingDelim "__" afterUnd2 of
            Just (inner, afterClose) ->
              TB.fromText "<strong>"
                <> renderInline cfg inner
                <> TB.fromText "</strong>"
                <> go False afterClose
            Nothing -> TB.fromText "__" <> go False afterUnd2
      | Just afterTilde2 <- T.stripPrefix "~~" txt =
          case findClosingDelim "~~" afterTilde2 of
            Just (inner, afterClose) ->
              TB.fromText "<del>"
                <> renderInline cfg inner
                <> TB.fromText "</del>"
                <> go False afterClose
            Nothing -> TB.fromText "~~" <> go False afterTilde2
      | Just afterStar <- T.stripPrefix "*" txt
      , not (T.null afterStar)
      , not (isSpace (T.head afterStar)) =
          case findClosingSingle '*' afterStar of
            Just (inner, afterClose) ->
              TB.fromText "<em>"
                <> renderInline cfg inner
                <> TB.fromText "</em>"
                <> go False afterClose
            Nothing -> TB.fromText "*" <> go False afterStar
      | Just afterUnd <- T.stripPrefix "_" txt
      , not prevWord
      , not (T.null afterUnd)
      , not (isSpace (T.head afterUnd)) =
          case findClosingUnderscore afterUnd of
            Just (inner, afterClose) ->
              TB.fromText "<em>"
                <> renderInline cfg inner
                <> TB.fromText "</em>"
                <> go False afterClose
            Nothing -> TB.fromText "_" <> go False afterUnd
      | otherwise =
          case T.uncons txt of
            Nothing -> mempty
            Just (c, rest) ->
              let (plainRun, nextRest) = T.break isSpecialInlineChar rest
                  chunk = T.cons c plainRun
                  lastC = if T.null plainRun then c else T.last plainRun
               in escapeHtmlBuilder chunk <> go (isWordChar lastC) nextRest

isSpecialInlineChar :: Char -> Bool
isSpecialInlineChar c = c `elem` ("\\`[!$*_~" :: String)

isWordChar :: Char -> Bool
isWordChar = isAlphaNum

renderCitationBadge :: MarkdownRenderConfig -> Text -> TB.Builder
renderCitationBadge cfg fnId =
  case Map.lookup fnId cfg.citations of
    Just info ->
      let statusCls = if info.citeVetted then "cite-vetted" else "cite-unverified"
          numTxt = T.pack (show info.citeNumber)
       in TB.fromText "<button type=\"button\" class=\"cite-badge "
            <> TB.fromText statusCls
            <> TB.fromText "\" data-cite-id=\""
            <> escapeHtmlBuilder fnId
            <> TB.fromText "\" data-cite-num=\""
            <> TB.fromText numTxt
            <> TB.fromText "\" title=\""
            <> escapeHtmlBuilder info.citeTooltip
            <> TB.fromText "\">"
            <> TB.fromText numTxt
            <> TB.fromText "</button>"
    Nothing ->
      TB.fromText "<button type=\"button\" class=\"cite-badge cite-missing\" data-cite-id=\""
        <> escapeHtmlBuilder fnId
        <> TB.fromText "\" title=\"Unresolved citation: "
        <> escapeHtmlBuilder fnId
        <> TB.fromText "\">?</button>"

findClosingBackticks :: Int -> Text -> Maybe (Text, Text)
findClosingBackticks k = go ""
  where
    go acc t
      | T.null t = Nothing
      | T.head t == '`' =
          let (run, after) = T.span (== '`') t
           in if T.length run == k
                then Just (acc, after)
                else go (acc <> run) after
      | otherwise =
          let (chunk, after) = T.break (== '`') t
           in go (acc <> chunk) after

parseLinkTail :: Text -> Maybe (Text, Text, Text)
parseLinkTail txt = do
  (label, afterBracket) <- findClosingBracket 0 "" txt
  afterOpenParen <- T.stripPrefix "(" afterBracket
  (url, afterCloseParen) <- findClosingParen 0 "" afterOpenParen
  Just (label, T.strip url, afterCloseParen)
  where
    findClosingBracket :: Int -> Text -> Text -> Maybe (Text, Text)
    findClosingBracket !depth acc t = case T.uncons t of
      Nothing -> Nothing
      Just ('\\', rest) -> case T.uncons rest of
        Just (c, rest2) -> findClosingBracket depth (acc <> "\\" <> T.singleton c) rest2
        Nothing -> Nothing
      Just ('[', rest) -> findClosingBracket (depth + 1) (acc <> "[") rest
      Just (']', rest)
        | depth == 0 -> Just (acc, rest)
        | otherwise -> findClosingBracket (depth - 1) (acc <> "]") rest
      Just ('\n', _) -> Nothing
      Just (c, rest) -> findClosingBracket depth (acc <> T.singleton c) rest

    findClosingParen :: Int -> Text -> Text -> Maybe (Text, Text)
    findClosingParen !depth acc t = case T.uncons t of
      Nothing -> Nothing
      Just ('(', rest) -> findClosingParen (depth + 1) (acc <> "(") rest
      Just (')', rest)
        | depth == 0 -> Just (acc, rest)
        | otherwise -> findClosingParen (depth - 1) (acc <> ")") rest
      Just ('\n', _) -> Nothing
      Just (c, rest) -> findClosingParen depth (acc <> T.singleton c) rest

findClosingDelim :: Text -> Text -> Maybe (Text, Text)
findClosingDelim delim txt =
  case T.breakOn delim txt of
    (inner, after)
      | not (T.null after) && not (T.null inner) ->
          Just (inner, T.drop (T.length delim) after)
    _ -> Nothing

findClosingSingle :: Char -> Text -> Maybe (Text, Text)
findClosingSingle ch = go ""
  where
    go acc t = case T.uncons t of
      Nothing -> Nothing
      Just ('\\', rest) -> case T.uncons rest of
        Just (c, rest2) -> go (acc <> "\\" <> T.singleton c) rest2
        Nothing -> Nothing
      Just (c, rest)
        | c == ch ->
            if not (T.null acc) && not (isSpace (T.last acc))
              then Just (acc, rest)
              else go (acc <> T.singleton c) rest
        | otherwise -> go (acc <> T.singleton c) rest

findClosingUnderscore :: Text -> Maybe (Text, Text)
findClosingUnderscore = go ""
  where
    go acc t = case T.uncons t of
      Nothing -> Nothing
      Just ('\\', rest) -> case T.uncons rest of
        Just (c, rest2) -> go (acc <> "\\" <> T.singleton c) rest2
        Nothing -> Nothing
      Just ('_', rest) ->
        let nextIsWord = case T.uncons rest of
              Just (nc, _) -> isWordChar nc
              Nothing -> False
         in if not (T.null acc) && not (isSpace (T.last acc)) && not nextIsWord
              then Just (acc, rest)
              else go (acc <> "_") rest
      Just (c, rest) -> go (acc <> T.singleton c) rest

findClosingDollar :: Text -> Maybe (Text, Text)
findClosingDollar = go ""
  where
    go acc t = case T.uncons t of
      Nothing -> Nothing
      Just ('\n', _) -> Nothing
      Just ('\\', rest) -> case T.uncons rest of
        Just (c, rest2) -> go (acc <> "\\" <> T.singleton c) rest2
        Nothing -> Nothing
      Just ('$', rest)
        | not (T.null acc) && not (isSpace (T.last acc)) ->
            Just (acc, rest)
      Just (c, rest) -> go (acc <> T.singleton c) rest

-- | Lightweight LaTeX-to-HTML pretty-printer for inline math snippets (e.g. $\le 15\text{ s}$, $C_{met}$, $H^+$).
renderInlineMath :: Text -> TB.Builder
renderInlineMath = go
  where
    go txt
      | T.null txt = mempty
      | Just rest <- T.stripPrefix "\\text{" txt =
          let (inner, after) = T.break (== '}') rest
           in escapeHtmlBuilder inner <> go (T.drop 1 after)
      | Just rest <- T.stripPrefix "\\mathrm{" txt =
          let (inner, after) = T.break (== '}') rest
           in escapeHtmlBuilder inner <> go (T.drop 1 after)
      | Just rest <- T.stripPrefix "\\" txt =
          let (cmd, after) = T.span isAsciiAlpha rest
           in case lookupMathSymbol cmd of
                Just sym -> TB.fromText sym <> go after
                Nothing ->
                  if T.null cmd
                    then case T.uncons rest of
                      Just (c, r2) -> escapeHtmlBuilder (T.singleton c) <> go r2
                      Nothing -> mempty
                    else escapeHtmlBuilder cmd <> go after
      | Just rest <- T.stripPrefix "_{" txt =
          let (inner, after) = T.break (== '}') rest
           in TB.fromText "<sub>" <> go inner <> TB.fromText "</sub>" <> go (T.drop 1 after)
      | Just rest <- T.stripPrefix "^{" txt =
          let (inner, after) = T.break (== '}') rest
           in TB.fromText "<sup>" <> go inner <> TB.fromText "</sup>" <> go (T.drop 1 after)
      | Just rest <- T.stripPrefix "_" txt
      , Just (c, r2) <- T.uncons rest =
          TB.fromText "<sub>" <> escapeHtmlBuilder (T.singleton c) <> TB.fromText "</sub>" <> go r2
      | Just rest <- T.stripPrefix "^" txt
      , Just (c, r2) <- T.uncons rest =
          TB.fromText "<sup>" <> escapeHtmlBuilder (T.singleton c) <> TB.fromText "</sup>" <> go r2
      | otherwise =
          case T.uncons txt of
            Nothing -> mempty
            Just (c, rest) -> escapeHtmlBuilder (T.singleton c) <> go rest

    isAsciiAlpha c = isAscii c && (isAsciiLower c || isAsciiUpper c)

    lookupMathSymbol :: Text -> Maybe Text
    lookupMathSymbol "le" = Just "≤"
    lookupMathSymbol "leq" = Just "≤"
    lookupMathSymbol "ge" = Just "≥"
    lookupMathSymbol "geq" = Just "≥"
    lookupMathSymbol "times" = Just "×"
    lookupMathSymbol "approx" = Just "≈"
    lookupMathSymbol "pm" = Just "±"
    lookupMathSymbol "sim" = Just "∼"
    lookupMathSymbol "neq" = Just "≠"
    lookupMathSymbol "to" = Just "→"
    lookupMathSymbol "rightarrow" = Just "→"
    lookupMathSymbol "leftarrow" = Just "←"
    lookupMathSymbol "leftrightarrow" = Just "↔"
    lookupMathSymbol "cdot" = Just "·"
    lookupMathSymbol "infty" = Just "∞"
    lookupMathSymbol "degree" = Just "°"
    lookupMathSymbol "alpha" = Just "α"
    lookupMathSymbol "beta" = Just "β"
    lookupMathSymbol "gamma" = Just "γ"
    lookupMathSymbol "delta" = Just "δ"
    lookupMathSymbol "Delta" = Just "Δ"
    lookupMathSymbol "mu" = Just "μ"
    lookupMathSymbol "sigma" = Just "σ"
    lookupMathSymbol "theta" = Just "θ"
    lookupMathSymbol "pi" = Just "π"
    lookupMathSymbol "Omega" = Just "Ω"
    lookupMathSymbol "omega" = Just "ω"
    lookupMathSymbol "quad" = Just " "
    lookupMathSymbol "enspace" = Just " "
    lookupMathSymbol _ = Nothing
