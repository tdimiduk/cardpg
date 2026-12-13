{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}

module Core.Logic.Exploration
  ( -- * Initialization
    initLocationRuntimeState
  , initClockDeckState
  , initWorldState

    -- * Queries
  , getActiveGoverningClock
  , isLocationUnguarded
  , getLocationChallengeModifier
  , isActionEnabled
  , getActionStrengthModifier
  , resolveEffectTarget

    -- * State Transitions
  , advanceTimeAndTriggerClocks
  , advanceTimeWithInterrupt
  , advanceTimeWithOptions
  , drawClockCard
  , applyClockEffect
  , applyClockEventEffects
  , setExitStatus
  , unblockExit
  , unlockFollowUpAction
  , setLightSource
  , extinguishLight
  , transitionViaExit
  , completeTravel
  , startTeamworkChallenge
  , contributeToTeamworkChallenge
  , contributeHandStrengthToTeamwork
  , clearTeamworkChallenge

    -- * Tasks
  , listAvailableTasks
  , findAvailableTask
  , mkChallengeFromTask
  , executeSimpleTask
  ) where

import Control.Lens (at, ix, (%~), (&), (.~), (?~), _Just)
import Control.Monad (when)
import Control.Monad.RWS (tell)
import Control.Monad.State (State, modify, state)
import Data.Generics.Labels ()
import Data.List (find, partition)
import Data.List.NonEmpty (NonEmpty, toList)
import Data.Map.Strict (Map)
import Data.Map.Strict qualified as Map
import Data.Maybe (fromMaybe)
import Data.Text (Text)
import Data.Text qualified as T
import System.Random (RandomGen, StdGen, uniform)

import Core.Card (CardInstance, ConsequenceCard (..), CoreCard (..), Identified (..), ItemCard (..))
import Core.Card.Exploration
  ( ChallengeModifier (..)
  , ClockConfig (..)
  , ClockDeckId (..)
  , ClockEffect (..)
  , ClockEventCard (..)
  , ClockEventId (..)
  , ExitStatus (..)
  , LocationCard (..)
  , LocationExit (..)
  , LocationId (..)
  , ModuleManifest (..)
  , ScenarioActor (..)
  , SetExitStatus (..)
  , TravelCard (..)
  , TravelRoute (..)
  )
import Core.DSL (toText)
import Core.Logic.Monad (GameM)
import Core.NonEmptyText (getRawText)
import Core.Primitives (CardInstanceId)
import Core.Rules (Rule (..))
import Core.Rules.Task (TaskDef (..))
import Core.State
  ( ActiveChallenge (..)
  , ActiveClockEffect (..)
  , ActorState (..)
  , AvailableTask (..)
  , ChallengeDomain (..)
  , ChallengeSource (..)
  , ClockDeckState (..)
  , CoreCardState (..)
  , Direction (..)
  , ExplorationEvent (..)
  , ExplorationFocus (..)
  , GameEvent (..)
  , LightSourceState (..)
  , LocationRuntimeState (..)
  , TableCard (..)
  , TableState (..)
  , TaskZone (..)
  , TeamworkProgress (..)
  , WorldState (..)
  )
import Core.Stats (Difficulty (..), ResourceType, getStat)
import Core.Time
  ( Duration (..)
  , ExpeditionTime (..)
  , TimeUnit (..)
  , clockTicksCrossed
  , toMinutes
  )
import Core.Util (shuffleListM)

--------------------------------------------------------------------------------
-- Initialization
--------------------------------------------------------------------------------

-- | Construct initial runtime state for a location from its static definition.
initLocationRuntimeState :: LocationCard -> LocationRuntimeState
initLocationRuntimeState loc =
  LocationRuntimeState
    { exitStatuses = maybe Map.empty (\es -> Map.fromList [(e.to, e.status) | e <- es]) loc.exits
    , activeEffects = []
    , enabledActions = []
    , modifiedStrengths = Map.empty
    , spawnedActors = []
    }

-- | Construct initial clock deck runtime state from configuration and cards.
initClockDeckState :: ClockConfig -> [ClockEventCard] -> ClockDeckState
initClockDeckState cfg cards =
  ClockDeckState
    { drawPile = cards
    , discardPile = []
    , tickInterval = cfg.tickInterval
    , accumulatedMinutes = 0
    }

-- | Initialize the full WorldState from a module manifest and loaded card collections.
initWorldState
  :: ModuleManifest
  -> [LocationCard]
  -> [TravelCard]
  -> [ClockEventCard]
  -> WorldState
initWorldState manifest locCards travelCardsList clockCards =
  let locMap = Map.fromList [(loc.id, loc) | loc <- locCards]
      trvMap = Map.fromList [(trv.id, trv) | trv <- travelCardsList]
      locStates =
        Map.fromList
          [ ( loc.id
            , initLocationRuntimeState loc
                & #spawnedActors
                  .~ maybe [] (map (\(a :: ScenarioActor) -> a.name)) (Map.lookup loc.id manifest.locationEncounters)
            )
          | loc <- locCards
          ]
      clockDeckStates =
        Map.fromList
          [ ( deckId
            , initClockDeckState cfg [c | c <- clockCards, c.clockDeck == deckId]
            )
          | (deckId, cfg) <- Map.toList manifest.clockConfigs
          ]
   in WorldState
        { moduleId = Just manifest.id
        , time = manifest.startingTime
        , focus = AtLocation manifest.startingLocation
        , locations = locMap
        , travelCards = trvMap
        , locationStates = locStates
        , clockDecks = clockDeckStates
        , lightState = LightSourceState Nothing
        , activeTeamworkChallenge = Nothing
        , locationEncounters = manifest.locationEncounters
        , actorTemplates = Map.empty
        }

--------------------------------------------------------------------------------
-- Queries
--------------------------------------------------------------------------------

-- | Look up the clock deck ID governing the party's current focus card.
getActiveGoverningClock :: WorldState -> Maybe ClockDeckId
getActiveGoverningClock ws = case ws.focus of
  AtLocation locId -> do
    loc <- Map.lookup locId ws.locations
    loc.governingClock
  OnTravel trvId _ -> do
    trv <- Map.lookup trvId ws.travelCards
    trv.governingClock

-- | Check if a location currently has an active "unguarded" clock effect.
isLocationUnguarded :: LocationId -> WorldState -> Bool
isLocationUnguarded locId ws =
  case Map.lookup locId ws.locationStates of
    Nothing -> False
    Just locSt -> any (\eff -> eff.effect.unguarded == Just True) locSt.activeEffects

-- | Calculate total active challenge strength modifiers on a location.
getLocationChallengeModifier :: LocationId -> Maybe ResourceType -> WorldState -> Int
getLocationChallengeModifier locId mColor ws =
  case Map.lookup locId ws.locationStates of
    Nothing -> 0
    Just locSt ->
      sum
        [ cm.strength
        | eff <- locSt.activeEffects
        , Just cm <- [eff.effect.challengeModifier]
        , case (cm.color, mColor) of
            (Nothing, _) -> True
            (Just c1, Just c2) -> c1 == c2
            (Just _, Nothing) -> False
        ]

-- | Check if a named follow-up action is unlocked at a location.
isActionEnabled :: LocationId -> Text -> WorldState -> Bool
isActionEnabled locId actionName ws =
  case Map.lookup locId ws.locationStates of
    Nothing -> False
    Just locSt -> actionName `elem` locSt.enabledActions

-- | Get any modifier to action strength unlocked by previous actions at a location.
getActionStrengthModifier :: LocationId -> Text -> WorldState -> Int
getActionStrengthModifier locId actionName ws =
  case Map.lookup locId ws.locationStates of
    Nothing -> 0
    Just locSt -> Map.findWithDefault 0 actionName locSt.modifiedStrengths

-- | Resolve target specifier (e.g. "current_zone" or specific LocationId) to a LocationId.
resolveEffectTarget :: Text -> WorldState -> Maybe LocationId
resolveEffectTarget targetText ws
  | targetText == "current_zone" || targetText == "current" =
      case ws.focus of
        AtLocation locId -> Just locId
        OnTravel trvId dir ->
          case Map.lookup trvId ws.travelCards of
            Just trv ->
              Just $ case dir of
                Forward -> trv.route.to
                Reverse -> trv.route.from
            Nothing -> Nothing
  | otherwise = Just (LocationId targetText)

--------------------------------------------------------------------------------
-- State Mutations & Transitions
--------------------------------------------------------------------------------

-- | Set or replenish the party's active light source.
setLightSource :: Text -> Int -> WorldState -> (WorldState, [ExplorationEvent])
setLightSource name mins ws =
  let ws' = ws & #lightState .~ LightSourceState (Just (name, mins))
   in (ws', [LightFuelDecreased (Just (name, mins))])

-- | Manually extinguish the active light source.
extinguishLight :: WorldState -> (WorldState, [ExplorationEvent])
extinguishLight ws =
  case ws.lightState.activeLight of
    Nothing -> (ws, [])
    Just (name, _) ->
      let ws' = ws & #lightState .~ LightSourceState Nothing
       in (ws', [LightFuelDecreased Nothing, LightExtinguished name])

-- | Consume minutes of light fuel, generating decrement and extinction events.
consumeLightFuel :: Int -> LightSourceState -> (LightSourceState, [ExplorationEvent])
consumeLightFuel deltaMins (LightSourceState mLight) = case mLight of
  Nothing -> (LightSourceState Nothing, [])
  Just (name, fuel) ->
    let remFuel = fuel - deltaMins
     in if remFuel <= 0
          then (LightSourceState Nothing, [LightFuelDecreased Nothing, LightExtinguished name])
          else (LightSourceState (Just (name, remFuel)), [LightFuelDecreased (Just (name, remFuel))])

-- | Update exit status from one location to another.
setExitStatus
  :: LocationId
  -> LocationId
  -> ExitStatus
  -> WorldState
  -> (WorldState, [ExplorationEvent])
setExitStatus fromLoc toLoc status ws =
  case ws.locationStates Map.!? fromLoc of
    Nothing -> (ws, [])
    Just _ ->
      let ws' = ws & #locationStates . at fromLoc . _Just . #exitStatuses . at toLoc ?~ status
       in (ws', [ExitStatusChanged fromLoc toLoc status])

-- | Unblock an exit from one location to another.
unblockExit :: LocationId -> LocationId -> WorldState -> (WorldState, [ExplorationEvent])
unblockExit fromLoc toLoc = setExitStatus fromLoc toLoc ExitOpen

-- | Record an enabled follow-up action and optional difficulty modifier on a location.
unlockFollowUpAction
  :: LocationId
  -> Text
  -> Maybe Int
  -> WorldState
  -> WorldState
unlockFollowUpAction locId actionName mModStrength ws =
  ws
    & #locationStates . Control.Lens.ix locId %~ \locSt ->
      locSt
        & #enabledActions
          %~ (\actions -> if actionName `elem` actions then actions else actions ++ [actionName])
        & #modifiedStrengths %~ maybe id (Map.insert actionName) mModStrength

-- | Remove expired timed effects across all location states.
expireTimedEffects
  :: Int
  -> Map LocationId LocationRuntimeState
  -> (Map LocationId LocationRuntimeState, [ExplorationEvent])
expireTimedEffects currentMins =
  Map.foldrWithKey
    ( \locId locSt (accStates, accEvs) ->
        let (retained, expired) =
              partition
                ( \eff ->
                    case eff.expiresAtMinute of
                      Just expM -> expM > currentMins
                      Nothing -> True
                )
                locSt.activeEffects
            expiredEvs = [ClockEffectExpired locId eff | eff <- expired]
            locSt' = locSt & #activeEffects .~ retained
         in (Map.insert locId locSt' accStates, accEvs ++ expiredEvs)
    )
    (Map.empty, [])

-- | Apply a single ClockEffect to the appropriate target location and world state.
applyClockEffectSingle
  :: ClockEffect
  -> Maybe ClockEventId
  -> WorldState
  -> (WorldState, [ExplorationEvent])
applyClockEffectSingle eff mCardId ws =
  let mTargetLocId = resolveEffectTarget eff.target ws
      currentMins = ws.time.totalMinutes
      mExpire = fmap (\dur -> currentMins + toMinutes dur) eff.duration

      -- 1. Extinguish light if requested
      (wsWithLight, lightEvs) =
        if eff.extinguishesLight
          then case ws.lightState.activeLight of
            Just (nm, _) ->
              ( ws & #lightState .~ LightSourceState Nothing
              , [LightFuelDecreased Nothing, LightExtinguished nm]
              )
            Nothing -> (ws, [])
          else (ws, [])

      -- 2. Apply to target location
      (wsFinal, locEvs) = case mTargetLocId of
        Nothing -> (wsWithLight, [])
        Just locId ->
          let curLocSt =
                fromMaybe
                  LocationRuntimeState
                    { exitStatuses = Map.empty
                    , activeEffects = []
                    , enabledActions = []
                    , modifiedStrengths = Map.empty
                    , spawnedActors = []
                    }
                  (wsWithLight.locationStates Map.!? locId)

              -- Set exit status mutation
              (curLocSt1, exitEvs) = case eff.setExitStatus of
                Just (SetExitStatus exitId newStatus) ->
                  ( curLocSt & #exitStatuses . at exitId ?~ newStatus
                  , [ExitStatusChanged locId exitId newStatus]
                  )
                Nothing -> (curLocSt, [])

              -- Spawn actors mutation
              (curLocSt2, spawnEvs) = case eff.spawnActors of
                Just actors ->
                  ( curLocSt1 & #spawnedActors %~ (++ actors)
                  , [ActorsSpawned locId actors]
                  )
                Nothing -> (curLocSt1, [])

              -- Record active effect
              activeEff =
                ActiveClockEffect
                  { effect = eff
                  , expiresAtMinute = mExpire
                  , sourceCard = mCardId
                  }
              curLocSt3 = curLocSt2 & #activeEffects %~ (++ [activeEff])

              appliedEv = [ClockEffectApplied locId eff]

              hazardEv = case eff.hazard of
                Just hDef -> [ClockHazardTriggered locId hDef]
                Nothing -> []

              wsUpdated = wsWithLight & #locationStates . at locId ?~ curLocSt3
           in ( wsUpdated
              , exitEvs ++ spawnEvs ++ appliedEv ++ hazardEv
              )
   in (wsFinal, lightEvs ++ locEvs)

-- | Explicitly apply a clock effect targeted to a location.
applyClockEffect
  :: LocationId
  -> ClockEffect
  -> Maybe ClockEventId
  -> WorldState
  -> (WorldState, [ExplorationEvent])
applyClockEffect locId eff = applyClockEffectSingle (eff & #target .~ locId.unLocationId)

-- | Apply all structured effects from a drawn clock card.
applyClockEventEffects :: ClockEventCard -> WorldState -> (WorldState, [ExplorationEvent])
applyClockEventEffects card ws =
  foldl'
    ( \(curWs, curEvs) eff ->
        let (nextWs, newEvs) = applyClockEffectSingle eff (Just card.id) curWs
         in (nextWs, curEvs ++ newEvs)
    )
    (ws, [])
    card.effects

-- | Draw a clock card from a clock deck, reshuffling discard pile if draw pile is empty.
drawClockCard
  :: ClockDeckId
  -> WorldState
  -> State StdGen (WorldState, Maybe ClockEventCard, [ExplorationEvent])
drawClockCard cid ws = case ws.clockDecks Map.!? cid of
  Nothing -> pure (ws, Nothing, [])
  Just deckSt -> case deckSt.drawPile of
    (c : cs) -> do
      let ws' =
            ws
              & #clockDecks . Control.Lens.ix cid
                %~ ( \st ->
                       st
                         & #drawPile .~ cs
                         & #discardPile %~ (c :)
                   )
      pure (ws', Just c, [ClockCardDrawn cid c])
    [] -> case deckSt.discardPile of
      [] -> pure (ws, Nothing, [])
      discards -> do
        shuffled <- shuffleListM discards
        case shuffled of
          [] -> pure (ws, Nothing, [])
          (c : cs) -> do
            let ws' =
                  ws
                    & #clockDecks . Control.Lens.ix cid
                      %~ ( \st ->
                             st
                               & #drawPile .~ cs
                               & #discardPile .~ [c]
                         )
            pure (ws', Just c, [ClockDeckShuffled cid, ClockCardDrawn cid c])

-- | Traverse an exit, either transitioning directly room-to-room or moving onto a TravelCard edge.
transitionViaExit
  :: LocationExit
  -> WorldState
  -> Either Text (WorldState, [ExplorationEvent], Duration)
transitionViaExit exit ws = case ws.focus of
  OnTravel _ _ -> Left "Cannot traverse exit while already traveling"
  AtLocation fromLocId ->
    case Map.lookup fromLocId ws.locationStates of
      Nothing -> Left "Current location not found in world state"
      Just locSt ->
        let status = Map.findWithDefault exit.status exit.to locSt.exitStatuses
         in if status == ExitBlocked
              then Left "Exit is blocked"
              else case exit.viaTravel of
                Nothing ->
                  case Map.lookup exit.to ws.locations of
                    Nothing -> Left "Target location does not exist"
                    Just targetLoc ->
                      let newFocus = AtLocation exit.to
                          ws' = ws & #focus .~ newFocus
                          evs = [PartyMoved ws.focus newFocus]
                       in Right (ws', evs, targetLoc.baseTime)
                Just trvId ->
                  case Map.lookup trvId ws.travelCards of
                    Nothing -> Left "Travel card not found"
                    Just trv ->
                      let dir =
                            if trv.route.from == fromLocId
                              then Forward
                              else Reverse
                          newFocus = OnTravel trvId dir
                          ws' = ws & #focus .~ newFocus
                          evs = [PartyMoved ws.focus newFocus]
                       in Right (ws', evs, Duration 0 Minute)

-- | Complete a travel edge and arrive at the destination location.
completeTravel :: WorldState -> Either Text (WorldState, [ExplorationEvent])
completeTravel ws = case ws.focus of
  AtLocation _ -> Left "Party is not currently traveling"
  OnTravel trvId dir ->
    case Map.lookup trvId ws.travelCards of
      Nothing -> Left "Travel card not found"
      Just trv ->
        let destId = case dir of
              Forward -> trv.route.to
              Reverse -> trv.route.from
            newFocus = AtLocation destId
            ws' = ws & #focus .~ newFocus
            evs = [PartyMoved ws.focus newFocus]
         in Right (ws', evs)

-- | Apply scheduled boundary ticks, optionally firing EffortCycleFlush and drawing clock cards.
applyScheduledTicks
  :: Bool
  -> Int
  -> Maybe ClockDeckId
  -> WorldState
  -> State StdGen (WorldState, [ExplorationEvent])
applyScheduledTicks emitEffortFlush count mGovClock startWs =
  go count startWs []
  where
    go n curWs accEvs
      | n <= 0 = pure (curWs, accEvs)
      | otherwise = do
          let flushEv = [EffortCycleFlushed | emitEffortFlush]
          case mGovClock of
            Nothing ->
              go (n - 1) curWs (accEvs ++ flushEv)
            Just cid -> do
              (wsAfterDraw, mCard, drawEvs) <- drawClockCard cid curWs
              case mCard of
                Nothing ->
                  go (n - 1) wsAfterDraw (accEvs ++ flushEv ++ drawEvs)
                Just card -> do
                  let (wsAfterEffects, effEvs) = applyClockEventEffects card wsAfterDraw
                  go (n - 1) wsAfterEffects (accEvs ++ flushEv ++ drawEvs ++ effEvs)

-- | Advance expedition time with explicit control over EffortCycleFlush (Vigilance module)
-- and explicit interrupt clock triggers.
advanceTimeWithOptions
  :: Bool
  -> Duration
  -> [Text]
  -> Maybe ClockDeckId
  -> WorldState
  -> State StdGen (WorldState, [ExplorationEvent])
advanceTimeWithOptions emitEffortFlush delta tags mExplicitInterrupt ws = do
  let m_start = ws.time.totalMinutes
      durMins = toMinutes delta
      m_end = m_start + durMins
      newTime = ExpeditionTime m_end

  -- 1. Advance time
  let timeEv = [TimeAdvanced delta newTime]

  -- 2. Decrement light fuel
  let (lightSt', lightEvs) = consumeLightFuel durMins ws.lightState

  -- 3. Expire timed clock effects
  let (locStates', expiredEvs) = expireTimedEffects m_end ws.locationStates

  let ws1 =
        ws
          & #time .~ newTime
          & #lightState .~ lightSt'
          & #locationStates .~ locStates'

  -- 4. Immediate clock draw (Loud or explicit interrupt)
  let isLoud = any (\t -> t `elem` ["Loud", "[Loud]", "loud", "[loud]"]) tags
  let mImmediateClock = case mExplicitInterrupt of
        Just cid -> Just cid
        Nothing -> if isLoud then getActiveGoverningClock ws1 else Nothing

  (ws2, immediateEvs) <- case mImmediateClock of
    Just cid -> do
      (wsAfterDraw, mCard, drawEvs) <- drawClockCard cid ws1
      case mCard of
        Nothing -> pure (wsAfterDraw, drawEvs)
        Just card -> do
          let (wsAfterEffects, effEvs) = applyClockEventEffects card wsAfterDraw
          pure (wsAfterEffects, drawEvs ++ effEvs)
    Nothing -> pure (ws1, [])

  -- 5. Scheduled clock ticks & optional EffortCycleFlush across boundary ticks
  let mGovClock = getActiveGoverningClock ws2
  let tickInterval = case mGovClock of
        Just cid -> case Map.lookup cid ws2.clockDecks of
          Just cSt -> cSt.tickInterval
          Nothing -> Duration 30 Minute
        Nothing -> Duration 30 Minute

  let ticksCrossed = clockTicksCrossed (ExpeditionTime m_start) delta tickInterval

  (wsFinal, scheduledEvs) <- applyScheduledTicks emitEffortFlush ticksCrossed mGovClock ws2

  let allEvents = timeEv ++ lightEvs ++ expiredEvs ++ immediateEvs ++ scheduledEvs
  pure (wsFinal, allEvents)

-- | Advance expedition time with support for explicit interrupt clock triggers (emitting EffortCycleFlushed).
advanceTimeWithInterrupt
  :: Duration
  -> [Text]
  -> Maybe ClockDeckId
  -> WorldState
  -> State StdGen (WorldState, [ExplorationEvent])
advanceTimeWithInterrupt = advanceTimeWithOptions True

-- | Pure state transition advancing expedition time, updating fuel/timed effects,
-- and triggering Loud interrupts and scheduled clock ticks.
advanceTimeAndTriggerClocks
  :: Duration
  -> [Text]
  -> WorldState
  -> State StdGen (WorldState, [ExplorationEvent])
advanceTimeAndTriggerClocks delta tags = advanceTimeWithInterrupt delta tags Nothing

-- | Initialize or register a shared teamwork challenge on the WorldState.
startTeamworkChallenge :: ActiveChallenge -> WorldState -> WorldState
startTeamworkChallenge ch ws =
  let tp =
        TeamworkProgress
          { activeChallenge = ch
          , totalStrengthContributed = 0
          , totalCardsFlipped = 0
          , totalFlipTimeAdded = Duration 0 Minute
          , participatingActors = []
          }
   in ws & #activeTeamworkChallenge ?~ tp

-- | Clear any active teamwork challenge on the WorldState.
clearTeamworkChallenge :: WorldState -> WorldState
clearTeamworkChallenge ws = ws & #activeTeamworkChallenge .~ Nothing

-- | Record card flips contributed by an actor toward the active teamwork challenge.
-- Returns updated WorldState, whether the challenge strength target has been reached,
-- and any additional time accumulated from timePerFlip.
contributeToTeamworkChallenge
  :: Text
  -> [CardInstance CoreCard]
  -> WorldState
  -> (WorldState, Bool, Duration)
contributeToTeamworkChallenge actorName flippedCards ws =
  case ws.activeTeamworkChallenge of
    Nothing -> (ws, False, Duration 0 Minute)
    Just tp ->
      let ch = tp.activeChallenge
          color = ch.challengeColor
          addedStr = sum [getStat color c.content.stats | c <- flippedCards]
          numCards = length flippedCards
          extraMins = numCards * maybe 0 toMinutes ch.timePerFlip
          extraDur = Duration extraMins Minute
          currentExtra = toMinutes tp.totalFlipTimeAdded
          newTotalExtra = Duration (currentExtra + extraMins) Minute

          newStrength = tp.totalStrengthContributed + addedStr
          newCardsFlipped = tp.totalCardsFlipped + numCards
          newActors =
            if actorName `elem` tp.participatingActors
              then tp.participatingActors
              else tp.participatingActors ++ [actorName]

          ws' =
            ws
              & #activeTeamworkChallenge . _Just
                %~ ( \t ->
                       t
                         & #totalStrengthContributed .~ newStrength
                         & #totalCardsFlipped .~ newCardsFlipped
                         & #totalFlipTimeAdded .~ newTotalExtra
                         & #participatingActors .~ newActors
                   )
          isComplete = newStrength >= ch.challengeStrength
       in (ws', isComplete, extraDur)

-- | Record hand/stack strength contributed by an actor toward the active teamwork challenge
-- without incrementing flipped-card count or flip time.
contributeHandStrengthToTeamwork
  :: Text
  -> Int
  -> WorldState
  -> (WorldState, Bool)
contributeHandStrengthToTeamwork actorName addedStr ws =
  case ws.activeTeamworkChallenge of
    Nothing -> (ws, False)
    Just tp ->
      let ch = tp.activeChallenge
          newStrength = tp.totalStrengthContributed + addedStr
          newActors =
            if actorName `elem` tp.participatingActors
              then tp.participatingActors
              else tp.participatingActors ++ [actorName]
          ws' =
            ws
              & #activeTeamworkChallenge . _Just
                %~ ( \t ->
                       t
                         & #totalStrengthContributed .~ newStrength
                         & #participatingActors .~ newActors
                   )
          isComplete = newStrength >= ch.challengeStrength
       in (ws', isComplete)

--------------------------------------------------------------------------------
-- Tasks (Adventuring Time)
--------------------------------------------------------------------------------

extractRuleTasks :: CardInstanceId -> Text -> TaskZone -> Maybe (NonEmpty Rule) -> [AvailableTask]
extractRuleTasks cid cardName zone mRules =
  let ruleList = maybe [] toList mRules
      taskDefs = [td | RuleTask td <- ruleList]
   in [ AvailableTask
          { sourceCardId = cid
          , sourceCardName = cardName
          , sourceZone = zone
          , taskIndex = idx
          , taskDef = td
          }
      | (idx, td) <- zip [0 ..] taskDefs
      ]

-- | List all Task: abilities available to an actor across Table Cards (Items & Consequences),
-- Deck, and Expended Pile.
listAvailableTasks :: ActorState -> [AvailableTask]
listAvailableTasks actor =
  let assetTasks =
        concat
          [ case card.content of
              TCItem item -> extractRuleTasks card.id (getRawText item.name) TaskZoneTableAsset item.rules
              _ -> []
          | (_, (card, _)) <- Map.toList actor.tableState.assets
          ]
      conseqTasks =
        concat
          [ extractRuleTasks c.id (getRawText c.content.name) TaskZoneConsequence c.content.rules
          | c <- actor.tableState.consequences
          ]
      deckTasks =
        concat
          [ extractRuleTasks c.id (getRawText c.content.name) TaskZoneDeck c.content.rules
          | c <- actor.coreState.deck
          ]
      expendedTasks =
        concat
          [ extractRuleTasks c.id (getRawText c.content.name) TaskZoneExpended c.content.rules
          | c <- actor.coreState.expended
          ]
   in assetTasks ++ conseqTasks ++ deckTasks ++ expendedTasks

-- | Look up a specific AvailableTask on an actor by source card ID and task index.
findAvailableTask :: CardInstanceId -> Int -> ActorState -> Maybe AvailableTask
findAvailableTask cid idx actor =
  find (\t -> t.sourceCardId == cid && t.taskIndex == idx) (listAvailableTasks actor)

-- | Construct an ActiveChallenge for a Task that specifies a Color & Strength Check.
mkChallengeFromTask :: (RandomGen g) => AvailableTask -> State g (Maybe ActiveChallenge)
mkChallengeFromTask avail = case avail.taskDef.check of
  Nothing -> pure Nothing
  Just (Difficulty color strength) -> do
    cid <- state uniform
    let label = getRawText avail.taskDef.name <> " (" <> avail.sourceCardName <> ")"
        desc = Just (toText avail.taskDef.effect)
    pure $
      Just
        ActiveChallenge
          { id = cid
          , source = CSAdHoc label desc
          , challengeStrength = strength
          , challengeColor = color
          , challengeDomain = PhysicalLabor ["Task"]
          , consequencePool = Nothing
          , timePerFlip = Nothing
          , target = Nothing
          }

-- | Execute a non-challenge Task (e.g., Fatigue's Sleep/Light Rest).
-- If the effect text removes the card ("remove this"), removes the source card from its zone.
executeSimpleTask :: AvailableTask -> GameM g ()
executeSimpleTask avail = do
  let effLower = T.toLower (toText avail.taskDef.effect)
      removesSelf = "remove this" `T.isInfixOf` effLower
      label = getRawText avail.taskDef.name <> " (" <> avail.sourceCardName <> ")"
  when removesSelf $ case avail.sourceZone of
    TaskZoneDeck -> do
      modify $ #coreState . #deck %~ filter (\c -> c.id /= avail.sourceCardId)
      tell [StatusRemoved avail.sourceCardName "deck"]
    TaskZoneExpended -> do
      modify $ #coreState . #expended %~ filter (\c -> c.id /= avail.sourceCardId)
      tell [StatusRemoved avail.sourceCardName "expended"]
    TaskZoneConsequence -> do
      modify $ #tableState . #consequences %~ filter (\c -> c.id /= avail.sourceCardId)
      tell [ConsequenceRemoved avail.sourceCardName]
    TaskZoneTableAsset -> pure ()
  tell [TaskInitiated label Nothing]
