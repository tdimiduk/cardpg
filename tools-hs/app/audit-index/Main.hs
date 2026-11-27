{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}

module Main (main) where

import Control.Monad (forM_)
import Data.List (sort)
import Data.Map.Strict qualified as Map
import Data.Set qualified as Set
import Design.Audit
  ( AuditOptions (..)
  , AuditResult (..)
  , runAudit
  )
import Options.Applicative
  ( Parser
  , execParser
  , fullDesc
  , header
  , help
  , helper
  , info
  , long
  , progDesc
  , switch
  , (<**>)
  )
import System.Directory (getCurrentDirectory)
import System.Exit (exitFailure, exitSuccess)
import System.FilePath (splitDirectories, (</>))

newtype CliArgs = CliArgs
  { fix :: Bool
  }
  deriving stock (Show, Eq)

cliParser :: Parser CliArgs
cliParser =
  CliArgs
    <$> switch
      ( long "fix"
          <> help
            "Automatically register unindexed markdown files and sync aggregated tags, README TOCs, and the keyword glossary."
      )

main :: IO ()
main = do
  args <-
    execParser
      ( info
          (cliParser <**> helper)
          ( fullDesc
              <> progDesc "Audit CardPG design index synchronization."
              <> header "audit-index - CardPG design registry verification"
          )
      )

  cwd <- getCurrentDirectory
  -- Determine repoRoot and designRoot based on cwd
  let inDesign = "design" `elem` splitDirectories cwd
      repoRoot = if inDesign then take (length cwd - length ("/design" :: String)) cwd else cwd
      designRoot = repoRoot </> "design"

  res <-
    runAudit
      AuditOptions
        { fix = args.fix
        , repoRoot = repoRoot
        , designRoot = designRoot
        }

  -- Print Audit Results
  putStrLn "--- Design Index Audit ---\n"

  -- 1. Missing from disk
  if not (Set.null res.missingFromDisk)
    then do
      putStrLn $
        "[MISSING] Files registered in index but missing on disk ("
          ++ show (Set.size res.missingFromDisk)
          ++ "):"
      forM_ (sort (Set.toList res.missingFromDisk)) $ \f ->
        putStrLn $ "  - " ++ f
    else putStrLn "[OK] All index files found on disk."

  -- 2. Untracked in git
  if not (Set.null res.untrackedInGit)
    then do
      putStrLn $
        "[UNTRACKED IN GIT] Files registered in index but not tracked by git ("
          ++ show (Set.size res.untrackedInGit)
          ++ "):"
      forM_ (sort (Set.toList res.untrackedInGit)) $ \f ->
        putStrLn $ "  - " ++ f
      putStrLn "  Run 'git add <file>' to track, or remove from index."
    else putStrLn "[OK] All indexed files are tracked by git."

  -- 3. Unindexed files
  if not (Set.null res.unindexedInRepo)
    then do
      putStrLn $
        "[UNINDEXED] Files in design/ but not registered in index ("
          ++ show (Set.size res.unindexedInRepo)
          ++ "):"
      forM_ (sort (Set.toList res.unindexedInRepo)) $ \f ->
        putStrLn $ "  - " ++ f
    else putStrLn "[OK] All design/ files are indexed."

  -- 3b. Orphan citation sidecars
  if not (Set.null res.orphanSidecars)
    then do
      putStrLn $
        "[ORPHAN SIDECARS] Citation sidecar files lacking a paired .md document ("
          ++ show (Set.size res.orphanSidecars)
          ++ "):"
      forM_ (sort (Set.toList res.orphanSidecars)) $ \f ->
        putStrLn $ "  - " ++ f
    else putStrLn "[OK] All .citations.yaml sidecars are paired with a markdown document."

  -- 4. Tag rollups
  if not (null res.tagErrors)
    then do
      putStrLn $
        "\n[TAG ROLLUP ERRORS] Sub-index aggregated_tags out of date ("
          ++ show (length res.tagErrors)
          ++ "):"
      forM_ res.tagErrors $ \e ->
        putStrLn $ "  - " ++ e
      putStrLn "  Run 'audit-index --fix' to update."
    else putStrLn "[OK] Sub-index aggregated tags verified."

  -- 5. TOC errors
  if not (Map.null res.tocErrors)
    then do
      putStrLn $
        "\n[TOC ERRORS] README tables of contents out of date (" ++ show (Map.size res.tocErrors) ++ "):"
      forM_ (sort (Map.toList res.tocErrors)) $ \(f, e) ->
        putStrLn $ "  - " ++ f ++ ": " ++ e
      putStrLn "  Run 'audit-index --fix' to synchronize README maps."
    else putStrLn "[OK] All directory README tables of contents are up to date."

  -- 6. Keyword Glossary sync
  case res.glossaryError of
    Just err -> do
      putStrLn $ "\n[GLOSSARY ERROR] " ++ err
      putStrLn "  Run 'audit-index --fix' or 'keyword-mod codegen' to synchronize."
    Nothing -> putStrLn "[OK] Keyword glossary and generated Haskell definitions are in sync."

  putStrLn "\n--- Audit Summary ---"
  if res.hasFatalError
    then do
      putStrLn "FAIL: Discrepancies detected. Please correct the errors above."
      exitFailure
    else do
      putStrLn "PASS: Index synchronization checks passed."
      exitSuccess
