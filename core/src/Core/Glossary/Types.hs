{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE DerivingStrategies #-}
{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE NoFieldSelectors #-}

module Core.Glossary.Types
  ( GlossaryEntry (..)
  , Glossary (..)
  , mkGlossary
  , fromList
  , fromMap
  , toMap
  , lookupGlossary
  , canonicalSlug
  , pluralize
  , toSlug
  , allEntries
  , summaryText
  ) where

import Data.Aeson (FromJSON (..), ToJSON (..))
import Data.Char (isAlpha, isAlphaNum)
import Data.Map.Strict (Map)
import Data.Map.Strict qualified as Map
import Data.Text (Text)
import Data.Text qualified as T
import GHC.Generics (Generic)

import Core.DSL (toText)
import Core.RichText (RichText)

-- | A single entry in the game rules keyword glossary.
data GlossaryEntry = GlossaryEntry
  { canonical :: Text
  , aliases :: [Text]
  , slug :: Text
  , category :: Text
  , summary :: RichText
  , theme :: Maybe Text
  }
  deriving stock (Show, Eq, Generic)
  deriving anyclass (FromJSON, ToJSON)

-- | Extract plain text from an entry's RichText summary.
summaryText :: GlossaryEntry -> Text
summaryText entry = toText entry.summary

-- | The complete keyword glossary, storing entries indexed by slug,
-- with a secondary reverse-index for looking up entries by canonical name,
-- alias, or slug (case-insensitively).
data Glossary = Glossary
  { entries :: Map Text GlossaryEntry
  , termIndex :: Map Text Text
  }
  deriving stock (Show, Eq, Generic)

-- | JSON serialization emits a flat object keyed by slug, matching export/glossary.json.
instance ToJSON Glossary where
  toJSON g = toJSON g.entries
  toEncoding g = toEncoding g.entries

-- | JSON deserialization parses the map of slug -> GlossaryEntry and builds the lookup index.
instance FromJSON Glossary where
  parseJSON v = do
    entryMap <- parseJSON v
    pure $ mkGlossary entryMap

-- | Construct a 'Glossary' from a map of slug to 'GlossaryEntry'.
mkGlossary :: Map Text GlossaryEntry -> Glossary
mkGlossary m =
  Glossary
    { entries = m
    , termIndex = buildIndex m
    }

-- | Generate the regular English plural form of a keyword or phrase.
-- Returns 'Nothing' if the term is empty or does not end in a letter.
pluralize :: Text -> Maybe Text
pluralize raw =
  let t = T.strip raw
   in case T.unsnoc t of
        Nothing -> Nothing
        Just (prefix, lastChar)
          | not (isAlpha lastChar) -> Nothing
          | otherwise ->
              let lower = T.toLower t
                  endsWithSibilant =
                    any (`T.isSuffixOf` lower) ["ch", "sh", "s", "x", "z"]
                  endsWithConsonantY =
                    lastChar `elem` ("yY" :: String)
                      && case T.unsnoc (T.toLower prefix) of
                        Just (_, prev) -> isAlpha prev && prev `notElem` ("aeiou" :: String)
                        Nothing -> False
               in Just $
                    if endsWithSibilant
                      then t <> "es"
                      else
                        if endsWithConsonantY
                          then prefix <> "ies"
                          else t <> "s"

-- | Build a case-insensitive index mapping canonical names, aliases, slugs,
-- and their regular plural forms to their entry's slug.
-- Exact matches always take precedence over generated plural forms.
buildIndex :: Map Text GlossaryEntry -> Map Text Text
buildIndex m =
  let exactEntries =
        Map.fromList
          [ (normalizeKey key, entry.slug)
          | entry <- Map.elems m
          , key <- entry.slug : entry.canonical : entry.aliases
          ]
      pluralEntries =
        Map.fromList
          [ (normalizeKey plural, entry.slug)
          | entry <- Map.elems m
          , key <- entry.slug : entry.canonical : entry.aliases
          , Just plural <- [pluralize key]
          ]
   in Map.union exactEntries pluralEntries

normalizeKey :: Text -> Text
normalizeKey = T.toLower . T.strip

-- | Construct a 'Glossary' from a list of entries.
fromList :: [GlossaryEntry] -> Glossary
fromList entriesList =
  mkGlossary $ Map.fromList [(e.slug, e) | e <- entriesList]

-- | Synonym for 'mkGlossary'.
fromMap :: Map Text GlossaryEntry -> Glossary
fromMap = mkGlossary

-- | Extract the underlying map of slug -> 'GlossaryEntry'.
toMap :: Glossary -> Map Text GlossaryEntry
toMap g = g.entries

-- | Return all entries in the glossary.
allEntries :: Glossary -> [GlossaryEntry]
allEntries g = Map.elems g.entries

-- | Lookup an entry by canonical name, alias, or slug (case-insensitive).
lookupGlossary :: Text -> Glossary -> Maybe GlossaryEntry
lookupGlossary term g = do
  slug' <- Map.lookup (normalizeKey term) g.termIndex
  Map.lookup slug' g.entries

-- | Return the canonical slug for a term or alias.
-- If the term is recognized in the glossary, returns its canonical slug.
-- Otherwise, returns the slugified version of the given term.
canonicalSlug :: Text -> Glossary -> Text
canonicalSlug term g =
  case Map.lookup (normalizeKey term) g.termIndex of
    Just s -> s
    Nothing -> toSlug term

-- | Convert arbitrary text into a URL/anchor-safe slug.
-- Lowercases and replaces non-alphanumeric characters with hyphens.
toSlug :: Text -> Text
toSlug =
  T.intercalate "-"
    . filter (not . T.null)
    . T.split (not . isAlphaNum)
    . T.toLower
