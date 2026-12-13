{-# LANGUAGE OverloadedStrings #-}

module Core.Language where

import Data.Aeson.TH (deriveJSON)
import Data.Text (Text)
import GHC.Generics (Generic)

import Core.Json (cardpgJsonDef)

data TextStyle
  = Bold
  | Italic
  | -- | For "Resolve:", "Setup:", etc.
    GameKeyword
  deriving stock (Eq, Show, Enum, Bounded, Generic)

$(deriveJSON cardpgJsonDef ''TextStyle)

-- Rule Keywords
cmdAttack :: Text
cmdAttack = "Attack"

cmdAction :: Text
cmdAction = "Action:"

cmdDefend :: Text
cmdDefend = "Defend"

cmdApproach :: Text
cmdApproach = "Approach"

cmdOngoing :: Text
cmdOngoing = "Ongoing"

cmdPassive :: Text
cmdPassive = "Passive:"

cmdTask :: Text
cmdTask = "Task:"

cmdWhen :: Text
cmdWhen = "When"

kwCheck :: Text
kwCheck = "Check"

kwTime :: Text
kwTime = "Time"

kwCost :: Text
kwCost = "Cost"

kwRequires :: Text
kwRequires = "Requires"

kwStrength :: Text
kwStrength = "Strength"

kwStr :: Text
kwStr = "Str"

-- Separators
sepArrow :: Text
sepArrow = "→"

sepColon :: Text
sepColon = ":"

sepOpenParen :: Text
sepOpenParen = "("

sepCloseParen :: Text
sepCloseParen = ")"

sepSemi :: Text
sepSemi = ";"

sepComma :: Text
sepComma = ","

-- Styling
styleDelimiter :: TextStyle -> Text
styleDelimiter Bold = "**"
styleDelimiter Italic = "*"
styleDelimiter GameKeyword = "`"
