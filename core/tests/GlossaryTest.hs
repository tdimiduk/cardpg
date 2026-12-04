{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}

module GlossaryTest (test_glossary) where

import Data.Aeson (decode, encode)
import Data.ByteString.Lazy.Char8 qualified as BL
import System.Directory (doesFileExist)
import Test.Tasty
import Test.Tasty.HUnit

import Core.DSL (TextRep (..), parseText)
import Core.Glossary
import Core.RichText (RichText)

sampleGlossaryJson :: BL.ByteString
sampleGlossaryJson =
  "{\n\
  \  \"color\": {\n\
  \    \"canonical\": \"Color\",\n\
  \    \"aliases\": [\"Colors\"],\n\
  \    \"slug\": \"color\",\n\
  \    \"category\": \"The Three Colors\",\n\
  \    \"summary\": \"How approaches and abilities are classified and actions are adjudicated.\",\n\
  \    \"theme\": null\n\
  \  },\n\
  \  \"red\": {\n\
  \    \"canonical\": \"Red\",\n\
  \    \"aliases\": [],\n\
  \    \"slug\": \"red\",\n\
  \    \"category\": \"The Three Colors\",\n\
  \    \"summary\": \"One of the game's Colors. The color of Force, Endurance, Presence, Passion, Dominion.\",\n\
  \    \"theme\": \"red\"\n\
  \  }\n\
  \}"

test_glossary :: TestTree
test_glossary =
  testGroup
    "Glossary Tests"
    [ testCase "Decodes brief sample JSON accurately" $ do
        case decode sampleGlossaryJson of
          Nothing -> assertFailure "Failed to decode sampleGlossaryJson"
          Just g -> do
            let colorEntry = lookupGlossary "Color" g
            case colorEntry of
              Nothing -> assertFailure "Could not find 'Color' entry"
              Just e -> do
                assertEqual "Canonical name" "Color" e.canonical
                assertEqual "Aliases" ["Colors"] e.aliases
                assertEqual "Slug" "color" e.slug
                assertEqual "Category" "The Three Colors" e.category
                assertEqual "Theme is Nothing" Nothing e.theme

            let redEntry = lookupGlossary "Red" g
            case redEntry of
              Nothing -> assertFailure "Could not find 'Red' entry"
              Just e -> do
                assertEqual "Canonical name" "Red" e.canonical
                assertEqual "Theme" (Just "red") e.theme
    , testCase "JSON roundtrip preserves data" $ do
        case (decode sampleGlossaryJson :: Maybe Glossary) of
          Nothing -> assertFailure "Initial decode failed"
          Just g -> do
            let reencoded = encode g
            case (decode reencoded :: Maybe Glossary) of
              Nothing -> assertFailure "Decode after encode failed"
              Just g' -> assertEqual "Roundtrip glossary equality" g g'
    , testCase "Lookup by canonical, alias, slug, and case-insensitively" $ do
        case decode sampleGlossaryJson of
          Nothing -> assertFailure "Decode failed"
          Just g -> do
            -- Canonical
            assertEqual "Lookup 'Color'" (Just "color") ((\e -> e.slug) <$> lookupGlossary "Color" g)
            -- Alias
            assertEqual "Lookup alias 'Colors'" (Just "color") ((\e -> e.slug) <$> lookupGlossary "Colors" g)
            -- Slug
            assertEqual "Lookup slug 'color'" (Just "color") ((\e -> e.slug) <$> lookupGlossary "color" g)
            -- Mixed case
            assertEqual "Lookup 'cOLoRs'" (Just "color") ((\e -> e.slug) <$> lookupGlossary "cOLoRs" g)
            -- Unknown
            assertEqual "Lookup unknown" Nothing (lookupGlossary "Nonexistent" g)
    , testCase "canonicalSlug resolves known terms to canonical slug and falls back to toSlug" $ do
        case decode sampleGlossaryJson of
          Nothing -> assertFailure "Decode failed"
          Just g -> do
            assertEqual "Canonical 'Color'" "color" (canonicalSlug "Color" g)
            assertEqual "Alias 'Colors'" "color" (canonicalSlug "Colors" g)
            assertEqual "Fallback 'Crisis Time'" "crisis-time" (canonicalSlug "Crisis Time" g)
    , testCase "toSlug formats strings cleanly" $ do
        assertEqual "Multi-word" "crisis-time" (toSlug "Crisis Time")
        assertEqual "Special chars" "colors-of-action" (toSlug "Colors of Action!")
        assertEqual "Numbers" "severity-1" (toSlug "Severity 1")
    , testCase "pluralize handles regular English pluralization rules" $ do
        assertEqual "Regular +s" (Just "Colors") (pluralize "Color")
        assertEqual "Multi-word +s" (Just "Action Stacks") (pluralize "Action Stack")
        assertEqual "Sibilant -ch +es" (Just "Approaches") (pluralize "Approach")
        assertEqual "Sibilant -s +es" (Just "Statuses") (pluralize "Status")
        assertEqual "Sibilant -sh +es" (Just "Clashes") (pluralize "Clash")
        assertEqual "Sibilant -x +es" (Just "Boxes") (pluralize "Box")
        assertEqual "Consonant + y -> ies" (Just "Severities") (pluralize "Severity")
        assertEqual "Vowel + y -> ys" (Just "Plays") (pluralize "Play")
        assertEqual "Trailing digit -> Nothing" Nothing (pluralize "Severity 1")
        assertEqual "Trailing bracket -> Nothing" Nothing (pluralize "Divert: [N]")
        assertEqual "Empty -> Nothing" Nothing (pluralize "")
    , testCase
        "Automatic plural lookup works for canonical terms and aliases without explicit plural aliases"
        $ do
          let g =
                fromList
                  [ GlossaryEntry "Color" [] "color" "The Three Colors" "A color." Nothing
                  , GlossaryEntry "Approach" [] "approach" "Action Types" "An approach." Nothing
                  , GlossaryEntry "Severity" [] "severity" "Action Resolution" "A severity." Nothing
                  , GlossaryEntry "Stack" ["Action Stack"] "stack" "Pacing" "A stack." Nothing
                  ]
          assertEqual
            "Plural canonical 'Colors'"
            (Just "color")
            ((\e -> e.slug) <$> lookupGlossary "Colors" g)
          assertEqual
            "Plural -es 'Approaches'"
            (Just "approach")
            ((\e -> e.slug) <$> lookupGlossary "Approaches" g)
          assertEqual
            "Plural -ies 'Severities'"
            (Just "severity")
            ((\e -> e.slug) <$> lookupGlossary "Severities" g)
          assertEqual
            "Plural alias 'Action Stacks'"
            (Just "stack")
            ((\e -> e.slug) <$> lookupGlossary "Action Stacks" g)
          assertEqual
            "Case-insensitive plural 'action stacks'"
            (Just "stack")
            ((\e -> e.slug) <$> lookupGlossary "action stacks" g)
          assertEqual "canonicalSlug plural 'Approaches'" "approach" (canonicalSlug "Approaches" g)
          assertEqual "canonicalSlug plural alias 'Action Stacks'" "stack" (canonicalSlug "Action Stacks" g)
    , testCase "Exact matches take precedence over auto-generated plurals" $ do
        let g =
              fromList
                [ GlossaryEntry "Card" [] "card" "Core" "A card." Nothing
                , GlossaryEntry "Cards" [] "cards" "Core" "Explicit plural entry." Nothing
                ]
        assertEqual
          "Exact 'Cards' wins over plural of 'Card'"
          (Just "cards")
          ((\e -> e.slug) <$> lookupGlossary "Cards" g)
    , testCase "Decodes exported export/glossary.json from disk when present" $ do
        exists <- doesFileExist "export/glossary.json"
        if not exists
          then pure ()
          else do
            content <- BL.readFile "export/glossary.json"
            case (decode content :: Maybe Glossary) of
              Nothing -> assertFailure "Failed to decode export/glossary.json"
              Just g -> do
                assertBool "Has at least 20 entries" (length (allEntries g) >= 20)
                assertEqual
                  "Finds 'Crisis Time'"
                  (Just "crisis-time")
                  ((\e -> e.slug) <$> lookupGlossary "Crisis Time" g)
                assertEqual
                  "Finds plural alias 'Action Stacks'"
                  (Just "stack")
                  ((\e -> e.slug) <$> lookupGlossary "Action Stacks" g)
    , testCase "Canonical compiled glossary is populated and resolves plurals automatically" $ do
        assertBool "Has at least 20 entries" (length (allEntries glossary) >= 20)
        assertEqual
          "Finds 'Crisis Time'"
          (Just "crisis-time")
          ((\e -> e.slug) <$> lookupGlossary "Crisis Time" glossary)
        assertEqual
          "Finds plural alias 'Action Stacks'"
          (Just "stack")
          ((\e -> e.slug) <$> lookupGlossary "Action Stacks" glossary)
        assertEqual
          "Finds plural 'Colors'"
          (Just "color")
          ((\e -> e.slug) <$> lookupGlossary "Colors" glossary)
        assertEqual
          "Finds plural 'Approaches'"
          (Just "approach")
          ((\e -> e.slug) <$> lookupGlossary "Approaches" glossary)
        assertEqual
          "Finds plural alias 'Fatigue Cards'"
          (Just "fatigue")
          ((\e -> e.slug) <$> lookupGlossary "Fatigue Cards" glossary)
    , testCase "RichText parses and roundtrips [[Wikilink]] and [[Target|Label]]" $ do
        let input1 = "Use [[Action]] to strike."
        case parseText input1 of
          Left err -> assertFailure ("Failed to parse wikilink: " ++ err)
          Right (rt :: RichText) -> do
            assertEqual "Roundtrips wikilink" input1 (toText rt)
        let input2 = "Perform [[Crisis Time|tactical mode]] now."
        case parseText input2 of
          Left err -> assertFailure ("Failed to parse piped wikilink: " ++ err)
          Right (rt :: RichText) -> do
            assertEqual "Roundtrips piped wikilink" input2 (toText rt)
    ]
