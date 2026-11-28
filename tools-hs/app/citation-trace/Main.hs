{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}

module Main (main) where

import Control.Monad (when)
import Data.Text (Text)
import Data.Text.IO qualified as TIO
import Design.CitationTrace
  ( PlanOptions (..)
  , TraceOptions (..)
  , planDocumentBuckets
  , renderManifest
  , renderPlan
  , renderSlices
  , traceCitations
  )
import Design.Citations (relativePathTo)
import Options.Applicative
  ( Parser
  , argument
  , auto
  , execParser
  , fullDesc
  , header
  , help
  , helper
  , info
  , long
  , many
  , metavar
  , option
  , optional
  , progDesc
  , showDefault
  , str
  , strOption
  , switch
  , value
  , (<**>)
  )
import System.Directory
  ( createDirectoryIfMissing
  , doesDirectoryExist
  , doesFileExist
  , getCurrentDirectory
  , makeAbsolute
  )
import System.Exit (exitFailure, exitSuccess)
import System.FilePath (takeDirectory, (</>))
import System.IO (hPutStrLn, stderr)

data CliArgs = CliArgs
  { target :: !FilePath
  , citeIds :: ![Text]
  , planMode :: !Bool
  , maxBucket :: !Int
  , excludeVetted :: !Bool
  , excludeGaps :: !Bool
  , padLines :: !Int
  , writeSlices :: !(Maybe FilePath)
  }
  deriving stock (Show, Eq)

cliParser :: Parser CliArgs
cliParser =
  CliArgs
    <$> argument
      str
      ( metavar "TARGET_MD"
          <> help "Target Markdown document (must have a paired .citations.yaml sidecar)"
      )
    <*> many
      ( argument
          str
          ( metavar "CITE_IDS..."
              <> help "Citation [^id] keys to trace (omit when using --plan)"
          )
      )
    <*> switch
      ( long "plan"
          <> help "Group target citations by shared source into bounded audit buckets"
      )
    <*> option
      auto
      ( long "max-bucket"
          <> value 4
          <> showDefault
          <> metavar "N"
          <> help "Maximum citations per audit bucket (with --plan)"
      )
    <*> switch
      ( long "exclude-vetted"
          <> help "Skip human-vetted citations when planning buckets (with --plan)"
      )
    <*> switch
      ( long "exclude-gaps"
          <> help "Skip citations whose key or enclosing heading marks empirical gaps (with --plan)"
      )
    <*> option
      auto
      ( long "pad"
          <> value 40
          <> showDefault
          <> metavar "N"
          <> help "Lines of surrounding context padding before/after each #L anchor"
      )
    <*> optional
      ( strOption
          ( long "write-slices"
              <> metavar "SCRATCH_PATH"
              <> help "Write numbered primary-source context slices to SCRATCH_PATH (keeps stdout compact)"
          )
      )

-- | Locate repository root by walking up towards cabal.project or .git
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
              <> progDesc
                "Plan shared-source citation audit buckets or trace 1-hop/2-hop citation pointers into primary vaulted sources."
              <> header "citation-trace - CardPG empirical citation pointer resolver"
          )
      )

  when (args.planMode && not (null args.citeIds)) $ do
    hPutStrLn stderr "Error: --plan cannot be combined with explicit citation IDs."
    exitFailure

  when (not args.planMode && null args.citeIds) $ do
    hPutStrLn
      stderr
      "Error: Provide one or more citation IDs to trace, or pass --plan to generate audit buckets."
    exitFailure

  repoRoot <- findRepoRoot
  absTarget <- makeAbsolute args.target
  let sourcesRoot = repoRoot </> "design" </> "research" </> "sources"
      relTarget = relativePathTo repoRoot absTarget

  if args.planMode
    then do
      let planOpts =
            PlanOptions
              { maxBucket = args.maxBucket
              , excludeVetted = args.excludeVetted
              , excludeGaps = args.excludeGaps
              }
      eBuckets <- planDocumentBuckets repoRoot absTarget planOpts
      case eBuckets of
        Left err -> do
          TIO.hPutStrLn stderr ("Error: " <> err)
          exitFailure
        Right buckets -> do
          TIO.putStr (renderPlan relTarget planOpts buckets)
          exitSuccess
    else do
      let traceOpts =
            TraceOptions
              { repoRoot = repoRoot
              , sourcesRoot = sourcesRoot
              , padLines = args.padLines
              }
      eResolutions <- traceCitations traceOpts absTarget args.citeIds
      case eResolutions of
        Left err -> do
          TIO.hPutStrLn stderr ("Error: " <> err)
          exitFailure
        Right resolutions -> do
          TIO.putStr (renderManifest repoRoot absTarget args.padLines resolutions)
          case args.writeSlices of
            Nothing -> pure ()
            Just slicePath -> do
              absSlice <- makeAbsolute slicePath
              createDirectoryIfMissing True (takeDirectory absSlice)
              slicesTxt <- renderSlices relTarget args.padLines resolutions
              TIO.writeFile absSlice slicesTxt
              hPutStrLn stderr ("Wrote primary-source context slices to " ++ slicePath)
          exitSuccess
