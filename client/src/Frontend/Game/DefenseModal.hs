{-# LANGUAGE LambdaCase #-}
{-# LANGUAGE MonoLocalBinds #-}
{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE RecursiveDo #-}

module Frontend.Game.DefenseModal
  ( DefenseState (..)
  , defenseModalWidget
  ) where

import Control.Monad.IO.Class (MonadIO)
import Data.Functor (void)
import Data.Map qualified as Map
import Data.Maybe (fromMaybe)
import Data.Text (Text)
import Reflex.Dom.Core hiding (button)

import Api.Request qualified as Req
import Api.Types (StateUpdate)
import Core.Primitives (ActorId, CardInstanceId)
import Core.State (ActiveChallenge (..), ActorState)

import Frontend.Game.Class (GameWidget, askActors, askLogs, requestGame)
import Frontend.Game.Defense (DefenseAction (..), DefenseTarget (..))
import Frontend.Game.DefenseStaging
  ( DefenseStagingState (..)
  , DefenseStagingUpdate (..)
  , applyDefenseStagingUpdate
  , emptyDefenseStaging
  , isDefenseStagingActive
  )
import Frontend.Game.DefenseWidget (defenseWidget)
import Frontend.Game.SidebarRight (getActiveDefenseTarget, getIncomingDefenseTargets)
import Frontend.Util (widgetHoldE)

-- | Reactive defense modal state shared with the hand strip.
data DefenseState t = DefenseState
  { target :: Dynamic t (Maybe DefenseTarget)
  -- ^ Active defense target (Nothing when modal is closed)
  , staging :: Dynamic t DefenseStagingState
  -- ^ Shared "From Hand" defense staging state
  }

-- | Handles the defense modal overlay, shared "From Hand" staging state,
-- and maps defense actions to API requests.
defenseModalWidget
  :: (GameWidget t m, Adjustable t m, MonadIO m)
  => Dynamic t (Maybe ActorId)
  -> Event t ActorId
  -> Event t DefenseTarget
  -> Event t CardInstanceId
  -> m (DefenseState t)
defenseModalWidget selectedActorId resumeDefenseEvt openDefenseEvt defenseHandClickEvt = do
  actorsMapDyn <- askActors
  logsDyn <- askLogs
  let currentActorDyn = ffor2 selectedActorId actorsMapDyn $ \mAid actors ->
        mAid >>= (`Map.lookup` actors)

  rec let closePanelEvt = ffilter shouldClosePanel defenseWidgetEvt

      pb <- getPostBuild
      let actorSelectedOrBuildEvt = leftmost [updated selectedActorId, tag (current selectedActorId) pb]
          autoOpenEvt =
            attachWith
              (\(actorsMap, history) mActorId -> getActiveDefenseTarget mActorId actorsMap history)
              (current (zipDyn actorsMapDyn logsDyn))
              actorSelectedOrBuildEvt

          manualResumeEvt =
            attachWith
              (\(actorsMap, history) actorId -> getActiveDefenseTarget (Just actorId) actorsMap history)
              (current (zipDyn actorsMapDyn logsDyn))
              resumeDefenseEvt

      -- Defense modal state: Nothing = closed, Just target = open.
      -- Multi-threat allocation: clicking any active challenge or switching threat tabs
      -- opens that threat directly without blocking on other active defenses.
      let selectThreatEvt = fmapMaybe extractThreatTarget defenseWidgetEvt
      defenseTargetDyn <-
        holdDyn Nothing $
          leftmost
            [ Just <$> openDefenseEvt
            , Just <$> selectThreatEvt
            , autoOpenEvt
            , manualResumeEvt
            , Nothing <$ closePanelEvt
            ]

      let incomingThreatsDyn =
            ffor3 selectedActorId actorsMapDyn logsDyn getIncomingDefenseTargets

      let defenseModeDyn = ffor2 defenseTargetDyn currentActorDyn $ \mTarget mActor ->
            maybe False (isDefenseStagingActive mTarget) mActor

      -- Shared "From Hand" defense staging state
      let stagingUpdateEvt =
            buildStagingUpdates
              selectedActorId
              currentActorDyn
              defenseTargetDyn
              defenseModeDyn
              defenseHandClickEvt
              defenseWidgetEvt
      defenseStagingDyn <- foldDyn applyDefenseStagingUpdate emptyDefenseStaging stagingUpdateEvt

      dispatchDefenseRequests selectedActorId defenseTargetDyn defenseStagingDyn defenseWidgetEvt

      let triggerDyn = zipDyn defenseTargetDyn selectedActorId
          triggerWithMapEvt = attach (current actorsMapDyn) (updated triggerDyn)

      initialTrigger <- sample (current triggerDyn)
      initialActorsMap <- sample (current actorsMapDyn)

      let renderDefense target actorId actorState = do
            let actorStateDyn = ffor actorsMapDyn $ \m ->
                  fromMaybe actorState (Map.lookup actorId m)
            defenseWidget (constDyn target) incomingThreatsDyn actorStateDyn defenseStagingDyn

      let initialWidget = case initialTrigger of
            (Just target, Just actorId)
              | Just actorState <- Map.lookup actorId initialActorsMap ->
                  renderDefense target actorId actorState
            _ -> return never

      defenseWidgetEvt <- widgetHoldE initialWidget $ ffor triggerWithMapEvt $ \(actorsMap, (mTarget, mActorId)) ->
        case (mTarget, mActorId) of
          (Just target, Just actorId)
            | Just actorState <- Map.lookup actorId actorsMap ->
                renderDefense target actorId actorState
          _ -> return never
  pure
    DefenseState
      { target = defenseTargetDyn
      , staging = defenseStagingDyn
      }

buildStagingUpdates
  :: (Reflex t)
  => Dynamic t (Maybe ActorId)
  -> Dynamic t (Maybe ActorState)
  -> Dynamic t (Maybe DefenseTarget)
  -> Dynamic t Bool
  -> Event t CardInstanceId
  -> Event t DefenseAction
  -> Event t DefenseStagingUpdate
buildStagingUpdates selectedActorId currentActorDyn defenseTargetDyn defenseModeDyn defenseHandClickEvt defenseWidgetEvt =
  leftmost
    [ attachWithMaybe
        ( \(mTarget, mActor) cid -> case (mTarget, mActor) of
            (Just tgt, Just actor)
              | isDefenseStagingActive (Just tgt) actor ->
                  Just (StageDefenseCard tgt.challenge actor cid)
            _ -> Nothing
        )
        (current ((,) <$> defenseTargetDyn <*> currentActorDyn))
        defenseHandClickEvt
    , attachWithMaybe
        ( \(mTarget, mActor) act -> case act of
            UnstageCard cid -> Just (UnstageDefenseCard cid)
            PromoteCardToStack cid -> case (mTarget, mActor) of
              (Just tgt, Just actor) -> Just (PromoteDefenseStack tgt.challenge actor cid)
              _ -> Nothing
            DemoteStack -> Just DemoteDefenseStack
            ClearStagedHand -> Just ClearDefenseStaging
            CommitStagedHand -> Just ClearDefenseStaging
            FlipCard -> Just ClearDefenseStaging
            ClosePanel -> Just ClearDefenseStaging
            EndDefense -> Just ClearDefenseStaging
            BailOutAction _ -> Just ClearDefenseStaging
            TakeConsequence _ _ -> Nothing
            CommitVigilanceAction -> Nothing
            FormHandDrawAction -> Nothing
            StopFormingHandAction -> Nothing
            LockAllocationAction -> Nothing
            SelectThreatTarget _ -> Nothing
        )
        (current ((,) <$> defenseTargetDyn <*> currentActorDyn))
        defenseWidgetEvt
    , ClearDefenseStaging <$ updated selectedActorId
    , ClearDefenseStaging <$ updated (fmap (fmap (.challenge.id)) defenseTargetDyn)
    , ClearDefenseStaging <$ ffilter not (updated defenseModeDyn)
    , SanitizeDefenseStaging <$> fmapMaybe id (updated currentActorDyn)
    ]

-- | Dispatch API requests in strict sequential order:
-- 1. CommitHandCards (if hand cards are staged when FlipCard or CommitStagedHand fires)
-- 2. PlayChallengeStack (if a stack is staged when FlipCard or CommitStagedHand fires)
-- 3. Defend / AddConsequence / EndDefense / CommitVigilance / BailOutChallenge
dispatchDefenseRequests
  :: (GameWidget t m)
  => Dynamic t (Maybe ActorId)
  -> Dynamic t (Maybe DefenseTarget)
  -> Dynamic t DefenseStagingState
  -> Event t DefenseAction
  -> m ()
dispatchDefenseRequests selectedActorId defenseTargetDyn defenseStagingDyn defenseWidgetEvt = do
  let actionContextDyn = (,,) <$> selectedActorId <*> defenseTargetDyn <*> defenseStagingDyn
      handCommitReq =
        attachWithMaybe
          ( \(mAid, mTarget, st) act -> case (mAid, mTarget) of
              (Just aid, Just target)
                | isCommitAction act && not (null st.stagedHandCards) ->
                    Just (Req.CommitHandCards aid target.challenge.id st.stagedHandCards)
              _ -> Nothing
          )
          (current actionContextDyn)
          defenseWidgetEvt
      stackCommitReq =
        attachWithMaybe
          ( \(mAid, mTarget, st) act -> case (mAid, mTarget, st.stagedStackAction) of
              (Just aid, Just target, Just acId)
                | isCommitAction act ->
                    Just (Req.PlayChallengeStack aid target.challenge.id acId st.stagedStackResources)
              _ -> Nothing
          )
          (current actionContextDyn)
          defenseWidgetEvt
      otherDefenseReqs =
        attachWithMaybe
          ( \(mAid, mTarget, _) act -> do
              aid <- mAid
              target <- mTarget
              toDefenseRequest aid target act
          )
          (current actionContextDyn)
          defenseWidgetEvt

  void $ requestGame handCommitReq
  void $ requestGame stackCommitReq
  void $ requestGame otherDefenseReqs

shouldClosePanel :: DefenseAction -> Bool
shouldClosePanel = \case
  ClosePanel -> True
  EndDefense -> True
  BailOutAction _ -> True
  FlipCard -> False
  CommitStagedHand -> False
  UnstageCard _ -> False
  PromoteCardToStack _ -> False
  DemoteStack -> False
  ClearStagedHand -> False
  TakeConsequence _ _ -> False
  CommitVigilanceAction -> False
  FormHandDrawAction -> False
  StopFormingHandAction -> False
  LockAllocationAction -> False
  SelectThreatTarget _ -> False

extractThreatTarget :: DefenseAction -> Maybe DefenseTarget
extractThreatTarget = \case
  SelectThreatTarget t -> Just t
  FlipCard -> Nothing
  CommitStagedHand -> Nothing
  UnstageCard _ -> Nothing
  PromoteCardToStack _ -> Nothing
  DemoteStack -> Nothing
  ClearStagedHand -> Nothing
  TakeConsequence _ _ -> Nothing
  EndDefense -> Nothing
  ClosePanel -> Nothing
  CommitVigilanceAction -> Nothing
  FormHandDrawAction -> Nothing
  StopFormingHandAction -> Nothing
  BailOutAction _ -> Nothing
  LockAllocationAction -> Nothing

isCommitAction :: DefenseAction -> Bool
isCommitAction = \case
  FlipCard -> True
  CommitStagedHand -> True
  UnstageCard _ -> False
  PromoteCardToStack _ -> False
  DemoteStack -> False
  ClearStagedHand -> False
  TakeConsequence _ _ -> False
  EndDefense -> False
  ClosePanel -> False
  CommitVigilanceAction -> False
  FormHandDrawAction -> False
  StopFormingHandAction -> False
  BailOutAction _ -> False
  LockAllocationAction -> False
  SelectThreatTarget _ -> False

-- | Route a DefenseAction to the appropriate API request (excluding staged hand commits,
-- which are dispatched immediately before this request).
toDefenseRequest
  :: ActorId -> DefenseTarget -> DefenseAction -> Maybe (Req.ApiRequest (Either Text [StateUpdate]))
toDefenseRequest actorId target = \case
  FlipCard ->
    Just (Req.Defend actorId target.challenge.id)
  TakeConsequence mSev mCid ->
    Just (Req.AddConsequence actorId mSev mCid)
  EndDefense ->
    Just (Req.EndDefense actorId)
  CommitVigilanceAction ->
    Just (Req.CommitVigilance actorId)
  FormHandDrawAction ->
    Just (Req.FormHandDraw actorId target.challenge.id)
  StopFormingHandAction ->
    Just (Req.StopFormingHand actorId target.challenge.id)
  BailOutAction cid ->
    Just (Req.BailOutChallenge actorId cid)
  LockAllocationAction ->
    Just (Req.LockDefenseAllocation actorId)
  SelectThreatTarget _ -> Nothing
  CommitStagedHand -> Nothing
  UnstageCard _ -> Nothing
  PromoteCardToStack _ -> Nothing
  DemoteStack -> Nothing
  ClearStagedHand -> Nothing
  ClosePanel -> Nothing -- UI-only: no API call
