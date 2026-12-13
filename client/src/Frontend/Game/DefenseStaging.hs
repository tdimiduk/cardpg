{-# LANGUAGE OverloadedRecordDot #-}

-- | Pure staging state model for building a defense from hand (direct Color
-- cards and/or a Defend/Approach stack) before committing it to an
-- 'ActiveChallenge'.
module Frontend.Game.DefenseStaging
  ( DefenseStagingState (..)
  , DefenseStagingUpdate (..)
  , DefenseStagingPreview (..)
  , emptyDefenseStaging
  , allStagedDefenseIds
  , isDefenseStagingActive
  , applyDefenseStagingUpdate
  , sanitizeDefenseStaging
  , defenseStagingPreview
  ) where

import Data.List (find)
import Data.Maybe (isJust, mapMaybe, maybeToList)

import Core.Card (CoreCard (..), Identified (..))
import Core.Logic.Combat
  ( applicableChallengeRule
  , computeStackContribution
  , validateChallengeStack
  )
import Core.Primitives (CardInstanceId)
import Core.State
  ( ActiveChallenge (..)
  , ActiveChallengeResolution (..)
  , ActorState (..)
  , CoreCardState (..)
  )
import Core.Stats (getStat)

import Frontend.Game.Defense (DefenseTarget (..))

-- | Pure state model for staging hand cards and/or a Defend/Approach stack
-- before committing them to an ActiveChallenge.
data DefenseStagingState = DefenseStagingState
  { stagedHandCards :: [CardInstanceId]
  -- ^ Direct hand cards staged for Color value (no Cost)
  , stagedStackAction :: Maybe CardInstanceId
  -- ^ Optional Defend/Approach stack action card
  , stagedStackResources :: [CardInstanceId]
  -- ^ Cost resource cards for stagedStackAction
  }
  deriving stock (Eq, Show)

-- | Summary of staged hand defense contribution and stack validity.
data DefenseStagingPreview = DefenseStagingPreview
  { stagedStrength :: Int
  -- ^ Total strength added by staged direct hand cards and valid staged stack
  , hasStaged :: Bool
  -- ^ True if any hand card or stack action is staged
  , isStackValid :: Bool
  -- ^ True if no stack is staged, or the staged stack satisfies its Cost/rule
  }
  deriving stock (Eq, Show)

emptyDefenseStaging :: DefenseStagingState
emptyDefenseStaging =
  DefenseStagingState
    { stagedHandCards = []
    , stagedStackAction = Nothing
    , stagedStackResources = []
    }

allStagedDefenseIds :: DefenseStagingState -> [CardInstanceId]
allStagedDefenseIds st =
  st.stagedHandCards
    ++ maybeToList st.stagedStackAction
    ++ st.stagedStackResources

-- | Defense staging from hand is active whenever a DefenseTarget is open and
-- no deck cards have been flipped yet for that challenge.
isDefenseStagingActive :: Maybe DefenseTarget -> ActorState -> Bool
isDefenseStagingActive Nothing _ = False
isDefenseStagingActive (Just target) actor =
  case actor.coreState.defending of
    Just res | res.activeChallenge.id == target.challenge.id -> null res.flippedCards
    _ -> True

data DefenseStagingUpdate
  = StageDefenseCard ActiveChallenge ActorState CardInstanceId
  | UnstageDefenseCard CardInstanceId
  | PromoteDefenseStack ActiveChallenge ActorState CardInstanceId
  | DemoteDefenseStack
  | ClearDefenseStaging
  | SanitizeDefenseStaging ActorState

applyDefenseStagingUpdate
  :: DefenseStagingUpdate
  -> DefenseStagingState
  -> DefenseStagingState
applyDefenseStagingUpdate upd st = case upd of
  ClearDefenseStaging -> emptyDefenseStaging
  SanitizeDefenseStaging actor -> sanitizeDefenseStaging actor st
  UnstageDefenseCard cid -> unstageDefenseCard cid st
  DemoteDefenseStack -> demoteDefenseStack st
  PromoteDefenseStack challenge actor cid ->
    promoteToStackAction challenge actor cid st
  StageDefenseCard challenge actor cid ->
    stageDefenseCard challenge actor cid st

stageDefenseCard
  :: ActiveChallenge
  -> ActorState
  -> CardInstanceId
  -> DefenseStagingState
  -> DefenseStagingState
stageDefenseCard _challenge actor cid st
  | cid `elem` allStagedDefenseIds st = unstageDefenseCard cid st
  | otherwise =
      case st.stagedStackAction of
        Just acId ->
          let mActionCard = find (\c -> c.id == acId) actor.coreState.hand
              needsMoreResources = case mActionCard >>= (.content.cost) of
                Just c -> length st.stagedStackResources < c
                Nothing -> False
           in if needsMoreResources
                then st{stagedStackResources = st.stagedStackResources ++ [cid]}
                else st{stagedHandCards = st.stagedHandCards ++ [cid]}
        Nothing ->
          st{stagedHandCards = st.stagedHandCards ++ [cid]}

unstageDefenseCard :: CardInstanceId -> DefenseStagingState -> DefenseStagingState
unstageDefenseCard cid st
  | st.stagedStackAction == Just cid =
      st{stagedStackAction = Nothing, stagedStackResources = []}
  | otherwise =
      st
        { stagedHandCards = filter (/= cid) st.stagedHandCards
        , stagedStackResources = filter (/= cid) st.stagedStackResources
        }

promoteToStackAction
  :: ActiveChallenge
  -> ActorState
  -> CardInstanceId
  -> DefenseStagingState
  -> DefenseStagingState
promoteToStackAction challenge actor cid st =
  let alreadyPlayedStack = case actor.coreState.defending of
        Just res | res.activeChallenge.id == challenge.id -> isJust res.playedStack
        _ -> False
      mCard = find (\c -> c.id == cid) actor.coreState.hand
      canPromote = case mCard of
        Just card ->
          not alreadyPlayedStack
            && isJust card.content.cost
            && isJust (applicableChallengeRule challenge card.content)
        Nothing -> False
   in if not canPromote
        then st
        else
          let prevAction = maybeToList st.stagedStackAction
              prevRes = st.stagedStackResources
              remainingHand =
                filter (/= cid) (st.stagedHandCards ++ prevAction ++ prevRes)
           in DefenseStagingState
                { stagedHandCards = remainingHand
                , stagedStackAction = Just cid
                , stagedStackResources = []
                }

demoteDefenseStack :: DefenseStagingState -> DefenseStagingState
demoteDefenseStack st =
  let prevAction = maybeToList st.stagedStackAction
      prevRes = st.stagedStackResources
   in DefenseStagingState
        { stagedHandCards = st.stagedHandCards ++ prevAction ++ prevRes
        , stagedStackAction = Nothing
        , stagedStackResources = []
        }

sanitizeDefenseStaging :: ActorState -> DefenseStagingState -> DefenseStagingState
sanitizeDefenseStaging actor st =
  let handIds = map (.id) actor.coreState.hand
      inHand cid = cid `elem` handIds
      handCards' = filter inHand st.stagedHandCards
      (action', res') = case st.stagedStackAction of
        Just acId | inHand acId -> (Just acId, filter inHand st.stagedStackResources)
        _ -> (Nothing, [])
   in DefenseStagingState
        { stagedHandCards = handCards'
        , stagedStackAction = action'
        , stagedStackResources = res'
        }

-- | Compute staged strength contribution and stack validity for the current staging state.
defenseStagingPreview
  :: ActiveChallenge
  -> ActorState
  -> DefenseStagingState
  -> DefenseStagingPreview
defenseStagingPreview challenge actor st =
  let lookupHand cid = find (\c -> c.id == cid) actor.coreState.hand
      handCards = mapMaybe lookupHand st.stagedHandCards
      handContrib = sum [getStat challenge.challengeColor c.content.stats | c <- handCards]

      (stackContrib, stackValid) = case st.stagedStackAction of
        Nothing -> (0, True)
        Just acId -> case lookupHand acId of
          Nothing -> (0, False)
          Just ac ->
            let resCards = mapMaybe lookupHand st.stagedStackResources
             in case validateChallengeStack challenge ac resCards of
                  Right (stk, _) -> (computeStackContribution challenge stk, True)
                  Left _ -> (0, False)

      hasAnyStaged = not (null handCards) || isJust st.stagedStackAction
   in DefenseStagingPreview
        { stagedStrength = handContrib + stackContrib
        , hasStaged = hasAnyStaged
        , isStackValid = stackValid
        }
