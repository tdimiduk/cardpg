{-# LANGUAGE LambdaCase #-}
{-# LANGUAGE MonoLocalBinds #-}
{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE RecursiveDo #-}
{-# LANGUAGE ScopedTypeVariables #-}
{-# LANGUAGE TupleSections #-}

module Frontend.App (appWidget, headWidget, uiWidget) where

import Control.Monad.Fix (MonadFix)
import Control.Monad.IO.Class (MonadIO, liftIO)
import Data.Aeson (eitherDecode, encode)
import Data.ByteString.Lazy qualified as BL
import Data.Foldable (find)
import Data.Functor (void)
import Data.Map qualified as Map
import Data.Maybe (fromMaybe, isJust)
import Data.Text (Text)
import Data.Text qualified as T
import Data.Text.Encoding (decodeUtf8)
import Data.UUID.Types (UUID)
import Data.UUID.Types qualified as UUID
import Frontend.Editor (editorWidget)
import Frontend.Style.DSL qualified as S
import Frontend.Util (widgetHoldE)
import Language.Javascript.JSaddle (JSM, eval, liftJSM, valToText)
import Reflex.Dom.Core hiding (button)
import Reflex.Dom.GadtApi.WebSocket (TaggedResponse, tagRequests)

import Api.Reflex (ClientInfo (..), GameView (..), ServerPush (..), WsMessage (..))
import Api.Request qualified as Req
import Api.Types (ClientRole (..), Phase (..), PlayMode (..))
import Core.Primitives (ActorId (..), CardInstanceId, Identified (..))
import Core.Rules.Action (ActionDef)
import Core.State
  ( ActiveChallenge (..)
  , ActiveChallengeResolution (..)
  , ActorState (..)
  , CoreCardState (..)
  , MapMode (..)
  , identifiedLookup
  )

import Frontend.LocalStorage

import Frontend.Game.ChronometerBar (chronometerBarWidget)
import Frontend.Game.Class
import Frontend.Game.Defense (DefenseAction (..), DefenseTarget (..))
import Frontend.Game.DefenseStaging
  ( DefenseStagingState (..)
  , DefenseStagingUpdate (..)
  , applyDefenseStagingUpdate
  , emptyDefenseStaging
  , isDefenseStagingActive
  )
import Frontend.Game.DefenseWidget (defenseWidget)
import Frontend.Game.ExplorationBoard (explorationBoardWidget)
import Frontend.Game.Hand (handWidget)
import Frontend.Game.MapBoard (mapBoardWidget)
import Frontend.Game.VigilanceTableau (vigilanceTableauWidget)

import Frontend.Game.Planning (StagingState)
import Frontend.Game.Sidebar (ViewMode (..), sidebarWidget)
import Frontend.Game.SidebarRight (getActiveDefenseTarget, sidebarRightWidget)
import Frontend.Rules.Viewer (rulesViewerModalWithTab)

import Frontend.Style.Common (Style, classNames, componentS, divS, elS, textGoldBright)
import Frontend.UI.Button

-- | Root layout for the app (full-screen row)
appRoot :: Style
appRoot = S.flexRow <> S.hScreen <> S.bgTransparent <> S.text1 <> S.overflowHidden

-- | Main content area (right of sidebar)
mainContent :: Style
mainContent = S.flexCol <> S.flex1 <> S.relative <> S.bgTransparent <> S.css "min-w-0" "min-width" "0"

-- | JavaScript snippet that retrieves the persistent browser client UUID from
-- @localStorage@ (@cardpg_client_id@), generating and storing a new UUID v4
-- (using @crypto.randomUUID()@ with a @Math.random()@ fallback for non-secure
-- contexts) if one does not already exist.
getOrCreateClientIdJs :: String
getOrCreateClientIdJs =
  "(function() { \
  \ var id = localStorage.getItem('cardpg_client_id'); \
  \ if (!id) { \
  \   id = typeof crypto !== 'undefined' && crypto.randomUUID ? crypto.randomUUID() : \
  \     'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, function(c) { \
  \       var r = Math.random() * 16 | 0, v = c == 'x' ? r : (r & 0x3 | 0x8); \
  \       return v.toString(16); \
  \     }); \
  \   localStorage.setItem('cardpg_client_id', id); \
  \ } \
  \ return id; \
  \})()"

-- | Loads the persistent client UUID from browser @localStorage@, generating
-- and storing a new one if absent.
loadOrCreateClientId :: JSM (Maybe UUID)
loadOrCreateClientId = do
  cidVal <- eval getOrCreateClientIdJs
  UUID.fromText <$> valToText cidVal

-- | Parses a serialized 'ClientRole' stored in @localStorage@.
parseRole :: Text -> ClientRole
parseRole roleStr
  | roleStr == "GM" = RoleGM
  | Just uuidText <- T.stripPrefix "player:" roleStr
  , Just rId <- UUID.fromText uuidText =
      RolePlayer (ActorId rId)
  | otherwise = RoleUnassigned

data ClientData = ClientData
  { id :: UUID
  , name :: Maybe Text
  , role :: ClientRole
  }

clientProfileData :: (Applicative m, Prerender t m) => m (Dynamic t (Maybe ClientData))
clientProfileData = prerender (pure Nothing) $ liftJSM $ do
  mCid <- loadOrCreateClientId
  mName <- localStorageGet "cardpg_client_name"
  role <- maybe RoleUnassigned parseRole <$> localStorageGet "cardpg_client_role"

  case mCid of
    Nothing -> return Nothing
    Just clientId -> return $ Just $ ClientData clientId mName role

appWidget :: (MonadWidget t m, Prerender t m) => T.Text -> m ()
appWidget wsBaseUrl = do
  profileDyn <- clientProfileData
  pb <- getPostBuild

  let clientReadyEvt = fmapMaybe id $ leftmost [current profileDyn <@ pb, updated profileDyn]
  _ <- widgetHold (divS (S.p S.S4 <> S.textCenter <> S.text S.Gray 5) (text "Loading Profile...")) $ ffor clientReadyEvt $ \clientData -> do
    (identityUpdateEvt, triggerIdentityUpdate) <- newTriggerEvent
    identityDyn <- holdDyn (fmap (,clientData.role) clientData.name) identityUpdateEvt

    (openEvt, triggerOpen) <- newTriggerEvent

    performEvent_ $ ffor (updated identityDyn) $ \case
      Nothing -> liftJSM $ do
        localStorageRemove "cardpg_client_name"
        localStorageRemove "cardpg_client_role"
      Just (name, role) -> liftJSM $ do
        localStorageSet "cardpg_client_name" name
        let roleStr = case role of
              RoleGM -> "GM"
              RoleUnassigned -> "unassigned"
              RolePlayer (ActorId uuid) -> "player:" <> UUID.toText uuid
        localStorageSet "cardpg_client_role" roleStr

    rec let wsUrl = wsBaseUrl <> "?clientId=" <> T.pack (show clientData.id)
            reqsEncoded = fmap (map (decodeUtf8 . BL.toStrict . encode)) taggedReqs
        (wsOpenEvt, pushEvt, taggedResps) <- connectWebSocket wsUrl reqsEncoded

        sessionState <- makeSessionState pushEvt identityDyn

        (_, requests) <-
          runRequesterT
            ( runGameT
                sessionState
                (appMainWidget triggerIdentityUpdate openEvt identityDyn)
            )
            responses
        (taggedReqs, responses) <- tagRequests requests taggedResps

    prerender_ (pure ()) $ do
      performEvent_ $ ffor wsOpenEvt $ \_ -> do
        liftIO $ triggerOpen ()
    pure ()
  pure ()

appMainWidget
  :: (GameWidgetIO t m)
  => (Maybe (Text, ClientRole) -> IO ())
  -> Event t ()
  -> Dynamic t (Maybe (Text, ClientRole))
  -> m ()
appMainWidget triggerIdentityUpdate openEvt identityDyn = do
  actorsMapDyn <- askActors
  activeClientsDyn <- askActiveClients

  -- Auto-sync profile when identity changes or connection is established
  let welcomeSyncEvt = attach (current identityDyn) openEvt
      syncDataEvt =
        leftmost
          [ fmapMaybe fst welcomeSyncEvt
          , fmapMaybe id (updated identityDyn)
          ]
      joinReq = fmap (\(name, _) -> Req.Join name) syncDataEvt
      roleReq = fmap (\(_, role) -> Req.SetRole role) syncDataEvt

  _ <- requestGame joinReq
  _ <- requestGame roleReq

  let widgetSelector = ffor identityDyn $ \case
        Nothing -> do
          submitEvt <- setupOverlayWidget actorsMapDyn activeClientsDyn
          prerender_ (pure ()) $ do
            performEvent_ $ ffor submitEvt $ \mIdent -> do
              liftIO $ triggerIdentityUpdate mIdent
        Just (_, role) -> do
          let initialActor = case role of
                RolePlayer actorId -> Just actorId
                _ -> Nothing
          uiWidget Nothing initialActor triggerIdentityUpdate identityDyn

  _ <- dyn widgetSelector
  pure ()

-- | Establishes the WebSocket connection and decodes messages into Push/Response events.
connectWebSocket
  :: (MonadWidget t m)
  => T.Text
  -> Event t [T.Text]
  -> m (Event t (), Event t ServerPush, Event t TaggedResponse)
connectWebSocket wsUrl sendEvt = do
  let wsConfig = def{_webSocketConfig_send = sendEvt}
  ws <- webSocket wsUrl wsConfig
  let rawMsg = _webSocket_recv ws
      decodeResult = eitherDecode . BL.fromStrict <$> rawMsg
      wsMsg = fmapMaybe (either (const Nothing) Just) decodeResult
      decodeErrors = fmapMaybe (either Just (const Nothing)) decodeResult
      pushEvt = fmapMaybe (\case WsMsgPush p -> Just p; _ -> Nothing) wsMsg
      taggedResps = fmapMaybe (\case WsMsgResponse r -> Just r; _ -> Nothing) wsMsg

  performEvent_ $ ffor decodeErrors $ \err ->
    liftIO $ putStrLn $ "WS Decode Error: " <> err

  pure (_webSocket_open ws, pushEvt, taggedResps)

-- | Constructs the session state by folding incoming server push events.
makeSessionState
  :: (Reflex t, MonadHold t m, MonadFix m)
  => Event t ServerPush
  -> Dynamic t (Maybe (Text, ClientRole))
  -> m (SessionState t)
makeSessionState pushEvt identityDyn = do
  let gameEvt =
        fmapMaybe
          (\case PushWelcome{game = g} -> Just g; PushUpdate{game = g} -> Just g; _ -> Nothing)
          pushEvt
  actorsMapDyn <- holdDyn Map.empty (fmap (.actors) gameEvt)
  canUndoPhaseDyn <- holdDyn False (fmap (.canUndoPhase) gameEvt)
  logsDyn <-
    foldDyn
      ($)
      []
      ( leftmost
          [ const <$> fmapMaybe (\case PushWelcome{history = h} -> Just h; _ -> Nothing) pushEvt
          , const <$> fmapMaybe (\case PushResetLogs{history = h} -> Just h; _ -> Nothing) pushEvt
          , flip (++) <$> fmapMaybe (\case PushNewLogs l -> Just l; _ -> Nothing) pushEvt
          ]
      )
  phaseDyn <-
    holdDyn
      Planning
      ( leftmost
          [ fmapMaybe (\case PushWelcome{phase = p} -> Just p; _ -> Nothing) pushEvt
          , fmapMaybe (\case PushUpdate{newPhase = Just p} -> Just p; _ -> Nothing) pushEvt
          ]
      )
  mapModeDyn <- holdDyn MapModeGrid (fmap (fromMaybe MapModeGrid . (.mapMode)) gameEvt)
  activeClientsDyn <- holdDyn Map.empty (fmap (.activeClients) gameEvt)
  playModeDyn <- holdDyn ModeCrisis (fmap (.playMode) gameEvt)
  worldStateDyn <- holdDyn Nothing (fmap (.worldState) gameEvt)
  useVigilanceDyn <- holdDyn False (fmap (.useVigilance) gameEvt)
  pure $
    SessionState
      actorsMapDyn
      logsDyn
      phaseDyn
      mapModeDyn
      activeClientsDyn
      identityDyn
      canUndoPhaseDyn
      playModeDyn
      worldStateDyn
      useVigilanceDyn

data ViewModeChange
  = UserChange ViewMode
  | ServerMapModeChange MapMode

applyChange :: ViewModeChange -> ViewMode -> ViewMode
applyChange (UserChange vm) _ = vm
applyChange (ServerMapModeChange mm) currentMode =
  case currentMode of
    ViewCardEditor -> ViewCardEditor
    _ -> mapModeToViewMode mm

mapModeToViewMode :: MapMode -> ViewMode
mapModeToViewMode MapModeGrid = ViewGridMap
mapModeToViewMode MapModeRank = ViewRanksMode

uiWidget
  :: (GameWidgetIO t m)
  => Maybe StagingState
  -- ^ Optional initial staging state
  -> Maybe ActorId
  -- ^ Initial active actor
  -> (Maybe (Text, ClientRole) -> IO ())
  -- ^ Trigger callback
  -> Dynamic t (Maybe (Text, ClientRole))
  -- ^ Identity dynamic
  -> m ()
uiWidget mStaging initialActorId triggerIdentityUpdate identityDyn = componentS "app-container" (S.flexCol <> S.hScreen <> S.overflowHidden) $ do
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
                  _ -> Nothing
              )
              changeEvt
      _ <- requestGame mapModeRequestEvt
      viewModeUserEvt <- divS appRoot $ do
        rec selectedActorId <- holdDyn initialActorId (leftmost [sidebarActiveChange, mapActiveChange])
            (sidebarActiveChange, resumeDefenseEvt, viewModeUserEvt', openRulesTabEvt, tableActionEvt) <-
              sidebarWidget selectedActorId currentViewModeDyn triggerIdentityUpdate identityDyn
            (mapActiveChange, defenseHandClickEvt) <-
              mainContentWidget
                mStaging
                selectedActorId
                currentViewModeDyn
                identityDyn
                defenseTargetDyn
                defenseStagingDyn
                tableActionEvt

            -- Right Sidebar — now returns Event t DefenseTarget from challenge clicks
            let effectiveSelectedActorIdDyn =
                  zipDynWith
                    ( \mIdent userSel ->
                        case mIdent of
                          Just (_, RolePlayer claimedActorId) -> Just claimedActorId
                          _ -> userSel
                    )
                    identityDyn
                    selectedActorId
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

        return viewModeUserEvt'
  pure ()

setupOverlayWidget
  :: forall t m
   . (GameWidget t m, Prerender t m)
  => Dynamic t (Map.Map ActorId ActorState)
  -> Dynamic t (Map.Map UUID ClientInfo)
  -> m (Event t (Maybe (Text, ClientRole)))
setupOverlayWidget actorsMapDyn activeClientsDyn = componentS
  "setup-overlay"
  ( S.flexCol
      <> S.itemsCenter
      <> S.justifyCenter
      <> S.hScreen
      <> S.wFull
      <> S.css "bg-slate-950" "background-color" "#020617"
  )
  $ do
    divS
      ( S.cls "obsidian-panel"
          <> S.p S.S8
          <> S.roundedS (S.Px 8)
          <> S.border1
          <> S.border S.Yellow 10
          <> S.w (S.Px 450)
          <> S.flexCol
          <> S.gap S.S6
          <> S.css "backdrop-blur-md" "backdrop-filter" "blur(12px)"
          <> S.css "bg-opacity-80" "background-color" "rgba(15, 23, 42, 0.8)"
      )
      $ do
        elS "h1" (S.text2Xl <> S.fontBold <> S.textCenter <> S.cls "fantasy-font" <> textGoldBright) $
          text "CardPG - Enter Scenario"

        divS (S.flexCol <> S.gap S.S2) $ do
          elS "label" (S.textXs <> S.fontBold <> S.text S.Gray 4 <> S.uppercase <> S.trackingWider) $
            text "Display Name"
          nameInput <-
            inputElement $
              def & initialAttributes .~ ("placeholder" =: "Your name..." <> "class" =: classNames inputStyle)
          let nameValDyn = _inputElement_value nameInput

          elS
            "label"
            (S.textXs <> S.fontBold <> S.text S.Gray 4 <> S.uppercase <> S.trackingWider <> S.mt S.S2)
            $ text "Choose Your Identity"

          rec selectedRoleDyn <- holdDyn RoleUnassigned roleSelectEvt
              gmClick <-
                roleCard
                  "Game Master"
                  "Control monsters, advance rounds, and edit scenario."
                  (constDyn RoleGM)
                  selectedRoleDyn
                  (constDyn False)

              elS "div" (S.textXs <> S.text S.Gray 5 <> S.mt S.S2 <> S.cls "fantasy-font") $
                text "Available Characters"

              let pcsDyn = fmap (Map.filter (\as -> as.actorType == "PC")) actorsMapDyn
              pcClicks <- listWithKey pcsDyn $ \aid actorDyn -> do
                let isClaimedDyn = fmap (.name) . find (\c -> c.role == RolePlayer aid) <$> activeClientsDyn
                    isDisabledDyn = fmap isJust isClaimedDyn
                    claimTextDyn = ffor isClaimedDyn $ \case
                      Nothing -> "Click to claim character"
                      Just cName -> "Claimed by " <> cName
                nameDyn <- holdUniqDyn $ fmap (.name) actorDyn
                click <- roleCard nameDyn claimTextDyn (constDyn (RolePlayer aid)) selectedRoleDyn isDisabledDyn
                return (RolePlayer aid <$ click)

              let pcClickEvt = switchDyn (leftmost . Map.elems <$> pcClicks)
                  roleSelectEvt = leftmost [RoleGM <$ gmClick, pcClickEvt]

          let isSubmitDisabledDyn = ffor2 nameValDyn selectedRoleDyn $ \name role ->
                T.null (T.strip name) || role == RoleUnassigned

          btnClick <-
            button
              ( (def :: ButtonConfig t)
                  & #variant
                  .~ VariantPrimary
                  & #fullWidth
                  .~ True
                  & #disabled
                  .~ isSubmitDisabledDyn
                  & #extraStyle
                  .~ S.mt S.S4
              )
              $ text "Begin Adventure"

          let submitEvt = current ((,) <$> nameValDyn <*> selectedRoleDyn) <@ btnClick
          return $ Just <$> submitEvt
  where
    inputStyle =
      S.wFull
        <> S.css "bg-slate-900" "background-color" "#0f172a"
        <> S.border1
        <> S.border S.Gray 10
        <> S.rounded
        <> S.px S.S3
        <> S.py S.S2
        <> S.textSm
        <> S.textWhite
        <> S.css "focus:outline-none" "outline" "none"
        <> S.pseudo "focus" (S.border S.Yellow 5)

roleCard
  :: (DomBuilder t m, PostBuild t m, MonadHold t m, MonadFix m)
  => Dynamic t Text
  -> Dynamic t Text
  -> Dynamic t ClientRole
  -> Dynamic t ClientRole
  -> Dynamic t Bool
  -> m (Event t ())
roleCard titleDyn descDyn cardRoleDyn selectedRoleDyn isDisabledDyn = do
  let isSelectedDyn = (==) <$> cardRoleDyn <*> selectedRoleDyn
      cardStyleDyn = ffor2 isSelectedDyn isDisabledDyn $ \isSelected isDisabled ->
        let base =
              S.wFull
                <> S.p S.S3
                <> S.rounded
                <> S.border1
                <> S.flexCol
                <> S.gap S.S1
                <> S.relative

            stateStyle =
              if
                | isDisabled ->
                    S.css "bg-slate-900" "background-color" "#0f172a"
                      <> S.css "border-slate-800" "border-color" "#1e293b"
                      <> S.opacity50
                      <> S.css "cursor-not-allowed" "cursor" "not-allowed"
                | isSelected ->
                    S.css "bg-slate-800" "background-color" "#1e293b"
                      <> S.border S.Yellow 5
                      <> S.css "shadow-yellow" "box-shadow" "0 0 10px rgba(250,204,21,0.2)"
                      <> S.cursorPointer
                | otherwise ->
                    S.css "bg-slate-900" "background-color" "#0f172a"
                      <> S.border S.Gray 10
                      <> S.hover (S.css "bg-slate-800" "background-color" "#1e293b")
                      <> S.cursorPointer
         in base <> stateStyle

  (cardEl, _) <- elDynAttr' "div" (ffor cardStyleDyn $ \s -> "class" =: classNames s) $ do
    elS "div" (S.fontBold <> S.textSm <> S.textWhite) $ dynText titleDyn
    elS "div" (S.fontSize 10 <> S.text S.Gray 5) $ dynText descDyn

  let clickEvt = domEvent Click cardEl
  return $ gate (not <$> current isDisabledDyn) clickEvt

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
      handWidgetResDyn <-
        widgetHold (return (constDyn Nothing, constDyn Nothing, never)) $
          ffor triggerEvt $ \(actorsMap, mId) ->
            case mId >>= \aid -> identifiedLookup aid actorsMap of
              Nothing -> return (constDyn Nothing, constDyn Nothing, never)
              Just (Identified i c) -> do
                let actorDyn = ffor actorsMapDyn $ \actors ->
                      fromMaybe (Identified i c) (identifiedLookup i actors)
                handWidget
                  mStaging
                  rankMoveClickEvt
                  tableActionEvt
                  mapTargetClickEvt
                  defenseTargetDyn
                  defenseStagingDyn
                  actorDyn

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
  -> m (Event t (Maybe ActorId), Event t CardInstanceId)
explorationWidget selectedActorId defenseTargetDyn defenseStagingDyn = do
  explorationBoardWidget selectedActorId

  actorsMapDyn <- askActors
  useVigilanceDyn <- askUseVigilance
  pb <- getPostBuild
  let welcomeArrivalEvt = void (ffilter (not . Map.null) (updated actorsMapDyn))
      triggerEvt =
        attach (current actorsMapDyn) $
          leftmost
            [ updated selectedActorId
            , current selectedActorId <@ welcomeArrivalEvt
            , current selectedActorId <@ pb
            ]
  defClickEvtsDyn <- widgetHold (return never) $ ffor triggerEvt $ \(actorsMap, mId) ->
    case mId >>= \aid -> identifiedLookup aid actorsMap of
      Nothing -> return never
      Just (Identified i c) -> do
        let actorDyn = ffor actorsMapDyn $ \actors ->
              fromMaybe (Identified i c) (identifiedLookup i actors)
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

data ActivePlayView = ViewEditor | ViewCrisis | ViewExploration
  deriving stock (Eq, Show)

-- | Main content wrapper hosting card editor, crisis map, or exploration board.
mainContentWidget
  :: (GameWidgetIO t m)
  => Maybe StagingState
  -> Dynamic t (Maybe ActorId)
  -> Dynamic t ViewMode
  -> Dynamic t (Maybe (Text, ClientRole))
  -> Dynamic t (Maybe DefenseTarget)
  -> Dynamic t DefenseStagingState
  -> Event t (CardInstanceId, Text, Int, ActionDef)
  -> m (Event t (Maybe ActorId), Event t CardInstanceId)
mainContentWidget mStaging selectedActorId currentViewModeDyn identityDyn defenseTargetDyn defenseStagingDyn tableActionEvt =
  componentS "main-content" mainContent $ do
    chronometerBarWidget
    let effectiveSelectedActorIdDyn =
          zipDynWith
            ( \mIdent userSel ->
                case mIdent of
                  Just (_, RolePlayer claimedActorId) -> Just claimedActorId
                  _ -> userSel
            )
            identityDyn
            selectedActorId

    playModeDyn <- askPlayMode
    let activePlayViewDyn = ffor2 currentViewModeDyn playModeDyn $ \vm pm ->
          case vm of
            ViewCardEditor -> ViewEditor
            _ -> case pm of
              ModeCrisis -> ViewCrisis
              ModeAdventuring -> ViewExploration

    let crisisWidgetBranch =
          mapWidget mStaging effectiveSelectedActorIdDyn defenseTargetDyn defenseStagingDyn tableActionEvt
        explorationWidgetBranch =
          explorationWidget effectiveSelectedActorIdDyn defenseTargetDyn defenseStagingDyn
        editorWidgetBranch = do
          editorWidget
          return (never, never)

    let renderActiveView = \case
          ViewEditor -> editorWidgetBranch
          ViewCrisis -> crisisWidgetBranch
          ViewExploration -> explorationWidgetBranch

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

-- | Handles the defense modal overlay, shared "From Hand" staging state,
-- and maps defense actions to API requests.
defenseModalWidget
  :: (GameWidget t m, Adjustable t m, MonadIO m)
  => Maybe ActorId
  -> Dynamic t (Maybe ActorId)
  -> Event t ActorId
  -> Event t DefenseTarget
  -> Event t CardInstanceId
  -> m (Dynamic t (Maybe DefenseTarget), Dynamic t DefenseStagingState)
defenseModalWidget initialActorId selectedActorId resumeDefenseEvt openDefenseEvt defenseHandClickEvt = do
  actorsMapDyn <- askActors
  logsDyn <- askLogs
  let currentActorDyn = ffor2 selectedActorId actorsMapDyn $ \mAid actors ->
        mAid >>= (`Map.lookup` actors)

  rec let closePanelEvt =
            ffilter
              (\case ClosePanel -> True; EndDefense -> True; BailOutAction _ -> True; _ -> False)
              defenseWidgetEvt

      let actorSelectedEvt = updated selectedActorId
      pb <- getPostBuild
      let actorSelectedOrBuildEvt = leftmost [actorSelectedEvt, initialActorId <$ pb]
          autoOpenEvt =
            attachWith
              (\(actorsMap, history) mActorId -> getActiveDefenseTarget mActorId actorsMap history)
              (current (zipDyn actorsMapDyn logsDyn))
              actorSelectedOrBuildEvt

          manualResumeEvt =
            attachWith
              (\(actorsMap, history) actorId -> getActiveDefenseTarget (Just actorId) actorsMap history)
              (current (zipDyn actorsMapDyn logsDyn))
              resumeDefenseEvt

      -- Defense modal state: Nothing = closed, Just target = open
      --
      -- When a challenge is clicked, we check if the selected actor already has
      -- an active defense. If so, we redirect to that defense (conflict detection)
      defenseTargetDyn <-
        holdDyn Nothing $
          leftmost
            [ Just
                <$> attachWith
                  ( \(mActorId, actorsMap) newTarget ->
                      -- Conflict detection: if actor is already defending a different challenge,
                      -- open that defense instead.
                      let mActiveDefense = do
                            actorId <- mActorId
                            actorState <- Map.lookup actorId actorsMap
                            _defending <- actorState.coreState.defending
                            pure (actorState, _defending)
                       in case mActiveDefense of
                            Just (_actorState, defending) ->
                              if defending.activeChallenge.id /= newTarget.challenge.id
                                then -- Actor is defending a different challenge — keep active defense
                                  newTarget{challenge = defending.activeChallenge}
                                else newTarget
                            Nothing -> newTarget
                  )
                  (current (zipDyn selectedActorId actorsMapDyn))
                  openDefenseEvt
            , autoOpenEvt
            , manualResumeEvt
            , Nothing <$ closePanelEvt
            ]

      let defenseModeDyn = ffor2 defenseTargetDyn currentActorDyn $ \mTarget mActor ->
            maybe False (isDefenseStagingActive mTarget) mActor

      -- Shared "From Hand" defense staging state
      let stagingUpdateEvt =
            leftmost
              [ attachWithMaybe
                  ( \(mTarget, mActor) cid -> case (mTarget, mActor) of
                      (Just tgt, Just actor)
                        | isDefenseStagingActive (Just tgt) actor ->
                            Just (StageDefenseCard tgt.challenge actor cid)
                      _ -> Nothing
                  )
                  (current ((,) <$> defenseTargetDyn <*> currentActorDyn))
                  defenseHandClickEvt
              , fmapMaybe (\case UnstageCard cid -> Just (UnstageDefenseCard cid); _ -> Nothing) defenseWidgetEvt
              , attachWithMaybe
                  ( \(mTarget, mActor) act -> case (mTarget, mActor, act) of
                      (Just tgt, Just actor, PromoteCardToStack cid) ->
                        Just (PromoteDefenseStack tgt.challenge actor cid)
                      _ -> Nothing
                  )
                  (current ((,) <$> defenseTargetDyn <*> currentActorDyn))
                  defenseWidgetEvt
              , fmapMaybe (\case DemoteStack -> Just DemoteDefenseStack; _ -> Nothing) defenseWidgetEvt
              , ClearDefenseStaging
                  <$ ffilter
                    ( \case
                        ClearStagedHand -> True
                        CommitStagedHand -> True
                        FlipCard -> True
                        ClosePanel -> True
                        EndDefense -> True
                        BailOutAction _ -> True
                        _ -> False
                    )
                    defenseWidgetEvt
              , ClearDefenseStaging <$ updated selectedActorId
              , ClearDefenseStaging <$ ffilter not (updated defenseModeDyn)
              , SanitizeDefenseStaging <$> fmapMaybe id (updated currentActorDyn)
              ]
      defenseStagingDyn <- foldDyn applyDefenseStagingUpdate emptyDefenseStaging stagingUpdateEvt

      -- Dispatch API requests in strict sequential order:
      -- 1. CommitHandCards (if hand cards are staged when FlipCard or CommitStagedHand fires)
      -- 2. PlayChallengeStack (if a stack is staged when FlipCard or CommitStagedHand fires)
      -- 3. Defend / AddConsequence / EndDefense / CommitVigilance / AbortExplorationChallenge
      let actionContextDyn = (,,) <$> selectedActorId <*> defenseTargetDyn <*> defenseStagingDyn
          handCommitReq =
            attachWithMaybe
              ( \(mAid, mTarget, st) act -> case (mAid, mTarget, act) of
                  (Just aid, Just target, FlipCard)
                    | not (null st.stagedHandCards) ->
                        Just (Req.CommitHandCards aid target.challenge.id st.stagedHandCards)
                  (Just aid, Just target, CommitStagedHand)
                    | not (null st.stagedHandCards) ->
                        Just (Req.CommitHandCards aid target.challenge.id st.stagedHandCards)
                  _ -> Nothing
              )
              (current actionContextDyn)
              defenseWidgetEvt
          stackCommitReq =
            attachWithMaybe
              ( \(mAid, mTarget, st) act -> case (mAid, mTarget, st.stagedStackAction, act) of
                  (Just aid, Just target, Just acId, FlipCard) ->
                    Just (Req.PlayChallengeStack aid target.challenge.id acId st.stagedStackResources)
                  (Just aid, Just target, Just acId, CommitStagedHand) ->
                    Just (Req.PlayChallengeStack aid target.challenge.id acId st.stagedStackResources)
                  _ -> Nothing
              )
              (current actionContextDyn)
              defenseWidgetEvt
          otherDefenseReqs =
            attachWithMaybe
              ( \(mAid, mTarget, _) act -> do
                  aid <- mAid
                  target <- mTarget
                  toDefenseRequest aid target act
              )
              (current actionContextDyn)
              defenseWidgetEvt

      _ <- requestGame handCommitReq
      _ <- requestGame stackCommitReq
      _ <- requestGame otherDefenseReqs

      let triggerDyn = zipDyn defenseTargetDyn selectedActorId
          triggerWithMapEvt = attach (current actorsMapDyn) (updated triggerDyn)

      initialTrigger <- sample (current triggerDyn)
      initialActorsMap <- sample (current actorsMapDyn)

      let renderDefense target actorId actorState = do
            let actorStateDyn = ffor actorsMapDyn $ \m ->
                  fromMaybe actorState (Map.lookup actorId m)
            defenseWidget (constDyn target) actorStateDyn defenseStagingDyn

      let initialWidget = case initialTrigger of
            (Just target, Just actorId)
              | Just actorState <- Map.lookup actorId initialActorsMap ->
                  renderDefense target actorId actorState
            _ -> return never

      defenseWidgetEvt <- widgetHoldE initialWidget $ ffor triggerWithMapEvt $ \(actorsMap, (mTarget, mActorId)) ->
        case (mTarget, mActorId) of
          (Just target, Just actorId)
            | Just actorState <- Map.lookup actorId actorsMap ->
                renderDefense target actorId actorState
          _ -> return never
  pure (defenseTargetDyn, defenseStagingDyn)
  where
    -- \| Route a DefenseAction to the appropriate API request (excluding staged hand commits,
    -- which are dispatched immediately before this request).
    toDefenseRequest actorId target = \case
      FlipCard ->
        Just (Req.Defend actorId target.challenge.id)
      TakeConsequence mSev mCid ->
        Just (Req.AddConsequence actorId mSev mCid)
      EndDefense ->
        Just (Req.EndDefense actorId)
      CommitVigilanceAction ->
        Just (Req.CommitVigilance actorId)
      FormHandDrawAction ->
        Just (Req.FormHandDraw actorId target.challenge.id)
      StopFormingHandAction ->
        Just (Req.StopFormingHand actorId target.challenge.id)
      BailOutAction cid ->
        Just (Req.BailOutChallenge actorId cid)
      CommitStagedHand -> Nothing
      UnstageCard _ -> Nothing
      PromoteCardToStack _ -> Nothing
      DemoteStack -> Nothing
      ClearStagedHand -> Nothing
      ClosePanel -> Nothing -- UI-only: no API call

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
