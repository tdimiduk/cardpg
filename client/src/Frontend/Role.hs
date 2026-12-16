{-# LANGUAGE LambdaCase #-}
{-# LANGUAGE MonoLocalBinds #-}
{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE RecursiveDo #-}
{-# LANGUAGE ScopedTypeVariables #-}

module Frontend.Role
  ( withRole
  ) where

import Control.Monad.Fix (MonadFix)
import Data.Foldable (find)
import Data.Functor (void)
import Data.Map qualified as Map
import Data.Text (Text)
import Data.Text qualified as T
import Data.UUID.Types (UUID)
import Data.UUID.Types qualified as UUID
import Language.Javascript.JSaddle (MonadJSM, liftJSM)
import Reflex.Dom.Core hiding (button)

import Api.Request qualified as Req
import Api.Types (ClientRole (..))
import Core.Primitives (ActorId (..))
import Core.State (ActorState (..))
import Frontend.Game.Class (MonadGame, askActors, requestGame)
import Frontend.LocalStorage
  ( getUrlQueryParam
  , sessionStorageGet
  , sessionStorageRemove
  , sessionStorageSet
  )
import Frontend.Style.Common (Style, classNames, componentS, divS, elS, textGoldBright)
import Frontend.Style.DSL qualified as S

-- | Parses a serialized 'ClientRole' stored in @sessionStorage@.
parseRole :: Text -> Maybe ClientRole
parseRole roleStr
  | T.toLower roleStr == "gm" = Just RoleGM
  | Just uuidText <- T.stripPrefix "player:" roleStr
  , Just rId <- UUID.fromText uuidText =
      Just (RolePlayer (ActorId rId))
  | Just rId <- UUID.fromText roleStr =
      Just (RolePlayer (ActorId rId))
  | otherwise = Nothing

-- | Serializes a 'ClientRole' for @sessionStorage@ persistence.
serializeRole :: ClientRole -> Text
serializeRole = \case
  RoleGM -> "GM"
  RolePlayer (ActorId uuid) -> "player:" <> UUID.toText uuid

-- | Ensures a 'ClientRole' is claimed for this tab before rendering the inner widget.
-- Resolves initial role from @?as=@ URL param or @sessionStorage@, shows the role picker
-- overlay when unassigned, syncs role changes to the server, persists to @sessionStorage@,
-- and returns to the picker when the inner widget fires its switch-role event.
withRole
  :: (MonadWidget t m, MonadGame t m)
  => Event t ()
  -> Dynamic t (Map.Map UUID ClientRole)
  -> (ClientRole -> m (Event t ()))
  -> m ()
withRole wsOpenEvt activeClientsDyn renderForRole = do
  rec roleDyn <- manageRole wsOpenEvt uiRoleEvt
      roleEvtEvt <- dyn (renderRoleView <$> roleDyn)
      uiRoleEvt <- switchHold never roleEvtEvt
  pure ()
  where
    renderRoleView Nothing = do
      actorsMapDyn <- askActors
      fmap Just <$> setupOverlayWidget actorsMapDyn activeClientsDyn
    renderRoleView (Just role) =
      fmap (const Nothing) <$> renderForRole role

-- | Manages the tab's claimed 'ClientRole' lifecycle: resolves initial role from @?as=@ URL param
-- or @sessionStorage@ (with name-based auto-claim once actors load), applies UI role transitions,
-- syncs role changes to the server, and persists changes to @sessionStorage@.
manageRole
  :: (MonadWidget t m, MonadGame t m)
  => Event t ()
  -> Event t (Maybe ClientRole)
  -> m (Dynamic t (Maybe ClientRole))
manageRole wsOpenEvt uiRoleEvt = do
  (initRole, autoClaimEvt) <- initialRoleSource
  roleDyn <- holdDyn initRole (leftmost [Just <$> autoClaimEvt, uiRoleEvt])
  syncRoleToServer wsOpenEvt roleDyn
  persistRole roleDyn
  pure roleDyn

initialRoleSource
  :: (MonadJSM m, Reflex t, MonadHold t m, MonadGame t m)
  => m (Maybe ClientRole, Event t ClientRole)
initialRoleSource = do
  mAs <- liftJSM $ getUrlQueryParam "as"
  mStored <- liftJSM $ sessionStorageGet "cardpg_role"
  case mAs of
    Just asVal
      | T.toLower (T.strip asVal) == "gm" -> pure (Just RoleGM, never)
      | Just uuid <- UUID.fromText (T.strip asVal) ->
          pure (Just (RolePlayer (ActorId uuid)), never)
      | otherwise -> do
          actorsMapDyn <- askActors
          autoClaimEvt <- autoClaimByName (T.strip asVal) actorsMapDyn
          pure (Nothing, autoClaimEvt)
    Nothing ->
      pure (mStored >>= parseRole, never)

-- | Persists role changes to @sessionStorage@ (or clears the key when unassigned).
persistRole :: (MonadWidget t m) => Dynamic t (Maybe ClientRole) -> m ()
persistRole roleDyn =
  performEvent_ $ ffor (updated roleDyn) $ \mRole -> liftJSM $
    case mRole of
      Nothing -> sessionStorageRemove "cardpg_role"
      Just role -> sessionStorageSet "cardpg_role" (serializeRole role)

-- | Auto-claim the actor matching @targetName@ once actors load.
autoClaimByName
  :: (Reflex t, MonadHold t m)
  => Text
  -> Dynamic t (Map.Map ActorId ActorState)
  -> m (Event t ClientRole)
autoClaimByName targetName actorsMapDyn = do
  firstActorsEvt <- headE (ffilter (not . Map.null) (updated actorsMapDyn))
  let needle = T.toLower targetName
  pure $
    fmapMaybe
      ( \actors ->
          RolePlayer . fst <$> find (\(_, a) -> T.toLower a.name == needle) (Map.toList actors)
      )
      firstActorsEvt

-- | Sync role to server on WebSocket connect (if already assigned) and on every role change
-- (including 'Nothing' when switching roles so the server releases the previous claim).
syncRoleToServer :: (Reflex t, MonadGame t m) => Event t () -> Dynamic t (Maybe ClientRole) -> m ()
syncRoleToServer openEvt roleDyn = do
  let openSyncEvt = Just <$> fmapMaybe id (current roleDyn <@ openEvt)
      syncRoleEvt = leftmost [openSyncEvt, updated roleDyn]
  void $ requestGame (Req.SetRole <$> syncRoleEvt)

setupOverlayWidget
  :: forall t m
   . (DomBuilder t m, PostBuild t m, MonadHold t m, MonadFix m)
  => Dynamic t (Map.Map ActorId ActorState)
  -> Dynamic t (Map.Map UUID ClientRole)
  -> m (Event t ClientRole)
setupOverlayWidget actorsMapDyn activeClientsDyn =
  componentS "setup-overlay" overlayStyle $
    divS panelStyle $ do
      elS "h1" titleStyle $
        text "CardPG - Enter Scenario"

      divS (S.flexCol <> S.gap S.S2) $ do
        elS "label" sectionLabelStyle $
          text "Choose Your Role"

        gmClick <-
          roleCard
            (constDyn "Game Master")
            (constDyn "Control monsters, advance rounds, and edit scenario.")
            (constDyn "?as=gm")

        elS "div" subsectionLabelStyle $
          text "Characters"

        let pcsDyn = fmap (Map.filter (\as -> as.actorType == "PC")) actorsMapDyn
        pcClicks <- listWithKey pcsDyn $ \aid actorDyn -> do
          let isActiveDyn = elem (RolePlayer aid) . Map.elems <$> activeClientsDyn
              subtitleDyn = ffor isActiveDyn $ \case
                True -> "Active in another tab · Click to play"
                False -> "Click to play"
          nameDyn <- holdUniqDyn $ fmap (.name) actorDyn
          let tabHrefDyn = ("?as=" <>) <$> nameDyn
          click <- roleCard nameDyn subtitleDyn tabHrefDyn
          return (RolePlayer aid <$ click)

        let pcClickEvt = switchDyn (leftmost . Map.elems <$> pcClicks)
        return $ leftmost [RoleGM <$ gmClick, pcClickEvt]
  where
    overlayStyle :: Style
    overlayStyle =
      S.flexCol
        <> S.itemsCenter
        <> S.justifyCenter
        <> S.hScreen
        <> S.wFull
        <> S.bgObsidian

    panelStyle :: Style
    panelStyle =
      S.cls "obsidian-panel"
        <> S.p S.S8
        <> S.roundedS (S.Px 8)
        <> S.border1
        <> S.borderGoldMuted
        <> S.w (S.Px 450)
        <> S.flexCol
        <> S.gap S.S6
        <> S.backdropBlurMd

    titleStyle :: Style
    titleStyle =
      S.text2Xl
        <> S.fontBold
        <> S.textCenter
        <> S.cls "fantasy-font"
        <> textGoldBright

    sectionLabelStyle :: Style
    sectionLabelStyle =
      S.textXs
        <> S.fontBold
        <> S.text S.Gray 4
        <> S.uppercase
        <> S.trackingWider

    subsectionLabelStyle :: Style
    subsectionLabelStyle =
      S.textXs
        <> S.text S.Gray 5
        <> S.mt S.S2
        <> S.cls "fantasy-font"

roleCard
  :: (DomBuilder t m, PostBuild t m)
  => Dynamic t Text
  -> Dynamic t Text
  -> Dynamic t Text
  -> m (Event t ())
roleCard titleDyn descDyn tabHrefDyn =
  divS rowStyle $ do
    (cardEl, _) <- elAttr' "div" ("class" =: classNames cardStyle) $ do
      elS "div" (S.fontBold <> S.textSm <> S.textWhite) $ dynText titleDyn
      elS "div" (S.fontSize 10 <> S.text S.Gray 5) $ dynText descDyn

    elDynAttr
      "a"
      ( ffor tabHrefDyn $ \href ->
          "href" =: href
            <> "target" =: "_blank"
            <> "rel" =: "noopener"
            <> "title" =: "Open in new tab"
            <> "class" =: classNames newTabStyle
      )
      $ text "↗"

    pure (domEvent Click cardEl)
  where
    stoneButtonSurface :: Style
    stoneButtonSurface =
      S.rounded
        <> S.border1
        <> S.bgStoneDark
        <> S.borderStoneLight
        <> S.hover (S.bgStoneLight <> S.borderGoldBright)

    rowStyle :: Style
    rowStyle = S.flexRow <> S.itemsStretch <> S.gap S.S2 <> S.wFull

    cardStyle :: Style
    cardStyle =
      stoneButtonSurface
        <> S.flex1
        <> S.p S.S3
        <> S.flexCol
        <> S.gap S.S1
        <> S.cursorPointer

    newTabStyle :: Style
    newTabStyle =
      stoneButtonSurface
        <> S.px S.S3
        <> S.hover textGoldBright
        <> S.text S.Gray 4
        <> S.textXs
        <> S.flex
        <> S.itemsCenter
        <> S.justifyCenter
        <> S.css "no-underline" "text-decoration" "none"
