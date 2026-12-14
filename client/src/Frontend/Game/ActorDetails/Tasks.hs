{-# LANGUAGE LambdaCase #-}
{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}

-- | Renders Adventuring Time 'Task:' abilities available across an actor's
-- Table Cards (Items & Consequences), Deck, and Expended Pile.
module Frontend.Game.ActorDetails.Tasks
  ( tasksWidget
  ) where

import Control.Monad (forM_, void)
import Data.Text (Text)
import Reflex.Dom.Core hiding (button)

import Api.Request qualified as Req
import Api.Types (PlayMode (..))
import Core.DSL (toText)
import Core.Logic.Exploration (listAvailableTasks)
import Core.NonEmptyText (getRawText)
import Core.Primitives (ActorId)
import Core.Rules.Task (TaskDef (..))
import Core.State (ActorState (..), AvailableTask (..), TaskZone (..))
import Core.Stats (Difficulty (..))
import Core.Time (canonicalDurationText)
import Core.Util (tshow)
import Frontend.Game.Class (GameWidget, askPlayMode, requestGame)
import Frontend.Render.Common (IconMode (..), renderResourceType)
import Frontend.Style.Common
import Frontend.Style.DSL qualified as S
import Frontend.Style.Layout
import Frontend.UI.Button

zoneBadgeLabel :: TaskZone -> Text
zoneBadgeLabel = \case
  TaskZoneTableAsset -> "Table"
  TaskZoneConsequence -> "Consequence"
  TaskZoneDeck -> "Deck"
  TaskZoneExpended -> "Expended"

tasksWidget
  :: (GameWidget t m, Adjustable t m)
  => ActorId
  -> Dynamic t ActorState
  -> m ()
tasksWidget actorId actorState = do
  playModeDyn <- askPlayMode
  let tasksDyn = ffor2 playModeDyn actorState $ \pm as ->
        if pm == ModeAdventuring
          then listAvailableTasks as
          else []
  hasTasksDyn <- holdUniqDyn $ fmap (not . null) tasksDyn

  dyn_ $ ffor hasTasksDyn $ \showTasks ->
    if not showTasks
      then blank
      else componentS
        "actor-tasks-panel"
        ( S.flexCol
            <> S.gap S.S2
            <> S.p S.S2
            <> S.cls "obsidian-panel"
            <> S.rounded
            <> S.text S.Gray 1
            <> S.mt S.S2
        )
        $ do
          elS
            "h2"
            ( S.textSm
                <> S.fontBold
                <> S.uppercase
                <> S.cls "fantasy-font"
                <> textGoldBright
            )
            $ text "Tasks"

          reqEvts <- simpleList tasksDyn $ \taskDyn -> do
            divS
              ( S.flexCol
                  <> S.gap S.S1
                  <> S.p S.S2
                  <> S.rounded
                  <> S.border1
                  <> S.border S.Gray 9
                  <> S.css "bg-stone-med" "background-color" "var(--color-stone-med)"
              )
              $ do
                -- Header: Task name + zone badge + Initiate button
                clickEvt <- rowWith (S.justifyBetween <> S.itemsCenter <> S.gap S.S1) $ do
                  divS (S.flexCol <> S.minW0) $ do
                    elS "span" (S.textXs <> S.fontBold <> textGoldBright) $
                      dynText (fmap (\t -> getRawText t.taskDef.name) taskDyn)
                    elS "span" (S.fontSize 10 <> S.text S.Gray 4) $
                      dynText (fmap (\t -> t.sourceCardName <> " · " <> zoneBadgeLabel t.sourceZone) taskDyn)

                  button
                    def
                      { variant = VariantSecondary
                      , size = SizeSmall
                      , testId = Just "task-initiate-btn"
                      , extraStyle = S.textXs <> S.shrink0
                      }
                    $ text "Initiate"

                -- Metadata: Check + Time + Effect
                dyn_ $ ffor taskDyn $ \t -> do
                  divS (S.flex <> S.flexWrap <> S.itemsCenter <> S.gap S.S2 <> S.fontSize 10 <> S.text S.Gray 4) $ do
                    forM_ t.taskDef.check $ \(Difficulty diffCol str) ->
                      divS (S.flex <> S.itemsCenter <> S.gap S.S0_5 <> S.textWhite <> S.fontBold) $ do
                        text ("Check " <> tshow str)
                        renderResourceType IconInline diffCol Nothing
                    forM_ t.taskDef.time $ \dur ->
                      elS "span" textGoldMuted $ text ("⏱ " <> canonicalDurationText dur)
                  elS "div" (S.fontSize 10 <> S.text S.Gray 3 <> S.italic) $
                    text (toText t.taskDef.effect)

                pure $
                  fmap (\t -> Req.InitiateTask actorId t.sourceCardId t.taskIndex) (current taskDyn) <@ clickEvt

          void $ requestGame (switchDyn (fmap leftmost reqEvts))
