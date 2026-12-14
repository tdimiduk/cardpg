{-# LANGUAGE LambdaCase #-}
{-# LANGUAGE MonoLocalBinds #-}
{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE RecursiveDo #-}
{-# LANGUAGE ScopedTypeVariables #-}

module Frontend.App (appWidget, headWidget, uiWidget) where

import Data.Text (Text)
import Reflex.Dom.Core hiding (button)
import Reflex.Dom.GadtApi.WebSocket (tagRequests)

import Api.Request qualified as Req
import Api.Types (ClientRole (..))
import Core.Primitives (ActorId)
import Core.State (MapMode (..))

import Frontend.Game.Class
import Frontend.Game.DefenseModal (defenseModalWidget)
import Frontend.Game.MainContent (mainContentWidget)
import Frontend.Game.Planning (StagingState)
import Frontend.Game.Sidebar (ViewMode (..), sidebarWidget)
import Frontend.Game.SidebarRight (sidebarRightWidget)
import Frontend.Role
  ( InitialSession (..)
  , autoClaimByName
  , initialSessionData
  , persistRole
  , setupOverlayWidget
  , syncRoleToServer
  )
import Frontend.Rules.Viewer (rulesViewerModalWithTab)
import Frontend.Session (connectWebSocket, makeSessionState)
import Frontend.Style.Common (Style, componentS, divS)
import Frontend.Style.DSL qualified as S

-- | Root layout for the app (full-screen row)
appRoot :: Style
appRoot = S.flexRow <> S.hScreen <> S.bgTransparent <> S.text1 <> S.overflowHidden

appWidget :: (MonadWidget t m, Prerender t m) => Text -> m ()
appWidget wsBaseUrl = do
  initSessDyn <- initialSessionData
  pb <- getPostBuild

  let readyEvt = fmapMaybe id $ leftmost [current initSessDyn <@ pb, updated initSessDyn]
  _ <- widgetHold (divS (S.p S.S4 <> S.textCenter <> S.text S.Gray 5) (text "Loading...")) $ ffor readyEvt $ \initSess -> do
    rec roleDyn <- holdDyn initSess.initialRole roleUpdateEvt

        (wsOpenEvt, pushEvt, taggedResps) <- connectWebSocket wsBaseUrl taggedReqs

        sessionState <- makeSessionState pushEvt roleDyn

        (roleUpdateEvt, requests) <-
          runRequesterT
            ( runGameT
                sessionState
                (appMainWidget wsOpenEvt initSess.pendingAsName roleDyn)
            )
            responses
        (taggedReqs, responses) <- tagRequests requests taggedResps

    persistRole roleDyn
  pure ()

appMainWidget
  :: (GameWidgetIO t m)
  => Event t ()
  -> Maybe Text
  -> Dynamic t ClientRole
  -> m (Event t ClientRole)
appMainWidget openEvt mPendingAsName roleDyn = do
  actorsMapDyn <- askActors
  activeClientsDyn <- askActiveClients

  autoClaimByNameEvt <- autoClaimByName mPendingAsName actorsMapDyn
  syncRoleToServer openEvt roleDyn

  let widgetSelector = ffor roleDyn $ \case
        RoleUnassigned -> setupOverlayWidget actorsMapDyn activeClientsDyn
        RoleGM -> uiWidget Nothing Nothing roleDyn
        RolePlayer actorId -> uiWidget Nothing (Just actorId) roleDyn

  roleEvtEvt <- dyn widgetSelector
  uiRoleEvt <- switchHold never roleEvtEvt
  pure $ leftmost [autoClaimByNameEvt, uiRoleEvt]

data ViewModeChange
  = UserChange ViewMode
  | ServerMapModeChange MapMode

applyChange :: ViewModeChange -> ViewMode -> ViewMode
applyChange (UserChange vm) _ = vm
applyChange (ServerMapModeChange mm) currentMode =
  case currentMode of
    ViewCardEditor -> ViewCardEditor
    ViewGridMap -> mapModeToViewMode mm
    ViewRanksMode -> mapModeToViewMode mm

mapModeToViewMode :: MapMode -> ViewMode
mapModeToViewMode MapModeGrid = ViewGridMap
mapModeToViewMode MapModeRank = ViewRanksMode

uiWidget
  :: (GameWidgetIO t m)
  => Maybe StagingState
  -- ^ Optional initial staging state
  -> Maybe ActorId
  -- ^ Initial active actor
  -> Dynamic t ClientRole
  -- ^ Role dynamic
  -> m (Event t ClientRole)
uiWidget mStaging initialActorId identityDyn = componentS "app-container" (S.flexCol <> S.hScreen <> S.overflowHidden) $ do
  mapModeDyn <- askMapMode
  rec -- View mode state handling
      let changeEvt =
            leftmost
              [ UserChange <$> viewModeUserEvt
              , ServerMapModeChange <$> updated mapModeDyn
              ]
      initialMapMode <- sample (current mapModeDyn)
      currentViewModeDyn <- foldDyn applyChange (mapModeToViewMode initialMapMode) changeEvt

      -- Trigger server map mode update if user selected Grid Map or Ranks Mode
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
      (viewModeUserEvt, switchProfileEvt) <- divS appRoot $ do
        rec selectedActorId <- holdDyn initialActorId (leftmost [sidebarActiveChange, mapActiveChange])
            let effectiveSelectedActorIdDyn =
                  zipDynWith
                    ( \role userSel ->
                        case role of
                          RolePlayer claimedActorId -> Just claimedActorId
                          RoleGM -> userSel
                          RoleUnassigned -> userSel
                    )
                    identityDyn
                    selectedActorId
            ( sidebarActiveChange
              , resumeDefenseEvt
              , viewModeUserEvt'
              , openRulesTabEvt
              , tableActionEvt
              , switchProfileEvt'
              ) <-
              sidebarWidget selectedActorId currentViewModeDyn identityDyn
            (mapActiveChange, defenseHandClickEvt) <-
              mainContentWidget
                mStaging
                effectiveSelectedActorIdDyn
                currentViewModeDyn
                defenseTargetDyn
                defenseStagingDyn
                tableActionEvt

            -- Right Sidebar — returns Event t DefenseTarget from challenge clicks
            openDefenseEvt <- sidebarRightWidget effectiveSelectedActorIdDyn identityDyn

            -- Render defense modal overlay and handle defense actions (returns live defenseTargetDyn & defenseStagingDyn)
            (defenseTargetDyn, defenseStagingDyn) <-
              defenseModalWidget
                initialActorId
                effectiveSelectedActorIdDyn
                resumeDefenseEvt
                openDefenseEvt
                defenseHandClickEvt

            -- Render in-app rules viewer modal overlay
            rulesViewerModalWithTab (Just <$> openRulesTabEvt)

        return (viewModeUserEvt', switchProfileEvt')
  pure (RoleUnassigned <$ switchProfileEvt)

headWidget :: (DomBuilder t m) => m ()
headWidget = do
  elAttr "meta" ("charset" =: "utf-8") blank
  elAttr "meta" ("name" =: "viewport" <> "content" =: "width=device-width, initial-scale=1") blank
  el "title" $ text "CardPG"
  elAttr
    "link"
    ( "rel" =: "stylesheet"
        <> "href"
          =: "https://fonts.googleapis.com/css2?family=Cinzel:wght@400;700;900&family=Lora:ital,wght@0,400;0,700;1,400&family=Almendra:ital,wght@0,400;0,700;1,400;1,700&display=swap"
    )
    blank
  elAttr "link" ("rel" =: "stylesheet" <> "href" =: "https://unpkg.com/open-props") blank
  elAttr "link" ("href" =: "base.css" <> "rel" =: "stylesheet") blank
  elAttr "link" ("href" =: "atomic.css" <> "rel" =: "stylesheet") blank
  el "script" $
    text
      "(function() {\n\
      \  function adjustPopover(el) {\n\
      \    if (!el) return;\n\
      \    var popover = el.querySelector(':scope > .game-kw-tooltip, :scope > .game-card-popover');\n\
      \    if (!popover) return;\n\
      \    var container = el.closest('.rules-content') || el.closest('.obsidian-panel') || document.body;\n\
      \    var elRect = el.getBoundingClientRect();\n\
      \    var cRect = container.getBoundingClientRect();\n\
      \    var isCard = popover.classList.contains('game-card-popover');\n\
      \    var popoverWidth = popover.offsetWidth || (isCard ? 200 : 288);\n\
      \    var popoverHeight = popover.offsetHeight || (isCard ? 280 : 150);\n\
      \    if (elRect.left + popoverWidth > cRect.right - 16) {\n\
      \      el.classList.add('kw-align-right');\n\
      \    } else {\n\
      \      el.classList.remove('kw-align-right');\n\
      \    }\n\
      \    if (elRect.top - popoverHeight < cRect.top + 16) {\n\
      \      el.classList.add('kw-align-bottom');\n\
      \    } else {\n\
      \      el.classList.remove('kw-align-bottom');\n\
      \    }\n\
      \  }\n\
      \  document.addEventListener('mouseover', function(e) {\n\
      \    var el = e.target && e.target.closest && e.target.closest('.game-kw-interactive, .game-card-link');\n\
      \    if (el) adjustPopover(el);\n\
      \  }, { passive: true });\n\
      \  document.addEventListener('focusin', function(e) {\n\
      \    var el = e.target && e.target.closest && e.target.closest('.game-kw-interactive, .game-card-link');\n\
      \    if (el) adjustPopover(el);\n\
      \  }, { passive: true });\n\
      \  function adjustAllActive() {\n\
      \    document.querySelectorAll('.game-kw-interactive.active-kw, .game-card-link.active-kw').forEach(adjustPopover);\n\
      \  }\n\
      \  if (document.readyState === 'loading') {\n\
      \    document.addEventListener('DOMContentLoaded', adjustAllActive);\n\
      \  } else {\n\
      \    adjustAllActive();\n\
      \  }\n\
      \  if (typeof MutationObserver !== 'undefined') {\n\
      \    var obs = new MutationObserver(function() {\n\
      \      adjustAllActive();\n\
      \    });\n\
      \    obs.observe(document.documentElement, { childList: true, subtree: true });\n\
      \  }\n\
      \})();"
