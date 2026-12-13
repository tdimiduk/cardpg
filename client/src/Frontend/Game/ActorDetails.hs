{-# LANGUAGE DataKinds #-}
{-# LANGUAGE OverloadedRecordDot #-}

module Frontend.Game.ActorDetails
  ( actorDetailsWidget
  ) where

import Data.Map.Strict qualified as Map
import Data.Text (Text)
import Reflex.Dom.Core hiding (button)
import Prelude hiding (filter, id, map)

import Core.Primitives (ActorId, CardInstanceId)
import Core.Rules.Action (ActionDef)
import Core.State (ActorState (..), CoreCardState (..))

import Frontend.Game.ActorDetails.Assets (equippedWidget, traitsWidget)
import Frontend.Game.ActorDetails.Consequences (consequencesWidget)
import Frontend.Game.ActorDetails.Deck (deckWidget)
import Frontend.Game.ActorDetails.Stats (statsWidget)
import Frontend.Game.ActorDetails.Tasks (tasksWidget)
import Frontend.Game.Class (GameWidget)
import Frontend.Util (dynE)

import Frontend.Style.Common
import Frontend.Style.DSL qualified as S
import Frontend.UI.Button (ButtonConfig (..), ButtonVariant (..), button)

actorDetailsWidget
  :: (GameWidget t m, Adjustable t m, Prerender t m)
  => ActorId
  -> Dynamic t ActorState
  -> m (Event t (), Event t (CardInstanceId, Text, Int, ActionDef))
actorDetailsWidget actorId actorState = componentS "actor-details" (S.flexCol <> S.gap S.S2 <> S.wFull) $ do
  deckWidget actorId actorState

  statsWidget actorState

  conseqActionEvt <- consequencesWidget actorId actorState

  equippedActionEvt <- equippedWidget actorState

  traitsActionEvt <- traitsWidget actorState

  let tableActionEvt = leftmost [conseqActionEvt, equippedActionEvt, traitsActionEvt]

  tasksWidget actorId actorState

  isDefendingDyn <- holdUniqDyn $ ffor actorState $ \as ->
    not (Map.null as.coreState.defending)
  resumeEvt <- dynE $ ffor isDefendingDyn $ \case
    False -> return never
    True ->
      button
        def
          { variant = VariantPrimary
          , fullWidth = True
          }
        $ text "Resume Defense"
  pure (resumeEvt, tableActionEvt)
