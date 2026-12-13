{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE FieldSelectors #-}
{-# LANGUAGE LambdaCase #-}
{-# LANGUAGE OverloadedRecordDot #-}

module Server.DB
  ( module Server.DB.Schema
  , initDB
  , withGargoyleDB
  , initInMemoryDB
  , saveGame
  , loadGame
  , loadGameRecord
  , listGames
  , saveGameEvents
  , loadGameEvents
  , saveCustomCard
  , gameEventTypeName
  , saveSnapshot
  , loadSnapshots
  , deleteLatestSnapshot
  ) where

import Control.Lens ((%~), (&))
import Control.Monad (forM_, unless)
import Data.Aeson (Result (..), Value (..), fromJSON, toJSON)
import Data.Generics.Labels ()
import Data.IORef (modifyIORef', newIORef, readIORef)
import Data.Int (Int32)
import Data.Map qualified as Map
import Data.Maybe (mapMaybe)
import Data.Pool (defaultPoolConfig, newPool, withResource)
import Data.Text (Text)
import Data.Text qualified as T
import Data.Text.Encoding (encodeUtf8)
import Data.Time (getCurrentTime)
import Data.UUID qualified as UUID
import Database.Beam
import Database.Beam.AutoMigrate qualified as BA
import Database.Beam.Postgres
import Database.Beam.Postgres.Full (conflictingFields, insertOnConflict, onConflictUpdateSet)
import Database.PostgreSQL.Simple qualified as Pg

import Api.Types (ActorGameEvent (..), LogEntry (..), LogPayload (..), LogSender (..))
import Core.Card (CustomCard, customCardCategoryText, customCardIdText, customCardNameText)
import Core.Primitives (ActorId (..))
import Core.State (ActorState (..), GameEvent (..))
import Server.Config (DBConfig (..))
import Server.DB.Schema
import Server.Types (GameState (..), InMemoryStorage (..), StorageBackend (..))

import Gargoyle.PostgreSQL.Connect (withDb)

-- | Helper Functions
initDB :: DBConfig -> IO StorageBackend
initDB cfg = do
  let passStr = if null cfg.pass then "" else " password=" <> cfg.pass
      connStr =
        "host="
          <> cfg.host
          <> " user="
          <> cfg.user
          <> passStr
          <> " dbname="
          <> cfg.name
  pool <- newPool $ defaultPoolConfig (connectPostgreSQL (encodeUtf8 $ T.pack connStr)) close 10 10
  withResource pool $ \conn ->
    Pg.withTransaction conn $
      BA.tryRunMigrationsWithEditUpdate annotatedDb conn
  pure $ PostgresBackend pool

withGargoyleDB :: FilePath -> (StorageBackend -> IO a) -> IO a
withGargoyleDB dbPath f = withDb dbPath $ \pool -> do
  withResource pool $ \conn ->
    Pg.withTransaction conn $
      BA.tryRunMigrationsWithEditUpdate annotatedDb conn
  f $ PostgresBackend pool

initInMemoryDB :: IO StorageBackend
initInMemoryDB = InMemoryBackend <$> newIORef (InMemoryStorage Map.empty Map.empty Map.empty)

saveGame :: StorageBackend -> Text -> Text -> GameState -> IO ()
saveGame (InMemoryBackend ref) gId scenario gs = do
  now <- getCurrentTime
  let actNames = [a.name | a <- Map.elems gs.actors]
  modifyIORef' ref $ \st ->
    let existingStartedAt = case Map.lookup gId st.games of
          Just (_, g) -> g.gameStartedAt
          Nothing -> now
        gameRecord =
          Game
            { gameId = gId
            , scenarioName = scenario
            , gameStatus = "Active"
            , actorNames = PgJSONB actNames
            , currentRound = fromIntegral gs.roundNumber
            , gameState = PgJSONB (toJSON gs)
            , gameStartedAt = existingStartedAt
            , gameUpdatedAt = now
            }
     in st & #games %~ Map.insert gId (gs, gameRecord)
saveGame (PostgresBackend pool) gId scenario gs = do
  now <- getCurrentTime
  let actNames = [a.name | a <- Map.elems gs.actors]
      gameRecord =
        Game
          { gameId = gId
          , scenarioName = scenario
          , gameStatus = "Active"
          , actorNames = PgJSONB actNames
          , currentRound = fromIntegral gs.roundNumber
          , gameState = PgJSONB (toJSON gs)
          , gameStartedAt = now
          , gameUpdatedAt = now
          }

  withResource pool $ \conn -> do
    runBeamPostgres conn $
      runInsert $
        insertOnConflict
          (games cardpgDb)
          (insertValues [gameRecord])
          (conflictingFields (\g -> g.gameId))
          ( onConflictUpdateSet $ \fields excluded ->
              mconcat
                [ fields.gameState <-. excluded.gameState
                , fields.gameStatus <-. excluded.gameStatus
                , fields.actorNames <-. excluded.actorNames
                , fields.currentRound <-. excluded.currentRound
                , fields.gameUpdatedAt <-. excluded.gameUpdatedAt
                ]
          )

loadGame :: StorageBackend -> Text -> IO (Maybe GameState)
loadGame (InMemoryBackend ref) gId = do
  st <- readIORef ref
  return $ fmap fst (Map.lookup gId st.games)
loadGame (PostgresBackend pool) gId = do
  withResource pool $ \conn -> do
    res <-
      runBeamPostgres conn $
        runSelectReturningOne $
          select $
            filter_ (\g -> g.gameId ==. val_ gId) (all_ (games cardpgDb))
    case res of
      Nothing -> return Nothing
      Just g -> do
        let (PgJSONB val) = g.gameState
        case fromJSON val of
          Error e -> do
            putStrLn $ "Failed to decode game state: " ++ e
            return Nothing
          Success s -> return (Just s)

loadGameRecord :: StorageBackend -> Text -> IO (Maybe Game)
loadGameRecord (InMemoryBackend ref) gId = do
  st <- readIORef ref
  return $ fmap snd (Map.lookup gId st.games)
loadGameRecord (PostgresBackend pool) gId = do
  withResource pool $ \conn -> do
    runBeamPostgres conn $
      runSelectReturningOne $
        select $
          filter_ (\g -> g.gameId ==. val_ gId) (all_ (games cardpgDb))

listGames :: StorageBackend -> IO [Game]
listGames (InMemoryBackend ref) = do
  st <- readIORef ref
  return $ Map.elems (fmap snd st.games)
listGames (PostgresBackend pool) = do
  withResource pool $ \conn -> do
    runBeamPostgres conn $
      runSelectReturningList $
        select $
          all_ (games cardpgDb)

gameEventTypeName :: GameEvent -> Text
gameEventTypeName = \case
  CardsCreated{} -> "CardsCreated"
  DeckShuffled{} -> "DeckShuffled"
  CardDrawn{} -> "CardDrawn"
  HandCardsCommitted{} -> "HandCardsCommitted"
  ChallengeStackPlayed{} -> "ChallengeStackPlayed"
  CardFlippedForChallenge{} -> "CardFlippedForChallenge"
  MovePlanned{} -> "MovePlanned"
  ActorMoved{} -> "ActorMoved"
  RankMovePlanned{} -> "RankMovePlanned"
  ActorRankMoved{} -> "ActorRankMoved"
  ActionPlanned{} -> "ActionPlanned"
  PlanCanceled{} -> "PlanCanceled"
  ActionRevealed{} -> "ActionRevealed"
  ChallengeResolved{} -> "ChallengeResolved"
  IllegalAction{} -> "IllegalAction"
  StatusAdded{} -> "StatusAdded"
  StatusRemoved{} -> "StatusRemoved"
  ConsequenceAdded{} -> "ConsequenceAdded"
  ConsequenceRemoved{} -> "ConsequenceRemoved"
  RoundStarted{} -> "RoundStarted"
  VigilanceDialSet{} -> "VigilanceDialSet"
  CardReadied{} -> "CardReadied"
  VigilanceCommitted{} -> "VigilanceCommitted"
  VigilanceFlushed{} -> "VigilanceFlushed"
  HandFormedDraw{} -> "HandFormedDraw"
  HandFormingStopped{} -> "HandFormingStopped"
  ChallengeBailedOut{} -> "ChallengeBailedOut"
  TaskInitiated{} -> "TaskInitiated"
  DivertDecisionMade{} -> "DivertDecisionMade"
  ActionDiverted{} -> "ActionDiverted"
  DefenseAllocationLocked{} -> "DefenseAllocationLocked"

logPayloadToEvent :: LogEntry -> Maybe (Maybe Text, Text, Value)
logPayloadToEvent logEntry =
  let mAid = case logEntry.sender of
        SenderActor (ActorId u) _ -> Just (UUID.toText u)
        _ -> Nothing
   in case logEntry.payload of
        LogChallenge{} -> Just (mAid, "LogChallenge", toJSON logEntry.payload)
        LogChat{} -> Just (mAid, "LogChat", toJSON logEntry.payload)
        LogInfo{} -> Just (mAid, "LogInfo", toJSON logEntry.payload)
        LogError{} -> Just (mAid, "LogError", toJSON logEntry.payload)
        _ -> Nothing

saveGameEvents :: StorageBackend -> Text -> Int -> [ActorGameEvent] -> [LogEntry] -> IO ()
saveGameEvents (InMemoryBackend ref) gId rNum events logs = do
  now <- getCurrentTime
  let actorRows =
        [ ( fmap (\(ActorId u) -> UUID.toText u) aid
          , gameEventTypeName evt
          , toJSON evt
          )
        | ActorGameEvent aid evt <- events
        ]
      logRows = mapMaybe logPayloadToEvent logs
      allRows = actorRows ++ logRows

  unless (null allRows) $ do
    let rNum32 = fromIntegral rNum :: Int32
    modifyIORef' ref $ \st ->
      let existing = Map.findWithDefault [] gId st.events
          startId = fromIntegral (length existing) :: Int32
          newRecords =
            [ GameEventRecord
                (SqlSerial (startId + idx))
                gId
                rNum32
                now
                mAid
                eType
                (PgJSONB val)
            | (idx, (mAid, eType, val)) <- zip [1 ..] allRows
            ]
       in st & #events %~ Map.insert gId (existing ++ newRecords)
saveGameEvents (PostgresBackend pool) gId rNum events logs = do
  now <- getCurrentTime
  let actorRows =
        [ ( fmap (\(ActorId u) -> UUID.toText u) aid
          , gameEventTypeName evt
          , toJSON evt
          )
        | ActorGameEvent aid evt <- events
        ]
      logRows = mapMaybe logPayloadToEvent logs
      allRows = actorRows ++ logRows

  unless (null allRows) $ do
    let rNum32 = fromIntegral rNum :: Int32
    withResource pool $ \conn -> do
      runBeamPostgres conn $
        runInsert $
          insert (gameEvents cardpgDb) $
            insertExpressions
              [ GameEventRecord
                  default_
                  (val_ gId)
                  (val_ rNum32)
                  (val_ now)
                  (val_ mAid)
                  (val_ eType)
                  (val_ (PgJSONB val))
              | (mAid, eType, val) <- allRows
              ]

loadGameEvents :: StorageBackend -> Text -> IO [GameEventRecord]
loadGameEvents (InMemoryBackend ref) gId = do
  st <- readIORef ref
  return $ Map.findWithDefault [] gId st.events
loadGameEvents (PostgresBackend pool) gId = do
  withResource pool $ \conn -> do
    runBeamPostgres conn $
      runSelectReturningList $
        select $
          orderBy_ (\e -> asc_ e.eventId) $
            filter_ (\e -> e.gameId ==. val_ gId) (all_ (gameEvents cardpgDb))

saveCustomCard :: StorageBackend -> CustomCard -> Text -> Text -> IO (Either Text ())
saveCustomCard (InMemoryBackend _) _ _ _ = do
  return $ Right ()
saveCustomCard (PostgresBackend pool) card sourceFile author = do
  now <- getCurrentTime
  let cId = customCardIdText card
      category = customCardCategoryText card
      name = customCardNameText card
      dbRecord = CustomCard cId category name (PgJSONB (toJSON card)) sourceFile author now

  withResource pool $ \conn -> do
    runBeamPostgres conn $
      runInsert $
        insertOnConflict
          (customCards cardpgDb)
          (insertValues [dbRecord])
          (conflictingFields (\c -> c.customCardId))
          ( onConflictUpdateSet $ \fields excluded ->
              mconcat
                [ fields.customCardCategory <-. excluded.customCardCategory
                , fields.customCardName <-. excluded.customCardName
                , fields.customCardData <-. excluded.customCardData
                , fields.customCardSourceFile <-. excluded.customCardSourceFile
                , fields.customCardAuthor <-. excluded.customCardAuthor
                , fields.customCardUpdatedAt <-. excluded.customCardUpdatedAt
                ]
          )

    return $ Right ()

saveSnapshot :: StorageBackend -> Text -> GameState -> IO ()
saveSnapshot (InMemoryBackend ref) gId gs = do
  modifyIORef' ref $ \st ->
    let existing = Map.findWithDefault [] gId st.snapshots
        updated = take 20 (gs : existing)
     in st & #snapshots %~ Map.insert gId updated
saveSnapshot (PostgresBackend pool) gId gs = do
  now <- getCurrentTime
  let rNum = fromIntegral gs.roundNumber :: Int32
      ph = T.pack (show gs.phase)
      snapshotVal = PgJSONB (toJSON gs)
  withResource pool $ \conn -> do
    runBeamPostgres conn $ do
      runInsert $
        insert (gameSnapshots cardpgDb) $
          insertExpressions
            [ GameSnapshot
                default_
                (val_ gId)
                (val_ rNum)
                (val_ ph)
                (val_ now)
                (val_ snapshotVal)
            ]
      -- Prune to keep at most 20 snapshots in DB
      snapshots <-
        runSelectReturningList $
          select $
            orderBy_ (\s -> desc_ s.snapshotId) $
              filter_ (\s -> s.gameId ==. val_ gId) (all_ (gameSnapshots cardpgDb))
      let toDelete = drop 20 snapshots
      forM_ toDelete $ \oldRec ->
        runDelete $
          delete (gameSnapshots cardpgDb) (\s -> s.snapshotId ==. val_ oldRec.snapshotId)

loadSnapshots :: StorageBackend -> Text -> IO [GameState]
loadSnapshots (InMemoryBackend ref) gId = do
  st <- readIORef ref
  return $ Map.findWithDefault [] gId st.snapshots
loadSnapshots (PostgresBackend pool) gId = do
  withResource pool $ \conn -> do
    records <-
      runBeamPostgres conn $
        runSelectReturningList $
          select $
            limit_ 20 $
              orderBy_ (\s -> desc_ s.snapshotId) $
                filter_ (\s -> s.gameId ==. val_ gId) (all_ (gameSnapshots cardpgDb))
    let decodeSnapshot snapRec =
          let (PgJSONB val) = snapRec.snapshotData
           in case fromJSON val of
                Success gs -> Just gs
                Error _ -> Nothing
    return (mapMaybe decodeSnapshot records)

deleteLatestSnapshot :: StorageBackend -> Text -> IO ()
deleteLatestSnapshot (InMemoryBackend ref) gId = do
  modifyIORef' ref $ \st ->
    let existing = Map.findWithDefault [] gId st.snapshots
        updated = case existing of
          [] -> []
          (_ : rest) -> rest
     in st & #snapshots %~ Map.insert gId updated
deleteLatestSnapshot (PostgresBackend pool) gId = do
  withResource pool $ \conn -> do
    mLatest <-
      runBeamPostgres conn $
        runSelectReturningOne $
          select $
            limit_ 1 $
              orderBy_ (\s -> desc_ s.snapshotId) $
                filter_ (\s -> s.gameId ==. val_ gId) (all_ (gameSnapshots cardpgDb))
    case mLatest of
      Nothing -> return ()
      Just latestRec ->
        runBeamPostgres conn $
          runDelete $
            delete (gameSnapshots cardpgDb) (\s -> s.snapshotId ==. val_ latestRec.snapshotId)
