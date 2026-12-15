module Api.Reflex where

import Data.Aeson (FromJSON, ToJSON)
import Data.Map (Map)
import Data.Text (Text)
import Data.UUID.Types (UUID)
import GHC.Generics (Generic)
import Reflex.Dom.GadtApi.WebSocket (TaggedResponse)

import Api.Types (ClientRole, LogEntry, Phase, PlayMode)
import Core.Primitives (ActorId)
import Core.State (ActorState, MapMode, WorldState)

data GameView = GameView
  { actors :: Map ActorId ActorState
  , phase :: Phase
  , mapMode :: Maybe MapMode
  , canUndoPhase :: Bool
  , playMode :: PlayMode
  , worldState :: Maybe WorldState
  , useVigilance :: Bool
  }
  deriving (Show, Eq, Generic)

instance FromJSON GameView
instance ToJSON GameView

data LogUpdate
  = LogsReset [LogEntry]
  | LogsAppend [LogEntry]
  deriving (Show, Eq, Generic)

instance FromJSON LogUpdate
instance ToJSON LogUpdate

data ServerPush
  = PushGame GameView
  | PushLogs LogUpdate
  | PushPresence (Map UUID ClientRole)
  | PushError ErrorMessage
  deriving (Show, Eq, Generic)

data ErrorType = ErrorValidation | ErrorSystem | ErrorCustom
  deriving (Show, Eq, Generic, Enum)

instance FromJSON ErrorType
instance ToJSON ErrorType

data ErrorMessage = ErrorMessage
  { content :: Text
  , errorType :: ErrorType
  }
  deriving (Show, Eq, Generic)

instance FromJSON ErrorMessage
instance ToJSON ErrorMessage

instance FromJSON ServerPush
instance ToJSON ServerPush

data ServerMessage
  = ServerMsgPush ServerPush
  | ServerMsgResponse TaggedResponse
  deriving (Generic)

instance FromJSON ServerMessage
instance ToJSON ServerMessage

instance Show ServerMessage where
  show (ServerMsgPush p) = "ServerMsgPush " <> show p
  show (ServerMsgResponse _) = "ServerMsgResponse <tagged>"

instance Eq ServerMessage where
  (ServerMsgPush a) == (ServerMsgPush b) = a == b
  (ServerMsgResponse _) == (ServerMsgResponse _) = False
  _ == _ = False
