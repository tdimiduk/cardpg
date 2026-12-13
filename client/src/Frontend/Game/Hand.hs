{-# LANGUAGE DataKinds #-}
{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE RecursiveDo #-}
{-# LANGUAGE ScopedTypeVariables #-}

module Frontend.Game.Hand where

import Control.Monad (void)
import Control.Monad.Fix (MonadFix)
import Control.Monad.IO.Class (MonadIO)
import Data.List (find)
import Data.Map qualified as Map
import Data.Maybe (fromMaybe, isJust)
import Data.Set (Set)
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as T
import Reflex.Dom.Core hiding (button)

import Core.Card (CardInstance, CoreCard (..), Identified (..))
import Core.Logic.Planning (isDivertablePlan)
import Core.Primitives (ActorId, CardInstanceId)
import Core.Rules.Action (ActionDef)
import Core.State
  ( ActorState (..)
  , BattleRank
  , CardStack (..)
  , CoreCardState (..)
  , DivertDecision (..)
  , PlannedAction (..)
  , TableActionStack (..)
  , defaultHandLimit
  , plannedActionCards
  )
import Core.Util (tshow)
import Frontend.Card (CardDisplayMode (..), CardSettings (..), renderCoreCardWith)
import Frontend.Game.Class
import Frontend.Game.Defense (DefenseTarget (..))
import Frontend.Game.DefenseStaging
  ( DefenseStagingState (..)
  , allStagedDefenseIds
  , isDefenseStagingActive
  )
import Frontend.Game.PlannedAction (plannedActionWidget)
import Frontend.Game.Planning
import Frontend.Game.Staging (StagingEvents (..), stagingWidget)
import Frontend.Icons (iconSkipForward)
import Frontend.UI.Button (ButtonConfig (..), ButtonSize (..), ButtonVariant (..), button)

import Api.Request qualified as Req
import Api.Types (Phase (..))

import Frontend.Style qualified as FS
import Frontend.Style.Common (Style, classNames, componentS, divS, testId, textGoldBright)
import Frontend.Style.DSL qualified as S
import Frontend.Util (buildStableKeyMap, dynE)

-- | Styles for hand card hover interactions (transformer style)
cardHoverStyle :: Style
cardHoverStyle =
  S.transitionTransform
    <> S.duration200
    <> S.easeOut
    <> S.originBottom
    <> S.hover S.translateYNeg8
    <> S.hover (S.z 40)
    <> S.cursorPointer

-- | Styles for cards in staging mode (resource candidates)
resourceCandidateStyle :: Style
resourceCandidateStyle =
  S.hover S.translateYNeg4
    <> S.hover S.ring2
    <> S.hover (S.ring S.Amber 5)
    <> S.cursorPointer

handWidget
  :: (GameWidget t m, MonadIO m)
  => Maybe StagingState
  -- ^ Optional initial staging state
  -> Event t BattleRank
  -- ^ Start rank move staging
  -> Event t (CardInstanceId, Text, Int, ActionDef)
  -- ^ Start table card action staging
  -> Event t ActorId
  -- ^ Secret target click from MapBoard
  -> Dynamic t (Maybe DefenseTarget)
  -- ^ Active defense target (routes hand clicks to defense staging when open and 0 flips)
  -> Dynamic t DefenseStagingState
  -- ^ Shared defense staging state (owned by defenseModalWidget)
  -> Dynamic t (Identified ActorId ActorState)
  -> m (Dynamic t (Maybe StagingState), Dynamic t (Maybe RankMoveStaging), Event t CardInstanceId)
handWidget mInitialStaging rankMoveClickEvt tableActionClickEvt mapTargetClickEvt defenseTargetDyn defenseStagingDyn actorDyn = do
  let safeActor = (.content) <$> actorDyn
      actorId = (.id) <$> actorDyn
      handDyn = (.coreState.hand) <$> safeActor
      defenseModeDyn = zipDynWith isDefenseStagingActive defenseTargetDyn safeActor

  phaseDyn <- askPhase
  keyMapDyn <- buildStableKeyMap (.id) handDyn

  let cleanupModeDyn = ffor2 phaseDyn safeActor $ \ph act ->
        ph == Cleanup && length act.coreState.hand > defaultHandLimit
      divertModeDyn = ffor2 phaseDyn safeActor $ \ph act ->
        ph == Divert && maybe False isDivertablePlan act.coreState.planned

  rec (stagingState, validation) <-
        mkPlanBuilderLogic
          mInitialStaging
          safeActor
          selectEvt
          tableActionClickEvt
          toggleEvt
          (leftmost [stagingTargetEvt, Just <$> mapTargetClickEvt])
          ( leftmost
              [ clearEvt
              , void rankMoveClickEvt
              , void (ffilter id (updated defenseModeDyn))
              , void (ffilter id (updated cleanupModeDyn))
              ]
          )

      -- Cleanup hand-limit selection state
      let cleanupUpdateEvt =
            leftmost
              [ ffor cleanupCardClickEvt $ \cid cur ->
                  if Set.member cid cur then Set.delete cid cur else Set.insert cid cur
              , const Set.empty <$ cleanupExpendEvt
              , const Set.empty <$ ffilter not (updated cleanupModeDyn)
              ]
      cleanupSelectedDyn <- foldDyn ($) Set.empty cleanupUpdateEvt

      -- Rank Move Staging logic
      let rankMoveUpdateEvt =
            leftmost
              [ StartRankMove <$> rankMoveClickEvt
              , SelectDiscardId <$> discardEvt
              , ClearRankMove <$ cancelRankMoveEvt
              , ClearRankMove <$ commitRankMoveEvt
              , ClearRankMove <$ selectEvt
              , ClearRankMove <$ ffilter id (updated defenseModeDyn)
              ]
      rankMoveStaging <- foldDyn applyRankMoveUpdate Nothing rankMoveUpdateEvt

      -- Derived View Models
      let plannedActionDyn = (.coreState.planned) <$> safeActor
          stagedPlanDyn = zipDynWith buildStagedPlan safeActor stagingState

      -- Render UI
      ( selectEvt
        , toggleEvt
        , discardEvt
        , defClickEvt
        , cleanupCardClickEvt
        , cleanupExpendEvt
        , stagingTargetEvt
        , cancelRankMoveEvt
        , commitRankMoveEvt
        , clearEvt
        ) <-
        divS
          ( S.absolute
              <> S.bottom0
              <> S.left0
              <> S.right0
              <> S.pointerEventsNone
              <> S.z 40
              <> S.flex
              <> S.justifyBetween
              <> S.itemsEnd
              <> S.wFull
              <> S.px S.S8
              <> S.pb S.S4
          )
          $ do
            -- Layer 1: Main Layout (Flex Row) merged into parent
            (sel, tog, disc, defClk, clnClk, clnExp, overlayEvts, rankMoveOverlayEvts) <- do
              -- Left: Planned Action or No Action Button
              noActionClick <- divS (S.flex1 <> S.flex <> S.justifyCenter) $ do
                dynE $ ffor ((,,,,) <$> actorId <*> safeActor <*> plannedActionDyn <*> stagingState <*> phaseDyn) $ \case
                  (_, act, Nothing, Nothing, Planning) | not act.coreState.surprised -> do
                    button
                      def
                        { variant = VariantSecondary
                        , size = SizeMedium
                        , testId = Just "plan-no-action"
                        , extraStyle = S.pointerEventsAuto
                        }
                      $ divS (S.flex <> S.itemsCenter <> S.gap S.S2)
                      $ do
                        divS (S.w S.S4 <> S.h S.S4) iconSkipForward
                        text "No Action"
                  (aid, _, Just plan, _, _) -> do
                    plannedActionWidget (Identified aid plan)
                    return never
                  _ -> do
                    blank
                    return never

              -- Dispatch Pass request when "No Action" clicked
              let passReq = attachWith (\aid _ -> Req.Pass aid) (current actorId) noActionClick
              _ <- requestGame passReq

              -- Center: Hand & Staging Container
              (s, t, d, dc, cc, ce, oEvts, rmsOverlay) <-
                divS (S.relative <> S.flexCol <> S.itemsCenter <> S.pointerEventsNone <> S.gap S.S4) $ do
                  -- Layer 2: Action Staging Overlay
                  o <- dyn $ ffor (zipDyn actorId stagedPlanDyn) $ \case
                    (aid, Just sp) -> stagingWidget aid (constDyn sp) validation
                    _ -> return (StagingEvents never never never never)

                  -- Layer 2b: Rank Move Staging Overlay
                  rmsOv <- dyn $ ffor (zipDyn actorId rankMoveStaging) $ \case
                    (aid, Just rms) -> rankMoveStagingWidget aid (constDyn rms) safeActor
                    _ -> return (never, never)

                  -- Layer 2c: Cleanup Hand Limit Overlay
                  clnExpEv <- dynE $ ffor (zipDyn cleanupModeDyn actorId) $ \case
                    (True, aid) -> cleanupHandLimitWidget aid safeActor cleanupSelectedDyn
                    _ -> pure never

                  -- Layer 2d: Divert Decision Overlay (Crisis Resolve Step)
                  dyn_ $ ffor (zipDyn divertModeDyn actorId) $ \case
                    (True, aid) -> divertDecisionWidget aid safeActor
                    _ -> blank

                  -- Layer 2e: Diverted Pool Strip (cards from diverted stack usable alongside hand for defense)
                  divPoolClickEvt <- divertedPoolWidget safeActor defenseModeDyn defenseStagingDyn

                  -- Center: Hand Cards
                  (handS, handT, handD, handDef, handCln) <-
                    handCardsWidget
                      safeActor
                      stagedPlanDyn
                      rankMoveStaging
                      defenseModeDyn
                      defenseStagingDyn
                      cleanupModeDyn
                      cleanupSelectedDyn
                      plannedActionDyn
                      keyMapDyn

                  return (handS, handT, handD, leftmost [handDef, divPoolClickEvt], handCln, clnExpEv, o, rmsOv)

              -- Right: Spacer
              divS S.flex1 blank

              return (s, t, d, dc, cc, ce, oEvts, rmsOverlay)

            cancel <- switchHold never ((.cancel) <$> overlayEvts)
            unstageResource' <- switchHold never ((.unstage) <$> overlayEvts)
            targetSel <- switchHold never ((.selectTarget) <$> overlayEvts)
            commit <- switchHold never ((.commit) <$> overlayEvts)
            cancelRankMove <- switchHold never (fst <$> rankMoveOverlayEvts)
            commitRankMove <- switchHold never (snd <$> rankMoveOverlayEvts)

            return
              ( sel
              , leftmost [tog, unstageResource']
              , disc
              , defClk
              , clnClk
              , clnExp
              , targetSel
              , cancelRankMove
              , commitRankMove
              , leftmost [cancel, commit]
              )

  return (stagingState, rankMoveStaging, defClickEvt)

cleanupHandLimitWidget
  :: forall t m
   . (GameWidget t m)
  => ActorId
  -> Dynamic t ActorState
  -> Dynamic t (Set CardInstanceId)
  -> m (Event t ())
cleanupHandLimitWidget actorId actorDyn selectedDyn =
  componentS "cleanup-hand-limit" FS.altarStagingPanel $ do
    divS (S.flexCol <> S.itemsCenter <> S.gap S.S1) $ do
      divS
        ( S.cls "fantasy-font"
            <> S.textSm
            <> S.fontBold
            <> textGoldBright
            <> S.uppercase
            <> S.trackingWider
        )
        $ text ("Cleanup: Hand Limit (" <> tshow defaultHandLimit <> ")")
      divS (S.text S.Amber 3 <> S.textXs) $
        dynText $
          ffor2 actorDyn selectedDyn $ \act sel ->
            let excess = max 0 (length act.coreState.hand - defaultHandLimit)
             in "Expend at least "
                  <> tshow excess
                  <> " card(s) ("
                  <> tshow (Set.size sel)
                  <> " selected)"
    let disableExpendDyn = Set.null <$> selectedDyn
    expendClick <-
      button
        (def :: ButtonConfig t)
          { variant = VariantPrimary
          , size = SizeSmall
          , disabled = disableExpendDyn
          , testId = Just "cleanup-expend-btn"
          }
        $ text "Expend Selected"
    let expendReq =
          attachWith
            (\sel _ -> Req.DiscardCards actorId (Set.toList sel))
            (current selectedDyn)
            expendClick
    _ <- requestGame expendReq
    pure expendClick

-- | Overlay shown during the Crisis Divert phase for actors with a divertable revealed stack.
divertDecisionWidget
  :: forall t m
   . (GameWidget t m)
  => ActorId
  -> Dynamic t ActorState
  -> m ()
divertDecisionWidget actorId actorDyn =
  componentS "divert-decision-panel" FS.altarStagingPanel $ do
    divS (S.flexCol <> S.itemsCenter <> S.gap S.S1) $ do
      divS
        ( S.cls "fantasy-font"
            <> S.textSm
            <> S.fontBold
            <> textGoldBright
            <> S.uppercase
            <> S.trackingWider
        )
        $ text "Divert Decision"
      divS (S.text S.Gray 3 <> S.textXs <> S.textCenter) $
        dynText $
          ffor actorDyn $ \act ->
            let cardCount = maybe 0 (length . plannedActionCards) act.coreState.planned
             in "Cancel your revealed stack to add "
                  <> tshow cardCount
                  <> " card(s) to your Diverted Pool for defense?"
      divS (S.text S.Purple 3 <> S.textXs <> S.fontBold) $
        dynText $
          ffor actorDyn $ \act -> case act.coreState.divertChoice of
            Nothing -> "Decision: Pending (defaults to Keep)"
            Just DivertKeep -> "Decision: Keep Action"
            Just DivertToDefense -> "Decision: Divert to Defense"
            Just DivertRedacted -> "Decision: Recorded"

    divS (S.flex <> S.gap S.S2 <> S.wFull <> S.mt S.S2) $ do
      keepClick <-
        button
          (def :: ButtonConfig t)
            { variant = VariantSecondary
            , size = SizeSmall
            , extraStyle = S.flex1
            , testId = Just "divert-keep-btn"
            }
          $ text "Keep Action"
      divertClick <-
        button
          (def :: ButtonConfig t)
            { variant = VariantPrimary
            , size = SizeSmall
            , extraStyle = S.flex1
            , testId = Just "divert-action-btn"
            }
          $ text "Divert to Defense"
      let reqEvt =
            leftmost
              [ Req.SetDivertDecision actorId DivertKeep <$ keepClick
              , Req.SetDivertDecision actorId DivertToDefense <$ divertClick
              ]
      _ <- requestGame reqEvt
      pure ()

-- | Strip displaying temporary diverted cards usable alongside hand for defense.
divertedPoolWidget
  :: forall t m
   . (DomBuilder t m, PostBuild t m, MonadFix m, MonadHold t m)
  => Dynamic t ActorState
  -> Dynamic t Bool
  -> Dynamic t DefenseStagingState
  -> m (Event t CardInstanceId)
divertedPoolWidget actorDyn defenseModeDyn defenseStagingDyn = do
  let poolDyn = (.coreState.divertedPool) <$> actorDyn
  dynE $ ffor poolDyn $ \pool ->
    if null pool
      then pure never
      else componentS
        "diverted-pool-strip"
        ( S.pointerEventsAuto
            <> S.flexCol
            <> S.itemsCenter
            <> S.gap S.S1
            <> S.p S.S2
            <> S.rounded
            <> S.border1
            <> S.borderAlpha S.Purple 6 60
            <> S.bgAlpha S.Purple 12 40
        )
        $ do
          divS (S.textXs <> S.fontBold <> S.text S.Purple 3 <> S.uppercase <> S.trackingWider) $
            text ("Diverted Pool (" <> tshow (length pool) <> " — Defense Only, Expended in Cleanup)")
          evts <-
            divS (S.flex <> S.gap S.S2 <> S.itemsCenter <> S.justifyCenter) $
              mapM (renderDivertedCard defenseModeDyn defenseStagingDyn) pool
          pure (leftmost evts)
  where
    renderDivertedCard defModeDyn defStgDyn card = do
      let styleDyn = ffor2 defModeDyn defStgDyn $ \inDef defStg ->
            let isStaged = card.id `elem` allStagedDefenseIds defStg
                ringSt = if inDef && isStaged then S.cls "staged-gold-ring" else mempty
                hoverSt = if inDef then resourceCandidateStyle else S.opacity75
             in classNames (S.relative <> cardHandWidth <> ringSt <> hoverSt <> S.pointerEventsAuto)
      (cardEl, _) <-
        elDynAttr' "div" (ffor styleDyn $ \cls -> "class" =: cls <> testId "diverted-pool-card") $
          renderCoreCardWith (CardSettings CardFull) card.content
      pure $ gate (current defModeDyn) (card.id <$ domEvent Click cardEl)

rankMoveStagingWidget
  :: (GameWidget t m)
  => ActorId
  -> Dynamic t RankMoveStaging
  -> Dynamic t ActorState
  -> m (Event t (), Event t ())
rankMoveStagingWidget actorId rmsDyn actorDyn = do
  componentS
    "rank-move-staging"
    FS.altarStagingPanel
    $ do
      -- Header / Status
      divS (S.flexCol <> S.itemsCenter <> S.gap S.S1) $ do
        divS
          ( S.cls "fantasy-font"
              <> S.textSm
              <> S.fontBold
              <> textGoldBright
              <> S.uppercase
              <> S.trackingWider
          )
          $ text "Plan Rank Move"
        divS (S.text S.Gray 3 <> S.textXs) $ do
          dyn_ $ ffor rmsDyn $ \rms ->
            text $ "Moving to " <> T.pack (show rms.targetRank)

      -- Selected Card to Discard
      divS (S.flex <> S.justifyCenter <> S.itemsCenter <> S.mt S.S2 <> S.mb S.S2) $ do
        let selectedCardDyn = ffor2 rmsDyn actorDyn $ \rms actor ->
              rms.selectedDiscardId >>= \cid -> find (\c -> c.id == cid) actor.coreState.hand

        dyn_ $ ffor selectedCardDyn $ \case
          Nothing ->
            divS
              ( S.border1
                  <> S.border S.Gray 7
                  <> S.css "border-dashed" "border-style" "dashed"
                  <> S.rounded
                  <> S.p S.S4
                  <> S.w (S.Vh 9.6)
                  <> S.h (S.Vh 13.4)
                  <> S.flex
                  <> S.itemsCenter
                  <> S.justifyCenter
                  <> S.text S.Gray 4
                  <> S.textCenter
                  <> S.textXs
              )
              $ text "Select a card from hand to expend"
          Just card -> do
            divS
              ( S.relative
                  <> S.w (S.Vh 9.6)
                  <> S.h (S.Vh 13.4)
                  <> FS.ringDiscard
                  <> S.rounded
                  <> S.overflowHidden
              )
              $ divS
                ( S.absolute
                    <> S.css "origin-top-left" "transform-origin" "top left"
                    <> S.css "scale-card" "transform" "scale(0.6)"
                )
              $ renderCoreCardWith (CardSettings CardFull) card.content

      -- Controls
      divS (S.flex <> S.gap S.S2 <> S.wFull) $ do
        let cfg = def{extraStyle = S.flex1, size = SizeSmall}
        cancelEvt <-
          button cfg{variant = VariantSecondary, testId = Just "rank-staging-cancel"} $ text "Cancel"

        let validDyn = isJust . (.selectedDiscardId) <$> rmsDyn
            commitDisabled = not <$> validDyn

        commitEvt <-
          button cfg{variant = VariantPrimary, disabled = commitDisabled, testId = Just "rank-staging-commit"} $
            text "Commit"

        -- Commit request logic
        let planReq =
              attachWithMaybe
                ( \(rms, aid) _ -> do
                    Req.PlanRankMove aid rms.targetRank <$> rms.selectedDiscardId
                )
                (current ((,) <$> rmsDyn <*> constDyn actorId))
                commitEvt
        _ <- requestGame planReq

        return (cancelEvt, commitEvt)

handCardsWidget
  :: (DomBuilder t m, PostBuild t m, MonadFix m, MonadHold t m)
  => Dynamic t ActorState
  -> Dynamic t (Maybe StagedPlan)
  -- ^ Staged Plan (defines staging mode)
  -> Dynamic t (Maybe RankMoveStaging)
  -- ^ Rank Move Staging
  -> Dynamic t Bool
  -- ^ Defense staging active
  -> Dynamic t DefenseStagingState
  -- ^ Defense staging state
  -> Dynamic t Bool
  -- ^ Cleanup hand-limit mode active
  -> Dynamic t (Set CardInstanceId)
  -- ^ Cards selected for cleanup expending
  -> Dynamic t (Maybe PlannedAction)
  -- ^ Planned Action (defines hidden cards)
  -> Dynamic t (Map.Map CardInstanceId Int)
  -- ^ Stable sequence mappings for cards
  -> m
       ( Event t CardInstanceId
       , Event t CardInstanceId
       , Event t CardInstanceId
       , Event t CardInstanceId
       , Event t CardInstanceId
       )
handCardsWidget actor stagedPlan rankMoveStaging defenseModeDyn defenseStagingDyn cleanupModeDyn cleanupSelectedDyn plannedAction keyMapDyn = do
  divS (S.flex <> S.justifyCenter <> S.itemsEnd <> S.px S.S4 <> S.pointerEventsAuto) $ do
    let visibleHand =
          (\a sp plan -> filter (isCardVisible sp plan) a.coreState.hand)
            <$> actor
            <*> stagedPlan
            <*> plannedAction

        keyedHandMapDyn =
          ( \vis handKeys ->
              Map.fromList
                [ (StableHandKey seqNum c.id, c)
                | c <- vis
                , let seqNum = fromMaybe 0 (Map.lookup c.id handKeys)
                ]
          )
            <$> visibleHand
            <*> keyMapDyn

    cardClicksDyn <- divS (S.flex <> S.itemsEnd <> S.transitionOpacity <> S.duration200) $ do
      listWithKey keyedHandMapDyn $ \_key cardDyn -> do
        let isCandidate =
              (\sp inDef inCln c -> inDef || inCln || checkResourceCandidate sp c)
                <$> stagedPlan
                <*> defenseModeDyn
                <*> cleanupModeDyn
                <*> cardDyn
            isSelected = checkIsSelected <$> stagedPlan <*> cardDyn
            isDefSelected =
              (\defSt c -> c.id `elem` allStagedDefenseIds defSt)
                <$> defenseStagingDyn
                <*> cardDyn
            isCleanupSelected =
              (\sel c -> Set.member c.id sel)
                <$> cleanupSelectedDyn
                <*> cardDyn
            isDiscardSelected = ffor2 rankMoveStaging cardDyn $ \rms card ->
              case rms of
                Just r -> r.selectedDiscardId == Just card.id
                Nothing -> False

        let finalClassDyn =
              ffor
                ( (,,,,,)
                    <$> isCandidate
                    <*> isSelected
                    <*> isDefSelected
                    <*> isDiscardSelected
                    <*> isCleanupSelected
                    <*> ((,,,) <$> stagedPlan <*> rankMoveStaging <*> defenseModeDyn <*> cleanupModeDyn)
                )
                $ \(cand, sel, defSel, discSel, clnSel, (sp, rms, inDef, inCln)) ->
                  let
                    inStaging = isJust sp
                    inRankStaging = isJust rms
                    baseStyle = if cand then resourceCandidateStyle else cardHoverStyle

                    -- Interaction highlights
                    extraStyle
                      | inCln = if clnSel then FS.ringDiscard else mempty
                      | inDef = if defSel then S.cls "staged-gold-ring" else mempty
                      | inStaging = if sel then S.cls "staged-gold-ring" else mempty
                      | inRankStaging = if discSel then FS.ringDiscard else mempty
                      | otherwise = mempty
                   in
                    classNames $
                      S.relative <> cardHandWidth <> extraStyle <> baseStyle <> S.pointerEventsAuto <> S.group

        (e, _) <- elDynAttr' "div" (fmap ("class" =:) finalClassDyn) $ do
          dyn_ $ ffor cardDyn $ renderCoreCardWith (CardSettings CardFull) . (.content)

        let effectiveClick = domEvent Click e

        return (effectiveClick, cardDyn)

    let clickEventsMapDyn =
          ffor cardClicksDyn $ \m ->
            Map.elems $ Map.mapWithKey (\_ (clickEvt, cardDyn) -> tag (current (fmap (.id) cardDyn)) clickEvt) m
        flatClickId = switchDyn (leftmost <$> clickEventsMapDyn)

    -- Cleanup Click Event: fires when cleanup hand-limit mode is active
    let cleanupClickEvent =
          attachWithMaybe
            (\inCln cid -> if inCln then Just cid else Nothing)
            (current cleanupModeDyn)
            flatClickId

    -- Defense Click Event: fires when defense staging mode is active
    let defenseClickEvent =
          attachWithMaybe
            (\(inDef, inCln) cid -> if inDef && not inCln then Just cid else Nothing)
            (current ((,) <$> defenseModeDyn <*> cleanupModeDyn))
            flatClickId

    -- Select Action Event: Only fires when NEITHER cleanup, defense, action staging, nor rank move staging is active
    let selectEvent =
          attachWithMaybe
            ( \(sp, rms, inDef, inCln) cid ->
                if isJust sp || isJust rms || inDef || inCln then Nothing else Just cid
            )
            (current ((,,,) <$> stagedPlan <*> rankMoveStaging <*> defenseModeDyn <*> cleanupModeDyn))
            flatClickId

    -- Toggle Event: Only fires when IN action staging mode (and not defense/cleanup mode)
    let toggleEvent =
          attachWithMaybe
            (\(sp, inDef, inCln) cid -> if isJust sp && not inDef && not inCln then Just cid else Nothing)
            (current ((,,) <$> stagedPlan <*> defenseModeDyn <*> cleanupModeDyn))
            flatClickId

    -- Select Discard Event: Only fires when rank move staging is active (and not defense/cleanup mode)
    let discardEvent =
          attachWithMaybe
            (\(rms, inDef, inCln) cid -> if isJust rms && not inDef && not inCln then Just cid else Nothing)
            (current ((,,) <$> rankMoveStaging <*> defenseModeDyn <*> cleanupModeDyn))
            flatClickId

    return (selectEvent, toggleEvent, discardEvent, defenseClickEvent, cleanupClickEvent)

-- Additional atoms needed
-- Re-export styles from Frontend.Style as transformers
cardHandWidth :: Style
cardHandWidth = FS.cardHandWidth

isCardVisible :: Maybe StagedPlan -> Maybe PlannedAction -> CardInstance CoreCard -> Bool
isCardVisible stagedPlan plannedAction c =
  let hiddenInPlan = case plannedAction of
        Just plan -> c.id `elem` map (.id) (plannedActionCards plan)
        Nothing -> False
      hiddenInStaging = case stagedPlan of
        Just (StagedCoreStack s _) -> c.id == s.actionCard.id
        _ -> False
   in not hiddenInPlan && not hiddenInStaging

-- | Check if a card is a valid resource candidate (not the action itself)
checkResourceCandidate :: Maybe StagedPlan -> CardInstance CoreCard -> Bool
checkResourceCandidate sp c = case sp of
  Just (StagedCoreStack s _) -> c.id /= s.actionCard.id
  Just (StagedTableStack _ _) -> True
  Nothing -> False

-- | Check if a card is currently selected as a resource in staging
checkIsSelected :: Maybe StagedPlan -> CardInstance CoreCard -> Bool
checkIsSelected sp c = case sp of
  Just (StagedCoreStack s _) -> any (\r -> r.id == c.id) s.resources
  Just (StagedTableStack tas _) -> any (\r -> r.id == c.id) tas.resources
  Nothing -> False
