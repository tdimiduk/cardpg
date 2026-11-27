{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}

module Design.Types
  ( IndexItem (..)
  , docTypeCanonicalTag
  ) where

import Data.Aeson
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.Map.Strict (Map)
import Data.Map.Strict qualified as Map
import Data.Text (Text)
import Data.Text qualified as T
import GHC.Generics (Generic)

-- | Directory items in index.yaml
data IndexItem = IndexItem
  { path :: Maybe FilePath
  , name :: Maybe Text
  , purpose :: Maybe Text
  , tags :: [Text]
  , sourceType :: Maybe Text
  , itemType :: Maybe Text
  , aggregatedTags :: Maybe [Text]
  , components :: Maybe (Map Text FilePath)
  , sheets :: Maybe [Value]
  , rawFields :: Map Text Value
  }
  deriving stock (Show, Eq, Generic)

instance ToJSON IndexItem where
  toJSON item =
    let orderedKeys =
          maybe [] (\n -> [("name", toJSON n)]) item.name
            ++ maybe [] (\p -> [("path", toJSON p)]) item.path
            ++ maybe [] (\st -> [("source_type", toJSON st) | st /= "local_file"]) item.sourceType
            ++ maybe [] (\t -> [("type", toJSON t)]) item.itemType
            ++ maybe [] (\pur -> [("purpose", toJSON pur)]) item.purpose
            ++ [("tags", toJSON item.tags) | not (null item.tags)]
            ++ maybe [] (\at -> [("aggregated_tags", toJSON at)]) item.aggregatedTags
            ++ maybe [] (\c -> [("components", toJSON c)]) item.components
            ++ maybe [] (\s -> [("sheets", toJSON s)]) item.sheets
        extraKeys =
          [ (k, v)
          | (k, v) <- Map.toList item.rawFields
          , k
              `notElem` [ "name"
                        , "path"
                        , "source_type"
                        , "type"
                        , "purpose"
                        , "tags"
                        , "aggregated_tags"
                        , "components"
                        , "sheets"
                        ]
          ]
     in object [Key.fromText k .= v | (k, v) <- orderedKeys ++ extraKeys]

instance FromJSON IndexItem where
  parseJSON = withObject "IndexItem" $ \o -> do
    mPath <- o .:? "path"
    mName <- o .:? "name"
    mPurpose <- o .:? "purpose"
    tagsList <- o .:? "tags" .!= []
    mSourceType <- o .:? "source_type"
    mItemType <- o .:? "type"
    mAggregatedTags <- o .:? "aggregated_tags"
    mComponents <- o .:? "components"
    mSheets <- o .:? "sheets"
    let raw = Map.fromList [(Key.toText k, v) | (k, v) <- KM.toList o]
    pure
      IndexItem
        { path = mPath
        , name = mName
        , purpose = mPurpose
        , tags = tagsList
        , sourceType = mSourceType
        , itemType = mItemType
        , aggregatedTags = mAggregatedTags
        , components = mComponents
        , sheets = mSheets
        , rawFields = raw
        }

-- | Canonical tags for doc_type
docTypeCanonicalTag :: Text -> Text
docTypeCanonicalTag dt =
  case T.toLower (T.strip dt) of
    "extraction" -> "doc-type:empirical-extraction"
    "synthesis" -> "doc-type:research-synthesis"
    "overview" -> "doc-type:research-overview"
    "literature-note" -> "doc-type:literature-note"
    "report" -> "doc-type:research-report"
    "rules" -> "doc-type:rules"
    "module" -> "doc-type:module"
    "iteration" -> "doc-type:iteration"
    "ideation" -> "doc-type:ideation"
    "meta" -> "doc-type:meta"
    "introductory-text" -> "doc-type:introductory-text"
    other -> "doc-type:" <> other
