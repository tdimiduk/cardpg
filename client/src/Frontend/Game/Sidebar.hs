{-# LANGUAGE DataKinds #-}
{-# LANGUAGE OverloadedRecordDot #-}

module Frontend.Game.Sidebar where

import Api.Types (ClientRole (..))
import Control.Monad.IO.Class (MonadIO, liftIO)
import Core.Primitives (ActorId (..), CardInstanceId)
import Core.Rules.Action (ActionDef)
import Core.State (ActorState (..), MapMode (..))
import Data.Map qualified as Map
import Data.Text (Text)
import Data.Text qualified as T
import Reflex.Dom.Core hiding (button)

import Frontend.Style.Common (Style, classNames, divS, elS, elS', testId, textGoldBright)
import Frontend.Style.DSL qualified as S

import Data.Maybe (fromMaybe)
import Frontend.Game.ActorDetails (actorDetailsWidget)
import Frontend.Game.Class

import Frontend.Icons (iconClose)
import Frontend.Rules.Data (RulesTab (..))
import Frontend.UI.Button

-- | Sidebar container styles
sidebarContainer :: Style
sidebarContainer =
  S.shrink0
    <> S.w (S.Rem 18)
    <> S.cls "obsidian-panel"
    <> S.borderR
    <> S.border S.Gray 10
    <> S.hFull
    <> S.z 20

-- | Sidebar header section
sidebarHeader :: Style
sidebarHeader = S.p S.S6 <> S.borderB <> S.border S.Gray 10

-- | Active actor header base
activeActorHeader :: Style
activeActorHeader =
  S.p S.S4
    <> S.borderB
    <> S.border S.Gray 10
    <> S.css "bg-stone-med" "background-color" "var(--color-stone-med)"
    <> S.flex
    <> S.itemsCenter

-- | Placeholder avatar styling
avatar :: Style
avatar =
  S.w (S.Rem 2.5)
    <> S.h (S.Rem 2.5)
    <> S.roundedFull
    <> S.border2
    <> S.border S.Gray 8
    <> S.bg S.Gray 10
    <> S.flex
    <> S.itemsCenter
    <> S.justifyCenter
    <> S.shrink0

actorListContainer' :: Style
actorListContainer' = S.flex1 <> S.overflowYAuto <> S.p S.S4 <> S.flexCol <> S.gap S.S2

data ViewMode
  = ViewGridMap
  | ViewRanksMode
  | ViewCardEditor
  deriving (Eq, Ord, Show, Read, Enum, Bounded)

-- | Styled view mode dropdown menu
viewModeDropdownStyle :: Style
viewModeDropdownStyle =
  S.css "bg-stone-dark" "background-color" "var(--color-stone-dark)"
    <> S.border1
    <> S.border S.Gray 10
    <> S.rounded
    <> S.px S.S2
    <> S.py S.S1
    <> S.textXs
    <> S.text S.Yellow 5
    <> S.fontBold
    <> S.cls "fantasy-font"
    <> S.cursorPointer
    <> S.css "focus:outline-none" "outline" "none"
    <> S.pseudo "focus" (S.border S.Yellow 7)

mapModeToViewMode :: MapMode -> ViewMode
mapModeToViewMode MapModeGrid = ViewGridMap
mapModeToViewMode MapModeRank = ViewRanksMode

sidebarWidget
  :: (GameWidget t m, Adjustable t m, Prerender t m, MonadIO m)
  => Dynamic t (Maybe ActorId)
  -> Dynamic t ViewMode
  -> (Maybe (Text, ClientRole) -> IO ())
  -> Dynamic t (Maybe (Text, ClientRole))
  -> m
       ( Event t (Maybe ActorId)
       , Event t ActorId
       , Event t ViewMode
       , Event t RulesTab
       , Event t (CardInstanceId, Text, Int, ActionDef)
       )
sidebarWidget selectedActorId currentViewMode triggerIdentityUpdate identityDyn = do
  let effectiveSelectedActorIdDyn =
        zipDynWith
          ( \mIdent userSel ->
              case mIdent of
                Just (_, RolePlayer claimedActorId) -> Just claimedActorId
                _ -> userSel
          )
          identityDyn
          selectedActorId
  actorsMapDyn <- askActors
  mapModeDyn <- askMapMode
  initialViewMode <- sample (current currentViewMode)
  divS (S.flexCol <> sidebarContainer) $ do
    -- Sidebar Header
    ddChange <- divS (sidebarHeader <> S.flexRow <> S.justifyBetween <> S.itemsCenter) $ do
      elS
        "h1"
        ( S.textXl
            <> S.fontBold
            <> S.cls "fantasy-font"
            <> textGoldBright
        )
        $ text "CardPG"

      let isGMDyn = ffor identityDyn $ \case
            Just (_, RoleGM) -> True
            _ -> False

      changeEvt <- dyn $ ffor isGMDyn $ \case
        True -> do
          let viewModeOptions =
                Map.fromList
                  [ (ViewGridMap, "Grid Map")
                  , (ViewRanksMode, "Ranks Mode")
                  , (ViewCardEditor, "Card Editor")
                  ]
          dd <-
            dropdown initialViewMode (constDyn viewModeOptions) $
              def
                & dropdownConfig_setValue
                .~ fmap mapModeToViewMode (updated mapModeDyn)
                & dropdownConfig_attributes
                .~ constDyn
                  ( "class" =: classNames viewModeDropdownStyle
                      <> "data-testid" =: "view-mode-select"
                  )
          return (_dropdown_change dd)
        False -> return never

      switchHold never changeEvt

    -- Profile Info Subheader
    divS (S.px S.S6 <> S.py S.S3 <> S.bg S.Gray 11 <> S.borderB <> S.border S.Gray 10 <> S.flexCol) $ do
      dyn_ $ ffor identityDyn $ \case
        Nothing -> blank
        Just (name, role) -> do
          divS S.flexCol $ do
            elS "span" (S.textXs <> S.text S.Gray 3 <> S.fontBold) $ text name
            dyn_ $ ffor actorsMapDyn $ \actors ->
              case role of
                RoleGM ->
                  elS "span" (S.fontSize 10 <> S.text S.Yellow 5 <> S.uppercase <> S.trackingWider <> S.fontBold) $
                    text "Game Master"
                RoleUnassigned ->
                  elS "span" (S.fontSize 10 <> S.text S.Gray 5 <> S.uppercase <> S.trackingWider <> S.fontBold) $
                    text "Unassigned"
                RolePlayer actorId ->
                  let actorName = case Map.lookup actorId actors of
                        Just act -> act.name
                        Nothing -> "Claimed Character"
                   in elS "span" (S.fontSize 10 <> S.text S.Green 5 <> S.uppercase <> S.trackingWider <> S.fontBold) $
                        text ("Player (" <> actorName <> ")")

    -- Links row
    rulesRowClick <- divS
      ( S.px S.S6
          <> S.py S.S2
          <> S.borderB
          <> S.border S.Gray 10
          <> S.bg S.Gray 11
          <> S.flex
          <> S.gap S.S2
          <> S.itemsCenter
      )
      $ do
        let btnStyle =
              S.cls "btn-fantasy-secondary"
                <> S.flex1
                <> S.textCenter
                <> S.py S.S1
                <> S.px S.S1
                <> S.textXs
                <> S.fontBold
                <> S.trackingWider
                <> S.rounded
                <> S.cursorPointer
            btnAttrs tid =
              "type" =: "button"
                <> "class" =: classNames btnStyle
                <> "data-testid" =: tid
        (rulesEl, _) <- elAttr' "button" (btnAttrs "rules-btn") $ text "Rules"
        (glossaryEl, _) <- elAttr' "button" (btnAttrs "glossary-btn") $ text "Glossary"
        (colorsEl, _) <- elAttr' "button" (btnAttrs "colors-btn") $ text "Colors"
        pure $
          leftmost
            [ TabCoreRules <$ domEvent Click rulesEl
            , TabGlossary <$ domEvent Click glossaryEl
            , TabColors <$ domEvent Click colorsEl
            ]

    -- Dynamic Content: List or Details
    dyContent <- dyn $ ffor effectiveSelectedActorIdDyn $ \case
      Nothing -> do
        -- No selection: Show List
        divS (S.p S.S4 <> S.textCenter <> S.text S.Gray 5 <> S.italic <> S.textSm) $
          text "Select an actor"

        divS actorListContainer' $ do
          selectClick <- listWithKey actorsMapDyn $ \aid actorDyn -> do
            actorVal <- sample (current actorDyn)
            e <- button
              def
                { variant = VariantSecondary
                , fullWidth = True
                , extraStyle = S.justifyStart <> S.textLeft
                , attributes = testId ("select-actor-" <> actorVal.name)
                }
              $ dyn_
              $ ffor actorDyn
              $ \actor -> text actor.name
            return (aid <$ e)

          return (Just <$> switchDyn (fmap (leftmost . Map.elems) selectClick), never, never)
      Just aid -> do
        let mActorStateDyn = fmap (Map.lookup aid) actorsMapDyn
            widgetSelector = ffor mActorStateDyn $ \case
              Nothing -> do
                divS (S.p S.S4 <> S.textCenter <> S.text S.Gray 5 <> S.italic <> S.textSm) $
                  text "Loading character details..."
                return (never, never, never)
              Just initialActorState -> do
                let actorStateDyn = ffor actorsMapDyn $ \m -> fromMaybe initialActorState (Map.lookup aid m)
                (minHeader, _) <- elS' "div" (S.cursorPointer <> S.hover (S.bg S.Gray 10) <> activeActorHeader) Map.empty $ do
                  let nameDyn = (.name) <$> actorStateDyn
                  divS avatar $ dynText $ T.take 1 <$> nameDyn
                  divS (S.flex1 <> S.overflowHidden) $ do
                    elS "div" (S.fontBold <> S.text S.Gray 1 <> S.textTruncate) $ dynText nameDyn
                    elS "div" (S.textXs <> S.text S.Gray 5 <> S.uppercase) $ text "Player"
                  divS
                    ( S.roundedFull
                        <> S.w S.S8
                        <> S.h S.S8
                        <> S.p S.S0
                        <> S.flex
                        <> S.itemsCenter
                        <> S.justifyCenter
                        <> S.text S.Gray 4
                        <> S.hover (S.text S.Gray 2)
                    )
                    iconClose

                let deselectEvent = Nothing <$ domEvent Click minHeader
                let actorExistsDyn = ffor actorsMapDyn $ \m -> Map.member aid m
                let actorLostEvent = Nothing <$ ffilter not (updated actorExistsDyn)

                (resumeEvt, tableActionEvt) <-
                  divS (S.flex1 <> S.overflowYAuto <> S.p S.S2) $
                    actorDetailsWidget aid actorStateDyn

                return (leftmost [deselectEvent, actorLostEvent], aid <$ resumeEvt, tableActionEvt)

        dyContent2 <- dyn widgetSelector
        contentEvents2 <- holdDyn (never, never, never) dyContent2
        let selectionChange2 = switchDyn (fmap (\(a, _, _) -> a) contentEvents2)
            resumeDefense2 = switchDyn (fmap (\(_, b, _) -> b) contentEvents2)
            tableAction2 = switchDyn (fmap (\(_, _, c) -> c) contentEvents2)
        return (selectionChange2, resumeDefense2, tableAction2)

    -- Footer with Rules & Reference and Switch Profile buttons
    (rulesRefClick, switchProfileClick) <-
      divS (S.p S.S4 <> S.borderT <> S.border S.Gray 10 <> S.shrink0 <> S.flexCol <> S.gap S.S2) $ do
        refClick <-
          button
            def
              { variant = VariantGhost
              , size = SizeSmall
              , fullWidth = True
              , extraStyle =
                  S.text S.Gray 4
                    <> S.hover textGoldBright
                    <> S.cls "fantasy-font"
                    <> S.border1
                    <> S.border S.Gray 10
                    <> S.rounded
              , attributes = "data-testid" =: "rules-reference-btn"
              }
            $ text "Rules & Reference"

        profClick <-
          button
            def
              { variant = VariantSecondary
              , size = SizeSmall
              , fullWidth = True
              }
            $ text "Switch Profile"

        pure (refClick, profClick)

    prerender_ (pure ()) $ do
      performEvent_ $ ffor switchProfileClick $ \_ -> do
        liftIO $ triggerIdentityUpdate Nothing

    -- Extract events
    contentEvents <- holdDyn (never, never, never) dyContent
    let selectionChange = switchDyn (fmap (\(a, _, _) -> a) contentEvents)
        resumeDefense = switchDyn (fmap (\(_, b, _) -> b) contentEvents)
        tableActionEvt = switchDyn (fmap (\(_, _, c) -> c) contentEvents)
        openRulesTabEvt = leftmost [rulesRowClick, TabCoreRules <$ rulesRefClick]

    return (selectionChange, resumeDefense, ddChange, openRulesTabEvt, tableActionEvt)
