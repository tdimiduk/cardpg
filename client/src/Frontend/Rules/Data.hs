{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}

-- |
-- Module: Frontend.Rules.Data
-- Description: Compile-time embedded rules, keyword glossary, and colors documentation.
module Frontend.Rules.Data
  ( RulesTab (..)
  , DocId
  , embeddedRulesDoc
  , embeddedReadingTheCardsDoc
  , embeddedGlossaryDoc
  , embeddedColorsDoc
  , embeddedDocs
  , embeddedCardCatalog
  , lookupDoc
  , lookupCard
  , rulesTabTitle
  , allRulesTabs
  ) where

import Core.Card (CustomCard)
import Data.Aeson (eitherDecodeStrict')
import Data.ByteString (ByteString)
import Data.FileEmbed (embedFile, makeRelativeToProject)
import Data.Map.Strict (Map)
import Data.Map.Strict qualified as Map
import Data.Text (Text)
import Data.Text qualified as T
import Text.Pandoc.Definition (Pandoc (..), nullMeta)

-- | Tab identifiers for in-app rules viewer.
data RulesTab = TabCoreRules | TabReadingTheCards | TabGlossary | TabColors
  deriving stock (Eq, Ord, Enum, Bounded, Show)

-- | Type alias for document identification matching the design brief.
type DocId = RulesTab

rulesRaw :: ByteString
rulesRaw = $(makeRelativeToProject "static/rules.json" >>= embedFile)

readingTheCardsRaw :: ByteString
readingTheCardsRaw = $(makeRelativeToProject "static/reading-the-cards.json" >>= embedFile)

glossaryAstRaw :: ByteString
glossaryAstRaw = $(makeRelativeToProject "static/glossary-ast.json" >>= embedFile)

colorsRaw :: ByteString
colorsRaw = $(makeRelativeToProject "static/colors.json" >>= embedFile)

cardsRaw :: ByteString
cardsRaw = $(makeRelativeToProject "static/cards.json" >>= embedFile)

-- | Core rules Pandoc AST eagerly decoded at compile time.
embeddedRulesDoc :: Pandoc
embeddedRulesDoc = case eitherDecodeStrict' rulesRaw of
  Left _err -> Pandoc nullMeta []
  Right p -> p

-- | Reading the Cards Pandoc AST eagerly decoded at compile time.
embeddedReadingTheCardsDoc :: Pandoc
embeddedReadingTheCardsDoc = case eitherDecodeStrict' readingTheCardsRaw of
  Left _err -> Pandoc nullMeta []
  Right p -> p

-- | Keyword glossary documentation Pandoc AST eagerly decoded at compile time.
embeddedGlossaryDoc :: Pandoc
embeddedGlossaryDoc = case eitherDecodeStrict' glossaryAstRaw of
  Left _err -> Pandoc nullMeta []
  Right p -> p

-- | Colors of Action Pandoc AST eagerly decoded at compile time.
embeddedColorsDoc :: Pandoc
embeddedColorsDoc = case eitherDecodeStrict' colorsRaw of
  Left _err -> Pandoc nullMeta []
  Right p -> p

-- | Pre-indexed mapping of documents by tab identifier.
embeddedDocs :: Map DocId Pandoc
embeddedDocs =
  Map.fromList
    [ (TabCoreRules, embeddedRulesDoc)
    , (TabReadingTheCards, embeddedReadingTheCardsDoc)
    , (TabGlossary, embeddedGlossaryDoc)
    , (TabColors, embeddedColorsDoc)
    ]

-- | Pre-indexed card catalog decoded from static/cards.json at compile time.
embeddedCardCatalog :: Map Text CustomCard
embeddedCardCatalog = case eitherDecodeStrict' cardsRaw of
  Left _err -> Map.empty
  Right m -> m

-- | Lookup document AST by tab, with empty Pandoc fallback.
lookupDoc :: DocId -> Pandoc
lookupDoc docId = Map.findWithDefault (Pandoc nullMeta []) docId embeddedDocs

-- | Case-insensitive lookup of a card by name or master ID.
lookupCard :: Text -> Map Text CustomCard -> Maybe CustomCard
lookupCard key = Map.lookup (T.toLower (T.strip key))

-- | Human-readable title for each rules tab.
rulesTabTitle :: RulesTab -> Text
rulesTabTitle = \case
  TabCoreRules -> "Core Rules"
  TabReadingTheCards -> "Reading the Cards"
  TabGlossary -> "Keyword Glossary"
  TabColors -> "Colors of Action"

-- | List of all rules tabs in canonical order.
allRulesTabs :: [RulesTab]
allRulesTabs = [minBound .. maxBound]
