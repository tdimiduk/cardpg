{-# LANGUAGE OverloadedStrings #-}

module Frontend.Game.Planning
  ( StagingSource (..)
  , StagingState (..)
  , StagedPlan (..)
  , StableHandKey (..)
  , mkPlanBuilderLogic
  , StagUpdate (..)
  , applyUpdate
  , buildStagedPlan
  , stagedPlanTarget
  , RankMoveStaging (..)
  , RankMoveUpdate (..)
  , applyRankMoveUpdate
  ) where

import Control.Monad.Fix (MonadFix)
import Data.List (find)
import Data.Set (Set)
import Data.Set qualified as Set
import Data.Text (Text)
import Reflex

import Core.Card (Identified (..))
import Core.Logic.Planning
  ( PlanValidation (..)
  , validateStandardPlan
  , validateTableActionPlan
  )
import Core.Primitives (ActorId, CardInstanceId)
import Core.Rules.Action (ActionDef)
import Core.State
  ( ActorState (..)
  , BattleRank
  , CardStack (..)
  , CoreCardState (..)
  , TableActionStack (..)
  )

data StagingSource
  = StageCoreCard !CardInstanceId
  | StageTableAction !CardInstanceId !Text !Int !ActionDef
  deriving (Eq, Show)

-- Structural safety: An active staging state MUST have a strict action source
data StagingState = StagingState
  { stagedSource :: !StagingSource
  , stagedResourceIds :: !(Set CardInstanceId)
  , stagedTargetId :: !(Maybe ActorId)
  }
  deriving (Eq, Show)

data StagedPlan
  = StagedCoreStack !CardStack !(Maybe ActorId)
  | StagedTableStack !TableActionStack !(Maybe ActorId)
  deriving (Eq, Show)

stagedPlanTarget :: StagedPlan -> Maybe ActorId
stagedPlanTarget (StagedCoreStack _ tgt) = tgt
stagedPlanTarget (StagedTableStack _ tgt) = tgt

-- | Represents a card's stable position in the hand.
-- The Int is a monotonic sequence number that governs stable rendering order.
-- The CardInstanceId preserves the card's DOM identity for transition animations.
data StableHandKey = StableHandKey
  { sequenceNum :: !Int
  , instanceId :: !CardInstanceId
  }
  deriving (Eq)

instance Ord StableHandKey where
  compare k1 k2 = compare k1.sequenceNum k2.sequenceNum

data StagUpdate
  = SelectAction CardInstanceId
  | SelectTableAction CardInstanceId Text Int ActionDef
  | ToggleResource CardInstanceId
  | SelectTarget (Maybe ActorId)
  | Clear
  deriving (Eq, Show)

applyUpdate :: StagUpdate -> Maybe StagingState -> Maybe StagingState
applyUpdate (SelectAction cid) Nothing = Just $ StagingState (StageCoreCard cid) Set.empty Nothing
applyUpdate (SelectAction cid) (Just st) =
  if st.stagedSource == StageCoreCard cid
    then Nothing
    else Just $ StagingState (StageCoreCard cid) (Set.delete cid st.stagedResourceIds) st.stagedTargetId
applyUpdate (SelectTableAction tcId tcName actIdx actDef) Nothing =
  Just $ StagingState (StageTableAction tcId tcName actIdx actDef) Set.empty Nothing
applyUpdate (SelectTableAction tcId tcName actIdx actDef) (Just st) =
  let src = StageTableAction tcId tcName actIdx actDef
   in if st.stagedSource == src
        then Nothing
        else Just $ StagingState src Set.empty st.stagedTargetId
applyUpdate (ToggleResource _) Nothing = Nothing
applyUpdate (ToggleResource cid) (Just st)
  | st.stagedSource == StageCoreCard cid = Just st
  | Set.member cid st.stagedResourceIds =
      Just $ st{stagedResourceIds = Set.delete cid st.stagedResourceIds}
  | otherwise = Just $ st{stagedResourceIds = Set.insert cid st.stagedResourceIds}
applyUpdate (SelectTarget _) Nothing = Nothing
applyUpdate (SelectTarget mTgt) (Just st) =
  let nextTgt = if st.stagedTargetId == mTgt then Nothing else mTgt
   in Just $ st{stagedTargetId = nextTgt}
applyUpdate Clear _ = Nothing

mkPlanBuilderLogic
  :: (Reflex t, MonadHold t m, MonadFix m)
  => Maybe StagingState
  -- ^ Optional initial staging state
  -> Dynamic t ActorState
  -> Event t CardInstanceId -- Select Action Click
  -> Event t (CardInstanceId, Text, Int, ActionDef) -- Select Table Action Click
  -> Event t CardInstanceId -- Toggle Resource Click
  -> Event t (Maybe ActorId) -- Select Secret Target Click
  -> Event t () -- Clear/Cancel Click
  -> m (Dynamic t (Maybe StagingState), Dynamic t PlanValidation)
mkPlanBuilderLogic mInitialStaging actorState actionClick tableActionClick resourceClick targetClick clearClick = do
  let updateEvent =
        leftmost
          [ fmap SelectAction actionClick
          , fmap (\(tcId, tcName, idx, def) -> SelectTableAction tcId tcName idx def) tableActionClick
          , fmap ToggleResource resourceClick
          , fmap SelectTarget targetClick
          , fmap (const Clear) clearClick
          ]

  currentStaging <- foldDyn applyUpdate mInitialStaging updateEvent

  let validation = zipDynWith validateStaging actorState currentStaging

  return (currentStaging, validation)

-- | Safely build the StagedPlan for staging mode
buildStagedPlan :: ActorState -> Maybe StagingState -> Maybe StagedPlan
buildStagedPlan actor = \case
  Nothing -> Nothing
  Just staging ->
    let resources = filter (\(Identified i _) -> i `Set.member` staging.stagedResourceIds) actor.coreState.hand
     in case staging.stagedSource of
          StageCoreCard actId -> do
            actCard <- find (\(Identified i _) -> i == actId) actor.coreState.hand
            pure $ StagedCoreStack (CardStack actCard resources) staging.stagedTargetId
          StageTableAction tcId tcName actIdx actDef ->
            pure $
              StagedTableStack
                (TableActionStack tcId tcName actIdx actDef resources)
                staging.stagedTargetId

validateStaging :: ActorState -> Maybe StagingState -> PlanValidation
validateStaging actor st =
  case buildStagedPlan actor st of
    Nothing -> PlanInvalid "No action selected"
    Just (StagedCoreStack stack mTgt) -> validateStandardPlan stack.actionCard stack.resources mTgt
    Just (StagedTableStack tas mTgt) ->
      validateTableActionPlan
        tas.tableCardId
        tas.tableCardName
        tas.actionIndex
        tas.actionDef
        tas.resources
        mTgt

data RankMoveStaging = RankMoveStaging
  { targetRank :: !BattleRank
  , selectedDiscardId :: !(Maybe CardInstanceId)
  }
  deriving (Eq, Show)

data RankMoveUpdate
  = StartRankMove !BattleRank
  | SelectDiscardId !CardInstanceId
  | ClearRankMove
  deriving (Eq, Show)

applyRankMoveUpdate :: RankMoveUpdate -> Maybe RankMoveStaging -> Maybe RankMoveStaging
applyRankMoveUpdate (StartRankMove r) _ = Just $ RankMoveStaging r Nothing
applyRankMoveUpdate (SelectDiscardId cid) (Just rms) = Just $ rms{selectedDiscardId = Just cid}
applyRankMoveUpdate (SelectDiscardId _) Nothing = Nothing
applyRankMoveUpdate ClearRankMove _ = Nothing
