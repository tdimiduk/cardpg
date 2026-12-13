{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE DeriveFunctor #-}
{-# LANGUAGE FlexibleInstances #-}
{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}

module Core.Rules.Action
  ( ActionDef (..)
  , actionParser
  , layoutActionDef
  ) where

import Control.Applicative (optional)
import Data.Aeson.TH (deriveJSON)
import GHC.Generics (Generic)
import Text.Megaparsec.Char (space, string')

import Core.DSL (Parser, hspace)
import Core.Json (cardpgJsonDef)
import Core.Language (cmdAction, sepArrow)
import Core.Layout (LayoutItem (..), layoutWrapper)
import Core.NonEmptyText (NonEmptyText, getRawText, takeWhilePNonEmptyStripped)
import Core.RichText (RichText, richTextParser, richTextParserWith)
import Core.Rules.Common (betweenParens, effectArrow)

-- | Explicit Crisis or Table Card Actions
-- | e.g. "Action: Push Through (Spend {Red} 10) -> Remove this card."
data ActionDef = ActionDef
  { name :: NonEmptyText
  , cost :: Maybe RichText
  -- ^ Action cost / requirement: e.g. "Spend {Red} 10"
  , effect :: RichText
  -- ^ Effect: e.g. "Remove this card."
  }
  deriving (Show, Eq, Generic)

$(deriveJSON cardpgJsonDef ''ActionDef)

layoutActionDef :: ActionDef -> [LayoutItem]
layoutActionDef def =
  [ Keyword cmdAction
  , Space
  , Literal (getRawText def.name)
  ]
    <> maybe [] (\c -> [Space, Group (layoutWrapper [RichContent c])]) def.cost
    <> [Space, Literal sepArrow, Space, RichContent def.effect]

actionParser :: Parser ActionDef
actionParser = do
  _ <- string' cmdAction
  _ <- space
  name <-
    takeWhilePNonEmptyStripped (Just "Action name") (\c -> c /= '(' && c /= '-' && c /= '→')
  cost <- optional $ betweenParens $ richTextParserWith [')']
  _ <- space
  _ <- effectArrow
  _ <- hspace
  ActionDef name cost <$> richTextParser
