module Frontend.Game.Defense
  ( DefenseTarget (..)
  , DefenseAction (..)
  , challengeResolutionPreview
  ) where

import Data.Text (Text)

import Core.Card (CardInstance, CoreCard)
import Core.Logic.Combat (computeChallengeResolutionDetails)
import Core.Primitives (CardInstanceId, ChallengeId)
import Core.State
  ( ActiveChallenge
  , ActorState
  , ChallengeResolutionDetails
  )

-- | The challenge that is being actively defended against, bundled with
-- the attacker's card stack for display purposes.
data DefenseTarget = DefenseTarget
  { challenge :: ActiveChallenge
  -- ^ The incoming challenge to defend against
  , attackStack :: [CardInstance CoreCard]
  -- ^ Cards from the attacker's planned action (for display only)
  , attackerName :: Text
  -- ^ Display name of the attacking actor
  }
  deriving stock (Show, Eq)

-- | Events emitted by the defense widget.
data DefenseAction
  = -- | Commit any staged hand cards/stack and flip the top card of the deck
    FlipCard
  | -- | Commit staged hand cards/stack without flipping (when hand defense already meets strength)
    CommitStagedHand
  | -- | Remove a card from the staged "From Hand" defense area
    UnstageCard CardInstanceId
  | -- | Promote a staged hand card to be a Defend/Approach stack action
    PromoteCardToStack CardInstanceId
  | -- | Demote the staged Defend/Approach stack back to direct Color hand cards
    DemoteStack
  | -- | Clear all staged cards from the "From Hand" defense area
    ClearStagedHand
  | -- | Accept consequences; optional severity override and challenge id
    TakeConsequence (Maybe Int) (Maybe ChallengeId)
  | -- | Finalize and end the active defense
    EndDefense
  | -- | Close the panel UI without ending the defense
    ClosePanel
  | -- | Commit vigilance pool into hand during exploration (when Vigilance module is enabled)
    CommitVigilanceAction
  | -- | Draw 1 card (up to 4) during Adventuring Time "Form Your Hand"
    FormHandDrawAction
  | -- | Stop drawing during Adventuring Time "Form Your Hand"
    StopFormingHandAction
  | -- | Bail out of the active Adventuring Time challenge
    BailOutAction ChallengeId
  | -- | Lock hand/diverted defense allocation across all incoming threats to begin deck flips
    LockAllocationAction
  | -- | Switch active threat tab in multi-threat defense resolution
    SelectThreatTarget DefenseTarget
  deriving stock (Show, Eq)

-- | Compute live challenge resolution preview from the actor's current state.
challengeResolutionPreview
  :: Maybe ActiveChallenge
  -> ActorState
  -> ChallengeResolutionDetails
challengeResolutionPreview = computeChallengeResolutionDetails
