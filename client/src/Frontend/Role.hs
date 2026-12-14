{-# LANGUAGE LambdaCase #-}
{-# LANGUAGE MonoLocalBinds #-}
{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

module Frontend.Role
  ( InitialSession (..)
  , parseRole
  , serializeRole
  , initialSessionData
  , persistRole
  , autoClaimByName
  , syncRoleToServer
  , setupOverlayWidget
  ) where

import Data.Foldable (find)
import Data.Functor (void)
import Data.Map qualified as Map
import Data.Text (Text)
import Data.Text qualified as T
import Data.UUID.Types (UUID)
import Data.UUID.Types qualified as UUID
import Language.Javascript.JSaddle (liftJSM)
import Reflex.Dom.Core hiding (button)

import Api.Request qualified as Req
import Api.Types (ClientRole (..))
import Core.Primitives (ActorId (..))
import Core.State (ActorState (..))
import Frontend.Game.Class (GameWidget, GameWidgetIO, requestGame)
import Frontend.LocalStorage
  ( getUrlQueryParam
  , sessionStorageGet
  , sessionStorageRemove
  , sessionStorageSet
  )
import Frontend.Style.Common (classNames, componentS, divS, elS, textGoldBright)
import Frontend.Style.DSL qualified as S

-- | Parses a serialized 'ClientRole' stored in @sessionStorage@.
parseRole :: Text -> ClientRole
parseRole roleStr
  | T.toLower roleStr == "gm" = RoleGM
  | Just uuidText <- T.stripPrefix "player:" roleStr
  , Just rId <- UUID.fromText uuidText =
      RolePlayer (ActorId rId)
  | Just rId <- UUID.fromText roleStr =
      RolePlayer (ActorId rId)
  | otherwise = RoleUnassigned

-- | Serializes a 'ClientRole' for @sessionStorage@ persistence.
serializeRole :: ClientRole -> Maybe Text
serializeRole = \case
  RoleUnassigned -> Nothing
  RoleGM -> Just "GM"
  RolePlayer (ActorId uuid) -> Just ("player:" <> UUID.toText uuid)

-- | Initial tab session resolved on startup from @?as=@ URL param or @sessionStorage@.
data InitialSession = InitialSession
  { initialRole :: ClientRole
  , pendingAsName :: Maybe Text
  }

initialSessionData :: (Applicative m, Prerender t m) => m (Dynamic t (Maybe InitialSession))
initialSessionData = prerender (pure Nothing) $ liftJSM $ do
  mAs <- getUrlQueryParam "as"
  mStored <- sessionStorageGet "cardpg_role"
  let sess = case mAs of
        Just asVal
          | T.toLower (T.strip asVal) == "gm" -> InitialSession RoleGM Nothing
          | Just uuid <- UUID.fromText (T.strip asVal) -> InitialSession (RolePlayer (ActorId uuid)) Nothing
          | otherwise -> InitialSession RoleUnassigned (Just (T.strip asVal))
        Nothing ->
          InitialSession (maybe RoleUnassigned parseRole mStored) Nothing
  pure (Just sess)

-- | Persists role changes to @sessionStorage@ (or clears the key when unassigned).
persistRole :: (MonadWidget t m) => Dynamic t ClientRole -> m ()
persistRole roleDyn =
  performEvent_ $ ffor (updated roleDyn) $ \role -> liftJSM $
    case serializeRole role of
      Nothing -> sessionStorageRemove "cardpg_role"
      Just roleStr -> sessionStorageSet "cardpg_role" roleStr

-- | If @?as=<actorName>@ was provided in the URL, auto-claim the matching actor once actors load.
autoClaimByName
  :: (Reflex t, MonadHold t m)
  => Maybe Text
  -> Dynamic t (Map.Map ActorId ActorState)
  -> m (Event t ClientRole)
autoClaimByName mPendingAsName actorsMapDyn = do
  firstActorsEvt <- headE (ffilter (not . Map.null) (updated actorsMapDyn))
  pure $ case mPendingAsName of
    Nothing -> never
    Just targetName ->
      let needle = T.toLower targetName
       in fmapMaybe
            ( \actors ->
                RolePlayer . fst <$> find (\(_, a) -> T.toLower a.name == needle) (Map.toList actors)
            )
            firstActorsEvt

-- | Sync role to server on WebSocket connect (if already assigned) and on every role change
-- (including 'RoleUnassigned' when switching roles so the server releases the previous claim).
syncRoleToServer :: (GameWidgetIO t m) => Event t () -> Dynamic t ClientRole -> m ()
syncRoleToServer openEvt roleDyn = do
  let openSyncEvt = ffilter (/= RoleUnassigned) (current roleDyn <@ openEvt)
      syncRoleEvt = leftmost [openSyncEvt, updated roleDyn]
  void $ requestGame (Req.SetRole <$> syncRoleEvt)

setupOverlayWidget
  :: forall t m
   . (GameWidget t m)
  => Dynamic t (Map.Map ActorId ActorState)
  -> Dynamic t (Map.Map UUID ClientRole)
  -> m (Event t ClientRole)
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
          elS
            "label"
            (S.textXs <> S.fontBold <> S.text S.Gray 4 <> S.uppercase <> S.trackingWider)
            $ text "Choose Your Role"

          gmClick <-
            roleCard
              (constDyn "Game Master")
              (constDyn "Control monsters, advance rounds, and edit scenario.")
              (constDyn "?as=gm")

          elS "div" (S.textXs <> S.text S.Gray 5 <> S.mt S.S2 <> S.cls "fantasy-font") $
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

roleCard
  :: (DomBuilder t m, PostBuild t m)
  => Dynamic t Text
  -> Dynamic t Text
  -> Dynamic t Text
  -> m (Event t ())
roleCard titleDyn descDyn tabHrefDyn = do
  let rowStyle = S.flexRow <> S.itemsStretch <> S.gap S.S2 <> S.wFull
      cardStyle =
        S.flex1
          <> S.p S.S3
          <> S.rounded
          <> S.border1
          <> S.flexCol
          <> S.gap S.S1
          <> S.css "bg-slate-900" "background-color" "#0f172a"
          <> S.border S.Gray 10
          <> S.hover (S.css "bg-slate-800" "background-color" "#1e293b" <> S.border S.Yellow 5)
          <> S.cursorPointer
      newTabStyle =
        S.px S.S3
          <> S.rounded
          <> S.border1
          <> S.border S.Gray 10
          <> S.css "bg-slate-900" "background-color" "#0f172a"
          <> S.hover (S.css "bg-slate-800" "background-color" "#1e293b" <> S.border S.Yellow 5 <> textGoldBright)
          <> S.text S.Gray 4
          <> S.textXs
          <> S.flex
          <> S.itemsCenter
          <> S.justifyCenter
          <> S.css "no-underline" "text-decoration" "none"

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
