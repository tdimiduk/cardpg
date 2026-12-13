{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE LambdaCase #-}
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
import Core.Logic.Combat (computeChallengeResolutionDetails)
import Core.Logic.Deck qualified as Logic
import Core.Logic.Monad (GameM, runGameM)
import Core.Logic.Planning qualified as Logic
import Core.Primitives (CardInstanceId (..), ChallengeId (..))
import Core.Rules (DefendDef (..), Rule (..))
import Core.State
import Core.Stats (ResourceType (..), StackPower (..), Stats (..))
import Data.Generics.Labels ()
import Data.List.NonEmpty (NonEmpty (..))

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
  case Map.lookup cid actorAfterDefend.coreState.defending of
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
  assertEqual "Defending stack empty" Map.empty actorFinal.coreState.defending
  assertEqual "Planned action empty" Nothing actorFinal.coreState.planned

  let expendedPile = map (.id) actorFinal.coreState.expended
  assertBool "c1 (action) in expended" (c1Id `elem` expendedPile)
  assertBool "c2 (resource) in expended" (c2Id `elem` expendedPile)
  assertBool "c3 (defense) in expended" (c3Id `elem` expendedPile)

test_divertAndMultiThreat :: TestTree
test_divertAndMultiThreat =
  testGroup
    "Crisis Resolve: Divert & Multi-Threat Defense Allocation"
    [ testCase
        "Divert moves committed stack to divertedPool (never hand), usable for defense, unused expended in Cleanup"
        $ do
          let gen = mkStdGen 99
              env = GameEnv fatigueCard Map.empty Map.empty
              c1Id = CardInstanceId (read "00000000-0000-0000-0000-000000000011")
              c2Id = CardInstanceId (read "00000000-0000-0000-0000-000000000012")
              c3Id = CardInstanceId (read "00000000-0000-0000-0000-000000000013")
              c1 = Identified c1Id (fatigueCard{cost = Just 1, stats = Stats 3 0 0})
              c2 = Identified c2Id (fatigueCard{stats = Stats 2 0 0})
              c3 = Identified c3Id (fatigueCard{stats = Stats 1 0 0})
              actor0 =
                ActorState
                  { name = "Defender"
                  , actorType = "PC"
                  , coreState = emptyCoreCardState{hand = [c1, c2, c3]}
                  , tableState = TableState Map.empty []
                  , spatial = SpatialState 0 0 1 Nothing Nothing
                  , plannedMove = Nothing
                  , plannedRank = Nothing
                  }
              runA st act =
                let ((_, st', evs), _) = runState (runRWST (runGameM act) env st) gen
                 in (st', evs)
              (actorPlanned, _) = runA actor0 (Logic.planAction c1Id [c2Id] Nothing)
              (actorDecided, _) = runA actorPlanned (Logic.setDivertDecision DivertToDefense)
              (actorDiverted, divEvs) = runA actorDecided Logic.applyDivertDecision
          assertEqual "Planned cleared after divert" Nothing actorDiverted.coreState.planned
          assertEqual "Revealed set to REDiverted" (Just REDiverted) actorDiverted.coreState.revealed
          assertEqual
            "Hand still only has c3 (diverted cards do not return to hand)"
            [c3Id]
            (map (.id) actorDiverted.coreState.hand)
          assertEqual "Diverted pool has c1 and c2" 2 (length actorDiverted.coreState.divertedPool)
          assertBool
            "ActionDiverted event emitted"
            (any (\case ActionDiverted _ _ -> True; _ -> False) divEvs)

          -- Commit c1 (from divertedPool) + c3 (from hand) to defend a Red 4 threat; leave c2 unused in divertedPool
          let chal =
                mkActiveChallenge
                  (ChallengeId (read "00000000-0000-0000-0000-000000000077"))
                  (CSAdHoc "Slash" Nothing)
                  4
                  Red
              (actorDef, _) = runA actorDiverted (Logic.commitHandCardsForChallenge chal [c1Id, c3Id])
              details = computeChallengeResolutionDetails (Just chal) actorDef
          assertEqual "Combined hand + diverted strength is 4" 4 details.totalStrength
          assertEqual "Strength met cleanly" True details.isMet
          assertEqual "Hand is now empty" [] actorDef.coreState.hand
          assertEqual
            "Unused diverted card c2 remains in divertedPool"
            [c2Id]
            (map (.id) actorDef.coreState.divertedPool)

          -- Cleanup expends defense cards and unused divertedPool
          let (actorClean, _) = runA actorDef (Logic.endDefense >> Logic.expendDivertedPool)
          assertEqual "divertedPool emptied in cleanup" [] actorClean.coreState.divertedPool
          assertEqual "All 3 cards expended" 3 (length actorClean.coreState.expended)
    , testCase
        "Multi-threat allocation allows 1 Defend stack per threat and locks commits after lockDefenseAllocation"
        $ do
          let gen = mkStdGen 101
              env = GameEnv fatigueCard Map.empty Map.empty
              cHand1 = CardInstanceId (read "00000000-0000-0000-0000-000000000021")
              cDef1 = CardInstanceId (read "00000000-0000-0000-0000-000000000022")
              cRes1 = CardInstanceId (read "00000000-0000-0000-0000-000000000023")
              cDef2 = CardInstanceId (read "00000000-0000-0000-0000-000000000024")
              cRes2 = CardInstanceId (read "00000000-0000-0000-0000-000000000025")
              cDeck1 = CardInstanceId (read "00000000-0000-0000-0000-000000000026")
              defRule = RuleDefend (DefendDef [Red] (Just (StackPower Red 2 Nothing)) Nothing)
              mkDefCard cid = Identified cid (fatigueCard{cost = Just 1, stats = Stats 1 0 0, rules = Just (defRule :| [])})
              actor0 =
                ActorState
                  { name = "Defender"
                  , actorType = "PC"
                  , coreState =
                      emptyCoreCardState
                        { hand =
                            [ Identified cHand1 (fatigueCard{stats = Stats 2 0 0})
                            , mkDefCard cDef1
                            , Identified cRes1 (fatigueCard{stats = Stats 1 0 0})
                            , mkDefCard cDef2
                            , Identified cRes2 (fatigueCard{stats = Stats 1 0 0})
                            ]
                        , deck = [Identified cDeck1 (fatigueCard{stats = Stats 3 0 0})]
                        }
                  , tableState = TableState Map.empty []
                  , spatial = SpatialState 0 0 1 Nothing Nothing
                  , plannedMove = Nothing
                  , plannedRank = Nothing
                  }
              chal1 =
                mkActiveChallenge
                  (ChallengeId (read "00000000-0000-0000-0000-000000000081"))
                  (CSAdHoc "Bite 1" Nothing)
                  4
                  Red
              chal2 =
                mkActiveChallenge
                  (ChallengeId (read "00000000-0000-0000-0000-000000000082"))
                  (CSAdHoc "Bite 2" Nothing)
                  6
                  Red
              runA st act =
                let ((_, st', evs), _) = runState (runRWST (runGameM act) env st) gen
                 in (st', evs)
              -- Play 1 Defend stack on chal1 (1+1+2 = 4, met!) and 1 Defend stack on chal2 (1+1+2 = 4, short by 2)
              (actor1, _) = runA actor0 $ do
                Logic.playStackForChallenge chal1 cDef1 [cRes1]
                Logic.playStackForChallenge chal2 cDef2 [cRes2]
              d1 = computeChallengeResolutionDetails (Just chal1) actor1
              d2 = computeChallengeResolutionDetails (Just chal2) actor1
          assertEqual
            "Two simultaneous threats tracked in defending map"
            2
            (Map.size actor1.coreState.defending)
          assertEqual "Threat 1 met cleanly" True d1.isMet
          assertEqual "Threat 2 short by 2" 2 d2.shortfall

          -- Lock allocation, then verify further hand commits are rejected while deck flip on Threat 2 succeeds
          let (actorLocked, _) = runA actor1 Logic.lockDefenseAllocation
              (_, lateCommitEvs) = runA actorLocked (Logic.commitHandCardsForChallenge chal2 [cHand1])
          assertBool
            "Hand commit rejected after lockDefenseAllocation"
            (any (\case IllegalAction _ -> True; _ -> False) lateCommitEvs)

          let (actorFlipped, _) = runA actorLocked (Logic.flipCardForChallenge chal2)
              d2After = computeChallengeResolutionDetails (Just chal2) actorFlipped
          assertEqual "Threat 2 met after 1 flip (4 + 3 = 7 >= 6)" True d2After.isMet
          assertEqual "Threat 2 has 1 flip" 1 d2After.flippedCount
    ]
