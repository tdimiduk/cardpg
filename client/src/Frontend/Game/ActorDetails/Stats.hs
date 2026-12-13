{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}

module Frontend.Game.ActorDetails.Stats
  ( statsWidget
  ) where

import Control.Monad (forM_)
import Reflex.Dom.Core
import Prelude hiding (filter, id, map)

import Core.Card (defaultSeverityTable, formatSeverityTable)
import Core.Logic.Combat (activeSeverityTables)
import Core.State (ActorState (..))
import Frontend.Icons (iconDefense)
import Frontend.Style.Common
import Frontend.Style.DSL qualified as S
import Frontend.Style.Layout

statsWidget :: (DomBuilder t m, PostBuild t m) => Dynamic t ActorState -> m ()
statsWidget actorState =
  colWith (S.gap S.S1 <> S.p S.S2) $ do
    rowWith (S.itemsCenter <> S.gap S.S1) $ do
      divS (S.w S.S4 <> S.h S.S4 <> S.text S.Blue 4) iconDefense
      divS (S.textXs <> S.fontBold <> S.uppercase <> S.text S.Gray 4 <> S.trackingWider) $
        text "Severity Table"
    dyn_ $ ffor actorState $ \as ->
      case activeSeverityTables as.tableState of
        [] ->
          divS (S.textXs <> S.text S.Gray 3) $
            text $
              "Default: " <> formatSeverityTable defaultSeverityTable
        tables ->
          colWith (S.gap S.S1) $
            forM_ tables $ \(srcName, tbl) ->
              divS (S.textXs <> S.text S.Gray 3) $ do
                elS "span" (S.fontBold <> textGoldBright) $ text (srcName <> ": ")
                text (formatSeverityTable tbl)
