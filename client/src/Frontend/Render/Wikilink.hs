{-# LANGUAGE OverloadedStrings #-}

-- |
-- Module: Frontend.Render.Wikilink
-- Description: Shared interactive keyword wikilink badges, tooltips, and render mode types.
module Frontend.Render.Wikilink
  ( RenderMode (..)
  , kwStaticStyle
  , kwBadgeStyle
  , tooltipCardStyle
  , strongStyle
  , inlineCodeStyle
  , linkStyle
  , renderTooltipRichText
  , renderInteractiveWikilinkContent
  , renderInteractiveWikilinkText
  ) where

import Control.Monad (forM_)
import Data.List.NonEmpty qualified as NE
import Data.Text (Text)
import Data.Text qualified as T
import Reflex.Dom.Core hiding (Link, Space)

import Core.Glossary (GlossaryEntry (..))
import Core.Language (TextStyle (..))
import Core.NonEmptyText (getRawText)
import Core.RichText (RichText, getInlines)
import Core.RichText qualified as CoreRichText
import Core.Stats (Difficulty (..), StatValue (..))
import Core.Util (tshow)
import Frontend.Render.Common (IconMode (..), renderResourceType)
import Frontend.Style.Common (classNames, divS, elS)
import Frontend.Style.DSL qualified as S
import Frontend.Svg (renderCircle, renderDiamond, renderSquare)

data RenderMode = RenderStatic | RenderInteractive
  deriving (Show, Eq)

inlineCodeStyle :: S.Style
inlineCodeStyle =
  S.fontMono
    <> S.textGoldBright
    <> S.textSm
    <> S.px S.S1
    <> S.py S.S0_5
    <> S.rounded
    <> S.border1
    <> S.borderStoneMed
    <> S.bgStoneDark

strongStyle :: S.Style
strongStyle =
  S.fontBold
    <> S.text S.Gray 1

linkStyle :: S.Style
linkStyle =
  S.text S.Blue 4
    <> S.hover S.underline

kwStaticStyle :: S.Style
kwStaticStyle =
  S.textGoldBright
    <> S.hover S.underline
    <> S.cursorPointer

kwBadgeStyle :: S.Style
kwBadgeStyle =
  S.bgStoneDark
    <> S.border1
    <> S.borderGoldMuted
    <> S.rounded
    <> S.px S.S2
    <> S.py S.S0_5
    <> S.textGoldBright
    <> S.textSm
    <> S.inlineBlock

tooltipCardStyle :: S.Style
tooltipCardStyle =
  S.cls "game-kw-tooltip"
    <> S.absolute
    <> S.z 50
    <> S.hidden
    <> S.groupHoverBlock
    <> S.bottomFull
    <> S.left0
    <> S.mb S.S2
    <> S.w (S.Rem 18)
    <> S.p S.S3
    <> S.roundedLg
    <> S.border1
    <> S.borderGoldMuted
    <> S.bgStoneDark
    <> S.shadowXl
    <> S.textLeft

-- | Colors of Action associated with keyword terms.
data ActionColor = RedAction | YellowAction | BlueAction
  deriving (Show, Eq)

termActionColor :: Text -> Maybe GlossaryEntry -> Maybe ActionColor
termActionColor term mEntry
  | norm == "red" || slug == Just "red" || canon == Just "red" = Just RedAction
  | norm == "yellow" || slug == Just "yellow" || canon == Just "yellow" = Just YellowAction
  | norm == "blue" || slug == Just "blue" || canon == Just "blue" = Just BlueAction
  | otherwise = Nothing
  where
    norm = T.toLower (T.strip term)
    slug = fmap (.slug) mEntry
    canon = fmap (T.toLower . (.canonical)) mEntry

renderActionColorChip :: (DomBuilder t m) => ActionColor -> m ()
renderActionColorChip = \case
  RedAction ->
    divS (S.w S.S6 <> S.h S.S6 <> S.border1 <> S.border S.Red 6 <> S.rounded <> S.p S.S0_5 <> S.my S.S1) $
      renderSquare (S.text S.Red 6) Nothing
  YellowAction ->
    divS
      (S.w S.S6 <> S.h S.S6 <> S.border1 <> S.border S.Yellow 5 <> S.rounded <> S.p S.S0_5 <> S.my S.S1)
      $ renderCircle (S.text S.Yellow 5) Nothing
  BlueAction ->
    divS
      (S.w S.S6 <> S.h S.S6 <> S.border1 <> S.border S.Blue 5 <> S.rounded <> S.p S.S0_5 <> S.my S.S1)
      $ renderDiamond (S.text S.Blue 5) Nothing

-- | Render RichText inside a tooltip hover card, rendering keyword references
-- as styled highlight spans rather than spawning nested interactive popovers.
renderTooltipRichText :: (DomBuilder t m) => RichText -> m ()
renderTooltipRichText rt = mapM_ renderTooltipInline (NE.toList (getInlines rt))

renderTooltipInline :: (DomBuilder t m) => CoreRichText.Inline -> m ()
renderTooltipInline = \case
  CoreRichText.TextRun mStyle content ->
    case mStyle of
      Nothing -> text (getRawText content)
      Just Bold -> elS "strong" strongStyle $ text (getRawText content)
      Just Italic -> el "em" $ text (getRawText content)
      Just GameKeyword -> elS "code" inlineCodeStyle $ text (getRawText content)
  CoreRichText.Wikilink target mLabel ->
    let displayTxt = maybe (getRawText target) getRawText mLabel
     in elS "span" (S.textGoldBright <> S.fontBold) (text displayTxt)
  CoreRichText.MarkdownLink target label ->
    elAttr
      "a"
      ("href" =: getRawText target <> "class" =: classNames linkStyle)
      (text (getRawText label))
  CoreRichText.Break ->
    el "br" (pure ())
  CoreRichText.ColorSymbol r ->
    renderResourceType IconInline r Nothing
  CoreRichText.ColorValue v ->
    renderResourceType IconInline v.color (Just (tshow v.value))
  CoreRichText.DifficultyValue d ->
    renderResourceType IconInline d.attribute (Just (tshow d.value))

-- | Interactive mode rendering: emits an interactive popover / tooltip component
-- with an inline badge chip and a hover/focus-revealed tooltip card.
renderInteractiveWikilinkContent
  :: (DomBuilder t m) => Maybe Text -> Text -> m () -> Maybe GlossaryEntry -> m ()
renderInteractiveWikilinkContent mActiveKw target badgeContent mEntry = do
  let catName = maybe "Keyword" (.category) mEntry
      mActionColor = termActionColor target mEntry
      isActive = case mActiveKw of
        Nothing -> False
        Just "all" -> True
        Just kw -> kw == target
      wrapStyle =
        S.relative
          <> S.inlineBlock
          <> S.cls "group"
          <> S.cursorPointer
          <> (if isActive then S.cls "active-kw" else mempty)
      displayName = case mEntry of
        Just entry | entry.canonical /= target -> entry.canonical <> " (" <> target <> ")"
        _ -> target
  elAttr "span" ("class" =: ("game-kw-interactive " <> classNames wrapStyle) <> "tabindex" =: "0") $ do
    elAttr "span" ("class" =: ("game-kw-badge " <> classNames kwBadgeStyle)) badgeContent
    divS tooltipCardStyle $ do
      divS (S.flexRow <> S.justifyBetween <> S.itemsCenter <> S.gap S.S2 <> S.mb S.S1) $ do
        elS "span" (S.fontCinzel <> S.textGoldBright <> S.textSm <> S.fontBold) (text displayName)
        elS "span" (S.textXs <> S.text S.Gray 4 <> S.uppercase <> S.trackingWider) (text catName)
      forM_ mActionColor renderActionColorChip
      divS (S.fontLora <> S.text S.Gray 2 <> S.leadingRelaxed <> S.textSm) $ do
        case mEntry of
          Just entry -> renderTooltipRichText entry.summary
          Nothing -> text ("Rules keyword: " <> target)

-- | Interactive mode rendering helper for plain text display labels.
renderInteractiveWikilinkText
  :: (DomBuilder t m) => Maybe Text -> Text -> Text -> Maybe GlossaryEntry -> m ()
renderInteractiveWikilinkText mActiveKw target dispText =
  renderInteractiveWikilinkContent mActiveKw target (text dispText)
