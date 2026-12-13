{-# HLINT ignore "Redundant id" #-}
{-# LANGUAGE LambdaCase #-}

module Core.LogicTest where

import Control.Monad.RWS (runRWST)
import Control.Monad.State (runState)
import Data.Map.Strict qualified as Map
import System.Random (StdGen, mkStdGen)
import Test.Tasty (TestTree, testGroup)
import Test.Tasty.HUnit (assertBool, testCase, (@?=))

import Core.Card
  ( CardInstance
  , ConsequenceCard (..)
  , CoreCard (..)
  , Identified (..)
  , ItemCard (..)
  , SeverityBand (..)
  , SeverityTable (..)
  , Stats (..)
  , defaultSeverityTable
  , emptyCoreCard
  , emptyItemCard
  , formatSeverityTable
  , lookupSeverityTable
  )
import Core.DSL (parseText)
import Core.Keyword (unsafeKeyword)
import Core.Logic.Combat (computeChallengeResolutionDetails, computeSeverity)
import Core.Logic.Deck
  ( commitHandCardsForChallenge
  , flipCardForChallenge
  , playStackForChallenge
  )
import Core.Logic.Monad (GameM (..), runGameM)
import Core.Logic.Planning
import Core.Logic.Status
import Core.NonEmptyText (unsafeNonEmptyText)
import Core.Primitives
  ( CardInstanceId (..)
  , CardLocation (..)
  , ChallengeId (..)
  , EquipSlot (..)
  )
import Core.Rules (ApproachDef (..), DefendDef (..), Rule (..))
import Core.State
import Core.Stats (ResourceType (..), StackPower (..))
import Data.List.NonEmpty (NonEmpty (..))
import Data.Text qualified as T

-- Helper to create a dummy game logic execution
runLogic :: ActorState -> GameM StdGen a -> (a, ActorState, [GameEvent])
runLogic initialState action =
  let env =
        GameEnv
          { fatigueCardTemplate = undefined
          , statusCardTemplates = Map.empty
          , consequenceCardTemplates = Map.empty
          } -- Mock env if needed
      rng = mkStdGen 0
      ((res, finalState, events), _) = runState (runRWST (runGameM action) env initialState) rng
   in (res, finalState, events)

-- Helper to create a dummy actor state
mkActorState :: [CardInstance CoreCard] -> ActorState
mkActorState handCards =
  ActorState
    { name = "TestActor"
    , actorType = "Player"
    , coreState =
        emptyCoreCardState
          { hand = handCards
          }
    , tableState = TableState Map.empty []
    , spatial = SpatialState 0 0 1 Nothing Nothing
    , plannedMove = Nothing
    , plannedRank = Nothing
    }

mkConsTemplate :: Int -> ConsequenceCard
mkConsTemplate sev =
  ConsequenceCard
    { name = unsafeNonEmptyText "Cons"
    , tags = Nothing
    , passive = Nothing
    , effects = Nothing
    , severity = sev
    , defeatsActor = False
    , notes = Nothing
    , rules = Nothing
    }

mkEnv :: [ConsequenceCard] -> GameEnv
mkEnv consList =
  GameEnv
    { fatigueCardTemplate = undefined
    , statusCardTemplates = Map.empty
    , consequenceCardTemplates = Map.fromList [(T.pack (show c.severity), c) | c <- consList]
    }

runLogicWithEnv :: GameEnv -> ActorState -> GameM StdGen a -> (a, ActorState, [GameEvent])
runLogicWithEnv env state action =
  let rng = mkStdGen 0
      ((res, finalState, events), _) = runState (runRWST (runGameM action) env state) rng
   in (res, finalState, events)

test_logic :: TestTree
test_logic =
  testGroup
    "Logic Tests"
    [ test_plannedActions
    , test_consequenceLogic
    , test_statusLogic
    , test_defenseLogic
    ]

test_plannedActions :: TestTree
test_plannedActions =
  let c1 = CardInstanceId (read "00000000-0000-0000-0000-000000000001")
      c2 = CardInstanceId (read "00000000-0000-0000-0000-000000000002")
      c3 = CardInstanceId (read "00000000-0000-0000-0000-000000000003")

      dummyCard = emptyCoreCard (unsafeNonEmptyText "Dummy") (Stats 0 0 0)
      dummyActionCard = (emptyCoreCard (unsafeNonEmptyText "Dummy") (Stats 0 0 0) :: CoreCard){cost = Just 1}

      card1 = Identified c1 dummyActionCard
      card2 = Identified c2 dummyCard
      card3 = Identified c3 dummyCard

      planActionC1C2 = PStandard (CardStack card1 [card2]) Nothing
   in testGroup
        "Planned Actions Logic"
        [ testCase "plans an action successfully" $ do
            let initialState = mkActorState [card1, card2, card3]
            let ((), finalState, events) = runLogic initialState (planAction c1 [c2] Nothing)

            -- Removed from hand
            finalState.coreState.hand @?= [card3]

            -- Added to planned
            let expectedPlan = planActionC1C2
            finalState.coreState.planned @?= Just expectedPlan

            -- Event emitted
            assertBool "ActionPlanned event missing" (ActionPlanned expectedPlan `elem` events)
        , testCase "cancels a planned action" $ do
            let initialState = mkActorState [card3]
            let plannedState =
                  initialState
                    { coreState =
                        initialState.coreState
                          { planned = Just planActionC1C2
                          }
                    }

            let ((), finalState, events) = runLogic plannedState cancelPlan

            -- Returned to hand (order might vary depending on implementation, usually prepended)
            length finalState.coreState.hand @?= 3
            finalState.coreState.planned @?= Nothing

            -- We know the plan that was canceled is PStandard (CardStack c1 [c2]) Nothing
            -- because that's what we put in plannedState
            let expectedCanceledPlan = PStandard (CardStack card1 [card2]) Nothing
            assertBool "PlanCanceled missing" (PlanCanceled expectedCanceledPlan `elem` events)
        , testCase "expends planned actions" $ do
            let initialState = mkActorState [card3]
            let plannedState =
                  initialState
                    { coreState =
                        initialState.coreState
                          { planned = Just planActionC1C2
                          }
                    }

            let ((), finalState, _) = runLogic plannedState expendPlannedActions

            let e = finalState.coreState.expended
            assertBool "Expect c1 in expended" (card1 `elem` e)
            assertBool "Expect c2 in expended" (card2 `elem` e)
        ]

test_consequenceLogic :: TestTree
test_consequenceLogic =
  let cid1 = CardInstanceId (read "00000000-0000-0000-0000-000000000001")
      cid2 = CardInstanceId (read "00000000-0000-0000-0000-000000000002")
   in testGroup
        "Consequence Logic"
        [ testCase "adds specific severity consequence" $ do
            let env = mkEnv [mkConsTemplate 5]
            let state = mkActorState []
            let ((), finalState, events) = runLogicWithEnv env state (addConsequence (Just 5))

            length finalState.tableState.consequences @?= 1
            assertBool
              "ConsequenceAdded 5 missing"
              (any (\case ConsequenceAdded c -> c.content.severity == 5; _ -> False) events)
        , testCase "isDefeated is driven by defeatsActor flag, not severity threshold" $ do
            let sev3NonDefeating = Identified cid1 (mkConsTemplate 3)
                sev1Defeating = Identified cid2 ((mkConsTemplate 1){defeatsActor = True})
                stateNonDef = (mkActorState []){tableState = TableState Map.empty [sev3NonDefeating]}
                stateDef = (mkActorState []){tableState = TableState Map.empty [sev1Defeating]}
            isDefeated stateNonDef @?= False
            isDefeated stateDef @?= True
        , testCase "SeverityTable maps flipped counts and formats cleanly" $ do
            lookupSeverityTable defaultSeverityTable 0 @?= 0
            lookupSeverityTable defaultSeverityTable 1 @?= 1
            lookupSeverityTable defaultSeverityTable 2 @?= 2
            lookupSeverityTable defaultSeverityTable 3 @?= 3
            lookupSeverityTable defaultSeverityTable 4 @?= 4
            lookupSeverityTable defaultSeverityTable 6 @?= 4
            let armorTable =
                  SeverityTable
                    { bands =
                        [ SeverityBand 1 (Just 2) 1
                        , SeverityBand 3 (Just 4) 2
                        , SeverityBand 5 (Just 7) 3
                        , SeverityBand 8 Nothing 4
                        ]
                    , appliesTo = Nothing
                    }
            lookupSeverityTable armorTable 2 @?= 1
            lookupSeverityTable armorTable 4 @?= 2
            lookupSeverityTable armorTable 6 @?= 3
            lookupSeverityTable armorTable 9 @?= 4
            formatSeverityTable armorTable @?= "1–2 Minor · 3–4 Moderate · 5–7 Severe · 8+ Catastrophic"
        , testCase "Defend and Approach DSL rules parse cleanly" $ do
            case parseText @Rule "Defend {Red}: Strength = {Red} + 1" of
              Right (RuleDefend (DefendDef [Red] (Just (StackPower Red 1 Nothing)) Nothing)) -> pure ()
              other -> assertBool ("Unexpected Defend parse: " ++ show other) False
            case parseText @Rule "Defend {Red} | {Yellow}: Strength = {Yellow} + 1" of
              Right (RuleDefend (DefendDef [Red, Yellow] (Just (StackPower Yellow 1 Nothing)) Nothing)) -> pure ()
              other -> assertBool ("Unexpected multi-color Defend parse: " ++ show other) False
            case parseText @Rule "Defend {Yellow}: Defend any Color; Riposte {Yellow} 6 if 0 flips" of
              Right (RuleDefend (DefendDef [Yellow] Nothing (Just _))) -> pure ()
              other -> assertBool ("Unexpected Defend narrative parse: " ++ show other) False
            case parseText @Rule "Approach {Yellow}: Strength = {Yellow} + 2" of
              Right (RuleApproach (ApproachDef [Yellow] (Just (StackPower Yellow 2 Nothing)) Nothing)) -> pure ()
              other -> assertBool ("Unexpected Approach parse: " ++ show other) False
        ]

test_statusLogic :: TestTree
test_statusLogic =
  testGroup
    "Status Logic"
    [ testCase "adds status to hand" $ do
        let statusName = "Stunned"
        let env =
              GameEnv
                { fatigueCardTemplate = undefined
                , statusCardTemplates =
                    Map.singleton
                      statusName
                      (emptyCoreCard (unsafeNonEmptyText "Stunned") (Stats 0 0 0))
                , consequenceCardTemplates = Map.empty
                }
        let state = mkActorState []
        let ((), finalState, events) = runLogicWithEnv env state (addStatus statusName LocationHand)

        length finalState.coreState.hand @?= 1
        assertBool "StatusAdded missing" (StatusAdded statusName LocationHand `elem` events)
    , testCase "removes status from registry (regression test)" $ do
        let statusName = "Stunned"
        let env =
              GameEnv
                { fatigueCardTemplate = undefined
                , statusCardTemplates =
                    Map.singleton
                      statusName
                      (emptyCoreCard (unsafeNonEmptyText "Stunned") (Stats 0 0 0))
                , consequenceCardTemplates = Map.empty
                }
        let state0 = mkActorState []

        -- 1. Add Status
        let ((), state1, _) = runLogicWithEnv env state0 (addStatus statusName LocationHand)
        let handCardId = head state1.coreState.hand

        -- 2. Remove Status
        let ((), state2, _) = runLogicWithEnv env state1 (destroyStatus statusName (Just handCardId.id))

        -- 3. Verify
        -- The registry size should decrease by 1
        length state2.coreState.hand @?= 0
    ]

test_defenseLogic :: TestTree
test_defenseLogic =
  let
    cid = ChallengeId (read "00000000-0000-0000-0000-000000000099")
    challenge = mkActiveChallenge cid (CSAdHoc "test" Nothing) 3 Red
    fatigueCard = emptyCoreCard (unsafeNonEmptyText "Fatigue") (Stats 0 0 0)
    cId1 = CardInstanceId (read "00000000-0000-0000-0000-000000000011")
    cId2 = CardInstanceId (read "00000000-0000-0000-0000-000000000012")
    cId3 = CardInstanceId (read "00000000-0000-0000-0000-000000000013")
    cId4 = CardInstanceId (read "00000000-0000-0000-0000-000000000014")
    itemId = CardInstanceId (read "00000000-0000-0000-0000-000000000021")
    redCard1 = Identified cId1 (emptyCoreCard (unsafeNonEmptyText "Guard") (Stats 2 0 0))
    redCard2 = Identified cId2 (emptyCoreCard (unsafeNonEmptyText "Brace") (Stats 2 0 0))
    defendCard =
      Identified
        cId3
        ( (emptyCoreCard (unsafeNonEmptyText "Shield Block") (Stats 1 0 0))
            { cost = Just 1
            , rules = Just (RuleDefend (DefendDef [Red] (Just (StackPower Red 2 Nothing)) Nothing) :| [])
            }
        )
    resCard = Identified cId4 (emptyCoreCard (unsafeNonEmptyText "Footing") (Stats 1 1 0))
    baseEnv =
      GameEnv
        { fatigueCardTemplate = fatigueCard
        , statusCardTemplates = Map.empty
        , consequenceCardTemplates = Map.singleton "1" (mkConsTemplate 1)
        }
   in
    testGroup
      "Defense Logic (Facing a Challenge)"
      [ testCase "recursively flips card after fatigue" $ do
          let state = mkActorState []
          let ((), finalState, events) = runLogicWithEnv baseEnv state (flipCardForChallenge challenge)
          case Map.lookup cid finalState.coreState.defending of
            Just res -> do
              res.activeChallenge.id @?= cid
              length res.flippedCards @?= 1
            Nothing -> assertBool "Expected defending state, but got Nothing" False
          assertBool
            "CardFlippedForChallenge event emitted"
            (any (\case CardFlippedForChallenge _ _ -> True; _ -> False) events)
      , testCase "committing hand cards meets strength cleanly with 0 flips and 0 severity" $ do
          let state0 = mkActorState [redCard1, redCard2]
              ((), state1, evs1) =
                runLogicWithEnv baseEnv state0 (commitHandCardsForChallenge challenge [cId1, cId2])
              details = computeChallengeResolutionDetails (Just challenge) state1
          assertBool
            "HandCardsCommitted emitted"
            (any (\case HandCardsCommitted _ _ -> True; _ -> False) evs1)
          details.handContribution @?= 4
          details.totalStrength @?= 4
          details.isMet @?= True
          details.flippedCount @?= 0
          details.severity @?= 0
          -- Flipping when already met is rejected
          let ((), state2, evs2) = runLogicWithEnv baseEnv state1 (flipCardForChallenge challenge)
          assertBool
            "IllegalAction emitted when already met"
            (any (\case IllegalAction _ -> True; _ -> False) evs2)
          (computeChallengeResolutionDetails (Just challenge) state2).flippedCount @?= 0
          -- addConsequenceForChallenge adds no consequence when severity == 0
          let ((), state3, evs3) =
                runLogicWithEnv baseEnv state2 (addConsequenceForChallenge (Just challenge) Nothing)
          length state3.tableState.consequences @?= 0
          assertBool
            "No ConsequenceAdded emitted"
            (not (any (\case ConsequenceAdded _ -> True; _ -> False) evs3))
      , testCase "playing 1 Defend stack validates cost, rejects second stack, and locks after flip" $ do
          let state0 =
                (mkActorState [defendCard, resCard, redCard1])
                  { coreState = (mkActorState [defendCard, resCard, redCard1]).coreState{deck = [redCard2]}
                  }
              -- Wrong cost (0 resources instead of 1) rejected
              ((), stateBad, evsBad) = runLogicWithEnv baseEnv state0 (playStackForChallenge challenge cId3 [])
          assertBool "Wrong cost rejected" (any (\case IllegalAction _ -> True; _ -> False) evsBad)
          stateBad.coreState.defending @?= Map.empty
          -- Valid Defend stack: Red(1) + Red(1) + 2 = 4 >= 3
          let ((), state1, evs1) = runLogicWithEnv baseEnv state0 (playStackForChallenge challenge cId3 [cId4])
          assertBool
            "ChallengeStackPlayed emitted"
            (any (\case ChallengeStackPlayed _ _ -> True; _ -> False) evs1)
          let details1 = computeChallengeResolutionDetails (Just challenge) state1
          details1.stackContribution @?= 4
          details1.isMet @?= True
          -- Second stack rejected
          let ((), _, evs2) = runLogicWithEnv baseEnv state1 (playStackForChallenge challenge cId1 [])
          assertBool "Second stack rejected" (any (\case IllegalAction _ -> True; _ -> False) evs2)
          -- Flipping first locks hand/stack play
          let bigChal = mkActiveChallenge cid (CSAdHoc "Big" Nothing) 10 Red
              ((), stateFlipped, _) = runLogicWithEnv baseEnv state0 (flipCardForChallenge bigChal)
              ((), _, evsHandAfterFlip) =
                runLogicWithEnv baseEnv stateFlipped (commitHandCardsForChallenge bigChal [cId1])
              ((), _, evsStackAfterFlip) =
                runLogicWithEnv baseEnv stateFlipped (playStackForChallenge bigChal cId3 [cId4])
          assertBool
            "Hand commit locked after flip"
            (any (\case IllegalAction _ -> True; _ -> False) evsHandAfterFlip)
          assertBool
            "Stack play locked after flip"
            (any (\case IllegalAction _ -> True; _ -> False) evsStackAfterFlip)
      , testCase "SeverityTable domain matching reduces severity including to 0" $ do
          let heavyArmorTbl =
                SeverityTable
                  { bands =
                      [ SeverityBand 1 (Just 1) 0
                      , SeverityBand 2 (Just 3) 1
                      , SeverityBand 4 Nothing 2
                      ]
                  , appliesTo = Just (unsafeKeyword "Physical" :| [])
                  }
              armorItem = (emptyItemCard (unsafeNonEmptyText "Plate Armor")){severityTable = Just heavyArmorTbl}
              tblSt = TableState (Map.singleton itemId (Identified itemId (TCItem armorItem), Equipped SlotBody)) []
          -- Matches CombatTrauma (Physical) -> 1 flip yields Severity 0
          computeSeverity (Just challenge) tblSt 1 @?= 0
          computeSeverity (Just challenge) tblSt 2 @?= 1
          -- Does NOT match EnvironmentalHazard ["Fire"] -> falls back to default (1 flip = Severity 1)
          let fireChal = challenge{challengeDomain = EnvironmentalHazard ["Fire"]}
          computeSeverity (Just fireChal) tblSt 1 @?= 1
      , testCase "endDefense expends hand cards, played stack, and flipped cards" $ do
          let bigChal = mkActiveChallenge cid (CSAdHoc "Big" Nothing) 10 Red
              state0 =
                (mkActorState [redCard1, defendCard, resCard])
                  { coreState = (mkActorState [redCard1, defendCard, resCard]).coreState{deck = [redCard2]}
                  }
              ((), state1, _) = runLogicWithEnv baseEnv state0 $ do
                commitHandCardsForChallenge bigChal [cId1]
                playStackForChallenge bigChal cId3 [cId4]
                flipCardForChallenge bigChal
              ((), stateFinal, evsEnd) = runLogicWithEnv baseEnv state1 endDefense
          stateFinal.coreState.defending @?= Map.empty
          length stateFinal.coreState.expended @?= 4
          assertBool
            "ChallengeResolved emitted"
            (any (\case ChallengeResolved _ _ -> True; _ -> False) evsEnd)
      ]
