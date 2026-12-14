{-# LANGUAGE LambdaCase #-}
{-# LANGUAGE OverloadedLabels #-}
{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}

module GameTest where

import Control.Lens
import Control.Monad.State (runState)
import Data.Aeson (encode)
import Data.Generics.Labels ()
import Data.List (isInfixOf)
import Data.Map.Strict qualified as Map
import Data.Maybe (fromJust)
import Data.Text (Text)
import System.Random (mkStdGen)
import Test.Tasty (TestTree, testGroup)
import Test.Tasty.HUnit (assertBool, testCase, (@?=))

import Core.Card (ConsequenceCard (..), CoreCard (..), Identified (..), Stats (..), emptyItemCard)
import Core.Logic.Deck (drawCard)
import Core.NonEmptyText (mkNonEmptyText, unsafeNonEmptyText)
import Core.Primitives
  ( ActorId (..)
  , CardInstanceId (..)
  , ChallengeId (..)
  , EquipSlot (..)
  )
import Core.Rules (ActionDef (..), AttackDef (..), DefendDef (..), Rule (..))
import Core.State
  ( ActiveChallenge (..)
  , ActiveChallengeResolution (..)
  , ActorState (..)
  , AssetState (..)
  , CardStack (..)
  , ChallengeResolutionDetails (..)
  , ChallengeSource (..)
  , CoreCardState (..)
  , DivertDecision (..)
  , GameEnv (..)
  , GameEvent (..)
  , PlannedAction (..)
  , RevealedEffect (..)
  , SpatialState (..)
  , TableActionStack (..)
  , TableCard (..)
  , TableState (..)
  , emptyCoreCardState
  , mkActiveChallenge
  )
import Core.Stats (ResourceType (..), StackPower (..))
import Data.List.NonEmpty (NonEmpty (..))

import Api.Reflex (GameView (..))
import Api.Request qualified as Req
import Api.Types (ClientRole (..), Phase (..))
import Control.Concurrent (newMVar, readMVar)
import Server.Config (Config (..), DBConfig (..))
import Server.DB
  ( SqlSerial (..)
  , initInMemoryDB
  , loadGame
  , loadGameEvents
  , loadGameRecord
  , saveGame
  , saveGameEvents
  )
import Server.DB.Schema (GameEventRecordT (..), GameT (..))
import Server.Dispatch (processCommand)
import Server.Engine (runActorAction)
import Server.Game (GameState (..), addActor, emptyGame)
import Server.ReflexConnection (checkPermission, handleGameCommand, makeGameViewFor)
import Server.Types
  ( ActorGameEvent (..)
  , Client (..)
  , LogEntry (..)
  , LogId (..)
  , LogPayload (..)
  , LogSender (..)
  , ServerState (..)
  , StateUpdate (..)
  , newServerState
  )

test_game :: TestTree
test_game =
  testGroup
    "Server Game Engine"
    [ testCase "Add Actor and Run Action" $ do
        let env =
              GameEnv
                { fatigueCardTemplate = mockCard "fatigue"
                , statusCardTemplates = Map.empty
                , consequenceCardTemplates = Map.empty
                }
        let gen = mkStdGen 0
        let game0 = emptyGame env

        let actorId = ActorId (read "00000000-0000-0000-0000-000000000001")
        let cardId = CardInstanceId (read "00000000-0000-0000-0000-000000000002")
        let deck = [Identified cardId (mockCard "test")]
        let actorState = emptyActorState & #coreState . #deck .~ deck

        let game1 = addActor actorId actorState game0

        -- Run drawCard
        let ((events, game2), _) = runState (runActorAction actorId drawCard game1) gen

        -- Verify Events
        fmap length events @?= Just 1
        case events of
          Just [CardDrawn c] -> c.id @?= cardId
          _ -> assertBool "Expected CardDrawn event" False

        -- Verify State Update
        let actorSt' = game2 ^. #actors . at actorId
        case (actorSt' :: Maybe ActorState) of
          Nothing -> assertBool "Actor state lost" False
          Just st -> do
            (st ^. #coreState . #hand) @?= deck
            (st ^. #coreState . #deck) @?= []
    , testCase "Gameplay Sequence (Command Processing)" $ do
        let env =
              GameEnv
                { fatigueCardTemplate = mockCard "fatigue"
                , statusCardTemplates = Map.empty
                , consequenceCardTemplates = Map.empty
                }
        let gen = mkStdGen 1
        let game0 = emptyGame env

        let actorId = ActorId (read "00000000-0000-0000-0000-000000000001")
        let cid1 = CardInstanceId (read "00000000-0000-0000-0000-000000000002")
        let cid2 = CardInstanceId (read "00000000-0000-0000-0000-000000000003")
        let card1 = Identified cid1 (mockCard "c1")
        let card2 = Identified cid2 (mockCard "c2")
        let deck = [card1, card2]

        let actorState = emptyActorState & #coreState . #deck .~ deck
        let game1 = addActor actorId actorState game0

        -- 1. Draw Command
        let ((game2, _, actions, _), gen2) = runState (processCommand (Req.DrawCards actorId) game1) gen

        case actions of
          [evt] -> do
            evt.actorId @?= Just actorId
            case evt.event of
              CardDrawn c -> c.id @?= cid1
              _ -> assertBool "Expected CardDrawn event" False
          _ -> assertBool "Expected exactly one action" False

        let actorSt2 = game2 ^. #actors . at actorId
        case actorSt2 of
          Nothing -> assertBool "Actor state lost" False
          Just st -> do
            (st ^. #coreState . #hand) @?= [card1]
            (st ^. #coreState . #deck) @?= [card2]

        -- 2. Defend Command
        let cid = ChallengeId (read "00000000-0000-0000-0000-000000000001")

        -- We must inject a LogChallenge into history for the defense to work
        let challenge = mkActiveChallenge cid (CSAdHoc "test" Nothing) 1 Red
        let logPayload = LogChallenge challenge PPass
        let logEntry = LogEntry (LogId (read "00000000-0000-0000-0000-000000000099")) SenderGM logPayload

        let game2WithHistory = game2{history = game2.history ++ [logEntry]}

        let ((game3, _, actions2, _), _) = runState (processCommand (Req.Defend actorId cid) game2WithHistory) gen2

        case actions2 of
          [evt2] -> do
            evt2.actorId @?= Just actorId
            case evt2.event of
              CardFlippedForChallenge _ c -> c.id @?= cid2
              _ -> assertBool "Expected CardFlippedForChallenge event" False
          _ -> assertBool "Expected exactly one action" False

        -- Verify Actor State in Game
        let actorSt3 = game3 ^. #actors . at actorId
        case actorSt3 of
          Nothing -> assertBool "Actor state lost" False
          Just st -> do
            case Map.lookup cid (st ^. #coreState . #defending) of
              Just (ActiveChallengeResolution c _ _ cards _ _) -> do
                c.id @?= cid
                map (.id) cards @?= [cid2]
              Nothing -> assertBool "Expected defending state" False
            (st ^. #coreState . #deck) @?= []
    , testCase "Gameplay Sequence (Fatigue)" $ do
        let env =
              GameEnv
                { fatigueCardTemplate = mockCard "fatigue"
                , statusCardTemplates = Map.empty
                , consequenceCardTemplates = Map.empty
                }
        let gen = mkStdGen 2
        let game0 = emptyGame env

        let actorId = ActorId (read "00000000-0000-0000-0000-000000000001")
        let actorState = emptyActorState -- Empty deck, empty discard
        let game1 = addActor actorId actorState game0

        let ((game2, _, actions, _), _) = runState (processCommand (Req.DrawCards actorId) game1) gen

        let actionTypes = map (toConstr . (.event)) actions
        actionTypes @?= ["CardsCreated", "DeckShuffled", "CardDrawn"]

        let actorSt2 = game2 ^. #actors . at actorId
        case actorSt2 of
          Nothing -> assertBool "Actor state lost" False
          Just st -> do
            length (st ^. #coreState . #hand) @?= 1
            length (st ^. #coreState . #deck) @?= 1
    , testCase "Round Conclusion (concludeRound)" $ do
        let env =
              GameEnv
                { fatigueCardTemplate = mockCard "fatigue"
                , statusCardTemplates = Map.empty
                , consequenceCardTemplates = Map.empty
                }
        let gen = mkStdGen 3
        let game0 = emptyGame env

        let actorId = ActorId (read "00000000-0000-0000-0000-000000000001")
        let cid1 = CardInstanceId (read "00000000-0000-0000-0000-000000000002")
        let cid3 = CardInstanceId (read "00000000-0000-0000-0000-000000000003")
        let cid4 = CardInstanceId (read "00000000-0000-0000-0000-000000000004")

        let card1 = Identified cid1 (mockCard "c1")
        let card3 = Identified cid3 (mockCard "c3")
        let card4 = Identified cid4 (mockCard "c4")

        let deck = [card3, card4]
        let defId = ChallengeId (read "00000000-0000-0000-0000-000000000099")
        let defChallenge = mkActiveChallenge defId (CSAdHoc "test" Nothing) 1 Red
        let defending = Map.singleton defId $ ActiveChallengeResolution defChallenge [] Nothing [card1] 0 True

        let actorState =
              emptyActorState
                & #coreState
                  . #defending
                  .~ defending
                & #coreState
                  . #expended
                  .~ []
                & #coreState
                  . #deck
                  .~ deck

        let game1 = addActor actorId actorState game0

        game1.roundNumber @?= 1

        -- Run concludeRound
        let ((game2, updatesResult, roundActions, _), gen2) = runState (processCommand Req.EndRound game1) gen

        -- Verify Round Number incremented and RoundStarted event was emitted
        game2.roundNumber @?= 2
        assertBool
          "Expected RoundStarted 2 event"
          (any (\case ActorGameEvent Nothing (RoundStarted 2) -> True; _ -> False) roundActions)

        -- Run next EndRound to verify sequential increment
        let ((game3, _, roundActions2, _), _) = runState (processCommand Req.EndRound game2) gen2
        game3.roundNumber @?= 3
        assertBool
          "Expected RoundStarted 3 event"
          (any (\case ActorGameEvent Nothing (RoundStarted 3) -> True; _ -> False) roundActions2)

        -- Verify Updates
        let updates = case updatesResult of
              Right u -> u
              Left _ -> []
        case updates of
          [u] -> u.actorId @?= actorId
          _ -> assertBool "Expected exactly one update" False

        -- Verify Actor State in Game
        let actorSt' = game2 ^. #actors . at actorId
        case actorSt' of
          Nothing -> assertBool "Actor state lost" False
          Just st -> do
            -- Defense should be cleared
            (st ^. #coreState . #defending) @?= Map.empty
            -- Card should be in discard
            (st ^. #coreState . #expended) @?= [card1]
    , testCase "NPC Auto-Planning" $ do
        let env =
              GameEnv
                { fatigueCardTemplate = mockCard "fatigue"
                , statusCardTemplates = Map.empty
                , consequenceCardTemplates = Map.empty
                }
        let gen = mkStdGen 4
        let game0 = emptyGame env

        let npcId = ActorId (read "00000000-0000-0000-0000-000000000099")
        let actionCid = CardInstanceId (read "00000000-0000-0000-0000-000000000010")
        let resCid = CardInstanceId (read "00000000-0000-0000-0000-000000000011")

        let actionCard = Identified actionCid (mockAttackCard "Attack" Red 1)
        let resCard = Identified resCid (mockResCard "Resource")

        let hand = [actionCard, resCard]

        let npcState =
              emptyActorState
                & #name
                  .~ "Bad Guy"
                & #actorType
                  .~ "Monster"
                & #coreState
                  . #hand
                  .~ hand

        let game1 = addActor npcId npcState game0

        -- Send EndRoundIntent to trigger auto-planning for next round
        let ((game2, _, events, _), _) = runState (processCommand Req.EndRound game1) gen

        -- Expect ActionPlanned event (from auto-planning)
        let planEvents = [e | e <- events, case e.event of ActionPlanned _ -> True; _ -> False]
        length planEvents @?= 1

        -- Verify Plan
        let actorSt = game2 ^. #actors . at npcId
        case actorSt of
          Nothing -> assertBool "NPC state lost" False
          Just st -> do
            case st.coreState.planned of
              Just (PStandard stack _) -> do
                stack.actionCard.id @?= actionCid
                length stack.resources @?= 1
                case stack.resources of
                  [res] -> res.id @?= resCid
                  _ -> assertBool "Expected one resource" False
              _ -> assertBool "Expected Standard Plan" False
    , testCase "Explicit Plan Action Command" $ do
        let env =
              GameEnv
                { fatigueCardTemplate = mockCard "fatigue"
                , statusCardTemplates = Map.empty
                , consequenceCardTemplates = Map.empty
                }
        let gen = mkStdGen 5
        let game0 = emptyGame env

        let actorId = ActorId (read "00000000-0000-0000-0000-000000000001")
        let targetId = ActorId (read "00000000-0000-0000-0000-000000000010")
        let actionCid = CardInstanceId (read "00000000-0000-0000-0000-000000000002")
        let resCid = CardInstanceId (read "00000000-0000-0000-0000-000000000003")

        let actionCard = Identified actionCid (mockAttackCard "Attack" Red 1)
        let resCard = Identified resCid (mockResCard "Resource")

        let hand = [actionCard, resCard]

        let actorState =
              emptyActorState
                & #coreState
                  . #hand
                  .~ hand

        let game1 = addActor actorId actorState game0

        -- Send PlanAction Intent with secret target
        let cmd =
              Req.PlanAction
                actorId
                actionCid
                [resCid]
                (Just targetId)

        let ((_game2, _, actions, _), _) = runState (processCommand cmd game1) gen

        case actions of
          [ActorGameEvent _ (ActionPlanned (PStandard stack mTgt))] -> do
            stack.actionCard.id @?= actionCid
            mTgt @?= Just targetId
            case stack.resources of
              [res] -> res.id @?= resCid
              _ -> assertBool "Expected one resource" False
          _ -> assertBool "Expected ActionPlanned event with one action" False
    , testCase "Lossless Consequence and Card Telemetry" $ do
        let consCard = mockConsCard "Bleeding" 1
        let env =
              GameEnv
                { fatigueCardTemplate = mockCard "fatigue"
                , statusCardTemplates = Map.empty
                , consequenceCardTemplates = Map.singleton "Bleeding" consCard
                }
        let gen = mkStdGen 42
        let game0 = emptyGame env

        let actorId = ActorId (read "00000000-0000-0000-0000-000000000001")
        let cardId = CardInstanceId (read "00000000-0000-0000-0000-000000000002")
        let drawCardItem = Identified cardId (mockCard "Strike")
        let actorState = emptyActorState & #coreState . #deck .~ [drawCardItem]
        let game1 = addActor actorId actorState game0

        let challengeId = ChallengeId (read "00000000-0000-0000-0000-000000000099")

        -- 1. AddConsequence carrying ChallengeId
        let ((game2, _, _, newLogs), gen2) =
              runState (processCommand (Req.AddConsequence actorId (Just 1) (Just challengeId)) game1) gen

        case filter (\l -> case l.payload of LogConsequence{} -> True; _ -> False) newLogs of
          [conseqLog] -> do
            case conseqLog.payload of
              LogConsequence aid mCid c -> do
                aid @?= actorId
                mCid @?= Just challengeId
                c.content.name @?= fromJust (mkNonEmptyText "Bleeding")
                c.content.severity @?= 1
                -- Verify JSON serialization includes structured fields
                assertBool "JSON contains challengeId" ("challengeId" `isInfixOf` show (encode conseqLog.payload))
                assertBool
                  "JSON contains logConsequence"
                  ("logConsequence" `isInfixOf` show (encode conseqLog.payload))
              _ -> assertBool "Expected LogConsequence" False
          _ -> assertBool "Expected LogConsequence in newLogs" False

        -- 2. DrawCards emits LogCardDrawn with actorId and full card
        let ((_, _, _, drawLogs), _) =
              runState (processCommand (Req.DrawCards actorId) game2) gen2

        case filter (\l -> case l.payload of LogCardDrawn{} -> True; _ -> False) drawLogs of
          [drawLog] -> do
            case drawLog.payload of
              LogCardDrawn aid c -> do
                aid @?= actorId
                c.id @?= cardId
                c.content.name @?= fromJust (mkNonEmptyText "Strike")
                assertBool "JSON contains logCardDrawn" ("logCardDrawn" `isInfixOf` show (encode drawLog.payload))
              _ -> assertBool "Expected LogCardDrawn" False
          _ -> assertBool "Expected LogCardDrawn in drawLogs" False
    , testCase "State Persistence and Append-Only Event Table" $ do
        let env =
              GameEnv
                { fatigueCardTemplate = mockCard "fatigue"
                , statusCardTemplates = Map.empty
                , consequenceCardTemplates = Map.empty
                }
        let gen = mkStdGen 100
        let game0 = emptyGame env

        let actorId = ActorId (read "00000000-0000-0000-0000-000000000001")
        let cardId = CardInstanceId (read "00000000-0000-0000-0000-000000000002")
        let card1 = Identified cardId (mockCard "c1")
        let actorState = emptyActorState & #coreState . #deck .~ [card1]
        let game1 = addActor actorId actorState game0

        backend <- initInMemoryDB
        let sessionId = "starter-20260926-0715"

        -- 1. Initial save at session boot
        saveGame backend sessionId "starter.yaml" game1

        -- 2. Process command (Draw)
        let ((game2, _, drawActions, drawLogs), gen2) = runState (processCommand (Req.DrawCards actorId) game1) gen
        saveGameEvents backend sessionId game2.roundNumber drawActions drawLogs
        saveGame backend sessionId "starter.yaml" game2

        -- 3. Process command (EndRound -> increments round to 2)
        let ((game3, _, roundActions, roundLogs), _) = runState (processCommand Req.EndRound game2) gen2
        saveGameEvents backend sessionId game3.roundNumber roundActions roundLogs
        saveGame backend sessionId "starter.yaml" game3

        -- 4. Verify Server Restart: load latest state from DB
        mLoaded <- loadGame backend sessionId
        case mLoaded of
          Nothing -> assertBool "Failed to load persisted game after restart" False
          Just loadedGs -> do
            loadedGs.roundNumber @?= 2
            let loadedActor = loadedGs ^. #actors . at actorId
            case loadedActor of
              Nothing -> assertBool "Actor not found in loaded game" False
              Just st -> do
                assertBool "Drawn card is present in hand" (any (\c -> c.id == cardId) (st ^. #coreState . #hand))
                length (st ^. #coreState . #hand) @?= 3

        -- 5. Verify Game Record Metadata
        mRec <- loadGameRecord backend sessionId
        case mRec of
          Nothing -> assertBool "Failed to load game record" False
          Just gameRec -> do
            gameRec.gameId @?= sessionId
            gameRec.scenarioName @?= "starter.yaml"
            gameRec.gameStatus @?= "Active"
            gameRec.currentRound @?= 2

        -- 6. Verify sequential events in append-only table
        evts <- loadGameEvents backend sessionId
        assertBool "Expected at least 2 events" (length evts >= 2)

        -- Check first event is from round 1 (CardDrawn)
        case evts of
          firstEvt : _ -> do
            firstEvt.eventId @?= SqlSerial 1
            firstEvt.gameId @?= sessionId
            firstEvt.roundNumber @?= 1
            firstEvt.eventType @?= "CardDrawn"
          [] -> assertBool "Expected events list to be non-empty" False

        -- Check round 2 event (RoundStarted)
        let round2Evts = filter (\e -> e.eventType == "RoundStarted") evts
        case round2Evts of
          [rEvt] -> do
            rEvt.roundNumber @?= 2
          _ -> assertBool "Expected exactly one RoundStarted event in round 2" False
    , testCase "Phase Transition Checkpointing and GM Undo" $ do
        backend <- initInMemoryDB
        let consCard = mockConsCard "Bleeding" 1
        let env =
              GameEnv
                { fatigueCardTemplate = mockCard "fatigue"
                , statusCardTemplates = Map.empty
                , consequenceCardTemplates = Map.singleton "Bleeding" consCard
                }
        let gen = mkStdGen 42
        let game0 = emptyGame env
        let actorId = ActorId (read "00000000-0000-0000-0000-000000000001")
        let cardId = CardInstanceId (read "00000000-0000-0000-0000-000000000002")
        let deck = [Identified cardId (mockCard "test")]
        let actorState = emptyActorState & #coreState . #deck .~ deck
        let game1 = addActor actorId actorState game0

        let gmCid = read "00000000-0000-0000-0000-000000000010"
        let playerCid = read "00000000-0000-0000-0000-000000000020"
        let gmClient = Client gmCid (Just RoleGM) Nothing
        let playerClient = Client playerCid (Just (RolePlayer actorId)) Nothing

        let cfg =
              Config
                { dbConfig = DBConfig "" "" "" ""
                , port = 3004
                , cardsDir = "data/cards"
                , scenarioFile = "data/scenarios/starter.yaml"
                , savedGameFile = Nothing
                , useInMemoryDB = True
                , useGargoyle = False
                , seed = Just 42
                , gameId = "test-undo-game"
                }

        let initState =
              (newServerState backend game1 gen cfg [])
                { clients = Map.fromList [(gmCid, gmClient), (playerCid, playerClient)]
                }
        stateMVar <- newMVar initState

        -- 1. Test checkPermission
        checkPermission (Just RoleGM) Req.UndoPhase @?= True
        checkPermission (Just (RolePlayer actorId)) Req.UndoPhase @?= False
        checkPermission Nothing Req.UndoPhase @?= False

        -- 2. Non-GM calling UndoPhase receives Permission Denied
        nonGmRes <- handleGameCommand playerClient stateMVar Req.UndoPhase
        nonGmRes @?= Left "Permission denied"

        -- 3. GM calling UndoPhase with no checkpoints receives error
        emptyUndoRes <- handleGameCommand gmClient stateMVar Req.UndoPhase
        emptyUndoRes @?= Left "No phase checkpoint to undo."

        -- 4. GM transitions Planning -> Resolution
        res1 <- handleGameCommand gmClient stateMVar Req.StartResolution
        case res1 of
          Left err -> assertBool ("Failed StartResolution: " ++ show err) False
          Right _ -> return ()

        sAfterRes <- readMVar stateMVar
        sAfterRes.gameState.phase @?= Resolution
        case sAfterRes.checkpoints of
          [cp] -> cp.phase @?= Planning
          other -> assertBool ("Expected 1 checkpoint, got " ++ show (length other)) False

        -- 5. Mutate state during Resolution (e.g. GM adds consequence)
        addConsRes <- handleGameCommand gmClient stateMVar (Req.AddConsequence actorId (Just 1) Nothing)
        case addConsRes of
          Left err -> assertBool ("Failed AddConsequence: " ++ show err) False
          Right _ -> return ()

        sWithCons <- readMVar stateMVar
        let mActorWithCons = Map.lookup actorId sWithCons.gameState.actors
        case mActorWithCons of
          Nothing -> assertBool "Actor missing" False
          Just a -> length a.tableState.consequences @?= 1

        -- 6. GM triggers UndoPhase
        undoRes <- handleGameCommand gmClient stateMVar Req.UndoPhase
        case undoRes of
          Left err -> assertBool ("Failed UndoPhase: " ++ show err) False
          Right stateUpdates -> do
            length stateUpdates @?= 1

        sAfterUndo <- readMVar stateMVar
        -- Restored back to Planning
        sAfterUndo.gameState.phase @?= Planning
        -- Checkpoints now empty
        length sAfterUndo.checkpoints @?= 0
        -- Consequence added during resolution is gone!
        let mActorRestored = Map.lookup actorId sAfterUndo.gameState.actors
        case mActorRestored of
          Nothing -> assertBool "Actor missing" False
          Just a -> length a.tableState.consequences @?= 0

        -- Last log is the rewound notice
        case reverse sAfterUndo.gameState.history of
          (lastLog : _) -> case lastLog.payload of
            LogInfo txt -> assertBool "Expected rewound log notice" ("rewound phase" `isInfixOf` show txt)
            _ -> assertBool "Expected LogInfo payload" False
          [] -> assertBool "Expected history" False

        -- 7. Transition Planning -> Resolution -> EndRound (Round 2 Planning) -> Undo to Round 1 Resolution
        _ <- handleGameCommand gmClient stateMVar Req.StartResolution
        _ <- handleGameCommand gmClient stateMVar Req.EndRound

        sRound2 <- readMVar stateMVar
        sRound2.gameState.roundNumber @?= 2
        sRound2.gameState.phase @?= Planning
        length sRound2.checkpoints @?= 2

        -- Undo back to Round 1 Resolution
        undoR2Res <- handleGameCommand gmClient stateMVar Req.UndoPhase
        case undoR2Res of
          Left err -> assertBool ("Failed undo round 2: " ++ show err) False
          Right _ -> return ()

        sRestoredR1 <- readMVar stateMVar
        sRestoredR1.gameState.roundNumber @?= 1
        sRestoredR1.gameState.phase @?= Resolution
        length sRestoredR1.checkpoints @?= 1
    , testCase
        "Challenge Resolution Dispatch (CommitHandCards, PlayChallengeStack, EndDefense, Severity 0 Suppression)"
        $ do
          let consCard = mockConsCard "Bruise" 1
              env =
                GameEnv
                  { fatigueCardTemplate = mockCard "fatigue"
                  , statusCardTemplates = Map.empty
                  , consequenceCardTemplates = Map.singleton "Bruise" consCard
                  }
              gen = mkStdGen 77
              game0 = emptyGame env
              actorId = ActorId (read "00000000-0000-0000-0000-000000000001")
              cidHand = CardInstanceId (read "00000000-0000-0000-0000-000000000011")
              cidDef = CardInstanceId (read "00000000-0000-0000-0000-000000000012")
              cidRes = CardInstanceId (read "00000000-0000-0000-0000-000000000013")
              handCard = Identified cidHand ((mockCard "Brace"){stats = Stats 2 0 0})
              defCard =
                Identified
                  cidDef
                  ( (mockCard "Shield Wall")
                      { stats = Stats 1 0 0
                      , cost = Just 1
                      , rules = Just (RuleDefend (DefendDef [Red] (Just (StackPower Red 2 Nothing)) Nothing) :| [])
                      }
                  )
              resCard = Identified cidRes ((mockCard "Stance"){stats = Stats 1 0 0})
              actorState = emptyActorState & #coreState . #hand .~ [handCard, defCard, resCard]
              chalId = ChallengeId (read "00000000-0000-0000-0000-000000000055")
              challenge = mkActiveChallenge chalId (CSAdHoc "Heavy Blow" Nothing) 5 Red
              logEntry =
                LogEntry
                  (LogId (read "00000000-0000-0000-0000-000000000056"))
                  SenderGM
                  (LogChallenge challenge PPass)
              game1 = (addActor actorId actorState game0){history = [logEntry]}

          -- 1. CommitHandCards (+2 Red)
          let ((game2, _, evs1, _), gen2) =
                runState (processCommand (Req.CommitHandCards actorId chalId [cidHand]) game1) gen
          assertBool
            "HandCardsCommitted emitted"
            (any (\e -> case e.event of HandCardsCommitted _ _ -> True; _ -> False) evs1)

          -- 2. PlayChallengeStack (+4 Red -> total 6 >= 5, 0 flips -> severity 0)
          let ((game3, _, evs2, _), gen3) =
                runState (processCommand (Req.PlayChallengeStack actorId chalId cidDef [cidRes]) game2) gen2
          assertBool
            "ChallengeStackPlayed emitted"
            (any (\e -> case e.event of ChallengeStackPlayed _ _ -> True; _ -> False) evs2)

          -- 3. AddConsequence with auto-severity suppresses consequence when severity == 0
          let ((game4, _, evs3, _), gen4) =
                runState (processCommand (Req.AddConsequence actorId Nothing (Just chalId)) game3) gen3
          assertBool
            "No ConsequenceAdded at severity 0"
            (not (any (\e -> case e.event of ConsequenceAdded _ -> True; _ -> False) evs3))
          case Map.lookup actorId game4.actors of
            Just a -> length a.tableState.consequences @?= 0
            Nothing -> assertBool "Actor missing" False

          -- 4. EndDefense expends all 3 cards and emits ChallengeResolved
          let ((game5, _, evs4, _), _) = runState (processCommand (Req.EndDefense actorId) game4) gen4
          assertBool
            "ChallengeResolved emitted with 0 flips and 0 severity"
            ( any
                ( \e -> case e.event of
                    ChallengeResolved _ d -> d.flippedCount == 0 && d.severity == 0 && d.totalStrength == 6
                    _ -> False
                )
                evs4
            )
          case Map.lookup actorId game5.actors of
            Just a -> do
              a.coreState.defending @?= Map.empty
              length a.coreState.expended @?= 3
            Nothing -> assertBool "Actor missing" False
    , testCase
        "Per-Client Redaction: hides other actors' planned actions & targets during Planning, reveals in Resolution"
        $ do
          let env = GameEnv (mockCard "Fatigue") Map.empty Map.empty
              p1Id = ActorId (read "00000000-0000-0000-0000-000000000001")
              p2Id = ActorId (read "00000000-0000-0000-0000-000000000002")
              c1Id = CardInstanceId (read "00000000-0000-0000-0000-000000000011")
              c1 = Identified c1Id (mockAttackCard "Slash" Red 0)
              p1 =
                emptyActorState
                  { name = "P1"
                  , coreState = emptyCoreCardState{planned = Just (PStandard (CardStack c1 []) (Just p2Id))}
                  }
              p2 = emptyActorState{name = "P2", coreState = emptyCoreCardState{planned = Just PPass}}
              gamePlan = addActor p2Id p2 (addActor p1Id p1 (emptyGame env))
          backend <- initInMemoryDB
          let cfg =
                Config
                  { dbConfig = DBConfig "" "" "" ""
                  , port = 3004
                  , cardsDir = "data/cards"
                  , scenarioFile = "data/scenarios/starter.yaml"
                  , savedGameFile = Nothing
                  , useInMemoryDB = True
                  , useGargoyle = False
                  , seed = Just 42
                  , gameId = "test-redact"
                  }
              srvPlan = newServerState backend gamePlan (mkStdGen 1) cfg []

          -- RolePlayer p2Id sees p1Id's plan redacted as PRedacted 1, but sees own PPass
          let viewP2 = makeGameViewFor (Just (RolePlayer p2Id)) srvPlan
          fmap (.coreState.planned) (Map.lookup p1Id viewP2.actors) @?= Just (Just (PRedacted 1))
          fmap (.coreState.planned) (Map.lookup p2Id viewP2.actors) @?= Just (Just PPass)

          -- RoleGM sees full unredacted plan and secret target
          let viewGM = makeGameViewFor (Just RoleGM) srvPlan
          fmap (.coreState.planned) (Map.lookup p1Id viewGM.actors)
            @?= Just (Just (PStandard (CardStack c1 []) (Just p2Id)))

          -- In Resolution phase, RolePlayer p2Id sees full revealed plan
          let srvRes = srvPlan & #gameState .~ (gamePlan & #phase .~ Resolution)
              viewP2Res = makeGameViewFor (Just (RolePlayer p2Id)) srvRes
          fmap (.coreState.planned) (Map.lookup p1Id viewP2Res.actors)
            @?= Just (Just (PStandard (CardStack c1 []) (Just p2Id)))
    , testCase "Table Card Action Dispatch: PlanTableAction + StartResolution reveals RETableAction" $ do
        let env = GameEnv (mockCard "Fatigue") Map.empty Map.empty
            p1Id = ActorId (read "00000000-0000-0000-0000-000000000001")
            npcId = ActorId (read "00000000-0000-0000-0000-000000000002")
            tcId = CardInstanceId (read "00000000-0000-0000-0000-000000000050")
            r1Id = CardInstanceId (read "00000000-0000-0000-0000-000000000051")
            actDef = ActionDef (unsafeNonEmptyText "Shield Bash") Nothing "Shove target."
            shieldItem = emptyItemCard (unsafeNonEmptyText "Tower Shield") & #rules ?~ (RuleAction actDef :| [])
            r1 = Identified r1Id (mockCard "Grip")
            p1 =
              emptyActorState
                { name = "Knight"
                , coreState = emptyCoreCardState{hand = [r1]}
                , tableState =
                    TableState (Map.singleton tcId (Identified tcId (TCItem shieldItem), Equipped SlotOffHand)) []
                }
            npc = emptyActorState{name = "Goblin", actorType = "Monster"}
            g0 = addActor npcId npc (addActor p1Id p1 (emptyGame env))
            ((g1, _, _, _), gen1) = runState (processCommand (Req.PlanTableAction p1Id tcId 0 [r1Id] (Just npcId)) g0) (mkStdGen 1)
            ((g2, _, _, logs2), _) = runState (processCommand Req.StartResolution g1) gen1
        case Map.lookup p1Id g2.actors of
          Just a -> case a.coreState.revealed of
            Just (RETableAction tas mTgt) -> do
              tas.tableCardName @?= "Tower Shield"
              mTgt @?= Just npcId
            other -> assertBool ("Expected RETableAction, got " <> show other) False
          Nothing -> assertBool "Actor missing" False
        assertBool "Resolution log emitted for Table Card Action" (not (null logs2))
    , testCase "Crisis Cleanup Step: enforces Hand Limit (6) before advancing to next round" $ do
        let env = GameEnv (mockCard "Fatigue") Map.empty Map.empty
            p1Id = ActorId (read "00000000-0000-0000-0000-000000000001")
            npcId = ActorId (read "00000000-0000-0000-0000-000000000002")
            handCards =
              [ Identified (CardInstanceId (read $ "00000000-0000-0000-0000-00000000001" <> show i)) (mockCard "C")
              | i <- [1 .. 8 :: Int]
              ]
            deckCards =
              [ Identified (CardInstanceId (read $ "00000000-0000-0000-0000-00000000002" <> show i)) (mockCard "D")
              | i <- [1 .. 4 :: Int]
              ]
            p1 =
              emptyActorState
                { name = "Hero"
                , actorType = "PC"
                , coreState = emptyCoreCardState{hand = handCards, deck = deckCards}
                }
            npc =
              emptyActorState
                { name = "Wolf"
                , actorType = "Monster"
                , coreState = emptyCoreCardState{deck = deckCards}
                }
            gRes = (addActor npcId npc (addActor p1Id p1 (emptyGame env))){phase = Resolution, roundNumber = 1}

        -- EndRound from Resolution enters Cleanup because Hero has 8 cards (> 6)
        let ((gCleanup, _, _, _), gen1) = runState (processCommand Req.EndRound gRes) (mkStdGen 1)
        gCleanup.phase @?= Cleanup
        gCleanup.roundNumber @?= 1

        -- EndRound during Cleanup is rejected while Hero still has > 6 cards
        let ((gBlocked, resBlocked, _, _), gen2) = runState (processCommand Req.EndRound gCleanup) gen1
        gBlocked.phase @?= Cleanup
        case resBlocked of
          Left _ -> pure ()
          Right _ -> assertBool "Expected Left when hand limit exceeded" False

        -- Hero expends 2 cards down to 6
        let toExpend = map (.id) (take 2 handCards)
            ((gTrimmed, _, _, _), gen3) = runState (processCommand (Req.DiscardCards p1Id toExpend) gBlocked) gen2
        fmap (length . (.coreState.hand)) (Map.lookup p1Id gTrimmed.actors) @?= Just 6

        -- EndRound during Cleanup now succeeds: advances to Round 2 Planning and draws 2 cards
        let ((gNext, resNext, _, _), _) = runState (processCommand Req.EndRound gTrimmed) gen3
        case resNext of
          Right _ -> pure ()
          Left err -> assertBool ("Expected Right, got Left " <> show err) False
        gNext.phase @?= Planning
        gNext.roundNumber @?= 2
        fmap (length . (.coreState.hand)) (Map.lookup p1Id gNext.actors) @?= Just 8
    , testCase "Crisis Resolve: Divert sub-phase, redaction, divertedPool defense, and cleanup" $ do
        let env = GameEnv (mockCard "Fatigue") Map.empty Map.empty
            p1Id = ActorId (read "00000000-0000-0000-0000-000000000001")
            p2Id = ActorId (read "00000000-0000-0000-0000-000000000002")
            c1Id = CardInstanceId (read "00000000-0000-0000-0000-000000000011")
            c2Id = CardInstanceId (read "00000000-0000-0000-0000-000000000012")
            c3Id = CardInstanceId (read "00000000-0000-0000-0000-000000000013")
            c1 = Identified c1Id ((mockAttackCard "Strike" Red 0){stats = Stats 3 0 0})
            c2 = Identified c2Id ((mockCard "Guard"){stats = Stats 2 0 0})
            c3 = Identified c3Id ((mockAttackCard "Bite" Red 0){stats = Stats 4 0 0})
            p1 =
              emptyActorState
                { name = "Hero"
                , actorType = "PC"
                , coreState =
                    emptyCoreCardState
                      { hand = [c1, c2]
                      , deck =
                          [ Identified (CardInstanceId (read "00000000-0000-0000-0000-000000000014")) (mockCard "D1")
                          , Identified (CardInstanceId (read "00000000-0000-0000-0000-000000000015")) (mockCard "D2")
                          ]
                      }
                }
            p2 =
              emptyActorState
                { name = "Wolf"
                , actorType = "Monster"
                , coreState = emptyCoreCardState{hand = [c3]}
                }
            g0 = addActor p2Id p2 (addActor p1Id p1 (emptyGame env))
            ((g1, _, _, _), gen1) = runState (processCommand (Req.PlanAction p1Id c1Id [] (Just p2Id)) g0) (mkStdGen 10)
            ((g2, _, _, _), gen2) = runState (processCommand (Req.PlanAction p2Id c3Id [] (Just p1Id)) g1) gen1
            -- StartResolution reveals both attacks and enters Divert phase
            ((gDivert, _, _, _), gen3) = runState (processCommand Req.StartResolution g2) gen2
        gDivert.phase @?= Divert

        -- Hero chooses DivertToDefense; verify redaction hides Hero's choice from other players during Divert
        let ((gDecided, _, _, _), gen4) = runState (processCommand (Req.SetDivertDecision p1Id DivertToDefense) gDivert) gen3
        backend <- initInMemoryDB
        let cfg =
              Config
                (DBConfig "" "" "" "")
                3005
                "data/cards"
                "data/scenarios/starter.yaml"
                Nothing
                True
                False
                (Just 1)
                "test-divert"
            srvDiv = newServerState backend gDecided (mkStdGen 1) cfg []
            viewOther = makeGameViewFor (Just (RolePlayer p2Id)) srvDiv
            viewOwner = makeGameViewFor (Just (RolePlayer p1Id)) srvDiv
        fmap (.coreState.divertChoice) (Map.lookup p1Id viewOther.actors) @?= Just (Just DivertRedacted)
        fmap (.coreState.divertChoice) (Map.lookup p1Id viewOwner.actors) @?= Just (Just DivertToDefense)

        -- FinishDivert transitions to Resolution: Hero's stack moves to divertedPool and Hero's attack is REDiverted
        let ((gRes, _, _, _), gen5) = runState (processCommand Req.FinishDivert gDecided) gen4
        gRes.phase @?= Resolution
        case Map.lookup p1Id gRes.actors of
          Just hero -> do
            hero.coreState.revealed @?= Just REDiverted
            map (.id) hero.coreState.divertedPool @?= [c1Id]
            map (.id) hero.coreState.hand @?= [c2Id]
          Nothing -> assertBool "Hero missing" False

        -- EndRound expends unused divertedPool
        let ((gNext, _, _, _), _) = runState (processCommand Req.EndRound gRes) gen5
        case Map.lookup p1Id gNext.actors of
          Just hero -> do
            hero.coreState.divertedPool @?= []
            assertBool
              "Diverted card c1 was expended in Cleanup"
              (c1Id `elem` map (.id) hero.coreState.expended)
          Nothing -> assertBool "Hero missing" False
    , testCase "Crisis Resolve: SetDivertDecision rejects unthreatened actor even during Divert phase" $ do
        let env = GameEnv (mockCard "Fatigue") Map.empty Map.empty
            p1Id = ActorId (read "00000000-0000-0000-0000-000000000001")
            p2Id = ActorId (read "00000000-0000-0000-0000-000000000002")
            p3Id = ActorId (read "00000000-0000-0000-0000-000000000003")
            c1Id = CardInstanceId (read "00000000-0000-0000-0000-000000000011")
            c2Id = CardInstanceId (read "00000000-0000-0000-0000-000000000012")
            c3Id = CardInstanceId (read "00000000-0000-0000-0000-000000000013")
            c1 = Identified c1Id ((mockAttackCard "Strike" Red 0){stats = Stats 3 0 0})
            c2 = Identified c2Id ((mockAttackCard "Bite" Red 0){stats = Stats 4 0 0})
            c3 = Identified c3Id ((mockAttackCard "Snipe" Yellow 0){stats = Stats 3 0 0})
            mkActor nm typ cs = emptyActorState{name = nm, actorType = typ, coreState = emptyCoreCardState{hand = cs}}
            g0 =
              addActor p3Id (mkActor "Archer" "PC" [c3]) $
                addActor p2Id (mkActor "Wolf" "Monster" [c2]) $
                  addActor p1Id (mkActor "Hero" "PC" [c1]) (emptyGame env)
            -- Hero & Wolf target each other; Archer targets Wolf (nobody targets Archer)
            ((g1, _, _, _), gen1) = runState (processCommand (Req.PlanAction p1Id c1Id [] (Just p2Id)) g0) (mkStdGen 10)
            ((g2, _, _, _), gen2) = runState (processCommand (Req.PlanAction p2Id c2Id [] (Just p1Id)) g1) gen1
            ((g3, _, _, _), gen3) = runState (processCommand (Req.PlanAction p3Id c3Id [] (Just p2Id)) g2) gen2
            ((gDivert, _, _, _), gen4) = runState (processCommand Req.StartResolution g3) gen3
        gDivert.phase @?= Divert
        -- Unthreatened Archer must be rejected
        let ((_, archerRes, _, _), _) =
              runState (processCommand (Req.SetDivertDecision p3Id DivertToDefense) gDivert) gen4
        case archerRes of
          Left _ -> pure ()
          Right _ -> assertBool "Expected SetDivertDecision to fail for unthreatened actor" False
    , testCase
        "Crisis Resolve: Multi-threat allocation gate blocks deck flips until LockDefenseAllocation"
        $ do
          let env = GameEnv (mockCard "Fatigue") Map.empty Map.empty
              p1Id = ActorId (read "00000000-0000-0000-0000-000000000001")
              w1Id = ActorId (read "00000000-0000-0000-0000-000000000002")
              w2Id = ActorId (read "00000000-0000-0000-0000-000000000003")
              cH1 = CardInstanceId (read "00000000-0000-0000-0000-000000000031")
              cH2 = CardInstanceId (read "00000000-0000-0000-0000-000000000032")
              cD1 = CardInstanceId (read "00000000-0000-0000-0000-000000000033")
              cW1 = CardInstanceId (read "00000000-0000-0000-0000-000000000034")
              cW2 = CardInstanceId (read "00000000-0000-0000-0000-000000000035")
              p1 =
                emptyActorState
                  { name = "Hero"
                  , actorType = "PC"
                  , coreState =
                      emptyCoreCardState
                        { hand =
                            [ Identified cH1 ((mockCard "Block 1"){stats = Stats 2 0 0})
                            , Identified cH2 ((mockCard "Block 2"){stats = Stats 2 0 0})
                            ]
                        , deck = [Identified cD1 ((mockCard "TopDeck"){stats = Stats 3 0 0})]
                        , planned = Just PPass
                        }
                  }
              w1 =
                emptyActorState
                  { name = "Wolf 1"
                  , actorType = "Monster"
                  , coreState =
                      emptyCoreCardState{hand = [Identified cW1 ((mockAttackCard "Bite 1" Red 0){stats = Stats 4 0 0})]}
                  }
              w2 =
                emptyActorState
                  { name = "Wolf 2"
                  , actorType = "Monster"
                  , coreState =
                      emptyCoreCardState{hand = [Identified cW2 ((mockAttackCard "Bite 2" Red 0){stats = Stats 4 0 0})]}
                  }
              g0 = addActor w2Id w2 (addActor w1Id w1 (addActor p1Id p1 (emptyGame env)))
              ((g1, _, _, _), gen1) = runState (processCommand (Req.PlanAction w1Id cW1 [] (Just p1Id)) g0) (mkStdGen 20)
              ((g2, _, _, _), gen2) = runState (processCommand (Req.PlanAction w2Id cW2 [] (Just p1Id)) g1) gen1
              -- Hero passed, so no divertable actor -> goes straight to Resolution
              ((gRes, _, _, _), gen3) = runState (processCommand Req.StartResolution g2) gen2
          gRes.phase @?= Resolution
          let chalIds =
                [ ch.id
                | le <- gRes.history
                , LogChallenge ch _ <- [le.payload]
                ]
          (cid1, cid2) <- case chalIds of
            [a, b] -> pure (a, b)
            other -> fail ("Expected 2 challenges, got " <> show (length other))

          -- Flipping before LockDefenseAllocation is rejected because Hero faces 2 incoming threats
          let ((_, flipBlockedRes, _, _), gen4) = runState (processCommand (Req.Defend p1Id cid1) gRes) gen3
          case flipBlockedRes of
            Left _ -> pure ()
            Right _ -> assertBool "Expected flip to be blocked until LockDefenseAllocation" False

          -- Allocate 1 hand card to Threat 1 and 1 hand card to Threat 2
          let ((gAlloc1, _, _, _), gen5) = runState (processCommand (Req.CommitHandCards p1Id cid1 [cH1]) gRes) gen4
              ((gAlloc2, _, _, _), gen6) = runState (processCommand (Req.CommitHandCards p1Id cid2 [cH2]) gAlloc1) gen5
          fmap (Map.size . (.coreState.defending)) (Map.lookup p1Id gAlloc2.actors) @?= Just 2

          -- Lock allocation, then flip on Threat 1 succeeds
          let ((gLocked, _, _, _), gen7) = runState (processCommand (Req.LockDefenseAllocation p1Id) gAlloc2) gen6
              ((gFlipped, flipRes, _, _), _) = runState (processCommand (Req.Defend p1Id cid1) gLocked) gen7
          case flipRes of
            Right _ -> pure ()
            Left err -> assertBool ("Expected flip to succeed after lock, got " <> show err) False
          case Map.lookup p1Id gFlipped.actors >>= Map.lookup cid1 . (.coreState.defending) of
            Just res -> length res.flippedCards @?= 1
            Nothing -> assertBool "Expected flipped card recorded on Threat 1" False
    ]

-- Helpers

mockConsCard :: Text -> Int -> ConsequenceCard
mockConsCard name' sev =
  ConsequenceCard
    { name = fromJust (mkNonEmptyText name')
    , tags = Nothing
    , passive = Nothing
    , effects = Nothing
    , severity = sev
    , defeatsActor = False
    , notes = Nothing
    , rules = Nothing
    }

-- Helper to match constructor names for easier assertion
toConstr :: GameEvent -> String
toConstr (CardsCreated{}) = "CardsCreated"
toConstr (DeckShuffled{}) = "DeckShuffled"
toConstr (CardDrawn{}) = "CardDrawn"
toConstr (CardFlippedForChallenge{}) = "CardFlippedForChallenge"
toConstr _ = "Other"

mockCard :: Text -> CoreCard
mockCard name' =
  CoreCard
    { name = fromJust (mkNonEmptyText name')
    , cost = Nothing
    , tags = Nothing
    , attack = Nothing
    , stats = Stats 0 0 0
    , rules = Nothing
    , flavor = Nothing
    }

mockAttackCard :: Text -> ResourceType -> Int -> CoreCard
mockAttackCard name' color cost' =
  CoreCard
    { name = unsafeNonEmptyText name'
    , cost = Just cost'
    , tags = Nothing
    , stats = Stats 1 1 1
    , attack =
        Just
          ( AttackDef
              { power = StackPower color 0 Nothing
              , resistedBy = color
              , consequences = Nothing
              , effect = Nothing
              }
          )
    , rules = Nothing
    , flavor = Nothing
    }

mockResCard :: Text -> CoreCard
mockResCard name' =
  CoreCard
    { name = unsafeNonEmptyText name'
    , cost = Nothing
    , tags = Nothing
    , stats = Stats 5 5 5
    , attack = Nothing
    , rules = Nothing
    , flavor = Nothing
    }

emptyActorState :: ActorState
emptyActorState =
  ActorState
    { coreState = emptyCoreCardState
    , tableState =
        TableState
          { assets = Map.empty
          , consequences = []
          }
    , name = "Tester"
    , actorType = "PC"
    , spatial = SpatialState 0 0 1 Nothing Nothing
    , plannedMove = Nothing
    , plannedRank = Nothing
    }
