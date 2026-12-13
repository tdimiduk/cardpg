{-# LANGUAGE DerivingStrategies #-}

module ManageCards.Types
  ( CardCategory (..)
  , CardOccurrence (..)
  , CardGroup (..)
  , RewriteResult (..)
  ) where

import Core.Card (CoreCard, RulesStatus)
import Data.Text (Text)

data CardCategory
  = CategoryCore
  | CategoryMartial
  | CategoryArcane
  | CategoryBeasts
  | CategoryHumanoids
  deriving stock (Eq, Show, Ord, Enum, Bounded)

data CardOccurrence = CardOccurrence
  { sourceFile :: FilePath
  , card :: CoreCard
  }
  deriving stock (Eq, Show)

data CardGroup = CardGroup
  { canonicalSlug :: Text
  , baseCard :: CoreCard
  , occurrences :: [CardOccurrence]
  , category :: CardCategory
  , rulesStatus :: RulesStatus
  , legacyNotes :: Maybe Text
  }
  deriving stock (Eq, Show)

data RewriteResult = RewriteResult
  { totalEntries :: Int
  , replacedEntries :: Int
  , preservedRefEntries :: Int
  , retainedInlineEntries :: Int
  , modified :: Bool
  }
  deriving stock (Eq, Show)
