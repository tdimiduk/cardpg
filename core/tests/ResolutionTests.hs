{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}

module ResolutionTests where

import Control.Monad.RWS (runRWST)
import Control.Monad.State (runState)
import Data.Map.Strict qualified as Map
import System.Random (StdGen, mkStdGen)
import Test.Tasty
import Test.Tasty.HUnit

import Control.Lens ((&), (.~))
import Core.Card (CoreCard (..), Identified (..))
import Core.Hardcoded (fatigueCard)
import Core.Logic.Deck qualified as Logic
import Core.Logic.Monad (GameM, runGameM)
import Core.Logic.Planning qualified as Logic
import Core.Primitives (CardInstanceId (..), ChallengeId (..))
import Core.State
import Core.Stats (ResourceType (..))
import Data.Generics.Labels ()

test_resolutionCycle :: TestTree
test_resolutionCycle = testCase "Full Resolution Cycle" $ do
  let
    gen = mkStdGen 42
    env =
      GameEnv
        { fatigueCardTemplate = fatigueCard
        , statusCardTemplates = Map.empty
        , consequenceCardTemplates = Map.empty
        }

    -- ids
    c1Id = CardInstanceId (read "00000000-0000-0000-0000-000000000001")
    c2Id = CardInstanceId (read "00000000-0000-0000-0000-000000000002")
    c3Id = CardInstanceId (read "00000000-0000-0000-0000-000000000003")

    dummyCard = fatigueCard -- simple card

    -- Action card for planning test (ensure cost matches resource count)
    dummyActionCard = (fatigueCard :: CoreCard){cost = Just 1}

    card1 = Identified c1Id dummyActionCard
    card2 = Identified c2Id dummyCard
    card3 = Identified c3Id dummyCard

    initialCore =
      emptyCoreCardState
        { hand = [card1, card2, card3]
        }

    initialActor =
      ActorState
        { name = "Tester"
        , actorType = "PC"
        , coreState = initialCore
        , tableState = TableState Map.empty []
        , spatial = SpatialState 0 0 1 Nothing Nothing
        , plannedMove = Nothing
        , plannedRank = Nothing
        }

  -- 1. Plan Action (c1 with c2 as resource)
  let planAction = Logic.planAction c1Id [c2Id] Nothing
      ((_, actorAfterPlan, _), _) = runState (runRWST (runGameM planAction) env initialActor) gen

  -- Verify plan
  case actorAfterPlan.coreState.planned of
    Just (PStandard (CardStack ac res) _) -> do
      assertEqual "Action card correct" c1Id ac.id
      assertEqual "Resource card correct" [c2Id] (map (.id) res)
    Just _ -> assertFailure "unexpected action planned"
    Nothing -> assertFailure "Action should be planned"

  -- 2. Defend with c3
  let cid = ChallengeId (read "00000000-0000-0000-0000-000000000099")
  let dummyChallenge =
        mkActiveChallenge cid (CSAdHoc "Test Challenge" Nothing) 5 Red

  let _defendAction = Logic.flipCardForChallenge dummyChallenge :: GameM System.Random.StdGen ()
  -- TODO: check something about this defend action

  let actorWithDeck =
        initialActor
          & #coreState
            . #hand
            .~ [card1, card2]
          & #coreState
            . #deck
            .~ [card3]

      -- Plan again on this state
      ((_, actorAfterPlan2, _), gen2) = runState (runRWST (runGameM planAction) env actorWithDeck) gen

      -- Defend
      ((_, actorAfterDefend, _), gen3) =
        runState (runRWST (runGameM (Logic.flipCardForChallenge dummyChallenge)) env actorAfterPlan2) gen2

  -- Verify defense
  case actorAfterDefend.coreState.defending of
    Just (ActiveChallengeResolution c _ _ cards _ _) -> do
      assertEqual "Challenge Id matches" cid c.id
      assertEqual "Defending flipped cards has c3" [c3Id] (map (.id) cards)
    Nothing -> assertFailure "Expected defending state"

  -- 3. Resolve Round (End Defense + Expend Planned)
  let resolveAction = do
        Logic.endDefense
        Logic.expendPlannedActions

      ((_, actorFinal, _), _) = runState (runRWST (runGameM resolveAction) env actorAfterDefend) gen3

  -- Verify cleanup
  assertEqual "Defending stack empty" Nothing actorFinal.coreState.defending
  assertEqual "Planned action empty" Nothing actorFinal.coreState.planned

  let expendedPile = map (.id) actorFinal.coreState.expended
  assertBool "c1 (action) in expended" (c1Id `elem` expendedPile)
  assertBool "c2 (resource) in expended" (c2Id `elem` expendedPile)
  assertBool "c3 (defense) in expended" (c3Id `elem` expendedPile)
