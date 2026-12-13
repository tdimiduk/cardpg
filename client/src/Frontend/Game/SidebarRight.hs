{-# LANGUAGE OverloadedRecordDot #-}

module Frontend.Game.SidebarRight where

import Data.List (find, nubBy)
import Data.Map qualified as Map
import Data.Maybe (listToMaybe)
import Data.Text qualified as T
import Reflex.Dom.Core

import Api.Request (ApiRequest (..))
import Api.Types
  ( ClientRole (..)
  , LogEntry (..)
  , LogPayload (..)
  , LogSender (..)
  )
import Core.Card (ConsequenceCard (..), CoreCard (..), Identified (..), severityLabel)
import Core.NonEmptyText (getRawText)
import Core.Primitives (ActorId)
import Core.State
import Core.Stats (Stats (..))
import Core.Util (tshow)
import Frontend.Game.Class
import Frontend.Game.Defense (DefenseTarget (..))
import Frontend.Game.PhaseDisplay (phaseDisplayWidget)
import Frontend.Render.Common (IconMode (..), renderResourceType)
import Frontend.Style.Common (Style, classNames, divS, elS, testId)
import Frontend.Style.DSL qualified as S
import Frontend.Style.Layout
import Frontend.Util (dynE)

-- | Sidebar container (Right)
sidebarRightContainer :: Style
sidebarRightContainer =
  S.shrink0
    <> S.flexCol
    <> S.w (S.Rem 20)
    <> S.cls "obsidian-panel"
    <> S.borderL
    <> S.border S.Gray 10
    <> S.hFull
    <> S.z 20

-- | Sidebar header section
sidebarHeader :: Style
sidebarHeader =
  S.p S.S4
    <> S.css "bg-stone-dark" "background-color" "var(--color-stone-dark)"
    <> S.borderB
    <> S.border S.Gray 10
    <> S.shrink0

-- | Log Area
logArea :: Style
logArea =
  S.flex1
    <> S.overflowYAuto
    <> S.p S.S4
    <> S.spaceY2
    <> S.css "custom-scrollbar" "scrollbar-width" "thin"

-- | Chat Input Area
chatArea :: Style
chatArea =
  S.p S.S3
    <> S.css "bg-stone-dark" "background-color" "var(--color-stone-dark)"
    <> S.borderT
    <> S.border S.Gray 10
    <> S.shrink0
    <> S.flex
    <> S.gap S.S2

-- | Main sidebar widget. Now returns an Event t DefenseTarget for when
-- the user clicks a challenge log entry to open the defense panel.
sidebarRightWidget
  :: (GameWidget t m)
  => Dynamic t (Maybe ActorId)
  -> Dynamic t (Maybe (T.Text, ClientRole))
  -> m (Event t DefenseTarget)
sidebarRightWidget selectedActorId identityDyn = do
  logsDyn <- askLogs
  divS sidebarRightContainer $ do
    -- Phase Display
    phaseDisplayWidget identityDyn

    -- Header
    divS sidebarHeader $ do
      row $ do
        elS "h2" (S.textXs <> S.fontBold <> S.text S.Gray 5 <> S.uppercase <> S.trackingWider) $
          text "Game Log"
        spacer
        -- Count
        elS
          "div"
          ( S.fontSize 10
              <> S.text S.Gray 6
              <> S.fontMono
          )
          $ dynText
          $ fmap (T.pack . show . length) logsDyn

    -- Logs — filter out LogDefense entries (shown inline under their challenge)
    let logAreaCls = classNames logArea
        -- Group logs: challenge entries absorb their defense logs;
        -- filter defense logs from the main list.
        groupedLogsDyn = fmap filterDefenseLogs logsDyn

    let defenseLogsMapDyn = fmap buildDefenseLogsMap logsDyn

    openDefenseEvt <- elAttr "div" ("class" =: logAreaCls <> testId "game-log") $ do
      -- Render each log entry, collecting any "open defense" events.
      openEvtsDyn <- simpleList groupedLogsDyn $ \logEntryDyn ->
        renderLogEntry defenseLogsMapDyn logEntryDyn
      return $ switchDyn (fmap leftmost openEvtsDyn)

    divS chatArea $ chatInputRequesting selectedActorId
    return openDefenseEvt

-- | Filter LogDefense entries from the main log list.
-- They are rendered inline inside their parent LogChallenge entries.
filterDefenseLogs :: [LogEntry] -> [LogEntry]
filterDefenseLogs = filter (not . isDefenseLog)
  where
    isDefenseLog entry = case entry.payload of
      LogDefense{} -> True
      _ -> False

-- | Build a lookup map of challenge ID to the latest LogDefense entry.
buildDefenseLogsMap :: [LogEntry] -> Map.Map T.Text LogEntry
buildDefenseLogsMap logs =
  let foldFn acc entry = case entry.payload of
        LogDefense{defenseChallengeId = challengeId} ->
          let key = tshow challengeId
           in Map.insert key entry acc
        _ -> acc
   in foldl foldFn Map.empty logs

-- | Render a single log entry. Challenge entries are clickable and return
-- an Event t DefenseTarget for opening the defense panel.
renderLogEntry
  :: (GameWidget t m)
  => Dynamic t (Map.Map T.Text LogEntry)
  -- ^ Defense logs lookup map
  -> Dynamic t LogEntry
  -> m (Event t DefenseTarget)
renderLogEntry defenseLogsMapDyn logDyn = do
  actorsDyn <- askActors
  dynE $ ffor logDyn $ \logEntry -> case logEntry.payload of
    LogChallenge challenge plannedAction -> do
      let attackerName = senderName logEntry.sender
          attackerId = senderActorId logEntry.sender
          attackStack = plannedActionCards plannedAction
          defenseTarget =
            DefenseTarget
              { challenge = challenge
              , attackStack = attackStack
              , attackerName = attackerName
              }
          challengeIdText = tshow challenge.id
          defenseLogDyn = fmap (Map.lookup challengeIdText) defenseLogsMapDyn

      challengeLogItem actorsDyn attackerId defenseTarget defenseLogDyn
    LogDefense{} ->
      return never
    LogInfo c -> do
      divS
        ( S.textXs
            <> S.text S.Gray 5
            <> S.italic
            <> S.p S.S2
            <> S.borderB
            <> S.border S.Gray 10
        )
        $ text c
      return never
    LogChat c -> do
      let chatStyle =
            S.bgAlpha S.Gray 10 50
              <> S.rounded
              <> S.p S.S2
              <> S.css "animate-fade-in" "animation" "fadeIn 0.2s"
              <> S.flex
              <> S.gap S.S2
          chatCls = classNames chatStyle
      elAttr
        "div"
        ( "class" =: chatCls
            <> testId "log-entry-chat"
        )
        $ do
          elS
            "div"
            ( S.w S.S6
                <> S.h S.S6
                <> S.roundedFull
                <> S.bg S.Gray 9
                <> S.flex
                <> S.itemsCenter
                <> S.justifyCenter
                <> S.shrink0
            )
            $ text "Bot"
          divS S.flex1 $ do
            elS
              "div"
              ( S.fontSize 10
                  <> S.fontBold
                  <> S.text S.Gray 5
                  <> S.mb S.S0
              )
              $ text (renderSender logEntry.sender)
            let msgCls = classNames (S.textSm <> S.text S.Gray 2)
            elAttr "div" ("class" =: msgCls <> testId "log-entry-message") $
              text c
      return never
    LogError c -> do
      divS
        ( S.textXs
            <> S.textWhite
            <> S.bgAlpha S.Red 11 50
            <> S.fontBold
            <> S.p S.S2
            <> S.borderB
            <> S.border S.Red 10
        )
        $ text c
      return never
    LogConsequence _ _ consequence -> do
      divS
        ( S.textXs
            <> S.text S.Gray 5
            <> S.italic
            <> S.p S.S2
            <> S.borderB
            <> S.border S.Gray 10
        )
        $ text
          (renderSender logEntry.sender <> " gained consequence: " <> getRawText consequence.content.name)
      return never
    LogCardDrawn _ card -> do
      divS
        ( S.textXs
            <> S.text S.Gray 5
            <> S.italic
            <> S.p S.S2
            <> S.borderB
            <> S.border S.Gray 10
        )
        $ text (renderSender logEntry.sender <> " drew " <> getRawText card.content.name)
      return never

-- | Render a clickable challenge log entry.
-- Shows the attack details and any associated defense summary inline.
-- Returns Event that fires with DefenseTarget when clicked.
challengeLogItem
  :: (DomBuilder t m, PostBuild t m)
  => Dynamic t (Map.Map ActorId ActorState)
  -> Maybe ActorId
  -> DefenseTarget
  -> Dynamic t (Maybe LogEntry)
  -> m (Event t DefenseTarget)
challengeLogItem actorsDyn mAttackerId defenseTarget mDefenseLogDyn = do
  let challenge = defenseTarget.challenge
      isDivertedDyn = ffor actorsDyn $ \actors ->
        case mAttackerId >>= (`Map.lookup` actors) of
          Just a -> a.coreState.revealed == Just REDiverted
          Nothing -> False

  -- Challenge container — clickable (unless diverted), styled as a red-accented dark stone slab
  let challengeStyle =
        S.bgAlpha S.Red 12 30
          <> S.border1
          <> S.borderAlpha S.Red 9 50
          <> S.rounded
          <> S.p S.S3
          <> S.mb S.S2
          <> S.css "animate-fade-in" "animation" "fadeIn 0.2s"
          <> S.cursorPointer
          <> S.hover (S.bgAlpha S.Red 12 50)
          <> S.css "transition-colors" "transition-property" "background-color"
          <> S.relative

  (container, _) <- elAttr' "div" ("class" =: classNames challengeStyle <> testId "challenge-log-item") $ do
    -- Header
    divS (S.flex <> S.justifyBetween <> S.itemsCenter <> S.mb S.S1) $ do
      divS (S.textXs <> S.fontBold <> S.text S.Red 3 <> S.flex <> S.itemsCenter <> S.gap S.S1) $ do
        divS
          ( S.w S.S3
              <> S.h S.S3
              <> S.bg S.Red 6
              <> S.roundedFull
          )
          blank
        text "Challenge Action"
      dyn_ $ ffor isDivertedDyn $ \isDiv ->
        if isDiv
          then
            elS
              "span"
              ( S.textXs
                  <> S.px S.S1
                  <> S.py S.S0_5
                  <> S.rounded
                  <> S.bg S.Purple 10
                  <> S.text S.Purple 3
                  <> S.fontBold
              )
              $ text "Diverted (Canceled)"
          else blank

    -- Power + color
    divS
      ( S.flex
          <> S.itemsCenter
          <> S.gap S.S2
          <> S.textSm
          <> S.bgAlpha S.Black 12 40
          <> S.rounded
          <> S.p S.S1
          <> S.mb S.S1
      )
      $ do
        elS "span" (S.fontBold <> S.text S.Red 5) $
          text ("Power: " <> tshow challenge.challengeStrength)
        renderResourceType IconInline challenge.challengeColor Nothing

    -- Attacker & revealed Target
    divS (S.textXs <> S.text S.Gray 4 <> S.mb S.S1) $ do
      text ("By: " <> defenseTarget.attackerName)
      case challenge.target of
        Nothing -> blank
        Just tgtId -> do
          text " → "
          elS "span" (S.text S.Red 3 <> S.fontBold) $
            dynText $
              ffor actorsDyn $ \actors ->
                maybe "Unknown" (.name) (Map.lookup tgtId actors)

    -- Inline defense summary (if there is one)
    dyn_ $ ffor mDefenseLogDyn $ \case
      Nothing -> blank
      Just defLog -> renderInlineDefenseSummary defLog

    -- Hover hint
    divS
      ( S.textXs
          <> S.text S.Gray 6
          <> S.css "text-right" "text-align" "right"
          <> S.opacity50
          <> S.hover S.opacity75
      )
      $ text "Click to Defend"

  return $ gate (not <$> current isDivertedDyn) (defenseTarget <$ domEvent Click container)

-- | Inline defense summary shown inside a challenge log entry.
renderInlineDefenseSummary
  :: (DomBuilder t m, PostBuild t m)
  => LogEntry
  -> m ()
renderInlineDefenseSummary defLog = case defLog.payload of
  LogDefense{details = mDetails, cards = mCards, ended} -> do
    let defenseLineStyle =
          S.mt S.S2
            <> S.pt S.S2
            <> S.borderT
            <> S.borderAlpha S.Red 9 30

    divS defenseLineStyle $ do
      divS (S.flex <> S.justifyBetween <> S.itemsCenter <> S.mb S.S1) $ do
        divS (S.textXs <> S.fontBold <> S.text S.Blue 3 <> S.flex <> S.itemsCenter <> S.gap S.S1) $
          text (if ended then "Defense Result" else "Defending...")
        -- Color totals
        case mDetails of
          Just details ->
            divS
              ( S.flex
                  <> S.gap S.S2
                  <> S.fontMono
                  <> S.fontSize 10
              )
              $ do
                elS "span" (S.text S.Red 4) $ text ("R:" <> tshow details.values.red)
                elS "span" (S.text S.Yellow 4) $ text ("Y:" <> tshow details.values.yellow)
                elS "span" (S.text S.Blue 4) $ text ("B:" <> tshow details.values.blue)
          Nothing -> blank

      -- Defense card chips
      case mCards of
        Just cards
          | not (null cards) ->
              divS (S.flex <> S.flexWrap <> S.gap S.S1 <> S.mt S.S1) $
                mapM_
                  ( \(Identified _ cardContent) ->
                      elS
                        "span"
                        ( S.textXs
                            <> S.bgAlpha S.Blue 12 50
                            <> S.text S.Blue 2
                            <> S.px S.S1
                            <> S.py S.S0_5
                            <> S.rounded
                            <> S.borderAlpha S.Blue 9 30
                        )
                        $ text (getRawText cardContent.name)
                  )
                  cards
        _ -> blank

      -- Challenge resolution summary (when ended)
      case (ended, mDetails) of
        (True, Just details) ->
          divS
            ( S.flex
                <> S.flexWrap
                <> S.gap S.S2
                <> S.mt S.S2
                <> S.textXs
                <> S.bgAlpha S.Black 12 20
                <> S.p S.S1
                <> S.rounded
            )
            $ do
              divS (S.text S.Gray 3) $ do
                text "Strength: "
                elS "span" (S.textWhite <> S.fontBold) $ text (tshow details.totalStrength)
              divS (S.text S.Gray 3) $ do
                text "Flipped: "
                elS "span" (S.textWhite <> S.fontBold) $ text (tshow details.flippedCount)
              divS (S.text S.Gray 3) $ do
                text "Severity: "
                elS "span" (S.textWhite <> S.fontBold) $
                  text (tshow details.severity <> " (" <> severityLabel details.severity <> ")")
        _ -> blank
  _ -> blank

chatInputRequesting
  :: (GameWidget t m)
  => Dynamic t (Maybe ActorId) -> m ()
chatInputRequesting selectedActorId = do
  let classListCls = classNames classList
  rec input <-
        inputElement $
          def
            & initialAttributes
            .~ mconcat
              [ "placeholder" =: "Type a message..."
              , "class" =: classListCls
              , Map.mapKeys (AttributeName Nothing) (testId "chat-input")
              ]
            & inputElementConfig_setValue
            .~ ("" <$ success)

      let submit = keypress Enter input
      let send = current (value input) <@ submit

      -- Send Button
      let btnCls = classNames btnStyle
      (btn, _) <-
        elAttr'
          "button"
          ( "class" =: btnCls
              <> testId "chat-send"
          )
          $ text ">"

      let clickSend = current (value input) <@ domEvent Click btn

      let msgEvt = leftmost [send, clickSend]
      r <- requestGame $ attachWith SendChat (current selectedActorId) msgEvt
      let (err, success) = fanEither r
  widgetHold_ blank $ text . tshow <$> err
  pure ()
  where
    classList =
      S.flex1
        <> S.css "bg-stone-med" "background-color" "var(--color-stone-med)"
        <> S.border1
        <> S.border S.Gray 10
        <> S.rounded
        <> S.px S.S3
        <> S.p S.S2
        <> S.textXs
        <> S.textWhite
        <> S.css "focus:outline-none" "outline" "none"
        <> S.pseudo "focus" (S.border S.Yellow 5)

    btnStyle =
      S.bg S.Yellow 5
        <> S.hover (S.bg S.Yellow 4)
        <> S.textBlack
        <> S.p S.S2
        <> S.rounded
        <> S.fontBold
        <> S.cls "fantasy-font"

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

senderActorId :: LogSender -> Maybe ActorId
senderActorId (SenderActor aid _) = Just aid
senderActorId _ = Nothing

senderName :: LogSender -> T.Text
senderName = renderSender

renderSender :: LogSender -> T.Text
renderSender SenderSystem = "System"
renderSender SenderGame = "Game"
renderSender SenderGM = "GM"
renderSender SenderEnvironment = "Environment"
renderSender (SenderActor _ name) = name

-- | Reconstruct a DefenseTarget for a specific ActiveChallenge from logs history.
reconstructTargetForChallenge
  :: [LogEntry] -> Map.Map ActorId ActorState -> ActiveChallenge -> DefenseTarget
reconstructTargetForChallenge history actorsMap chal =
  let mLogEntry =
        find
          ( \le -> case le.payload of
              LogChallenge c _ -> c.id == chal.id
              _ -> False
          )
          history
   in case mLogEntry of
        Just (LogEntry{sender = sender, payload = LogChallenge challenge plannedAction}) ->
          let actorId = senderActorId sender
              attackerName = senderName sender
              attackStack = case actorId >>= \aid -> Map.lookup aid actorsMap of
                Just _ -> plannedActionCards plannedAction
                Nothing -> []
           in DefenseTarget
                { challenge = challenge
                , attackStack = attackStack
                , attackerName = attackerName
                }
        _ ->
          DefenseTarget
            { challenge = chal
            , attackStack = []
            , attackerName = "Unknown Attacker"
            }

-- | Reconstruct the first active defense target from the actor state and logs history.
reconstructDefenseTarget
  :: [LogEntry] -> Map.Map ActorId ActorState -> ActorState -> Maybe DefenseTarget
reconstructDefenseTarget history actorsMap actorState = do
  activeDef <- listToMaybe (Map.elems actorState.coreState.defending)
  pure (reconstructTargetForChallenge history actorsMap activeDef.activeChallenge)

-- | Helper to get the active defense target for a given actor ID, actors map, and logs history.
getActiveDefenseTarget
  :: Maybe ActorId -> Map.Map ActorId ActorState -> [LogEntry] -> Maybe DefenseTarget
getActiveDefenseTarget mActorId actorsMap history = do
  actorId <- mActorId
  actorState <- Map.lookup actorId actorsMap
  reconstructDefenseTarget history actorsMap actorState

-- | Collect all active (non-diverted) incoming threats targeting an actor plus any
-- challenges already in the actor's defending map (deduplicated by ChallengeId).
getIncomingDefenseTargets
  :: Maybe ActorId -> Map.Map ActorId ActorState -> [LogEntry] -> [DefenseTarget]
getIncomingDefenseTargets Nothing _ _ = []
getIncomingDefenseTargets (Just actorId) actorsMap history =
  let fromRevealed =
        [ reconstructTargetForChallenge history actorsMap chal
        | (otherId, otherAct) <- Map.toList actorsMap
        , otherId /= actorId
        , Just (REChallenge chal) <- [otherAct.coreState.revealed]
        , chal.target == Just actorId
        ]
      fromDefending = case Map.lookup actorId actorsMap of
        Just actorState ->
          [ reconstructTargetForChallenge history actorsMap res.activeChallenge
          | res <- Map.elems actorState.coreState.defending
          ]
        Nothing -> []
   in nubBy (\a b -> a.challenge.id == b.challenge.id) (fromRevealed ++ fromDefending)
