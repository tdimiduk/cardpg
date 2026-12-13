{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}

module ManageCards.Export
  ( exportMasterCatalog
  , cardGroupToMasterCard
  ) where

import Control.Monad (forM, unless)
import Data.ByteString qualified as BS
import Data.List (sortOn)
import Data.List.NonEmpty qualified as NE
import Data.Text qualified as T
import Data.Yaml (encode)
import System.Directory (createDirectoryIfMissing)
import System.FilePath ((<.>), (</>))

import Core.Card (CoreCard (..), MasterCard (..))
import ManageCards.Types
  ( CardCategory (..)
  , CardGroup (..)
  )

-- | Convert a CardGroup into a canonical MasterCard ready for database export.
cardGroupToMasterCard :: CardGroup -> MasterCard
cardGroupToMasterCard grp =
  let finalTags = case grp.baseCard.tags of
        Just ts -> Just ts
        Nothing -> Just (NE.singleton (categoryTag grp.category))
      c = grp.baseCard{tags = finalTags}
   in MasterCard
        { id = grp.canonicalSlug
        , card = c
        , rulesStatus = Just grp.rulesStatus
        , legacyNotes = grp.legacyNotes
        , milestones = Nothing
        }
  where
    categoryTag CategoryCore = "Core"
    categoryTag CategoryMartial = "Martial"
    categoryTag CategoryArcane = "Arcane"
    categoryTag CategoryBeasts = "Beast"
    categoryTag CategoryHumanoids = "Monster"

-- | Export master cards as one YAML file per card (<id>.yaml) under the target directory.
exportMasterCatalog :: FilePath -> [CardGroup] -> Bool -> IO [(FilePath, Int)]
exportMasterCatalog outDir groups dryRun = do
  let sortedGroups = sortOn (\g -> g.canonicalSlug) groups
  unless (dryRun || null sortedGroups) $
    createDirectoryIfMissing True outDir
  forM sortedGroups $ \grp -> do
    let mc = cardGroupToMasterCard grp
        relPath = T.unpack mc.id <.> "yaml"
        fullPath = outDir </> relPath
    unless dryRun $
      BS.writeFile fullPath (encode mc)
    pure (relPath, 1)
