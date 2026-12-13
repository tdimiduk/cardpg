{-# LANGUAGE FlexibleInstances #-}
{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}

module Core.Rules.Defend
  ( DefendDef (..)
  , defendParser
  , layoutDefendDef
  ) where

import Control.Applicative (optional, (<|>))
import Data.Aeson.TH (deriveJSON)
import Data.List (intersperse)
import Data.Maybe (isJust)
import GHC.Generics (Generic)
import Text.Megaparsec (eof, notFollowedBy, sepBy1, try)
import Text.Megaparsec.Char (char, space1, string, string')

import Core.DSL (Parser, hspace)
import Core.Json (cardpgJsonDef)
import Core.Language (cmdDefend, kwStrength, sepArrow, sepColon)
import Core.Layout (LayoutItem (..))
import Core.RichText (RichText, richTextParser)
import Core.Rules.Common (effectArrow, layoutStackPower)
import Core.Stats (ResourceType, StackPower, resourceSymbol, stackPowerParser)

-- | Defend Stack Ability
-- | e.g. "Defend {Red}: Strength = {Red} + 1"
-- | or   "Defend {Red} | {Yellow}: Strength = {Yellow} + 1"
-- | or   "Defend {Yellow}: Defend any Color; Riposte {Yellow} 6 if 0 flips"
data DefendDef = DefendDef
  { colors :: [ResourceType]
  , power :: Maybe StackPower
  , effect :: Maybe RichText
  }
  deriving stock (Show, Eq, Generic)

$(deriveJSON cardpgJsonDef ''DefendDef)

layoutDefendDef :: DefendDef -> [LayoutItem]
layoutDefendDef def =
  [Keyword cmdDefend]
    <> ( if null def.colors
           then []
           else Space : intersperse (Literal " | ") (map (`Symbol` Nothing) def.colors)
       )
    <> [Literal sepColon]
    <> maybe [] (\p -> [Space, Keyword kwStrength, Literal " = "] <> layoutStackPower p) def.power
    <> case def.effect of
      Nothing -> []
      Just e
        | isJust def.power -> [Space, Literal sepArrow, Space, RichContent e]
        | otherwise -> [Space, RichContent e]

defendParser :: Parser DefendDef
defendParser = do
  _ <- string' cmdDefend
  cols <-
    try
      ( do
          space1
          cs <- sepBy1 resourceSymbol (try (hspace *> char '|' *> hspace))
          hspace
          pure cs
      )
      <|> pure []
  _ <- string sepColon
  hspace
  mPower <- optional $ try $ do
    p <- stackPowerParser
    hspace
    eof <|> (effectArrow >> hspace)
    pure p
  mEffect <- optional (notFollowedBy eof *> richTextParser)
  pure $ DefendDef cols mPower mEffect
