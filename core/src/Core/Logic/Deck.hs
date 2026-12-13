{- HLINT ignore "Redundant id" -}

module Core.Logic.Deck
  ( drawCard
  , formHandDraw
  , stopFormingHand
  , commitHandCardsForChallenge
  , playStackForChallenge
  , flipCardForChallenge
  , reshuffleDeck
  , performFatigueCycle
  , createCards
  , expendCards
  , expendHand
  , returnCardsToDeck
  , setVigilanceDial
  , syncVigilanceToDial
  , searchDeckForReadiedCard
  , commitVigilancePool
  , flushVigilanceCycle
  ) where

import Control.Lens
import Control.Monad (replicateM, replicateM_)
import Control.Monad.RWS (ask, tell)
import Control.Monad.State (get, modify)
import Control.Monad.Trans.Class (lift)
import Data.Generics.Labels ()
import Data.List (find, nub, partition)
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
  currentDef <- use (#coreState . #defending)
  case currentDef of
    Just res
      | res.activeChallenge.id /= challenge.id ->
          tell
            [ IllegalAction
                (IllegalActionDetails Nothing (Just "Another challenge resolution is already in progress"))
            ]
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
          currentDef <- use (#coreState . #defending)
          let prevCount = maybe 0 (.drawnCount) currentDef
              newCount = prevCount + 1
              isDone = newCount >= 4
          modify $ #coreState . #deck .~ rest
          modify $ #coreState . #hand %~ (top :)
          case currentDef of
            Nothing ->
              modify $
                (#coreState . #defending)
                  ?~ ActiveChallengeResolution challenge [] Nothing [] newCount isDone
            Just res ->
              modify $
                (#coreState . #defending)
                  ?~ res{drawnCount = newCount, handFormed = isDone}
          tell [CardDrawn top, HandFormedDraw challenge top newCount]

-- | Adventuring Time "Stop Drawing": finish forming hand (0..4 cards) and proceed to face the challenge.
stopFormingHand :: ActiveChallenge -> GameM g ()
stopFormingHand challenge = do
  currentDef <- use (#coreState . #defending)
  case currentDef of
    Just res
      | res.activeChallenge.id /= challenge.id ->
          tell
            [ IllegalAction
                (IllegalActionDetails Nothing (Just "Another challenge resolution is already in progress"))
            ]
      | otherwise -> do
          modify $ (#coreState . #defending) ?~ res{handFormed = True}
          tell [HandFormingStopped challenge res.drawnCount]
    Nothing -> do
      modify $ (#coreState . #defending) ?~ ActiveChallengeResolution challenge [] Nothing [] 0 True
      tell [HandFormingStopped challenge 0]

-- | Commit one or more cards from hand directly for their Color value (no Cost).
commitHandCardsForChallenge :: ActiveChallenge -> [CardInstanceId] -> GameM g ()
commitHandCardsForChallenge challenge cids
  | null cids = pure ()
  | otherwise = do
      currentDef <- use (#coreState . #defending)
      case currentDef of
        Just res
          | res.activeChallenge.id /= challenge.id ->
              tell
                [ IllegalAction
                    (IllegalActionDetails Nothing (Just "Another challenge resolution is already in progress"))
                ]
          | not (null res.flippedCards) ->
              tell
                [ IllegalAction
                    (IllegalActionDetails Nothing (Just "Cannot commit hand cards after flipping from deck"))
                ]
        _ -> do
          currentHand <- use (#coreState . #hand)
          let uniqueIds = nub cids
              (committed, remaining) = partition (\c -> c.id `elem` uniqueIds) currentHand
          if length committed /= length uniqueIds
            then
              tell [IllegalAction (IllegalActionDetails Nothing (Just "Selected cards are not all in hand"))]
            else do
              modify $ #coreState . #hand .~ remaining
              case currentDef of
                Nothing ->
                  modify $
                    (#coreState . #defending) ?~ ActiveChallengeResolution challenge committed Nothing [] 0 True
                Just res ->
                  modify $ (#coreState . #defending) ?~ res{handCards = res.handCards ++ committed, handFormed = True}
              tell [HandCardsCommitted challenge committed]

-- | Play a single Defend or Approach stack from hand (paying its printed Cost).
playStackForChallenge :: ActiveChallenge -> CardInstanceId -> [CardInstanceId] -> GameM g ()
playStackForChallenge challenge actionCardId resourceIds = do
  currentDef <- use (#coreState . #defending)
  case currentDef of
    Just res
      | res.activeChallenge.id /= challenge.id ->
          tell
            [ IllegalAction
                (IllegalActionDetails Nothing (Just "Another challenge resolution is already in progress"))
            ]
      | not (null res.flippedCards) ->
          tell
            [IllegalAction (IllegalActionDetails Nothing (Just "Cannot play a stack after flipping from deck"))]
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
          let (found, remaining) = partition (\c -> c.id `elem` allIds) currentHand
              maybeActionCard = find (\c -> c.id == actionCardId) found
              resourceCards = filter (\c -> c.id `elem` resourceIds) found
          case maybeActionCard of
            Nothing ->
              tell [IllegalAction (IllegalActionDetails Nothing (Just "Action card not in hand"))]
            Just ac
              | length found /= length allIds ->
                  tell
                    [IllegalAction (IllegalActionDetails Nothing (Just "Selected stack cards are not all in hand"))]
              | otherwise ->
                  case validateChallengeStack challenge ac resourceCards of
                    Left err ->
                      tell [IllegalAction (IllegalActionDetails Nothing (Just err))]
                    Right (stack, _) -> do
                      modify $ #coreState . #hand .~ remaining
                      case currentDef of
                        Nothing ->
                          modify $ (#coreState . #defending) ?~ ActiveChallengeResolution challenge [] (Just stack) [] 0 True
                        Just res ->
                          modify $ (#coreState . #defending) ?~ res{playedStack = Just stack, handFormed = True}
                      tell [ChallengeStackPlayed challenge stack]

-- | Flip 1 card from the top of the deck when combined strength is still below challengeStrength.
flipCardForChallenge :: (RandomGen g) => ActiveChallenge -> GameM g ()
flipCardForChallenge challenge = do
  currentDef <- use (#coreState . #defending)
  case currentDef of
    Just res
      | res.activeChallenge.id /= challenge.id ->
          tell
            [ IllegalAction
                (IllegalActionDetails Nothing (Just "Another challenge resolution is already in progress"))
            ]
    _ -> do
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
          currentDef <- use (#coreState . #defending)
          modify $ #coreState . #deck .~ rest
          case currentDef of
            Nothing ->
              modify $ (#coreState . #defending) ?~ ActiveChallengeResolution challenge [] Nothing [top] 0 True
            Just res ->
              modify $ (#coreState . #defending) ?~ res{flippedCards = top : res.flippedCards, handFormed = True}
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
