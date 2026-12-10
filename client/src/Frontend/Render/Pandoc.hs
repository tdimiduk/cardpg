{-# LANGUAGE OverloadedStrings #-}

-- |
-- Module: Frontend.Render.Pandoc
-- Description: Reflex DOM renderer for Pandoc AST documents with CardPG design tokens.
--
-- Portions adapted from reflex-dom-pandoc
-- Copyright (c) 2019 Sridhar Ratnakumar
-- SPDX-License-Identifier: BSD-3-Clause
module Frontend.Render.Pandoc
  ( RenderMode (..)
  , RenderEnv (..)
  , defaultRenderEnv
  , isWikilink
  , renderPandoc
  , renderBlocks
  , renderBlock
  , renderInlines
  , renderInline
  , renderWikilink
  , renderStaticWikilink
  , renderInteractiveWikilink
  , renderInteractiveWikilinkText
  , renderCardBlock
  , findMissingCardRefs
  , headerStyle
  , paraStyle
  , blockquoteStyle
  , bulletListStyle
  , orderedListStyle
  , hrStyle
  , codeBlockStyle
  , inlineCodeStyle
  , inlineDslStyle
  , cardPopoverStyle
  , kwStaticStyle
  , kwBadgeStyle
  , tooltipCardStyle
  ) where

import Control.Monad (forM_, unless)
import Data.List.NonEmpty qualified as NE
import Data.Map.Strict (Map)
import Data.Map.Strict qualified as Map
import Data.Maybe (isNothing)
import Data.Text (Text)
import Data.Text qualified as T
import Reflex.Dom.Core hiding (Link, Space)
import Text.Megaparsec (eof, parseMaybe)
import Text.Pandoc.Definition

import Core.Card (CustomCard, customCardNameText)
import Core.DSL (toText)
import Core.Glossary
  ( Glossary
  , GlossaryEntry (..)
  , canonicalSlug
  , lookupGlossary
  , mkGlossary
  , summaryText
  , toSlug
  )
import Core.RichText (getInlines)
import Core.RichText qualified as CoreRichText
import Core.Stats (Difficulty (..), StatValue (..))
import Core.Util (tshow)
import Frontend.Card (renderCustomCardWith)
import Frontend.Render.Common (IconMode (..), renderResourceType)
import Frontend.Render.Rules (tryRenderInlineDsl)
import Frontend.Render.Wikilink
  ( RenderMode (..)
  , inlineCodeStyle
  , kwBadgeStyle
  , kwStaticStyle
  , linkStyle
  , renderInteractiveWikilinkContent
  , strongStyle
  , tooltipCardStyle
  )
import Frontend.Render.Wikilink qualified as Wikilink
import Frontend.Rules.Data (lookupCard)
import Frontend.Style qualified as Style (standardCardSize)
import Frontend.Style.Common (classNames, divS, elS)
import Frontend.Style.DSL qualified as S

--------------------------------------------------------------------------------
-- Rendering Environment
--------------------------------------------------------------------------------

data RenderEnv = RenderEnv
  { glossary :: Glossary
  , renderMode :: RenderMode
  , activeKeyword :: Maybe Text
  , cardCatalog :: Map Text CustomCard
  }
  deriving (Show, Eq)

-- | Construct a default rendering environment with an empty glossary and card catalog.
defaultRenderEnv :: RenderMode -> RenderEnv
defaultRenderEnv mode =
  RenderEnv
    { glossary = mkGlossary mempty
    , renderMode = mode
    , activeKeyword = Nothing
    , cardCatalog = Map.empty
    }

--------------------------------------------------------------------------------
-- Style Tokens
--------------------------------------------------------------------------------

headerTag :: Int -> Text
headerTag 1 = "h1"
headerTag 2 = "h2"
headerTag 3 = "h3"
headerTag 4 = "h4"
headerTag 5 = "h5"
headerTag _ = "h6"

headerStyle :: Int -> S.Style
headerStyle 1 =
  S.fontCinzel
    <> S.textGoldBright
    <> S.text2Xl
    <> S.borderB2
    <> S.borderGoldMuted
    <> S.pb S.S2
    <> S.my S.S4
headerStyle 2 =
  S.fontCinzel
    <> S.textGoldBright
    <> S.textXl
    <> S.my S.S3
headerStyle 3 =
  S.fontCinzel
    <> S.textGoldMuted
    <> S.textLg
    <> S.my S.S2
headerStyle 4 =
  S.fontCinzel
    <> S.textGoldMuted
    <> S.textBase
    <> S.fontBold
    <> S.my S.S2
headerStyle 5 =
  S.fontCinzel
    <> S.textGoldMuted
    <> S.textSm
    <> S.fontBold
    <> S.my S.S1
headerStyle _ =
  S.fontCinzel
    <> S.textGoldMuted
    <> S.textXs
    <> S.fontBold
    <> S.my S.S1

paraStyle :: S.Style
paraStyle =
  S.fontLora
    <> S.text S.Gray 2
    <> S.my S.S2
    <> S.leadingRelaxed

blockquoteStyle :: S.Style
blockquoteStyle =
  S.borderL4
    <> S.borderGoldMuted
    <> S.pl S.S4
    <> S.my S.S3
    <> S.italic
    <> S.text S.Gray 3

bulletListStyle :: S.Style
bulletListStyle =
  S.listDisc
    <> S.pl S.S6
    <> S.my S.S2
    <> S.leadingRelaxed

orderedListStyle :: S.Style
orderedListStyle =
  S.listDecimal
    <> S.pl S.S6
    <> S.my S.S2
    <> S.leadingRelaxed

hrStyle :: S.Style
hrStyle =
  S.border S.Gray 7
    <> S.border1
    <> S.my S.S6

codeBlockStyle :: S.Style
codeBlockStyle =
  S.bgStoneDark
    <> S.p S.S4
    <> S.roundedLg
    <> S.overflowAuto
    <> S.borderStoneMed
    <> S.border1
    <> S.my S.S3

codeTextPreStyle :: S.Style
codeTextPreStyle =
  S.fontMono
    <> S.textGoldBright
    <> S.textSm

inlineDslStyle :: S.Style
inlineDslStyle =
  S.cls "game-dsl-inline"
    <> S.fontLora
    <> S.text S.Gray 1
    <> S.textSm
    <> S.px S.S2
    <> S.py S.S0_5
    <> S.rounded
    <> S.border1
    <> S.css "border-solid" "border-style" "solid"
    <> S.borderGoldMuted
    <> S.bgStoneDark

cardPopoverStyle :: S.Style
cardPopoverStyle =
  S.cls "game-card-popover"
    <> S.absolute
    <> S.z 50
    <> S.hidden
    <> S.groupHoverBlock
    <> S.bottomFull
    <> S.left0
    <> S.mb S.S2
    <> S.shadow2Xl
    <> S.textLeft

missingCardChipStyle :: S.Style
missingCardChipStyle =
  S.bgStoneDark
    <> S.border1
    <> S.border S.Red 6
    <> S.rounded
    <> S.px S.S2
    <> S.py S.S0_5
    <> S.text S.Red 4
    <> S.textSm
    <> S.inlineBlock

tableStyle :: S.Style
tableStyle =
  S.wFull
    <> S.my S.S4
    <> S.overflowHidden
    <> S.rounded
    <> S.border1
    <> S.borderStoneMed

thStyle :: S.Style
thStyle =
  S.bgStoneDark
    <> S.textGoldBright
    <> S.fontCinzel
    <> S.p S.S3
    <> S.textLeft
    <> S.border1
    <> S.borderStoneMed

tdStyle :: S.Style
tdStyle =
  S.p S.S3
    <> S.border1
    <> S.borderStoneMed
    <> S.text S.Gray 2

defsListStyle :: S.Style
defsListStyle =
  S.my S.S3
    <> S.leadingRelaxed

defTermStyle :: S.Style
defTermStyle =
  S.fontBold
    <> S.textGoldBright
    <> S.mt S.S2

defDescStyle :: S.Style
defDescStyle =
  S.pl S.S4
    <> S.mb S.S2
    <> S.text S.Gray 2

--------------------------------------------------------------------------------
-- Helpers
--------------------------------------------------------------------------------

-- | Build DOM attributes combining an atomic CSS style with Pandoc element attributes.
buildAttrMap :: S.Style -> Attr -> Map Text Text -> Map Text Text
buildAttrMap style (elId, elClasses, elKvs) extraAttrs =
  let styleCls = classNames style
      combinedCls
        | null elClasses = styleCls
        | T.null styleCls = T.intercalate " " elClasses
        | otherwise = styleCls <> " " <> T.intercalate " " elClasses
      classAttr = if T.null combinedCls then Map.empty else "class" =: combinedCls
      idAttr = if T.null elId then Map.empty else "id" =: elId
   in idAttr <> classAttr <> Map.fromList elKvs <> extraAttrs

-- | Render an element with atomic styling and Pandoc attributes.
elSAttr :: (DomBuilder t m) => Text -> S.Style -> Attr -> m a -> m a
elSAttr tagName style attr = elAttr tagName (buildAttrMap style attr Map.empty)

-- | Convert list of inlines to plain text (e.g. for image alt text).
stringifyInlines :: [Inline] -> Text
stringifyInlines = \case
  [] -> ""
  (Str t : rest) -> t <> stringifyInlines rest
  (Space : rest) -> " " <> stringifyInlines rest
  (SoftBreak : rest) -> " " <> stringifyInlines rest
  (Code _ t : rest) -> t <> stringifyInlines rest
  (Emph xs : rest) -> stringifyInlines xs <> stringifyInlines rest
  (Strong xs : rest) -> stringifyInlines xs <> stringifyInlines rest
  (_ : rest) -> stringifyInlines rest

-- | Check whether a CodeBlock is a fenced card block (```card <id>).
isCardBlock :: Attr -> Bool
isCardBlock (cId, classes, _) =
  "card" `elem` classes || cId == "card"

-- | Extract the card identifier from a fenced ```card block.
extractCardBlockId :: Attr -> Text -> Text
extractCardBlockId (cId, classes, kvs) codeText =
  case lookup "id" kvs of
    Just cid -> T.strip cid
    Nothing ->
      let stripped = T.strip codeText
          firstLine = case T.lines stripped of
            (l : _) -> T.strip l
            [] -> ""
       in if not (T.null firstLine)
            then firstLine
            else
              if not (T.null cId) && cId /= "card"
                then cId
                else case filter (/= "card") classes of
                  (c : _) -> c
                  [] -> "unknown"

-- | Render a fenced card block by looking up the card in RenderEnv's cardCatalog.
renderCardBlock :: (DomBuilder t m) => RenderEnv -> Attr -> Text -> m ()
renderCardBlock env attr codeText = do
  let cardId = extractCardBlockId attr codeText
  case lookupCard cardId env.cardCatalog of
    Just card ->
      elAttr "div" ("class" =: ("card-embed " <> classNames (S.my S.S4)) <> "data-card-id" =: cardId) $
        divS Style.standardCardSize $
          renderCustomCardWith def card
    Nothing ->
      elAttr "div" ("class" =: "card-embed" <> "data-card-id" =: cardId) $ do
        divS (S.p S.S4 <> S.border1 <> S.border S.Red 6 <> S.roundedLg <> S.bgStoneDark <> S.my S.S3) $ do
          elS "span" (S.fontCinzel <> S.text S.Red 4 <> S.textSm) $
            text $
              "Unknown card: " <> cardId

-- | Collect all [[card:...]] and ```card references in a Pandoc document that
-- are missing from the provided card catalog.
findMissingCardRefs :: Map Text CustomCard -> Pandoc -> [Text]
findMissingCardRefs catalog (Pandoc _ blocks) = concatMap walkBlock blocks
  where
    checkKey k = [k | isNothing (lookupCard k catalog)]
    walkBlock = \case
      Plain inlines -> concatMap walkInline inlines
      Para inlines -> concatMap walkInline inlines
      LineBlock lines' -> concatMap (concatMap walkInline) lines'
      CodeBlock attr codeText
        | isCardBlock attr -> checkKey (extractCardBlockId attr codeText)
        | otherwise -> []
      BlockQuote bs -> concatMap walkBlock bs
      OrderedList _ items -> concatMap (concatMap walkBlock) items
      BulletList items -> concatMap (concatMap walkBlock) items
      DefinitionList defs ->
        concatMap (\(t, dss) -> concatMap walkInline t ++ concatMap (concatMap walkBlock) dss) defs
      Header _ _ inlines -> concatMap walkInline inlines
      Table _ _ _ (TableHead _ hrows) tbodys (TableFoot _ frows) ->
        concatMap walkRow hrows
          ++ concatMap (\(TableBody _ _ _ rows) -> concatMap walkRow rows) tbodys
          ++ concatMap walkRow frows
      Div _ bs -> concatMap walkBlock bs
      Figure _ (Caption _ cbs) bs -> concatMap walkBlock cbs ++ concatMap walkBlock bs
      _ -> []

    walkRow (Row _ cells) = concatMap (\(Cell _ _ _ _ bs) -> concatMap walkBlock bs) cells

    walkInline = \case
      Emph is -> concatMap walkInline is
      Underline is -> concatMap walkInline is
      Strong is -> concatMap walkInline is
      Strikeout is -> concatMap walkInline is
      Superscript is -> concatMap walkInline is
      Subscript is -> concatMap walkInline is
      SmallCaps is -> concatMap walkInline is
      Quoted _ is -> concatMap walkInline is
      Cite _ is -> concatMap walkInline is
      Link attr is (url, _)
        | isWikilink attr
        , Just cardKey <- T.stripPrefix "card:" url ->
            checkKey cardKey ++ concatMap walkInline is
        | otherwise -> concatMap walkInline is
      Image _ is _ -> concatMap walkInline is
      Note bs -> concatMap walkBlock bs
      Span _ is -> concatMap walkInline is
      _ -> []

-- | Convert Pandoc ListAttributes to HTML ol attributes.
orderedListAttrs :: ListAttributes -> Map Text Text
orderedListAttrs (start, numStyle, _delim) =
  let startAttr = if start /= 1 then "start" =: T.pack (show start) else Map.empty
      styleAttr = case numStyle of
        LowerRoman -> "type" =: "i"
        UpperRoman -> "type" =: "I"
        LowerAlpha -> "type" =: "a"
        UpperAlpha -> "type" =: "A"
        _ -> Map.empty
   in startAttr <> styleAttr

--------------------------------------------------------------------------------
-- Document and Block Rendering
--------------------------------------------------------------------------------

-- | Render a complete Pandoc AST document.
renderPandoc :: (DomBuilder t m) => RenderEnv -> Pandoc -> m ()
renderPandoc env (Pandoc _meta blocks) =
  renderBlocks env blocks

-- | Render a list of Pandoc blocks.
renderBlocks :: (DomBuilder t m) => RenderEnv -> [Block] -> m ()
renderBlocks env = mapM_ (renderBlock env)

-- | Render a single Pandoc block with CardPG styling.
renderBlock :: (DomBuilder t m) => RenderEnv -> Block -> m ()
renderBlock env = \case
  Plain inlines ->
    renderInlines env inlines
  Para inlines ->
    let paraTag = if containsCardLink inlines then "div" else "p"
     in elS paraTag paraStyle $ renderInlines env inlines
  LineBlock lines' ->
    forM_ lines' $ \lineInlines -> do
      renderInlines env lineInlines
      el "br" (pure ())
  CodeBlock attr codeText
    | isCardBlock attr ->
        renderCardBlock env attr codeText
    | otherwise ->
        elSAttr "pre" codeBlockStyle attr $
          elS "code" codeTextPreStyle (text codeText)
  RawBlock (Format "html") rawHtml ->
    text rawHtml
  RawBlock _ rawText ->
    text rawText
  BlockQuote blocks ->
    elS "blockquote" blockquoteStyle $ renderBlocks env blocks
  OrderedList listAttrs items ->
    let attrs = buildAttrMap orderedListStyle ("", [], []) (orderedListAttrs listAttrs)
     in elAttr "ol" attrs $
          forM_ items $ \blks ->
            el "li" (renderBlocks env blks)
  BulletList items ->
    elS "ul" bulletListStyle $
      forM_ items $ \blks ->
        el "li" (renderBlocks env blks)
  DefinitionList defs ->
    elS "dl" defsListStyle $
      forM_ defs $ \(termInlines, descBlocksList) -> do
        elS "dt" defTermStyle (renderInlines env termInlines)
        forM_ descBlocksList $ \descBlocks ->
          elS "dd" defDescStyle (renderBlocks env descBlocks)
  Header level attr inlines ->
    elSAttr (headerTag level) (headerStyle level) attr $
      renderInlines env inlines
  HorizontalRule ->
    elS "hr" hrStyle (pure ())
  Table attr _caption _colSpecs (TableHead _ hrows) tbodys (TableFoot _ frows) ->
    elSAttr "table" tableStyle attr $ do
      unless (null hrows) $
        el "thead" $
          forM_ hrows $ \(Row _ cells) ->
            el "tr" $
              forM_ cells $ \(Cell _ _ _ _ blocks) ->
                elS "th" thStyle (renderBlocks env blocks)
      forM_ tbodys $ \(TableBody _ _ _ rows) ->
        el "tbody" $
          forM_ rows $ \(Row _ cells) ->
            el "tr" $
              forM_ cells $ \(Cell _ _ _ _ blocks) ->
                elS "td" tdStyle (renderBlocks env blocks)
      unless (null frows) $
        el "tfoot" $
          forM_ frows $ \(Row _ cells) ->
            el "tr" $
              forM_ cells $ \(Cell _ _ _ _ blocks) ->
                elS "td" tdStyle (renderBlocks env blocks)
  Div attr blocks ->
    elSAttr "div" mempty attr (renderBlocks env blocks)
  Figure attr (Caption _ captionBlocks) blocks ->
    elSAttr "figure" (S.my S.S4) attr $ do
      renderBlocks env blocks
      unless (null captionBlocks) $
        elS "figcaption" (S.textSm <> S.text S.Gray 4 <> S.textCenter <> S.mt S.S2) $
          renderBlocks env captionBlocks

--------------------------------------------------------------------------------
-- Inline Rendering
--------------------------------------------------------------------------------

-- | Check whether an element's attributes mark it as a Pandoc wikilink.
isWikilink :: Attr -> Bool
isWikilink (_, classes, _) = "wikilink" `elem` classes

-- | Check whether a list of Pandoc inlines contains a [[card:...]] link.
-- Used to avoid placing block-level card popover markup inside an HTML <p>,
-- which browsers would otherwise auto-close and split across lines.
containsCardLink :: [Inline] -> Bool
containsCardLink = any go
  where
    go = \case
      Link attr is (url, _) ->
        (isWikilink attr && "card:" `T.isPrefixOf` url) || containsCardLink is
      Emph is -> containsCardLink is
      Underline is -> containsCardLink is
      Strong is -> containsCardLink is
      Strikeout is -> containsCardLink is
      Superscript is -> containsCardLink is
      Subscript is -> containsCardLink is
      SmallCaps is -> containsCardLink is
      Quoted _ is -> containsCardLink is
      Cite _ is -> containsCardLink is
      Span _ is -> containsCardLink is
      _ -> False

-- | Render a resolved or unresolved wikilink according to the current RenderMode.
renderWikilink :: (DomBuilder t m) => RenderEnv -> Text -> [Inline] -> Maybe GlossaryEntry -> m ()
renderWikilink env target inlines mEntry = case env.renderMode of
  RenderStatic ->
    renderStaticWikilink env target inlines mEntry
  RenderInteractive ->
    renderInteractiveWikilink env target inlines mEntry

-- | Static mode rendering: emits an anchor with class "game-kw kw-{category-slug}",
-- href pointing to glossary.html#{slug}, and title attribute containing summary.
renderStaticWikilink
  :: (DomBuilder t m) => RenderEnv -> Text -> [Inline] -> Maybe GlossaryEntry -> m ()
renderStaticWikilink env target inlines mEntry = do
  let slug = maybe (canonicalSlug target env.glossary) (.slug) mEntry
      catSlug = maybe "general" (toSlug . (.category)) mEntry
      summary = maybe target summaryText mEntry
      classes = "game-kw kw-" <> catSlug <> " " <> classNames kwStaticStyle
      attrs =
        "class" =: classes
          <> "href" =: ("glossary.html#" <> slug)
          <> "title" =: summary
  elAttr "a" attrs $
    if null inlines
      then text target
      else renderInlines env inlines

-- | Interactive mode rendering: emits an interactive popover / tooltip component
-- with an inline badge chip and a hover/focus-revealed tooltip card.
renderInteractiveWikilink
  :: (DomBuilder t m) => RenderEnv -> Text -> [Inline] -> Maybe GlossaryEntry -> m ()
renderInteractiveWikilink env target inlines =
  renderInteractiveWikilinkContent
    env.activeKeyword
    target
    (if null inlines then text target else renderInlines env inlines)

-- | Interactive mode rendering helper for plain text display labels.
renderInteractiveWikilinkText
  :: (DomBuilder t m) => RenderEnv -> Text -> Text -> Maybe GlossaryEntry -> m ()
renderInteractiveWikilinkText env =
  Wikilink.renderInteractiveWikilinkText env.activeKeyword

-- | Render a [[card:...]] wikilink with a pure-CSS hover/focus card popover.
renderCardLink :: (DomBuilder t m) => RenderEnv -> Text -> [Inline] -> m ()
renderCardLink env cardKey inlines =
  case lookupCard cardKey env.cardCatalog of
    Nothing ->
      elAttr
        "span"
        ("class" =: ("game-card-missing " <> classNames missingCardChipStyle))
        (text ("Unknown card: " <> cardKey))
    Just card -> do
      let wrapStyle = S.relative <> S.inlineBlock <> S.cls "group" <> S.cursorPointer
          badgeContent =
            if null inlines || stringifyInlines inlines == ("card:" <> cardKey)
              then text (customCardNameText card)
              else renderInlines env inlines
      elAttr
        "span"
        ( "class" =: ("game-card-link " <> classNames wrapStyle)
            <> "tabindex" =: "0"
            <> "data-card-key" =: cardKey
        )
        $ do
          elAttr "span" ("class" =: ("game-card-badge " <> classNames kwBadgeStyle)) badgeContent
          divS cardPopoverStyle $
            divS Style.standardCardSize $
              renderCustomCardWith def card

-- | Render a Pandoc Str, converting bare {Red}/{Yellow}/{Blue} or stat/difficulty
-- tokens into inline SVG icons while preserving surrounding prose.
renderProseStr :: (DomBuilder t m) => Text -> m ()
renderProseStr t
  | T.any (== '{') t =
      case parseMaybe (CoreRichText.richTextParserWith [';'] <* eof) t of
        Just rt | any isColorInline (NE.toList (getInlines rt)) ->
          forM_ (NE.toList (getInlines rt)) $ \case
            CoreRichText.ColorSymbol r -> renderResourceType IconInline r Nothing
            CoreRichText.ColorValue v -> renderResourceType IconInline v.color (Just (tshow v.value))
            CoreRichText.DifficultyValue d -> renderResourceType IconInline d.attribute (Just (tshow d.value))
            other -> text (toText (CoreRichText.RichText (other NE.:| [])))
        _ -> text t
  | otherwise = text t
  where
    isColorInline = \case
      CoreRichText.ColorSymbol _ -> True
      CoreRichText.ColorValue _ -> True
      CoreRichText.DifficultyValue _ -> True
      _ -> False

-- | Render a list of Pandoc inlines.
renderInlines :: (DomBuilder t m) => RenderEnv -> [Inline] -> m ()
renderInlines env = mapM_ (renderInline env)

-- | Render a single Pandoc inline element.
renderInline :: (DomBuilder t m) => RenderEnv -> Inline -> m ()
renderInline env = \case
  Str t ->
    renderProseStr t
  Emph inlines ->
    el "em" $ renderInlines env inlines
  Strong inlines ->
    elS "strong" strongStyle $ renderInlines env inlines
  Underline inlines ->
    elS "span" S.underline $ renderInlines env inlines
  Strikeout inlines ->
    el "s" $ renderInlines env inlines
  Superscript inlines ->
    el "sup" $ renderInlines env inlines
  Subscript inlines ->
    el "sub" $ renderInlines env inlines
  SmallCaps inlines ->
    el "small" $ renderInlines env inlines
  Quoted SingleQuote inlines -> do
    text "‘"
    renderInlines env inlines
    text "’"
  Quoted DoubleQuote inlines -> do
    text "“"
    renderInlines env inlines
    text "”"
  Cite _ inlines ->
    renderInlines env inlines
  Code attr@(_, classes, _) codeText
    | "literal" `elem` classes || "raw" `elem` classes ->
        elSAttr "code" inlineCodeStyle attr (text codeText)
    | Just dslWidget <- tryRenderInlineDsl codeText ->
        elSAttr "span" inlineDslStyle attr dslWidget
    | otherwise ->
        elSAttr "code" inlineCodeStyle attr (text codeText)
  Space ->
    text " "
  SoftBreak ->
    text " "
  LineBreak ->
    el "br" (pure ())
  Math _ mathText ->
    elS "code" inlineCodeStyle (text mathText)
  RawInline _ rawText ->
    text rawText
  Link attr inlines (url, title)
    | isWikilink attr ->
        case T.stripPrefix "card:" url of
          Just cardKey -> renderCardLink env cardKey inlines
          Nothing -> renderWikilink env url inlines (lookupGlossary url env.glossary)
    | otherwise ->
        let extraAttrs =
              ("href" =: url)
                <> (if T.null title then Map.empty else "title" =: title)
            attrs = buildAttrMap linkStyle attr extraAttrs
         in elAttr "a" attrs $ renderInlines env inlines
  Image attr inlines (src, title) ->
    let extraAttrs =
          ("src" =: src)
            <> (if T.null title then Map.empty else "title" =: title)
            <> ("alt" =: stringifyInlines inlines)
        attrs = buildAttrMap mempty attr extraAttrs
     in elAttr "img" attrs (pure ())
  Note blocks ->
    elS "span" (S.textSm <> S.text S.Gray 4) (renderBlocks env blocks)
  Span attr inlines ->
    elSAttr "span" mempty attr (renderInlines env inlines)
