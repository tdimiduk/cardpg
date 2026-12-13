{-# LANGUAGE FlexibleContexts #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

module Frontend.Game.PhaseDisplay
  ( phaseDisplayWidget
  ) where

import Control.Lens ((?~))
import Control.Monad (when)
import Reflex.Dom.Core hiding (button)

import Api.Request qualified as Req
import Api.Types (ClientRole (..), Phase (..))
import Core.Logic.Status (isDefeated)
import Core.State (ActorState (..), CoreCardState (..), defaultHandLimit)
import Core.Util (tshow)
import Data.Map.Strict qualified as Map
import Data.Text (Text)
import Data.Text qualified as T

import Frontend.Game.Class
import Frontend.Style.Common
import Frontend.Style.DSL qualified as S
import Frontend.UI.Button

phaseDisplayWidget
  :: forall t m
   . (GameWidget t m)
  => Dynamic t (Maybe (Text, ClientRole))
  -> m ()
phaseDisplayWidget identityDyn = do
  phaseDyn <- askPhase
  divS
    ( S.wFull
        <> S.p S.S4
        <> S.borderB
        <> S.border S.Gray 10
        <> S.bg S.Gray 11
    )
    $ do
      divS (S.flexCol <> S.gap S.S2) $ do
        -- Phase Text
        divS (S.flex <> S.itemsCenter <> S.justifyBetween <> S.wFull) $ do
          divS (S.flex <> S.itemsCenter <> S.gap S.S2) $ do
            text "Phase:"
            dyn_ $ ffor phaseDyn $ \p -> do
              let colorStyle = case p of
                    Planning -> S.text S.Blue 5
                    Resolution -> S.text S.Red 5
                    Cleanup -> S.text S.Amber 5
              elS "span" (S.fontBold <> colorStyle) $ text (tshow p)

        -- Phase Controls / Status
        dyn_ $ ffor phaseDyn $ \case
          Planning -> planningControls identityDyn
          Resolution -> resolutionControls identityDyn
          Cleanup -> cleanupControls identityDyn

planningControls
  :: forall t m
   . (GameWidget t m)
  => Dynamic t (Maybe (Text, ClientRole))
  -> m ()
planningControls identityDyn = do
  readyCountDyn <- askReadyCount
  totalCountDyn <- askTotalCount
  canUndoDyn <- askCanUndoPhase
  divS (S.flex <> S.itemsCenter <> S.gap S.S2) $ do
    dyn_ $ ffor (zipDyn identityDyn canUndoDyn) $ \case
      (Just (_, RoleGM), canUndo) -> do
        btnClick <- button ((def :: ButtonConfig t) & #size .~ SizeSmall) $ text "Start Resolution"
        let req = Req.StartResolution <$ btnClick
        _ <- requestGame req
        when canUndo $ do
          undoClick <-
            button
              ( (def :: ButtonConfig t)
                  & #size
                  .~ SizeSmall
                  & #variant
                  .~ VariantGhost
                  & #testId
                  ?~ "undo-phase-btn"
              )
              $ text "Undo Phase"
          let undoReq = Req.UndoPhase <$ undoClick
          _ <- requestGame undoReq
          pure ()
      _ -> do
        elS "span" (S.textXs <> S.text S.Gray 4 <> S.italic) $ text "Waiting for GM to start resolution..."
    -- Ready Count
    divS (S.text S.Gray 4) $ do
      text "Ready: "
      dynText $ (\r t -> tshow r <> "/" <> tshow t) <$> readyCountDyn <*> totalCountDyn

resolutionControls
  :: forall t m
   . (GameWidget t m)
  => Dynamic t (Maybe (Text, ClientRole))
  -> m ()
resolutionControls identityDyn = do
  canUndoDyn <- askCanUndoPhase
  divS (S.flex <> S.itemsCenter <> S.gap S.S2) $ do
    dyn_ $ ffor (zipDyn identityDyn canUndoDyn) $ \case
      (Just (_, RoleGM), canUndo) -> do
        btnClick <-
          button
            ( (def :: ButtonConfig t)
                & #size
                .~ SizeSmall
                & #variant
                .~ VariantSecondary
            )
            $ text "End Round"
        let req = Req.EndRound <$ btnClick
        _ <- requestGame req
        when canUndo $ do
          undoClick <-
            button
              ( (def :: ButtonConfig t)
                  & #size
                  .~ SizeSmall
                  & #variant
                  .~ VariantGhost
                  & #testId
                  ?~ "undo-phase-btn"
              )
              $ text "Undo Phase"
          let undoReq = Req.UndoPhase <$ undoClick
          _ <- requestGame undoReq
          pure ()
      _ -> do
        elS "span" (S.textXs <> S.text S.Gray 4 <> S.italic) $ text "Waiting for GM to end round..."

cleanupControls
  :: forall t m
   . (GameWidget t m)
  => Dynamic t (Maybe (Text, ClientRole))
  -> m ()
cleanupControls identityDyn = do
  actorsDyn <- askActors
  canUndoDyn <- askCanUndoPhase
  let overLimitNamesDyn = ffor actorsDyn $ \actors ->
        [ a.name
        | a <- Map.elems actors
        , a.actorType == "PC"
        , not (isDefeated a)
        , length a.coreState.hand > defaultHandLimit
        ]
      hasOverLimitDyn = not . null <$> overLimitNamesDyn

  divS (S.flexCol <> S.gap S.S1) $ do
    divS (S.flex <> S.itemsCenter <> S.gap S.S2) $ do
      dyn_ $ ffor (zipDyn identityDyn canUndoDyn) $ \case
        (Just (_, RoleGM), canUndo) -> do
          btnClick <-
            button
              ( (def :: ButtonConfig t)
                  & #size
                  .~ SizeSmall
                  & #variant
                  .~ VariantPrimary
                  & #disabled
                  .~ hasOverLimitDyn
                  & #testId
                  ?~ "finish-cleanup-btn"
              )
              $ text "Begin Next Round"
          let req = Req.EndRound <$ btnClick
          _ <- requestGame req
          when canUndo $ do
            undoClick <-
              button
                ( (def :: ButtonConfig t)
                    & #size
                    .~ SizeSmall
                    & #variant
                    .~ VariantGhost
                    & #testId
                    ?~ "undo-phase-btn"
                )
                $ text "Undo Phase"
            let undoReq = Req.UndoPhase <$ undoClick
            _ <- requestGame undoReq
            pure ()
        _ -> do
          elS "span" (S.textXs <> S.text S.Amber 4 <> S.italic) $
            text ("Cleanup: Expend hand down to " <> tshow defaultHandLimit <> " cards...")
    dyn_ $ ffor overLimitNamesDyn $ \names ->
      if null names
        then elS "span" (S.textXs <> S.text S.Green 4) $ text "All hands within Hand Limit."
        else
          elS "span" (S.textXs <> S.text S.Amber 3) $
            text ("Over Hand Limit (" <> tshow defaultHandLimit <> "): " <> T.intercalate ", " names)
