{-# LANGUAGE OverloadedRecordDot #-}

module Frontend.Game.PlannedAction
  ( plannedActionWidget
  ) where

import Control.Monad (void)
import Control.Monad.Fix (MonadFix)
import Reflex.Dom.Core hiding (button)

import Api.Request qualified as Req
import Data.Map qualified as Map

import Core.Card (Identified (..))
import Core.NonEmptyText (getRawText)
import Core.Primitives (ActorId)
import Core.Rules.Action (ActionDef (..))
import Core.State
  ( ActorState (..)
  , CardStack (..)
  , CoreCardState (..)
  , NarrativeStack (..)
  , PlannedAction (..)
  , TableActionStack (..)
  , plannedActionTarget
  )
import Core.Util (tshow)

import Frontend.Card (CardDisplayMode (..), CardSettings (..), renderCoreCard, renderCoreCardWith)
import Frontend.Game.Class
import Frontend.Game.Common (staticActionStackWidget)
import Frontend.Style (cardHandWidth, stagedResourceCard)
import Frontend.Style.Common (Style, divS, elS, elS', testId, textGoldBright)
import Frontend.Style.DSL qualified as S
import Frontend.Style.Layout
import Frontend.UI.Button

-- | "PLANNED" badge styling
plannedBadge :: Style
plannedBadge =
  S.absolute
    <> S.top (S.Rem (-0.75))
    <> S.left (S.Percent 50)
    <> S.css "-translate-x-1/2" "transform" "translateX(-50%)"
    <> S.bg S.Indigo 8
    <> S.textWhite
    <> S.fontSize 10
    <> S.uppercase
    <> S.fontBold
    <> S.px S.S2
    <> S.py S.S0_5
    <> S.rounded
    <> S.shadowXl
    <> S.z 50

-- | Action card hover/layout styling
actionCardHover :: Style
actionCardHover =
  S.z 20 <> S.shadow2Xl <> S.transitionTransform

-- | Card hover for narrative stacks
narrativeCardHover :: Style
narrativeCardHover = S.relative <> S.z 10 <> S.transitionTransform

plannedActionWidget
  :: (GameWidget t m)
  => Identified ActorId PlannedAction
  -> m ()
plannedActionWidget (Identified actorId planned) = colWith colStyle $ do
  actorsDyn <- askActors
  let isSurprisedDyn = ffor actorsDyn $ \actors ->
        maybe False (.coreState.surprised) (Map.lookup actorId actors)
      showRevise = case planned of
        PRedacted _ -> False
        _ -> True

  if showRevise
    then do
      dyn_ $ ffor isSurprisedDyn $ \isSurp ->
        if isSurp
          then blank
          else do
            e <-
              button
                def{variant = VariantDestructive, attributes = testId "revise-action"}
                $ text "↺ Revise"
            _ <- requestGame $ Req.CancelPlan actorId <$ e
            pure ()
    else blank

  -- Secret target badge (when a target was selected)
  case plannedActionTarget planned of
    Nothing -> blank
    Just tgtId ->
      divS
        ( S.px S.S2
            <> S.py S.S0_5
            <> S.rounded
            <> S.bg S.Red 11
            <> S.border1
            <> S.border S.Red 6
            <> S.textXs
            <> S.text S.Red 2
            <> S.fontBold
        )
        $ do
          text "Target: "
          dynText $ ffor actorsDyn $ \actors ->
            maybe "Unknown" (.name) (Map.lookup tgtId actors)

  case planned of
    PStandard (CardStack action resources) _ -> do
      void $
        staticActionStackWidget
          ( \r -> do
              (eRes, _) <-
                elS' "div" stagedResourceCard Map.empty $
                  renderCoreCardWith (CardSettings CardFull) r.content
              return (tag (constant r.id) (domEvent Click eRes))
          )
          ( \a -> do
              (eAct, _) <- elS'
                "div"
                ((S.relative <> cardHandWidth <> S.shrink0) <> actionCardHover)
                (testId "planned-action-card")
                $ do
                  renderCoreCard a.content
                  divS plannedBadge $ text "PLANNED"
              return (domEvent Click eAct)
          )
          resources
          action
    PTableAction tas _ -> do
      divS
        ( S.p S.S3
            <> S.rounded
            <> S.border1
            <> S.border S.Yellow 6
            <> S.bg S.Gray 11
            <> S.flexCol
            <> S.itemsCenter
            <> S.gap S.S1
        )
        $ do
          elS "div" (S.textXs <> S.text S.Gray 4 <> S.uppercase) $ text tas.tableCardName
          elS "div" (S.textSm <> S.fontBold <> textGoldBright) $ text (getRawText tas.actionDef.name)
          elS "div" (S.textXs <> S.text S.Gray 3) $
            text (tshow (length tas.resources) <> " card(s) committed")
    PNarrative (NarrativeStack cards _color) _ -> do
      rowGap (S.ml (S.Rem (-2))) $
        mapM_ (divS (narrativeCardHover <> cardHandWidth) . renderCoreCard . (.content)) cards
    PPass -> do
      dyn_ $ ffor isSurprisedDyn $ \isSurp ->
        if isSurp
          then divS (S.text S.Amber 4 <> S.fontBold <> S.textSm) $ text "Surprised (Skips Round 1)"
          else divS (S.text S.Gray 4 <> S.italic <> S.textSm) $ text "No action planned"
    PExploration _ -> do
      divS (S.text S.Gray 4 <> S.italic <> S.textSm) $ text "Exploration intent planned"
    PRedacted count -> do
      divS
        ( S.px S.S3
            <> S.py S.S2
            <> S.rounded
            <> S.border1
            <> S.border S.Indigo 7
            <> S.bg S.Gray 11
            <> S.textXs
            <> S.text S.Indigo 3
            <> S.fontBold
        )
        $ text ("Secret Plan (" <> tshow count <> " card(s))")
  where
    colStyle = S.gap S.S4 <> S.itemsCenter <> S.pointerEventsAuto
