{-# LANGUAGE DeriveAnyClass #-}

module Api.Types
  ( -- * Game State Types
    Phase (..)
  , PlayMode (..)
  , CrisisTransitionOptions (..)
  , defaultCrisisTransitionOptions
  , StateUpdate (..)
  , ActorGameEvent (..)
  , ClientRole (..)

    -- * Logging
  , LogId (..)
  , LogEntry (..)
  , LogPayload (..)
  , LogSender (..)

    -- * Misc
  ) where

import Data.Aeson (FromJSON (..), FromJSONKey, ToJSONKey, Value (..), genericParseJSON)
import Data.Aeson.TH (deriveJSON, deriveToJSON)
import Data.Text (Text)
import Data.UUID.Types (UUID)
import GHC.Generics (Generic)
import System.Random.Stateful (Uniform (..), uniformM)

import Core.Card (CardInstance, ConsequenceCard, CoreCard)
import Core.Json (cardpgJsonDef)
import Core.Primitives (ActorId, ChallengeId)
import Core.State
  ( ActiveChallenge
  , ActorState
  , ChallengeResolutionDetails
  , GameEvent
  , PlannedAction
  )

-- | The authoritative state for a game session
data Phase = Planning | Divert | Resolution | Cleanup
  deriving (Show, Eq, Generic)

$(deriveJSON cardpgJsonDef ''Phase)

-- | Options when transitioning into Crisis Time (Surprise & Helpless/Asleep states)
data CrisisTransitionOptions = CrisisTransitionOptions
  { surprisedActors :: [ActorId]
  , helplessActors :: [ActorId]
  }
  deriving stock (Show, Eq, Ord, Generic)

$(deriveJSON cardpgJsonDef ''CrisisTransitionOptions)

defaultCrisisTransitionOptions :: CrisisTransitionOptions
defaultCrisisTransitionOptions = CrisisTransitionOptions [] []

-- | The overarching mode of play: adventuring time or tactical crisis rounds
data PlayMode = ModeAdventuring | ModeCrisis
  deriving stock (Show, Eq, Ord, Generic, Enum, Bounded)

$(deriveToJSON cardpgJsonDef ''PlayMode)

instance FromJSON PlayMode where
  parseJSON (String "ModeExploration") = pure ModeAdventuring
  parseJSON v = genericParseJSON cardpgJsonDef v

newtype LogId = LogId UUID
  deriving (Show, Eq, Ord, Generic)
  deriving newtype (FromJSONKey, ToJSONKey)

$(deriveJSON cardpgJsonDef ''LogId)

instance Uniform LogId where
  uniformM g = LogId <$> uniformM g

data LogPayload
  = LogInfo {content :: Text}
  | LogChat {content :: Text}
  | LogChallenge
      { challenge :: ActiveChallenge
      , plannedAction :: PlannedAction
      }
  | LogDefense
      { actorId :: ActorId
      , defenseChallengeId :: ChallengeId
      , details :: Maybe ChallengeResolutionDetails
      , cards :: Maybe [CardInstance CoreCard] -- Summary
      , ended :: Bool
      }
  | LogConsequence
      { actorId :: ActorId
      , challengeId :: Maybe ChallengeId
      , consequence :: CardInstance ConsequenceCard
      }
  | LogCardDrawn
      { actorId :: ActorId
      , card :: CardInstance CoreCard
      }
  | LogError {content :: Text}
  deriving (Show, Eq, Generic)

$(deriveJSON cardpgJsonDef ''LogPayload)

data LogSender
  = SenderSystem
  | SenderGame
  | SenderGM
  | SenderEnvironment
  | SenderActor ActorId Text
  deriving (Show, Eq, Generic)

$(deriveJSON cardpgJsonDef ''LogSender)

data LogEntry = LogEntry
  { id :: LogId
  , sender :: LogSender
  , payload :: LogPayload
  }
  deriving (Show, Eq, Generic)

$(deriveJSON cardpgJsonDef ''LogEntry)

data ActorGameEvent = ActorGameEvent
  { actorId :: Maybe ActorId
  , event :: GameEvent
  }
  deriving (Show, Eq, Generic)

$(deriveJSON cardpgJsonDef ''ActorGameEvent)

-- | Updates to the authoritative state
data StateUpdate = StateUpdate
  { actorId :: ActorId
  , state :: ActorState
  }
  deriving (Show, Eq, Generic)

$(deriveJSON cardpgJsonDef ''StateUpdate)

data ClientRole
  = RoleUnassigned
  | RoleGM
  | RolePlayer ActorId
  deriving (Show, Eq, Ord, Generic)

$(deriveJSON cardpgJsonDef ''ClientRole)
