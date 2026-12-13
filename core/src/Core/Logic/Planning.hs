{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE OverloadedRecordDot #-}

module Core.Logic.Planning
  ( planMove
  , planRankMove
  , applyPlannedMove
  , planAction
  , planTableAction
  , planNarrative
  , cancelPlan
  , expendPlannedActions
  , revealPlannedActions
  , isDivertablePlan
  , setDivertDecision
  , applyDivertDecision
  , endDefense
  , endDefenseWithHandExpend
  , bailOutChallenge
  , passAction
  , planExploration
  , trimHandToLimit
  , tableCardActions
  , consequenceActions
  , getActiveTableActions
  , PlanValidation (..)
  , validateStandardPlan
  , validateTableActionPlan
  , validateNarrativePlan
  ) where

import Control.Monad (forM_, unless, when)
import Control.Monad.RWS (tell)
import Control.Monad.State (get, modify)
import Data.Foldable (toList)
import Data.List (find, nub, partition)
import Data.List.NonEmpty (nonEmpty)
import Data.Map.Strict qualified as Map

import Control.Lens
import Data.Generics.Labels ()
import Data.Maybe (fromMaybe)
import Data.Text (Text)
import Data.Text qualified as Text
import System.Random (RandomGen, uniform)

import Core.Card (CardInstance, ConsequenceCard (..), CoreCard (..), Identified (..))
import Core.Logic.Combat (attackAction, computeChallengeResolutionDetails)
import Core.Logic.Monad (GameM (..), liftRandom)
import Core.Logic.Status (addConsequenceForChallenge)
import Core.NonEmptyText (getRawText)
import Core.Primitives (ActorId, CardInstanceId (..))
import Core.Rules (ActionDef (..), Rule (..))
import Core.State
  ( ActiveChallenge (..)
  , ActiveChallengeResolution (..)
  , ActorState (..)
  , AssetState (..)
  , BattleRank (..)
  , CardStack (..)
  , CoreCardState (..)
  , DivertDecision (..)
  , ExplorationIntent (..)
  , GameEvent (..)
  , IllegalActionDetails (..)
  , NarrativeStack (..)
  , PlannedAction (..)
  , RevealedEffect (..)
  , SpatialState (..)
  , TableActionStack (..)
  , TableCard (..)
  , TableState (..)
  , plannedActionCards
  , resolutionAllCards
  , tableCardName
  , tableCardRules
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

-- | Extract indexed Crisis Action rules from a TableCard.
tableCardActions :: TableCard -> [(Int, ActionDef)]
tableCardActions tc =
  zip [0 ..] [def | RuleAction def <- tableCardRules tc]

-- | Extract indexed Crisis Action rules from a ConsequenceCard.
consequenceActions :: ConsequenceCard -> [(Int, ActionDef)]
consequenceActions c =
  zip [0 ..] [def | RuleAction def <- maybe [] toList c.rules]

-- | List all usable Table Card Actions from an actor's active (Equipped or Trait) assets
-- and active table Consequences.
getActiveTableActions :: ActorState -> [(CardInstanceId, Text, Int, ActionDef)]
getActiveTableActions actor =
  [ (cid, getRawText (tableCardName tc), idx, def)
  | (cid, (Identified _ tc, assetSt)) <- Map.toList actor.tableState.assets
  , isActiveAsset assetSt
  , (idx, def) <- tableCardActions tc
  ]
    ++ [ (cid, getRawText c.name, idx, def)
       | Identified cid c <- actor.tableState.consequences
       , (idx, def) <- consequenceActions c
       ]
  where
    isActiveAsset (Equipped _) = True
    isActiveAsset Trait = True
    isActiveAsset _ = False

data PlanValidation
  = PlanValid PlannedAction
  | PlanIncomplete {cost :: Int, provided :: Int}
  | PlanInvalid Text
  deriving (Show, Eq)

validateStandardPlan
  :: CardInstance CoreCard -> [CardInstance CoreCard] -> Maybe ActorId -> PlanValidation
validateStandardPlan actionCard resourceCards mTarget =
  let plan = PStandard (CardStack actionCard resourceCards) mTarget
      cost = maybe 0 (\c -> fromMaybe 0 c.cost) (Just actionCard.content)
      provided = length resourceCards
   in if provided == cost
        then PlanValid plan
        else PlanIncomplete cost provided

validateTableActionPlan
  :: CardInstanceId
  -> Text
  -> Int
  -> ActionDef
  -> [CardInstance CoreCard]
  -> Maybe ActorId
  -> PlanValidation
validateTableActionPlan tcId tcName actIdx actDef resourceCards mTarget =
  PlanValid $ PTableAction (TableActionStack tcId tcName actIdx actDef resourceCards) mTarget

validateNarrativePlan
  :: [CardInstance CoreCard] -> ResourceType -> Maybe ActorId -> PlanValidation
validateNarrativePlan cardIds color mTarget =
  case nonEmpty cardIds of
    Nothing -> PlanInvalid "no cards selected"
    Just neCards -> PlanValid $ PNarrative (NarrativeStack neCards color) mTarget

planAction :: CardInstanceId -> [CardInstanceId] -> Maybe ActorId -> GameM g ()
planAction actionCardId resourceIds mTarget = do
  isSurprised <- use (#coreState . #surprised)
  if isSurprised
    then
      tell
        [ IllegalAction
            ( IllegalActionDetails
                Nothing
                (Just "Surprised actors skip Round 1's Plan Step and cannot declare an action")
            )
        ]
    else do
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
              let validation = validateStandardPlan ac resourceCards mTarget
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

planTableAction :: CardInstanceId -> Int -> [CardInstanceId] -> Maybe ActorId -> GameM g ()
planTableAction tableCardId actionIdx resourceIds mTarget = do
  isSurprised <- use (#coreState . #surprised)
  if isSurprised
    then
      tell
        [ IllegalAction
            ( IllegalActionDetails
                Nothing
                (Just "Surprised actors skip Round 1's Plan Step and cannot declare an action")
            )
        ]
    else do
      actor <- get
      let mAction =
            find
              (\(cid, _, idx, _) -> cid == tableCardId && idx == actionIdx)
              (getActiveTableActions actor)
      case mAction of
        Nothing ->
          tell
            [ IllegalAction
                (IllegalActionDetails Nothing (Just "table card action not found or not active"))
            ]
        Just (_, tcName, _, actDef) -> do
          let uniqueIds = nub resourceIds
          if length uniqueIds /= length resourceIds
            then
              tell [IllegalAction (IllegalActionDetails Nothing (Just "duplicate resource cards selected"))]
            else do
              currentHand <- use (#coreState . #hand)
              let (found, remaining) = partition (\c -> c.id `elem` uniqueIds) currentHand
              if length found /= length uniqueIds
                then
                  tell [IllegalAction (IllegalActionDetails Nothing (Just "cards not in hand"))]
                else do
                  let validation = validateTableActionPlan tableCardId tcName actionIdx actDef found mTarget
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

planNarrative :: [CardInstanceId] -> ResourceType -> Maybe ActorId -> GameM g ()
planNarrative cardIds color mTarget = do
  isSurprised <- use (#coreState . #surprised)
  if isSurprised
    then
      tell
        [ IllegalAction
            ( IllegalActionDetails
                Nothing
                (Just "Surprised actors skip Round 1's Plan Step and cannot declare an action")
            )
        ]
    else do
      currentHand <- use (#coreState . #hand)
      let (found, remaining) = partition (\c -> c.id `elem` cardIds) currentHand

      if length found /= length cardIds
        then
          tell
            [ IllegalAction
                (IllegalActionDetails Nothing (Just "cards not in hand"))
            ]
        else do
          let validation = validateNarrativePlan found color mTarget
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
  isSurprised <- use (#coreState . #surprised)
  unless isSurprised $ do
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
            PTableAction tas mTarget -> RETableAction tas mTarget
            _ -> case attackAction cid plan of
              Right challenge -> REChallenge challenge
              Left err -> REInvalid err

      tell [ActionRevealed plan revealedEffect]
      modify $ #coreState . #revealed ?~ revealedEffect

-- | Whether a revealed PlannedAction can be diverted into defense.
isDivertablePlan :: PlannedAction -> Bool
isDivertablePlan plan = not (null (plannedActionCards plan))

-- | Record an actor's simultaneous Divert decision (Keep or Divert to Defense).
setDivertDecision :: DivertDecision -> GameM g ()
setDivertDecision decision = do
  mPlan <- use (#coreState . #planned)
  case mPlan of
    Just plan | isDivertablePlan plan -> do
      let normalized = case decision of
            DivertRedacted -> DivertKeep
            other -> other
      modify $ #coreState . #divertChoice ?~ normalized
      tell [DivertDecisionMade normalized]
    _ ->
      tell
        [ IllegalAction
            (IllegalActionDetails Nothing (Just "No divertable committed stack to divert"))
        ]

-- | Apply the actor's recorded Divert decision when resolving the Divert sub-phase.
-- If DivertToDefense, cancels the committed stack and moves its cards into divertedPool.
applyDivertDecision :: GameM g ()
applyDivertDecision = do
  mChoice <- use (#coreState . #divertChoice)
  modify $ #coreState . #divertChoice .~ Nothing
  case mChoice of
    Just DivertToDefense -> do
      mPlan <- use (#coreState . #planned)
      case mPlan of
        Just plan | isDivertablePlan plan -> do
          let cards = plannedActionCards plan
          modify $ #coreState . #planned .~ Nothing
          modify $ #coreState . #revealed ?~ REDiverted
          modify $ #coreState . #divertedPool %~ (cards ++)
          tell [ActionDiverted plan cards]
        _ -> pure ()
    _ -> pure ()

-- | Trim hand down to the given Hand Limit by expending excess cards from the end of hand.
trimHandToLimit :: Int -> GameM g ()
trimHandToLimit limit = do
  curHand <- use (#coreState . #hand)
  when (length curHand > limit) $ do
    let (keep, excess) = splitAt limit curHand
    modify $ #coreState . #hand .~ keep
    modify $ #coreState . #expended %~ (excess ++)

expendPlannedActions :: GameM g ()
expendPlannedActions = plannedActionTo #expended PlanCanceled

endDefense :: GameM g ()
endDefense = endDefenseWithHandExpend False

-- | Conclude all active challenge resolutions, expending all resolution cards
-- and resetting defenseAllocationLocked.
-- When @expendRemainingHand@ is True (Adventuring Time without Vigilance),
-- also expends all unused cards remaining in hand.
endDefenseWithHandExpend :: Bool -> GameM g ()
endDefenseWithHandExpend expendRemainingHand = do
  defMap <- use (#coreState . #defending)
  if Map.null defMap
    then do
      modify $ #coreState . #defenseAllocationLocked .~ False
      when expendRemainingHand $ do
        remHand <- use (#coreState . #hand)
        unlessNull remHand $ do
          modify $ #coreState . #hand .~ []
          modify $ #coreState . #expended %~ (remHand ++)
    else do
      state <- get
      let resolutions = Map.elems defMap
          detailsPairs =
            [ (res, computeChallengeResolutionDetails (Just res.activeChallenge) state)
            | res <- resolutions
            ]
          allCards = concatMap resolutionAllCards resolutions

      modify $ #coreState . #defending .~ Map.empty
      modify $ #coreState . #defenseAllocationLocked .~ False
      modify $ #coreState . #expended %~ (allCards ++)

      when expendRemainingHand $ do
        remHand <- use (#coreState . #hand)
        unlessNull remHand $ do
          modify $ #coreState . #hand .~ []
          modify $ #coreState . #expended %~ (remHand ++)

      forM_ detailsPairs $ \(res, details) ->
        tell [ChallengeResolved res details]
  where
    unlessNull xs = unless (null xs)

-- | Adventuring Time "Bail Out": abandon an attempt while forming hand (no consequence,
-- drawn cards expended) or after any deck flip (suffer consequence for cards flipped so far,
-- expend all resolution & hand cards).
bailOutChallenge :: (RandomGen g) => ActiveChallenge -> GameM g ()
bailOutChallenge challenge = do
  defMap <- use (#coreState . #defending)
  let otherActive = any (\r -> r.activeChallenge.id /= challenge.id) (Map.elems defMap)
      maybeDefense = Map.lookup challenge.id defMap
  if otherActive
    then
      tell
        [ IllegalAction
            (IllegalActionDetails Nothing (Just "Another challenge resolution is already in progress"))
        ]
    else do
      let flippedCount = maybe 0 (length . (.flippedCards)) maybeDefense
      when (flippedCount > 0) $
        addConsequenceForChallenge (Just challenge) Nothing

      let resCards = maybe [] resolutionAllCards maybeDefense
      remHand <- use (#coreState . #hand)
      modify $ #coreState . #defending .~ Map.empty
      modify $ #coreState . #defenseAllocationLocked .~ False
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
