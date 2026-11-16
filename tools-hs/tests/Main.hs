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
  , FileBundleEntry (..)
  , LandscapeEntry (..)
  , classifyAuthority
  , computeDynamicFence
  , renderBundle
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
  , sidecarPathFor
  , splitQuoteSegments
  , splitSourceLines
  , updateDocumentLocatorsInFile
  )
import Design.Frontmatter
import Design.Glossary
  ( generateGlossaryHaskellSource
  , parseGlossaryEntries
  , validateGlossaryReferences
  )
import Design.Index
import Design.TOC
import Design.Types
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
    , test_frontmatter
    , test_scaffolding
    , test_indexOps
    , test_tocNormalization
    , test_cardManagement
    , test_bundler
    , test_citations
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

test_frontmatter :: TestTree
test_frontmatter =
  testGroup
    "Frontmatter Parsing & Schema"
    [ testCase "Extracts valid frontmatter and body" $ do
        let sample =
              "---\ntitle: Test Doc\ndoc_type: rules\ntrack: ludology\norigin: Human authored\nepistemic_status:\n  confidence: high\n  vetted_by_human: true\n---\n\n# Body heading\nBody text."
        case extractFrontmatterText sample of
          Left err -> assertFailure err
          Right Nothing -> assertFailure "Expected frontmatter"
          Right (Just (yamlText, bodyText)) -> do
            assertBool "Body contains heading" ("# Body heading" `T.isInfixOf` bodyText)
            case parseFrontmatter yamlText of
              Left err -> assertFailure err
              Right (fm, errs) -> do
                assertEqual "Schema errors" [] errs
                assertEqual "Title" "Test Doc" fm.title
                assertEqual "DocType" "rules" fm.docType
                assertEqual "Track" (Just Ludology) fm.track
                assertEqual "Origin" (Just "Human authored") fm.origin
                case fm.epistemicStatus of
                  Nothing -> assertFailure "Expected epistemicStatus"
                  Just es -> do
                    assertEqual "Confidence" High es.confidence
                    assertEqual "Vetted" (VettedBool True) es.vettedByHuman
    , testCase "Catches obsolete 'status' in epistemic_status" $ do
        let sampleYaml =
              "title: Obsolete Test\ndoc_type: rules\ntrack: ludology\norigin: test\nepistemic_status:\n  status: active\n  confidence: high\n  vetted_by_human: true\n"
        case parseFrontmatter sampleYaml of
          Left err -> assertFailure err
          Right (_, errs) -> do
            assertBool "Contains obsolete status error" (any ("Obsolete field 'status'" `isInfixOfStr`) errs)
    , testCase "Catches invalid confidence tier" $ do
        let sampleYaml =
              "title: Bad Conf\ndoc_type: rules\ntrack: ludology\norigin: test\nepistemic_status:\n  confidence: ultra-high\n  vetted_by_human: true\n"
        case parseFrontmatter sampleYaml of
          Left err -> assertFailure err
          Right (_, errs) -> do
            assertBool "Contains invalid confidence error" (any ("Invalid 'confidence'" `isInfixOfStr`) errs)
    ]
  where
    isInfixOfStr needle haystack = needle `T.isInfixOf` T.pack haystack

test_scaffolding :: TestTree
test_scaffolding =
  testGroup
    "Frontmatter Scaffolding"
    [ testCase "Scaffolds synthesis doc under research/synthesis" $ do
        let content = "# Dynamic Injury Mechanics\n\nFirst paragraph of text."
            (fm, newContent) = scaffoldFrontmatter "research/synthesis/injury-mechanics.md" content
        assertEqual "Title from heading" "Dynamic Injury Mechanics" fm.title
        assertEqual "DocType" "synthesis" fm.docType
        assertEqual "Track" (Just Verisimilitude) fm.track
        assertBool "Contains --- fence" ("---\n" `T.isPrefixOf` newContent)
        assertBool "Contains body" ("First paragraph" `T.isInfixOf` newContent)
    , testCase "Scaffolds extraction doc under research/extractions" $ do
        let content = "# Dynamic Injury Mechanics\n\nFirst paragraph of text."
            (fm, _) = scaffoldFrontmatter "research/extractions/injury-mechanics.md" content
        assertEqual "DocType" "extraction" fm.docType
        assertEqual "Track" (Just Verisimilitude) fm.track
    , testCase "Scaffolds overview doc for _overview.md under research/synthesis" $ do
        let content = "# Combat Overview\n\nDomain overview."
            (fm, _) = scaffoldFrontmatter "research/synthesis/combat/_overview.md" content
        assertEqual "DocType" "overview" fm.docType
        assertEqual "Track" (Just Verisimilitude) fm.track
    , testCase "Scaffolds synthesis doc under research/consequences" $ do
        let content = "# Combat Consequences\n\nConsequence table."
            (fm, _) = scaffoldFrontmatter "research/consequences/consequences-combat.md" content
        assertEqual "DocType" "synthesis" fm.docType
        assertEqual "Track" (Just Verisimilitude) fm.track
    ]

test_indexOps :: TestTree
test_indexOps =
  testGroup
    "Index Operations"
    [ testCase "Extracts leading comment header" $ do
        let yamlContent = "# Header line 1\n# Header line 2\n\nroot_key:\n  child: value\n"
            (header, rest) = extractHeaderComments yamlContent
        assertEqual "Header comments" "# Header line 1\n# Header line 2\n\n" header
        assertEqual "Rest" "root_key:\n  child: value\n" rest
    , testCase "Resolves index target based on path" $ do
        assertEqual
          "extractions target"
          ("research/index.yaml", ["design_process_and_research", "empirical_extractions"])
          (resolveIndexTarget "research/extractions/foo.md" "extraction")
        assertEqual
          "synthesis target"
          ("research/index.yaml", ["design_process_and_research", "research_synthesis"])
          (resolveIndexTarget "research/synthesis/foo.md" "synthesis")
        assertEqual
          "consequences target"
          ("research/index.yaml", ["design_process_and_research", "consequence_databases"])
          (resolveIndexTarget "research/consequences/consequences-combat.md" "synthesis")
        assertEqual
          "readings target"
          ("research/index.yaml", ["design_process_and_research", "design_theory_and_readings"])
          (resolveIndexTarget "research/theory/readings/bar.md" "literature-note")
        assertEqual
          "iteration target"
          ("iteration/index.yaml", ["active_design_exploration", "ideation_and_sketches"])
          (resolveIndexTarget "iteration/sketch.md" "iteration")
        assertEqual
          "module target"
          ("index.yaml", ["game_system_and_rules", "modules"])
          (resolveIndexTarget "rules/modules/mod.md" "module")
    ]

test_tocNormalization :: TestTree
test_tocNormalization =
  testGroup
    "TOC Normalization"
    [ testCase "Normalizes table separators and synced footers" $ do
        let block1 =
              "<!-- BEGIN AUTO-TOC -->\n| Col1 | Col2 |\n| :--- | :--- |\n| A | B |\n\n_Last synced from `design/index.yaml` via `tools/audit_index.py`._\n<!-- END AUTO-TOC -->"
            block2 =
              "<!-- BEGIN AUTO-TOC -->\n| Col1 | Col2 |\n| :--- | :--- |\n| A | B |\n\n*Last synced from `design/index.yaml` via `audit-index`.*\n<!-- END AUTO-TOC -->"
        assertEqual "Normalized equality" (normalizeMarkdownBlock block1) (normalizeMarkdownBlock block2)
    , testCase "Normalizes escaped markdown asterisks and underscores in cells" $ do
        let block1 =
              "<!-- BEGIN AUTO-TOC -->\n| Document | Summary |\n| :--- | :--- |\n| [Doc](doc.md) | \\*\\*Bold\\*\\* and \\_under\\_ |\n\n_Last synced from `design/index.yaml` via `audit-index`._\n<!-- END AUTO-TOC -->"
            block2 =
              "<!-- BEGIN AUTO-TOC -->\n| Document | Summary |\n| :--- | :--- |\n| [Doc](doc.md) | **Bold** and _under_ |\n\n_Last synced from `design/index.yaml` via `audit-index`._\n<!-- END AUTO-TOC -->"
        assertEqual "Normalized equality" (normalizeMarkdownBlock block1) (normalizeMarkdownBlock block2)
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
        assertBool "Ignores regular defend" (not (checkLegacyDefense "defend against attack"))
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
        "Authority Tier Classification"
        [ testCase "Canonical rules" $
            classifyAuthority "design/rules/core-rules.md" @?= CanonicalRule
        , testCase "Design philosophy" $
            classifyAuthority "design/philosophy/design-precepts.md" @?= DesignPhilosophy
        , testCase "System design standards" $
            classifyAuthority ".agent/standards/systems_design_standards.md" @?= SystemDesignStandard
        , testCase "Math baseline" $
            classifyAuthority "data/math-baseline.md" @?= CanonicalMathBaseline
        , testCase "Active iteration" $
            classifyAuthority "design/iteration/fatigue/proposal.md" @?= ActiveIteration
        , testCase "Research synthesis" $
            classifyAuthority "design/research/synthesis/armor.md" @?= EmpiricalResearchSynthesis
        , testCase "Research extractions" $
            classifyAuthority "design/research/extractions/armor.md" @?= EmpiricalResearchSynthesis
        , testCase "Research consequences" $
            classifyAuthority "design/research/consequences/consequences-combat.md"
              @?= EmpiricalResearchSynthesis
        , testCase "Research report" $
            classifyAuthority "design/research/reports/archery-tests.md" @?= EmpiricalResearchReport
        , testCase "Canonical cards" $
            classifyAuthority "data/cards/core-combat.yaml" @?= CanonicalCardYaml
        , testCase "Engine Haskell AST" $
            classifyAuthority "core/src/Core/Types.hs" @?= EngineHaskellAst
        , testCase "Archived and outdated" $ do
            classifyAuthority "design/archive/old-rules.md" @?= ArchivedDeprecated
            classifyAuthority "design/rules/core-rules.md.outdated" @?= ArchivedDeprecated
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
        [ testCase "Renders all required sections and directives" $ do
            let cfg =
                  BundleConfig
                    { topic = "Fatigue & Armor Balance"
                    , framing = Just "1. How does fatigue interact with heavy armor?\n2. Are dice math within bounds?"
                    , output = "export/test-bundle.md"
                    , inputFiles = ["design/rules/core-rules.md"]
                    , timestamp = Just "2026-10-14 12:00"
                    }
                entry =
                  FileBundleEntry
                    { relPath = "design/rules/core-rules.md"
                    , authorityTier = CanonicalRule
                    , description = "The foundational player-facing rules."
                    , content = "# Core Rules\n\n```yaml\nsample: true\n```\n"
                    , lineCount = 5
                    , charCount = 35
                    , estimatedTokens = 8
                    , fence = "`````"
                    , langTag = "markdown"
                    }
                landscape =
                  [ LandscapeEntry
                      { relPath = "design/rules/modules/clocks-and-fronts.md"
                      , authorityTier = CanonicalRule
                      , description = "Pressure tracking and countdown clocks."
                      }
                  ]
                rendered = renderBundle cfg "2026-10-14 12:00" [entry] landscape
            assertBool
              "Contains topic header"
              ("# CARDPG DESIGN BUNDLE: Fatigue & Armor Balance" `T.isInfixOf` rendered)
            assertBool "Contains timestamp" ("Generated: 2026-10-14 12:00" `T.isInfixOf` rendered)
            assertBool
              "Contains Lead Systems Designer directive"
              ("Directive for AI (Lead Systems Designer)" `T.isInfixOf` rendered)
            assertBool
              "Contains Boundary Awareness"
              ("Repository Context & Boundary Awareness" `T.isInfixOf` rendered)
            assertBool
              "Contains Framing Section"
              ("## 2. Discussion Framing & Open Questions" `T.isInfixOf` rendered)
            assertBool
              "Contains Framing Content"
              ("How does fatigue interact with heavy armor?" `T.isInfixOf` rendered)
            assertBool "Contains Wrap-Up Protocol" ("## 3. Wrap-Up & Return Protocol" `T.isInfixOf` rendered)
            assertBool
              "Contains File Manifest"
              ("## 4. Included File Manifest & Authority Tiers" `T.isInfixOf` rendered)
            assertBool
              "Contains Manifest Line with Authority"
              ("CANONICAL RULE (Live System Law)" `T.isInfixOf` rendered)
            assertBool
              "Contains Landscape Section"
              ("## 5. Broader Repository Landscape (Available on Request)" `T.isInfixOf` rendered)
            assertBool
              "Contains Landscape item"
              ("design/rules/modules/clocks-and-fronts.md" `T.isInfixOf` rendered)
            assertBool
              "Contains Source Documents Section"
              ("## 6. Verbatim Source Documents" `T.isInfixOf` rendered)
            assertBool "Contains File Fencing" ("`````markdown\n# Core Rules" `T.isInfixOf` rendered)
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
    , testCase "Design.Audit exempts paired .citations.yaml sidecars and catches orphan sidecars" $ do
        sysTmp <- getTemporaryDirectory
        let tmpRoot = sysTmp </> "cardpg-audit-sidecar-test"
        bracket
          (removePathForcibly tmpRoot >> createDirectoryIfMissing True tmpRoot >> pure tmpRoot)
          removePathForcibly
          $ \root -> do
            let designRoot = root </> "design"
                synDir = designRoot </> "research" </> "synthesis"
                rulesDir = designRoot </> "rules"
                iterDir = designRoot </> "iteration"
                archDir = designRoot </> "archive"
                genDir = root </> "core" </> "src" </> "Core" </> "Glossary"
            createDirectoryIfMissing True synDir
            createDirectoryIfMissing True rulesDir
            createDirectoryIfMissing True iterDir
            createDirectoryIfMissing True archDir
            createDirectoryIfMissing True genDir
            TIO.writeFile
              (designRoot </> "index.yaml")
              ( T.unlines
                  [ "design_process_and_research:"
                  , "  research_synthesis:"
                  , "    - path: research/synthesis/topic.md"
                  , "      name: \"Topic\""
                  , "      tags: [doc-type:research-synthesis]"
                  , "game_system_and_rules:"
                  , "  - path: rules/keyword-glossary.md"
                  , "    name: \"Keyword Glossary\""
                  , "    tags: [doc-type:rules]"
                  , "documentation:"
                  , "  - path: README.md"
                  , "    name: \"Root README\""
                  , "  - path: iteration/README.md"
                  , "    name: \"Iteration README\""
                  , "  - path: research/README.md"
                  , "    name: \"Research README\""
                  , "  - path: archive/README.md"
                  , "    name: \"Archive README\""
                  ]
              )
            let emptyToc = "<!-- BEGIN AUTO-TOC -->\n<!-- END AUTO-TOC -->\n"
            TIO.writeFile (designRoot </> "README.md") emptyToc
            TIO.writeFile (iterDir </> "README.md") emptyToc
            TIO.writeFile (designRoot </> "research" </> "README.md") emptyToc
            TIO.writeFile (archDir </> "README.md") emptyToc
            TIO.writeFile (rulesDir </> "keyword-glossary.md") "# Keyword Glossary\n"
            TIO.writeFile
              (synDir </> "topic.md")
              ( T.unlines
                  [ "---"
                  , "title: \"Topic\""
                  , "doc_type: \"synthesis\""
                  , "track: \"verisimilitude\""
                  , "origin: \"AI synthesized\""
                  , "epistemic_status:"
                  , "  confidence: \"high\""
                  , "  audited_by: \"test\""
                  , "  vetted_by_human: false"
                  , "  vetting_notes: \"test\""
                  , "---"
                  , ""
                  , "# Topic"
                  ]
              )
            TIO.writeFile (synDir </> "topic.citations.yaml") "{}\n"
            _ <-
              DA.runAudit
                DA.AuditOptions
                  { strict = False
                  , fix = True
                  , repoRoot = root
                  , designRoot = designRoot
                  }
            resClean <-
              DA.runAudit
                DA.AuditOptions
                  { strict = False
                  , fix = False
                  , repoRoot = root
                  , designRoot = designRoot
                  }
            resClean.unindexedInRepo @?= Set.empty
            resClean.orphanSidecars @?= Set.empty
            resClean.hasFatalError @?= False
            TIO.writeFile (synDir </> "orphan.citations.yaml") "{}\n"
            resOrphan <-
              DA.runAudit
                DA.AuditOptions
                  { strict = False
                  , fix = False
                  , repoRoot = root
                  , designRoot = designRoot
                  }
            resOrphan.unindexedInRepo @?= Set.empty
            resOrphan.orphanSidecars @?= Set.singleton "research/synthesis/orphan.citations.yaml"
            resOrphan.hasFatalError @?= True
    ]
