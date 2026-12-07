{-# LANGUAGE OverloadedStrings #-}

module Design.Formatter
  ( runFormatter
  ) where

import System.Directory (findExecutable)
import System.Process (readProcessWithExitCode)

-- | Run oxfmt --write on given files if available (direct binary or via pre-commit fallback)
runFormatter :: [FilePath] -> IO ()
runFormatter [] = pure ()
runFormatter files = do
  mOxfmt <- findExecutable "oxfmt"
  case mOxfmt of
    Just bin -> do
      _ <- readProcessWithExitCode bin ("--write" : files) ""
      pure ()
    Nothing -> do
      mPreCommit <- findExecutable "pre-commit"
      case mPreCommit of
        Just bin -> do
          _ <- readProcessWithExitCode bin (["run", "oxfmt", "--files"] ++ files) ""
          pure ()
        Nothing -> pure ()
