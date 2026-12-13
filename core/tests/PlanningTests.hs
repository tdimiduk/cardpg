{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE LambdaCase #-}
{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}

module PlanningTests where

import Control.Monad.RWS (runRWST)
import Control.Monad.State (runState)
import Data.List.NonEmpty (NonEmpty (..))
import Data.Map.Strict qualified as Map
import System.Random (mkStdGen)
import Test.Tasty
import Test.Tasty.HUnit

import Core.Card
  ( CardInstance
  , ConsequenceCard (..)
  , CoreCard (..)
  , Identified (..)
  , ItemCard (..)
  , emptyCoreCard
  , withCost
  )
import Core.Hardcoded (fatigueCard)
import Core.Logic.Monad (runGameM)
import Core.Logic.Planning
import Core.NonEmptyText (unsafeNonEmptyText)
import Core.Primitives (ActorId (..), CardInstanceId (..), EquipSlot (..))
import Core.Rules (ActionDef (..), Rule (..))
import Core.State
  ( ActorState (..)
  , AssetState (..)
  , CardStack (..)
  , CoreCardState (..)
  , GameEnv (..)
  , GameEvent (..)
  , NarrativeStack (..)
  , PlannedAction (..)
  , RevealedEffect (..)
  , SpatialState (..)
  , TableActionStack (..)
  , TableCard (..)
  , TableState (..)
  , emptyCoreCardState
  )
import Core.Stats (ResourceType (..), Stats (..))

test_planningLogic :: TestTree
test_planningLogic =
  testGroup
    "Planning Logic"
    [ testCase "Standard Plan - Valid (with secret target)" test_standardValid
    , testCase "Standard Plan - Incomplete (Underpaid)" test_standardIncomplete
    , testCase "Standard Plan - Incomplete (Overpaid)" test_standardOverpaid
    , testCase "Narrative Plan - Valid" test_narrativeValid
    , testCase "Narrative Plan - Invalid (Empty)" test_narrativeInvalid
    , testCase "Table Card Action - Plan, Reveal, Cancel, and Expend" test_tableCardAction
    , testCase "Consequence Table Card Action - Plan and Reveal" test_consequenceTableAction
    , testCase "Surprised Actor - Cannot Plan Action or Cancel Surprise Pass" test_surprisedBlocked
    , testCase "Hand Limit - trimHandToLimit expends excess cards" test_trimHandToLimit
    ]

-- Helpers
dummyId :: Int -> CardInstanceId
dummyId i = CardInstanceId $ read $ "00000000-0000-0000-0000-0000000000" <> showOne i
  where
    showOne x = if x < 10 then "0" <> show x else show x

dummyActorId :: Int -> ActorId
dummyActorId i = ActorId $ read $ "00000000-0000-0000-0000-0000000001" <> showOne i
  where
    showOne x = if x < 10 then "0" <> show x else show x

mkCard :: Int -> Int -> CardInstance CoreCard
mkCard i costVal =
  Identified
    (dummyId i)
    (withCost costVal (emptyCoreCard (unsafeNonEmptyText "Test Card") (Stats 0 0 0)))

dummyEnv :: GameEnv
dummyEnv =
  GameEnv
    { fatigueCardTemplate = fatigueCard
    , statusCardTemplates = Map.empty
    , consequenceCardTemplates = Map.empty
    }

-- Tests

test_standardValid :: Assertion
test_standardValid = do
  let actionCard = mkCard 1 2 -- Cost 2
      r1 = mkCard 2 0
      r2 = mkCard 3 0
      tgt = Just (dummyActorId 1)
      result = validateStandardPlan actionCard [r1, r2] tgt

  case result of
    PlanValid (PStandard (CardStack ac res) mTgt) -> do
      assertEqual "Action card matches" (dummyId 1) ac.id
      assertEqual "Resources count matches" 2 (length res)
      assertEqual "Secret target preserved" tgt mTgt
    _ -> assertFailure $ "Expected PlanValid, got " <> show result

test_standardIncomplete :: Assertion
test_standardIncomplete = do
  let actionCard = mkCard 1 2 -- Cost 2
      r1 = mkCard 2 0
      result = validateStandardPlan actionCard [r1] Nothing -- Only 1 provided
  case result of
    PlanIncomplete need have -> do
      assertEqual "Needed" 2 need
      assertEqual "Have" 1 have
    _ -> assertFailure $ "Expected PlanIncomplete, got " <> show result

test_standardOverpaid :: Assertion
test_standardOverpaid = do
  let actionCard = mkCard 1 1 -- Cost 1
      r1 = mkCard 2 0
      r2 = mkCard 3 0
      result = validateStandardPlan actionCard [r1, r2] Nothing -- 2 provided

  -- Currently implementation requires exact match
  case result of
    PlanIncomplete need have -> do
      assertEqual "Needed" 1 need
      assertEqual "Have" 2 have
    _ -> assertFailure $ "Expected PlanIncomplete (Overpaid), got " <> show result

test_narrativeValid :: Assertion
test_narrativeValid = do
  let c1 = mkCard 1 0
      result = validateNarrativePlan [c1] Red Nothing

  case result of
    PlanValid (PNarrative (NarrativeStack ne col) mTgt) -> do
      assertEqual "Correct color" Red col
      assertEqual "Correct card count" 1 (length ne)
      assertEqual "Target is Nothing" Nothing mTgt
    _ -> assertFailure $ "Expected PlanValid, got " <> show result

test_narrativeInvalid :: Assertion
test_narrativeInvalid = do
  let result = validateNarrativePlan [] Red Nothing
  case result of
    PlanInvalid msg -> assertEqual "Error message" "no cards selected" msg
    _ -> assertFailure $ "Expected PlanInvalid, got " <> show result

test_tableCardAction :: Assertion
test_tableCardAction = do
  let tcId = dummyId 50
      r1 = mkCard 1 0
      r2 = mkCard 2 0
      tgt = Just (dummyActorId 2)
      actDef =
        ActionDef
          { name = unsafeNonEmptyText "Shield Bash"
          , cost = Nothing
          , effect = "Push target back."
          }
      shieldItem =
        ItemCard
          { name = unsafeNonEmptyText "Tower Shield"
          , tags = Nothing
          , severityTable = Nothing
          , portions = Nothing
          , passive = Nothing
          , rules = Just (RuleAction actDef :| [])
          , flavor = Nothing
          }
      actor =
        ActorState
          { name = "Knight"
          , actorType = "PC"
          , coreState = emptyCoreCardState{hand = [r1, r2]}
          , tableState =
              TableState (Map.singleton tcId (Identified tcId (TCItem shieldItem), Equipped SlotOffHand)) []
          , spatial = SpatialState 0 0 1 Nothing Nothing
          , plannedMove = Nothing
          , plannedRank = Nothing
          }
      gen = mkStdGen 1
      ((_, afterPlan, _), gen1) =
        runState (runRWST (runGameM (planTableAction tcId 0 [r1.id] tgt)) dummyEnv actor) gen

  assertEqual "Resource removed from hand" [r2] afterPlan.coreState.hand
  case afterPlan.coreState.planned of
    Just (PTableAction tas mTgt) -> do
      assertEqual "Table card id matches" tcId tas.tableCardId
      assertEqual "Committed resources match" [r1] tas.resources
      assertEqual "Secret target preserved" tgt mTgt
    other -> assertFailure $ "Expected PTableAction, got " <> show other

  let ((_, afterReveal, _), gen2) =
        runState (runRWST (runGameM revealPlannedActions) dummyEnv afterPlan) gen1
  case afterReveal.coreState.revealed of
    Just (RETableAction tas mTgt) -> do
      assertEqual "Revealed table card name" "Tower Shield" tas.tableCardName
      assertEqual "Revealed target matches" tgt mTgt
    other -> assertFailure $ "Expected RETableAction, got " <> show other

  let ((_, afterCancel, _), _) =
        runState (runRWST (runGameM cancelPlan) dummyEnv afterPlan) gen2
  assertEqual "Cancel returns committed resource to hand" 2 (length afterCancel.coreState.hand)
  assertEqual "Cancel clears plan" Nothing afterCancel.coreState.planned

  let ((_, afterExpend, _), _) =
        runState (runRWST (runGameM expendPlannedActions) dummyEnv afterPlan) gen2
  assertEqual "Expend moves committed resource to expended" [r1] afterExpend.coreState.expended
  assertEqual "Table card remains on table" 1 (Map.size afterExpend.tableState.assets)

test_consequenceTableAction :: Assertion
test_consequenceTableAction = do
  let consId = dummyId 60
      r1 = mkCard 1 0
      actDef =
        ActionDef
          { name = unsafeNonEmptyText "Push Through"
          , cost = Nothing
          , effect = "Remove this card."
          }
      consCard =
        ConsequenceCard
          { name = unsafeNonEmptyText "Pinned"
          , tags = Nothing
          , passive = Nothing
          , effects = Nothing
          , severity = 1
          , defeatsActor = False
          , notes = Nothing
          , rules = Just (RuleAction actDef :| [])
          }
      actor =
        ActorState
          { name = "Scout"
          , actorType = "PC"
          , coreState = emptyCoreCardState{hand = [r1]}
          , tableState = TableState Map.empty [Identified consId consCard]
          , spatial = SpatialState 0 0 1 Nothing Nothing
          , plannedMove = Nothing
          , plannedRank = Nothing
          }
      ((_, afterPlan, _), gen1) =
        runState (runRWST (runGameM (planTableAction consId 0 [r1.id] Nothing)) dummyEnv actor) (mkStdGen 1)

  assertEqual "Consequence action discovered" 1 (length (getActiveTableActions actor))
  case afterPlan.coreState.planned of
    Just (PTableAction tas Nothing) -> do
      assertEqual "Consequence card id matches" consId tas.tableCardId
      assertEqual "Consequence name matches" "Pinned" tas.tableCardName
      assertEqual "Committed resource matches" [r1] tas.resources
    other -> assertFailure $ "Expected PTableAction, got " <> show other

  let ((_, afterReveal, _), _) =
        runState (runRWST (runGameM revealPlannedActions) dummyEnv afterPlan) gen1
  case afterReveal.coreState.revealed of
    Just (RETableAction tas Nothing) ->
      assertEqual "Revealed consequence action" "Pinned" tas.tableCardName
    other -> assertFailure $ "Expected RETableAction, got " <> show other

test_surprisedBlocked :: Assertion
test_surprisedBlocked = do
  let c1 = mkCard 1 0
      actor =
        ActorState
          { name = "Ambushed"
          , actorType = "PC"
          , coreState = emptyCoreCardState{hand = [c1], planned = Just PPass, surprised = True}
          , tableState = TableState Map.empty []
          , spatial = SpatialState 0 0 1 Nothing Nothing
          , plannedMove = Nothing
          , plannedRank = Nothing
          }
      gen = mkStdGen 1
      ((_, afterPlan, evs), _) =
        runState (runRWST (runGameM (planAction c1.id [] Nothing)) dummyEnv actor) gen
  assertEqual "Plan stays PPass" (Just PPass) afterPlan.coreState.planned
  assertBool "IllegalAction emitted" (any (\case IllegalAction _ -> True; _ -> False) evs)

  let ((_, afterCancel, _), _) =
        runState (runRWST (runGameM cancelPlan) dummyEnv actor) gen
  assertEqual "Cannot cancel surprise pass" (Just PPass) afterCancel.coreState.planned

test_trimHandToLimit :: Assertion
test_trimHandToLimit = do
  let cards = [mkCard i 0 | i <- [1 .. 8]]
      actor =
        ActorState
          { name = "Hoarder"
          , actorType = "NPC"
          , coreState = emptyCoreCardState{hand = cards}
          , tableState = TableState Map.empty []
          , spatial = SpatialState 0 0 1 Nothing Nothing
          , plannedMove = Nothing
          , plannedRank = Nothing
          }
      ((_, afterTrim, _), _) =
        runState (runRWST (runGameM (trimHandToLimit 6)) dummyEnv actor) (mkStdGen 1)
  assertEqual "Hand trimmed to 6" 6 (length afterTrim.coreState.hand)
  assertEqual "2 excess cards expended" 2 (length afterTrim.coreState.expended)
