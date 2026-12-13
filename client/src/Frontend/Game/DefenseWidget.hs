{-# LANGUAGE LambdaCase #-}
{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}

-- | The interactive challenge resolution panel.
--
-- Rendered as a floating overlay (bottom-right, anchored above the right
-- sidebar). Styled as a Dark Fantasy Obsidian Altar per the design language.
module Frontend.Game.DefenseWidget
  ( defenseWidget
  ) where

import Control.Monad (forM_)
import Data.List (find)
import Data.Map.Strict qualified as Map
import Data.Maybe (fromMaybe, isJust, isNothing, mapMaybe)
import Data.Text (Text)
import Reflex.Dom.Core hiding (button, mapMaybe)

import Api.Types (PlayMode (..))
import Core.Card
  ( CardInstance
  , CoreCard (..)
  , Identified (..)
  , formatSeverityTable
  , severityLabel
  )
import Core.Logic.Combat (applicableChallengeRule)
import Core.NonEmptyText (getRawText)
import Core.State
  ( ActiveChallenge (..)
  , ActiveChallengeResolution (..)
  , ActorState (..)
  , CardStack (..)
  , ChallengeDomain (..)
  , ChallengeResolutionDetails (..)
  , ChallengeSource (..)
  , CoreCardState (..)
  )
import Core.Stats (getStat)
import Core.Time (canonicalDurationText, fromMinutes, toMinutes)
import Core.Util (tshow)

import Frontend.Card (CardDisplayMode (..), CardSettings (..), renderCoreCardWith)
import Frontend.Game.Class
import Frontend.Game.Defense (DefenseAction (..), DefenseTarget (..), challengeResolutionPreview)
import Frontend.Game.DefenseStaging
  ( DefenseStagingPreview (..)
  , DefenseStagingState (..)
  , availableDefenseCards
  , defenseStagingPreview
  , isDefenseStagingActive
  )
import Frontend.Icons (iconClose, iconDefense)
import Frontend.Render.Common (IconMode (..), renderResourceType)
import Frontend.Style.Common
  ( Style
  , bgCrimsonDim
  , classNames
  , divS
  , elS
  , testId
  , textCrimsonLight
  , textEmerald
  , textGoldBright
  )
import Frontend.Style.DSL qualified as S
import Frontend.UI.Button

-- ---------------------------------------------------------------------------
-- Challenge Classification
-- ---------------------------------------------------------------------------

data ChallengeKind
  = KindAttack
  | KindObstacle
  | KindTravel
  | KindHazard
  deriving stock (Eq, Show)

classifyChallenge :: ActiveChallenge -> ChallengeKind
classifyChallenge ch = case ch.challengeDomain of
  CombatTrauma -> KindAttack
  EnvironmentalHazard _ -> KindHazard
  PhysicalLabor tags
    | any (\t -> t `elem` ["Travel", "Pace", "March", "Paces"]) tags -> KindTravel
    | otherwise -> KindObstacle

challengeKindDetails :: ChallengeKind -> (Text, Style, Style)
challengeKindDetails = \case
  KindAttack -> ("Incoming Attack", S.bg S.Red 6, textCrimsonLight)
  KindObstacle -> ("Obstacle Challenge", S.bg S.Yellow 6, textGoldBright)
  KindTravel -> ("Travel Pace", S.bg S.Green 6, textEmerald)
  KindHazard -> ("Environmental Hazard", S.bg S.Purple 6, S.text S.Purple 4)

-- ---------------------------------------------------------------------------
-- Styles
-- ---------------------------------------------------------------------------

-- | Outer floating container — positioned bottom-right, above the hand area,
-- stacked on top of the map and hand widgets.
floatingContainer :: Style
floatingContainer =
  S.fixed
    <> S.bottom (S.Rem 5)
    <> S.right (S.Rem 21) -- Right of the right sidebar (~20rem wide)
    <> S.z 50
    <> S.w (S.Rem 26)
    <> S.flexCol
    <> S.gap S.S2
    <> S.pointerEventsNone

-- | Main widget panel — the dark obsidian altar.
widgetPanel :: Style
widgetPanel =
  S.cls "obsidian-panel"
    <> S.flexCol
    <> S.overflowHidden
    <> S.border1
    <> S.border S.Gray 9
    <> S.roundedXl
    <> S.shadow2Xl
    <> S.backdropBlurMd
    <> S.pointerEventsAuto

-- | Header bar of the defense widget.
headerBar :: Style
headerBar =
  S.css "bg-stone-dark" "background-color" "var(--color-stone-dark)"
    <> S.pl (S.Rem 1.5)
    <> S.pr (S.Rem 1.5)
    <> S.pt (S.Rem 1.0)
    <> S.pb (S.Rem 0.5)
    <> S.flex
    <> S.itemsCenter
    <> S.justifyBetween
    <> S.borderB
    <> S.border S.Gray 10
    <> S.shrink0

-- | Challenge context banner.
challengeBanner :: Style
challengeBanner =
  S.css "bg-obsidian-textbox" "background-color" "rgba(18, 16, 15, 0.85)"
    <> S.p S.S3
    <> S.borderB
    <> S.border S.Gray 10
    <> S.relative

-- | Left-accent line base on the challenge banner.
attackAccentBase :: Style
attackAccentBase =
  S.absolute
    <> S.left0
    <> S.top S.S0
    <> S.bottom0
    <> S.w S.S1

-- | Defense stats panel.
statsPanel :: Style
statsPanel =
  S.p S.S3
    <> S.css "bg-stone-dark" "background-color" "var(--color-stone-dark)"
    <> S.borderB
    <> S.border S.Gray 10
    <> S.flexCol
    <> S.gap S.S2

-- | Inner stats breakdown box.
statsBreakdown :: Style
statsBreakdown =
  S.css "bg-obsidian-textbox" "background-color" "rgba(18, 16, 15, 0.85)"
    <> S.p S.S2
    <> S.rounded
    <> S.border1
    <> S.border S.Gray 10
    <> S.flexCol
    <> S.gap S.S1

-- | "From Hand" staging section inside the defense widget.
fromHandPanel :: Style
fromHandPanel =
  S.p S.S3
    <> S.css "bg-obsidian-textbox" "background-color" "rgba(18, 16, 15, 0.85)"
    <> S.borderB
    <> S.border S.Gray 10
    <> S.flexCol
    <> S.gap S.S2
    <> S.overflowYAuto
    <> S.css "max-h-40" "max-height" "10rem"

-- | Committed & flipped cards area.
cardsArea :: Style
cardsArea =
  S.p S.S3
    <> S.css "bg-stone-med" "background-color" "var(--color-stone-light)"
    <> S.borderB
    <> S.border S.Gray 10
    <> S.overflowYAuto
    <> S.css "max-h-32" "max-height" "8rem"

-- | Action bar at the bottom.
actionBar :: Style
actionBar =
  S.css "bg-stone-dark" "background-color" "var(--color-stone-dark)"
    <> S.p S.S3
    <> S.flexCol
    <> S.gap S.S2
    <> S.borderT
    <> S.border S.Gray 10

-- | Stat label style.
statLabel :: Style
statLabel =
  S.textXs
    <> S.uppercase
    <> S.text S.Gray 5
    <> S.css "tracking" "letter-spacing" "0.05em"

-- | Consequence severity override mini-button.
severityMiniBtn :: Style
severityMiniBtn =
  S.css "bg-stone-dark" "background-color" "var(--color-stone-dark)"
    <> S.hover (S.bg S.Red 9)
    <> S.textWhite
    <> S.fontSize 8
    <> S.flex
    <> S.itemsCenter
    <> S.justifyCenter
    <> S.border1
    <> S.border S.Gray 9
    <> S.cursorPointer
    <> S.w S.S5
    <> S.h S.S4

-- ---------------------------------------------------------------------------
-- Widget
-- ---------------------------------------------------------------------------

defenseWidget
  :: (GameWidget t m)
  => Dynamic t DefenseTarget
  -- ^ The challenge being defended against
  -> Dynamic t [DefenseTarget]
  -- ^ All active incoming/defending threats for this actor (for multi-threat allocation)
  -> Dynamic t ActorState
  -- ^ The defending actor's live state
  -> Dynamic t DefenseStagingState
  -- ^ Cards currently staged from hand/divertedPool for this defense
  -> m (Event t DefenseAction)
defenseWidget targetDyn threatsDyn actorDyn stagingDyn = do
  playModeDyn <- askPlayMode
  useVigilanceDyn <- askUseVigilance
  let detailsDyn =
        ffor2 targetDyn actorDyn $ \target actor ->
          challengeResolutionPreview (Just target.challenge) actor
      stagingPreviewDyn =
        ffor3 targetDyn actorDyn stagingDyn $ \target actor st ->
          defenseStagingPreview target.challenge actor st
      isMultiThreatCrisisDyn =
        ffor3 playModeDyn threatsDyn actorDyn $ \pm threats actor ->
          pm == ModeCrisis && (length threats > 1 || Map.size actor.coreState.defending > 1)
      needsAllocationLockDyn =
        ffor2 isMultiThreatCrisisDyn actorDyn $ \isMulti actor ->
          isMulti && not actor.coreState.defenseAllocationLocked

  divS floatingContainer $ do
    divS widgetPanel $ do
      -- 1. Header
      closeEvt <- widgetHeader

      -- 1b. Multi-Threat Switcher Tabs (shown when facing 2+ threats)
      switchThreatEvt <- multiThreatTabsSection targetDyn threatsDyn actorDyn

      -- 1c. Multi-Threat Allocation Lock Banner
      lockAllocEvt <- allocationLockBanner needsAllocationLockDyn

      -- 2. Challenge Banner
      divS challengeBanner $ do
        dyn_ $ ffor targetDyn $ \target -> do
          let (_, accentStyle, _) = challengeKindDetails (classifyChallenge target.challenge)
          divS (attackAccentBase <> accentStyle) blank
        challengeBannerContent targetDyn

      -- 3. Challenge Progress & Severity Breakdown
      divS statsPanel $
        defenseStatsContent targetDyn detailsDyn stagingPreviewDyn

      -- 4. "From Hand" Staging Area (active while allocation unlocked and 0 deck cards flipped)
      fromHandEvts <- fromHandSection targetDyn actorDyn stagingDyn stagingPreviewDyn

      -- 5. Committed & Flipped Cards Strip
      resolutionCardsStrip targetDyn actorDyn

      -- 6. Action Bar
      actionEvts <-
        divS actionBar $
          defenseActionBar
            targetDyn
            actorDyn
            detailsDyn
            stagingPreviewDyn
            playModeDyn
            useVigilanceDyn
            needsAllocationLockDyn

      -- 7. Footer
      endEvt <- defenseFooter targetDyn playModeDyn

      return $
        leftmost [ClosePanel <$ closeEvt, switchThreatEvt, lockAllocEvt, fromHandEvts, actionEvts, endEvt]

-- | Multi-threat switcher tabs shown when an actor faces 2+ simultaneous incoming threats.
multiThreatTabsSection
  :: (GameWidget t m)
  => Dynamic t DefenseTarget
  -> Dynamic t [DefenseTarget]
  -> Dynamic t ActorState
  -> m (Event t DefenseAction)
multiThreatTabsSection currentTargetDyn threatsDyn actorDyn = do
  evtsDyn <- dyn $ ffor3 currentTargetDyn threatsDyn actorDyn $ \cur threats actor ->
    if length threats <= 1
      then pure never
      else elAttr
        "div"
        ( "class"
            =: classNames
              ( S.flex
                  <> S.flexWrap
                  <> S.gap S.S1
                  <> S.p S.S2
                  <> S.borderB
                  <> S.border S.Gray 10
                  <> S.css "bg-stone-dark" "background-color" "var(--color-stone-dark)"
              )
            <> testId "defense-threat-tabs"
        )
        $ do
          evts <- mapM (renderTab cur actor) threats
          pure (leftmost evts)
  switchHold never evtsDyn
  where
    renderTab cur actor t = do
      let isActive = t.challenge.id == cur.challenge.id
          d = challengeResolutionPreview (Just t.challenge) actor
          statusIcon :: Text
          statusIcon = if d.isMet then " ✓" else ""
          tabStyle =
            S.textXs
              <> S.px S.S2
              <> S.py S.S1
              <> S.rounded
              <> S.border1
              <> S.cursorPointer
              <> if isActive
                then S.bg S.Yellow 10 <> S.border S.Yellow 5 <> textGoldBright <> S.fontBold
                else S.bg S.Gray 10 <> S.border S.Gray 8 <> S.text S.Gray 3 <> S.hover (S.bg S.Gray 9)
      (e, _) <-
        elAttr' "button" ("class" =: classNames tabStyle <> testId "defense-threat-tab") $
          text (t.attackerName <> " (" <> tshow t.challenge.challengeStrength <> ")" <> statusIcon)
      pure (SelectThreatTarget t <$ domEvent Click e)

-- | Banner requiring the defender to lock hand/diverted allocations across all threats before deck flips.
allocationLockBanner
  :: (GameWidget t m)
  => Dynamic t Bool
  -> m (Event t DefenseAction)
allocationLockBanner needsLockDyn = do
  evtsDyn <- dyn $ ffor needsLockDyn $ \needsLock ->
    if not needsLock
      then pure never
      else elAttr
        "div"
        ( "class"
            =: classNames
              ( S.flexCol
                  <> S.gap S.S1
                  <> S.p S.S2
                  <> S.borderB
                  <> S.border S.Amber 8
                  <> S.bgAlpha S.Amber 12 30
              )
            <> testId "defense-allocation-gate"
        )
        $ do
          divS (S.textXs <> S.text S.Amber 3) $
            text "Multi-threat: Allocate hand & diverted cards across all threats before flipping from deck."
          lockClick <-
            button
              def
                { variant = VariantPrimary
                , size = SizeSmall
                , fullWidth = True
                , testId = Just "defense-lock-allocation-btn"
                }
              $ text "Lock Allocation & Begin Flips"
          pure (LockAllocationAction <$ lockClick)
  switchHold never evtsDyn

-- | Header with title and close button.
widgetHeader
  :: (GameWidget t m) => m (Event t ())
widgetHeader = divS headerBar $ do
  divS (S.flex <> S.itemsCenter <> S.gap S.S2) $ do
    divS (S.w S.S4 <> S.h S.S4 <> S.text S.Blue 4) iconDefense
    elS
      "span"
      ( S.textSm
          <> S.fontBold
          <> S.cls "fantasy-font"
          <> textGoldBright
      )
      $ text "Defense Resolution"
  button
    def
      { variant = VariantGhost
      , size = SizeSmall
      , extraStyle = S.text S.Gray 5 <> S.hover (S.text S.Gray 2) <> S.p S.S1
      }
    $ divS (S.w S.S4 <> S.h S.S4) iconClose

-- | The challenge banner showing incoming attack or obstacle details.
challengeBannerContent
  :: (DomBuilder t m, PostBuild t m)
  => Dynamic t DefenseTarget
  -> m ()
challengeBannerContent targetDyn = do
  divS (S.flex <> S.gap S.S3 <> S.pl S.S2) $ do
    -- Attack card thumbnail (first card in stack, scaled down)
    dyn_ $ ffor targetDyn $ \target -> do
      case target.attackStack of
        [] ->
          divS
            ( S.css "w-12" "width" "3rem"
                <> S.css "h-16" "height" "4rem"
                <> S.css "bg-stone-dark" "background-color" "var(--color-stone-dark)"
                <> S.flex
                <> S.itemsCenter
                <> S.justifyCenter
                <> S.rounded
                <> S.border1
                <> S.border S.Gray 9
                <> S.text S.Gray 7
                <> S.textSm
            )
            $ text "?"
        (Identified _ cardContent : _) ->
          divS
            ( S.shrink0
                <> S.css "scale-75" "transform" "scale(0.75)"
                <> S.css "origin-tl" "transform-origin" "top left"
                <> S.mb (S.Rem (-2.5))
                <> S.mr (S.Rem (-1.5))
            )
            $ renderCoreCardWith (CardSettings CardFull) cardContent

    -- Header, tags, strength, source
    divS (S.flex1 <> S.flexCol <> S.gap S.S1) $ do
      dyn_ $ ffor targetDyn $ \target -> do
        let (kindLabel, _, _) = challengeKindDetails (classifyChallenge target.challenge)
        divS (S.flex <> S.itemsCenter <> S.justifyBetween) $ do
          elS "span" (S.textXs <> S.uppercase <> S.text S.Gray 5 <> S.fontBold) $ text kindLabel
          case target.challenge.challengeDomain of
            PhysicalLabor tags | not (null tags) ->
              divS (S.flex <> S.gap S.S1) $
                forM_ tags $ \tg ->
                  elS "span" (S.textXs <> S.px S.S1 <> S.rounded <> S.bg S.Gray 9 <> S.text S.Gray 4) $
                    text ("[" <> tg <> "]")
            EnvironmentalHazard tags | not (null tags) ->
              divS (S.flex <> S.gap S.S1) $
                forM_ tags $ \tg ->
                  elS "span" (S.textXs <> S.px S.S1 <> S.rounded <> S.bg S.Gray 9 <> S.text S.Gray 4) $
                    text ("[" <> tg <> "]")
            _ -> blank

      dyn_ $ ffor targetDyn $ \target -> do
        let challenge = target.challenge
            (_, _, valColor) = challengeKindDetails (classifyChallenge challenge)
        divS (S.flex <> S.itemsEnd <> S.gap S.S1) $ do
          elS
            "span"
            ( S.css "text-3xl" "font-size" "1.875rem"
                <> S.fontBold
                <> valColor
            )
            $ text (tshow challenge.challengeStrength)
          renderResourceType IconInline challenge.challengeColor Nothing

      -- Resource count indicator if any
      dyn_ $ ffor targetDyn $ \target ->
        case drop 1 target.attackStack of
          [] -> blank
          rs ->
            divS
              ( S.flex
                  <> S.itemsCenter
                  <> S.gap S.S1
                  <> S.textXs
                  <> S.text S.Gray 5
                  <> S.css "bg-stone-dark" "background-color" "var(--color-stone-dark)"
                  <> S.px S.S2
                  <> S.py S.S0_5
                  <> S.rounded
                  <> S.wFit
              )
              $ text ("+" <> tshow (length rs) <> " resource cards")

      -- Source attribution
      dyn_ $ ffor targetDyn $ \t -> do
        case t.challenge.source of
          CSAdHoc name mDesc -> do
            divS (S.textXs <> S.text S.Gray 4 <> S.mt S.S1) $ do
              elS "span" (S.text S.Gray 6) $ text "Action: "
              text name
            forM_ mDesc $ \desc ->
              divS (S.textXs <> S.text S.Gray 5 <> S.italic) $ text desc
          CSCard _ ->
            divS (S.textXs <> S.text S.Gray 5 <> S.mt S.S1) $ do
              text "By: "
              text t.attackerName

-- | Challenge Progress & Severity Table breakdown panel.
defenseStatsContent
  :: (DomBuilder t m, PostBuild t m)
  => Dynamic t DefenseTarget
  -> Dynamic t ChallengeResolutionDetails
  -> Dynamic t DefenseStagingPreview
  -> m ()
defenseStatsContent targetDyn detailsDyn previewDyn = do
  divS statsBreakdown $ do
    -- 1. Total Strength (Committed + Staged) / Challenge Strength + Status Badge
    dyn_ $ ffor3 targetDyn detailsDyn previewDyn $ \target details preview -> do
      let ch = target.challenge
          stagedVal = preview.stagedStrength
          combined = details.totalStrength + stagedVal
          combinedMet =
            details.isMet
              || (combined >= ch.challengeStrength && (not preview.hasStaged || preview.isStackValid))
          remainingShortfall = max 0 (ch.challengeStrength - combined)
      divS (S.flex <> S.justifyBetween <> S.itemsCenter <> S.pb S.S1 <> S.borderB <> S.border S.Gray 10) $ do
        divS (S.flexCol <> S.gap S.S0_5) $ do
          divS (S.flex <> S.itemsCenter <> S.gap S.S1 <> S.textSm <> S.fontBold <> S.textWhite) $ do
            text $ "Strength: " <> tshow combined <> " / " <> tshow ch.challengeStrength
            renderResourceType IconInline ch.challengeColor Nothing
          divS (S.textXs <> S.text S.Gray 5) $ do
            if stagedVal > 0
              then do
                elS "span" (textGoldBright <> S.fontBold) $
                  text ("Staged +" <> tshow stagedVal)
                text " · "
              else blank
            text $
              "Hand "
                <> tshow details.handContribution
                <> " + Stack "
                <> tshow details.stackContribution
                <> " + Flipped "
                <> tshow details.flippedContribution

        if combinedMet
          then
            elS
              "span"
              ( S.textXs
                  <> S.px S.S2
                  <> S.py S.S0_5
                  <> S.rounded
                  <> S.bg S.Green 9
                  <> textEmerald
                  <> S.fontBold
              )
              $ text "Strength Met"
          else
            elS
              "span"
              ( S.textXs
                  <> S.px S.S2
                  <> S.py S.S0_5
                  <> S.rounded
                  <> bgCrimsonDim
                  <> textCrimsonLight
                  <> S.fontBold
              )
              $ text ("Need " <> tshow remainingShortfall <> " more")

    -- 2. Flipped Count & Resulting Severity
    dyn_ $ ffor detailsDyn $ \details -> do
      let sevText = tshow details.severity <> " (" <> severityLabel details.severity <> ")"
          sevStyle = if details.severity > 0 then textCrimsonLight else textEmerald
      divS (S.flex <> S.justifyBetween <> S.itemsCenter <> S.pt S.S1) $ do
        divS (S.flex <> S.itemsCenter <> S.gap S.S1 <> S.textXs <> S.text S.Gray 4) $ do
          elS "span" statLabel $ text "Flipped:"
          elS "span" (S.textSm <> S.fontBold <> S.textWhite) $ text (tshow details.flippedCount)
        divS (S.flex <> S.itemsCenter <> S.gap S.S1 <> S.textXs) $ do
          elS "span" statLabel $ text "Severity:"
          elS "span" (S.textSm <> S.fontBold <> sevStyle) $ text sevText

    -- 3. Active Severity Table source & bands
    dyn_ $ ffor detailsDyn $ \details -> do
      let srcLabel = fromMaybe "Default" details.severityTableSource
      divS (S.flexCol <> S.gap S.S0_5 <> S.pt S.S1 <> S.borderT <> S.border S.Gray 10 <> S.textXs) $ do
        divS (S.flex <> S.itemsCenter <> S.gap S.S1) $ do
          elS "span" (S.text S.Gray 6) $ text "Severity Table:"
          elS "span" (S.fontBold <> textGoldBright) $ text srcLabel
        divS (S.text S.Gray 4) $
          text (formatSeverityTable details.activeSeverityTable)

    -- 4. Accumulated time per flip (if challenge has timePerFlip)
    dyn_ $ ffor2 targetDyn detailsDyn $ \target details ->
      case target.challenge.timePerFlip of
        Nothing -> blank
        Just tpi -> do
          let elapsedMins = details.flippedCount * toMinutes tpi
              elapsedDur = fromMinutes elapsedMins
          divS
            ( S.flex
                <> S.justifyBetween
                <> S.itemsCenter
                <> S.textXs
                <> S.pt S.S1
                <> S.mt S.S1
                <> S.borderT
                <> S.border S.Gray 10
            )
            $ do
              elS "span" statLabel $ text "Accumulated Time"
              divS (S.flex <> S.itemsCenter <> S.gap S.S1 <> textGoldBright) $ do
                text (canonicalDurationText elapsedDur)
                elS "span" (S.text S.Gray 5) $ text ("(" <> canonicalDurationText tpi <> " / flip)")

-- | "From Hand" staging area embedded directly inside the Defense Widget.
-- Shown while no deck cards have been flipped yet; cards are staged by
-- clicking them in the hand and committed automatically when flipping/committing.
fromHandSection
  :: (GameWidget t m)
  => Dynamic t DefenseTarget
  -> Dynamic t ActorState
  -> Dynamic t DefenseStagingState
  -> Dynamic t DefenseStagingPreview
  -> m (Event t DefenseAction)
fromHandSection targetDyn actorDyn stagingDyn previewDyn = do
  let sectionStateDyn =
        (,,,) <$> targetDyn <*> actorDyn <*> stagingDyn <*> previewDyn
  evtsDyn <- dyn $ ffor sectionStateDyn $ \(target, actor, st, preview) ->
    if not (isDefenseStagingActive (Just target) actor)
      then pure never
      else elAttr "div" ("class" =: classNames fromHandPanel <> testId "defense-from-hand") $ do
        let ch = target.challenge
            availCards = availableDefenseCards actor
            lookupAvail cid = find (\c -> c.id == cid) availCards
            stagedHandCards' = mapMaybe lookupAvail st.stagedHandCards
            mStagedAction = st.stagedStackAction >>= lookupAvail
            stagedResCards = mapMaybe lookupAvail st.stagedStackResources
            alreadyPlayedStack = case Map.lookup ch.id actor.coreState.defending of
              Just res -> isJust res.playedStack
              Nothing -> False
            canPromoteAny = not alreadyPlayedStack && isNothing st.stagedStackAction
            sectionTitle :: Text
            sectionTitle =
              if null actor.coreState.divertedPool
                then "From Hand"
                else "From Hand & Diverted"

        -- Header row: "From Hand" + staged bonus badge + Clear button
        clearEvt <- divS (S.flex <> S.itemsCenter <> S.justifyBetween) $ do
          divS (S.flex <> S.itemsCenter <> S.gap S.S2) $ do
            elS "span" (S.textXs <> S.uppercase <> S.fontBold <> textGoldBright) $
              text sectionTitle
            if preview.stagedStrength > 0
              then
                elS
                  "span"
                  ( S.textXs
                      <> S.px S.S1
                      <> S.py S.S0_5
                      <> S.rounded
                      <> S.bg S.Yellow 10
                      <> textGoldBright
                      <> S.fontBold
                  )
                  $ text ("+" <> tshow preview.stagedStrength)
              else blank
          if preview.hasStaged
            then do
              clr <-
                button
                  def
                    { variant = VariantGhost
                    , size = SizeSmall
                    , testId = Just "defense-from-hand-clear"
                    , extraStyle = S.textXs <> S.text S.Gray 5 <> S.hover (S.text S.Gray 2)
                    }
                  $ text "Clear"
              pure (ClearStagedHand <$ clr)
            else pure never

        if not preview.hasStaged
          then do
            divS
              ( S.border1
                  <> S.border S.Gray 8
                  <> S.css "border-dashed" "border-style" "dashed"
                  <> S.rounded
                  <> S.p S.S2
                  <> S.textCenter
                  <> S.textXs
                  <> S.text S.Gray 5
                  <> S.italic
              )
              $ text
              $ if null availCards
                then "No cards in hand or diverted pool to stage"
                else "Click cards in hand or diverted pool to allocate defense"
            pure clearEvt
          else do
            -- Staged Defend / Approach stack (if any)
            stackEvts <- case mStagedAction of
              Nothing -> pure never
              Just ac -> do
                let costVal = fromMaybe 0 ac.content.cost
                    provided = length stagedResCards
                    isComplete = provided == costVal
                    ruleLabel = case applicableChallengeRule ch ac.content of
                      Just (Right _) -> "Approach Stack"
                      _ -> "Defend Stack"
                divS
                  ( S.flexCol
                      <> S.gap S.S1
                      <> S.p S.S2
                      <> S.rounded
                      <> S.bgAlpha S.Yellow 12 20
                      <> S.border1
                      <> S.borderAlpha S.Yellow 9 40
                  )
                  $ do
                    demoteEvt <- divS (S.flex <> S.itemsCenter <> S.justifyBetween <> S.textXs) $ do
                      divS (S.flex <> S.itemsCenter <> S.gap S.S1 <> textGoldBright <> S.fontBold) $ do
                        text $ ruleLabel <> " " <> tshow provided <> "/" <> tshow costVal
                        if isComplete then text " ✓" else blank
                      dem <-
                        button
                          def
                            { variant = VariantGhost
                            , size = SizeSmall
                            , testId = Just "defense-staging-demote"
                            , extraStyle = S.textXs <> S.text S.Gray 4 <> S.hover (S.text S.Gray 2)
                            }
                          $ text "Use as Color"
                      pure (DemoteStack <$ dem)

                    chipsEvt <- divS (S.flex <> S.flexWrap <> S.gap S.S1) $ do
                      actUnstage <-
                        renderStagedChip "defense-staged-action" textGoldBright (S.borderAlpha S.Yellow 6 70) ac Nothing
                      resUnstages <-
                        mapM
                          ( \r ->
                              renderStagedChip
                                "defense-staged-resource"
                                (S.text S.Gray 3)
                                (S.borderAlpha S.Gray 7 70)
                                r
                                Nothing
                          )
                          stagedResCards
                      pure $ leftmost (actUnstage : resUnstages)

                    if not isComplete
                      then
                        divS (S.textXs <> S.text S.Amber 4 <> S.italic) $
                          text $
                            "Click " <> tshow (costVal - provided) <> " more card(s) in hand to pay Cost"
                      else blank

                    pure $ leftmost [demoteEvt, chipsEvt]

            -- Staged direct hand cards (Color value, no Cost)
            handEvts <-
              if null stagedHandCards'
                then pure never
                else divS (S.flex <> S.flexWrap <> S.gap S.S1) $ do
                  evts <- mapM (renderStagedHandChip ch canPromoteAny) stagedHandCards'
                  pure (leftmost evts)

            pure $ leftmost [clearEvt, stackEvts, handEvts]

  switchHold never evtsDyn

-- | Render a clickable staged card chip (click to unstage).
renderStagedChip
  :: (DomBuilder t m)
  => Text
  -> Style
  -> Style
  -> CardInstance CoreCard
  -> Maybe Int
  -> m (Event t DefenseAction)
renderStagedChip tid textStyle borderStyle (Identified cid card) mStatVal = do
  let chipStyle =
        S.textXs
          <> S.css "bg-stone-dark" "background-color" "var(--color-stone-dark)"
          <> textStyle
          <> S.px S.S2
          <> S.py S.S0_5
          <> S.rounded
          <> S.border1
          <> borderStyle
          <> S.cursorPointer
          <> S.hover (S.bg S.Gray 9)
          <> S.flex
          <> S.itemsCenter
          <> S.gap S.S1
  (e, _) <- elAttr' "span" ("class" =: classNames chipStyle <> testId tid) $ do
    text (getRawText card.name)
    forM_ mStatVal $ \v ->
      elS "span" (S.fontBold <> textGoldBright) $ text ("+" <> tshow v)
    elS "span" (S.text S.Gray 5) $ text "×"
  pure (UnstageCard cid <$ domEvent Click e)

-- | Render a staged direct hand card chip plus optional "Play as Defend/Approach" button.
renderStagedHandChip
  :: (GameWidget t m)
  => ActiveChallenge
  -> Bool
  -> CardInstance CoreCard
  -> m (Event t DefenseAction)
renderStagedHandChip ch canPromote card =
  divS (S.flex <> S.itemsCenter <> S.gap S.S1) $ do
    let val = getStat ch.challengeColor card.content.stats
    unstageEvt <-
      renderStagedChip
        "defense-staged-hand-card"
        (S.text S.Green 3)
        (S.borderAlpha S.Green 9 60)
        card
        (Just val)
    promoteEvt <-
      if canPromote && isJust card.content.cost
        then case applicableChallengeRule ch card.content of
          Just rule -> do
            let btnLabel :: Text
                btnLabel = case rule of
                  Left _ -> "Play as Defend"
                  Right _ -> "Play as Approach"
            click <-
              button
                def
                  { variant = VariantSecondary
                  , size = SizeSmall
                  , testId = Just "defense-staging-promote"
                  , extraStyle = S.textXs
                  }
                $ text btnLabel
            pure (PromoteCardToStack card.id <$ click)
          Nothing -> pure never
        else pure never
    pure $ leftmost [unstageEvt, promoteEvt]

-- | Strip of committed hand cards, played stack, and flipped deck cards.
resolutionCardsStrip
  :: (DomBuilder t m, PostBuild t m)
  => Dynamic t DefenseTarget
  -> Dynamic t ActorState
  -> m ()
resolutionCardsStrip targetDyn actorDyn = do
  dyn_ $ ffor2 targetDyn actorDyn $ \target as -> do
    let mRes = Map.lookup target.challenge.id as.coreState.defending
        hCards = maybe [] (.handCards) mRes
        mStack = mRes >>= (.playedStack)
        fCards = maybe [] (.flippedCards) mRes
        hasAny = not (null hCards) || isJust mStack || not (null fCards)
        stagingActive = isDefenseStagingActive (Just target) as

    if not hasAny
      then
        if stagingActive
          then blank
          else
            divS cardsArea $
              divS (S.textCenter <> S.textXs <> S.text S.Gray 7 <> S.italic <> S.py S.S2) $
                text "Flip from Deck to defend..."
      else divS cardsArea $
        divS (S.flexCol <> S.gap S.S2) $ do
          if not (null hCards)
            then renderCardGroup "Committed Hand Cards" (S.text S.Green 3) (S.borderAlpha S.Green 9 50) hCards
            else blank
          case mStack of
            Just stk ->
              renderCardGroup
                "Played Stack"
                textGoldBright
                (S.borderAlpha S.Yellow 9 50)
                (stk.actionCard : stk.resources)
            Nothing -> blank
          if not (null fCards)
            then renderCardGroup "Flipped from Deck" (S.text S.Blue 3) (S.borderAlpha S.Blue 9 50) fCards
            else blank

renderCardGroup
  :: (DomBuilder t m)
  => Text
  -> Style
  -> Style
  -> [CardInstance CoreCard]
  -> m ()
renderCardGroup groupTitle textStyle borderStyle cards =
  divS (S.flexCol <> S.gap S.S1) $ do
    elS "span" (S.textXs <> S.uppercase <> S.text S.Gray 5 <> S.fontBold) $ text groupTitle
    divS (S.flex <> S.flexWrap <> S.gap S.S1) $
      mapM_ (renderDefenseCardChip textStyle borderStyle) cards

-- | A small chip representing one committed or flipped card.
renderDefenseCardChip
  :: (DomBuilder t m)
  => Style
  -> Style
  -> CardInstance CoreCard
  -> m ()
renderDefenseCardChip textStyle borderStyle (Identified _ card) =
  elS
    "span"
    ( S.textXs
        <> S.css "bg-stone-dark" "background-color" "var(--color-stone-dark)"
        <> textStyle
        <> S.px S.S2
        <> S.py S.S0_5
        <> S.rounded
        <> S.border1
        <> borderStyle
    )
    $ text (getRawText card.name)

-- | Action bar: Form Hand / Commit Vigilance (Adventuring) + Flip/Commit + Take Consequence.
defenseActionBar
  :: forall t m
   . (GameWidget t m)
  => Dynamic t DefenseTarget
  -> Dynamic t ActorState
  -> Dynamic t ChallengeResolutionDetails
  -> Dynamic t DefenseStagingPreview
  -> Dynamic t PlayMode
  -> Dynamic t Bool
  -> Dynamic t Bool
  -> m (Event t DefenseAction)
defenseActionBar targetDyn actorDyn detailsDyn previewDyn playModeDyn useVigilanceDyn needsAllocationLockDyn = do
  let cidDyn = fmap (\t -> t.challenge.id) targetDyn
      canCommitVigilanceDyn = ffor3 playModeDyn useVigilanceDyn actorDyn $ \pm useVig as ->
        pm == ModeAdventuring
          && useVig
          && (not (null as.coreState.vigilancePool) || isJust as.coreState.readiedCard)
      vigilanceCountDyn = ffor actorDyn $ \as ->
        length as.coreState.vigilancePool + maybe 0 (const 1) as.coreState.readiedCard

      formHandStateDyn = ffor3 playModeDyn useVigilanceDyn (zipDyn targetDyn actorDyn) $ \pm useVig (target, as) ->
        let mRes = Map.lookup target.challenge.id as.coreState.defending
            drawn = maybe 0 (.drawnCount) mRes
            formed = maybe False (.handFormed) mRes
            canForm = pm == ModeAdventuring && not useVig && not formed && drawn < 4
         in (canForm, drawn)

      primaryActionStateDyn = ffor2 needsAllocationLockDyn ((,,) <$> targetDyn <*> detailsDyn <*> previewDyn) $ \needsLock (target, details, preview) ->
        let combinedMet =
              details.totalStrength + preview.stagedStrength >= target.challenge.challengeStrength
         in if preview.hasStaged
              then
                if not preview.isStackValid
                  then ("Complete Stack" :: Text, True, CommitStagedHand)
                  else
                    if needsLock || combinedMet
                      then ("Commit Hand Defense", False, CommitStagedHand)
                      else ("Commit & Flip", False, FlipCard)
              else
                if needsLock
                  then ("Lock Allocation to Flip", True, FlipCard)
                  else ("Flip from Deck", details.isMet, FlipCard)

      primaryLabelDyn = fmap (\(lbl, _, _) -> lbl) primaryActionStateDyn
      primaryDisabledDyn = fmap (\(_, dis, _) -> dis) primaryActionStateDyn
      primaryActionDyn = fmap (\(_, _, act) -> act) primaryActionStateDyn

      conseqDisabledDyn = fmap (\d -> d.severity <= 0) detailsDyn

  -- Adventuring Time (core): Form Your Hand (draw up to 4 one-at-a-time, or Stop Drawing)
  formHandEvts <-
    dyn $ ffor formHandStateDyn $ \(canForm, drawn) ->
      if not canForm
        then return never
        else elAttr
          "div"
          ("class" =: classNames (S.flex <> S.gap S.S2 <> S.wFull <> S.mb S.S1) <> testId "defense-form-hand")
          $ do
            drawClick <-
              button
                def
                  { variant = VariantSecondary
                  , size = SizeSmall
                  , extraStyle = S.flex1
                  , testId = Just "defense-form-hand-draw"
                  }
                $ text ("Draw Card (" <> tshow drawn <> "/4)")
            stopClick <-
              button
                def
                  { variant = VariantGhost
                  , size = SizeSmall
                  , extraStyle = S.textXs <> S.text S.Gray 4 <> S.hover (S.text S.Gray 2)
                  , testId = Just "defense-form-hand-stop"
                  }
                $ text "Stop Drawing"
            return $ leftmost [FormHandDrawAction <$ drawClick, StopFormingHandAction <$ stopClick]
  formHandEvt <- switchHold never formHandEvts

  -- Optional: Commit Vigilance Pool button when in Adventuring Mode with Vigilance module enabled
  commitEvts <-
    dyn $ ffor canCommitVigilanceDyn $ \canCommit ->
      if canCommit
        then do
          commitClick <-
            button
              def
                { variant = VariantSecondary
                , extraStyle = S.wFull <> S.mb S.S2
                , size = SizeSmall
                }
              $ divS (S.flex <> S.itemsCenter <> S.justifyCenter <> S.gap S.S1)
              $ do
                divS (S.w S.S4 <> S.h S.S4 <> textGoldBright) iconDefense
                text "Commit Vigilance ("
                dynText (fmap tshow vigilanceCountDyn)
                text " cards)"
          return (CommitVigilanceAction <$ commitClick)
        else return never
  commitEvt <- switchHold never commitEvts

  -- Flip/Commit + Consequence row
  mainRowEvts <- divS (S.flex <> S.gap S.S2 <> S.wFull) $ do
    -- Primary Flip / Commit & Flip / Commit Hand Defense button
    flipClickEvt <-
      button
        (def :: ButtonConfig t)
          { variant = VariantPrimary
          , disabled = primaryDisabledDyn
          , extraStyle = S.flex1
          , size = SizeSmall
          , testId = Just "defense-flip-btn"
          }
        $ divS (S.flex <> S.itemsCenter <> S.justifyCenter <> S.gap S.S1)
        $ do
          divS (S.w S.S4 <> S.h S.S4 <> S.text S.Blue 3) iconDefense
          dynText primaryLabelDyn

    let primaryActionEvt = tag (current primaryActionDyn) flipClickEvt

    -- Consequence + severity overrides
    conseqEvts <- divS (S.flex <> S.gap S.S1) $ do
      -- Main "Take Consequence" button (auto-severity, disabled when severity <= 0)
      mainConsEvt <-
        button
          (def :: ButtonConfig t)
            { variant = VariantDestructive
            , disabled = conseqDisabledDyn
            , extraStyle = S.flex1 <> S.css "rounded-l" "border-radius" "var(--radius-2) 0 0 var(--radius-2)"
            , size = SizeSmall
            , testId = Just "defense-conseq-btn"
            }
          $ divS (S.flexCol <> S.itemsCenter)
          $ do
            text "Take Conseq"
            divS (S.textXs <> S.opacity50) $ do
              dynText $ ffor detailsDyn $ \d ->
                "Sev " <> tshow d.severity <> " (" <> severityLabel d.severity <> ")"

      let takeAutoConsEvt = tag (current (fmap (TakeConsequence Nothing . Just) cidDyn)) mainConsEvt

      -- GM Severity override mini-buttons [4, 3, 2, 1]
      sevEvts <- divS (S.flexCol <> S.w S.S5) $ do
        evts <-
          mapM
            ( \sev -> do
                (e, _) <-
                  elAttr'
                    "button"
                    ("class" =: classNames severityMiniBtn)
                    $ text (tshow sev)
                return (tag (current (fmap (TakeConsequence (Just sev) . Just) cidDyn)) (domEvent Click e))
            )
            [4 :: Int, 3, 2, 1]
        return (leftmost evts)

      return $ leftmost [takeAutoConsEvt, sevEvts]

    return $ leftmost [primaryActionEvt, conseqEvts]

  return $ leftmost [formHandEvt, commitEvt, mainRowEvts]

-- | Footer with "Bail Out" (in Adventuring Time) and "Clear / End Defense".
defenseFooter
  :: (GameWidget t m)
  => Dynamic t DefenseTarget
  -> Dynamic t PlayMode
  -> m (Event t DefenseAction)
defenseFooter targetDyn playModeDyn = do
  divS
    ( S.css "bg-stone-dark" "background-color" "var(--color-stone-dark)"
        <> S.pl (S.Rem 1.5)
        <> S.pr (S.Rem 1.5)
        <> S.pt (S.Rem 0.5)
        <> S.pb (S.Rem 1.0)
        <> S.flex
        <> S.justifyBetween
        <> S.itemsCenter
    )
    $ do
      bailEvts <-
        dyn $ ffor2 playModeDyn targetDyn $ \pm target ->
          if pm == ModeAdventuring
            then do
              bailClick <-
                button
                  def
                    { variant = VariantGhost
                    , size = SizeSmall
                    , extraStyle = S.textXs <> textCrimsonLight <> S.hover (S.bg S.Red 9)
                    , testId = Just "defense-bail-out-btn"
                    }
                  $ text "Bail Out"
              return (BailOutAction target.challenge.id <$ bailClick)
            else return never
      bailEvt <- switchHold never bailEvts

      endEvt <-
        button
          def
            { variant = VariantGhost
            , size = SizeSmall
            , extraStyle = S.textXs <> S.text S.Gray 6 <> S.hover (S.text S.Gray 3)
            }
          $ text "Clear / End Defense"
      return $ leftmost [bailEvt, EndDefense <$ endEvt]
