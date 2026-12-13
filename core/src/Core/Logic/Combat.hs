{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}

module Core.Logic.Combat
  ( attackAction
  , getAttackRule
  , stackPower
  , getActiveTableCards
  , activeSeverityTables
  , challengeMatchesSeverityTable
  , selectSeverityTable
  , computeSeverity
  , applicableChallengeRule
  , validateChallengeStack
  , computeStackContribution
  , computeChallengeResolutionDetails
  ) where

import Control.Applicative ((<|>))
import Control.Lens
import Data.Generics.Labels ()
import Data.List (minimumBy)
import Data.List.NonEmpty (NonEmpty (..), toList)
import Data.Map.Strict qualified as Map
import Data.Maybe (isJust, isNothing, mapMaybe)
import Data.Ord (comparing)
import Data.Text (Text)
import Data.Text qualified as T

import Core.Card
  ( CardInstance
  , CoreCard (..)
  , Identified (..)
  , SeverityTable (..)
  , defaultSeverityTable
  , lookupSeverityTable
  )
import Core.Keyword (keywordToText)
import Core.NonEmptyText (getRawText)
import Core.Primitives (ChallengeId)
import Core.Rules (ApproachDef (..), AttackDef (..), DefendDef (..), Rule (..))
import Core.State
  ( ActiveChallenge (..)
  , ActiveChallengeResolution (..)
  , ActorState (..)
  , AssetState (..)
  , CardStack (..)
  , ChallengeDomain (..)
  , ChallengeResolutionDetails (..)
  , ChallengeSource (..)
  , CoreCardState (..)
  , NarrativeStack (..)
  , PlannedAction (..)
  , TableCard (..)
  , TableState (..)
  , resolutionAllCards
  , tableCardName
  , tableCardSeverityTable
  )
import Core.Stats (ResourceType (..), StackPower (..), Stats (..), getStat)

getAttackRule :: CoreCard -> Either Text AttackDef
getAttackRule card = case card.attack of
  Nothing -> Left "no attack rule"
  Just attack -> Right attack

stackPower :: CardStack -> StackPower -> Int
stackPower stack power =
  let
    allCards = stack.actionCard : stack.resources
    relevantStat c = getStat power.source c.content.stats
    rawTotal = sum (map relevantStat allCards)
   in
    rawTotal + power.modifier

attackAction :: ChallengeId -> PlannedAction -> Either Text ActiveChallenge
attackAction cid matPlan = case matPlan of
  PStandard stack mTarget -> case getAttackRule stack.actionCard.content of
    Left err -> Left err
    Right attackRule ->
      Right $
        ActiveChallenge
          { id = cid
          , source = CSCard stack.actionCard.id
          , challengeStrength = stackPower stack attackRule.power
          , challengeColor = attackRule.resistedBy
          , challengeDomain = CombatTrauma
          , consequencePool = Nothing
          , timePerFlip = Nothing
          , target = mTarget
          }
  PTableAction _ _ -> Left "table action"
  PPass -> Left "pass action"
  PExploration _ -> Left "exploration action"
  PRedacted _ -> Left "redacted plan"
  PNarrative (NarrativeStack{cards = cs, color = col}) mTarget ->
    let
      rawTotal = sum [getStat col c.content.stats | c <- toList cs]
     in
      Right $
        ActiveChallenge
          { id = cid
          , source = CSCard (let (h :| _) = cs in h.id)
          , challengeStrength = rawTotal
          , challengeColor = col
          , challengeDomain = CombatTrauma
          , consequencePool = Nothing
          , timePerFlip = Nothing
          , target = mTarget
          }

-- | Helper: get table cards in active states (Equipped, Trait)
getActiveTableCards :: TableState -> [TableCard]
getActiveTableCards tblSt =
  [ card.content
  | (_, (card, assetState)) <- Map.toList (tblSt ^. #assets)
  , isActive assetState
  ]
  where
    isActive (Equipped _) = True
    isActive Trait = True
    isActive _ = False

-- | Extract (cardName, SeverityTable) for all active (Equipped / Trait) Table Cards.
activeSeverityTables :: TableState -> [(Text, SeverityTable)]
activeSeverityTables tblSt =
  mapMaybe
    ( \tc -> do
        tbl <- tableCardSeverityTable tc
        pure (getRawText (tableCardName tc), tbl)
    )
    (getActiveTableCards tblSt)

-- | Check whether a SeverityTable applies to a given ActiveChallenge.
challengeMatchesSeverityTable :: Maybe ActiveChallenge -> SeverityTable -> Bool
challengeMatchesSeverityTable mChallenge tbl = case tbl.appliesTo of
  Nothing -> True
  Just kws -> case mChallenge of
    Nothing -> False
    Just ch ->
      let applies = map (T.toLower . T.strip . keywordToText) (toList kws)
          domainTerms = case ch.challengeDomain of
            CombatTrauma -> ["combat", "physical", "trauma", "attack"]
            PhysicalLabor tags -> "labor" : "physical" : map (T.toLower . T.strip) tags
            EnvironmentalHazard tags -> "hazard" : "environmental" : map (T.toLower . T.strip) tags
          poolTerms = maybe [] (map (T.toLower . T.strip) . toList) ch.consequencePool
          challengeTerms = domainTerms ++ poolTerms
       in any (`elem` challengeTerms) applies

-- | Choose the matching SeverityTable yielding the lowest severity for flippedCount,
-- falling back to (Nothing, defaultSeverityTable).
selectSeverityTable :: Maybe ActiveChallenge -> TableState -> Int -> (Maybe Text, SeverityTable)
selectSeverityTable mChallenge tblSt flippedCount =
  let matching =
        [ (Just nm, tbl)
        | (nm, tbl) <- activeSeverityTables tblSt
        , challengeMatchesSeverityTable mChallenge tbl
        ]
      probe = max 1 flippedCount
      candidates = matching ++ [(Nothing, defaultSeverityTable)]
   in minimumBy (comparing (\(_, tbl) -> lookupSeverityTable tbl probe)) candidates

-- | Compute the resulting Consequence Severity for a given number of deck flips.
computeSeverity :: Maybe ActiveChallenge -> TableState -> Int -> Int
computeSeverity mChallenge tblSt flippedCount =
  let (_, tbl) = selectSeverityTable mChallenge tblSt flippedCount
   in lookupSeverityTable tbl flippedCount

-- | Find the first applicable Defend or Approach rule on a CoreCard for a challenge.
applicableChallengeRule :: ActiveChallenge -> CoreCard -> Maybe (Either DefendDef ApproachDef)
applicableChallengeRule challenge card =
  let ruleList = maybe [] toList card.rules
   in case challenge.challengeDomain of
        PhysicalLabor _ ->
          case [a | RuleApproach a <- ruleList, matchesApproach a] of
            (a : _) -> Just (Right a)
            [] -> Nothing
        _ ->
          case [d | RuleDefend d <- ruleList, matchesDefend d] of
            (d : _) -> Just (Left d)
            [] -> Nothing
  where
    matchesDefend d =
      null d.colors || challenge.challengeColor `elem` d.colors || isJust d.effect
    matchesApproach a =
      null a.colors || challenge.challengeColor `elem` a.colors || isJust a.effect

-- | Validate that an action card and resource cards form a legal Defend or Approach stack.
validateChallengeStack
  :: ActiveChallenge
  -> CardInstance CoreCard
  -> [CardInstance CoreCard]
  -> Either Text (CardStack, Either DefendDef ApproachDef)
validateChallengeStack challenge actionCard resources =
  case actionCard.content.cost of
    Nothing ->
      Left "Card has no play cost and cannot be played as a stack"
    Just c ->
      if length resources /= c
        then
          Left $
            "Incorrect resource cost: "
              <> T.pack (show (length resources))
              <> "/"
              <> T.pack (show c)
        else case applicableChallengeRule challenge actionCard.content of
          Nothing ->
            Left "Card has no applicable Defend or Approach rule for this challenge"
          Just rule ->
            Right (CardStack actionCard resources, rule)

-- | Compute the Strength contributed by a played Defend or Approach stack.
computeStackContribution :: ActiveChallenge -> CardStack -> Int
computeStackContribution challenge stack =
  case applicableChallengeRule challenge stack.actionCard.content of
    Just (Left d) | Just sp <- d.power -> stackPower stack sp
    Just (Right a) | Just sp <- a.power -> stackPower stack sp
    _ ->
      sum
        [ getStat challenge.challengeColor c.content.stats
        | c <- stack.actionCard : stack.resources
        ]

-- | Compute live ChallengeResolutionDetails for an actor facing an optional ActiveChallenge.
computeChallengeResolutionDetails
  :: Maybe ActiveChallenge
  -> ActorState
  -> ChallengeResolutionDetails
computeChallengeResolutionDetails mChallenge ActorState{coreState, tableState} =
  let mRes = case mChallenge of
        Just ch -> Map.lookup ch.id coreState.defending
        Nothing -> case Map.elems coreState.defending of
          [single] -> Just single
          _ -> Nothing

      effChallenge = mChallenge <|> fmap (.activeChallenge) mRes
      hCards = maybe [] (.handCards) mRes
      mStack = mRes >>= (.playedStack)
      fCards = maybe [] (.flippedCards) mRes
      allCards = maybe [] resolutionAllCards mRes

      defRed = sum [getStat Red c.content.stats | c <- allCards]
      defYellow = sum [getStat Yellow c.content.stats | c <- allCards]
      defBlue = sum [getStat Blue c.content.stats | c <- allCards]

      handContrib = case effChallenge of
        Just ch -> sum [getStat ch.challengeColor c.content.stats | c <- hCards]
        Nothing -> 0
      stackContrib = case (effChallenge, mStack) of
        (Just ch, Just st) -> computeStackContribution ch st
        _ -> 0
      flippedContrib = case effChallenge of
        Just ch -> sum [getStat ch.challengeColor c.content.stats | c <- fCards]
        Nothing -> 0

      totalStr = handContrib + stackContrib + flippedContrib
      targetStr = maybe 0 (.challengeStrength) effChallenge
      shortfallVal = max 0 (targetStr - totalStr)
      metVal = case effChallenge of
        Just ch -> totalStr >= ch.challengeStrength
        Nothing -> False

      fCount = length fCards
      (sevSrc, sevTbl) = selectSeverityTable effChallenge tableState fCount
      sevVal = lookupSeverityTable sevTbl fCount
   in ChallengeResolutionDetails
        { values = Stats{red = defRed, yellow = defYellow, blue = defBlue}
        , handContribution = handContrib
        , stackContribution = stackContrib
        , flippedContribution = flippedContrib
        , totalStrength = totalStr
        , shortfall = shortfallVal
        , isMet = metVal
        , flippedCount = fCount
        , severity = sevVal
        , activeSeverityTable = sevTbl
        , severityTableSource = sevSrc
        }
