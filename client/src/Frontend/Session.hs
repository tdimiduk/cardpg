{-# LANGUAGE LambdaCase #-}
{-# LANGUAGE MonoLocalBinds #-}
{-# LANGUAGE OverloadedRecordDot #-}

module Frontend.Session
  ( SessionState (..)
  , ServerStreams (..)
  , connectWebSocket
  , makeGameState
  ) where

import Control.Monad.Fix (MonadFix)
import Control.Monad.IO.Class (liftIO)
import Data.Aeson (ToJSON, eitherDecode, encode)
import Data.ByteString.Lazy qualified as BL
import Data.Map qualified as Map
import Data.Maybe (fromMaybe)
import Data.Text (Text)
import Data.Text.Encoding (decodeUtf8)
import Data.UUID.Types (UUID)
import Reflex.Dom.Core hiding (button)
import Reflex.Dom.GadtApi.WebSocket (TaggedResponse)

import Api.Reflex (ErrorMessage, GameView (..), LogUpdate (..), ServerMessage (..), ServerPush (..))
import Api.Types (ClientRole, LogEntry, Phase (..), PlayMode (..))
import Core.State (MapMode (..))
import Frontend.Game.Class (GameState (..))

-- | Client-tab session and presence state, separate from server-authoritative 'GameState'.
data SessionState t = SessionState
  { role :: Dynamic t (Maybe ClientRole)
  , activeClients :: Dynamic t (Map.Map UUID ClientRole)
  }

-- | Logical server-push event streams demultiplexed from the single WebSocket connection.
data ServerStreams t = ServerStreams
  { gameUpdates :: Event t GameView
  , logUpdates :: Event t LogUpdate
  , presenceUpdates :: Event t (Map.Map UUID ClientRole)
  , serverErrors :: Event t ErrorMessage
  }

-- | Establishes the WebSocket connection, encodes outgoing requests, and decodes
-- incoming messages into demultiplexed server-push streams and tagged responses.
connectWebSocket
  :: (MonadWidget t m, ToJSON req)
  => Text
  -> Event t [req]
  -> m (Event t (), ServerStreams t, Event t TaggedResponse)
connectWebSocket wsUrl sendEvt = do
  let reqsEncoded = fmap (map (decodeUtf8 . BL.toStrict . encode)) sendEvt
      wsConfig = def{_webSocketConfig_send = reqsEncoded}
  ws <- webSocket wsUrl wsConfig
  let rawMsg = _webSocket_recv ws
      decodeResult = eitherDecode . BL.fromStrict <$> rawMsg
      serverMsg = fmapMaybe (either (const Nothing) Just) decodeResult
      decodeErrors = fmapMaybe (either Just (const Nothing)) decodeResult
      pushEvt = fmapMaybe extractPush serverMsg
      taggedResps = fmapMaybe extractResponse serverMsg

  performEvent_ $ ffor decodeErrors $ \err ->
    liftIO $ putStrLn $ "WS Decode Error: " <> err

  pure (_webSocket_open ws, demuxServerPush pushEvt, taggedResps)

extractPush :: ServerMessage -> Maybe ServerPush
extractPush = \case
  ServerMsgPush p -> Just p
  ServerMsgResponse _ -> Nothing

extractResponse :: ServerMessage -> Maybe TaggedResponse
extractResponse = \case
  ServerMsgPush _ -> Nothing
  ServerMsgResponse r -> Just r

demuxServerPush :: (Reflex t) => Event t ServerPush -> ServerStreams t
demuxServerPush pushEvt =
  ServerStreams
    { gameUpdates =
        fmapMaybe
          (\case PushGame g -> Just g; PushLogs{} -> Nothing; PushPresence{} -> Nothing; PushError{} -> Nothing)
          pushEvt
    , logUpdates =
        fmapMaybe
          (\case PushLogs l -> Just l; PushGame{} -> Nothing; PushPresence{} -> Nothing; PushError{} -> Nothing)
          pushEvt
    , presenceUpdates =
        fmapMaybe
          (\case PushPresence p -> Just p; PushGame{} -> Nothing; PushLogs{} -> Nothing; PushError{} -> Nothing)
          pushEvt
    , serverErrors =
        fmapMaybe
          (\case PushError e -> Just e; PushGame{} -> Nothing; PushLogs{} -> Nothing; PushPresence{} -> Nothing)
          pushEvt
    }

-- | Constructs the authoritative 'GameState' by folding incoming game snapshot and log update events.
makeGameState
  :: (Reflex t, MonadHold t m, MonadFix m)
  => Event t GameView
  -> Event t LogUpdate
  -> m (GameState t)
makeGameState gameEvt logEvt = do
  actorsMapDyn <- holdDyn Map.empty (fmap (.actors) gameEvt)
  canUndoPhaseDyn <- holdUniqDyn =<< holdDyn False (fmap (.canUndoPhase) gameEvt)
  logsDyn <- foldDyn applyLogUpdate [] logEvt
  phaseDyn <- holdUniqDyn =<< holdDyn Planning (fmap (.phase) gameEvt)
  mapModeDyn <-
    holdUniqDyn =<< holdDyn MapModeGrid (fmap (fromMaybe MapModeGrid . (.mapMode)) gameEvt)
  playModeDyn <- holdUniqDyn =<< holdDyn ModeCrisis (fmap (.playMode) gameEvt)
  worldStateDyn <- holdDyn Nothing (fmap (.worldState) gameEvt)
  useVigilanceDyn <- holdUniqDyn =<< holdDyn False (fmap (.useVigilance) gameEvt)
  pure $
    GameState
      actorsMapDyn
      logsDyn
      phaseDyn
      mapModeDyn
      canUndoPhaseDyn
      playModeDyn
      worldStateDyn
      useVigilanceDyn

applyLogUpdate :: LogUpdate -> [LogEntry] -> [LogEntry]
applyLogUpdate = \case
  LogsReset history -> const history
  LogsAppend newLogs -> (++ newLogs)
