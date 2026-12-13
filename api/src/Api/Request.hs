module Api.Request where

import Data.Aeson.GADT.TH (deriveJSONGADT)
import Data.Constraint.Extras.TH (deriveArgDict)
import Data.GADT.Compare.TH (deriveGCompare, deriveGEq)
import Data.GADT.Show.TH (deriveGShow)
import Data.Text (Text)
import Data.UUID.Types (UUID)

import Core.Card.Exploration (ClockDeckId)
import Core.Primitives (ActorId, CardInstanceId, CardLocation, ChallengeId)
import Core.State (BattleRank, DivertDecision, ExplorationIntent, MapMode)
import Core.Stats (ResourceType)
import Core.Time (Duration)
import Data.Aeson (Value)

import Api.Types (ClientRole, CrisisTransitionOptions, PlayMode, StateUpdate)

data ApiRequest a where
  Join :: Text -> ApiRequest (Either Text UUID)
  SetRole :: ClientRole -> ApiRequest (Either Text ())
  SendChat :: Maybe ActorId -> Text -> ApiRequest () -- We'll get the message we sent as a push
  -- Game Actions (Mirrors Command enum)
  DrawCards :: ActorId -> ApiRequest (Either Text [StateUpdate])
  CommitHandCards
    :: ActorId -> ChallengeId -> [CardInstanceId] -> ApiRequest (Either Text [StateUpdate])
  PlayChallengeStack
    :: ActorId
    -> ChallengeId
    -> CardInstanceId
    -> [CardInstanceId]
    -> ApiRequest (Either Text [StateUpdate])
  Defend :: ActorId -> ChallengeId -> ApiRequest (Either Text [StateUpdate])
  PlanMove :: ActorId -> Int -> Int -> ApiRequest (Either Text [StateUpdate])
  PlanRankMove :: ActorId -> BattleRank -> CardInstanceId -> ApiRequest (Either Text [StateUpdate])
  SetMapMode :: MapMode -> ApiRequest (Either Text [StateUpdate])
  PlanAction
    :: ActorId
    -> CardInstanceId
    -> [CardInstanceId]
    -> Maybe ActorId
    -> ApiRequest (Either Text [StateUpdate])
  PlanTableAction
    :: ActorId
    -> CardInstanceId
    -> Int
    -> [CardInstanceId]
    -> Maybe ActorId
    -> ApiRequest (Either Text [StateUpdate])
  PlanNarrative
    :: ActorId
    -> [CardInstanceId]
    -> ResourceType
    -> Maybe ActorId
    -> ApiRequest (Either Text [StateUpdate])
  CancelPlan :: ActorId -> ApiRequest (Either Text [StateUpdate])
  StartResolution :: ApiRequest (Either Text [StateUpdate])
  SetDivertDecision :: ActorId -> DivertDecision -> ApiRequest (Either Text [StateUpdate])
  FinishDivert :: ApiRequest (Either Text [StateUpdate])
  LockDefenseAllocation :: ActorId -> ApiRequest (Either Text [StateUpdate])
  EndDefense :: ActorId -> ApiRequest (Either Text [StateUpdate])
  Reshuffle :: ActorId -> ApiRequest (Either Text [StateUpdate])
  AddStatus :: ActorId -> Text -> CardLocation -> ApiRequest (Either Text [StateUpdate])
  DestroyStatus :: ActorId -> Text -> Maybe CardInstanceId -> ApiRequest (Either Text [StateUpdate])
  AddConsequence
    :: ActorId -> Maybe Int -> Maybe ChallengeId -> ApiRequest (Either Text [StateUpdate])
  DestroyConsequence :: ActorId -> CardInstanceId -> ApiRequest (Either Text [StateUpdate])
  DiscardCards :: ActorId -> [CardInstanceId] -> ApiRequest (Either Text [StateUpdate])
  ReturnToDeck :: ActorId -> [CardInstanceId] -> ApiRequest (Either Text [StateUpdate])
  EndRound :: ApiRequest (Either Text [StateUpdate])
  UndoPhase :: ApiRequest (Either Text [StateUpdate])
  Pass :: ActorId -> ApiRequest (Either Text [StateUpdate])
  SaveCustomCard :: Value -> Text -> ApiRequest (Either Text ())
  -- Exploration & Chronometer Actions
  PlanExplorationIntent
    :: ActorId -> ExplorationIntent -> ApiRequest (Either Text [StateUpdate])
  SetVigilanceDial :: ActorId -> Int -> ApiRequest (Either Text [StateUpdate])
  SelectReadiedCard :: ActorId -> CardInstanceId -> ApiRequest (Either Text [StateUpdate])
  CommitVigilance :: ActorId -> ApiRequest (Either Text [StateUpdate])
  FormHandDraw :: ActorId -> ChallengeId -> ApiRequest (Either Text [StateUpdate])
  StopFormingHand :: ActorId -> ChallengeId -> ApiRequest (Either Text [StateUpdate])
  BailOutChallenge :: ActorId -> ChallengeId -> ApiRequest (Either Text [StateUpdate])
  InitiateTask :: ActorId -> CardInstanceId -> Int -> ApiRequest (Either Text [StateUpdate])
  AdvanceTimeManual :: Duration -> ApiRequest (Either Text [StateUpdate])
  DrawClockManual :: ClockDeckId -> ApiRequest (Either Text [StateUpdate])
  TransitionMode
    :: PlayMode -> Maybe CrisisTransitionOptions -> ApiRequest (Either Text [StateUpdate])

deriveGShow ''ApiRequest
deriveGEq ''ApiRequest
deriveGCompare ''ApiRequest
deriveArgDict ''ApiRequest
deriveJSONGADT ''ApiRequest
