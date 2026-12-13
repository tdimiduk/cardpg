{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE RecursiveDo #-}

module VigilanceAndDefenseWidgetTest (tests) where

import Data.List.NonEmpty qualified as NE
import Data.Map.Strict qualified as Map
import Data.Text qualified as T
import Data.Text.Encoding (decodeUtf8)
import Data.UUID.Types qualified as UUID
import Reflex.Dom.Core hiding (button)
import Test.Tasty
import Test.Tasty.HUnit

import Api.Types (ClientRole (..), PlayMode (..))
import Core.Card
  ( CoreCard (..)
  , Identified (..)
  , ItemCard (..)
  , SeverityBand (..)
  , SeverityTable (..)
  , emptyCoreCard
  )
import Core.Hardcoded (fatigueCard)
import Core.Keyword (Keyword)
import Core.NonEmptyText (unsafeNonEmptyText)
import Core.Primitives (ActorId (..), CardInstanceId (..), ChallengeId (..), EquipSlot (..))
import Core.Rules (DefendDef (..), Rule (..))
import Core.State
  ( ActiveChallenge (..)
  , ActiveChallengeResolution (..)
  , ActorState (..)
  , AssetState (..)
  , ChallengeDomain (..)
  , ChallengeSource (..)
  , CoreCardState (..)
  , SpatialState (..)
  , TableCard (..)
  , TableState (..)
  , emptyCoreCardState
  )
import Core.Stats (ResourceType (..), StackPower (..), Stats (..))
import Core.Time (Duration (..), TimeUnit (..))

import Frontend.Game.ActorDetails.Tasks (tasksWidget)
import Frontend.Game.Class (SessionState (..), runGameT)
import Frontend.Game.Defense (DefenseTarget (..))
import Frontend.Game.DefenseStaging
  ( DefenseStagingState (..)
  , emptyDefenseStaging
  )
import Frontend.Game.DefenseWidget (defenseWidget)
import Frontend.Game.VigilanceTableau (renderVigilanceTableau)

sampleActorId :: ActorId
sampleActorId = ActorId (UUID.fromWords 1 1 1 1)

sampleCard1 :: Identified CardInstanceId CoreCard
sampleCard1 =
  Identified
    (CardInstanceId (UUID.fromWords 2 2 2 1))
    (emptyCoreCard (unsafeNonEmptyText "Mountain Trek") (Stats 1 1 0))

sampleCard2 :: Identified CardInstanceId CoreCard
sampleCard2 =
  Identified
    (CardInstanceId (UUID.fromWords 2 2 2 2))
    (emptyCoreCard (unsafeNonEmptyText "Iron Grip") (Stats 2 0 1))

sampleCrowbar :: TableCard
sampleCrowbar =
  TCItem
    ItemCard
      { name = unsafeNonEmptyText "Iron Crowbar"
      , tags = Just (NE.fromList ["Leverage" :: Keyword, "Tool"])
      , severityTable = Nothing
      , portions = Nothing
      , passive = Nothing
      , rules = Nothing
      , flavor = Nothing
      }

mkSampleActor
  :: Int
  -> [Identified CardInstanceId CoreCard]
  -> Maybe (Identified CardInstanceId CoreCard)
  -> ActorState
mkSampleActor dial pool readied =
  ActorState
    { name = "Garrick"
    , actorType = "PC"
    , coreState =
        emptyCoreCardState
          { vigilanceDial = dial
          , vigilancePool = pool
          , readiedCard = readied
          , deck = [sampleCard2]
          }
    , tableState =
        TableState
          { assets =
              Map.singleton
                (CardInstanceId (UUID.fromWords 9 9 9 1))
                (Identified (CardInstanceId (UUID.fromWords 9 9 9 1)) sampleCrowbar, Equipped SlotMainHand)
          , consequences = []
          }
    , spatial = SpatialState 0 0 1 Nothing Nothing
    , plannedMove = Nothing
    , plannedRank = Nothing
    }

mkMockSession :: (Reflex t) => PlayMode -> Bool -> SessionState t
mkMockSession pm useVig =
  SessionState
    (constDyn Map.empty)
    (constDyn [])
    (constDyn undefined)
    (constDyn undefined)
    (constDyn Map.empty)
    (constDyn (Just ("Garrick", RolePlayer sampleActorId)))
    (constDyn False)
    (constDyn pm)
    (constDyn Nothing)
    (constDyn useVig)

tests :: TestTree
tests =
  testGroup
    "VigilanceTableau and Exploration DefenseWidget Tests"
    [ testGroup
        "Frontend.Game.VigilanceTableau"
        [ testCase "renders vigilance dial (0-4), face-down pool card backs, and empty readied slot" $ do
            let actor = mkSampleActor 3 [sampleCard1, sampleCard2] Nothing
                session = mkMockSession ModeAdventuring True

            (_, htmlBytes) <- renderStatic $ do
              rec (_, _) <-
                    runRequesterT
                      ( runGameT session $
                          renderVigilanceTableau (constDyn (Identified sampleActorId actor))
                      )
                      never
              pure ()

            let html = decodeUtf8 htmlBytes
            assertBool "Has vigilance-tableau" ("data-testid=\"vigilance-tableau\"" `T.isInfixOf` html)
            assertBool "Has dial label" ("Vigilance Dial" `T.isInfixOf` html)
            assertBool "Has dial target indicator" ("3 card target" `T.isInfixOf` html)
            assertBool "Has vigilance pool card 1" ("data-testid=\"vigilance-card-1\"" `T.isInfixOf` html)
            assertBool "Has vigilance pool card 2" ("data-testid=\"vigilance-card-2\"" `T.isInfixOf` html)
            assertBool "Has empty readied slot" ("data-testid=\"ready-card-slot-empty\"" `T.isInfixOf` html)
        , testCase "renders face-up readied card and swap button when a card is readied" $ do
            let actor = mkSampleActor 2 [] (Just sampleCard1)
                session = mkMockSession ModeAdventuring True

            (_, htmlBytes) <- renderStatic $ do
              rec (_, _) <-
                    runRequesterT
                      ( runGameT session $
                          renderVigilanceTableau (constDyn (Identified sampleActorId actor))
                      )
                      never
              pure ()

            let html = decodeUtf8 htmlBytes
            assertBool
              "Has readied card filled slot"
              ("data-testid=\"readied-card-slot-filled\"" `T.isInfixOf` html)
            assertBool "Renders readied card name" ("Mountain Trek" `T.isInfixOf` html)
            assertBool "Has swap button" ("Swap Card" `T.isInfixOf` html)
        ]
    , testGroup
        "Frontend.Game.DefenseWidget (Exploration Mode)"
        [ testCase
            "renders obstacle challenge with tag breakdown, time cost, and commit vigilance when useVigilance = True"
            $ do
              let actor = mkSampleActor 2 [sampleCard1] Nothing
                  session = mkMockSession ModeAdventuring True
                  chal =
                    ActiveChallenge
                      { id = ChallengeId (UUID.fromWords 7 7 7 1)
                      , source = CSAdHoc "Heave Stone" (Just "Clear the collapsed entrance.")
                      , challengeStrength = 3
                      , challengeColor = Red
                      , challengeDomain = PhysicalLabor ["Leverage"]
                      , consequencePool = Just (NE.fromList ["Fatigue"])
                      , timePerFlip = Just (Duration 10 Minute)
                      , target = Nothing
                      }
                  target =
                    DefenseTarget
                      { challenge = chal
                      , attackStack = []
                      , attackerName = "Garrick"
                      }

              (_, htmlBytes) <- renderStatic $ do
                rec (_, _) <-
                      runRequesterT
                        ( runGameT session $
                            defenseWidget (constDyn target) (constDyn [target]) (constDyn actor) (constDyn emptyDefenseStaging)
                        )
                        never
                pure ()

              let html = decodeUtf8 htmlBytes
              assertBool "Displays Obstacle Challenge header" ("Obstacle Challenge" `T.isInfixOf` html)
              assertBool "Displays required tag [Leverage]" ("[Leverage]" `T.isInfixOf` html)
              assertBool "Displays Severity Table section" ("Severity Table:" `T.isInfixOf` html)
              assertBool "Displays Default severity bands" ("1 Minor" `T.isInfixOf` html)
              assertBool "Displays Accumulated Time header" ("Accumulated Time" `T.isInfixOf` html)
              assertBool "Displays rate per flip" ("(10 min / flip)" `T.isInfixOf` html)
              assertBool "Has Commit Vigilance button" ("Commit Vigilance" `T.isInfixOf` html)
              assertBool "Has Bail Out button" ("Bail Out" `T.isInfixOf` html)
              assertBool "Has Clear / End Defense button" ("Clear / End Defense" `T.isInfixOf` html)
        , testCase
            "renders active armor SeverityTable, flipped-count severity, disabled Flip when met, and 4/3/2/1 overrides"
            $ do
              let armorTbl =
                    SeverityTable
                      { bands =
                          [ SeverityBand 1 (Just 2) 1
                          , SeverityBand 3 (Just 4) 2
                          , SeverityBand 5 Nothing 3
                          ]
                      , appliesTo = Just (NE.fromList ["Physical" :: Keyword])
                      }
                  plateArmor =
                    TCItem
                      ItemCard
                        { name = unsafeNonEmptyText "Plate Armor"
                        , tags = Nothing
                        , severityTable = Just armorTbl
                        , portions = Nothing
                        , passive = Nothing
                        , rules = Nothing
                        , flavor = Nothing
                        }
                  chal =
                    ActiveChallenge
                      { id = ChallengeId (UUID.fromWords 7 7 7 3)
                      , source = CSAdHoc "Axe Cleave" Nothing
                      , challengeStrength = 2
                      , challengeColor = Red
                      , challengeDomain = CombatTrauma
                      , consequencePool = Nothing
                      , timePerFlip = Nothing
                      , target = Nothing
                      }
                  res =
                    ActiveChallengeResolution
                      { activeChallenge = chal
                      , handCards = [sampleCard2] -- 2 Red >= 2 Strength -> Strength Met
                      , playedStack = Nothing
                      , flippedCards = []
                      , drawnCount = 0
                      , handFormed = True
                      }
                  baseActor = mkSampleActor 0 [] Nothing
                  actor =
                    baseActor
                      { coreState = baseActor.coreState{defending = Map.singleton chal.id res}
                      , tableState =
                          TableState
                            { assets =
                                Map.singleton
                                  (CardInstanceId (UUID.fromWords 9 9 9 2))
                                  (Identified (CardInstanceId (UUID.fromWords 9 9 9 2)) plateArmor, Equipped SlotBody)
                            , consequences = []
                            }
                      }
                  target = DefenseTarget chal [] "Orc"
                  session = mkMockSession ModeCrisis False

              (_, htmlBytes) <- renderStatic $ do
                rec (_, _) <-
                      runRequesterT
                        ( runGameT session $
                            defenseWidget (constDyn target) (constDyn [target]) (constDyn actor) (constDyn emptyDefenseStaging)
                        )
                        never
                pure ()

              let html = decodeUtf8 htmlBytes
              assertBool "Displays Plate Armor severity table source" ("Plate Armor" `T.isInfixOf` html)
              assertBool "Displays 1–2 Minor band" ("1–2 Minor" `T.isInfixOf` html)
              assertBool "Displays Strength Met badge" ("Strength Met" `T.isInfixOf` html)
              assertBool "Displays Sev 0 (None)" ("Sev 0 (None)" `T.isInfixOf` html)
              assertBool "Displays Flip from Deck button" ("Flip from Deck" `T.isInfixOf` html)
              assertBool "Has severity override 4" (">4</button>" `T.isInfixOf` html)
              assertBool "Does not display legacy Net Impact" (not ("Net Impact" `T.isInfixOf` html))
        , testCase
            "renders embedded From Hand area in DefenseWidget with live strength preview, Defend promotion, and Commit Hand Defense"
            $ do
              let defCard =
                    Identified
                      (CardInstanceId (UUID.fromWords 2 2 2 9))
                      ( (emptyCoreCard (unsafeNonEmptyText "Parry Riposte") (Stats 2 0 0))
                          { cost = Just 1
                          , rules = Just (RuleDefend (DefendDef [Red] (Just (StackPower Red 1 Nothing)) Nothing) NE.:| [])
                          }
                      )
                  chal =
                    ActiveChallenge
                      { id = ChallengeId (UUID.fromWords 7 7 7 4)
                      , source = CSAdHoc "Goblin Slash" Nothing
                      , challengeStrength = 2
                      , challengeColor = Red
                      , challengeDomain = CombatTrauma
                      , consequencePool = Nothing
                      , timePerFlip = Nothing
                      , target = Nothing
                      }
                  baseActor = mkSampleActor 0 [] Nothing
                  actor = baseActor{coreState = baseActor.coreState{hand = [defCard, sampleCard1]}}
                  target = DefenseTarget chal [] "Goblin"
                  stagingSt =
                    DefenseStagingState
                      { stagedHandCards = [defCard.id]
                      , stagedStackAction = Nothing
                      , stagedStackResources = []
                      }
                  session = mkMockSession ModeCrisis False

              (_, htmlBytes) <- renderStatic $ do
                rec (_, _) <-
                      runRequesterT
                        ( runGameT session $
                            defenseWidget (constDyn target) (constDyn [target]) (constDyn actor) (constDyn stagingSt)
                        )
                        never
                pure ()

              let html = decodeUtf8 htmlBytes
              assertBool
                "Has defense-from-hand container"
                ("data-testid=\"defense-from-hand\"" `T.isInfixOf` html)
              assertBool "Displays From Hand header" ("From Hand" `T.isInfixOf` html)
              assertBool "Displays Strength Met badge" ("Strength Met" `T.isInfixOf` html)
              assertBool "Displays Play as Defend button" ("Play as Defend" `T.isInfixOf` html)
              assertBool "Has Clear button" ("data-testid=\"defense-from-hand-clear\"" `T.isInfixOf` html)
              assertBool
                "Primary button shows Commit Hand Defense when strength is met"
                ("Commit Hand Defense" `T.isInfixOf` html)
        , testCase "primary button shows Commit & Flip when staged hand cards are below challenge strength" $ do
            let chal =
                  ActiveChallenge
                    { id = ChallengeId (UUID.fromWords 7 7 7 5)
                    , source = CSAdHoc "Ogre Smash" Nothing
                    , challengeStrength = 4
                    , challengeColor = Red
                    , challengeDomain = CombatTrauma
                    , consequencePool = Nothing
                    , timePerFlip = Nothing
                    , target = Nothing
                    }
                baseActor = mkSampleActor 0 [] Nothing
                actor = baseActor{coreState = baseActor.coreState{hand = [sampleCard1]}}
                target = DefenseTarget chal [] "Ogre"
                stagingSt =
                  DefenseStagingState
                    { stagedHandCards = [sampleCard1.id]
                    , stagedStackAction = Nothing
                    , stagedStackResources = []
                    }
                session = mkMockSession ModeCrisis False

            (_, htmlBytes) <- renderStatic $ do
              rec (_, _) <-
                    runRequesterT
                      ( runGameT session $
                          defenseWidget (constDyn target) (constDyn [target]) (constDyn actor) (constDyn stagingSt)
                      )
                      never
              pure ()

            let html = decodeUtf8 htmlBytes
            assertBool "Displays Staged +1 preview" ("Staged +1" `T.isInfixOf` html)
            assertBool "Displays Need 3 more" ("Need 3 more" `T.isInfixOf` html)
            assertBool "Primary button shows Commit & Flip" ("Commit &amp; Flip" `T.isInfixOf` html)
        , testCase
            "renders Form Your Hand controls and Bail Out when useVigilance = False in Adventuring Time"
            $ do
              let actor = mkSampleActor 0 [] Nothing
                  session = mkMockSession ModeAdventuring False
                  chal =
                    ActiveChallenge
                      { id = ChallengeId (UUID.fromWords 7 7 7 2)
                      , source = CSAdHoc "Measured Mountain March" Nothing
                      , challengeStrength = 2
                      , challengeColor = Yellow
                      , challengeDomain = PhysicalLabor ["Travel"]
                      , consequencePool = Just (NE.fromList ["Fatigue"])
                      , timePerFlip = Nothing
                      , target = Nothing
                      }
                  target =
                    DefenseTarget
                      { challenge = chal
                      , attackStack = []
                      , attackerName = "Garrick"
                      }

              (_, htmlBytes) <- renderStatic $ do
                rec (_, _) <-
                      runRequesterT
                        ( runGameT session $
                            defenseWidget (constDyn target) (constDyn [target]) (constDyn actor) (constDyn emptyDefenseStaging)
                        )
                        never
                pure ()

              let html = decodeUtf8 htmlBytes
              assertBool "Displays Travel Pace label" ("Travel Pace" `T.isInfixOf` html)
              assertBool "Has Form Hand container" ("data-testid=\"defense-form-hand\"" `T.isInfixOf` html)
              assertBool "Has Draw Card (0/4) button" ("Draw Card (0/4)" `T.isInfixOf` html)
              assertBool "Has Stop Drawing button" ("Stop Drawing" `T.isInfixOf` html)
              assertBool
                "Hides Commit Vigilance when useVigilance = False"
                (not ("Commit Vigilance" `T.isInfixOf` html))
              assertBool "Has Bail Out button" ("Bail Out" `T.isInfixOf` html)
        , testCase "tasksWidget renders available Tasks from Expended Pile in Adventuring Time" $ do
            let fatInst = Identified (CardInstanceId (UUID.fromWords 5 5 5 1)) fatigueCard
                baseActor = mkSampleActor 0 [] Nothing
                actor = baseActor{coreState = baseActor.coreState{expended = [fatInst]}}
                session = mkMockSession ModeAdventuring False

            (_, htmlBytes) <- renderStatic $ do
              rec (_, _) <-
                    runRequesterT
                      ( runGameT session $
                          tasksWidget sampleActorId (constDyn actor)
                      )
                      never
              pure ()

            let html = decodeUtf8 htmlBytes
            assertBool "Has actor-tasks-panel" ("data-testid=\"actor-tasks-panel\"" `T.isInfixOf` html)
            assertBool "Renders Sleep task" ("Sleep" `T.isInfixOf` html)
            assertBool "Renders Light Rest task" ("Light Rest" `T.isInfixOf` html)
            assertBool "Renders Expended zone badge" ("Expended" `T.isInfixOf` html)
            assertBool "Renders Initiate button" ("data-testid=\"task-initiate-btn\"" `T.isInfixOf` html)
        , testCase "renders multi-threat tabs, allocation lock gate, and From Hand & Diverted header" $ do
            let chal1 =
                  ActiveChallenge
                    { id = ChallengeId (UUID.fromWords 7 7 7 10)
                    , source = CSAdHoc "Wolf 1 Bite" Nothing
                    , challengeStrength = 4
                    , challengeColor = Red
                    , challengeDomain = CombatTrauma
                    , consequencePool = Nothing
                    , timePerFlip = Nothing
                    , target = Nothing
                    }
                chal2 =
                  ActiveChallenge
                    { id = ChallengeId (UUID.fromWords 7 7 7 11)
                    , source = CSAdHoc "Wolf 2 Bite" Nothing
                    , challengeStrength = 5
                    , challengeColor = Red
                    , challengeDomain = CombatTrauma
                    , consequencePool = Nothing
                    , timePerFlip = Nothing
                    , target = Nothing
                    }
                t1 = DefenseTarget chal1 [] "Wolf 1"
                t2 = DefenseTarget chal2 [] "Wolf 2"
                baseActor = mkSampleActor 0 [] Nothing
                actor =
                  baseActor
                    { coreState =
                        baseActor.coreState
                          { hand = [sampleCard1]
                          , divertedPool = [sampleCard2]
                          }
                    }
                session = mkMockSession ModeCrisis False

            (_, htmlBytes) <- renderStatic $ do
              rec (_, _) <-
                    runRequesterT
                      ( runGameT session $
                          defenseWidget (constDyn t1) (constDyn [t1, t2]) (constDyn actor) (constDyn emptyDefenseStaging)
                      )
                      never
              pure ()

            let html = decodeUtf8 htmlBytes
            assertBool
              "Has multi-threat tabs container"
              ("data-testid=\"defense-threat-tabs\"" `T.isInfixOf` html)
            assertBool "Displays Wolf 1 tab" ("Wolf 1 (4)" `T.isInfixOf` html)
            assertBool "Displays Wolf 2 tab" ("Wolf 2 (5)" `T.isInfixOf` html)
            assertBool
              "Has allocation lock gate banner"
              ("data-testid=\"defense-allocation-gate\"" `T.isInfixOf` html)
            assertBool
              "Has Lock Allocation button"
              ("data-testid=\"defense-lock-allocation-btn\"" `T.isInfixOf` html)
            assertBool "Shows From Hand & Diverted header" ("From Hand &amp; Diverted" `T.isInfixOf` html)
            assertBool
              "Primary button prompts to Lock Allocation to Flip"
              ("Lock Allocation to Flip" `T.isInfixOf` html)
        ]
    ]
