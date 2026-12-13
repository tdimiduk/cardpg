{-# LANGUAGE OverloadedStrings #-}

module Frontend.Game.Staging where

import Control.Monad.Fix (MonadFix)
import Reflex.Dom.Core hiding (button)

import Api.Request qualified as Req

import Core.Card (CardInstance, CoreCard (..), Identified (..))
import Core.DSL (toText)
import Core.Logic.Planning (PlanValidation (..))
import Core.Logic.Status (isDefeated)
import Core.NonEmptyText (getRawText)
import Core.Primitives (ActorId, CardInstanceId)
import Core.Rules.Action (ActionDef (..))
import Core.State (ActorState (..), CardStack (..), TableActionStack (..))
import Core.Util (tshow)

import Data.Map qualified as Map
import Data.Maybe (fromMaybe)
import Data.Monoid (Sum (..))
import Frontend.Card
  ( CardDisplayMode (..)
  , CardSettings (..)
  , StatsDisplayMode (..)
  , StatsSettings (..)
  , renderCoreCardWith
  , renderStatsWith
  )
import Frontend.Render.Common (IconMode (..))
import Frontend.Style
  ( altarStagingPanel
  , plannedCardOverlap
  , stagedActionCard
  , stagedResourceCard
  )
import Frontend.Style.Common
import Frontend.Style.DSL qualified as S
import Frontend.Style.Layout (rowWith)

import Frontend.Game.Class
import Frontend.Game.Planning (StableHandKey (..), StagedPlan (..), stagedPlanTarget)
import Frontend.UI.Button
import Frontend.Util (buildStableKeyMap)

data StagingEvents t = StagingEvents
  { cancel :: Event t ()
  , unstage :: Event t CardInstanceId
  , selectTarget :: Event t (Maybe ActorId)
  , commit :: Event t ()
  }

-- | The Staging Widget handles the UI for building a plan (ACTION + RESOURCE + SECRET TARGET)
-- It appears as an overlay when an action card or table card action is selected.
stagingWidget
  :: (GameWidget t m)
  => ActorId
  -> Dynamic t StagedPlan
  -> Dynamic t PlanValidation
  -> m (StagingEvents t)
stagingWidget actorId stagedPlanDyn validation = do
  -- Staging UI Container
  componentS
    "action-staging"
    altarStagingPanel
    $ do
      -- Header / Status
      stagingStatusHeader validation

      -- Secret Target Picker
      targetEvt <- stagingTargetPicker actorId (stagedPlanTarget <$> stagedPlanDyn)

      -- Live Stat Totals & Staged Cards Row (Core Action vs Table Action)
      cardsEvtsDyn <- dyn $ ffor stagedPlanDyn $ \case
        StagedCoreStack stk _ -> do
          stagingStats (constDyn stk)
          stagedCardsRow (constDyn stk)
        StagedTableStack tas _ -> do
          stagedTableActionView tas

      clickAction <- switchHold never (fst <$> cardsEvtsDyn)
      clickResource <- switchHold never (snd <$> cardsEvtsDyn)

      -- Controls
      (cancelClick, commitClick) <- stagingControls validation

      -- Commit Request logic
      let planReq =
            attachWith
              ( \staged _ -> case staged of
                  StagedCoreStack stk mTgt ->
                    Req.PlanAction actorId stk.actionCard.id (map (.id) stk.resources) mTgt
                  StagedTableStack tas mTgt ->
                    Req.PlanTableAction actorId tas.tableCardId tas.actionIndex (map (.id) tas.resources) mTgt
              )
              (current stagedPlanDyn)
              commitClick

      _ <- requestGame planReq

      -- Combine cancels (Clicking the ACTION card also cancels/unstages it)
      return $
        StagingEvents
          { cancel = leftmost [cancelClick, clickAction]
          , unstage = clickResource
          , selectTarget = targetEvt
          , commit = commitClick
          }

stagingTargetPicker
  :: (GameWidget t m)
  => ActorId
  -> Dynamic t (Maybe ActorId)
  -> m (Event t (Maybe ActorId))
stagingTargetPicker selfId selectedTargetDyn = do
  actorsDyn <- askActors
  let candidateActorsDyn =
        Map.filterWithKey (\aid a -> aid /= selfId && not (isDefeated a)) <$> actorsDyn
  componentS
    "staging-target-picker"
    (S.flex <> S.flexWrap <> S.itemsCenter <> S.justifyCenter <> S.gap S.S1)
    $ do
      elS "span" (S.textXs <> S.text S.Gray 4 <> S.fontBold <> S.uppercase <> S.trackingWider) $
        text "Target:"
      let noneStyleDyn = ffor selectedTargetDyn $ \case
            Nothing ->
              S.px S.S2
                <> S.py S.S0_5
                <> S.rounded
                <> S.textXs
                <> S.fontBold
                <> S.bg S.Gray 8
                <> S.textWhite
                <> S.border1
                <> S.border S.Yellow 5
                <> S.cursorPointer
            Just _ ->
              S.px S.S2
                <> S.py S.S0_5
                <> S.rounded
                <> S.textXs
                <> S.bg S.Gray 11
                <> S.text S.Gray 4
                <> S.border1
                <> S.border S.Gray 9
                <> S.hover (S.border S.Gray 6)
                <> S.cursorPointer
      (noneEl, _) <-
        elDynAttr'
          "button"
          ( ffor noneStyleDyn $ \s -> "type" =: "button" <> "class" =: classNames s <> testId "target-option-none"
          )
          $ text "None"
      let noneEvt = Nothing <$ domEvent Click noneEl

      actorClicksDyn <- listWithKey candidateActorsDyn $ \aid actorDyn -> do
        let isChosenDyn = (== Just aid) <$> selectedTargetDyn
            chipStyleDyn = ffor isChosenDyn $ \isChosen ->
              if isChosen
                then
                  S.px S.S2
                    <> S.py S.S0_5
                    <> S.rounded
                    <> S.textXs
                    <> S.fontBold
                    <> S.bg S.Red 10
                    <> S.textWhite
                    <> S.border1
                    <> S.border S.Red 4
                    <> S.cursorPointer
                else
                  S.px S.S2
                    <> S.py S.S0_5
                    <> S.rounded
                    <> S.textXs
                    <> S.bg S.Gray 11
                    <> S.text S.Gray 3
                    <> S.border1
                    <> S.border S.Gray 9
                    <> S.hover (S.border S.Red 6)
                    <> S.cursorPointer
        (btnEl, _) <-
          elDynAttr'
            "button"
            ( ffor2 chipStyleDyn actorDyn $ \s act ->
                "type" =: "button"
                  <> "class" =: classNames s
                  <> testId ("target-option-" <> act.name)
            )
            $ dynText ((.name) <$> actorDyn)
        pure (Just aid <$ domEvent Click btnEl)

      let actorEvt = switchDyn (leftmost . Map.elems <$> actorClicksDyn)
      pure (leftmost [noneEvt, actorEvt])

stagedTableActionView
  :: (DomBuilder t m, PostBuild t m, MonadHold t m, MonadFix m)
  => TableActionStack
  -> m (Event t (), Event t CardInstanceId)
stagedTableActionView tas = do
  divS (S.flexCol <> S.itemsCenter <> S.gap S.S2) $ do
    divS
      ( S.p S.S2
          <> S.rounded
          <> S.border1
          <> S.border S.Yellow 6
          <> S.bg S.Gray 11
          <> S.textCenter
          <> S.flexCol
          <> S.gap S.S1
      )
      $ do
        elS "div" (S.textXs <> S.text S.Gray 4 <> S.uppercase <> S.trackingWider) $
          text ("Table Card: " <> tas.tableCardName)
        elS "div" (S.textSm <> S.fontBold <> textGoldBright) $
          text (getRawText tas.actionDef.name)
        case tas.actionDef.cost of
          Nothing -> blank
          Just c -> elS "div" (S.textXs <> S.text S.Amber 3) $ text ("Cost: " <> toText c)
        elS "div" (S.textXs <> S.text S.Gray 3) $ text (toText tas.actionDef.effect)

    -- Committed hand cards (optional face-down resources)
    if null tas.resources
      then do
        elS "div" (S.textXs <> S.text S.Gray 4 <> S.italic) $
          text "Click hand cards below to commit face down (optional)"
        pure (never, never)
      else do
        clickEvts <-
          rowWith (S.itemsCenter <> plannedCardOverlap) $
            mapM
              ( \(r :: CardInstance CoreCard) -> do
                  (eRes, _) <-
                    elAttr'
                      "div"
                      ("class" =: classNames stagedResourceCard <> testId "staged-resource")
                      $ renderCoreCardWith (CardSettings CardFull) r.content
                  pure (r.id <$ domEvent Click eRes)
              )
              tas.resources
        pure (never, leftmost clickEvts)

stagingStatusHeader
  :: (DomBuilder t m, PostBuild t m)
  => Dynamic t PlanValidation
  -> m ()
stagingStatusHeader validation = do
  divS (S.flexCol <> S.itemsCenter <> S.gap S.S2) $ do
    elAttr
      "div"
      ( testId "staging-status"
          <> "class"
            =: classNames
              ( S.cls "fantasy-font"
                  <> S.textSm
                  <> S.fontBold
                  <> textGoldBright
                  <> S.uppercase
                  <> S.trackingWider
              )
      )
      $ do
        text "Preparing Action"
        dyn_ $ ffor validation $ \case
          PlanIncomplete cost provided -> text $ " " <> tshow provided <> "/" <> tshow cost
          PlanValid _ -> text " ✅"
          _ -> blank

stagedCardsRow
  :: (DomBuilder t m, PostBuild t m, MonadHold t m, MonadFix m)
  => Dynamic t CardStack
  -> m (Event t (), Event t CardInstanceId)
stagedCardsRow actionStackDyn = do
  divS (S.flex <> S.justifyCenter) $ do
    let stagedResourcesDyn = fmap (.resources) actionStackDyn
        stagedActionDyn = fmap (.actionCard) actionStackDyn

    resourceKeyMapDyn <- buildStableKeyMap (.id) stagedResourcesDyn

    let stagedResourceMapDyn =
          ( \vis resourceKeys ->
              Map.fromList
                [ (StableHandKey (-seqNum) c.id, c)
                | c <- vis
                , let seqNum = fromMaybe 0 (Map.lookup c.id resourceKeys)
                ]
          )
            <$> stagedResourcesDyn
            <*> resourceKeyMapDyn

    rowWith (S.itemsCenter <> plannedCardOverlap) $ do
      clickResourceMapDyn <- listWithKey stagedResourceMapDyn $ \_key rDyn -> do
        let stagedResourceCls = classNames stagedResourceCard
        (eRes, _) <- elAttr'
          "div"
          ("class" =: stagedResourceCls <> testId "staged-resource")
          $ do
            dyn_ $ fmap (renderCoreCardWith (CardSettings CardFull) . (.content)) rDyn
        return (tag (current ((.id) <$> rDyn)) (domEvent Click eRes))

      let clickResource = switchDyn (leftmost . Map.elems <$> clickResourceMapDyn)

      -- Action card (top/right)
      let stagedActionCls = classNames stagedActionCard
      (eAct, _) <- elAttr'
        "div"
        ("class" =: stagedActionCls <> testId "staged-action")
        $ do
          dyn_ $ fmap (renderCoreCardWith (CardSettings CardFull) . (.content)) stagedActionDyn
      let clickAction = domEvent Click eAct

      return (clickAction, clickResource)

stagingControls
  :: (DomBuilder t m, PostBuild t m)
  => Dynamic t PlanValidation
  -> m (Event t (), Event t ())
stagingControls validation = do
  divS (S.flex <> S.gap S.S2 <> S.wFull) $ do
    let cfg = def{extraStyle = S.flex1, size = SizeSmall}
    -- Cancel Button (Secondary)
    cancelEvt <-
      button cfg{variant = VariantSecondary, testId = Just "staging-cancel"} $ text "Cancel"

    -- Commit Button (Primary, disabled if invalid)
    let validDyn = ffor validation $ \case PlanValid _ -> True; _ -> False
        commitDisabled = not <$> validDyn

    commitEvt <-
      button
        cfg{variant = VariantPrimary, disabled = commitDisabled, testId = Just "staging-commit"}
        $ text "Commit"

    return (cancelEvt, commitEvt)

stagingStats
  :: (DomBuilder t m, PostBuild t m)
  => Dynamic t CardStack
  -> m ()
stagingStats stackDyn = do
  let totalStats = ffor stackDyn $ \planStack ->
        let toSum = fmap Sum
            fromSum = fmap getSum
            actionStats = toSum planStack.actionCard.content.stats
            resStats = mconcat $ map (toSum . (.content.stats)) planStack.resources
         in fromSum (actionStats <> resStats)

  divS (S.flex <> S.gap S.S2 <> S.itemsCenter <> S.textWhite) $ do
    dyn_ $ ffor totalStats $ \s ->
      renderStatsWith (StatsSettings StatsRow IconBlock) s
