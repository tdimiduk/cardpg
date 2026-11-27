{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}

module Main (main) where

import Control.Monad (forM_)
import Data.List (sort)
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
            "Automatically synchronize the generated keyword glossary."
      )

main :: IO ()
main = do
  args <-
    execParser
      ( info
          (cliParser <**> helper)
          ( fullDesc
              <> progDesc "Audit CardPG design consistency (citation sidecar pairing and keyword glossary sync)."
              <> header "audit-index - CardPG design consistency verification"
          )
      )

  cwd <- getCurrentDirectory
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

  putStrLn "--- Design Consistency Audit ---\n"

  if not (Set.null res.orphanSidecars)
    then do
      putStrLn $
        "[ORPHAN SIDECARS] Citation sidecar files lacking a paired .md document ("
          ++ show (Set.size res.orphanSidecars)
          ++ "):"
      forM_ (sort (Set.toList res.orphanSidecars)) $ \f ->
        putStrLn $ "  - " ++ f
    else putStrLn "[OK] All .citations.yaml sidecars are paired with a markdown document."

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
      putStrLn "PASS: Design consistency checks passed."
      exitSuccess
