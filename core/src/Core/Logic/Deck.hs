{- HLINT ignore "Redundant id" -}

module Core.Logic.Deck
  ( drawCard
  , formHandDraw
  , stopFormingHand
  , commitHandCardsForChallenge
  , playStackForChallenge
  , lockDefenseAllocation
  , flipCardForChallenge
  , reshuffleDeck
  , performFatigueCycle
  , createCards
  , expendCards
  , expendHand
  , expendDivertedPool
  , returnCardsToDeck
  , setVigilanceDial
  , syncVigilanceToDial
  , searchDeckForReadiedCard
  , commitVigilancePool
  , flushVigilanceCycle
  ) where

import Control.Lens
import Control.Monad (replicateM, replicateM_, unless)
import Control.Monad.RWS (ask, tell)
import Control.Monad.State (get, modify)
import Control.Monad.Trans.Class (lift)
import Data.Generics.Labels ()
import Data.List (find, nub, partition)
import Data.Map.Strict qualified as Map
import Data.Maybe (isJust, maybeToList)
import Data.Text (Text)
import System.Random (RandomGen, uniform)

import Core.Card
  ( CardInstance
  , CoreCard
  , Identified (..)
  )
import Core.Logic.Combat (computeChallengeResolutionDetails, validateChallengeStack)
import Core.Logic.Monad (GameM (..), liftRandom)
import Core.Primitives (CardInstanceId)
import Core.State
  ( ActiveChallenge (..)
  , ActiveChallengeResolution (..)
  , ChallengeResolutionDetails (..)
  , CoreCardState (..)
  , GameEvent (..)
  , IllegalActionDetails (..)
  , mkChallengeResolution
  )
import Core.Util (shuffleListM)

createCards :: (RandomGen g) => CoreCard -> Int -> GameM g [CardInstance CoreCard]
createCards template n = do
  newIds <- replicateM n $ liftRandom uniform
  let newCards = [Identified cid template | cid <- newIds]
  tell [CardsCreated newCards]
  return newCards

performFatigueCycle :: (RandomGen g) => GameM g ()
performFatigueCycle = do
  env <- ask

  newFatigueCards <- createCards (env ^. #fatigueCardTemplate) 2

  currentExpended <- use (#coreState . #expended)
  modify $ #coreState . #expended .~ []

  newDeck <- GameM . lift $ shuffleListM (newFatigueCards ++ currentExpended)

  modify $ #coreState . #deck .~ newDeck
  tell [DeckShuffled]

deckCardTo
  :: (RandomGen g)
  => Lens' CoreCardState [CardInstance CoreCard] -> (CardInstance CoreCard -> GameEvent) -> GameM g ()
deckCardTo dst gameLog = do
  currentDeck <- use (#coreState . #deck)
  case currentDeck of
    [] -> do
      performFatigueCycle
      deckCardTo dst gameLog
    (top : rest) -> do
      modify $ #coreState . #deck .~ rest
      modify $ #coreState . dst %~ (top :)
      tell [gameLog top]

drawCard :: (RandomGen g) => GameM g ()
drawCard = deckCardTo #hand CardDrawn

-- | Adventuring Time "Form Your Hand": draw 1 card (up to 4) into hand before facing a challenge.
formHandDraw :: (RandomGen g) => ActiveChallenge -> GameM g ()
formHandDraw challenge = do
  defMap <- use (#coreState . #defending)
  let otherActive = any (\r -> r.activeChallenge.id /= challenge.id) (Map.elems defMap)
      currentDef = Map.lookup challenge.id defMap
  if otherActive
    then
      tell
        [ IllegalAction
            (IllegalActionDetails Nothing (Just "Another challenge resolution is already in progress"))
        ]
    else case currentDef of
      Just res
        | res.handFormed ->
            tell
              [ IllegalAction
                  (IllegalActionDetails Nothing (Just "Hand forming already completed for this challenge"))
              ]
        | res.drawnCount >= 4 ->
            tell
              [ IllegalAction
                  (IllegalActionDetails Nothing (Just "Maximum 4 cards already drawn for this challenge"))
              ]
        | not (null res.handCards) || isJust res.playedStack || not (null res.flippedCards) ->
            tell
              [ IllegalAction
                  ( IllegalActionDetails
                      Nothing
                      (Just "Cannot draw cards after committing or flipping for this challenge")
                  )
              ]
      _ -> drawLoop
  where
    drawLoop = do
      currentDeck <- use (#coreState . #deck)
      case currentDeck of
        [] -> do
          performFatigueCycle
          drawLoop
        (top : rest) -> do
          defMap <- use (#coreState . #defending)
          let currentDef = Map.lookup challenge.id defMap
              prevCount = maybe 0 (.drawnCount) currentDef
              newCount = prevCount + 1
              isDone = newCount >= 4
              updatedRes = case currentDef of
                Nothing -> ActiveChallengeResolution challenge [] Nothing [] newCount isDone
                Just res -> res{drawnCount = newCount, handFormed = isDone}
          modify $ #coreState . #deck .~ rest
          modify $ #coreState . #hand %~ (top :)
          modify $ #coreState . #defending %~ Map.insert challenge.id updatedRes
          tell [CardDrawn top, HandFormedDraw challenge top newCount]

-- | Adventuring Time "Stop Drawing": finish forming hand (0..4 cards) and proceed to face the challenge.
stopFormingHand :: ActiveChallenge -> GameM g ()
stopFormingHand challenge = do
  defMap <- use (#coreState . #defending)
  let otherActive = any (\r -> r.activeChallenge.id /= challenge.id) (Map.elems defMap)
  if otherActive
    then
      tell
        [ IllegalAction
            (IllegalActionDetails Nothing (Just "Another challenge resolution is already in progress"))
        ]
    else case Map.lookup challenge.id defMap of
      Just res -> do
        modify $ #coreState . #defending %~ Map.insert challenge.id res{handFormed = True}
        tell [HandFormingStopped challenge res.drawnCount]
      Nothing -> do
        modify $
          #coreState . #defending
            %~ Map.insert challenge.id (mkChallengeResolution challenge)
        tell [HandFormingStopped challenge 0]

-- | Lock defense allocation across all incoming threats before flipping from deck.
lockDefenseAllocation :: GameM g ()
lockDefenseAllocation = do
  alreadyLocked <- use (#coreState . #defenseAllocationLocked)
  unless alreadyLocked $ do
    modify $ #coreState . #defenseAllocationLocked .~ True
    tell [DefenseAllocationLocked]

-- | Commit one or more cards from hand and/or divertedPool directly for their Color value (no Cost).
commitHandCardsForChallenge :: ActiveChallenge -> [CardInstanceId] -> GameM g ()
commitHandCardsForChallenge challenge cids
  | null cids = pure ()
  | otherwise = do
      defMap <- use (#coreState . #defending)
      isLocked <- use (#coreState . #defenseAllocationLocked)
      let anyFlipped = not (all (null . (.flippedCards)) (Map.elems defMap))
      if isLocked || anyFlipped
        then
          tell
            [ IllegalAction
                ( IllegalActionDetails
                    Nothing
                    (Just "Cannot commit hand or diverted cards after locking allocation or flipping from deck")
                )
            ]
        else do
          currentHand <- use (#coreState . #hand)
          currentDiverted <- use (#coreState . #divertedPool)
          let uniqueIds = nub cids
              (committedHand, remainingHand) = partition (\c -> c.id `elem` uniqueIds) currentHand
              (committedDiv, remainingDiv) = partition (\c -> c.id `elem` uniqueIds) currentDiverted
              committed = committedHand ++ committedDiv
          if length committed /= length uniqueIds
            then
              tell
                [ IllegalAction
                    (IllegalActionDetails Nothing (Just "Selected cards are not all in hand or diverted pool"))
                ]
            else do
              modify $ #coreState . #hand .~ remainingHand
              modify $ #coreState . #divertedPool .~ remainingDiv
              let updatedRes = case Map.lookup challenge.id defMap of
                    Nothing -> ActiveChallengeResolution challenge committed Nothing [] 0 True
                    Just res -> res{handCards = res.handCards ++ committed, handFormed = True}
              modify $ #coreState . #defending %~ Map.insert challenge.id updatedRes
              tell [HandCardsCommitted challenge committed]

-- | Play a single Defend or Approach stack from hand and/or divertedPool (paying its printed Cost).
playStackForChallenge :: ActiveChallenge -> CardInstanceId -> [CardInstanceId] -> GameM g ()
playStackForChallenge challenge actionCardId resourceIds = do
  defMap <- use (#coreState . #defending)
  isLocked <- use (#coreState . #defenseAllocationLocked)
  let anyFlipped = not (all (null . (.flippedCards)) (Map.elems defMap))
      currentDef = Map.lookup challenge.id defMap
  if isLocked || anyFlipped
    then
      tell
        [ IllegalAction
            ( IllegalActionDetails
                Nothing
                (Just "Cannot play a stack after locking allocation or flipping from deck")
            )
        ]
    else case currentDef of
      Just res
        | isJust res.playedStack ->
            tell
              [ IllegalAction
                  (IllegalActionDetails Nothing (Just "Only one Defend or Approach stack may be played per challenge"))
              ]
      _ -> do
        let allIds = actionCardId : resourceIds
        if length (nub allIds) /= length allIds
          then
            tell [IllegalAction (IllegalActionDetails Nothing (Just "Duplicate card selected in stack"))]
          else do
            currentHand <- use (#coreState . #hand)
            currentDiverted <- use (#coreState . #divertedPool)
            let (foundHand, remainingHand) = partition (\c -> c.id `elem` allIds) currentHand
                (foundDiv, remainingDiv) = partition (\c -> c.id `elem` allIds) currentDiverted
                found = foundHand ++ foundDiv
                maybeActionCard = find (\c -> c.id == actionCardId) found
                resourceCards = filter (\c -> c.id `elem` resourceIds) found
            case maybeActionCard of
              Nothing ->
                tell
                  [IllegalAction (IllegalActionDetails Nothing (Just "Action card not in hand or diverted pool"))]
              Just ac
                | length found /= length allIds ->
                    tell
                      [ IllegalAction
                          (IllegalActionDetails Nothing (Just "Selected stack cards are not all in hand or diverted pool"))
                      ]
                | otherwise ->
                    case validateChallengeStack challenge ac resourceCards of
                      Left err ->
                        tell [IllegalAction (IllegalActionDetails Nothing (Just err))]
                      Right (stack, _) -> do
                        modify $ #coreState . #hand .~ remainingHand
                        modify $ #coreState . #divertedPool .~ remainingDiv
                        let updatedRes = case currentDef of
                              Nothing -> ActiveChallengeResolution challenge [] (Just stack) [] 0 True
                              Just res -> res{playedStack = Just stack, handFormed = True}
                        modify $ #coreState . #defending %~ Map.insert challenge.id updatedRes
                        tell [ChallengeStackPlayed challenge stack]

-- | Flip 1 card from the top of the deck when combined strength is still below challengeStrength.
-- Automatically locks defense allocation across all threats once a deck flip occurs.
flipCardForChallenge :: (RandomGen g) => ActiveChallenge -> GameM g ()
flipCardForChallenge challenge = do
  actorSt <- get
  let details = computeChallengeResolutionDetails (Just challenge) actorSt
  if details.isMet
    then
      tell [IllegalAction (IllegalActionDetails Nothing (Just "Challenge strength already met"))]
    else flipLoop
  where
    flipLoop = do
      currentDeck <- use (#coreState . #deck)
      case currentDeck of
        [] -> do
          performFatigueCycle
          flipLoop
        (top : rest) -> do
          defMap <- use (#coreState . #defending)
          let updatedRes = case Map.lookup challenge.id defMap of
                Nothing -> ActiveChallengeResolution challenge [] Nothing [top] 0 True
                Just res -> res{flippedCards = top : res.flippedCards, handFormed = True}
          modify $ #coreState . #deck .~ rest
          modify $ #coreState . #defending %~ Map.insert challenge.id updatedRes
          modify $ #coreState . #defenseAllocationLocked .~ True
          tell [CardFlippedForChallenge challenge top]

reshuffleDeck :: (RandomGen g) => GameM g ()
reshuffleDeck = do
  expendedCards <- use (#coreState . #expended)
  currentDeck <- use (#coreState . #deck)
  newDeck <- GameM . lift $ shuffleListM (expendedCards ++ currentDeck)
  modify $ #coreState . #expended .~ []
  modify $ #coreState . #deck .~ newDeck
  tell [DeckShuffled]

expendCards :: [CardInstanceId] -> GameM g ()
expendCards cids = do
  currentHand <- use (#coreState . #hand)
  let (toExpend, keep) = partition (\c -> c.id `elem` cids) currentHand
  modify $ #coreState . #hand .~ keep
  modify $ #coreState . #expended %~ (toExpend ++)

-- | Expend the actor's entire hand (used at the end of Adventuring Challenges and Crisis exit).
expendHand :: GameM g ()
expendHand = do
  currentHand <- use (#coreState . #hand)
  modify $ #coreState . #hand .~ []
  modify $ #coreState . #expended %~ (currentHand ++)

-- | Expend all unused cards remaining in the temporary divertedPool (Crisis Cleanup Step).
expendDivertedPool :: GameM g ()
expendDivertedPool = do
  divCards <- use (#coreState . #divertedPool)
  unless (null divCards) $ do
    modify $ #coreState . #divertedPool .~ []
    modify $ #coreState . #expended %~ (divCards ++)

returnCardsToDeck :: (RandomGen g) => [CardInstanceId] -> GameM g ()
returnCardsToDeck cids = do
  currentHand <- use (#coreState . #hand)
  let (toReturn, keep) = partition (\c -> c.id `elem` cids) currentHand
  modify $ #coreState . #hand .~ keep

  currentDeck <- use (#coreState . #deck)
  newDeck <- GameM . lift $ shuffleListM (toReturn ++ currentDeck)
  modify $ #coreState . #deck .~ newDeck
  tell [DeckShuffled]

-- | Set vigilance dial (clamped 0 to 4).
setVigilanceDial :: Int -> GameM g ()
setVigilanceDial d = do
  let clamped = max 0 (min 4 d)
  modify $ #coreState . #vigilanceDial .~ clamped
  tell [VigilanceDialSet clamped]

-- | Draw or trim face-down cards to match vigilance dial.
syncVigilanceToDial :: (RandomGen g) => GameM g ()
syncVigilanceToDial = do
  dial <- use (#coreState . #vigilanceDial)
  pool <- use (#coreState . #vigilancePool)
  let curLen = length pool
  if
    | curLen < dial -> replicateM_ (dial - curLen) drawCardToVigilancePool
    | curLen > dial -> do
        let (excess, keep) = splitAt (curLen - dial) pool
        modify $ #coreState . #vigilancePool .~ keep
        modify $ #coreState . #expended %~ (excess ++)
    | otherwise -> pure ()
  where
    drawCardToVigilancePool = do
      curDeck <- use (#coreState . #deck)
      case curDeck of
        [] -> do
          performFatigueCycle
          drawCardToVigilancePool
        (top : rest) -> do
          modify $ #coreState . #deck .~ rest
          modify $ #coreState . #vigilancePool %~ (top :)

-- | Search deck for a card to place face-up in the Readied Card slot (costs 1 min in exploration).
searchDeckForReadiedCard :: CardInstanceId -> GameM g (Either Text (CardInstance CoreCard))
searchDeckForReadiedCard targetId = do
  curDeck <- use (#coreState . #deck)
  let (matches, remaining) = partition (\c -> c.id == targetId) curDeck
  case matches of
    [] -> pure $ Left "Card not found in deck"
    (found : _) -> do
      mExisting <- use (#coreState . #readiedCard)
      case mExisting of
        Just old -> modify $ #coreState . #expended %~ (old :)
        Nothing -> pure ()
      modify $ #coreState . #deck .~ remaining
      modify $ #coreState . #readiedCard ?~ found
      tell [CardReadied (Just found)]
      pure $ Right found

-- | Commit vigilance: moves face-down vigilance pool and readied card into hand during Adventuring Challenges.
commitVigilancePool :: GameM g ()
commitVigilancePool = do
  pool <- use (#coreState . #vigilancePool)
  mReadied <- use (#coreState . #readiedCard)
  let cardsToAdd = pool ++ maybeToList mReadied
  modify $ #coreState . #hand %~ (cardsToAdd ++)
  modify $ #coreState . #vigilancePool .~ []
  modify $ #coreState . #readiedCard .~ Nothing
  modify $ #coreState . #committedVigilance .~ True
  tell [VigilanceCommitted]

-- | Flush vigilance cycle: expends committed hand (or vigilance pool if uncommitted),
-- optionally pays 2 deck cards to retain readied card, and redraws pool up to vigilance dial.
flushVigilanceCycle :: (RandomGen g) => Bool -> GameM g ()
flushVigilanceCycle retainReadied = do
  isCommitted <- use (#coreState . #committedVigilance)
  if isCommitted
    then do
      curHand <- use (#coreState . #hand)
      modify $ #coreState . #expended %~ (curHand ++)
      modify $ #coreState . #hand .~ []
      modify $ #coreState . #committedVigilance .~ False
    else do
      pool <- use (#coreState . #vigilancePool)
      modify $ #coreState . #expended %~ (pool ++)
      modify $ #coreState . #vigilancePool .~ []

  mReadied <- use (#coreState . #readiedCard)
  case mReadied of
    Just rc ->
      if retainReadied
        then expendFromDeck (2 :: Int)
        else do
          modify $ #coreState . #expended %~ (rc :)
          modify $ #coreState . #readiedCard .~ Nothing
          tell [CardReadied Nothing]
    Nothing -> pure ()

  syncVigilanceToDial
  tell [VigilanceFlushed]
  where
    expendFromDeck :: (RandomGen g') => Int -> GameM g' ()
    expendFromDeck 0 = pure ()
    expendFromDeck n = do
      curDeck <- use (#coreState . #deck)
      case curDeck of
        [] -> do
          performFatigueCycle
          expendFromDeck n
        (top : rest) -> do
          modify $ #coreState . #deck .~ rest
          modify $ #coreState . #expended %~ (top :)
          expendFromDeck (n - 1)
