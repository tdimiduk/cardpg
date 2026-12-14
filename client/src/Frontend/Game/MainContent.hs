{-# LANGUAGE LambdaCase #-}
{-# LANGUAGE MonoLocalBinds #-}
{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE RecursiveDo #-}

module Frontend.Game.MainContent
  ( mainContentWidget
  ) where

import Data.Functor (void)
import Data.Map qualified as Map
import Data.Maybe (fromMaybe, isJust)
import Data.Text (Text)
import Reflex.Dom.Core hiding (button)

import Api.Types (ClientRole, PlayMode (..))
import Core.Primitives (ActorId, CardInstanceId, Identified (..))
import Core.Rules.Action (ActionDef)
import Core.State (ActorState (..), CoreCardState (..), identifiedLookup)

import Frontend.Editor (editorWidget)
import Frontend.Game.ChronometerBar (chronometerBarWidget)
import Frontend.Game.Class (GameWidgetIO, askActors, askPlayMode, askUseVigilance)
import Frontend.Game.Defense (DefenseTarget)
import Frontend.Game.DefenseStaging (DefenseStagingState)
import Frontend.Game.ExplorationBoard (explorationBoardWidget)
import Frontend.Game.Hand (handWidget)
import Frontend.Game.MapBoard (mapBoardWidget)
import Frontend.Game.Planning (StagingState)
import Frontend.Game.Sidebar (ViewMode (..))
import Frontend.Game.VigilanceTableau (vigilanceTableauWidget)
import Frontend.Style.Common (Style, componentS)
import Frontend.Style.DSL qualified as S

-- | Main content area (right of sidebar)
mainContent :: Style
mainContent = S.flexCol <> S.flex1 <> S.relative <> S.bgTransparent <> S.css "min-w-0" "min-width" "0"

data ActivePlayView = ViewEditor | ViewCrisis | ViewExploration
  deriving stock (Eq, Show)

-- | Main content wrapper hosting card editor, crisis map, or exploration board.
mainContentWidget
  :: (GameWidgetIO t m)
  => Maybe StagingState
  -> Dynamic t (Maybe ActorId)
  -> Dynamic t ViewMode
  -> Dynamic t (Maybe DefenseTarget)
  -> Dynamic t DefenseStagingState
  -> Event t (CardInstanceId, Text, Int, ActionDef)
  -> ClientRole
  -> m (Event t (Maybe ActorId), Event t CardInstanceId)
mainContentWidget mStaging effectiveSelectedActorIdDyn currentViewModeDyn defenseTargetDyn defenseStagingDyn tableActionEvt role =
  componentS "main-content" mainContent $ do
    chronometerBarWidget role

    playModeDyn <- askPlayMode
    let activePlayViewDyn = ffor2 currentViewModeDyn playModeDyn $ \vm pm ->
          case vm of
            ViewCardEditor -> ViewEditor
            ViewGridMap -> playModeToView pm
            ViewRanksMode -> playModeToView pm

    let renderActiveView = \case
          ViewEditor -> do
            editorWidget
            return (never, never)
          ViewCrisis ->
            mapWidget mStaging effectiveSelectedActorIdDyn defenseTargetDyn defenseStagingDyn tableActionEvt
          ViewExploration ->
            explorationWidget effectiveSelectedActorIdDyn defenseTargetDyn defenseStagingDyn role

    uniqActivePlayViewDyn <- holdUniqDyn activePlayViewDyn
    initialView <- sample (current uniqActivePlayViewDyn)
    widgetHoldDyn <-
      widgetHold
        (renderActiveView initialView)
        (fmap renderActiveView (updated uniqActivePlayViewDyn))
    return
      ( switch (current (fst <$> widgetHoldDyn))
      , switch (current (snd <$> widgetHoldDyn))
      )

playModeToView :: PlayMode -> ActivePlayView
playModeToView ModeCrisis = ViewCrisis
playModeToView ModeAdventuring = ViewExploration

-- | Mount a widget for the currently selected actor, re-mounting when the selection
-- changes or when the initial actors map arrives from the server.
withSelectedActor
  :: (GameWidgetIO t m)
  => Dynamic t (Maybe ActorId)
  -> m a
  -> (Dynamic t (Identified ActorId ActorState) -> m a)
  -> m (Dynamic t a)
withSelectedActor selectedActorId emptyWidget renderActor = do
  actorsMapDyn <- askActors
  pb <- getPostBuild
  let welcomeArrivalEvt = void (ffilter (not . Map.null) (updated actorsMapDyn))
      triggerEvt =
        attach (current actorsMapDyn) $
          leftmost
            [ updated selectedActorId
            , current selectedActorId <@ welcomeArrivalEvt
            , current selectedActorId <@ pb
            ]
  widgetHold emptyWidget $ ffor triggerEvt $ \(actorsMap, mId) ->
    case mId >>= \aid -> identifiedLookup aid actorsMap of
      Nothing -> emptyWidget
      Just (Identified i c) ->
        let actorDyn = ffor actorsMapDyn $ \actors ->
              fromMaybe (Identified i c) (identifiedLookup i actors)
         in renderActor actorDyn

-- | Interactive map board and hand widget feedback loop.
mapWidget
  :: (GameWidgetIO t m)
  => Maybe StagingState
  -> Dynamic t (Maybe ActorId)
  -> Dynamic t (Maybe DefenseTarget)
  -> Dynamic t DefenseStagingState
  -> Event t (CardInstanceId, Text, Int, ActionDef)
  -> m (Event t (Maybe ActorId), Event t CardInstanceId)
mapWidget mStaging selectedActorId defenseTargetDyn defenseStagingDyn tableActionEvt = do
  rec (mapChange, rankMoveClickEvt, mapTargetClickEvt) <-
        mapBoardWidget selectedActorId stagingStateDyn rankMoveStagingDyn

      handWidgetResDyn <-
        withSelectedActor
          selectedActorId
          (return (constDyn Nothing, constDyn Nothing, never))
          ( handWidget
              mStaging
              rankMoveClickEvt
              tableActionEvt
              mapTargetClickEvt
              defenseTargetDyn
              defenseStagingDyn
          )

      stagingStateDyn <- holdUniqDyn ((\(s, _, _) -> s) =<< handWidgetResDyn)
      rankMoveStagingDyn <- holdUniqDyn ((\(_, r, _) -> r) =<< handWidgetResDyn)
      let defenseHandClickEvt = switch (current ((\(_, _, e) -> e) <$> handWidgetResDyn))

  return (mapChange, defenseHandClickEvt)

-- | Exploration content wrapper hosting the exploration board, vigilance tableau,
-- and (when facing a challenge with cards in hand) the bottom hand strip.
explorationWidget
  :: (GameWidgetIO t m)
  => Dynamic t (Maybe ActorId)
  -> Dynamic t (Maybe DefenseTarget)
  -> Dynamic t DefenseStagingState
  -> ClientRole
  -> m (Event t (Maybe ActorId), Event t CardInstanceId)
explorationWidget selectedActorId defenseTargetDyn defenseStagingDyn role = do
  explorationBoardWidget selectedActorId role
  useVigilanceDyn <- askUseVigilance

  defClickEvtsDyn <- withSelectedActor selectedActorId (return never) $ \actorDyn -> do
    uniqVigDyn <- holdUniqDyn useVigilanceDyn
    initVig <- sample (current uniqVigDyn)
    let renderVig True = vigilanceTableauWidget actorDyn
        renderVig False = pure ()
    _ <- widgetHold (renderVig initVig) (renderVig <$> updated uniqVigDyn)
    let showHandDyn =
          ffor2 defenseTargetDyn actorDyn $ \mTarget (Identified _ as) ->
            isJust mTarget && not (null as.coreState.hand)
    uniqShowHandDyn <- holdUniqDyn showHandDyn
    initShow <- sample (current uniqShowHandDyn)
    let renderHandIf True = do
          (_, _, defClick) <- handWidget Nothing never never never defenseTargetDyn defenseStagingDyn actorDyn
          pure defClick
        renderHandIf False = pure never
    handDefClickDyn <- widgetHold (renderHandIf initShow) (renderHandIf <$> updated uniqShowHandDyn)
    pure (switch (current handDefClickDyn))

  return (never, switch (current defClickEvtsDyn))
