{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE OverloadedRecordDot #-}

module Server.Dispatch
  ( processCommand
  ) where

import Control.Lens (at, (%~), (&), (.~), (?~))
import Control.Monad (void)
import Control.Monad.State (State, state)
import Data.Bifunctor (first)
import Data.Generics.Labels ()
import Data.Map.Strict qualified as Map
import Data.Maybe (fromMaybe)
import System.Random (StdGen)
import System.Random.Stateful (uniform)

import Api.Types (PlayMode (..), defaultCrisisTransitionOptions)
import Core.Card (CoreCard (..), Identified (..))
import Core.Card.Exploration
  ( ClockDeckId (..)
  , ClockEventCard (..)
  , ClockNarrative (..)
  )
import Core.DSL (toText)
import Core.Logic.Combat (computeStackContribution)
import Core.Logic.Deck qualified as Logic
import Core.Logic.Exploration qualified as LogicExpl
import Core.Logic.Monad (GameM)
import Core.Logic.Planning qualified as Logic
import Core.Logic.Status qualified as Logic
import Core.NonEmptyText (getRawText)
import Core.Primitives (ActorId, ChallengeId)
import Core.Rules.Task (TaskDef (..))
import Core.State
  ( ActiveChallenge (..)
  , ActiveChallengeResolution (..)
  , ActorState (..)
  , AvailableTask (..)
  , ChallengeDomain (..)
  , ChallengeSource (..)
  , CoreCardState (..)
  , ExplorationFocus (..)
  , GameEvent (..)
  , LocationRuntimeState (..)
  , PlannedAction (PPass)
  , RevealedEffect (..)
  , TeamworkProgress (..)
  , WorldState (..)
  , defaultHandLimit
  )
import Core.Stats (getStat)
import Core.Time (formatExpeditionTime)
import Data.Text (Text, pack)
import Server.ChatParser (ChallengeDetails (..), ChatCommand (..), parseChatCommand)
import Server.Engine
  ( actorsExceedingHandLimit
  , autoPlanForNPCs
  , beginNextCrisisRound
  , cleanupCrisisRound
  , concludeRound
  , eligibleDivertActors
  , incomingThreatsFor
  , resolveDivertPhase
  , revealPlannedActions
  , runActorAction
  , transitionToCrisis
  , transitionToCrisisWithOptions
  , transitionToExploration
  )
import Server.Presenter (eventToLogs, explorationEventToLog)
import Server.Types
  ( ActorGameEvent (..)
  , GameState (..)
  , LogEntry (..)
  , LogPayload (..)
  , LogSender (..)
  , Phase (..)
  , StateUpdate (..)
  )

import Api.Request (ApiRequest (..))

mkLogEntry :: LogSender -> LogPayload -> State StdGen LogEntry
mkLogEntry sender payload = do
  logId <- state uniform
  return $
    LogEntry
      { id = logId
      , sender = sender
      , payload = payload
      }

processCommand
  :: ApiRequest a
  -> GameState
  -> State StdGen (GameState, a, [ActorGameEvent], [LogEntry])
processCommand cmd game =
  case cmd of
    StartResolution -> do
      (newGame, events) <- revealPlannedActions game
      let nextPhase =
            if newGame.playMode == ModeCrisis && not (null (eligibleDivertActors newGame))
              then Divert
              else Resolution
          resolvedGame = newGame & #phase .~ nextPhase
      let payloads =
            concatMap
              (\(ActorGameEvent aid evt) -> eventToLogs aid evt resolvedGame)
              events
      newLogs <- mapM (\(p, aid) -> mkLogEntry (resolveSender aid game) p) payloads
      divertLogs <-
        if nextPhase == Divert
          then do
            l <-
              mkLogEntry
                SenderSystem
                ( LogInfo
                    "Divert Step: Threatened actors may simultaneously choose to Keep or Divert their revealed stack."
                )
            pure [l]
          else pure []
      let allLogs = newLogs ++ divertLogs
          finalGame = resolvedGame & #history %~ (++ allLogs)
      return (finalGame, Right [], events, allLogs)
    SetDivertDecision tid decision ->
      if game.phase /= Divert
        then return (game, Left "Divert decisions can only be made during the Divert phase.", [], [])
        else
          if tid `notElem` eligibleDivertActors game
            then
              return
                ( game
                , Left "Actor is not eligible to Divert (must have a divertable stack and face an incoming threat)."
                , []
                , []
                )
            else runStandard tid (Logic.setDivertDecision decision)
    FinishDivert ->
      if game.phase /= Divert
        then return (game, Left "Not currently in the Divert phase.", [], [])
        else do
          (divertedGame, updates, events) <- resolveDivertPhase game
          let resolvedGame = divertedGame & #phase .~ Resolution
              payloads =
                concatMap
                  (\(ActorGameEvent aid evt) -> eventToLogs aid evt resolvedGame)
                  events
          newLogs <- mapM (\(p, aid) -> mkLogEntry (resolveSender aid game) p) payloads
          resLog <-
            mkLogEntry SenderSystem (LogInfo "Divert Step complete. Allocate defense across incoming threats.")
          let allLogs = newLogs ++ [resLog]
              finalGame = resolvedGame & #history %~ (++ allLogs)
          return (finalGame, Right updates, events, allLogs)
    LockDefenseAllocation tid ->
      runStandard tid Logic.lockDefenseAllocation
    EndRound -> do
      case game.playMode of
        ModeAdventuring -> do
          (newGame, updates, roundEvents, explPayloads) <- concludeRound game
          if newGame.playMode == ModeCrisis
            then do
              logCrisis <- mkLogEntry SenderSystem (LogInfo "Encounter triggered! Transitioning to Crisis mode.")
              explLogs <- mapM (mkLogEntry SenderSystem) explPayloads
              let allLogs = explLogs ++ [logCrisis]
                  finalGame = newGame & #history %~ (++ allLogs)
              return (finalGame, Right updates, roundEvents, allLogs)
            else do
              let newRound = newGame.roundNumber
                  roundStartEvent = ActorGameEvent Nothing (RoundStarted newRound)
                  payloads =
                    concatMap
                      (\(ActorGameEvent aid evt) -> eventToLogs aid evt newGame)
                      (roundEvents ++ [roundStartEvent])
              newLogs <- mapM (\(p, aid) -> mkLogEntry (resolveSender aid game) p) payloads
              explLogs <- mapM (mkLogEntry SenderSystem) explPayloads
              let allLogs = newLogs ++ explLogs
                  finalGame = newGame & #history %~ (++ allLogs)
              return (finalGame, Right updates, roundEvents ++ [roundStartEvent], allLogs)
        ModeCrisis -> case game.phase of
          Cleanup ->
            case actorsExceedingHandLimit game of
              over@(_ : _) -> do
                let names = map (\(_, a) -> a.name) over
                    msg =
                      "Hand limit ("
                        <> pack (show defaultHandLimit)
                        <> ") exceeded by "
                        <> pack (show names)
                        <> "; expend excess cards before starting the next round."
                return (game, Left msg, [], [])
              [] -> do
                (drawnGame, drawUpdates, drawEvents) <- beginNextCrisisRound game
                (gameWithPlan, planEvents) <- autoPlanForNPCs drawnGame
                let newRound = game.roundNumber + 1
                    planningGame =
                      gameWithPlan
                        & #phase .~ Planning
                        & #roundNumber .~ newRound
                    roundStartEvent = ActorGameEvent Nothing (RoundStarted newRound)
                    payloads =
                      concatMap
                        (\(ActorGameEvent aid evt) -> eventToLogs aid evt planningGame)
                        (drawEvents ++ [roundStartEvent])
                newLogs <- mapM (\(p, aid) -> mkLogEntry (resolveSender aid game) p) payloads
                let finalGame = planningGame & #history %~ (++ newLogs)
                return (finalGame, Right drawUpdates, planEvents ++ drawEvents ++ [roundStartEvent], newLogs)
          _ -> do
            (cleanedGame, cleanUpdates, cleanEvents) <- cleanupCrisisRound game
            let hostiles = filter (\a -> a.actorType /= "PC") (Map.elems cleanedGame.actors)
            if not (null hostiles) && all Logic.isDefeated hostiles
              then do
                (expGame, expUpdates, expEvents) <- transitionToExploration cleanedGame
                logEntry <- mkLogEntry SenderSystem (LogInfo "All hostiles defeated. Resuming exploration mode.")
                let allUpdates = cleanUpdates ++ expUpdates
                    allEvents = cleanEvents ++ expEvents
                    finalGame = expGame & #history %~ (++ [logEntry])
                return (finalGame, Right allUpdates, allEvents, [logEntry])
              else case actorsExceedingHandLimit cleanedGame of
                (_ : _) -> do
                  let cleanupGame = cleanedGame & #phase .~ Cleanup
                      cleanPayloads =
                        concatMap
                          (\(ActorGameEvent aid evt) -> eventToLogs aid evt cleanupGame)
                          cleanEvents
                  cleanLogs <- mapM (\(p, aid) -> mkLogEntry (resolveSender aid game) p) cleanPayloads
                  limitLog <-
                    mkLogEntry
                      SenderSystem
                      ( LogInfo $
                          "Cleanup Step: Expend down to Hand Limit ("
                            <> pack (show defaultHandLimit)
                            <> ") before the next round."
                      )
                  let allLogs = cleanLogs ++ [limitLog]
                      finalGame = cleanupGame & #history %~ (++ allLogs)
                  return (finalGame, Right cleanUpdates, cleanEvents, allLogs)
                [] -> do
                  (drawnGame, drawUpdates, drawEvents) <- beginNextCrisisRound cleanedGame
                  (gameWithPlan, planEvents) <- autoPlanForNPCs drawnGame
                  let newRound = game.roundNumber + 1
                      planningGame =
                        gameWithPlan
                          & #phase .~ Planning
                          & #roundNumber .~ newRound
                      roundEvents = cleanEvents ++ drawEvents
                      roundStartEvent = ActorGameEvent Nothing (RoundStarted newRound)
                      payloads =
                        concatMap
                          (\(ActorGameEvent aid evt) -> eventToLogs aid evt planningGame)
                          (roundEvents ++ [roundStartEvent])
                  newLogs <- mapM (\(p, aid) -> mkLogEntry (resolveSender aid game) p) payloads
                  let allUpdates =
                        Map.elems $ Map.fromList [(u.actorId, u) | u <- cleanUpdates ++ drawUpdates]
                      finalGame = planningGame & #history %~ (++ newLogs)
                  return (finalGame, Right allUpdates, planEvents ++ roundEvents ++ [roundStartEvent], newLogs)
    SendChat maybeAid content -> do
      case parseChatCommand content of
        CmdChallenge (ChallengeDetails color val name desc) -> do
          -- Generate ID for ad-hoc challenge
          cid <- state uniform

          -- Ad-hoc challenge Logic
          let challenge =
                ActiveChallenge
                  { id = cid
                  , source = CSAdHoc name desc
                  , challengeStrength = val
                  , challengeColor = color
                  , challengeDomain = CombatTrauma
                  , consequencePool = Nothing
                  , timePerFlip = Nothing
                  , target = Nothing
                  }
          let logPayload =
                LogChallenge
                  { challenge = challenge
                  , plannedAction = PPass
                  }

          let sender = resolveSender maybeAid game
          logEntry <- mkLogEntry sender logPayload

          let newGame =
                game
                  & #phase .~ Resolution
                  & #history %~ (++ [logEntry])
          return (newGame, (), [], [logEntry])
        CmdText _ -> do
          -- Normal Chat
          let sender = resolveSender maybeAid game
          logEntry <- mkLogEntry sender (LogChat content)
          let newLogs = [logEntry]
          let finalGame = game & #history %~ (++ newLogs)
          return (finalGame, (), [], newLogs)
    Join _ -> error "Join is handled by the connection layer" -- Should never be called here
    SetRole _ -> error "SetRole is handled by the connection layer" -- Should never be called here
    UndoPhase -> error "UndoPhase is handled by the connection layer" -- Should never be called here
    SaveCustomCard _ _ -> error "SaveCustomCard is handled by the connection layer" -- Should never be called here
    DrawCards tid -> runStandard tid Logic.drawCard
    CommitHandCards tid cid cardIds ->
      case findChallengeById cid game.history of
        Just challenge -> do
          (maybeEvents, newGame) <-
            runActorAction tid (Logic.commitHandCardsForChallenge challenge cardIds) game
          case maybeEvents of
            Nothing -> return (game, Right [], [], [])
            Just events -> do
              let updatedActorState = case Map.lookup tid newGame.actors of
                    Just a -> a
                    Nothing -> error "Actor missing after update"
                  actorEvents = map (ActorGameEvent (Just tid)) events
                  stateUpdates = [StateUpdate tid updatedActorState]
                  payloads = concatMap (\evt -> eventToLogs (Just tid) evt newGame) events
              newLogs <- mapM (\(p, aid) -> mkLogEntry (resolveSender aid game) p) payloads
              let addedStrength =
                    sum
                      [ getStat challenge.challengeColor c.content.stats
                      | HandCardsCommitted _ cs <- events
                      , c <- cs
                      ]
                  finalWorldState = case newGame.worldState of
                    Just ws
                      | addedStrength > 0
                      , Just tp <- ws.activeTeamworkChallenge
                      , tp.activeChallenge.id == cid ->
                          let (ws', _isComplete) =
                                LogicExpl.contributeHandStrengthToTeamwork updatedActorState.name addedStrength ws
                           in Just ws'
                    other -> other
                  finalGame = (newGame & #worldState .~ finalWorldState) & #history %~ (++ newLogs)
              return (finalGame, Right stateUpdates, actorEvents, newLogs)
        Nothing -> runStandard tid (return ())
    PlayChallengeStack tid cid acId resIds ->
      case findChallengeById cid game.history of
        Just challenge -> do
          (maybeEvents, newGame) <-
            runActorAction tid (Logic.playStackForChallenge challenge acId resIds) game
          case maybeEvents of
            Nothing -> return (game, Right [], [], [])
            Just events -> do
              let updatedActorState = case Map.lookup tid newGame.actors of
                    Just a -> a
                    Nothing -> error "Actor missing after update"
                  actorEvents = map (ActorGameEvent (Just tid)) events
                  stateUpdates = [StateUpdate tid updatedActorState]
                  payloads = concatMap (\evt -> eventToLogs (Just tid) evt newGame) events
              newLogs <- mapM (\(p, aid) -> mkLogEntry (resolveSender aid game) p) payloads
              let addedStrength =
                    sum
                      [ computeStackContribution challenge stack
                      | ChallengeStackPlayed _ stack <- events
                      ]
                  finalWorldState = case newGame.worldState of
                    Just ws
                      | addedStrength > 0
                      , Just tp <- ws.activeTeamworkChallenge
                      , tp.activeChallenge.id == cid ->
                          let (ws', _isComplete) =
                                LogicExpl.contributeHandStrengthToTeamwork updatedActorState.name addedStrength ws
                           in Just ws'
                    other -> other
                  finalGame = (newGame & #worldState .~ finalWorldState) & #history %~ (++ newLogs)
              return (finalGame, Right stateUpdates, actorEvents, newLogs)
        Nothing -> runStandard tid (return ())
    Defend tid cid ->
      case findChallengeById cid game.history of
        Just challenge ->
          case Map.lookup tid game.actors of
            Nothing -> return (game, Right [], [], [])
            Just actor ->
              let isMultiThreatCrisis =
                    game.playMode == ModeCrisis
                      && (length (incomingThreatsFor tid game) > 1 || Map.size actor.coreState.defending > 1)
               in if isMultiThreatCrisis && not actor.coreState.defenseAllocationLocked
                    then
                      return
                        ( game
                        , Left "Lock defense allocation across all incoming threats before flipping from deck."
                        , []
                        , []
                        )
                    else do
                      (maybeEvents, newGame) <- runActorAction tid (Logic.flipCardForChallenge challenge) game
                      case maybeEvents of
                        Nothing -> return (game, Right [], [], [])
                        Just events -> do
                          let updatedActorState = case Map.lookup tid newGame.actors of
                                Just a -> a
                                Nothing -> error "Actor missing after update"
                              actorEvents = map (ActorGameEvent (Just tid)) events
                              stateUpdates = [StateUpdate tid updatedActorState]
                              payloads = concatMap (\evt -> eventToLogs (Just tid) evt newGame) events
                          newLogs <- mapM (\(p, aid) -> mkLogEntry (resolveSender aid game) p) payloads
                          let finalWorldState = case newGame.worldState of
                                Just ws
                                  | Just tp <- ws.activeTeamworkChallenge
                                  , tp.activeChallenge.id == cid ->
                                      let flippedCards = [c | CardFlippedForChallenge _ c <- events]
                                          (ws', _isComplete, _extraDur) =
                                            LogicExpl.contributeToTeamworkChallenge updatedActorState.name flippedCards ws
                                       in Just ws'
                                other -> other
                              finalGame = (newGame & #worldState .~ finalWorldState) & #history %~ (++ newLogs)
                          return (finalGame, Right stateUpdates, actorEvents, newLogs)
        Nothing -> runStandard tid (return ())
    EndDefense tid ->
      runStandard
        tid
        (Logic.endDefenseWithHandExpend (game.playMode == ModeAdventuring && not game.useVigilance))
    PlanMove tid x y -> runStandard tid (Logic.planMove x y)
    PlanRankMove tid rank cardId -> runStandard tid (Logic.planRankMove rank cardId)
    SetMapMode mode -> do
      let logPayload = LogInfo ("Map mode switched to " <> pack (show mode))
      logEntry <- mkLogEntry SenderSystem logPayload
      let finalGame =
            game
              & (#mapMode ?~ mode)
              & #history %~ (++ [logEntry])
      return (finalGame, Right [], [], [logEntry])
    PlanAction tid actionId resourceIds mTarget ->
      runStandard
        tid
        ( Logic.planAction
            actionId
            resourceIds
            mTarget
        )
    PlanTableAction tid tcId actIdx resourceIds mTarget ->
      runStandard
        tid
        ( Logic.planTableAction
            tcId
            actIdx
            resourceIds
            mTarget
        )
    PlanNarrative tid cardIds color mTarget ->
      runStandard
        tid
        ( Logic.planNarrative
            cardIds
            color
            mTarget
        )
    CancelPlan tid -> runStandard tid Logic.cancelPlan
    Reshuffle tid -> runStandard tid Logic.reshuffleDeck
    AddStatus tid st dest -> runStandard tid (Logic.addStatus st dest)
    DestroyStatus tid st cid -> runStandard tid (Logic.destroyStatus st cid)
    AddConsequence tid sev maybeCid -> do
      let mChallenge = maybeCid >>= (`findChallengeById` game.history)
      (maybeEvents, newGame) <- runActorAction tid (Logic.addConsequenceForChallenge mChallenge sev) game
      case maybeEvents of
        Nothing -> return (game, Right [], [], []) -- Actor missing or no action
        Just events -> do
          let
            updatedActorState = case Map.lookup tid newGame.actors of
              Just a -> a
              Nothing -> error "Actor missing after update"

            actorEvents = map (ActorGameEvent (Just tid)) events
            stateUpdates = [StateUpdate tid updatedActorState]

            overrideCid (LogConsequence aid Nothing c) | aid == tid = LogConsequence aid maybeCid c
            overrideCid p = p

            payloads =
              map (first overrideCid) $
                concatMap (\evt -> eventToLogs (Just tid) evt newGame) events

          newLogs <- mapM (\(p, aid) -> mkLogEntry (resolveSender aid game) p) payloads

          let hostiles = filter (\a -> a.actorType /= "PC") (Map.elems newGame.actors)
          if newGame.playMode == ModeCrisis && not (null hostiles) && all Logic.isDefeated hostiles
            then do
              (expGame, expUpdates, expEvents) <- transitionToExploration newGame
              logDefeated <- mkLogEntry SenderSystem (LogInfo "Hostiles defeated. Resuming exploration mode.")
              let allUpdates = stateUpdates ++ expUpdates
                  allEvents = actorEvents ++ expEvents
                  finalGame = expGame & #history %~ (++ (newLogs ++ [logDefeated]))
              return (finalGame, Right allUpdates, allEvents, newLogs ++ [logDefeated])
            else do
              let finalGame = newGame & #history %~ (++ newLogs)
              return (finalGame, Right stateUpdates, actorEvents, newLogs)
    DestroyConsequence tid cid -> runStandard tid (Logic.destroyConsequence cid)
    ReturnToDeck tid cids -> runStandard tid (Logic.returnCardsToDeck cids)
    Pass tid -> runStandard tid Logic.passAction
    DiscardCards tid cids -> runStandard tid (Logic.expendCards cids)
    PlanExplorationIntent tid intent -> runStandard tid (Logic.planExploration intent)
    SetVigilanceDial tid dial ->
      if not game.useVigilance
        then return (game, Left "Vigilance module is not enabled", [], [])
        else runStandard tid (Logic.setVigilanceDial dial)
    SelectReadiedCard tid cid ->
      if not game.useVigilance
        then return (game, Left "Vigilance module is not enabled", [], [])
        else runStandard tid (void $ Logic.searchDeckForReadiedCard cid)
    CommitVigilance tid ->
      if not game.useVigilance
        then return (game, Left "Vigilance module is not enabled", [], [])
        else runStandard tid Logic.commitVigilancePool
    FormHandDraw tid cid ->
      if game.playMode /= ModeAdventuring
        then return (game, Left "Form Your Hand is only available in Adventuring Time", [], [])
        else
          if game.useVigilance
            then return (game, Left "Form Your Hand is disabled when Vigilance module is enabled", [], [])
            else case findChallengeById cid game.history of
              Just challenge -> runStandard tid (Logic.formHandDraw challenge)
              Nothing -> return (game, Left "Challenge not found", [], [])
    StopFormingHand tid cid ->
      if game.playMode /= ModeAdventuring
        then return (game, Left "Form Your Hand is only available in Adventuring Time", [], [])
        else
          if game.useVigilance
            then return (game, Left "Form Your Hand is disabled when Vigilance module is enabled", [], [])
            else case findChallengeById cid game.history of
              Just challenge -> runStandard tid (Logic.stopFormingHand challenge)
              Nothing -> return (game, Left "Challenge not found", [], [])
    BailOutChallenge tid cid ->
      if game.playMode /= ModeAdventuring
        then return (game, Left "Bail Out is only available in Adventuring Time", [], [])
        else case findChallengeById cid game.history of
          Just challenge -> do
            (maybeEvents, newGame) <- runActorAction tid (Logic.bailOutChallenge challenge) game
            case maybeEvents of
              Nothing -> return (game, Right [], [], [])
              Just events -> do
                let updatedActorState = case Map.lookup tid newGame.actors of
                      Just a -> a
                      Nothing -> error "Actor missing after update"
                    actorEvents = map (ActorGameEvent (Just tid)) events
                    stateUpdates = [StateUpdate tid updatedActorState]
                    payloads = concatMap (\evt -> eventToLogs (Just tid) evt newGame) events
                newLogs <- mapM (\(p, aid) -> mkLogEntry (resolveSender aid game) p) payloads
                let anyStillDefending =
                      any
                        (\a -> Map.member cid a.coreState.defending)
                        (Map.elems newGame.actors)
                    finalWorldState = case newGame.worldState of
                      Just ws
                        | not anyStillDefending
                        , Just tp <- ws.activeTeamworkChallenge
                        , tp.activeChallenge.id == cid ->
                            Just (ws & #activeTeamworkChallenge .~ Nothing)
                      other -> other
                    finalGame = (newGame & #worldState .~ finalWorldState) & #history %~ (++ newLogs)
                return (finalGame, Right stateUpdates, actorEvents, newLogs)
          Nothing -> return (game, Left "Challenge not found", [], [])
    InitiateTask tid cardId taskIdx ->
      if game.playMode /= ModeAdventuring
        then return (game, Left "Tasks can only be initiated in Adventuring Time", [], [])
        else case Map.lookup tid game.actors of
          Nothing -> return (game, Left "Actor not found", [], [])
          Just actor -> case LogicExpl.findAvailableTask cardId taskIdx actor of
            Nothing -> return (game, Left "Task not found on actor's cards", [], [])
            Just avail -> do
              -- Advance expedition time if Task specifies a Duration and WorldState is present
              (gameAfterTime, timeLogs) <- case (avail.taskDef.time, game.worldState) of
                (Just dur, Just ws) -> do
                  (ws', explEvs) <- LogicExpl.advanceTimeWithOptions game.useVigilance dur [] Nothing ws
                  let logPayloads = map explorationEventToLog explEvs
                  tLogs <- mapM (mkLogEntry SenderSystem) logPayloads
                  pure (game & #worldState ?~ ws', tLogs)
                _ -> pure (game, [])

              case avail.taskDef.check of
                Just _ -> do
                  mChal <- LogicExpl.mkChallengeFromTask avail
                  case mChal of
                    Nothing -> return (gameAfterTime, Left "Failed to construct Task challenge", [], timeLogs)
                    Just chal -> do
                      let label = getRawText avail.taskDef.name <> " (" <> avail.sourceCardName <> ")"
                          updatedActor = actor & #coreState . #revealed ?~ REChallenge chal
                          gWithActor =
                            gameAfterTime
                              & #actors . at tid ?~ updatedActor
                              & #phase .~ Resolution
                          sender = resolveSender (Just tid) gWithActor
                      chalLog <- mkLogEntry sender (LogChallenge chal PPass)
                      infoLog <- mkLogEntry sender (LogInfo $ actor.name <> " initiated Task: " <> label)
                      let allLogs = timeLogs ++ [infoLog, chalLog]
                          finalGame = gWithActor & #history %~ (++ allLogs)
                          ev = ActorGameEvent (Just tid) (TaskInitiated label (Just chal))
                      return (finalGame, Right [StateUpdate tid updatedActor], [ev], allLogs)
                Nothing -> do
                  (maybeEvents, gAfterTask) <- runActorAction tid (LogicExpl.executeSimpleTask avail) gameAfterTime
                  let events = fromMaybe [] maybeEvents
                      updatedActor = fromMaybe actor (Map.lookup tid gAfterTask.actors)
                      actorEvents = map (ActorGameEvent (Just tid)) events
                      payloads = concatMap (\evt -> eventToLogs (Just tid) evt gAfterTask) events
                  taskLogs <- mapM (\(p, aid) -> mkLogEntry (resolveSender aid gAfterTask) p) payloads
                  let allLogs = timeLogs ++ taskLogs
                      finalGame = gAfterTask & #history %~ (++ allLogs)
                  return (finalGame, Right [StateUpdate tid updatedActor], actorEvents, allLogs)
    AdvanceTimeManual dur -> do
      case game.worldState of
        Nothing -> return (game, Right [], [], [])
        Just ws -> do
          (ws', explEvs) <- LogicExpl.advanceTimeWithOptions game.useVigilance dur [] Nothing ws
          let newGame = game & #worldState ?~ ws'
              logPayloads = map explorationEventToLog explEvs
          logMain <-
            mkLogEntry
              SenderGM
              (LogInfo $ "Advanced time by " <> pack (show dur) <> " (" <> formatExpeditionTime ws'.time <> ")")
          subLogs <- mapM (mkLogEntry SenderSystem) logPayloads
          let allLogs = logMain : subLogs
              gameWithLogs = newGame & #history %~ (++ allLogs)
          case ws'.focus of
            AtLocation locId -> do
              let scenarioEncounters = fromMaybe [] (Map.lookup locId ws'.locationEncounters)
                  spawnedAtLoc = maybe [] (.spawnedActors) (Map.lookup locId ws'.locationStates)
              if (not (null scenarioEncounters) || not (null spawnedAtLoc))
                && gameWithLogs.playMode == ModeAdventuring
                then do
                  (crisisGame, cUpdates, cEvents) <- transitionToCrisis gameWithLogs
                  logCrisis <- mkLogEntry SenderSystem (LogInfo "Encounter triggered! Transitioning to Crisis mode.")
                  return (crisisGame & #history %~ (++ [logCrisis]), Right cUpdates, cEvents, allLogs ++ [logCrisis])
                else
                  return (gameWithLogs, Right [], [], allLogs)
            _ -> return (gameWithLogs, Right [], [], allLogs)
    DrawClockManual cid -> do
      case game.worldState of
        Nothing -> return (game, Right [], [], [])
        Just ws -> do
          (ws1, mCard, drawEvs) <- LogicExpl.drawClockCard cid ws
          case mCard of
            Nothing -> do
              logEmpty <-
                mkLogEntry SenderGM (LogInfo $ "Clock deck " <> cid.unClockDeckId <> " has no cards to draw.")
              return (game & #history %~ (++ [logEmpty]), Right [], [], [logEmpty])
            Just card -> do
              let (ws2, effEvs) = LogicExpl.applyClockEventEffects card ws1
                  newGame = game & #worldState ?~ ws2
                  allEvs = drawEvs ++ effEvs
                  logPayloads = map explorationEventToLog allEvs
              logDrawn <-
                mkLogEntry
                  SenderGM
                  (LogInfo $ "Drew clock card: " <> getRawText card.name <> " — " <> toText card.narrative.summary)
              subLogs <- mapM (mkLogEntry SenderSystem) logPayloads
              let allLogs = logDrawn : subLogs
                  gameWithLogs = newGame & #history %~ (++ allLogs)
              case ws2.focus of
                AtLocation locId -> do
                  let scenarioEncounters = fromMaybe [] (Map.lookup locId ws2.locationEncounters)
                      spawnedAtLoc = maybe [] (.spawnedActors) (Map.lookup locId ws2.locationStates)
                  if (not (null scenarioEncounters) || not (null spawnedAtLoc))
                    && gameWithLogs.playMode == ModeAdventuring
                    then do
                      (crisisGame, cUpdates, cEvents) <- transitionToCrisis gameWithLogs
                      logCrisis <- mkLogEntry SenderSystem (LogInfo "Encounter triggered! Transitioning to Crisis mode.")
                      return (crisisGame & #history %~ (++ [logCrisis]), Right cUpdates, cEvents, allLogs ++ [logCrisis])
                    else
                      return (gameWithLogs, Right [], [], allLogs)
                _ -> return (gameWithLogs, Right [], [], allLogs)
    TransitionMode mode mOpts -> do
      case mode of
        ModeCrisis -> do
          let opts = fromMaybe defaultCrisisTransitionOptions mOpts
          (newGame, updates, events) <- transitionToCrisisWithOptions opts game
          logEntry <- mkLogEntry SenderSystem (LogInfo "Play mode switched to Crisis Time")
          let finalGame = newGame & #history %~ (++ [logEntry])
          return (finalGame, Right updates, events, [logEntry])
        ModeAdventuring -> do
          (newGame, updates, events) <- transitionToExploration game
          logEntry <- mkLogEntry SenderSystem (LogInfo "Play mode switched to Adventuring Time")
          let finalGame = newGame & #history %~ (++ [logEntry])
          return (finalGame, Right updates, events, [logEntry])
  where
    runStandard
      :: ActorId
      -> GameM StdGen ()
      -> State StdGen (GameState, Either Text [StateUpdate], [ActorGameEvent], [LogEntry])
    runStandard targetId action = do
      (maybeEvents, newGame) <- runActorAction targetId action game
      case maybeEvents of
        Nothing -> return (game, Right [], [], []) -- Actor missing or no action
        Just events -> do
          let
            updatedActorState = case Map.lookup targetId newGame.actors of
              Just a -> a
              Nothing -> error "Actor missing after update"

            actorEvents = map (ActorGameEvent (Just targetId)) events
            stateUpdates = [StateUpdate targetId updatedActorState]

            payloads = concatMap (\evt -> eventToLogs (Just targetId) evt newGame) events

          newLogs <- mapM (\(p, aid) -> mkLogEntry (resolveSender aid game) p) payloads

          let hostiles = filter (\a -> a.actorType /= "PC") (Map.elems newGame.actors)
          if newGame.playMode == ModeCrisis && not (null hostiles) && all Logic.isDefeated hostiles
            then do
              (expGame, expUpdates, expEvents) <- transitionToExploration newGame
              logDefeated <- mkLogEntry SenderSystem (LogInfo "Hostiles defeated. Resuming exploration mode.")
              let allUpdates = stateUpdates ++ expUpdates
                  allEvents = actorEvents ++ expEvents
                  finalGame = expGame & #history %~ (++ (newLogs ++ [logDefeated]))
              return (finalGame, Right allUpdates, allEvents, newLogs ++ [logDefeated])
            else do
              let finalGame = newGame & #history %~ (++ newLogs)
              return (finalGame, Right stateUpdates, actorEvents, newLogs)

findChallengeById :: ChallengeId -> [LogEntry] -> Maybe ActiveChallenge
findChallengeById _ [] = Nothing
findChallengeById cid (logEntry : rest) = case logEntry.payload of
  LogChallenge activeChallenge _
    | activeChallenge.id == cid -> Just activeChallenge
  _ -> findChallengeById cid rest

resolveSender :: Maybe ActorId -> GameState -> LogSender
resolveSender Nothing _ = SenderGM -- Default to GM
resolveSender (Just aid) game =
  case Map.lookup aid game.actors of
    Just actor -> SenderActor aid actor.name
    Nothing -> SenderActor aid "Unknown"
