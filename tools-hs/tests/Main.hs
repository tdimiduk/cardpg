{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}

module Main (main) where

import Control.Exception (bracket)
import Core.Card
  ( ActorDefinition (..)
  , CardReference (..)
  , CoreCard (..)
  , DeckEntry (..)
  , MasterCard (..)
  , RulesStatus (..)
  , Stats (..)
  , emptyCoreCard
  , resolveDeckEntry
  , withCost
  )
import Core.DSL (toText)
import Core.Glossary
import Core.NonEmptyText (unsafeNonEmptyText)
import Data.ByteString qualified as BS
import Data.Either (rights)
import Data.List.NonEmpty qualified as NE
import Data.Map.Strict qualified as Map
import Data.Maybe (isJust)
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as T
import Data.Text.IO qualified as TIO
import Data.Yaml (ParseException, decodeEither', decodeFileEither, encode)
import Design.Audit qualified as DA
import Design.Bundle
  ( AuthorityTier (..)
  , BundleConfig (..)
  , buildFileBundleEntry
  , classifyAuthority
  , computeDynamicFence
  , displayPath
  , renderBundle
  )
import Design.CitationTrace
  ( AuditBucket (..)
  , CitationUsage (..)
  , Hop2Resolution (..)
  , HopResolution (..)
  , LineWindow (..)
  , PlanOptions (..)
  , TraceOptions (..)
  , collectPrimaryWindows
  , defaultPlanOptions
  , defaultTraceOptions
  , mergeWindows
  , planAuditBuckets
  , planDocumentBuckets
  , renderManifest
  , renderPlan
  , renderSlices
  , scanCitationIdsInRange
  , scanCitationUsages
  , traceCitations
  )
import Design.Citations
  ( CitationAuditOptions (..)
  , CitationFailure (..)
  , CitationFootnote (..)
  , DocumentAuditResult (..)
  , NormalizedSource (..)
  , PreparedSource (..)
  , auditDocuments
  , buildLocatorLink
  , buildNormalizedSource
  , decolumnizeLines
  , extractLineRange
  , extractMarkdownCitationRefs
  , extractMarkdownCitationRefsWithLines
  , formatLocator
  , isStructured
  , isVetted
  , matchQuoteInSource
  , mkPreparedSource
  , normalizeText
  , parseMarkdownFootnotes
  , parseSidecarCitations
  , relativePathTo
  , setCitationStatus
  , sidecarPathFor
  , splitQuoteSegments
  , splitSourceLines
  , updateDocumentLocatorsInFile
  )
import Design.Glossary
  ( generateGlossaryHaskellSource
  , parseGlossaryEntries
  , validateGlossaryReferences
  )
import Design.Markdown
  ( CitationRenderInfo (..)
  , MarkdownRenderConfig (..)
  , RenderedMarkdown (..)
  , defaultRenderConfig
  , renderMarkdown
  )
import Design.Viewer (rewriteRelativeDocLink)
import KeywordMod hiding (main)
import ManageCards
import System.Directory
  ( createDirectoryIfMissing
  , doesDirectoryExist
  , getTemporaryDirectory
  , removePathForcibly
  )
import System.FilePath ((</>))
import Test.Tasty
import Test.Tasty.HUnit

main :: IO ()
main = defaultMain tests

tests :: TestTree
tests =
  testGroup
    "tools-hs tests"
    [ test_glossaryParser
    , test_glossaryCodegen
    , test_chunking
    , test_normalization
    , test_renaming
    , test_cardManagement
    , test_bundler
    , test_citations
    , test_citationTrace
    , test_designViewer
    ]

sampleMarkdown :: Text
sampleMarkdown =
  "# Keyword Glossary\n\
  \\n\
  \Intro text.\n\
  \\n\
  \## The Three Colors\n\
  \\n\
  \### Color\n\
  \\n\
  \_Aliases: Colors_\n\
  \\n\
  \How approaches are classified.\n\
  \\n\
  \#### Red\n\
  \\n\
  \One of the game's [[Colors]].\n"

test_glossaryParser :: TestTree
test_glossaryParser =
  testGroup
    "Glossary Parser"
    [ testCase "Parses categories, aliases, and themes correctly" $ do
        let g = parseGlossaryText sampleMarkdown
        assertEqual "Total entries" 2 (length (allEntries g))

        case lookupGlossary "Color" g of
          Nothing -> assertFailure "Did not find 'Color'"
          Just e -> do
            assertEqual "Canonical" "Color" e.canonical
            assertEqual "Slug" "color" e.slug
            assertEqual "Aliases" ["Colors"] e.aliases
            assertEqual "Category" "The Three Colors" e.category
            assertEqual "Summary" "How approaches are classified." (toText e.summary)
            assertEqual "Theme is Nothing" Nothing e.theme

        case lookupGlossary "Red" g of
          Nothing -> assertFailure "Did not find 'Red'"
          Just e -> do
            assertEqual "Canonical" "Red" e.canonical
            assertEqual "Theme is red" (Just "red") e.theme
    ]

test_glossaryCodegen :: TestTree
test_glossaryCodegen =
  testGroup
    "Glossary Codegen & Validation"
    [ testCase "Validates keyword cross-references in sample markdown" $ do
        case parseGlossaryEntries sampleMarkdown of
          Left err -> assertFailure ("Parse error: " ++ err)
          Right entries -> do
            let refErrors = validateGlossaryReferences entries
            assertEqual "No invalid references" [] refErrors
    , testCase "Validates plural keyword cross-references without explicit plural aliases" $ do
        let md =
              "# Glossary\n\n## Cat\n\n### Color\n\nA color.\n\n### Approach\n\nUses [[Colors]].\n\n### Stack\n\n_Aliases: Action Stack_\n\nSee [[Approaches]] and [[Action Stacks]].\n"
        case parseGlossaryEntries md of
          Left err -> assertFailure ("Parse error: " ++ err)
          Right entries -> do
            let refErrors = validateGlossaryReferences entries
            assertEqual "No invalid references" [] refErrors
    , testCase "Catches unknown keyword reference" $ do
        let badMarkdown =
              "# Glossary\n\n## Cat\n\n### Attack\n\nAn attack during [[Crissis Time]]!\n"
        case parseGlossaryEntries badMarkdown of
          Left err -> assertFailure ("Parse error: " ++ err)
          Right entries -> do
            let refErrors = validateGlossaryReferences entries
            assertEqual "Finds 1 error" 1 (length refErrors)
            case refErrors of
              (firstErr : _) -> assertBool "Mentions Crissis Time" ("Crissis Time" `T.isInfixOf` T.pack firstErr)
              [] -> assertFailure "Expected refErrors"
    , testCase "Generates compilable Haskell source containing entries" $ do
        case parseGlossaryEntries sampleMarkdown of
          Left err -> assertFailure ("Parse error: " ++ err)
          Right entries -> do
            let src = generateGlossaryHaskellSource entries
            assertBool "Contains module header" ("module Core.Glossary.Generated" `T.isInfixOf` src)
            assertBool "Contains Color" ("canonical = \"Color\"" `T.isInfixOf` src)
            assertBool "Contains Red" ("canonical = \"Red\"" `T.isInfixOf` src)
    ]

test_chunking :: TestTree
test_chunking =
  testGroup
    "Line Chunking"
    [ testCase "Separates protected markdown links and wikilinks from regular text" $ do
        let line = "See [[Color]] and [Link](url.md) here"
            chunks = chunkLine line
        assertEqual
          "Chunks"
          [ Unprotected "See "
          , Protected "[[Color]]"
          , Unprotected " and "
          , Protected "[Link](url.md)"
          , Unprotected " here"
          ]
          chunks
    , testCase "Protects multi-backtick spans" $ do
        let line = "Code: `` `literal` `` end"
            chunks = chunkLine line
        assertEqual
          "Chunks"
          [ Unprotected "Code: "
          , Protected "`` `literal` ``"
          , Unprotected " end"
          ]
          chunks
    ]

test_normalization :: TestTree
test_normalization =
  testGroup
    "Markdown Normalization"
    [ testCase "Replaces backticks and bold with wikilinks without duplicating brackets" $ do
        let terms = ["Color", "Colors", "Red"]
            pluralPairs = [("Colors", "Color")]
            line = "Use `Color` and `Color`s and **Red** and [[Color]]"
            transformed = transformLine terms pluralPairs line
        assertEqual "Result" "Use [[Color]] and [[Colors]] and [[Red]] and [[Color]]" transformed
    , testCase "Normalizes -es plural suffix after backticks" $ do
        let terms = ["Approaches", "Approach"]
            content = "Try `Approach`es and `Approach`.\n"
            (newContent, count) = transformContent terms content
        assertEqual "Changed line count" 1 count
        assertEqual "Content" "Try [[Approaches]] and [[Approach]].\n" newContent
    , testCase "Preserves headings" $ do
        let terms = ["Color"]
            pluralPairs = []
            line = "## The Color System"
            transformed = transformLine terms pluralPairs line
        assertEqual "Unchanged heading" line transformed
    , testCase "Preserves fenced code blocks" $ do
        let terms = ["Color"]
            content = "Before `Color`\n```\nInside `Color`\n```\nAfter `Color`\n"
            (newContent, count) = transformContent terms content
        assertEqual "Changed line count" 2 count
        assertEqual "Content" "Before [[Color]]\n```\nInside `Color`\n```\nAfter [[Color]]\n" newContent
    ]

test_renaming :: TestTree
test_renaming =
  testGroup
    "Keyword Renaming"
    [ testCase "Renames across wikilinks, backticks, and bold" $ do
        let content = "Use `OldKw` and [[OldKw]] and **OldKw**."
            (newContent, count) = renameContent "OldKw" "NewKw" content
        assertEqual "Changes" 1 count
        assertEqual "Result" "Use [[NewKw]] and [[NewKw]] and [[NewKw]]." newContent
    ]

test_cardManagement :: TestTree
test_cardManagement =
  testGroup
    "ManageCards Tooling"
    [ test_legacyClassifier
    , test_deduplicationAndSlugs
    , test_exportAndSerialization
    , test_deckRewriter
    , test_dataIntegrity
    ]

test_legacyClassifier :: TestTree
test_legacyClassifier =
  testGroup
    "Legacy Rules Classifier"
    [ testCase "Detects shorthand color pipes" $ do
        assertBool "Detects |x|" (checkShorthandColor "defend |x| + 1")
        assertBool "Detects |y|" (checkShorthandColor "strength = |y|")
        assertBool "Detects |z|" (checkShorthandColor "|z| + 3")
        assertBool "Detects |b|" (checkShorthandColor "|b| defense")
        assertBool "Ignores clean text" (not (checkShorthandColor "defend {Red} + 1"))
    , testCase "Detects legacy armor syntax" $ do
        assertBool "Detects ignore 1 armor" (checkLegacyArmor "ignore 1 armor on hit")
        assertBool "Detects no armor" (checkLegacyArmor "Str = {Red} + 3 -> no armor")
        assertBool "Detects armor damage" (checkLegacyArmor "Armor damage (on any success)")
        assertBool "Ignores clean armor" (not (checkLegacyArmor "wear heavy armor"))
    , testCase "Detects legacy defense wording" $ do
        assertBool
          "Detects defend from anywhere"
          (checkLegacyDefense "+ 3 when used to defend from anywhere")
        assertBool "Detects Defense:" (checkLegacyDefense "Defense: Flip 2 cards")
        assertBool "Detects Defense Strength" (checkLegacyDefense "When calculating Defense Strength")
        assertBool "Ignores regular defend" (not (checkLegacyDefense "Defend {Red}: Strength = {Red} + 1"))
    , testCase "Detects legacy terminology" $ do
        assertBool "Detects discard" (checkLegacyTerminology "Target discards their hand")
        assertBool "Detects +1 impact" (checkLegacyTerminology "add +1 Impact to the stack")
        assertBool "Detects play as state" (checkLegacyTerminology "Action: play as state")
        assertBool "Ignores modern expend" (not (checkLegacyTerminology "Expend 1 card from hand"))
    , testCase "Detects obsolete consequence tiers" $ do
        assertBool "Detects minor:" (checkObsoleteTiers "Minor: Target is staggered")
        assertBool "Detects major:" (checkObsoleteTiers "Major: Target is stunned")
        assertBool "Detects critical:" (checkObsoleteTiers "Critical: Target falls")
        assertBool "Ignores standard rules" (not (checkObsoleteTiers "Inflict consequence"))
    , testCase "Detects legacy wound phrasing" $ do
        assertBool "Detects basic wound" (checkLegacyWounds "{Red}: Str = {Red} + 2 -> basic wound")
        assertBool "Ignores clean attack" (not (checkLegacyWounds "{Red}: Str = {Red} + 2"))
    , testCase "Classifies clean modern card as RulesCurrent" $ do
        let card =
              CoreCard
                { name = unsafeNonEmptyText "Conditioning"
                , tags = Nothing
                , stats = Stats 4 3 3
                , cost = Nothing
                , attack = Nothing
                , rules = Nothing
                , flavor = Nothing
                }
            (status, notes) = classifyLegacy card
        status @?= RulesCurrent
        notes @?= Nothing
    ]

test_deduplicationAndSlugs :: TestTree
test_deduplicationAndSlugs =
  testGroup
    "Deduplication & Slugs"
    [ testCase "Disambiguates colliding slugs" $ do
        let c1 =
              CoreCard
                { name = unsafeNonEmptyText "Sunder Armor"
                , tags = Nothing
                , stats = Stats 4 2 3
                , cost = Just 2
                , attack = Nothing
                , rules = Nothing
                , flavor = Nothing
                }
            c2 =
              withCost 1 (emptyCoreCard (unsafeNonEmptyText "Sunder Armor") (Stats 4 2 3))
            groups =
              assignUniqueSlugs
                [(CategoryMartial, c1, [CardOccurrence "f1" c1]), (CategoryMartial, c2, [CardOccurrence "f2" c2])]
        map (\g -> g.canonicalSlug) groups @?= ["sunder-armor", "sunder-armor-2"]
    , testCase "Categorizes core cards appropriately" $ do
        let c =
              CoreCard
                { name = unsafeNonEmptyText "Athletics"
                , tags = Nothing
                , stats = Stats 4 4 2
                , cost = Nothing
                , attack = Nothing
                , rules = Nothing
                , flavor = Nothing
                }
        determineCardCategory ["data/cards/pc/shield-fighter.yaml"] c @?= CategoryCore
    , testCase "Categorizes wizard cards as arcane" $ do
        let c =
              CoreCard
                { name = unsafeNonEmptyText "Fireball"
                , tags = Nothing
                , stats = Stats 2 2 5
                , cost = Just 2
                , attack = Nothing
                , rules = Nothing
                , flavor = Nothing
                }
        determineCardCategory ["data/cards/pc/wizard.yaml"] c @?= CategoryArcane
    , testCase "Categorizes beast monsters appropriately" $ do
        let c =
              CoreCard
                { name = unsafeNonEmptyText "Snack attack"
                , tags = Nothing
                , stats = Stats 6 4 2
                , cost = Just 1
                , attack = Nothing
                , rules = Nothing
                , flavor = Nothing
                }
        determineCardCategory ["data/cards/monsters/bread_wolf.yaml"] c @?= CategoryBeasts
    , testCase "Picks modal stats for group with stat variations" $ do
        let c1 = withCost 1 (emptyCoreCard (unsafeNonEmptyText "Bite") (Stats 3 2 2))
            c2 = withCost 1 (emptyCoreCard (unsafeNonEmptyText "Bite") (Stats 3 2 2))
            c3 = withCost 1 (emptyCoreCard (unsafeNonEmptyText "Bite") (Stats 5 2 2))
            groups = groupCards [("f1", c1), ("f2", c2), ("f3", c3)]
        case groups of
          [grp] -> grp.baseCard.stats @?= Stats 3 2 2
          _ -> assertFailure "Expected single group"
    ]

test_exportAndSerialization :: TestTree
test_exportAndSerialization =
  testGroup
    "Export & YAML Serialization"
    [ testCase "Serializes MasterCard with snake_case rules_status and legacy_notes" $ do
        let mc =
              MasterCard
                { id = "test-card"
                , card =
                    CoreCard
                      { name = unsafeNonEmptyText "Test Card"
                      , tags = Just (NE.singleton "Martial")
                      , stats = Stats 3 2 1
                      , cost = Just 1
                      , attack = Nothing
                      , rules = Nothing
                      , flavor = Nothing
                      }
                , rulesStatus = Just RulesOutdated
                , legacyNotes = Just "Uses legacy syntax"
                , milestones = Nothing
                }
            encoded = encode [mc]
        assertBool "Contains rules_status" ("rules_status: outdated" `BS.isInfixOf` encoded)
        assertBool "Contains legacy_notes" ("legacy_notes: Uses legacy syntax" `BS.isInfixOf` encoded)
        case decodeEither' encoded of
          Left err -> assertFailure $ "Failed to decode: " ++ show err
          Right (decoded :: [MasterCard]) -> decoded @?= [mc]
    , testCase "CardGroup to MasterCard populates category tags when missing" $ do
        let c = withCost 1 (emptyCoreCard (unsafeNonEmptyText "Slash") (Stats 4 2 2))
            grp = CardGroup "slash" c [CardOccurrence "f" c] CategoryMartial RulesCurrent Nothing
            mc = cardGroupToMasterCard grp
        mc.card.tags @?= Just (NE.singleton "Martial")
        mc.rulesStatus @?= Just RulesCurrent
    , testCase "exportMasterCatalog emits one <id>.yaml file per card" $ do
        let c1 = withCost 1 (emptyCoreCard (unsafeNonEmptyText "Slash") (Stats 4 2 2))
            c2 = emptyCoreCard (unsafeNonEmptyText "Athletics") (Stats 4 4 2)
            g1 = CardGroup "slash" c1 [CardOccurrence "f" c1] CategoryMartial RulesCurrent Nothing
            g2 = CardGroup "athletics" c2 [CardOccurrence "f" c2] CategoryCore RulesCurrent Nothing
        exported <- exportMasterCatalog "/tmp/unused-dry-run" [g1, g2] True
        exported @?= [("athletics.yaml", 1), ("slash.yaml", 1)]
    ]

test_deckRewriter :: TestTree
test_deckRewriter =
  testGroup
    "Deck Rewriter"
    [ testCase "Computes Nothing for matching stats" $ do
        let s = Stats 3 2 1
        computeStatOverrides s s @?= Nothing
    , testCase "Computes partial override when only one stat differs" $ do
        let actual = Stats 5 2 1
            base = Stats 3 2 1
        computeStatOverrides actual base @?= Just (Stats (Just 5) Nothing Nothing)
    , testCase "Replaces matching inline cards with CardReference" $ do
        let baseCard = emptyCoreCard (unsafeNonEmptyText "Shield Bash") (Stats 2 1 3)
            mc =
              MasterCard
                { id = "shield-bash"
                , card = baseCard
                , rulesStatus = Just RulesCurrent
                , legacyNotes = Nothing
                , milestones = Nothing
                }
            catalog = Map.singleton "shield-bash" mc
            actor =
              ActorDefinition
                { name = "Defender"
                , tags = Nothing
                , items = []
                , nature = []
                , deck = [EntryInline baseCard]
                }
            (rewritten, res) = rewriteActorDefinition catalog actor
        res.replacedEntries @?= 1
        res.modified @?= True
        case rewritten.deck of
          [EntryRef ref] -> do
            ref.card @?= "shield-bash"
            ref.stats @?= Nothing
          _ -> assertFailure "Expected EntryRef"
    , testCase "Preserves non-matching inline cards inline" $ do
        let unknownCard = emptyCoreCard (unsafeNonEmptyText "Unknown") (Stats 1 1 1)
            actor =
              ActorDefinition
                { name = "Mystery"
                , tags = Nothing
                , items = []
                , nature = []
                , deck = [EntryInline unknownCard]
                }
            (rewritten, res) = rewriteActorDefinition Map.empty actor
        res.retainedInlineEntries @?= 1
        res.modified @?= False
        rewritten.deck @?= [EntryInline unknownCard]
    , testCase "Byte-for-byte roundtrip passes for rewritten actor" $ do
        let mc =
              MasterCard
                { id = "quick-jab"
                , card = emptyCoreCard (unsafeNonEmptyText "Quick Jab") (Stats 2 1 1)
                , rulesStatus = Just RulesCurrent
                , legacyNotes = Nothing
                , milestones = Nothing
                }
            catalog = Map.singleton "quick-jab" mc
            actor =
              ActorDefinition
                { name = "Boxer"
                , tags = Nothing
                , items = []
                , nature = []
                , deck =
                    [ EntryInline
                        (emptyCoreCard (unsafeNonEmptyText "Quick Jab") (Stats 3 1 1))
                    ]
                }
            (rewritten, _) = rewriteActorDefinition catalog actor
            encoded = encode rewritten
        case decodeEither' encoded of
          Left err -> assertFailure $ "Failed decode: " ++ show err
          Right (decoded :: ActorDefinition) -> encode decoded @?= encoded
    ]

test_dataIntegrity :: TestTree
test_dataIntegrity =
  testGroup
    "Data Integrity"
    [ testCase "All existing actor files on disk have zero dangling card references" $ do
        let pcDir = "data/cards/pc"
            monDir = "data/cards/monsters"
            masterDir = "data/cards/master"
        pcExists <- doesDirectoryExist pcDir
        let (actualPc, actualMon, actualMaster) =
              if pcExists
                then (pcDir, monDir, masterDir)
                else ("../" ++ pcDir, "../" ++ monDir, "../" ++ masterDir)
        (_, pcFiles) <- scanActorFiles [actualPc]
        (_, monFiles) <- scanActorFiles [actualMon]
        let allFiles = pcFiles ++ monFiles
        actors <- mapM decodeFileEither allFiles :: IO [Either ParseException ActorDefinition]
        let validActors = rights actors
        eCatalog <- loadCatalog actualMaster
        catalog <- case eCatalog of
          Left err -> assertFailure ("Failed to load master catalog: " ++ err) >> pure Map.empty
          Right c -> pure c
        let errors = verifyCatalogIntegrity catalog validActors
        errors @?= []
    , testCase "Catches dangling card reference in invalid actor" $ do
        let badActor =
              ActorDefinition
                { name = "Ghost"
                , tags = Nothing
                , items = []
                , nature = []
                , deck = [EntryRef (CardReference "nonexistent-slug" Nothing Nothing Nothing)]
                }
            errs = verifyCatalogIntegrity Map.empty [badActor]
        assertEqual "Reports exactly 1 missing reference error" 1 (length errs)
        case errs of
          [firstErr] -> do
            assertBool
              "Mentions actor name"
              ("Ghost" `elem` words firstErr || "Actor 'Ghost'" `isInfixOfStr` firstErr)
            assertBool "Mentions card ID" ("nonexistent-slug" `isInfixOfStr` firstErr)
          _ -> assertFailure "Expected exactly 1 error message"
    , testCase "Resolves valid reference cleanly" $ do
        let mc =
              MasterCard
                { id = "strike"
                , card = emptyCoreCard (unsafeNonEmptyText "Strike") (Stats 3 2 2)
                , rulesStatus = Just RulesCurrent
                , legacyNotes = Nothing
                , milestones = Nothing
                }
            catalog = Map.singleton "strike" mc
            ref = CardReference "strike" (Just (Stats (Just 4) Nothing Nothing)) Nothing Nothing
        case resolveDeckEntry catalog (EntryRef ref) of
          Left err -> assertFailure $ "Resolution failed: " ++ err
          Right resolved -> resolved.stats @?= Stats 4 2 2
    ]
  where
    isInfixOfStr needle haystack = needle `T.isInfixOf` T.pack haystack

test_bundler :: TestTree
test_bundler =
  testGroup
    "Topic Bundler Tests"
    [ testGroup
        "Display Path Normalization"
        [ testCase "Strips leading design/ prefix" $ do
            displayPath "design/rules/core.md" @?= "rules/core.md"
            displayPath "./design/philosophy/guiding-principles.md" @?= "philosophy/guiding-principles.md"
        , testCase "Preserves non-design prefixes" $ do
            displayPath "data/cards/core-combat.yaml" @?= "data/cards/core-combat.yaml"
            displayPath ".agent/standards/systems_design_standards.md"
              @?= ".agent/standards/systems_design_standards.md"
            displayPath "core/src/Core/Types.hs" @?= "core/src/Core/Types.hs"
        ]
    , testGroup
        "Authority Tier Classification"
        [ testCase "Canonical rules" $
            classifyAuthority "design/rules/core.md" @?= CanonicalRule
        , testCase "Design philosophy" $
            classifyAuthority "design/philosophy/design-precepts.md" @?= DesignPhilosophy
        , testCase "System design standards" $ do
            classifyAuthority "design/.agent/standards/rules_authoring.md" @?= SystemDesignStandard
            classifyAuthority ".agent/standards/systems_design_standards.md" @?= SystemDesignStandard
        , testCase "Math baseline" $
            classifyAuthority "data/math-baseline.md" @?= CanonicalMathBaseline
        , testCase "Active iteration" $
            classifyAuthority "design/iteration/fatigue/proposal.md" @?= ActiveIteration
        , testCase "Empirical research" $ do
            classifyAuthority "design/research/synthesis/armor.md" @?= EmpiricalResearch
            classifyAuthority "design/research/extractions/armor.md" @?= EmpiricalResearch
            classifyAuthority "design/research/consequences/consequences-combat.md"
              @?= EmpiricalResearch
        , testCase "Canonical cards" $
            classifyAuthority "data/cards/core-combat.yaml" @?= CanonicalCardYaml
        , testCase "Engine Haskell AST" $
            classifyAuthority "core/src/Core/Types.hs" @?= EngineHaskellAst
        , testCase "Archived and outdated" $ do
            classifyAuthority "design/archive/old-rules.md" @?= ArchivedDeprecated
            classifyAuthority "design/rules/core.md.outdated" @?= ArchivedDeprecated
        , testCase "Fallback project document" $
            classifyAuthority "README.md" @?= ProjectDocument
        ]
    , testGroup
        "Dynamic Code Fencing"
        [ testCase "Standard markdown with no backticks" $
            computeDynamicFence "Regular prose text without backticks." @?= "`````"
        , testCase "Markdown with 3-backtick code block" $
            computeDynamicFence "```haskell\nmain = putStrLn \"hi\"\n```" @?= "`````"
        , testCase "Markdown with 5-backtick block" $
            computeDynamicFence "`````markdown\nnested\n`````" @?= "``````"
        , testCase "Markdown with 7-backtick block" $
            computeDynamicFence "```````nested 7```````" @?= "````````"
        ]
    , testGroup
        "Bundle Rendering Structure"
        [ testCase "Renders lean context-only bundle by default" $ do
            let cfg =
                  BundleConfig
                    { topic = Nothing
                    , framing = Nothing
                    , output = "export/test-bundle.md"
                    , inputFiles = ["design/rules/core.md", "data/math-baseline.md"]
                    }
                entries =
                  [ buildFileBundleEntry
                      "design/rules/core.md"
                      "# Core Rules\n\n```yaml\nsample: true\n```\n"
                  , buildFileBundleEntry
                      "data/math-baseline.md"
                      "# Math Baseline\n"
                  ]
                rendered = renderBundle cfg entries
            assertBool
              "Contains Boundary Awareness"
              ("### Repository Context & Boundary Awareness" `T.isInfixOf` rendered)
            assertBool
              "Omits Framing when not provided"
              (not ("## Framing" `T.isInfixOf` rendered))
            assertBool
              "Omits legacy sections"
              ( not ("Directive for AI" `T.isInfixOf` rendered)
                  && not ("Broader Repository Landscape" `T.isInfixOf` rendered)
                  && not ("Wrap-Up & Return Protocol" `T.isInfixOf` rendered)
              )
            assertBool
              "Contains Source Documents Section"
              ("## Verbatim Source Documents" `T.isInfixOf` rendered)
            assertBool
              "Strips design/ from design file header"
              ("### `rules/core.md` — Canonical Rule" `T.isInfixOf` rendered)
            assertBool
              "Keeps data/ prefix on non-design file header"
              ("### `data/math-baseline.md` — Math Baseline" `T.isInfixOf` rendered)
            assertBool "Contains File Fencing" ("`````markdown\n# Core Rules" `T.isInfixOf` rendered)
        , testCase "Includes optional topic and framing when provided" $ do
            let cfg =
                  BundleConfig
                    { topic = Just "Fatigue & Armor Balance"
                    , framing = Just "How does fatigue interact with heavy armor?"
                    , output = "export/test-bundle.md"
                    , inputFiles = ["design/rules/core.md"]
                    }
                entry = buildFileBundleEntry "design/rules/core.md" "# Core Rules\n"
                rendered = renderBundle cfg [entry]
            assertBool "Contains topic header" ("# Fatigue & Armor Balance" `T.isInfixOf` rendered)
            assertBool "Contains framing header" ("## Framing" `T.isInfixOf` rendered)
            assertBool
              "Contains framing text"
              ("How does fatigue interact with heavy armor?" `T.isInfixOf` rendered)
        ]
    ]

test_citations :: TestTree
test_citations =
  testGroup
    "Citation Auditor"
    [ testCase "Normalizes quotes, dashes, spaces, escapes, emphasis, and ligatures" $ do
        let raw = "  “Smart”—‘quote’\\*\x00a0with\n  _multi word_  and foo_bar_baz and __bold__  "
        normalizeText raw @?= "\"Smart\"-'quote'* with *multi word* and foo_bar_baz and __bold__"
        normalizeText "\xfb00 \xfb01 \xfb02 \xfb03 \xfb04 \xfb05 \xfb06"
          @?= "ff fi fl ffi ffl ft st"
    , testCase "Splits quote segments across ellipses" $ do
        splitQuoteSegments "First part ... second part […] third [ ... ] fourth"
          @?= ["First part", "second part", "third", "fourth"]
    , testCase "Parses structured and unstructured GFM footnotes with line numbers" $ do
        let md =
              "# Title\n\nSome claim[^c1] and note[^n1].\n\n[^c1]:\n    source: smith-2020\n    locator: \"p. 42\"\n    quote: \"Exact quote\"\n    status: vetted\n\n[^n1]: Just a plain prose footnote.\n"
            fns = parseMarkdownFootnotes "doc.md" md
        length fns @?= 2
        case fns of
          [c1, n1] -> do
            c1.footnoteId @?= "c1"
            c1.lineNum @?= 5
            c1.source @?= Just "smith-2020"
            c1.locator @?= Just "p. 42"
            c1.quote @?= Just "Exact quote"
            isStructured c1 @?= True
            isVetted c1 @?= True
            n1.footnoteId @?= "n1"
            n1.lineNum @?= 11
            isStructured n1 @?= False
          _ -> assertFailure "Expected 2 footnotes"
    , testCase "Matches multiline quotes and resolves exact 1-based line ranges" $ do
        let src =
              "Header line\n\
              \Line two intro\n\
              \The quick brown\n\
              \fox jumps over\n\
              \the lazy dog.\n\
              \Footer line\n"
            prep = mkPreparedSource "/repo/sources/s" "/repo/sources/s/extracted.txt" src
            (res1, _) = matchQuoteInSource "quick brown fox ... lazy dog." prep
        res1 @?= Right (Just 3, Just 5)
        let (res2, _) = matchQuoteInSource "Quick Brown Fox" prep
        case res2 of
          Left err -> assertBool "Mentions case mismatch" ("case mismatch" `T.isInfixOf` err)
          Right _ -> assertFailure "Expected case mismatch failure"
        let doc = "/repo/design/research/synthesis/test.md"
            txt = "/repo/design/research/sources/verisimilitude/slug/extracted.txt"
        relativePathTo "/repo/design/research/synthesis" txt
          @?= "../sources/verisimilitude/slug/extracted.txt"
        buildLocatorLink doc txt (Just 3) (Just 5)
          @?= "[extracted.txt#L3-L5](../sources/verisimilitude/slug/extracted.txt#L3-L5)"
    , testCase "Matches ASCII quotes against multiline ligature-containing source text" $ do
        let src =
              "Intro line\n\
              \o\xfb00set \xfb01rst \xfb02ow\n\
              \o\xfb03\&ce ba\xfb04\&e \xfb05w\n\
              \la\xfb06 word\n\
              \Footer line\n"
            prep = mkPreparedSource "/repo/sources/s" "/repo/sources/s/source.md" src
            (res, _) = matchQuoteInSource "offset first flow office baffle ftw last word" prep
        res @?= Right (Just 2, Just 4)
    , testCase "Formats locators and strips preexisting vault links" $ do
        let link = "[extracted.txt#L10-L12](../sources/verisimilitude/s/extracted.txt#L10-L12)"
        formatLocator Nothing link @?= link
        formatLocator (Just "p. 14") link @?= "p. 14 (" <> link <> ")"
        formatLocator (Just "p. 14 ([extracted.txt#L1-L2](../old/extracted.txt#L1-L2))") link
          @?= "p. 14 (" <> link <> ")"
    , testCase "Decolumnizes two-column layout and preserves original line numbers" $ do
        let page =
              T.unlines
                [ "Left column line one starts here       Right column line one starts"
                , "and continues smoothly on line         and continues on the right"
                , "two with another sentence here         side of the two-column PDF"
                , "before ending the left side of         before concluding at the"
                , "the page clearly enough now.           bottom of the second column."
                ]
            rawLns = zip [1 ..] (splitSourceLines page)
            decol = decolumnizeLines rawLns
            ns = buildNormalizedSource decol
            prep = mkPreparedSource "/repo/sources/s" "/repo/sources/s/extracted.txt" page
            (res, prep') = matchQuoteInSource "Right column line one starts and continues on the right" prep
        assertBool
          "Contains left sentence"
          ("Left column line one starts here and continues smoothly" `T.isInfixOf` ns.normText)
        assertBool "Decolumnized lazily cached" (isJust prep'.decolNorm)
        res @?= Right (Just 1, Just 2)
    , testCase "Audits documents and updates locator links idempotently on disk" $ do
        sysTmp <- getTemporaryDirectory
        let tmpRoot = sysTmp </> "cardpg-citations-test"
        bracket
          (removePathForcibly tmpRoot >> createDirectoryIfMissing True tmpRoot >> pure tmpRoot)
          removePathForcibly
          $ \root -> do
            let synDir = root </> "design" </> "research" </> "synthesis"
                sourcesRoot = root </> "design" </> "research" </> "sources"
                bundleDir = sourcesRoot </> "verisimilitude" </> "slug-one"
                docPath = synDir </> "doc.md"
                srcPath = bundleDir </> "extracted.txt"
            createDirectoryIfMissing True synDir
            createDirectoryIfMissing True bundleDir
            TIO.writeFile
              srcPath
              "Intro line one\nSecond line alpha\nbeta gamma delta\nFourth line omega\n"
            TIO.writeFile
              docPath
              ( T.unlines
                  [ "# Sample"
                  , ""
                  , "Claim[^c1] and another[^c2] and missing[^c3]."
                  , ""
                  , "[^c1]:"
                  , "    source: slug-one"
                  , "    quote: \"Second line alpha beta\""
                  , "    status: vetted"
                  , ""
                  , "[^c2]:"
                  , "    source: slug-one"
                  , "    locator: \"p. 7 ([extracted.txt#L99](../old/extracted.txt#L99))\""
                  , "    quote: \"Fourth line omega\""
                  , "    status: unverified"
                  , ""
                  , "[^c3]:"
                  , "    source: missing-slug"
                  , "    quote: \"Missing\""
                  , "    status: unverified"
                  ]
              )
            let opts =
                  CitationAuditOptions
                    { repoRoot = root
                    , sourcesRoot = sourcesRoot
                    , updateLocators = True
                    }
            results1 <- auditDocuments opts [docPath]
            case results1 of
              [r1] -> do
                r1.structuredCitations @?= 3
                r1.passed @?= 2
                r1.failed @?= 1
                r1.vetted @?= 1
                r1.unverified @?= 2
                r1.locatorUpdatesNeeded @?= 2
                r1.locatorUpdatesWritten @?= 2
              _ -> assertFailure "Expected 1 document result"
            updated <- TIO.readFile docPath
            assertBool
              "Inserted c1 locator"
              ( "    locator: \"[extracted.txt#L2-L3](../sources/verisimilitude/slug-one/extracted.txt#L2-L3)\""
                  `T.isInfixOf` updated
              )
            assertBool
              "Replaced stale c2 link"
              ( "    locator: \"p. 7 ([extracted.txt#L4](../sources/verisimilitude/slug-one/extracted.txt#L4))\""
                  `T.isInfixOf` updated
              )
            results2 <- auditDocuments opts [docPath]
            case results2 of
              [r2] -> do
                r2.locatorUpdatesNeeded @?= 0
                r2.locatorUpdatesWritten @?= 0
              _ -> assertFailure "Expected 1 document result on second run"
            directCnt <- updateDocumentLocatorsInFile docPath (Map.singleton "c1" "custom-loc")
            directCnt @?= 1
            afterDirect <- TIO.readFile docPath
            assertBool "Direct update applied" ("    locator: \"custom-loc\"" `T.isInfixOf` afterDirect)
    , testCase "Audits paired .citations.yaml sidecars and updates locators idempotently" $ do
        sysTmp <- getTemporaryDirectory
        let tmpRoot = sysTmp </> "cardpg-sidecar-test"
        bracket
          (removePathForcibly tmpRoot >> createDirectoryIfMissing True tmpRoot >> pure tmpRoot)
          removePathForcibly
          $ \root -> do
            let synDir = root </> "design" </> "research" </> "synthesis"
                sourcesRoot = root </> "design" </> "research" </> "sources"
                bundleDir = sourcesRoot </> "verisimilitude" </> "slug-one"
                docPath = synDir </> "topic.md"
                scPath = sidecarPathFor docPath
                srcPath = bundleDir </> "extracted.md"
            createDirectoryIfMissing True synDir
            createDirectoryIfMissing True bundleDir
            TIO.writeFile
              srcPath
              "Header line\nAlpha beta gamma\nDelta epsilon zeta\n"
            let mdBody =
                  T.unlines
                    [ "# Topic"
                    , ""
                    , "First claim[^s1] and second claim[^s2]."
                    ]
            TIO.writeFile docPath mdBody
            TIO.writeFile
              scPath
              ( T.unlines
                  [ "# Sidecar comment preserved"
                  , "s1:"
                  , "  source: slug-one"
                  , "  quote: \"Alpha beta gamma\""
                  , "  status: unverified"
                  , ""
                  , "s2:"
                  , "  source: slug-one"
                  , "  locator: \"Section 2 ([extracted.md#L99](../old/extracted.md#L99))\""
                  , "  quote: \"Delta epsilon zeta\""
                  , "  epistemic_grade: practitioner_trial"
                  , "  status: vetted"
                  ]
              )
            let opts =
                  CitationAuditOptions
                    { repoRoot = root
                    , sourcesRoot = sourcesRoot
                    , updateLocators = True
                    }
            results1 <- auditDocuments opts [docPath]
            case results1 of
              [r1] -> do
                r1.structuredCitations @?= 2
                r1.passed @?= 2
                r1.failed @?= 0
                r1.vetted @?= 1
                r1.unverified @?= 1
                r1.locatorUpdatesNeeded @?= 2
                r1.locatorUpdatesWritten @?= 2
              _ -> assertFailure "Expected 1 document result"
            mdAfter <- TIO.readFile docPath
            mdAfter @?= mdBody
            scAfter <- TIO.readFile scPath
            assertBool "Comment preserved" ("# Sidecar comment preserved" `T.isInfixOf` scAfter)
            assertBool "Extra field preserved" ("epistemic_grade: practitioner_trial" `T.isInfixOf` scAfter)
            assertBool
              "Inserted s1 locator"
              ( "  locator: \"[extracted.md#L2](../sources/verisimilitude/slug-one/extracted.md#L2)\""
                  `T.isInfixOf` scAfter
              )
            assertBool
              "Updated s2 locator"
              ( "  locator: \"Section 2 ([extracted.md#L3](../sources/verisimilitude/slug-one/extracted.md#L3))\""
                  `T.isInfixOf` scAfter
              )
            case parseSidecarCitations scPath scAfter of
              Left err -> assertFailure $ "Sidecar parse failed: " ++ T.unpack err
              Right fns -> map (.footnoteId) fns @?= ["s1", "s2"]
            results2 <- auditDocuments opts [docPath]
            case results2 of
              [r2] -> do
                r2.locatorUpdatesNeeded @?= 0
                r2.locatorUpdatesWritten @?= 0
              _ -> assertFailure "Expected 1 document result on second run"
    , testCase "Detects dangling references in markdown and unused keys in .citations.yaml" $ do
        let sampleMd =
              T.unlines
                [ "# Title"
                , ""
                , "Real[^used] and missing[^dangling] and inline `[^ignored-inline]`."
                , ""
                , "```markdown"
                , "Fenced[^ignored-fenced]"
                , "```"
                , ""
                , "[^inline-def]:"
                , "    Note mentioning [^ignored-in-def]."
                ]
        extractMarkdownCitationRefs sampleMd @?= ["used", "dangling"]
        sysTmp <- getTemporaryDirectory
        let tmpRoot = sysTmp </> "cardpg-integrity-test"
        bracket
          (removePathForcibly tmpRoot >> createDirectoryIfMissing True tmpRoot >> pure tmpRoot)
          removePathForcibly
          $ \root -> do
            let synDir = root </> "design" </> "research" </> "synthesis"
                sourcesRoot = root </> "design" </> "research" </> "sources"
                bundleDir = sourcesRoot </> "verisimilitude" </> "slug-one"
                docPath = synDir </> "topic.md"
                scPath = sidecarPathFor docPath
            createDirectoryIfMissing True synDir
            createDirectoryIfMissing True bundleDir
            TIO.writeFile (bundleDir </> "extracted.txt") "Line one\nVerified claim text\n"
            TIO.writeFile docPath sampleMd
            TIO.writeFile
              scPath
              ( T.unlines
                  [ "used:"
                  , "  source: slug-one"
                  , "  quote: \"Verified claim text\""
                  , "  status: unverified"
                  , ""
                  , "unused-key:"
                  , "  source: slug-one"
                  , "  quote: \"Verified claim text\""
                  , "  status: unverified"
                  ]
              )
            let opts =
                  CitationAuditOptions
                    { repoRoot = root
                    , sourcesRoot = sourcesRoot
                    , updateLocators = False
                    }
            results <- auditDocuments opts [docPath]
            case results of
              [r] -> do
                r.passed @?= 1
                r.failed @?= 2
                let errs = map (.errorMsg) r.failures
                assertBool "Reports dangling ref" (any ("dangling" `T.isInfixOf`) errs)
                assertBool "Reports unused sidecar key" (any ("unused-key" `T.isInfixOf`) errs)
              _ -> assertFailure "Expected 1 document result"
    , testCase "Skips YAML frontmatter when extracting citation refs and preserves line numbers" $ do
        let mdWithFm =
              T.unlines
                [ "---"
                , "title: \"Sample\""
                , "vetting_notes: \"Lacks [^ignored-fm] inline citations.\""
                , "---"
                , ""
                , "Body claim[^real]."
                ]
        extractMarkdownCitationRefsWithLines mdWithFm @?= [(6, "real")]
        let mdUnterminatedRule =
              T.unlines
                [ "---"
                , "Body claim[^still-scanned]."
                ]
        extractMarkdownCitationRefsWithLines mdUnterminatedRule @?= [(2, "still-scanned")]
    , testCase "Resolves internal repo .md files via source: and formats internal links idempotently" $ do
        let internalLink = "[combat-timelines-and-tempos.md#L42-L44](../synthesis/combat-timelines-and-tempos.md#L42-L44)"
        formatLocator
          (Just "Section 2 ([combat-timelines-and-tempos.md#L1-L2](old.md#L1-L2))")
          internalLink
          @?= "Section 2 (" <> internalLink <> ")"
        sysTmp <- getTemporaryDirectory
        let tmpRoot = sysTmp </> "cardpg-internal-cite-test"
        bracket
          (removePathForcibly tmpRoot >> createDirectoryIfMissing True tmpRoot >> pure tmpRoot)
          removePathForcibly
          $ \tmpDir -> do
            let root = tmpDir </> "repo"
                synDir = root </> "design" </> "research" </> "synthesis"
                subDir = synDir </> "combat"
                sourcesRoot = root </> "design" </> "research" </> "sources"
                baseDoc = synDir </> "base-synthesis.md"
                overviewDoc = subDir </> "_overview.md"
                overviewSc = sidecarPathFor overviewDoc
            createDirectoryIfMissing True subDir
            createDirectoryIfMissing True sourcesRoot
            TIO.writeFile (tmpDir </> "outside.md") "Do not leak me\n"
            TIO.writeFile
              baseDoc
              ( T.unlines
                  [ "# Base Synthesis"
                  , ""
                  , "Line three"
                  , "Sustained parry cadence requires 300 ms minimum."
                  ]
              )
            TIO.writeFile
              overviewDoc
              ( T.unlines
                  [ "# Combat Overview"
                  , ""
                  , "Repo-relative[^i1], relative[^i2], and escape[^bad]."
                  ]
              )
            TIO.writeFile
              overviewSc
              ( T.unlines
                  [ "i1:"
                  , "  source: design/research/synthesis/base-synthesis.md"
                  , "  locator: \"Section 1 ([base-synthesis.md#L99](../old/base-synthesis.md#L99))\""
                  , "  quote: \"Sustained parry cadence requires 300 ms minimum.\""
                  , "  status: unverified"
                  , ""
                  , "i2:"
                  , "  source: ../base-synthesis.md"
                  , "  quote: \"Sustained parry cadence requires 300 ms minimum.\""
                  , "  status: unverified"
                  , ""
                  , "bad:"
                  , "  source: ../../../../../outside.md"
                  , "  quote: \"Do not leak me\""
                  , "  status: unverified"
                  ]
              )
            let opts =
                  CitationAuditOptions
                    { repoRoot = root
                    , sourcesRoot = sourcesRoot
                    , updateLocators = True
                    }
            results1 <- auditDocuments opts [overviewDoc]
            case results1 of
              [r1] -> do
                r1.structuredCitations @?= 3
                r1.passed @?= 2
                r1.failed @?= 1
                r1.locatorUpdatesNeeded @?= 2
                r1.locatorUpdatesWritten @?= 2
                let errs = map (.errorMsg) r1.failures
                assertBool "Rejects path escaping repoRoot" (any ("escapes repository root" `T.isInfixOf`) errs)
              _ -> assertFailure "Expected 1 document result"
            scAfter <- TIO.readFile overviewSc
            assertBool
              "i1 internal link updated"
              ( "  locator: \"Section 1 ([base-synthesis.md#L4](../base-synthesis.md#L4))\""
                  `T.isInfixOf` scAfter
              )
            assertBool
              "i2 internal link inserted"
              ( "  locator: \"[base-synthesis.md#L4](../base-synthesis.md#L4)\""
                  `T.isInfixOf` scAfter
              )
            results2 <- auditDocuments opts [overviewDoc]
            case results2 of
              [r2] -> do
                r2.locatorUpdatesNeeded @?= 0
                r2.locatorUpdatesWritten @?= 0
              _ -> assertFailure "Expected 1 document result on second run"
    , testCase "Design.Audit verifies paired .citations.yaml sidecars and catches orphan sidecars" $ do
        sysTmp <- getTemporaryDirectory
        let tmpRoot = sysTmp </> "cardpg-audit-sidecar-test"
        bracket
          (removePathForcibly tmpRoot >> createDirectoryIfMissing True tmpRoot >> pure tmpRoot)
          removePathForcibly
          $ \root -> do
            let designRoot = root </> "design"
                synDir = designRoot </> "research" </> "synthesis"
                rulesDir = designRoot </> "rules"
                genDir = root </> "core" </> "src" </> "Core" </> "Glossary"
            createDirectoryIfMissing True synDir
            createDirectoryIfMissing True rulesDir
            createDirectoryIfMissing True genDir
            TIO.writeFile (rulesDir </> "keyword-glossary.md") "# Keyword Glossary\n"
            TIO.writeFile (synDir </> "topic.md") "# Topic\n"
            TIO.writeFile (synDir </> "topic.citations.yaml") "{}\n"
            _ <-
              DA.runAudit
                DA.AuditOptions
                  { fix = True
                  , repoRoot = root
                  , designRoot = designRoot
                  }
            resClean <-
              DA.runAudit
                DA.AuditOptions
                  { fix = False
                  , repoRoot = root
                  , designRoot = designRoot
                  }
            resClean.orphanSidecars @?= Set.empty
            resClean.hasFatalError @?= False
            TIO.writeFile (synDir </> "orphan.citations.yaml") "{}\n"
            resOrphan <-
              DA.runAudit
                DA.AuditOptions
                  { fix = False
                  , repoRoot = root
                  , designRoot = designRoot
                  }
            resOrphan.orphanSidecars @?= Set.singleton "research/synthesis/orphan.citations.yaml"
            resOrphan.hasFatalError @?= True
    ]

test_citationTrace :: TestTree
test_citationTrace =
  testGroup
    "Citation Trace CLI"
    [ testCase
        "Scans multi-line usages, ATX headings, and co-cited neighbors while skipping frontmatter/code"
        $ do
          let md =
                T.unlines
                  [ "---"
                  , "title: \"Armor Dynamics\""
                  , "notes: \"Ignore [^fm-ignore]\""
                  , "---"
                  , ""
                  , "# Armor Dynamics"
                  , ""
                  , "## 1. Shield Mechanics"
                  , ""
                  , "Active deflection[^a][^b] beats static[^a] and ignores `[^inline-code]`."
                  , ""
                  , "```markdown"
                  , "Ignore fenced[^fence-ignore]"
                  , "```"
                  , ""
                  , "## 2. Blunt Trauma"
                  , ""
                  , "Second mention[^a] with new neighbor[^c]."
                  ]
              usages = scanCitationUsages md
          Map.keysSet usages @?= Set.fromList ["a", "b", "c"]
          case Map.lookup "a" usages of
            Nothing -> assertFailure "Expected usage for 'a'"
            Just u -> do
              u.citingLines @?= [10, 18]
              u.sectionHeading @?= Just "## 1. Shield Mechanics"
              u.coCitedIds @?= ["b", "c"]
          case Map.lookup "b" usages of
            Nothing -> assertFailure "Expected usage for 'b'"
            Just u -> do
              u.citingLines @?= [10]
              u.sectionHeading @?= Just "## 1. Shield Mechanics"
              u.coCitedIds @?= ["a"]
          case Map.lookup "c" usages of
            Nothing -> assertFailure "Expected usage for 'c'"
            Just u -> do
              u.citingLines @?= [18]
              u.sectionHeading @?= Just "## 2. Blunt Trauma"
              u.coCitedIds @?= ["a"]
    , testCase "Slices 1-based ranges for sub-citation extraction" $ do
        let extMd =
              T.unlines
                [ "# Extraction"
                , "Line 2[^sub1]"
                , "Line 3[^sub2] and `[^code-ignored]` and [^sub1]"
                , "Line 4[^sub3]"
                ]
        scanCitationIdsInRange 2 3 extMd @?= ["sub1", "sub2"]
        scanCitationIdsInRange 3 2 extMd @?= ["sub1", "sub2"]
        scanCitationIdsInRange 4 4 extMd @?= ["sub3"]
    , testCase "Merges overlapping and adjacent line windows" $ do
        mergeWindows [(10, 20), (21, 30), (50, 60), (15, 25), (60, 70)]
          @?= [(10, 30), (50, 70)]
        mergeWindows [] @?= []
    , testCase "Plans shared-source buckets preserving co-cited keys, max-bucket splitting, and filters" $ do
        let md =
              T.unlines
                [ "# Synthesis"
                , ""
                , "## 1. Shields"
                , "Claim[^s1][^p1] and more[^s2] and[^s3] and[^s4] and[^s5]."
                , ""
                , "## 2. Empirical Gaps"
                , "Gap claim[^g1] and vetted[^v1]."
                ]
            usages = scanCitationUsages md
            mkFn cid src st =
              CitationFootnote
                { footnoteId = cid
                , docPath = "doc.citations.yaml"
                , lineNum = 1
                , source = Just src
                , locator = Nothing
                , quote = Just "q"
                , epistemicGrade = Nothing
                , status = st
                }
            fns =
              [ mkFn "s1" "extractions/shields.md" "unverified"
              , mkFn "p1" "warming-2016-primary" "unverified"
              , mkFn "s2" "extractions/shields.md" "unverified"
              , mkFn "s3" "extractions/shields.md" "unverified"
              , mkFn "s4" "extractions/shields.md" "unverified"
              , mkFn "s5" "extractions/shields.md" "unverified"
              , mkFn "g1" "extractions/gaps.md" "unverified"
              , mkFn "v1" "extractions/shields.md" "[vetted: alice 2026-11-27]"
              ]
            opts =
              defaultPlanOptions
                { maxBucket = 4
                , excludeVetted = True
                , excludeGaps = True
                }
            buckets = planAuditBuckets opts usages fns
        -- Same-source co-cited keys stay grouped and split cleanly at maxBucket=4;
        -- different-source key p1 gets its own bucket; vetted v1 and gap g1 are excluded.
        map (.citeIds) buckets @?= [["s1", "s2", "s3", "s4"], ["s5"], ["p1"]]
        assertBool "Excluded vetted" (all (\b -> "v1" `notElem` b.citeIds) buckets)
        assertBool "Excluded gaps" (all (\b -> "g1" `notElem` b.citeIds) buckets)

        -- Co-cited pair within same source stays atomic when packing into maxBucket=3:
        -- s1 alone (size 1), s2 alone (size 1), then s3+s4 co-cited (size 2) -> [s1, s2], [s3, s4]
        let mdSplit =
              T.unlines
                [ "# Synthesis"
                , "## 1. Shields"
                , ""
                , "Line 4[^s1]."
                , "Line 5[^s2]."
                , "Co-cited[^s3][^s4]."
                ]
            usagesSplit = scanCitationUsages mdSplit
            splitBuckets =
              planAuditBuckets
                defaultPlanOptions{maxBucket = 3}
                usagesSplit
                [ mkFn "s1" "extractions/shields.md" "unverified"
                , mkFn "s2" "extractions/shields.md" "unverified"
                , mkFn "s3" "extractions/shields.md" "unverified"
                , mkFn "s4" "extractions/shields.md" "unverified"
                ]
        map (.citeIds) splitBuckets @?= [["s1", "s2"], ["s3", "s4"]]
        let renderedPlan = renderPlan "design/research/synthesis/test.md" defaultPlanOptions{maxBucket = 3} splitBuckets
        assertBool
          "Plan includes ready-to-run command"
          ("./scripts/citation-trace design/research/synthesis/test.md s1 s2" `T.isInfixOf` renderedPlan)
    , testCase "Returns actionable error when target document lacks a .citations.yaml sidecar" $ do
        sysTmp <- getTemporaryDirectory
        let tmpRoot = sysTmp </> "cardpg-trace-no-sidecar-test"
        bracket
          (removePathForcibly tmpRoot >> createDirectoryIfMissing True tmpRoot >> pure tmpRoot)
          removePathForcibly
          $ \root -> do
            let docPath = root </> "orphan.md"
            TIO.writeFile docPath "# Orphan\n\nNo sidecar[^a].\n"
            resTrace <- traceCitations (defaultTraceOptions root (root </> "sources")) docPath ["a"]
            case resTrace of
              Left err -> assertBool "Mentions missing sidecar" (".citations.yaml" `T.isInfixOf` err)
              Right _ -> assertFailure "Expected Left for missing sidecar"
            resPlan <- planDocumentBuckets root docPath defaultPlanOptions
            case resPlan of
              Left err -> assertBool "Mentions missing sidecar in plan" (".citations.yaml" `T.isInfixOf` err)
              Right _ -> assertFailure "Expected Left for missing sidecar in plan"
    , testCase "Resolves 1-hop and 2-hop citations with padded windows, epistemic_grade, and slices" $ do
        sysTmp <- getTemporaryDirectory
        let tmpRoot = sysTmp </> "cardpg-trace-hops-test"
        bracket
          (removePathForcibly tmpRoot >> createDirectoryIfMissing True tmpRoot >> pure tmpRoot)
          removePathForcibly
          $ \root -> do
            let sourcesRoot = root </> "design" </> "research" </> "sources"
                bundleDir = sourcesRoot </> "verisimilitude" </> "primary-2020"
                extrDir = root </> "design" </> "research" </> "extractions"
                synDir = root </> "design" </> "research" </> "synthesis"
                primaryPath = bundleDir </> "extracted.txt"
                extrPath = extrDir </> "armor.md"
                extrSc = sidecarPathFor extrPath
                synPath = synDir </> "combat.md"
                synSc = sidecarPathFor synPath
            createDirectoryIfMissing True bundleDir
            createDirectoryIfMissing True extrDir
            createDirectoryIfMissing True synDir

            -- Primary vaulted source (15 lines)
            TIO.writeFile
              primaryPath
              ( T.unlines
                  [ "Line 1 header"
                  , "Line 2 intro"
                  , "Line 3 context"
                  , "Line 4 context"
                  , "Line 5: Peak blunt force was 4.2 kN across trials."
                  , "Line 6 followup"
                  , "Line 7 context"
                  , "Line 8 context"
                  , "Line 9 context"
                  , "Line 10: Shield boss deflected the blade cleanly."
                  , "Line 11 followup"
                  , "Line 12 context"
                  , "Line 13 context"
                  , "Line 14 context"
                  , "Line 15 footer"
                  ]
              )

            -- Extraction document (1-hop -> primary)
            TIO.writeFile
              extrPath
              ( T.unlines
                  [ "# Armor Extraction"
                  , ""
                  , "## Blunt Force"
                  , "- Measured peak blunt force of 4.2 kN.[^p-blunt]"
                  ]
              )
            TIO.writeFile
              extrSc
              ( T.unlines
                  [ "p-blunt:"
                  , "  source: primary-2020"
                  , "  locator: \"Methods ([extracted.txt#L5](../sources/verisimilitude/primary-2020/extracted.txt#L5))\""
                  , "  quote: \"Peak blunt force was 4.2 kN across trials.\""
                  , "  epistemic_grade: instrumented_lab"
                  , "  status: unverified"
                  ]
              )

            -- Synthesis document (2-hop via extraction + 1-hop direct to primary)
            TIO.writeFile
              synPath
              ( T.unlines
                  [ "# Combat Synthesis"
                  , ""
                  , "## Armor & Shields"
                  , "Blunt trauma reaches 4.2 kN[^syn-blunt] while boss deflects[^syn-boss]."
                  ]
              )
            TIO.writeFile
              synSc
              ( T.unlines
                  [ "syn-blunt:"
                  , "  source: design/research/extractions/armor.md"
                  , "  locator: \"Blunt Force ([armor.md#L4](../extractions/armor.md#L4))\""
                  , "  quote: \"Measured peak blunt force of 4.2 kN.\""
                  , "  epistemic_grade: synthesis_parameter"
                  , "  status: unverified"
                  , ""
                  , "syn-boss:"
                  , "  source: primary-2020"
                  , "  locator: \"Trial 6 ([extracted.txt#L10](../sources/verisimilitude/primary-2020/extracted.txt#L10))\""
                  , "  quote: \"Shield boss deflected the blade cleanly.\""
                  , "  epistemic_grade: practitioner_trial"
                  , "  status: unverified"
                  ]
              )

            -- Trace with padLines = 2 (windows [3..7] and [8..12] are adjacent -> merged into [3..12]!)
            let traceOpts = (defaultTraceOptions root sourcesRoot){padLines = 2}
            eRes <- traceCitations traceOpts synPath ["syn-blunt", "syn-boss"]
            case eRes of
              Left err -> assertFailure ("traceCitations failed: " ++ T.unpack err)
              Right [rBlunt, rBoss] -> do
                rBlunt.warnings @?= []
                rBoss.warnings @?= []
                (rBlunt.footnote >>= (.epistemicGrade)) @?= Just "synthesis_parameter"
                (rBoss.footnote >>= (.epistemicGrade)) @?= Just "practitioner_trial"
                -- 2-hop check for syn-blunt
                length rBlunt.hop2Resolutions @?= 1
                case rBlunt.hop2Resolutions of
                  [h2] -> do
                    h2.subCiteId @?= "p-blunt"
                    (h2.subFootnote >>= (.epistemicGrade)) @?= Just "instrumented_lab"
                    case h2.paddedWindow of
                      Nothing -> assertFailure "Expected Hop 2 padded window"
                      Just w -> do
                        w.startLine @?= 3
                        w.endLine @?= 7
                  _ -> assertFailure "Expected 1 Hop 2 resolution"
                -- 1-hop check for syn-boss
                rBoss.hop2Resolutions @?= []
                case rBoss.hop1Window of
                  Nothing -> assertFailure "Expected Hop 1 padded window"
                  Just w -> do
                    w.startLine @?= 8
                    w.endLine @?= 12
                -- Adjacent primary windows [3..7] and [8..12] merge into [3..12]
                let mergedWins = collectPrimaryWindows [rBlunt, rBoss]
                length mergedWins @?= 1
                case mergedWins of
                  [mw] -> do
                    mw.startLine @?= 3
                    mw.endLine @?= 12
                  _ -> assertFailure "Expected 1 merged primary window"

                -- Render manifest and slices
                let manifest = renderManifest root synPath 2 [rBlunt, rBoss]
                assertBool
                  "Manifest contains epistemic_grade"
                  ("epistemic_grade: synthesis_parameter" `T.isInfixOf` manifest)
                assertBool "Manifest contains hop2 primary" ("p-blunt" `T.isInfixOf` manifest)
                assertBool
                  "Manifest contains merged read window"
                  ("StartLine: 3 | EndLine: 12" `T.isInfixOf` manifest)

                slices <- renderSlices "design/research/synthesis/combat.md" 2 [rBlunt, rBoss]
                assertBool "Slices include line 5" ("5 | Line 5: Peak blunt force" `T.isInfixOf` slices)
                assertBool "Slices include line 10" ("10 | Line 10: Shield boss deflected" `T.isInfixOf` slices)
              Right other -> assertFailure ("Expected 2 resolutions, got " ++ show (length other))
    ]

test_designViewer :: TestTree
test_designViewer =
  testGroup
    "Design Viewer & Markdown Renderer"
    [ testCase "extractLineRange parses single and multi-line #L anchors" $ do
        extractLineRange "Intro, p. 244 ([extracted.md#L9](../sources/x/extracted.md#L9))"
          @?= Just (9, 9)
        extractLineRange "Section 4.1 ([extracted.txt#L112-L114](../sources/x/extracted.txt#L112-L114))"
          @?= Just (112, 114)
        extractLineRange "p. 42 without anchor" @?= Nothing
    , testCase "setCitationStatus updates sidecar and inline status surgically" $ do
        sysTmp <- getTemporaryDirectory
        let tmpRoot = sysTmp </> "cardpg-vet-status-test"
        bracket
          (removePathForcibly tmpRoot >> createDirectoryIfMissing True tmpRoot >> pure tmpRoot)
          removePathForcibly
          $ \root -> do
            let docPath = root </> "sample.md"
                scPath = root </> "sample.citations.yaml"
            TIO.writeFile
              docPath
              ( T.unlines
                  [ "# Sample"
                  , ""
                  , "Sidecar claim[^s1] and inline claim[^i1]."
                  , ""
                  , "[^i1]:"
                  , "    source: inline-src"
                  , "    quote: \"Inline quote\""
                  , "    status: unverified"
                  ]
              )
            TIO.writeFile
              scPath
              ( T.unlines
                  [ "# Keep this comment"
                  , "s1:"
                  , "  source: sidecar-src"
                  , "  locator: \"p. 1\""
                  , "  quote: \"Sidecar quote\""
                  , "  status: unverified"
                  ]
              )
            resSc <- setCitationStatus docPath "s1" "[vetted: alice 2026-11-27]"
            resSc @?= Right scPath
            scContent <- TIO.readFile scPath
            assertBool "Preserves comment" ("# Keep this comment" `T.isInfixOf` scContent)
            case parseSidecarCitations scPath scContent of
              Left err -> assertFailure (T.unpack err)
              Right [fn] -> do
                isVetted fn @?= True
                fn.status @?= "[vetted: alice 2026-11-27]"
              Right other -> assertFailure ("Expected 1 sidecar entry, got " ++ show (length other))

            resInl <- setCitationStatus docPath "i1" "[vetted: alice 2026-11-27]"
            resInl @?= Right docPath
            mdAfter <- TIO.readFile docPath
            case parseMarkdownFootnotes docPath mdAfter of
              [fn] -> isVetted fn @?= True
              other -> assertFailure ("Expected 1 inline footnote, got " ++ show (length other))

            resUnv <- setCitationStatus docPath "s1" "unverified"
            resUnv @?= Right scPath
            scAfterUnv <- TIO.readFile scPath
            case parseSidecarCitations scPath scAfterUnv of
              Right [fn] -> isVetted fn @?= False
              other -> assertFailure ("Expected unverified sidecar entry, got " ++ show other)
    , testCase "renderMarkdown renders GFM tables, citation badges, wikilinks, and math" $ do
        let citeMap =
              Map.fromList
                [ ("c1", CitationRenderInfo 1 True "[vetted: alice 2026-11-27]" "[1] c1")
                , ("c2", CitationRenderInfo 2 False "unverified" "[2] c2")
                ]
            cfg =
              defaultRenderConfig
                { citations = citeMap
                , resolveLink = ("/doc/" <>)
                }
            md =
              T.unlines
                [ "# Title"
                , ""
                , "Burst $\\le 15\\text{ s}$ with [[Vigilance]] and [Rules](core.md).[^c1][^c2][^missing]"
                , ""
                , "| Metric | Value |"
                , "| :--- | ---: |"
                , "| **Power** | $2.1\\times$ |"
                , ""
                , "[^c1]:"
                , "    source: hidden-inline-def"
                ]
            rendered = renderMarkdown cfg md
        assertBool "Renders heading with slug" ("<h1 id=\"title\">" `T.isInfixOf` rendered.renderedHtml)
        assertBool "Renders inline math" ("≤ 15 s" `T.isInfixOf` rendered.renderedHtml)
        assertBool "Renders wikilink" ("class=\"wikilink\"" `T.isInfixOf` rendered.renderedHtml)
        assertBool
          "Rewrites relative link"
          ("href=\"/doc/core.md\"" `T.isInfixOf` rendered.renderedHtml)
        assertBool
          "Renders vetted badge"
          ("class=\"cite-badge cite-vetted\" data-cite-id=\"c1\"" `T.isInfixOf` rendered.renderedHtml)
        assertBool
          "Renders unverified badge"
          ("class=\"cite-badge cite-unverified\" data-cite-id=\"c2\"" `T.isInfixOf` rendered.renderedHtml)
        assertBool
          "Renders missing badge"
          ("class=\"cite-badge cite-missing\" data-cite-id=\"missing\"" `T.isInfixOf` rendered.renderedHtml)
        assertBool
          "Renders GFM table"
          ( "<table>" `T.isInfixOf` rendered.renderedHtml
              && "style=\"text-align:right\"" `T.isInfixOf` rendered.renderedHtml
          )
        assertBool
          "Skips inline footnote def from body"
          (not ("hidden-inline-def" `T.isInfixOf` rendered.renderedHtml))
    , testCase "renderMarkdown renders mermaid code blocks and sets hasMermaid" $ do
        let mdWithMermaid =
              T.unlines
                [ "# Diagram"
                , ""
                , "```mermaid"
                , "flowchart TD"
                , "    A[Start] --> B[End]"
                , "```"
                , ""
                , "```haskell"
                , "x = 1"
                , "```"
                ]
            rendered = renderMarkdown defaultRenderConfig mdWithMermaid
        rendered.hasMermaid @?= True
        assertBool
          "Emits mermaid-block wrapper"
          ("<div class=\"mermaid-block\"><pre class=\"mermaid\">" `T.isInfixOf` rendered.renderedHtml)
        assertBool
          "HTML-escapes mermaid arrows"
          ("A[Start] --&gt; B[End]" `T.isInfixOf` rendered.renderedHtml)
        assertBool
          "Keeps non-mermaid code blocks as pre/code"
          ("<pre><code class=\"language-haskell\">x = 1</code></pre>" `T.isInfixOf` rendered.renderedHtml)
        let mdNoMermaid = "# Plain\n\n```haskell\ny = 2\n```\n"
        (renderMarkdown defaultRenderConfig mdNoMermaid).hasMermaid @?= False
    , testCase "rewriteRelativeDocLink routes design md to /doc and vault sources to /source" $ do
        let repo = "/repo"
            doc = "/repo/design/research/extractions/combat.md"
        rewriteRelativeDocLink repo doc "../synthesis/pacing.md#sec-1"
          @?= "/doc/design/research/synthesis/pacing.md#sec-1"
        rewriteRelativeDocLink repo doc "../sources/verisimilitude/slug/extracted.md#L9"
          @?= "/source/design/research/sources/verisimilitude/slug/extracted.md#L9"
        rewriteRelativeDocLink repo doc "https://example.com"
          @?= "https://example.com"
        rewriteRelativeDocLink repo doc "#local-heading"
          @?= "#local-heading"
    ]
