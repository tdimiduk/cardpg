{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE OverloadedRecordDot #-}

module Core.Logic.Planning
  ( planMove
  , planRankMove
  , applyPlannedMove
  , planAction
  , planNarrative
  , cancelPlan
  , expendPlannedActions
  , revealPlannedActions
  , endDefense
  , endDefenseWithHandExpend
  , bailOutChallenge
  , passAction
  , planExploration
  , PlanValidation (..)
  , validateStandardPlan
  , validateNarrativePlan
  ) where

import Control.Monad (unless, when)
import Control.Monad.RWS (tell)
import Control.Monad.State (get, modify)
import Data.List (find, partition)
import Data.List.NonEmpty (nonEmpty)

import Control.Lens
import Data.Generics.Labels ()
import Data.Maybe (fromMaybe)
import Data.Text (Text)
import Data.Text qualified as Text
import System.Random (RandomGen, uniform)

import Core.Card (CardInstance, CoreCard (..), Identified (..))
import Core.Logic.Combat (attackAction, computeChallengeResolutionDetails)
import Core.Logic.Monad (GameM (..), liftRandom)
import Core.Logic.Status (addConsequenceForChallenge)
import Core.Primitives (CardInstanceId (..))
import Core.State
  ( ActiveChallenge (..)
  , ActiveChallengeResolution (..)
  , BattleRank (..)
  , CardStack (..)
  , CoreCardState (..)
  , ExplorationIntent (..)
  , GameEvent (..)
  , IllegalActionDetails (..)
  , NarrativeStack (..)
  , PlannedAction (..)
  , RevealedEffect (..)
  , SpatialState (..)
  , plannedActionCards
  , resolutionAllCards
  )
import Core.Stats (ResourceType (..))

planMove :: Int -> Int -> GameM g ()
planMove x y = do
  modify $ #plannedMove ?~ (x, y)
  tell [MovePlanned (x, y)]

planRankMove :: BattleRank -> CardInstanceId -> GameM g ()
planRankMove r cardId = do
  currentHand <- use (#coreState . #hand)
  let maybeCard = find (\c -> c.id == cardId) currentHand
  case maybeCard of
    Nothing ->
      tell [IllegalAction (IllegalActionDetails Nothing (Just "discard card not in hand"))]
    Just card -> do
      modify $ #coreState . #hand %~ filter (\c -> c.id /= cardId)
      modify $ #plannedRank ?~ (r, card)
      tell [RankMovePlanned r]

applyPlannedMove :: GameM g ()
applyPlannedMove = do
  maybePlan <- use #plannedMove
  case maybePlan of
    Nothing -> return ()
    Just (newX, newY) -> do
      modify $ #spatial . lens (.posX) (\s v -> s{posX = v}) .~ newX
      modify $ #spatial . lens (.posY) (\s v -> s{posY = v}) .~ newY
      modify $ #plannedMove .~ Nothing
      tell [ActorMoved (newX, newY)]

  maybeRankPlan <- use #plannedRank
  case maybeRankPlan of
    Nothing -> return ()
    Just (newRank, card) -> do
      modify $ #spatial . lens (.rank) (\s v -> s{rank = v}) ?~ newRank
      modify $ #plannedRank .~ Nothing
      modify $ #coreState . #expended %~ (card :)
      tell [ActorRankMoved newRank]

data PlanValidation
  = PlanValid PlannedAction
  | PlanIncomplete {cost :: Int, provided :: Int}
  | PlanInvalid Text
  deriving (Show, Eq)

validateStandardPlan :: CardInstance CoreCard -> [CardInstance CoreCard] -> PlanValidation
validateStandardPlan actionCard resourceCards =
  let plan = PStandard (CardStack actionCard resourceCards)
      cost = maybe 0 (\c -> fromMaybe 0 c.cost) (Just actionCard.content)
      provided = length resourceCards
   in if provided == cost
        then PlanValid plan
        else PlanIncomplete cost provided

validateNarrativePlan :: [CardInstance CoreCard] -> ResourceType -> PlanValidation
validateNarrativePlan cardIds color =
  case nonEmpty cardIds of
    Nothing -> PlanInvalid "no cards selected"
    Just neCards -> PlanValid $ PNarrative (NarrativeStack neCards color)

planAction :: CardInstanceId -> [CardInstanceId] -> GameM g ()
planAction actionCardId resourceIds = do
  currentHand <- use (#coreState . #hand)
  let allIds = actionCardId : resourceIds
      (found, remaining) = partition (\c -> c.id `elem` allIds) currentHand

      maybeActionCard = find (\c -> c.id == actionCardId) found
      resourceCards = filter (\c -> c.id `elem` resourceIds) found

  case maybeActionCard of
    Nothing ->
      tell
        [IllegalAction (IllegalActionDetails Nothing (Just "action card not in hand"))]
    Just ac -> do
      -- Validate cost locally first
      if length found /= length allIds
        then
          tell
            [ IllegalAction
                (IllegalActionDetails Nothing (Just "cards not in hand"))
            ]
        else do
          let validation = validateStandardPlan ac resourceCards
          case validation of
            PlanValid plan -> do
              modify $ #coreState . #hand .~ remaining
              modify $ #coreState . #planned ?~ plan
              tell [ActionPlanned plan]
            PlanIncomplete cost provided ->
              tell
                [ IllegalAction
                    ( IllegalActionDetails
                        Nothing
                        (Just $ "incorrect resource cost: " <> showT provided <> "/" <> showT cost)
                    )
                ]
            PlanInvalid reason ->
              tell [IllegalAction (IllegalActionDetails Nothing (Just reason))]

planNarrative :: [CardInstanceId] -> ResourceType -> GameM g ()
planNarrative cardIds color = do
  currentHand <- use (#coreState . #hand)
  let (found, remaining) = partition (\c -> c.id `elem` cardIds) currentHand

  if length found /= length cardIds
    then
      tell
        [ IllegalAction
            (IllegalActionDetails Nothing (Just "cards not in hand"))
        ]
    else do
      let validation = validateNarrativePlan found color
      case validation of
        PlanValid plan -> do
          modify $ #coreState . #hand .~ remaining
          modify $ #coreState . #planned ?~ plan
          tell [ActionPlanned plan]
        PlanIncomplete _ _ ->
          -- Narrative plans shouldn't be incomplete based on count in this logic, but handle exhaustive case
          tell [IllegalAction (IllegalActionDetails Nothing (Just "narrative plan incomplete"))]
        PlanInvalid reason ->
          tell [IllegalAction (IllegalActionDetails Nothing (Just reason))]

showT :: (Show a) => a -> Text.Text
showT = Text.pack . show

plannedActionTo
  :: Lens' CoreCardState [CardInstance CoreCard] -> (PlannedAction -> GameEvent) -> GameM g ()
plannedActionTo dst gameLog = do
  maybePlan <- use (#coreState . #planned)
  case maybePlan of
    Nothing -> return ()
    Just plan -> do
      modify $ #coreState . #planned .~ Nothing
      modify $ #coreState . #revealed .~ Nothing
      modify $ #coreState . dst %~ (plannedActionCards plan ++)
      tell [gameLog plan]

cancelPlan :: GameM g ()
cancelPlan = do
  plannedActionTo #hand PlanCanceled
  modify $ #plannedMove .~ Nothing
  maybeRankPlan <- use #plannedRank
  case maybeRankPlan of
    Nothing -> return ()
    Just (_, card) -> do
      modify $ #coreState . #hand %~ (card :)
      modify $ #plannedRank .~ Nothing

revealPlannedActions :: (RandomGen g) => GameM g ()
revealPlannedActions = do
  maybePlan <- use (#coreState . #planned)
  case maybePlan of
    Nothing -> return ()
    Just plan -> do
      cid <- liftRandom uniform
      let revealedEffect = case plan of
            PPass -> REPass
            _ -> case attackAction cid plan of
              Right challenge -> REChallenge challenge
              Left err -> REInvalid err

      tell [ActionRevealed plan revealedEffect]
      modify $ #coreState . #revealed ?~ revealedEffect

expendPlannedActions :: GameM g ()
expendPlannedActions = plannedActionTo #expended PlanCanceled

endDefense :: GameM g ()
endDefense = endDefenseWithHandExpend False

-- | Conclude the active challenge resolution, expending all resolution cards.
-- When @expendRemainingHand@ is True (Adventuring Time without Vigilance),
-- also expends all unused cards remaining in hand.
endDefenseWithHandExpend :: Bool -> GameM g ()
endDefenseWithHandExpend expendRemainingHand = do
  maybeDefense <- use (#coreState . #defending)
  case maybeDefense of
    Nothing ->
      when expendRemainingHand $ do
        remHand <- use (#coreState . #hand)
        unlessNull remHand $ do
          modify $ #coreState . #hand .~ []
          modify $ #coreState . #expended %~ (remHand ++)
    Just res -> do
      state <- get
      let details = computeChallengeResolutionDetails (Just res.activeChallenge) state
          allCards = resolutionAllCards res

      modify $ #coreState . #defending .~ Nothing
      modify $ #coreState . #expended %~ (allCards ++)

      when expendRemainingHand $ do
        remHand <- use (#coreState . #hand)
        unlessNull remHand $ do
          modify $ #coreState . #hand .~ []
          modify $ #coreState . #expended %~ (remHand ++)

      tell [ChallengeResolved res details]
  where
    unlessNull xs = unless (null xs)

-- | Adventuring Time "Bail Out": abandon an attempt while forming hand (no consequence,
-- drawn cards expended) or after any deck flip (suffer consequence for cards flipped so far,
-- expend all resolution & hand cards).
bailOutChallenge :: (RandomGen g) => ActiveChallenge -> GameM g ()
bailOutChallenge challenge = do
  maybeDefense <- use (#coreState . #defending)
  case maybeDefense of
    Just res
      | res.activeChallenge.id /= challenge.id ->
          tell
            [ IllegalAction
                (IllegalActionDetails Nothing (Just "Another challenge resolution is already in progress"))
            ]
    _ -> do
      let flippedCount = maybe 0 (length . (.flippedCards)) maybeDefense
      when (flippedCount > 0) $
        addConsequenceForChallenge (Just challenge) Nothing

      let resCards = maybe [] resolutionAllCards maybeDefense
      remHand <- use (#coreState . #hand)
      modify $ #coreState . #defending .~ Nothing
      modify $ #coreState . #hand .~ []
      modify $ #coreState . #expended %~ ((resCards ++ remHand) ++)
      modify $ #coreState . #planned .~ Nothing
      modify $ #coreState . #revealed .~ Nothing

      tell [ChallengeBailedOut challenge flippedCount]

passAction :: GameM g ()
passAction = do
  modify $ #coreState . #planned ?~ PPass
  tell [ActionPlanned PPass]

planExploration :: ExplorationIntent -> GameM g ()
planExploration intent = do
  let plan = PExploration intent
  modify $ #coreState . #planned ?~ plan
  tell [ActionPlanned plan]
