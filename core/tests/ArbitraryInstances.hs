{-# LANGUAGE DisambiguateRecordFields #-}
{-# LANGUAGE FlexibleInstances #-}
{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}
{-# OPTIONS_GHC -fno-warn-orphans #-}

module ArbitraryInstances where

import Data.List.NonEmpty (NonEmpty (..))
import Data.List.NonEmpty qualified as NE
import Data.Text (Text)
import Data.Text qualified as T
import Generic.Random
import Test.Tasty.QuickCheck

import Core.Card
import Core.Card.Exploration (LocationId (..))
import Core.DSL (TextRep (toText))
import Core.Language
  ( TextStyle (..)
  , cmdAction
  , cmdApproach
  , cmdAttack
  , cmdDefend
  , cmdOngoing
  , cmdPassive
  , cmdTask
  , cmdWhen
  )
import Core.NonEmptyText (NonEmptyText, getRawText, unsafeNonEmptyText)
import Core.Primitives
import Core.RichText
  ( Block (..)
  , Inline (..)
  , RichText (..)
  , getInlines
  , mkRichText
  , unsafeSimpleString
  )
import Core.Rules.Task (recognizedRequirementKeywords)
import Core.State
import Core.Stats (Difficulty (..), ResourceType (..), StackPower (..), StatValue (..))
import Core.Time (Duration (..), TimeUnit (..))
import Data.UUID.Types (UUID)
import Data.UUID.Types qualified as UUID

-- Arbitrary Instances

instance Arbitrary TimeUnit where
  arbitrary = elements [Minute, Hour, Day]
  shrink = genericShrink

instance Arbitrary Duration where
  arbitrary = (Duration . getPositive <$> arbitrary) <*> arbitrary
  shrink (Duration v u) =
    [Duration v' u | Positive v' <- shrink (Positive v)]
      ++ [Duration v u' | u' <- shrink u]

instance Arbitrary Text where
  arbitrary = T.pack <$> listOf (elements ['a' .. 'z'])
  shrink t = T.pack <$> shrink (T.unpack t)

instance Arbitrary Keyword where
  arbitrary = unsafeKeyword <$> arbitrary
  shrink k = [unsafeKeyword (T.pack s) | s <- shrink (T.unpack (keywordToText k)), not (null s)]

instance Arbitrary SeverityBand where
  arbitrary = do
    lo <- getPositive <$> arbitrary
    mHi <- oneof [pure Nothing, Just . (+ lo) . getNonNegative <$> arbitrary]
    sev <- getNonNegative <$> arbitrary
    pure $ SeverityBand lo mHi sev
  shrink = genericShrink

instance Arbitrary SeverityTable where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary ResourceType where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary StatValue where
  arbitrary = do
    c <- arbitrary
    v <- getNonNegative <$> arbitrary
    pure $ StatValue v c
  shrink = genericShrink

instance Arbitrary StackPower where
  arbitrary = do
    base <- arbitrary
    modVal <- arbitrary
    cond <-
      oneof
        [ pure Nothing
        , do
            t <- T.pack <$> listOf1 (elements ['a' .. 'z'])
            pure $ Just $ "(" <> t <> ")"
        ]
    pure $ StackPower base modVal cond
  shrink = genericShrink

instance Arbitrary Difficulty where
  arbitrary = do
    attr <- arbitrary
    val <- getPositive <$> arbitrary
    pure $ Difficulty attr val
  shrink d = filter (\d' -> d'.value >= 1) (genericShrink d)

instance Arbitrary TextStyle where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary Inline where
  arbitrary =
    oneof
      [ TextRun <$> arbitrary <*> arbitrary
      , ColorSymbol <$> arbitrary
      , ColorValue <$> arbitrary
      , DifficultyValue <$> arbitrary
      , pure Break
      , Wikilink <$> arbitrary <*> arbitrary
      , MarkdownLink <$> arbitrary <*> arbitrary
      ]

instance Arbitrary RichText where
  arbitrary = do
    inlines <- listOf1 arbitrary
    case mkRichText inlines of
      Nothing -> arbitrary
      Just rs -> do
        -- Ensure it doesn't start with a keyword
        let t = toText rs
        if any (`T.isPrefixOf` t) keywords
          then arbitrary
          else return rs
    where
      keywords =
        [ cmdAttack
        , cmdAction
        , cmdDefend
        , cmdApproach
        , cmdTask
        , cmdWhen
        , cmdOngoing
        , cmdPassive
        ]
  shrink rs =
    [ rs'
    | l <- shrink (NE.toList (getInlines rs))
    , not (null l)
    , Just rs' <- [mkRichText l]
    ]

instance Arbitrary Block where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary PassiveDef where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary AttackDef where
  arbitrary = do
    power <- arbitrary
    resistedBy <- arbitrary
    conseqs <-
      oneof
        [ pure Nothing
        , do
            let validTag = unsafeKeyword . T.pack <$> listOf1 (elements ['a' .. 'z'])
            tags <- listOf1 validTag
            pure $ Just (NE.fromList tags)
        ]
    AttackDef power resistedBy conseqs <$> arbitrary
  shrink = genericShrink

instance Arbitrary ActionDef where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary DefendDef where
  arbitrary = do
    col <- arbitrary
    pwr <- arbitrary
    eff <-
      oneof
        [ pure Nothing
        , do
            t <- T.pack <$> listOf1 (elements ['a' .. 'z'])
            pure $ Just (unsafeSimpleString t)
        ]
    pure $ DefendDef col pwr eff
  shrink = genericShrink

instance Arbitrary ApproachDef where
  arbitrary = do
    col <- arbitrary
    pwr <- arbitrary
    eff <-
      oneof
        [ pure Nothing
        , do
            t <- T.pack <$> listOf1 (elements ['a' .. 'z'])
            pure $ Just (unsafeSimpleString t)
        ]
    pure $ ApproachDef col pwr eff
  shrink = genericShrink

instance Arbitrary OngoingDef where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary TriggerDef where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary Requirement where
  arbitrary =
    oneof
      [ RequiredKeyword <$> elements recognizedRequirementKeywords
      , RequiredCustom <$> genCustomReq
      ]
    where
      genCustomReq = do
        let validChar = elements ['a' .. 'z']
        s <-
          listOf1 validChar
            `suchThat` (\w -> T.toLower (T.pack w) `notElem` map (T.toLower . keywordToText) recognizedRequirementKeywords)
        pure $ unsafeSimpleString (T.pack s)
  shrink (RequiredCustom rt) =
    [ RequiredCustom (unsafeSimpleString (T.pack s))
    | s <- shrink (T.unpack (toText rt))
    , not (null s)
    , T.toLower (T.pack s) `notElem` map (T.toLower . keywordToText) recognizedRequirementKeywords
    ]
  shrink _ = []

instance Arbitrary TaskDef where
  arbitrary = do
    name <- arbitrary
    check <- arbitrary
    time <- arbitrary
    cost <-
      oneof
        [ pure Nothing
        , do
            t <- T.pack <$> listOf1 (elements ['a' .. 'z'])
            pure $ Just (unsafeSimpleString t)
        ]
    requirements <- arbitrary
    TaskDef name check time cost requirements <$> arbitrary
  shrink = genericShrink

instance Arbitrary Rule where
  arbitrary =
    oneof
      [ RuleAction <$> arbitrary
      , RuleDefend <$> arbitrary
      , RuleApproach <$> arbitrary
      , RuleTask <$> arbitrary
      , RuleTrigger <$> arbitrary
      , RuleOngoing <$> arbitrary
      , RuleNarrative <$> arbitrary
      ]
  shrink = genericShrink

instance (Arbitrary a) => Arbitrary (Stats a) where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary CoreCard where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary ItemCard where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary NatureCard where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary TalentCard where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary EncounterCard where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary ConsequenceCard where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary EncounterMechanics where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary NonEmptyText where
  arbitrary = do
    t <- T.pack <$> listOf1 (elements ['a' .. 'z'])
    return $ unsafeNonEmptyText t
  shrink ne =
    [ unsafeNonEmptyText (T.pack s)
    | s <- shrink (T.unpack (getRawText ne))
    , not (null s)
    ]

-- Helper for NonEmpty
instance (Arbitrary a) => Arbitrary (NonEmpty a) where
  arbitrary = do
    x <- arbitrary
    xs <- arbitrary
    return (x :| xs)
  shrink ne = [NE.fromList l | l <- shrink (NE.toList ne), not (null l)]

-- State Types

instance Arbitrary UUID where
  arbitrary = UUID.fromWords <$> arbitrary <*> arbitrary <*> arbitrary <*> arbitrary
  shrink _ = [] -- UUIDs don't shrink meaningfully for uniqueness

instance Arbitrary CardInstanceId where
  arbitrary = CardInstanceId <$> arbitrary
  shrink (CardInstanceId u) = CardInstanceId <$> shrink u

instance Arbitrary TargetId where
  arbitrary = TargetId <$> arbitrary
  shrink (TargetId u) = TargetId <$> shrink u

instance Arbitrary CardKind where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary TableCard where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary CorePlayState where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary CardStack where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary NarrativeStack where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary LocationId where
  arbitrary = LocationId <$> arbitrary
  shrink (LocationId t) = LocationId <$> shrink t

instance Arbitrary ExplorationIntent where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary ActorId where
  arbitrary = ActorId <$> arbitrary
  shrink (ActorId u) = ActorId <$> shrink u

instance Arbitrary TableActionStack where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary PlannedAction where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary MapMode where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary BattleRank where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary SpatialState where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary ChallengeDomain where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary ChallengeSource where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary ActiveChallenge where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary TeamworkProgress where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary ChallengeId where
  arbitrary = ChallengeId <$> arbitrary
  shrink (ChallengeId u) = ChallengeId <$> shrink u

instance Arbitrary ActiveChallengeResolution where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary ChallengeResolutionDetails where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary RevealedEffect where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary DivertDecision where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance (Arbitrary id, Arbitrary a) => Arbitrary (Identified id a) where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary CoreCardState where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary EquipSlot where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary AssetState where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary TableState where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink

instance Arbitrary ActorState where
  arbitrary = genericArbitrary uniform
  shrink = genericShrink
