{-# LANGUAGE LambdaCase #-}

module Frontend.Game.ViewMode
  ( ViewMode (..)
  , mapModeToViewMode
  , viewModeController
  ) where

import Reflex.Dom.Core

import Api.Request qualified as Req
import Core.State (MapMode (..))
import Frontend.Game.Class (GameWidget, askMapMode, requestGame)

-- | Client-local view mode (combines server-synced map mode with local Card Editor).
data ViewMode
  = ViewGridMap
  | ViewRanksMode
  | ViewCardEditor
  deriving stock (Eq, Ord, Show, Read, Enum, Bounded)

data ViewModeChange
  = UserChange ViewMode
  | ServerMapModeChange MapMode

applyViewModeChange :: ViewModeChange -> ViewMode -> ViewMode
applyViewModeChange (UserChange vm) _ = vm
applyViewModeChange (ServerMapModeChange mm) currentMode =
  case currentMode of
    ViewCardEditor -> ViewCardEditor
    ViewGridMap -> mapModeToViewMode mm
    ViewRanksMode -> mapModeToViewMode mm

mapModeToViewMode :: MapMode -> ViewMode
mapModeToViewMode MapModeGrid = ViewGridMap
mapModeToViewMode MapModeRank = ViewRanksMode

-- | Maintains client-local 'ViewMode', syncing Grid/Ranks changes with the server.
viewModeController
  :: (GameWidget t m)
  => Event t ViewMode
  -> m (Dynamic t ViewMode)
viewModeController userChangeEvt = do
  mapModeDyn <- askMapMode
  let changeEvt =
        leftmost
          [ UserChange <$> userChangeEvt
          , ServerMapModeChange <$> updated mapModeDyn
          ]
  initialMapMode <- sample (current mapModeDyn)
  currentViewModeDyn <- foldDyn applyViewModeChange (mapModeToViewMode initialMapMode) changeEvt
  let mapModeRequestEvt =
        fmapMaybe
          ( \case
              UserChange ViewGridMap -> Just (Req.SetMapMode MapModeGrid)
              UserChange ViewRanksMode -> Just (Req.SetMapMode MapModeRank)
              UserChange ViewCardEditor -> Nothing
              ServerMapModeChange _ -> Nothing
          )
          changeEvt
  _ <- requestGame mapModeRequestEvt
  pure currentViewModeDyn
