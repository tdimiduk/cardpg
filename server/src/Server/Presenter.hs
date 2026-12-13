{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE LambdaCase #-}
{-# LANGUAGE OverloadedRecordDot #-}

module Server.Presenter
  ( eventToLogs
  , explorationEventToLog
  ) where

import Data.Map qualified as Map
import Data.Text qualified as T

import Core.Card (CoreCard (..), Identified (..))
import Core.Card.Exploration
  ( ClockDeckId (..)
  , ClockEffect (..)
  , ClockEventCard (..)
  , ClockNarrative (..)
  , ExitStatus (..)
  , LocationId (..)
  , TravelId (..)
  )
import Core.DSL (toText)
import Core.Logic.Combat (computeChallengeResolutionDetails)
import Core.NonEmptyText (getRawText)
import Core.Primitives (ActorId (..))
import Core.Rules.Action (ActionDef (..))
import Core.State
  ( ActiveChallenge (..)
  , ActiveChallengeResolution (..)
  , ActiveClockEffect (..)
  , ActorState (..)
  , BattleRank (..)
  , CoreCardState (..)
  , ExplorationEvent (..)
  , ExplorationFocus (..)
  , GameEvent (..)
  , IllegalActionDetails (..)
  , RevealedEffect (..)
  , TableActionStack (..)
  , resolutionAllCards
  )
import Core.Time (formatExpeditionTime)
import Server.Types
  ( GameState (..)
  , LogPayload (..)
  )

eventToLogs :: Maybe ActorId -> GameEvent -> GameState -> [(LogPayload, Maybe ActorId)]
eventToLogs maybeActorId event game =
  let actorName = case maybeActorId >>= flip Map.lookup game.actors of
        Just a -> a.name
        Nothing -> "Unknown"

      mkSystemLog payload = (payload, maybeActorId)

      renderLiveDefense challenge = case maybeActorId of
        Just actorId ->
          let maybeRes = do
                actorState <- Map.lookup actorId game.actors
                activeRes <- Map.lookup challenge.id actorState.coreState.defending
                Just (activeRes, actorState)
              (details, logCards) = case maybeRes of
                Just (res, actorState) ->
                  let d = computeChallengeResolutionDetails (Just challenge) actorState
                   in (Just d, Just (resolutionAllCards res))
                Nothing -> (Nothing, Nothing)
           in [mkSystemLog (LogDefense actorId challenge.id details logCards False)]
        Nothing -> []
   in case event of
        ActionRevealed plan effect -> case effect of
          REChallenge challenge ->
            [mkSystemLog (LogChallenge challenge plan)]
          RETableAction tas mTarget ->
            let targetTxt = case mTarget >>= flip Map.lookup game.actors of
                  Just tgtActor -> " targeting " <> tgtActor.name
                  Nothing -> ""
                resTxt =
                  if null tas.resources
                    then ""
                    else " (committed " <> T.pack (show (length tas.resources)) <> " card(s))"
             in [ mkSystemLog
                    ( LogInfo $
                        actorName
                          <> " used "
                          <> tas.tableCardName
                          <> " — "
                          <> getRawText tas.actionDef.name
                          <> targetTxt
                          <> resTxt
                          <> "."
                    )
                ]
          REPass -> [mkSystemLog (LogInfo $ actorName <> " passed.")]
          REDiverted -> [mkSystemLog (LogInfo $ actorName <> " diverted their action into defense.")]
          REInvalid msg -> [mkSystemLog (LogInfo $ "Invalid Action for " <> actorName <> ": " <> msg)]
        IllegalAction (IllegalActionDetails _ (Just reason)) -> [mkSystemLog (LogError $ "Illegal Action for " <> actorName <> ": " <> reason)]
        CardDrawn card -> case maybeActorId of
          Just actorId -> [mkSystemLog (LogCardDrawn actorId card)]
          Nothing -> [mkSystemLog (LogInfo "A card was drawn.")]
        HandCardsCommitted challenge _ -> renderLiveDefense challenge
        ChallengeStackPlayed challenge _ -> renderLiveDefense challenge
        CardFlippedForChallenge challenge _ -> renderLiveDefense challenge
        ChallengeResolved res details -> case maybeActorId of
          Just actorId ->
            [ mkSystemLog
                (LogDefense actorId res.activeChallenge.id (Just details) (Just (resolutionAllCards res)) True)
            ]
          Nothing -> []
        DeckShuffled -> [mkSystemLog (LogInfo $ actorName <> " reshuffled their deck.")]
        ConsequenceAdded consequence -> case maybeActorId of
          Just actorId ->
            let maybeChallengeId = do
                  actorState <- Map.lookup actorId game.actors
                  case Map.elems actorState.coreState.defending of
                    [single] -> Just single.activeChallenge.id
                    _ -> Nothing
             in [mkSystemLog (LogConsequence actorId maybeChallengeId consequence)]
          Nothing -> [mkSystemLog (LogInfo "A consequence was gained.")]
        ConsequenceRemoved _ -> [mkSystemLog (LogInfo $ actorName <> " removed consequence.")]
        StatusAdded st dest ->
          [mkSystemLog (LogInfo $ actorName <> " added status " <> st <> " to " <> T.pack (show dest))]
        StatusRemoved st dest -> [mkSystemLog (LogInfo $ actorName <> " removed status " <> st <> " from " <> dest)]
        PlanCanceled _ -> [mkSystemLog (LogInfo $ actorName <> " canceled their plan.")]
        ActorMoved _ -> [mkSystemLog (LogInfo $ actorName <> " moved.")]
        ActorRankMoved rank ->
          let friendlyRank FrontRank = "front rank"
              friendlyRank BackRank = "back rank"
           in [mkSystemLog (LogInfo $ actorName <> " moved to the " <> friendlyRank rank <> ".")]
        RoundStarted roundNum ->
          [mkSystemLog (LogInfo $ "Round " <> T.pack (show roundNum) <> " started.")]
        HandFormedDraw _ card count ->
          [ mkSystemLog
              ( LogInfo $
                  actorName
                    <> " drew "
                    <> getRawText card.content.name
                    <> " (Form Hand "
                    <> T.pack (show count)
                    <> "/4)."
              )
          ]
        HandFormingStopped _ count ->
          [ mkSystemLog
              (LogInfo $ actorName <> " stopped drawing with " <> T.pack (show count) <> " card(s) in hand.")
          ]
        ChallengeBailedOut _ flipped ->
          let suffix =
                if flipped > 0
                  then " after " <> T.pack (show flipped) <> " deck flip(s)."
                  else " before flipping."
           in [mkSystemLog (LogInfo $ actorName <> " bailed out of the challenge" <> suffix)]
        TaskInitiated label _ ->
          [mkSystemLog (LogInfo $ actorName <> " performed Task: " <> label <> ".")]
        ActionDiverted _ cards ->
          [ mkSystemLog
              ( LogInfo $
                  actorName
                    <> " diverted their committed stack ("
                    <> T.pack (show (length cards))
                    <> " card(s)) into defense."
              )
          ]
        DefenseAllocationLocked ->
          [mkSystemLog (LogInfo $ actorName <> " locked defense allocation across incoming threats.")]
        _ -> []

explorationEventToLog :: ExplorationEvent -> LogPayload
explorationEventToLog = \case
  TimeAdvanced dur t ->
    LogInfo $ "Time advanced by " <> T.pack (show dur) <> " (" <> formatExpeditionTime t <> ")"
  LightFuelDecreased mLight -> case mLight of
    Just (name, fuel) -> LogInfo $ "Light (" <> name <> ") fuel remaining: " <> T.pack (show fuel) <> " min"
    Nothing -> LogInfo "Light fuel exhausted."
  LightExtinguished name ->
    LogInfo $ "Light extinguished: " <> name
  ClockEffectExpired locId (ActiveClockEffect eff _ _) ->
    LogInfo $ "Clock effect expired at " <> locId.unLocationId <> ": " <> toText eff.text
  EffortCycleFlushed ->
    LogInfo "Effort cycle flushed across scheduled boundary tick."
  ClockCardDrawn deckId (ClockEventCard _ cName _ _ _ _ cNarr _) ->
    LogInfo $
      "Clock event ["
        <> deckId.unClockDeckId
        <> "]: "
        <> getRawText cName
        <> " — "
        <> toText cNarr.summary
  ClockDeckShuffled deckId ->
    LogInfo $ "Clock deck reshuffled: " <> deckId.unClockDeckId
  ClockEffectApplied locId (ClockEffect _ effText _ _ _ _ _ _ _) ->
    LogInfo $ "Clock effect applied at " <> locId.unLocationId <> ": " <> toText effText
  ClockHazardTriggered locId _ ->
    LogInfo $ "Clock hazard triggered at " <> locId.unLocationId <> "!"
  ActorsSpawned locId names ->
    LogInfo $ "Actors spawned at " <> locId.unLocationId <> ": " <> T.intercalate ", " names
  ExitStatusChanged fromLoc toLoc status ->
    let statusText = case status of
          ExitOpen -> "open"
          ExitBlocked -> "blocked"
     in LogInfo $
          "Exit from " <> fromLoc.unLocationId <> " to " <> toLoc.unLocationId <> " is now " <> statusText
  PartyMoved from to ->
    let focusText (AtLocation (LocationId lid)) = lid
        focusText (OnTravel (TravelId tid) dir) = tid <> " (" <> T.pack (show dir) <> ")"
     in LogInfo $ "Party moved from " <> focusText from <> " to " <> focusText to
