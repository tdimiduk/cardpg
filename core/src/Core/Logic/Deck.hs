{- HLINT ignore "Redundant id" -}

module Core.Logic.Deck
  ( drawCard
  , flipCardToDefense
  , reshuffleDeck
  , performFatigueCycle
  , createCards
  , expendCards
  , returnCardsToDeck
  , setVigilanceDial
  , syncVigilanceToDial
  , searchDeckForReadiedCard
  , commitVigilancePool
  , flushVigilanceCycle
  ) where

import Control.Lens
import Control.Monad (replicateM, replicateM_, when)
import Control.Monad.RWS (ask, tell)
import Control.Monad.State (modify)
import Control.Monad.Trans.Class (lift)
import Data.Generics.Labels ()
import Data.List (partition)
import Data.Maybe (maybeToList)
import Data.Text (Text)
import System.Random (RandomGen, uniform)

import Core.Card
  ( CardInstance
  , CoreCard
  , Identified (..)
  )
import Core.Logic.Monad (GameM (..), liftRandom)
import Core.Primitives (CardInstanceId)
import Core.State
  ( ActiveChallenge (..)
  , ActiveDefense (..)
  , CoreCardState (..)
  , GameEvent (..)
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

flipCardToDefense :: (RandomGen g) => ActiveChallenge -> GameM g ()
flipCardToDefense challenge = do
  currentDeck <- use (#coreState . #deck)
  case currentDeck of
    [] -> do
      performFatigueCycle
      flipCardToDefense challenge
    (top : rest) -> do
      currentDefense <- use (#coreState . #defending)
      case currentDefense of
        Nothing -> do
          modify $ #coreState . #deck .~ rest
          modify $ (#coreState . #defending) ?~ ActiveDefense challenge [top]
          tell [CardDefended challenge top]
        Just (ActiveDefense existingChallenge cards) ->
          Control.Monad.when (existingChallenge.id == challenge.id) $ do
            modify $ #coreState . #deck .~ rest
            modify $ (#coreState . #defending) ?~ ActiveDefense existingChallenge (top : cards)
            tell [CardDefended existingChallenge top]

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
