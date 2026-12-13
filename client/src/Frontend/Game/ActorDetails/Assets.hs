{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}

module Frontend.Game.ActorDetails.Assets
  ( equippedWidget
  , traitsWidget
  ) where

import Control.Monad (void)
import Control.Monad.Fix (MonadFix)
import Data.Map qualified as Map
import Data.Maybe (isNothing)
import Data.Text (Text)
import Reflex.Dom.Core
import Prelude hiding (filter, id, map)

import Api.Types (Phase (..), PlayMode (..))
import Core.Logic.Planning (tableCardActions)
import Core.NonEmptyText (getRawText)
import Core.Primitives (CardInstanceId, EquipSlot (..), Identified (..))
import Core.Rules.Action (ActionDef (..))
import Core.State
  ( ActorState (..)
  , AssetState (..)
  , CoreCardState (..)
  , TableCard (..)
  , TableState (..)
  , tableCardName
  )
import Core.Util (tshow)
import Frontend.Game.Class (GameWidget, askPhase, askPlayMode)
import Frontend.Style.Common
import Frontend.Style.DSL qualified as S

equippedWidget
  :: (GameWidget t m, Adjustable t m)
  => Dynamic t ActorState
  -> m (Event t (CardInstanceId, Text, Int, ActionDef))
equippedWidget actorState = do
  phaseDyn <- askPhase
  playModeDyn <- askPlayMode
  let equippedDyn = fmap getEquippedItems actorState
      canTriggerActionDyn =
        ( \phase pm act ->
            phase == Planning
              && pm == ModeCrisis
              && not act.coreState.surprised
              && isNothing act.coreState.planned
        )
          <$> phaseDyn
          <*> playModeDyn
          <*> actorState
      goldFrameStyle =
        S.css "bg-stone-med" "background-color" "var(--color-stone-med)"
          <> S.border1
          <> S.border S.Yellow 5
          <> S.shadowSm

  hasItems <- holdUniqDyn $ fmap (not . null) equippedDyn
  evDyn <- dyn $ ffor hasItems $ \showItems ->
    if not showItems
      then pure never
      else divS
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
            $ text "Equipped"

          itemEvtsDyn <- simpleList equippedDyn $ \itemDyn -> do
            divS (S.flexCol <> S.gap S.S1 <> goldFrameStyle <> S.p S.S1 <> S.rounded <> S.mb S.S1) $ do
              divS (S.flex <> S.justifyBetween <> S.itemsCenter) $ do
                divS (S.textXs <> S.px S.S1 <> S.fontBold) $
                  dynText $
                    fmap (\(_, c, _) -> getRawText (tableCardName c)) itemDyn
                divS (S.textXs <> S.text S.Gray 4 <> S.italic) $
                  dyn_ $
                    ffor itemDyn $ \(_, _, slot) ->
                      case slot of
                        SlotUnspecified -> return ()
                        _ -> text (tshow slot)

              -- Interactive Table Card Action triggers (during Crisis Planning)
              actEvtsDyn <- dyn $ ffor2 canTriggerActionDyn itemDyn $ \canTrigger (cid, tc, _) ->
                let actions = tableCardActions tc
                 in if not canTrigger || null actions
                      then pure never
                      else do
                        let tcName = getRawText (tableCardName tc)
                        evts <-
                          divS (S.flex <> S.flexWrap <> S.gap S.S1 <> S.px S.S1) $
                            mapM
                              ( \(idx, actDef) -> do
                                  let actName = getRawText actDef.name
                                      btnStyle =
                                        S.px S.S2
                                          <> S.py S.S0_5
                                          <> S.rounded
                                          <> S.textXs
                                          <> S.fontBold
                                          <> S.bg S.Yellow 9
                                          <> S.hover (S.bg S.Yellow 7)
                                          <> S.textWhite
                                          <> S.cursorPointer
                                  (btnEl, _) <-
                                    elAttr'
                                      "button"
                                      ( "type" =: "button"
                                          <> "class" =: classNames btnStyle
                                          <> testId ("table-action-" <> actName)
                                      )
                                      $ text ("Action: " <> actName)
                                  pure ((cid, tcName, idx, actDef) <$ domEvent Click btnEl)
                              )
                              actions
                        pure (leftmost evts)
              switchHold never actEvtsDyn
          pure (switchDyn (leftmost <$> itemEvtsDyn))
  switchHold never evDyn

traitsWidget
  :: (DomBuilder t m, PostBuild t m, MonadHold t m, MonadFix m, Adjustable t m)
  => Dynamic t ActorState
  -> m ()
traitsWidget actorState = do
  let traitsDyn = fmap getTraits actorState
      mysticAuraStyle = S.cls "mystic-traits-aura"
  assetSectionWidget "Traits" mysticAuraStyle traitsDyn $ \itemDyn -> do
    dynText $ fmap (cardType . fst) itemDyn

assetSectionWidget
  :: (DomBuilder t m, PostBuild t m, MonadHold t m, MonadFix m, Adjustable t m, Eq a)
  => Text
  -> Style
  -> Dynamic t [(TableCard, a)]
  -> (Dynamic t (TableCard, a) -> m ())
  -> m ()
assetSectionWidget headerText rowStyle itemsDyn renderDetail = do
  -- Optimally only rebuild the container when ensuring empty/non-empty state changes
  hasItems <- holdUniqDyn $ fmap (not . null) itemsDyn

  dyn_ $ ffor hasItems $ \showItems ->
    if not showItems
      then blank
      else do
        divS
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
              $ text headerText

            void $ simpleList itemsDyn $ \itemDyn -> do
              divS
                (S.flex <> S.justifyBetween <> S.itemsCenter <> rowStyle <> S.p S.S1 <> S.rounded <> S.mb S.S1)
                $ do
                  -- Display Name
                  let nameDyn = fmap fst itemDyn
                  divS (S.textXs <> S.px S.S1 <> S.fontBold) $
                    dynText $
                      fmap (getRawText . tableCardName) nameDyn

                  -- Display Detail (Slot or Type)
                  divS (S.textXs <> S.text S.Gray 4 <> S.italic) $
                    renderDetail itemDyn

getEquippedItems :: ActorState -> [(CardInstanceId, TableCard, EquipSlot)]
getEquippedItems as =
  [ (cid, c, slot)
  | (cid, (Identified _ c, Equipped slot)) <- Map.toList as.tableState.assets
  ]

getTraits :: ActorState -> [(TableCard, AssetState)]
getTraits as =
  [ (c, state)
  | (_, (Identified _ c, state)) <- Map.toList as.tableState.assets
  , state == Trait
  ]

cardType :: TableCard -> Text
cardType (TCItem _) = "Item"
cardType (TCNature _) = "Nature"
cardType (TCTalent _) = "Talent"
