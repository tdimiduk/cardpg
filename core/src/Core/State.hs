{-# LANGUAGE LambdaCase #-}

module Core.State where

import Control.Applicative ((<|>))
import Data.Aeson (FromJSON (..), Value (..), genericParseJSON, withObject, (.!=), (.:), (.:?))
import Data.Aeson.KeyMap qualified as KM
import Data.Aeson.TH (deriveJSON, deriveToJSON)
import Data.List.NonEmpty (NonEmpty, toList)
import Data.Map.Strict (Map)
import Data.Map.Strict qualified as M
import Data.Maybe (isJust)
import Data.Text (Text)
import GHC.Generics (Generic)

import Core.Card
  ( CardInstance
  , ConsequenceCard
  , CoreCard
  , ItemCard (..)
  , Keyword
  , NatureCard (..)
  , SeverityTable
  , TalentCard (..)
  )
import Core.Card.Exploration
  ( ChallengeDef
  , ClockDeckId
  , ClockEffect
  , ClockEventCard
  , ClockEventId
  , ExitStatus
  , LocationCard
  , LocationId
  , ModuleId
  , ScenarioActor
  , TravelCard
  , TravelId
  )
import Core.Json (cardpgJsonDef)
import Core.NonEmptyText (NonEmptyText)
import Core.Primitives
  ( ActorId (..)
  , CardInstanceId (..)
  , CardLocation
  , ChallengeId (..)
  , EquipSlot (..)
  , Identified (..)
  , TargetId (..)
  )
import Core.RichText (RichText)
import Core.Rules (Rule)
import Core.Rules.Action (ActionDef)
import Core.Rules.Task (TaskDef)
import Core.Stats
  ( ResourceType
  , Stats (..)
  )
import Core.Time (Duration, ExpeditionTime)

data ChallengeResolutionDetails = ChallengeResolutionDetails
  { values :: Stats Int
  -- ^ Raw per-color sum across all committed/played/flipped cards
  , handContribution :: Int
  -- ^ Color total from direct hand cards
  , stackContribution :: Int
  -- ^ Strength contributed by played Defend/Approach stack (0 if none)
  , flippedContribution :: Int
  -- ^ Color total from deck-flipped cards
  , totalStrength :: Int
  -- ^ handContribution + stackContribution + flippedContribution
  , shortfall :: Int
  -- ^ max 0 (challengeStrength - totalStrength)
  , isMet :: Bool
  -- ^ totalStrength >= challengeStrength
  , flippedCount :: Int
  -- ^ Number of cards flipped from deck
  , severity :: Int
  -- ^ Resulting Consequence Severity after applying active SeverityTable (0 = None)
  , activeSeverityTable :: SeverityTable
  -- ^ The SeverityTable applied to flippedCount
  , severityTableSource :: Maybe Text
  -- ^ Name of the Table Card providing the SeverityTable, or Nothing for Default
  }
  deriving stock (Show, Eq, Generic)

$(deriveJSON cardpgJsonDef ''ChallengeResolutionDetails)

data TableCard
  = TCItem ItemCard
  | TCNature NatureCard
  | TCTalent TalentCard
  deriving stock (Show, Eq, Generic)

$(deriveJSON cardpgJsonDef ''TableCard)

data CorePlayState
  = Ongoing -- Persistent effect on self
  | AttachedTo TargetId -- Buff/Debuff on Target (Actor/Token UUID)
  deriving stock (Show, Eq, Generic)

$(deriveJSON cardpgJsonDef ''CorePlayState)

data CardStack = CardStack
  { actionCard :: CardInstance CoreCard
  , resources :: [CardInstance CoreCard]
  }
  deriving stock (Show, Eq, Generic)

$(deriveJSON cardpgJsonDef ''CardStack)

data NarrativeStack = NarrativeStack
  { cards :: NonEmpty (CardInstance CoreCard)
  , color :: ResourceType
  }
  deriving stock (Show, Eq, Generic)

$(deriveJSON cardpgJsonDef ''NarrativeStack)

data ExplorationIntent
  = IntentAction Int
  | IntentPace Int
  | IntentTraverseExit LocationId
  | IntentPass
  deriving stock (Show, Eq, Ord, Generic)

$(deriveJSON cardpgJsonDef ''ExplorationIntent)

data TableActionStack = TableActionStack
  { tableCardId :: CardInstanceId
  , tableCardName :: Text
  , actionIndex :: Int
  , actionDef :: ActionDef
  , resources :: [CardInstance CoreCard]
  }
  deriving stock (Show, Eq, Generic)

$(deriveJSON cardpgJsonDef ''TableActionStack)

data PlannedAction
  = PStandard CardStack (Maybe ActorId)
  | PTableAction TableActionStack (Maybe ActorId)
  | PNarrative NarrativeStack (Maybe ActorId)
  | PPass
  | PExploration ExplorationIntent
  | PRedacted Int
  deriving stock (Show, Eq, Generic)

$(deriveToJSON cardpgJsonDef ''PlannedAction)

instance FromJSON PlannedAction where
  parseJSON v@(Object o) = case KM.lookup "tag" o of
    Just (String "PStandard") ->
      genericParseJSON cardpgJsonDef v
        <|> (PStandard <$> (o .: "contents") <*> pure Nothing)
    Just (String "PNarrative") ->
      genericParseJSON cardpgJsonDef v
        <|> (PNarrative <$> (o .: "contents") <*> pure Nothing)
    _ -> genericParseJSON cardpgJsonDef v
  parseJSON v = genericParseJSON cardpgJsonDef v

plannedActionCards :: PlannedAction -> [CardInstance CoreCard]
plannedActionCards (PStandard (CardStack ac res) _) = ac : res
plannedActionCards (PTableAction tas _) = tas.resources
plannedActionCards (PNarrative (NarrativeStack cs _) _) = toList cs
plannedActionCards PPass = []
plannedActionCards (PExploration _) = []
plannedActionCards (PRedacted _) = []

plannedActionTarget :: PlannedAction -> Maybe ActorId
plannedActionTarget (PStandard _ tgt) = tgt
plannedActionTarget (PTableAction _ tgt) = tgt
plannedActionTarget (PNarrative _ tgt) = tgt
plannedActionTarget _ = Nothing

defaultHandLimit :: Int
defaultHandLimit = 6

data ChallengeSource
  = CSAdHoc {name :: Text, description :: Maybe Text}
  | CSCard CardInstanceId
  deriving stock (Show, Eq, Generic)

$(deriveJSON cardpgJsonDef ''ChallengeSource)

data ChallengeDomain
  = CombatTrauma
  | PhysicalLabor [Text]
  | EnvironmentalHazard [Text]
  deriving stock (Show, Eq, Generic)

$(deriveJSON cardpgJsonDef ''ChallengeDomain)

data ActiveChallenge = ActiveChallenge
  { id :: ChallengeId
  , source :: ChallengeSource
  , challengeStrength :: Int
  , challengeColor :: ResourceType
  , challengeDomain :: ChallengeDomain
  , consequencePool :: Maybe (NonEmpty Text)
  , timePerFlip :: Maybe Duration
  , target :: Maybe ActorId
  }
  deriving stock (Show, Eq, Generic)

$(deriveToJSON cardpgJsonDef ''ActiveChallenge)

instance FromJSON ActiveChallenge where
  parseJSON = withObject "ActiveChallenge" $ \o -> do
    cid <- o .: "id"
    src <- o .: "source"
    str <- o .: "challengeStrength"
    col <- o .: "challengeColor"
    dom <- o .:? "challengeDomain" .!= CombatTrauma
    pool <- o .:? "consequencePool"
    tpf <- o .:? "timePerFlip" <|> o .:? "timePerImpact"
    tgt <- o .:? "target"
    pure $ ActiveChallenge cid src str col dom pool tpf tgt

mkActiveChallenge :: ChallengeId -> ChallengeSource -> Int -> ResourceType -> ActiveChallenge
mkActiveChallenge cid src str col =
  ActiveChallenge
    { id = cid
    , source = src
    , challengeStrength = str
    , challengeColor = col
    , challengeDomain = CombatTrauma
    , consequencePool = Nothing
    , timePerFlip = Nothing
    , target = Nothing
    }

data RevealedEffect
  = REPass
  | REChallenge ActiveChallenge
  | RETableAction TableActionStack (Maybe ActorId)
  | REDiverted
  | REInvalid Text
  deriving stock (Show, Eq, Generic)

$(deriveJSON cardpgJsonDef ''RevealedEffect)

data DivertDecision
  = DivertKeep
  | DivertToDefense
  | DivertRedacted
  deriving stock (Show, Eq, Ord, Generic)

$(deriveJSON cardpgJsonDef ''DivertDecision)

data ActiveChallengeResolution = ActiveChallengeResolution
  { activeChallenge :: ActiveChallenge
  , handCards :: [CardInstance CoreCard]
  -- ^ Hand cards committed directly for their Color value (no Cost)
  , playedStack :: Maybe CardStack
  -- ^ Optional single Defend or Approach stack (actionCard + Cost resources)
  , flippedCards :: [CardInstance CoreCard]
  -- ^ Cards flipped from the deck because hand + stack fell short
  , drawnCount :: Int
  -- ^ Number of cards drawn during Adventuring "Form Your Hand" (0..4)
  , handFormed :: Bool
  -- ^ True once "Stop Drawing" is chosen, 4 cards drawn, or cards committed/flipped
  }
  deriving stock (Show, Eq, Generic)

$(deriveToJSON cardpgJsonDef ''ActiveChallengeResolution)

instance FromJSON ActiveChallengeResolution where
  parseJSON = withObject "ActiveChallengeResolution" $ \o -> do
    activeChallenge <- o .: "activeChallenge"
    handCards <- o .:? "handCards" .!= []
    playedStack <- o .:? "playedStack"
    flippedCards <- o .:? "flippedCards" .!= []
    drawnCount <- o .:? "drawnCount" .!= 0
    handFormed <- o .:? "handFormed" .!= True
    pure ActiveChallengeResolution{..}

mkChallengeResolution :: ActiveChallenge -> ActiveChallengeResolution
mkChallengeResolution ch =
  ActiveChallengeResolution
    { activeChallenge = ch
    , handCards = []
    , playedStack = Nothing
    , flippedCards = []
    , drawnCount = 0
    , handFormed = True
    }

resolutionAllCards :: ActiveChallengeResolution -> [CardInstance CoreCard]
resolutionAllCards res =
  res.handCards
    ++ maybe [] (\s -> s.actionCard : s.resources) res.playedStack
    ++ res.flippedCards

data CoreCardState = CoreCardState
  { deck :: [CardInstance CoreCard] -- Top is head
  , hand :: [CardInstance CoreCard] -- User-defined order
  , expended :: [CardInstance CoreCard] -- Top is head (most recently expended)
  , planned :: Maybe PlannedAction
  , defending :: Map ChallengeId ActiveChallengeResolution -- Per-threat active challenge resolutions
  , divertedPool :: [CardInstance CoreCard] -- Temporary cards from a diverted stack (usable alongside hand for defense; expended in Cleanup)
  , divertChoice :: Maybe DivertDecision -- Simultaneous Divert choice during Crisis Divert phase
  , defenseAllocationLocked :: Bool -- True once hand/diverted allocation is locked across all threats for deck flips
  , inPlay :: Map CardInstanceId (CardInstance CoreCard, CorePlayState) -- Buffs, Stances, Attached effects
  , revealed :: Maybe RevealedEffect
  , vigilanceDial :: Int
  , vigilancePool :: [CardInstance CoreCard]
  , readiedCard :: Maybe (CardInstance CoreCard)
  , committedVigilance :: Bool
  , surprised :: Bool
  }
  deriving stock (Show, Eq, Generic)

$(deriveToJSON cardpgJsonDef ''CoreCardState)

instance FromJSON CoreCardState where
  parseJSON = withObject "CoreCardState" $ \o -> do
    deck <- o .: "deck"
    hand <- o .: "hand"
    expended <- o .: "expended" <|> o .: "discard"
    planned <- o .:? "planned"
    mDefVal <- o .:? "defending"
    defending <- case mDefVal of
      Nothing -> pure M.empty
      Just Null -> pure M.empty
      Just v@(Object obj)
        | KM.member "activeChallenge" obj -> do
            res <- parseJSON v
            pure $ M.singleton res.activeChallenge.id res
      Just v -> parseJSON v
    divertedPool <- o .:? "divertedPool" .!= []
    divertChoice <- o .:? "divertChoice"
    defenseAllocationLocked <- o .:? "defenseAllocationLocked" .!= False
    inPlay <- o .:? "inPlay" .!= M.empty
    revealed <- o .:? "revealed"
    vigilanceDial <- o .:? "vigilanceDial" .!= 2
    vigilancePool <- o .:? "vigilancePool" .!= []
    readiedCard <- o .:? "readiedCard"
    committedVigilance <- o .:? "committedVigilance" .!= False
    surprised <- o .:? "surprised" .!= False
    pure CoreCardState{..}

emptyCoreCardState :: CoreCardState
emptyCoreCardState =
  CoreCardState
    { deck = []
    , hand = []
    , expended = []
    , planned = Nothing
    , defending = M.empty
    , divertedPool = []
    , divertChoice = Nothing
    , defenseAllocationLocked = False
    , inPlay = M.empty
    , revealed = Nothing
    , vigilanceDial = 2
    , vigilancePool = []
    , readiedCard = Nothing
    , committedVigilance = False
    , surprised = False
    }

data TableState = TableState
  { assets :: Map CardInstanceId (CardInstance TableCard, AssetState)
  , consequences :: [CardInstance ConsequenceCard]
  }
  deriving stock (Show, Eq, Generic)

data AssetState
  = InCollection -- Passive / Stored / Sideboard
  | Equipped EquipSlot -- Active Item
  | Stashed -- Carried but inactive Item
  | Trait -- Innate (Nature/Talent)
  | Condition -- Injury/Status on Table relative to Actor
  deriving stock (Show, Eq, Generic)

$(deriveJSON cardpgJsonDef ''AssetState)

$(deriveJSON cardpgJsonDef ''TableState)

data MapMode = MapModeGrid | MapModeRank
  deriving stock (Show, Eq, Ord, Generic)

$(deriveJSON cardpgJsonDef ''MapMode)

data BattleRank = FrontRank | BackRank
  deriving stock (Show, Eq, Ord, Generic)

$(deriveJSON cardpgJsonDef ''BattleRank)

data SpatialState = SpatialState
  { posX :: Int
  , posY :: Int
  , size :: Int
  , mapId :: Maybe Text
  , rank :: Maybe BattleRank
  }
  deriving stock (Show, Eq, Generic)

$(deriveJSON cardpgJsonDef ''SpatialState)

-- | The Authoritative State Container
data ActorState = ActorState
  { name :: Text
  , actorType :: Text
  , coreState :: CoreCardState -- Handles Core Cards (Deck/Hand/Discard)
  , tableState :: TableState -- Handles Table Cards (Equipment/Conditions)
  , spatial :: SpatialState
  , plannedMove :: Maybe (Int, Int)
  , plannedRank :: Maybe (BattleRank, CardInstance CoreCard)
  }
  deriving stock (Show, Eq, Generic)

$(deriveJSON cardpgJsonDef ''ActorState)

data IllegalActionDetails = IllegalActionDetails
  { planned :: Maybe PlannedAction
  , reason :: Maybe Text
  }
  deriving stock (Show, Eq, Generic)

$(deriveJSON cardpgJsonDef ''IllegalActionDetails)

data GameEvent
  = CardsCreated [CardInstance CoreCard]
  | DeckShuffled
  | CardDrawn (CardInstance CoreCard)
  | HandCardsCommitted ActiveChallenge [CardInstance CoreCard]
  | ChallengeStackPlayed ActiveChallenge CardStack
  | CardFlippedForChallenge ActiveChallenge (CardInstance CoreCard)
  | MovePlanned (Int, Int)
  | ActorMoved (Int, Int)
  | RankMovePlanned BattleRank
  | ActorRankMoved BattleRank
  | ActionPlanned PlannedAction
  | PlanCanceled PlannedAction
  | ActionRevealed PlannedAction RevealedEffect
  | ChallengeResolved ActiveChallengeResolution ChallengeResolutionDetails
  | IllegalAction IllegalActionDetails
  | -- | Type, Destination
    StatusAdded Text CardLocation
  | -- | Type, Destination
    StatusRemoved Text Text
  | -- | Severity
    ConsequenceAdded (CardInstance ConsequenceCard)
  | -- | Card ID/Name
    ConsequenceRemoved Text
  | -- | Round number
    RoundStarted Int
  | -- | Vigilance Dial changed
    VigilanceDialSet Int
  | -- | Readied Card selected or cleared
    CardReadied (Maybe (CardInstance CoreCard))
  | -- | Vigilance committed to Hand
    VigilanceCommitted
  | -- | Vigilance flushed and refilled
    VigilanceFlushed
  | -- | Adventuring Form Hand: drew 1 card (card, new drawnCount)
    HandFormedDraw ActiveChallenge (CardInstance CoreCard) Int
  | -- | Adventuring Form Hand: stopped drawing (final drawnCount)
    HandFormingStopped ActiveChallenge Int
  | -- | Adventuring Bail Out: abandoned challenge (flippedCount)
    ChallengeBailedOut ActiveChallenge Int
  | -- | Adventuring Task initiated (task label, optional challenge)
    TaskInitiated Text (Maybe ActiveChallenge)
  | -- | Simultaneous Crisis Divert decision recorded
    DivertDecisionMade DivertDecision
  | -- | Committed stack diverted into temporary defense pool
    ActionDiverted PlannedAction [CardInstance CoreCard]
  | -- | Multi-threat defense allocation locked before deck flips
    DefenseAllocationLocked
  deriving stock (Show, Eq, Generic)

$(deriveJSON cardpgJsonDef ''GameEvent)

data GameEnv = GameEnv
  { fatigueCardTemplate :: CoreCard
  , statusCardTemplates :: Map Text CoreCard
  , consequenceCardTemplates :: Map Text ConsequenceCard
  }
  deriving stock (Show, Eq, Generic)

$(deriveJSON cardpgJsonDef ''GameEnv)

--------------------------------------------------------------------------------
-- Exploration & World State
--------------------------------------------------------------------------------

data Direction = Forward | Reverse
  deriving stock (Show, Eq, Ord, Generic, Enum, Bounded)

$(deriveJSON cardpgJsonDef ''Direction)

data ExplorationFocus
  = AtLocation LocationId
  | OnTravel TravelId Direction
  deriving stock (Show, Eq, Generic)

$(deriveJSON cardpgJsonDef ''ExplorationFocus)

data ActiveClockEffect = ActiveClockEffect
  { effect :: ClockEffect
  , expiresAtMinute :: Maybe Int
  , sourceCard :: Maybe ClockEventId
  }
  deriving stock (Show, Eq, Generic)

$(deriveJSON cardpgJsonDef ''ActiveClockEffect)

data LocationRuntimeState = LocationRuntimeState
  { exitStatuses :: Map LocationId ExitStatus
  , activeEffects :: [ActiveClockEffect]
  , enabledActions :: [Text]
  , modifiedStrengths :: Map Text Int
  , spawnedActors :: [Text]
  }
  deriving stock (Show, Eq, Generic)

$(deriveJSON cardpgJsonDef ''LocationRuntimeState)

data ClockDeckState = ClockDeckState
  { drawPile :: [ClockEventCard]
  , discardPile :: [ClockEventCard]
  , tickInterval :: Duration
  , accumulatedMinutes :: Int
  }
  deriving stock (Show, Eq, Generic)

$(deriveJSON cardpgJsonDef ''ClockDeckState)

newtype LightSourceState = LightSourceState
  { activeLight :: Maybe (Text, Int)
  }
  deriving stock (Show, Eq, Generic)

$(deriveJSON cardpgJsonDef ''LightSourceState)

data TeamworkProgress = TeamworkProgress
  { activeChallenge :: ActiveChallenge
  , totalStrengthContributed :: Int
  , totalCardsFlipped :: Int
  , totalFlipTimeAdded :: Duration
  , participatingActors :: [Text]
  }
  deriving stock (Show, Eq, Generic)

$(deriveToJSON cardpgJsonDef ''TeamworkProgress)

instance FromJSON TeamworkProgress where
  parseJSON = withObject "TeamworkProgress" $ \o -> do
    activeChallenge <- o .: "activeChallenge"
    totalStrengthContributed <- o .: "totalStrengthContributed"
    totalCardsFlipped <- o .: "totalCardsFlipped"
    totalFlipTimeAdded <- o .: "totalFlipTimeAdded" <|> o .: "totalImpactTimeAdded"
    participatingActors <- o .: "participatingActors"
    pure TeamworkProgress{..}

data TaskZone
  = TaskZoneTableAsset
  | TaskZoneConsequence
  | TaskZoneDeck
  | TaskZoneExpended
  deriving stock (Show, Eq, Ord, Generic)

$(deriveJSON cardpgJsonDef ''TaskZone)

data AvailableTask = AvailableTask
  { sourceCardId :: CardInstanceId
  , sourceCardName :: Text
  , sourceZone :: TaskZone
  , taskIndex :: Int
  , taskDef :: TaskDef
  }
  deriving stock (Show, Eq, Generic)

$(deriveJSON cardpgJsonDef ''AvailableTask)

data WorldState = WorldState
  { moduleId :: Maybe ModuleId
  , time :: ExpeditionTime
  , focus :: ExplorationFocus
  , locations :: Map LocationId LocationCard
  , travelCards :: Map TravelId TravelCard
  , locationStates :: Map LocationId LocationRuntimeState
  , clockDecks :: Map ClockDeckId ClockDeckState
  , lightState :: LightSourceState
  , activeTeamworkChallenge :: Maybe TeamworkProgress
  , locationEncounters :: Map LocationId [ScenarioActor]
  , actorTemplates :: Map Text ActorState
  }
  deriving stock (Show, Eq, Generic)

$(deriveToJSON cardpgJsonDef ''WorldState)

instance FromJSON WorldState where
  parseJSON = withObject "WorldState" $ \o -> do
    moduleId <- o .:? "moduleId"
    time <- o .: "time"
    focus <- o .: "focus"
    locations <- o .: "locations"
    travelCards <- o .: "travelCards"
    locationStates <- o .: "locationStates"
    clockDecks <- o .: "clockDecks"
    lightState <- o .: "lightState"
    activeTeamworkChallenge <- o .:? "activeTeamworkChallenge"
    locationEncounters <- o .:? "locationEncounters" .!= M.empty
    actorTemplates <- o .:? "actorTemplates" .!= M.empty
    pure WorldState{..}

data ExplorationEvent
  = TimeAdvanced Duration ExpeditionTime
  | LightFuelDecreased (Maybe (Text, Int))
  | LightExtinguished Text
  | ClockEffectExpired LocationId ActiveClockEffect
  | EffortCycleFlushed
  | ClockCardDrawn ClockDeckId ClockEventCard
  | ClockDeckShuffled ClockDeckId
  | ClockEffectApplied LocationId ClockEffect
  | ClockHazardTriggered LocationId ChallengeDef
  | ActorsSpawned LocationId [Text]
  | ExitStatusChanged LocationId LocationId ExitStatus
  | PartyMoved ExplorationFocus ExplorationFocus
  deriving stock (Show, Eq, Generic)

$(deriveJSON cardpgJsonDef ''ExplorationEvent)

isActorReady :: ActorState -> Bool
isActorReady as = isJust as.coreState.planned

isActorPC :: ActorState -> Bool
isActorPC as = as.actorType == "PC"

identifiedLookup :: (Ord id) => id -> Map id a -> Maybe (Identified id a)
identifiedLookup key m = Identified key <$> M.lookup key m

-- | Canonical field accessors for TableCard sum type
tableCardName :: TableCard -> NonEmptyText
tableCardName = \case
  TCItem ItemCard{name} -> name
  TCNature NatureCard{name} -> name
  TCTalent TalentCard{name} -> name

tableCardSeverityTable :: TableCard -> Maybe SeverityTable
tableCardSeverityTable = \case
  TCItem ItemCard{severityTable} -> severityTable
  TCNature NatureCard{severityTable} -> severityTable
  TCTalent TalentCard{severityTable} -> severityTable

tableCardTags :: TableCard -> Maybe (NonEmpty Keyword)
tableCardTags = \case
  TCItem ItemCard{tags} -> tags
  TCNature NatureCard{tags} -> tags
  TCTalent TalentCard{tags} -> tags

tableCardPassive :: TableCard -> Maybe Text
tableCardPassive = \case
  TCItem ItemCard{passive} -> passive
  TCNature NatureCard{passive} -> passive
  TCTalent TalentCard{passive} -> passive

tableCardFlavor :: TableCard -> Maybe RichText
tableCardFlavor = \case
  TCItem ItemCard{flavor} -> flavor
  TCNature NatureCard{flavor} -> flavor
  TCTalent TalentCard{flavor} -> flavor

tableCardRules :: TableCard -> [Rule]
tableCardRules = \case
  TCItem ItemCard{rules} -> maybe [] toList rules
  TCNature _ -> []
  TCTalent _ -> []
