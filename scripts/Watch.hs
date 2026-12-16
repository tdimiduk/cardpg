module Main where

import Control.Concurrent (threadDelay)
import qualified Control.Exception as E
import Control.Monad (forM, forM_, void)
import Data.Maybe (catMaybes, fromMaybe)
import Data.Time.Clock (UTCTime)
import System.Directory
  ( doesDirectoryExist
  , getCurrentDirectory
  , getModificationTime
  , listDirectory
  )
import System.Environment (getArgs, lookupEnv, setEnv)
import System.Exit (ExitCode (..))
import System.FilePath (isAbsolute, (</>))
import System.IO (hGetContents')
import System.IO.Error (catchIOError)
import System.Process
  ( ProcessHandle
  , StdStream (CreatePipe)
  , createProcess
  , getProcessExitCode
  , proc
  , rawSystem
  , std_out
  , terminateProcess
  , waitForProcess
  , withCreateProcess
  )

pollIntervalMicros :: Int
pollIntervalMicros = 2000000 -- 2 seconds

sharedWatchedPaths :: [FilePath]
sharedWatchedPaths =
  [ "core/src"
  , "api/src"
  , "core/core.cabal"
  , "api/api.cabal"
  ]

clientWatchedPaths :: [FilePath]
clientWatchedPaths =
  [ "client/src"
  , "client/client.cabal"
  , "reflex-atomic-css/src"
  , "reflex-atomic-css/reflex-atomic-css.cabal"
  , "design/rules"
  ]
    ++ sharedWatchedPaths

serverWatchedPaths :: [FilePath]
serverWatchedPaths =
  [ "server/src"
  , "server/app"
  , "server/server.cabal"
  ]
    ++ sharedWatchedPaths

main :: IO ()
main = do
  args <- getArgs
  case args of
    ["client"] -> watchClient
    ["server"] -> watchServer
    _ -> putStrLn "Usage: runghc Watch.hs {client|server}"

watchClient :: IO ()
watchClient = runWithRetry action clientWatchedPaths
  where
    action = do
      putStrLn "Starting ghciwatch for client..."
      cssLock <- fromMaybe "/tmp/cardpg-css.lock" <$> lookupEnv "CARDPG_CSS_LOCK"
      runWatch (Client cssLock)

watchServer :: IO ()
watchServer = do
  root <- getCurrentDirectory
  ensureAbsolutePathEnv root "CARDPG_CARDS_DIR" "data/cards"
  ensureAbsolutePathEnv root "CARDPG_SCENARIO_FILE" "data/scenarios/starter.yaml"
  useCompiled <- lookupEnv "CARDPG_USE_COMPILED_SERVER"
  if useCompiled == Just "1"
    then watchCompiledServer serverWatchedPaths
    else watchGhciwatchServer

watchGhciwatchServer :: IO ()
watchGhciwatchServer = runWithRetry (runWatch Server) serverWatchedPaths

watchCompiledServer :: [FilePath] -> IO ()
watchCompiledServer watched = monitorPaths watched >>= loop
  where
    loop lastTime = do
      binOutcome <- resolveServerBin
      case binOutcome of
        Right serverBinPath -> do
          putStrLn $ "Running server binary at: " ++ serverBinPath
          (_, _, _, ph) <- createProcess (proc serverBinPath [])
          monitorCompiledServer watched ph lastTime >>= loop
        Left errMsg ->
          waitAfterError watched errMsg "Waiting for file changes to rebuild..." lastTime >>= loop

monitorCompiledServer :: [FilePath] -> ProcessHandle -> Maybe UTCTime -> IO (Maybe UTCTime)
monitorCompiledServer watched ph lastTime = do
  threadDelay pollIntervalMicros
  mExitCode <- getProcessExitCode ph
  case mExitCode of
    Just exitCode -> do
      putStrLn $ "Server process exited with code: " ++ show exitCode
      monitorPaths watched
    Nothing -> do
      newTime <- monitorPaths watched
      if newTime > lastTime
        then do
          printBanner
            [ "WARNING: Backend/shared source files changed in compiled server dev mode!"
            , "Terminating server to rebuild..."
            ]
          terminateProcess ph
          _ <- waitForProcess ph
          return newTime
        else monitorCompiledServer watched ph lastTime

runWithRetry :: IO ExitCode -> [FilePath] -> IO ()
runWithRetry action watched = monitorPaths watched >>= loop
  where
    loop lastTime = do
      outcome <- runAction "Process" action
      case outcome of
        Right () -> return ()
        Left errMsg ->
          waitAfterError watched errMsg "Waiting for file changes to retry..." lastTime >>= loop

runAction :: String -> IO ExitCode -> IO (Either String ())
runAction label action = do
  result <- E.try action :: IO (Either E.IOException ExitCode)
  case result of
    Right ExitSuccess -> return (Right ())
    Right (ExitFailure code)
      | isSignalExit code -> E.throwIO (ExitFailure code)
      | otherwise ->
          return (Left $ "ERROR: " ++ label ++ " failed with exit code " ++ show code)
    Left err ->
      return (Left $ "ERROR: " ++ label ++ " failed with IO exception: " ++ show err)

isSignalExit :: Int -> Bool
isSignalExit code = code < 0 || code == 130 || code == 143

waitAfterError :: [FilePath] -> String -> String -> Maybe UTCTime -> IO (Maybe UTCTime)
waitAfterError watched errMsg waitMsg lastTime = do
  printBanner [errMsg, waitMsg]
  waitForChange watched lastTime

waitForChange :: [FilePath] -> Maybe UTCTime -> IO (Maybe UTCTime)
waitForChange watched lastTime = do
  threadDelay pollIntervalMicros
  newTime <- monitorPaths watched
  if newTime > lastTime
    then do
      putStrLn "File change detected! Retrying..."
      return newTime
    else waitForChange watched lastTime

printBanner :: [String] -> IO ()
printBanner msgLines = do
  putStrLn ""
  putStrLn separator
  mapM_ putStrLn msgLines
  putStrLn separator
  putStrLn ""
  where
    separator = replicate 73 '='

resolveServerBin :: IO (Either String FilePath)
resolveServerBin = do
  result <- E.try runHsRun :: IO (Either E.IOException (ExitCode, String))
  case result of
    Right (ExitSuccess, out) ->
      case lines out of
        (p : _) | not (null p) -> return (Right p)
        _ -> return (Left "ERROR: hs-run --print-path server returned an empty path")
    Right (ExitFailure code, _)
      | isSignalExit code -> E.throwIO (ExitFailure code)
      | otherwise ->
          return (Left $ "ERROR: Server build failed with exit code " ++ show code)
    Left err ->
      return (Left $ "ERROR: Failed to run hs-run: " ++ show err)
  where
    runHsRun =
      withCreateProcess (proc "hs-run" ["--print-path", "server"]){std_out = CreatePipe} $ \_ mOut _ ph -> do
        out <- maybe (return "") hGetContents' mOut
        exitCode <- waitForProcess ph
        return (exitCode, out)

ensureAbsolutePathEnv :: FilePath -> String -> FilePath -> IO ()
ensureAbsolutePathEnv root varName defaultRelPath = do
  mVal <- lookupEnv varName
  let resolved = case mVal of
        Just p | isAbsolute p -> p
        Just p -> root </> p
        Nothing -> root </> defaultRelPath
  setEnv varName resolved

data Mode = Client FilePath | Server

cleanupLingering :: Mode -> IO ()
cleanupLingering mode = do
  let patterns = case mode of
        Client _ -> ["Frontend.Devel.devMain", "client-0.1.0.0-inplace"]
        Server -> ["server-devel"]
  forM_ patterns $ \p ->
    catchIOError (void $ rawSystem "pkill" ["-15", "-f", p]) (\_ -> return ())

runWatch :: Mode -> IO ExitCode
runWatch mode = do
  cleanupLingering mode
  rawSystem "ghciwatch" (getGhciWatchArgs mode) `E.finally` cleanupLingering mode

getGhciWatchArgs :: Mode -> [String]
getGhciWatchArgs mode =
  case mode of
    Client cssLock ->
      mkArgs "client" "lib:client" "Frontend.Devel.devMain" ["client/static"]
        ++ [ "--reload-glob"
           , "client/static/*.json"
           , "--after-reload-shell"
           , "flock " ++ cssLock ++ " true"
           ]
    Server -> mkArgs "server" "exe:server-devel" "Main.main" ["server/app"]
  where
    mkArgs folder component mainModule extraWatches =
      [ "--command"
      , "cabal repl --disable-multi-repl " <> component
      , "--test-ghci"
      , mainModule
      , "--restart-glob"
      , folder <> "/" <> folder <> ".cabal"
      , "--watch"
      , folder <> "/src"
      ]
        ++ flagArgs "--watch" extraWatches
        ++ commonArgs

    commonArgs =
      flagArgs
        "--restart-glob"
        [ "core/core.cabal"
        , "api/api.cabal"
        , "reflex-atomic-css/reflex-atomic-css.cabal"
        ]
        ++ flagArgs
          "--watch"
          [ "core/src"
          , "api/src"
          , "reflex-atomic-css/src"
          ]

flagArgs :: String -> [String] -> [String]
flagArgs flag = concatMap (\v -> [flag, v])

safeMaximum :: (Ord a) => [a] -> Maybe a
safeMaximum [] = Nothing
safeMaximum xs = Just (maximum xs)

getRecursiveModificationTime :: FilePath -> IO (Maybe UTCTime)
getRecursiveModificationTime path = do
  isDir <- doesDirectoryExist path
  if isDir
    then do
      contents <- catchIOError (listDirectory path) (\_ -> return [])
      times <- forM contents $ \name -> getRecursiveModificationTime (path </> name)
      return $ safeMaximum (catMaybes times)
    else catchIOError (Just <$> getModificationTime path) (\_ -> return Nothing)

monitorPaths :: [FilePath] -> IO (Maybe UTCTime)
monitorPaths paths = do
  times <- mapM getRecursiveModificationTime paths
  return $ safeMaximum (catMaybes times)
