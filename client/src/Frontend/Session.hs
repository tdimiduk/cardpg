{-# LANGUAGE LambdaCase #-}
{-# LANGUAGE MonoLocalBinds #-}
{-# LANGUAGE OverloadedRecordDot #-}

module Frontend.Session
  ( SessionState (..)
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

import Api.Reflex (GameView (..), ServerPush (..), WsMessage (..))
import Api.Types (ClientRole, LogEntry, Phase (..), PlayMode (..))
import Core.State (MapMode (..))
import Frontend.Game.Class (GameState (..))

-- | Client-tab session and presence state, separate from server-authoritative 'GameState'.
data SessionState t = SessionState
  { role :: Dynamic t (Maybe ClientRole)
  , activeClients :: Dynamic t (Map.Map UUID ClientRole)
  }

-- | Establishes the WebSocket connection, encodes outgoing requests, and decodes
-- incoming messages into Push/Response events.
connectWebSocket
  :: (MonadWidget t m, ToJSON req)
  => Text
  -> Event t [req]
  -> m (Event t (), Event t ServerPush, Event t TaggedResponse)
connectWebSocket wsUrl sendEvt = do
  let reqsEncoded = fmap (map (decodeUtf8 . BL.toStrict . encode)) sendEvt
      wsConfig = def{_webSocketConfig_send = reqsEncoded}
  ws <- webSocket wsUrl wsConfig
  let rawMsg = _webSocket_recv ws
      decodeResult = eitherDecode . BL.fromStrict <$> rawMsg
      wsMsg = fmapMaybe (either (const Nothing) Just) decodeResult
      decodeErrors = fmapMaybe (either Just (const Nothing)) decodeResult
      pushEvt = fmapMaybe extractPush wsMsg
      taggedResps = fmapMaybe extractResponse wsMsg

  performEvent_ $ ffor decodeErrors $ \err ->
    liftIO $ putStrLn $ "WS Decode Error: " <> err

  pure (_webSocket_open ws, pushEvt, taggedResps)

extractPush :: WsMessage -> Maybe ServerPush
extractPush = \case
  WsMsgPush p -> Just p
  WsMsgResponse _ -> Nothing

extractResponse :: WsMessage -> Maybe TaggedResponse
extractResponse = \case
  WsMsgPush _ -> Nothing
  WsMsgResponse r -> Just r

-- | Constructs the authoritative 'GameState' and active-clients presence map by folding incoming server push events.
makeGameState
  :: (Reflex t, MonadHold t m, MonadFix m)
  => Event t ServerPush
  -> m (GameState t, Dynamic t (Map.Map UUID ClientRole))
makeGameState pushEvt = do
  let gameEvt = fmapMaybe extractGameView pushEvt
  actorsMapDyn <- holdDyn Map.empty (fmap (.actors) gameEvt)
  canUndoPhaseDyn <- holdDyn False (fmap (.canUndoPhase) gameEvt)
  logsDyn <- foldDyn ($) [] (fmapMaybe extractLogUpdate pushEvt)
  phaseDyn <- holdDyn Planning (fmapMaybe extractPhaseUpdate pushEvt)
  mapModeDyn <- holdDyn MapModeGrid (fmap (fromMaybe MapModeGrid . (.mapMode)) gameEvt)
  activeClientsDyn <- holdDyn Map.empty (fmap (.activeClients) gameEvt)
  playModeDyn <- holdDyn ModeCrisis (fmap (.playMode) gameEvt)
  worldStateDyn <- holdDyn Nothing (fmap (.worldState) gameEvt)
  useVigilanceDyn <- holdDyn False (fmap (.useVigilance) gameEvt)
  let gameState =
        GameState
          actorsMapDyn
          logsDyn
          phaseDyn
          mapModeDyn
          canUndoPhaseDyn
          playModeDyn
          worldStateDyn
          useVigilanceDyn
  pure (gameState, activeClientsDyn)

extractGameView :: ServerPush -> Maybe GameView
extractGameView = \case
  PushWelcome{game = g} -> Just g
  PushUpdate{game = g} -> Just g
  PushNewLogs{} -> Nothing
  PushResetLogs{} -> Nothing
  PushError{} -> Nothing

extractLogUpdate :: ServerPush -> Maybe ([LogEntry] -> [LogEntry])
extractLogUpdate = \case
  PushWelcome{history = h} -> Just (const h)
  PushResetLogs{history = h} -> Just (const h)
  PushNewLogs{logs = l} -> Just (++ l)
  PushUpdate{} -> Nothing
  PushError{} -> Nothing

extractPhaseUpdate :: ServerPush -> Maybe Phase
extractPhaseUpdate = \case
  PushWelcome{phase = p} -> Just p
  PushUpdate{newPhase = mPhase} -> mPhase
  PushNewLogs{} -> Nothing
  PushResetLogs{} -> Nothing
  PushError{} -> Nothing
