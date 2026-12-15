{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE ScopedTypeVariables #-}

module Server.ReflexConnection where

import Control.Concurrent (MVar, modifyMVar, modifyMVar_, readMVar)
import Control.Exception (SomeException, finally, try)
import Control.Lens hiding (view)
import Control.Monad (forM_, forever, unless, when)
import Control.Monad.State (runState)
import Data.Aeson (Result (..), decode, encode, fromJSON)
import Data.Generics.Labels ()
import Data.Map qualified as Map
import Data.Text (Text)
import Data.Text qualified as T
import Data.Text.IO qualified as T
import Data.UUID (UUID)
import Data.UUID.V4 qualified as UUID
import Network.WebSockets
  ( Connection
  , ConnectionException
  , ServerApp
  , acceptRequest
  , receiveData
  , sendTextData
  , withPingThread
  )
import System.Random.Stateful (uniform)

import Data.ByteString.Lazy.Char8 qualified as BSL
import Reflex.Dom.GadtApi.WebSocket (TaggedRequest (..), TaggedResponse, mkTaggedResponse)

import System.FilePath (takeBaseName)

import Server.Config (Config (..))
import Server.DB (deleteLatestSnapshot, saveCustomCard, saveGame, saveGameEvents, saveSnapshot)
import Server.Dispatch (processCommand)
import Server.Types
  ( Client (..)
  , GameState (..)
  , ServerState (..)
  , appendHistoryEntry
  )

import Api.Reflex
  ( ErrorMessage (..)
  , ErrorType (..)
  , GameView (..)
  , LogUpdate (..)
  , ServerMessage (..)
  , ServerPush (..)
  )
import Api.Request qualified as Req
import Api.Types
  ( ClientRole (..)
  , LogEntry (..)
  , LogPayload (..)
  , LogSender (..)
  , Phase (..)
  , StateUpdate (..)
  )
import Core.Primitives (ActorId)
import Core.State
  ( ActorState (..)
  , CoreCardState (..)
  , DivertDecision (..)
  , PlannedAction (..)
  , plannedActionCards
  )

application :: MVar ServerState -> ServerApp
application state pending = do
  conn <- acceptRequest pending
  clientId <- UUID.nextRandom
  let client = Client clientId Nothing (Just conn)

  modifyMVar_ state $ \s ->
    pure s{clients = Map.insert clientId client s.clients}

  -- Send initial game snapshot and log history to the new client
  sInit <- readMVar state
  pushToConn conn (PushGame (makeGameViewFor client.role sInit))
  pushToConn conn (PushLogs (LogsReset sInit.gameState.history))

  T.putStrLn $ "Client connected: " <> T.pack (show clientId)

  -- Broadcast presence to all clients (including the newly connected client)
  broadcastPresence sInit

  withPingThread conn 30 (return ()) $ do
    flip finally (disconnect clientId state) $ do
      talk client conn state

disconnect :: UUID -> MVar ServerState -> IO ()
disconnect clientId state = do
  modifyMVar_ state $ \s ->
    pure s{clients = Map.delete clientId s.clients}
  T.putStrLn $ "Client disconnected: " <> T.pack (show clientId)

  -- Broadcast updated client presence
  s <- readMVar state
  broadcastPresence s

pushToConn :: Connection -> ServerPush -> IO ()
pushToConn conn msg = do
  result <- try (sendTextData conn (encode (ServerMsgPush msg))) :: IO (Either ConnectionException ())
  case result of
    Left err -> T.putStrLn $ "Send failed: " <> T.pack (show err)
    Right _ -> return ()

broadcastGameUpdate :: ServerState -> IO ()
broadcastGameUpdate s =
  forM_ (Map.elems s.clients) $ \client -> do
    let view = makeGameViewFor client.role s
    forM_ client.conn $ \conn -> pushToConn conn (PushGame view)

broadcastPresence :: ServerState -> IO ()
broadcastPresence s =
  broadcastPush (PushPresence (getClientRoleMap s.clients)) s.clients

broadcastPush :: ServerPush -> Map.Map UUID Client -> IO ()
broadcastPush msg clients = do
  let msgBytes = encode (ServerMsgPush msg)
  T.putStrLn $ "Broadcasting: " <> T.pack (take 100 $ BSL.unpack msgBytes)
  forM_ (Map.elems clients) $ \client ->
    forM_ client.conn $ \conn -> do
      result <- try (sendTextData conn msgBytes) :: IO (Either ConnectionException ())
      case result of
        Left err -> T.putStrLn $ "Send failed: " <> T.pack (show err)
        Right _ -> return ()

talk :: Client -> Connection -> MVar ServerState -> IO ()
talk client conn state = forever $ do
  msgBytes <- receiveData conn
  case decode msgBytes of
    Just taggedReq@(TaggedRequest _ _) -> do
      res <-
        try (mkTaggedResponse taggedReq $ \r -> handleGameCommand client state r)
          :: IO (Either SomeException (Either String TaggedResponse))
      case res of
        Left ex -> do
          T.putStrLn $ "CRITICAL ERROR in handleGameCommand: " <> T.pack (show ex)
          sendTextData
            conn
            (encode $ ServerMsgPush $ PushError (ErrorMessage (T.pack (show ex)) ErrorSystem))
        Right (Right resp) -> sendTextData conn (encode $ ServerMsgResponse resp)
        Right (Left err) ->
          sendTextData
            conn
            (encode $ ServerMsgPush $ PushError (ErrorMessage (T.pack err) ErrorSystem))
    Nothing ->
      sendTextData
        conn
        (encode $ ServerMsgPush $ PushError (ErrorMessage "Invalid message" ErrorValidation))

getClientRoleMap :: Map.Map UUID Client -> Map.Map UUID ClientRole
getClientRoleMap = Map.mapMaybe (.role)

-- | Redact secret planned actions and targets for actors the viewer does not own during Planning,
-- and redact simultaneous Divert choices for non-owners during Divert.
redactActorFor :: Phase -> Maybe ClientRole -> ActorId -> ActorState -> ActorState
redactActorFor phase role aid actor
  | role == Just RoleGM = actor
  | role == Just (RolePlayer aid) = actor
  | phase == Planning = case actor.coreState.planned of
      Nothing -> actor
      Just plan ->
        actor
          & #coreState . #planned ?~ PRedacted (length (plannedActionCards plan))
  | phase == Divert = case actor.coreState.divertChoice of
      Nothing -> actor
      Just _ ->
        actor
          & #coreState . #divertChoice ?~ DivertRedacted
  | otherwise = actor

makeGameViewFor :: Maybe ClientRole -> ServerState -> GameView
makeGameViewFor role s =
  let redactedActors =
        Map.mapWithKey (redactActorFor s.gameState.phase role) s.gameState.actors
   in GameView
        { actors = redactedActors
        , phase = s.gameState.phase
        , mapMode = s.gameState.mapMode
        , canUndoPhase = not (null s.checkpoints)
        , playMode = s.gameState.playMode
        , worldState = s.gameState.worldState
        , useVigilance = s.gameState.useVigilance
        }

handleSetRole :: Client -> Maybe ClientRole -> MVar ServerState -> IO (Either Text ())
handleSetRole client role state = do
  modifyMVar_ state $ \s -> do
    pure (s & #clients . at client.id . _Just . #role .~ role)
  T.putStrLn $ "Client " <> T.pack (show client.id) <> " set role to: " <> T.pack (show role)

  -- Send newly redacted game view to this client, and broadcast presence to all clients
  s <- readMVar state
  forM_ client.conn $ \conn -> pushToConn conn (PushGame (makeGameViewFor role s))
  broadcastPresence s

  pure (Right ())

checkPermission :: Maybe ClientRole -> Req.ApiRequest a -> Bool
checkPermission role cmd =
  case role of
    Just RoleGM -> True
    Nothing ->
      case cmd of
        Req.SetRole _ -> True
        _ -> False
    Just (RolePlayer actorId) ->
      case cmd of
        Req.SetRole _ -> True
        Req.SendChat maybeAid _ -> maybeAid == Just actorId
        Req.DrawCards aid -> aid == actorId
        Req.CommitHandCards aid _ _ -> aid == actorId
        Req.PlayChallengeStack aid _ _ _ -> aid == actorId
        Req.Defend aid _ -> aid == actorId
        Req.PlanMove aid _ _ -> aid == actorId
        Req.PlanRankMove aid _ _ -> aid == actorId
        Req.PlanAction aid _ _ _ -> aid == actorId
        Req.PlanTableAction aid _ _ _ _ -> aid == actorId
        Req.PlanNarrative aid _ _ _ -> aid == actorId
        Req.CancelPlan aid -> aid == actorId
        Req.SetDivertDecision aid _ -> aid == actorId
        Req.LockDefenseAllocation aid -> aid == actorId
        Req.EndDefense aid -> aid == actorId
        Req.Reshuffle aid -> aid == actorId
        Req.AddStatus aid _ _ -> aid == actorId
        Req.DestroyStatus aid _ _ -> aid == actorId
        Req.AddConsequence aid _ _ -> aid == actorId
        Req.DestroyConsequence aid _ -> aid == actorId
        Req.DiscardCards aid _ -> aid == actorId
        Req.ReturnToDeck aid _ -> aid == actorId
        Req.Pass aid -> aid == actorId
        Req.PlanExplorationIntent aid _ -> aid == actorId
        Req.SetVigilanceDial aid _ -> aid == actorId
        Req.SelectReadiedCard aid _ -> aid == actorId
        Req.CommitVigilance aid -> aid == actorId
        Req.FormHandDraw aid _ -> aid == actorId
        Req.StopFormingHand aid _ -> aid == actorId
        Req.BailOutChallenge aid _ -> aid == actorId
        Req.InitiateTask aid _ _ -> aid == actorId
        Req.SetMapMode _ -> False
        Req.StartResolution -> False
        Req.FinishDivert -> False
        Req.EndRound -> False
        Req.UndoPhase -> False
        Req.SaveCustomCard _ _ -> False
        Req.AdvanceTimeManual _ -> False
        Req.DrawClockManual _ -> False
        Req.TransitionMode _ _ -> False

handleGameCommand :: Client -> MVar ServerState -> Req.ApiRequest a -> IO a
handleGameCommand client state cmd = do
  sCurrent <- readMVar state
  let mClient = Map.lookup client.id sCurrent.clients
      clientRole = mClient >>= (.role)

  if not (checkPermission clientRole cmd)
    then do
      T.putStrLn $
        "Permission denied for client " <> T.pack (show client.id) <> " attempting GADT command."
      case cmd of
        Req.SetRole _ -> pure (Left "Permission denied")
        Req.SendChat _ _ -> pure ()
        Req.DrawCards _ -> pure (Left "Permission denied")
        Req.CommitHandCards{} -> pure (Left "Permission denied")
        Req.PlayChallengeStack{} -> pure (Left "Permission denied")
        Req.Defend _ _ -> pure (Left "Permission denied")
        Req.PlanMove{} -> pure (Left "Permission denied")
        Req.PlanRankMove{} -> pure (Left "Permission denied")
        Req.SetMapMode _ -> pure (Left "Permission denied")
        Req.PlanAction{} -> pure (Left "Permission denied")
        Req.PlanTableAction{} -> pure (Left "Permission denied")
        Req.PlanNarrative{} -> pure (Left "Permission denied")
        Req.CancelPlan _ -> pure (Left "Permission denied")
        Req.StartResolution -> pure (Left "Permission denied")
        Req.SetDivertDecision{} -> pure (Left "Permission denied")
        Req.FinishDivert -> pure (Left "Permission denied")
        Req.LockDefenseAllocation _ -> pure (Left "Permission denied")
        Req.EndDefense _ -> pure (Left "Permission denied")
        Req.Reshuffle _ -> pure (Left "Permission denied")
        Req.AddStatus{} -> pure (Left "Permission denied")
        Req.DestroyStatus{} -> pure (Left "Permission denied")
        Req.AddConsequence{} -> pure (Left "Permission denied")
        Req.DestroyConsequence _ _ -> pure (Left "Permission denied")
        Req.DiscardCards _ _ -> pure (Left "Permission denied")
        Req.ReturnToDeck _ _ -> pure (Left "Permission denied")
        Req.EndRound -> pure (Left "Permission denied")
        Req.UndoPhase -> pure (Left "Permission denied")
        Req.Pass _ -> pure (Left "Permission denied")
        Req.SaveCustomCard _ _ -> pure (Left "Permission denied")
        Req.PlanExplorationIntent{} -> pure (Left "Permission denied")
        Req.SetVigilanceDial{} -> pure (Left "Permission denied")
        Req.SelectReadiedCard{} -> pure (Left "Permission denied")
        Req.CommitVigilance{} -> pure (Left "Permission denied")
        Req.FormHandDraw{} -> pure (Left "Permission denied")
        Req.StopFormingHand{} -> pure (Left "Permission denied")
        Req.BailOutChallenge{} -> pure (Left "Permission denied")
        Req.InitiateTask{} -> pure (Left "Permission denied")
        Req.AdvanceTimeManual{} -> pure (Left "Permission denied")
        Req.DrawClockManual{} -> pure (Left "Permission denied")
        Req.TransitionMode{} -> pure (Left "Permission denied")
    else case cmd of
      Req.SetRole role -> handleSetRole client role state
      Req.SaveCustomCard cardVal file -> do
        s <- readMVar state
        let backend = s.dbPool
            author = case clientRole of
              Just RoleGM -> "GM"
              Just (RolePlayer aid) -> maybe "Player" (.name) (Map.lookup aid s.gameState.actors)
              Nothing -> "Anonymous"
        case fromJSON cardVal of
          Success card -> saveCustomCard backend card file author
          Error err -> return $ Left $ T.pack err
      Req.UndoPhase -> do
        (ret, mRestoredState) <- modifyMVar state $ \s -> do
          case s.checkpoints of
            [] -> return (s, (Left "No phase checkpoint to undo.", Nothing))
            ((restoredGame :: GameState) : remainingCheckpoints) -> do
              let backend = s.dbPool
                  gId = s.gameId
                  scenario = T.pack (takeBaseName s.config.scenarioFile)
              -- Delete latest snapshot from DB
              deleteLatestSnapshot backend gId

              -- Append undo notification log
              let (logId, newRng) = uniform s.rng
                  entry =
                    LogEntry
                      { id = logId
                      , sender = SenderGM
                      , payload = LogInfo "GM rewound phase transition."
                      }
                  finalGame = appendHistoryEntry entry restoredGame

              -- Persist restored game to DB
              saveGame backend gId scenario finalGame

              let s' = s{gameState = finalGame, checkpoints = remainingCheckpoints, rng = newRng}
              let stateUpdates = [StateUpdate aid a | (aid, a) <- Map.toList (finalGame :: GameState).actors]
              return (s', (Right stateUpdates, Just finalGame))

        case mRestoredState of
          Nothing -> pure ()
          Just (restoredGame :: GameState) -> do
            s <- readMVar state
            broadcastPush (PushLogs (LogsReset restoredGame.history)) s.clients
            broadcastGameUpdate s

        pure ret
      _ -> do
        (ret, newLog) <- modifyMVar state $ \s -> do
          let game = s.gameState
          let rng = s.rng
          let ((newGame, ret, events, newLogs), newRng) = runState (processCommand cmd game) rng

          let isPhaseTransition = game.phase /= newGame.phase
              newCheckpoints =
                if isPhaseTransition
                  then take 20 (game : s.checkpoints)
                  else s.checkpoints

          let s' = s{gameState = newGame, rng = newRng, checkpoints = newCheckpoints}

          -- Persist events and latest game state
          let backend = s.dbPool
              gId = s.gameId
              scenario = T.pack (takeBaseName s.config.scenarioFile)

          when isPhaseTransition $
            saveSnapshot backend gId game

          saveGameEvents backend gId newGame.roundNumber events newLogs
          saveGame backend gId scenario newGame

          return (s', (ret, newLogs))

        -- Broadcast per-client redacted updates
        readMVar state >>= broadcastGameUpdate

        -- Broadcast new logs
        T.putStrLn $ "Processing " <> T.pack (show (length newLog)) <> " new logs."
        unless (null newLog) $ do
          readMVar state >>= \s -> broadcastPush (PushLogs (LogsAppend newLog)) s.clients

        pure ret
