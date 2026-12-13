{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}

module Frontend.Game.ActorDetails.Assets
  ( equippedWidget
  , traitsWidget
  , tableActionButtonsWidget
  ) where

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

tableActionButtonsWidget
  :: (GameWidget t m, Adjustable t m)
  => Dynamic t ActorState
  -> Dynamic t (CardInstanceId, Text, [(Int, ActionDef)])
  -> m (Event t (CardInstanceId, Text, Int, ActionDef))
tableActionButtonsWidget actorState cardInfoDyn = do
  phaseDyn <- askPhase
  playModeDyn <- askPlayMode
  let canTriggerActionDyn =
        ( \phase pm act ->
            phase == Planning
              && pm == ModeCrisis
              && not act.coreState.surprised
              && isNothing act.coreState.planned
        )
          <$> phaseDyn
          <*> playModeDyn
          <*> actorState
  actEvtsDyn <- dyn $ ffor2 canTriggerActionDyn cardInfoDyn $ \canTrigger (cid, tcName, actions) ->
    if not canTrigger || null actions
      then pure never
      else do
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

equippedWidget
  :: (GameWidget t m, Adjustable t m)
  => Dynamic t ActorState
  -> m (Event t (CardInstanceId, Text, Int, ActionDef))
equippedWidget actorState = do
  let equippedDyn = fmap getEquippedItems actorState
      goldFrameStyle =
        S.css "bg-stone-med" "background-color" "var(--color-stone-med)"
          <> S.border1
          <> S.border S.Yellow 5
          <> S.shadowSm
  assetSectionWidget actorState "Equipped" goldFrameStyle equippedDyn $ \itemDyn ->
    dyn_ $
      ffor itemDyn $ \(_, _, slot) ->
        case slot of
          SlotUnspecified -> return ()
          _ -> text (tshow slot)

traitsWidget
  :: (GameWidget t m, Adjustable t m)
  => Dynamic t ActorState
  -> m (Event t (CardInstanceId, Text, Int, ActionDef))
traitsWidget actorState = do
  let traitsDyn = fmap getTraits actorState
      mysticAuraStyle = S.cls "mystic-traits-aura"
  assetSectionWidget actorState "Traits" mysticAuraStyle traitsDyn $ \itemDyn ->
    dynText $ fmap (\(_, tc, _) -> cardType tc) itemDyn

assetSectionWidget
  :: (GameWidget t m, Adjustable t m, Eq a)
  => Dynamic t ActorState
  -> Text
  -> Style
  -> Dynamic t [(CardInstanceId, TableCard, a)]
  -> (Dynamic t (CardInstanceId, TableCard, a) -> m ())
  -> m (Event t (CardInstanceId, Text, Int, ActionDef))
assetSectionWidget actorState headerText rowStyle itemsDyn renderDetail = do
  hasItems <- holdUniqDyn $ fmap (not . null) itemsDyn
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
            $ text headerText

          itemEvtsDyn <- simpleList itemsDyn $ \itemDyn -> do
            divS (S.flexCol <> S.gap S.S1 <> rowStyle <> S.p S.S1 <> S.rounded <> S.mb S.S1) $ do
              divS (S.flex <> S.justifyBetween <> S.itemsCenter) $ do
                divS (S.textXs <> S.px S.S1 <> S.fontBold) $
                  dynText $
                    fmap (\(_, c, _) -> getRawText (tableCardName c)) itemDyn
                divS (S.textXs <> S.text S.Gray 4 <> S.italic) $
                  renderDetail itemDyn

              let actionInfoDyn = ffor itemDyn $ \(cid, tc, _) ->
                    (cid, getRawText (tableCardName tc), tableCardActions tc)
              tableActionButtonsWidget actorState actionInfoDyn
          pure (switchDyn (leftmost <$> itemEvtsDyn))
  switchHold never evDyn

getEquippedItems :: ActorState -> [(CardInstanceId, TableCard, EquipSlot)]
getEquippedItems as =
  [ (cid, c, slot)
  | (cid, (Identified _ c, Equipped slot)) <- Map.toList as.tableState.assets
  ]

getTraits :: ActorState -> [(CardInstanceId, TableCard, AssetState)]
getTraits as =
  [ (cid, c, state)
  | (cid, (Identified _ c, state)) <- Map.toList as.tableState.assets
  , state == Trait
  ]

cardType :: TableCard -> Text
cardType (TCItem _) = "Item"
cardType (TCNature _) = "Nature"
cardType (TCTalent _) = "Talent"
