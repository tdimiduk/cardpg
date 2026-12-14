{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}

module ModeTransitionTest (test_mode_transition) where

import Control.Monad.State (runState)
import Data.Map.Strict qualified as Map
import Data.Maybe (isJust)
import System.Directory (doesDirectoryExist, doesFileExist)
import System.FilePath ((</>))
import Test.Tasty (TestTree, testGroup)
import Test.Tasty.HUnit (assertBool, assertFailure, testCase, (@?=))

import Api.Request (ApiRequest (..))
import Api.Types (CrisisTransitionOptions (..), Phase (..), PlayMode (..))
import Core.Card (ConsequenceCard (..))
import Core.Card.Exploration (LocationId (..))
import Core.NonEmptyText (unsafeNonEmptyText)
import Core.State
  ( ActorState (..)
  , BattleRank (..)
  , CardStack (..)
  , CoreCardState (..)
  , ExplorationFocus (..)
  , GameEnv (..)
  , MapMode (..)
  , PlannedAction (..)
  , SpatialState (..)
  , WorldState (..)
  )
import Server.Dispatch (processCommand)
import Server.Game (GameState (..))
import Server.Scenario (initExplorationActor, loadScenario)

resolvePath :: FilePath -> IO FilePath
resolvePath rel = do
  dExists <- doesDirectoryExist rel
  fExists <- doesFileExist rel
  if dExists || fExists
    then pure rel
    else pure (".." </> rel)

enableVigilance :: GameState -> GameState
enableVigilance g =
  g
    { useVigilance = True
    , actors = Map.map (initExplorationActor True) g.actors
    }

test_mode_transition :: TestTree
test_mode_transition =
  testGroup
    "Mode Transitions (Exploration <-> Crisis)"
    [ testCase
        "Transition to Crisis (useVigilance = True): moves Vigilance pool to hand, spawns encounter actors, sets MapModeRank"
        $ do
          modPath <- resolvePath "data/modules/crag_gallows"
          (rawGame, gen0) <- loadScenario modPath (Just 42)
          let initGame = enableVigilance rawGame

          initGame.playMode @?= ModeAdventuring
          (valId, vallhach) <- case Map.toList initGame.actors of
            [x] -> pure x
            other -> assertFailure $ "Expected 1 actor, got " ++ show (length other)
          vallhach.coreState.hand @?= []
          vallhach.coreState.vigilanceDial @?= 2
          length vallhach.coreState.vigilancePool @?= 2

          case initGame.worldState of
            Nothing -> assertBool "Missing worldState" False
            Just wsInit -> do
              assertBool "Has goblin_lookout template" (Map.member "goblin_lookout" wsInit.actorTemplates)
              assertBool "Has goblin_sentry template" (Map.member "goblin_sentry" wsInit.actorTemplates)

          -- Move party focus to loc_sorting_yard where an encounter is waiting
          let gameAtYard = case initGame.worldState of
                Just ws -> initGame{worldState = Just (ws{focus = AtLocation (LocationId "loc_sorting_yard")})}
                Nothing -> error "Missing worldState"

          -- Transition to Crisis mode
          let ((crisisGame, _, _, _), _) =
                runState (processCommand (TransitionMode ModeCrisis Nothing) gameAtYard) gen0

          crisisGame.playMode @?= ModeCrisis
          crisisGame.phase @?= Planning
          crisisGame.roundNumber @?= 1
          crisisGame.mapMode @?= Just MapModeRank

          -- Check Vallhach: vigilance pool moved into hand
          case Map.lookup valId crisisGame.actors of
            Nothing -> assertBool "Vallhach missing in crisis game" False
            Just vCrisis -> do
              length vCrisis.coreState.hand @?= 2
              vCrisis.coreState.vigilancePool @?= []
              vCrisis.spatial.rank @?= Just FrontRank

          -- Check spawned goblins: goblin_lookout and goblin_sentry
          Map.size crisisGame.actors @?= 3
          let hostiles = [a | a <- Map.elems crisisGame.actors, a.actorType /= "PC"]
          length hostiles @?= 2
          let lookout = [a | a <- hostiles, a.name == "goblin_lookout"]
          let sentry = [a | a <- hostiles, a.name == "goblin_sentry"]
          length lookout @?= 1
          length sentry @?= 1

          -- Goblins committed their initial hand (3 cards) into their auto-planned action
          case lookout of
            [l] -> do
              assertBool "Lookout auto-planned" (isJust l.coreState.planned)
              case l.coreState.planned of
                Just (PStandard (CardStack _ res) mTgt) -> do
                  (1 + length res) @?= 3
                  mTgt @?= Just valId
                _ -> assertBool "Expected PStandard action" False
              l.spatial.rank @?= Just FrontRank
            _ -> assertBool "Lookout missing" False

          case sentry of
            [s] -> do
              assertBool "Sentry auto-planned" (isJust s.coreState.planned)
              case s.coreState.planned of
                Just (PStandard (CardStack _ res) mTgt) -> do
                  (1 + length res) @?= 3
                  mTgt @?= Just valId
                _ -> assertBool "Expected PStandard action" False
              s.spatial.rank @?= Just FrontRank
            _ -> assertBool "Sentry missing" False

          -- Location encounter cleared from worldState to prevent duplicate spawning
          case crisisGame.worldState of
            Nothing -> assertBool "Missing worldState after transition" False
            Just wsFinal ->
              Map.member (LocationId "loc_sorting_yard") wsFinal.locationEncounters @?= False
    , testCase
        "Transition to Exploration (useVigilance = True): discards PC hands, refills Vigilance, clears hostiles"
        $ do
          modPath <- resolvePath "data/modules/crag_gallows"
          (rawGame, gen0) <- loadScenario modPath (Just 42)
          let initGame = enableVigilance rawGame

          -- Transition to Crisis at sorting yard
          let gameAtYard = case initGame.worldState of
                Just ws -> initGame{worldState = Just (ws{focus = AtLocation (LocationId "loc_sorting_yard")})}
                Nothing -> error "Missing worldState"

          let ((crisisGame, _, _, _), gen1) =
                runState (processCommand (TransitionMode ModeCrisis Nothing) gameAtYard) gen0
          crisisGame.playMode @?= ModeCrisis
          Map.size crisisGame.actors @?= 3

          -- Now manually transition back to Exploration mode
          let ((expGame, _, _, _), _) =
                runState (processCommand (TransitionMode ModeAdventuring Nothing) crisisGame) gen1

          expGame.playMode @?= ModeAdventuring
          expGame.phase @?= Planning
          expGame.mapMode @?= Nothing

          -- Hostiles removed, only Vallhach remains
          Map.size expGame.actors @?= 1
          case Map.elems expGame.actors of
            [vallhach] -> do
              vallhach.coreState.hand @?= []
              vallhach.coreState.vigilanceDial @?= 2
              length vallhach.coreState.vigilancePool @?= 2
            _ -> assertBool "Expected exactly 1 PC remaining" False
    , testCase
        "Auto-transition to Exploration (useVigilance = False): expends hand, keeps vigilancePool empty"
        $ do
          modPath <- resolvePath "data/modules/crag_gallows"
          (initGame, gen0) <- loadScenario modPath (Just 42)
          initGame.useVigilance @?= False

          -- Transition to crisis at sorting yard
          let gameAtYard = case initGame.worldState of
                Just ws -> initGame{worldState = Just (ws{focus = AtLocation (LocationId "loc_sorting_yard")})}
                Nothing -> error "Missing worldState"

          let ((crisisGame, _, _, _), gen1) =
                runState (processCommand (TransitionMode ModeCrisis Nothing) gameAtYard) gen0

          -- With useVigilance = False, PC draws 4 entry cards + 2 Round 1 Plan Step cards = 6
          (valId, _) <- case Map.toList initGame.actors of
            (x : _) -> pure x
            [] -> assertFailure "Expected PC in initGame.actors"
          case Map.lookup valId crisisGame.actors of
            Just pc -> length pc.coreState.hand @?= 6
            Nothing -> assertBool "PC missing in crisisGame" False

          (hostileId1, hostileId2) <- case [aid | (aid, a) <- Map.toList crisisGame.actors, a.actorType /= "PC"] of
            [h1, h2] -> pure (h1, h2)
            other -> assertFailure $ "Expected 2 hostiles, got " ++ show (length other)

          let takenOutCard =
                ConsequenceCard
                  { name = unsafeNonEmptyText "Taken Out"
                  , tags = Nothing
                  , passive = Nothing
                  , effects = Nothing
                  , severity = 3
                  , defeatsActor = True
                  , notes = Nothing
                  , rules = Nothing
                  }
              crisisGameWithCons =
                crisisGame
                  { env = crisisGame.env{consequenceCardTemplates = Map.singleton "Taken Out" takenOutCard}
                  }

          -- Defeat the first hostile with a defeating consequence
          let ((gameAfterDefeat1, _, _, _), gen2) =
                runState
                  (processCommand (AddConsequence hostileId1 (Just 3) Nothing) crisisGameWithCons)
                  gen1
          -- First hostile defeated, but second is still alive -> still in crisis mode
          gameAfterDefeat1.playMode @?= ModeCrisis

          -- Defeat the second hostile with severity 3 consequence
          let ((gameAfterDefeat2, _, _, _), _) =
                runState (processCommand (AddConsequence hostileId2 (Just 3) Nothing) gameAfterDefeat1) gen2

          -- All hostiles defeated -> automatically transitions to ModeAdventuring!
          gameAfterDefeat2.playMode @?= ModeAdventuring
          gameAfterDefeat2.mapMode @?= Nothing
          Map.size gameAfterDefeat2.actors @?= 1
          case Map.elems gameAfterDefeat2.actors of
            [pc] -> do
              pc.coreState.hand @?= []
              pc.coreState.vigilancePool @?= []
            _ -> assertBool "Expected only PC remaining" False
    , testCase
        "Transition to Crisis with Surprise & Helpless options (useVigilance = False)"
        $ do
          modPath <- resolvePath "data/modules/crag_gallows"
          (initGame, gen0) <- loadScenario modPath (Just 42)
          initGame.useVigilance @?= False
          (valId, _) <- case Map.toList initGame.actors of
            (x : _) -> pure x
            [] -> assertFailure "Expected PC in initGame.actors"
          let gameAtYard = case initGame.worldState of
                Just ws -> initGame{worldState = Just (ws{focus = AtLocation (LocationId "loc_sorting_yard")})}
                Nothing -> error "Missing worldState"

          -- 1) Surprised (not helpless): draws 4 starting cards, skips Round 1 Plan Step (no +2 draw, PPass, surprised = True)
          let surpriseOpts = CrisisTransitionOptions{surprisedActors = [valId], helplessActors = []}
              ((surprisedGame, _, _, _), genSurp) =
                runState (processCommand (TransitionMode ModeCrisis (Just surpriseOpts)) gameAtYard) gen0
          case Map.lookup valId surprisedGame.actors of
            Just pc -> do
              length pc.coreState.hand @?= 4
              pc.coreState.surprised @?= True
              pc.coreState.planned @?= Just PPass
            Nothing -> assertBool "PC missing" False

          -- Exiting Crisis early clears the surprised flag
          let ((exitedEarlyGame, _, _, _), _) =
                runState (processCommand (TransitionMode ModeAdventuring Nothing) surprisedGame) genSurp
          case Map.lookup valId exitedEarlyGame.actors of
            Just pc -> pc.coreState.surprised @?= False
            Nothing -> assertBool "PC missing after early exit" False

          -- 2) Helpless & Surprised: draws 0 starting cards, skips Round 1 Plan Step
          let helplessOpts = CrisisTransitionOptions{surprisedActors = [valId], helplessActors = [valId]}
              ((helplessGame, _, _, _), _) =
                runState (processCommand (TransitionMode ModeCrisis (Just helplessOpts)) gameAtYard) gen0
          case Map.lookup valId helplessGame.actors of
            Just pc -> do
              length pc.coreState.hand @?= 0
              pc.coreState.surprised @?= True
              pc.coreState.planned @?= Just PPass
            Nothing -> assertBool "PC missing" False
    ]
