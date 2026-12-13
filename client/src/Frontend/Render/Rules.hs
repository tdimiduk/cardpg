{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}

-- | Explicit HTML rendering functions for rules and rich text.
-- | These replace the RenderStrategy 'HtmlMode instances for rule types.
module Frontend.Render.Rules
  ( renderRule
  , renderRichText
  , renderInline
  , renderAttackDef
  , renderDifficulty
  , renderStatValue
  , renderResourceType
  , tryRenderInlineDsl
  ) where

import Data.List.NonEmpty qualified as NE
import Data.Text (Text)
import Reflex.Dom.Core hiding (Space)
import Text.Megaparsec (eof, parseMaybe)

import Core.DSL (tryChoice)
import Core.Glossary (glossary, lookupGlossary)
import Core.Language (TextStyle (..))
import Core.Layout hiding (renderLayoutItem)
import Core.NonEmptyText (getRawText)
import Core.RichText (Inline (..), RichText (..), getInlines, richTextParser)
import Core.Rules
  ( AttackDef (..)
  , Rule (..)
  , actionParser
  , approachParser
  , attackParser
  , defendParser
  , layoutAttackDef
  , layoutRule
  , ongoingParser
  , passiveParser
  , taskParser
  , triggerParser
  )
import Core.Stats (Difficulty (..), StatValue (..))
import Core.Util (tshow)

import Frontend.Render.Common (IconMode (..), renderResourceType)
import Frontend.Render.Wikilink (renderInteractiveWikilinkText)

--------------------------------------------------------------------------------
-- Core Rendering Primitives
--------------------------------------------------------------------------------

-- | Render a StatValue as an icon with a number
renderStatValue :: (DomBuilder t m) => IconMode -> StatValue -> m ()
renderStatValue mode s = renderResourceType mode s.color $ Just $ tshow s.value

-- | Render a Difficulty as an icon with a number
renderDifficulty :: (DomBuilder t m) => IconMode -> Difficulty -> m ()
renderDifficulty mode d = renderResourceType mode d.attribute $ Just $ tshow d.value

--------------------------------------------------------------------------------
-- Inline and RichText Rendering
--------------------------------------------------------------------------------

-- | Render a single Inline element
renderInline :: (DomBuilder t m) => Inline -> m ()
renderInline (TextRun style content) =
  case style of
    Nothing -> text (getRawText content)
    Just Bold -> el "b" $ text (getRawText content)
    Just Italic -> el "i" $ text (getRawText content)
    Just GameKeyword -> el "strong" $ text (getRawText content)
renderInline (ColorSymbol r) = renderResourceType IconInline r Nothing
renderInline (ColorValue v) = renderStatValue IconInline v
renderInline (DifficultyValue d) = renderDifficulty IconInline d
renderInline Break = el "br" $ pure ()
renderInline (Wikilink target mLabel) =
  let targetTxt = getRawText target
      displayTxt = maybe targetTxt getRawText mLabel
      mEntry = lookupGlossary targetTxt glossary
   in renderInteractiveWikilinkText Nothing targetTxt displayTxt mEntry
renderInline (MarkdownLink target label) =
  elAttr "a" ("href" =: getRawText target) $ text (getRawText label)

-- | Render a RichText as a sequence of Inlines
renderRichText :: (DomBuilder t m) => RichText -> m ()
renderRichText rt = mapM_ renderInline (getInlines rt)

--------------------------------------------------------------------------------
-- Layout Rendering
--------------------------------------------------------------------------------

renderLayoutItem :: (DomBuilder t m) => LayoutItem -> m ()
renderLayoutItem (Keyword t) = el "strong" $ text t
renderLayoutItem (Symbol r t) = renderResourceType IconInline r t
renderLayoutItem (Literal t) = text t
renderLayoutItem (RichContent rt) = renderRichText rt
renderLayoutItem (Group items) = do
  text "("
  mapM_ renderLayoutItem items
  text ")"
renderLayoutItem Space = text " "

renderLayout :: (DomBuilder t m) => [LayoutItem] -> m ()
renderLayout = mapM_ renderLayoutItem

--------------------------------------------------------------------------------
-- Rule Definition Rendering
--------------------------------------------------------------------------------

-- | Render an AttackDef using Layout
-- "Attack" keyword is now handled in the layout
renderAttackDef :: (DomBuilder t m) => AttackDef -> m ()
renderAttackDef = renderLayout . layoutAttackDef

-- | Render any Rule variant using Layout
renderRule :: (DomBuilder t m) => Rule -> m ()
renderRule rule = renderLayout (layoutRule rule)

-- | Attempt to parse an inline code snippet as CardPG DSL (attack, structured rule,
-- or rich text containing DSL symbols/wikilinks). Returns Nothing if the text is
-- plain prose or a syntax template without concrete DSL tokens.
tryRenderInlineDsl :: (DomBuilder t m) => Text -> Maybe (m ())
tryRenderInlineDsl input =
  case parseMaybe (attackParser <* eof) input of
    Just atk -> Just (renderAttackDef atk)
    Nothing ->
      case parseMaybe (structuredRuleParser <* eof) input of
        Just rule -> Just (renderRule rule)
        Nothing ->
          case parseMaybe (richTextParser <* eof) input of
            Just rt | hasDslInline rt -> Just (renderRichText rt)
            _ -> Nothing
  where
    structuredRuleParser =
      tryChoice
        [ RuleOngoing <$> ongoingParser
        , RulePassive <$> passiveParser
        , RuleTask <$> taskParser
        , RuleTrigger <$> triggerParser
        , RuleDefend <$> defendParser
        , RuleApproach <$> approachParser
        , RuleAction <$> actionParser
        ]
    hasDslInline rt = any isDslInline (NE.toList (getInlines rt))
    isDslInline = \case
      ColorSymbol _ -> True
      ColorValue _ -> True
      DifficultyValue _ -> True
      Wikilink _ _ -> True
      _ -> False
