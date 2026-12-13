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
  , SeverityBand (..)
  , SeverityTable (..)
  , Stats (..)
  , defaultSeverityTable
  , emptyCoreCard
  , formatSeverityTable
  , lookupSeverityTable
  )
import Core.DSL (parseText)
import Core.Logic.Deck (flipCardToDefense)
import Core.Logic.Monad (GameM (..), runGameM)
import Core.Logic.Planning
import Core.Logic.Status
import Core.NonEmptyText (unsafeNonEmptyText)
import Core.Primitives
  ( CardInstanceId (..)
  , CardLocation (..)
  , ChallengeId (..)
  )
import Core.Rules (ApproachDef (..), DefendDef (..), Rule (..))
import Core.State
import Core.Stats (ResourceType (..), StackPower (..))
import Data.Text qualified as T

-- Helper to create a dummy game logic execution
runLogic :: ActorState -> GameM StdGen a -> (a, ActorState, [GameEvent])
runLogic initialState action =
  let env = GameEnv{fatigueCardTemplate = undefined} -- Mock env if needed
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

      planActionC1C2 = PStandard (CardStack card1 [card2])
   in testGroup
        "Planned Actions Logic"
        [ testCase "plans an action successfully" $ do
            let initialState = mkActorState [card1, card2, card3]
            let ((), finalState, events) = runLogic initialState (planAction c1 [c2])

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

            -- We know the plan that was canceled is PStandard (CardStack c1 [c2])
            -- because that's what we put in plannedState
            let expectedCanceledPlan = PStandard (CardStack card1 [card2])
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
   in
    testGroup
      "Defense Logic"
      [ testCase "recursively flips card after fatigue" $ do
          -- Setup state with EMPTY deck and EMPTY discard
          -- This forces fatigue cycle which should create cards, shuffle, AND THEN flip
          let env =
                GameEnv
                  { fatigueCardTemplate = fatigueCard
                  , statusCardTemplates = Map.empty
                  , consequenceCardTemplates = Map.empty
                  }
          let state = mkActorState [] -- Empty deck implied by mkActorState helper

          -- Run action
          let ((), finalState, _) = runLogicWithEnv env state (flipCardToDefense challenge)

          -- Verify
          case finalState.coreState.defending of
            Just (ActiveDefense c cards) -> do
              c.id @?= cid
              length cards @?= 1
            Nothing -> assertBool "Expected defending state, but got Nothing (likely missed recursive call)" False
      ]
