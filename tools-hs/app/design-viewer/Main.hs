{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}

module Main (main) where

import Data.Maybe (fromMaybe)
import Data.Text qualified as T
import Design.Viewer (ViewerConfig (..), runViewerServer)
import Options.Applicative
  ( Parser
  , auto
  , execParser
  , fullDesc
  , header
  , help
  , helper
  , info
  , long
  , metavar
  , option
  , optional
  , progDesc
  , short
  , strOption
  , switch
  , value
  , (<**>)
  )
import System.Directory (doesDirectoryExist, doesFileExist, getCurrentDirectory)
import System.Environment (lookupEnv)
import System.FilePath (takeDirectory, (</>))

data CliArgs = CliArgs
  { port :: !Int
  , reviewer :: !(Maybe String)
  , repoRoot :: !(Maybe FilePath)
  , noOpen :: !Bool
  }
  deriving stock (Show, Eq)

cliParser :: Parser CliArgs
cliParser =
  CliArgs
    <$> option
      auto
      ( long "port"
          <> short 'p'
          <> metavar "PORT"
          <> value 8787
          <> help "Port to bind the local viewer server on (default: 8787)"
      )
    <*> optional
      ( strOption
          ( long "user"
              <> short 'u'
              <> metavar "NAME"
              <> help "Reviewer name recorded when vetting citations (defaults to $USER)"
          )
      )
    <*> optional
      ( strOption
          ( long "root"
              <> metavar "DIR"
              <> help "Repository root directory (auto-detected if omitted)"
          )
      )
    <*> switch
      ( long "no-open"
          <> help "Do not automatically open the viewer in a web browser"
      )

findRepoRoot :: IO FilePath
findRepoRoot = do
  cwd <- getCurrentDirectory
  let isRoot d = do
        hasGit <- doesDirectoryExist (d </> ".git")
        hasCabal <- doesFileExist (d </> "cabal.project")
        pure (hasGit || hasCabal)
      walk d = do
        found <- isRoot d
        if found
          then pure d
          else do
            let parent = takeDirectory d
            if parent == d then pure cwd else walk parent
  walk cwd

main :: IO ()
main = do
  args <-
    execParser
      ( info
          (cliParser <**> helper)
          ( fullDesc
              <> progDesc "Local web viewer for CardPG design docs, GFM tables, and sidecar citations."
              <> header "design-viewer - CardPG design document web viewer"
          )
      )
  root <- maybe findRepoRoot pure args.repoRoot
  envUser <- lookupEnv "USER"
  let reviewer = T.pack (fromMaybe "human" (args.reviewer <|> envUser))
  runViewerServer
    ViewerConfig
      { repoRoot = root
      , port = args.port
      , reviewerName = reviewer
      , autoOpen = not args.noOpen
      }
  where
    (<|>) :: Maybe a -> Maybe a -> Maybe a
    Just x <|> _ = Just x
    Nothing <|> y = y
