{-# LANGUAGE MonoLocalBinds #-}
{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE RecursiveDo #-}
{-# LANGUAGE ScopedTypeVariables #-}

module Frontend.App (appWidget, headWidget, uiWidget) where

import Control.Monad.IO.Class (liftIO)
import Data.Map qualified as Map
import Data.Text (Text)
import Reflex.Dom.Core hiding (button)
import Reflex.Dom.GadtApi.WebSocket (tagRequests)

import Api.Types (ClientRole (..))
import Core.Primitives (ActorId)

import Frontend.Game.Class
import Frontend.Game.DefenseModal (defenseModalWidget)
import Frontend.Game.MainContent (mainContentWidget)
import Frontend.Game.Planning (StagingState)
import Frontend.Game.Sidebar (SidebarOut (..), sidebarWidget)
import Frontend.Game.SidebarRight (sidebarRightWidget)
import Frontend.Game.ViewMode (viewModeController)
import Frontend.Role
  ( InitialSession (..)
  , autoClaimByName
  , initialSessionData
  , persistRole
  , setupOverlayWidget
  , syncRoleToServer
  )
import Frontend.Rules.Viewer (rulesViewerModalWithTab)
import Frontend.Session (ServerStreams (..), SessionState (..), connectWebSocket, makeGameState)
import Frontend.Style.Common (Style, componentS, divS)
import Frontend.Style.DSL qualified as S

-- | Root layout for the app (full-screen row)
appRoot :: Style
appRoot = S.flexRow <> S.hScreen <> S.bgTransparent <> S.text1 <> S.overflowHidden

appWidget :: (MonadWidget t m, Prerender t m) => Text -> m ()
appWidget wsBaseUrl = do
  initSess <- initialSessionData
  rec roleDyn <- holdDyn initSess.initialRole roleUpdateEvt
      (wsOpenEvt, streams, taggedResps) <- connectWebSocket wsBaseUrl taggedReqs
      gameState <- makeGameState streams.gameUpdates streams.logUpdates
      activeClientsDyn <- holdDyn Map.empty streams.presenceUpdates
      let sessionState = SessionState{role = roleDyn, activeClients = activeClientsDyn}
      (roleUpdateEvt, requests) <-
        runRequesterT
          ( runGameT gameState $ do
              syncRoleToServer wsOpenEvt sessionState.role
              appMainWidget initSess.pendingAsName sessionState
          )
          responses
      (taggedReqs, responses) <- tagRequests requests taggedResps

  performEvent_ $ ffor streams.serverErrors $ \err ->
    liftIO $ putStrLn $ "Server Error: " <> show err
  persistRole roleDyn

appMainWidget
  :: (GameWidgetIO t m)
  => Maybe Text
  -> SessionState t
  -> m (Event t (Maybe ClientRole))
appMainWidget mPendingAsName session = do
  actorsMapDyn <- askActors
  autoClaimByNameEvt <- autoClaimByName mPendingAsName actorsMapDyn

  roleEvtEvt <- dyn (renderRoleView <$> session.role)
  uiRoleEvt <- switchHold never roleEvtEvt
  pure $ leftmost [Just <$> autoClaimByNameEvt, uiRoleEvt]
  where
    renderRoleView Nothing = do
      actorsMapDyn <- askActors
      fmap Just <$> setupOverlayWidget actorsMapDyn session.activeClients
    renderRoleView (Just role) =
      let initialActor = case role of
            RoleGM -> Nothing
            RolePlayer actorId -> Just actorId
       in fmap (const Nothing) <$> uiWidget Nothing initialActor role

uiWidget
  :: (GameWidgetIO t m)
  => Maybe StagingState
  -- ^ Optional initial staging state
  -> Maybe ActorId
  -- ^ Initial active actor
  -> ClientRole
  -- ^ Claimed client role
  -> m (Event t ())
  -- ^ Fires when the user requests to switch roles (release current role)
uiWidget mStaging initialActorId role = componentS "app-container" (S.flexCol <> S.hScreen <> S.overflowHidden) $ do
  rec currentViewModeDyn <- viewModeController sidebarOut.viewModeChange
      selectedActorId <- holdDyn initialActorId (leftmost [sidebarOut.actorChange, mapActiveChange])
      let effectiveSelectedActorIdDyn = effectiveActorId role selectedActorId
      (sidebarOut, mapActiveChange, defenseState) <-
        divS appRoot $ do
          sidebarOut' <- sidebarWidget role effectiveSelectedActorIdDyn currentViewModeDyn
          (mapActiveChange', defenseHandClickEvt) <-
            mainContentWidget
              role
              effectiveSelectedActorIdDyn
              currentViewModeDyn
              defenseState
              mStaging
              sidebarOut'.tableAction
          openDefenseEvt <- sidebarRightWidget effectiveSelectedActorIdDyn role
          defenseState' <-
            defenseModalWidget
              effectiveSelectedActorIdDyn
              sidebarOut'.resumeDefense
              openDefenseEvt
              defenseHandClickEvt
          rulesViewerModalWithTab (Just <$> sidebarOut'.openRulesTab)
          pure (sidebarOut', mapActiveChange', defenseState')
  pure sidebarOut.switchRole

-- | Clamp the active actor to the claimed actor for players; GMs can freely select any actor.
effectiveActorId
  :: (Reflex t) => ClientRole -> Dynamic t (Maybe ActorId) -> Dynamic t (Maybe ActorId)
effectiveActorId (RolePlayer claimedActorId) _ = constDyn (Just claimedActorId)
effectiveActorId RoleGM selectedActorIdDyn = selectedActorIdDyn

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
