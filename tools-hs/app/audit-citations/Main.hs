{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}

module Main (main) where

import Control.Monad (forM, forM_, when)
import Data.List (isSuffixOf, sort)
import Data.Text qualified as T
import Data.Text.IO qualified as TIO
import Design.Citations
  ( CitationAuditOptions (..)
  , CitationFailure (..)
  , CitationFootnote (..)
  , CitationPass (..)
  , DocumentAuditResult (..)
  , auditDocuments
  , isVetted
  , relativePathTo
  )
import Options.Applicative
  ( Parser
  , argument
  , execParser
  , fullDesc
  , header
  , help
  , helper
  , info
  , long
  , many
  , metavar
  , progDesc
  , short
  , str
  , switch
  , (<**>)
  )
import System.Directory
  ( doesDirectoryExist
  , doesFileExist
  , getCurrentDirectory
  , listDirectory
  , makeAbsolute
  )
import System.Exit (exitFailure, exitSuccess)
import System.FilePath (takeDirectory, takeExtension, takeFileName, (</>))
import System.IO (hPutStrLn, stderr)

data CliArgs = CliArgs
  { targets :: [FilePath]
  , scanAll :: Bool
  , verbose :: Bool
  , updateLocators :: Bool
  }
  deriving stock (Show, Eq)

cliParser :: Parser CliArgs
cliParser =
  CliArgs
    <$> many
      ( argument
          str
          ( metavar "TARGETS..."
              <> help
                "Markdown file(s) or directories to audit (defaults to design/research/extractions/, design/research/synthesis/, and design/research/consequences/)"
          )
      )
    <*> switch
      ( long "all"
          <> help
            "Scan design/research/extractions/, design/research/synthesis/, design/research/consequences/, and design/research/theory/readings/"
      )
    <*> switch
      ( long "verbose"
          <> short 'v'
          <> help "Show detailed match locations for passing citations"
      )
    <*> switch
      ( long "update-locators"
          <> short 'u'
          <> help "Automatically update/fill clickable locator links to vault extractions in documents"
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

collectMdRecursive :: FilePath -> IO [FilePath]
collectMdRecursive dir = do
  exists <- doesDirectoryExist dir
  if not exists
    then pure []
    else do
      entries <- sort <$> listDirectory dir
      fmap concat . forM entries $ \e -> do
        let p = dir </> e
        isDir <- doesDirectoryExist p
        if isDir
          then collectMdRecursive p
          else do
            isFile <- doesFileExist p
            pure [p | isFile && takeExtension e == ".md"]

main :: IO ()
main = do
  args <-
    execParser
      ( info
          (cliParser <**> helper)
          ( fullDesc
              <> progDesc
                "Audit CardPG empirical research citations and verify verbatim quotes against source texts."
              <> header "audit-citations - CardPG empirical citation verifier"
          )
      )

  repoRoot <- findRepoRoot
  let sourcesRoot = repoRoot </> "design" </> "research" </> "sources"

  targetFiles <-
    if not (null args.targets)
      then fmap concat . forM args.targets $ \t -> do
        absT <- makeAbsolute t
        isFile <- doesFileExist absT
        isDir <- doesDirectoryExist absT
        if isFile && ".md" `isSuffixOf` absT
          then pure [absT]
          else
            if isDir
              then collectMdRecursive absT
              else do
                hPutStrLn stderr $
                  "Warning: Target '" ++ t ++ "' does not exist or is not a markdown file/dir."
                pure []
      else
        if args.scanAll
          then do
            extr <- collectMdRecursive (repoRoot </> "design" </> "research" </> "extractions")
            synth <- collectMdRecursive (repoRoot </> "design" </> "research" </> "synthesis")
            conseq <- collectMdRecursive (repoRoot </> "design" </> "research" </> "consequences")
            theory <- collectMdRecursive (repoRoot </> "design" </> "research" </> "theory" </> "readings")
            pure (extr ++ synth ++ conseq ++ theory)
          else do
            extr <- collectMdRecursive (repoRoot </> "design" </> "research" </> "extractions")
            synth <- collectMdRecursive (repoRoot </> "design" </> "research" </> "synthesis")
            conseq <- collectMdRecursive (repoRoot </> "design" </> "research" </> "consequences")
            pure (extr ++ synth ++ conseq)

  when (null targetFiles) $ do
    putStrLn "No markdown files found to audit."
    exitSuccess

  putStrLn "================================================================================"
  putStrLn " CardPG Empirical Citation Verifier & Quote Auditor"
  putStrLn "================================================================================"
  putStrLn $ "Auditing " ++ show (length targetFiles) ++ " document(s)...\n"

  let opts =
        CitationAuditOptions
          { repoRoot = repoRoot
          , sourcesRoot = sourcesRoot
          , updateLocators = args.updateLocators
          }

  results <- auditDocuments opts targetFiles
  let activeResults =
        filter (\r -> r.structuredCitations > 0 || r.failed > 0 || not (null r.failures)) results

  forM_ activeResults $ \res -> do
    putStrLn $ "--- " ++ res.relFile ++ " ---"
    putStrLn $
      "    Structured Citations: "
        ++ show res.structuredCitations
        ++ " | Passed: "
        ++ show res.passed
        ++ " | Failed: "
        ++ show res.failed
    putStrLn $
      "    Vetting Status: "
        ++ show res.vetted
        ++ " human-vetted, "
        ++ show res.unverified
        ++ " unverified"

    when (args.updateLocators && res.locatorUpdatesWritten > 0) $
      putStrLn $
        "    [UPDATED] Wrote "
          ++ show res.locatorUpdatesWritten
          ++ " clickable locator link(s) to disk."

    when args.verbose $
      forM_ res.passes $ \p -> do
        let fn = p.footnote
            vBadge = if isVetted fn then "[VETTED]" else "[UNVERIFIED]"
            lineStr = maybe "" (\s -> ":" ++ show s) p.startLine
            relSource = relativePathTo repoRoot p.sourcePath
        TIO.putStrLn $
          "    [PASS] [^"
            <> fn.footnoteId
            <> "] "
            <> vBadge
            <> " -> "
            <> T.pack relSource
            <> T.pack lineStr
        forM_ fn.locator $ \loc ->
          TIO.putStrLn $ "           Locator: " <> loc
        when (p.needsLocatorUpdate && not args.updateLocators) $
          TIO.putStrLn $
            "           Auto-Link: " <> p.targetLocator
        forM_ fn.quote $ \qt ->
          TIO.putStrLn $ "           Quote: \"" <> qt <> "\""

    forM_ res.failures $ \f -> do
      let fn = f.footnote
          locPrefix =
            if ".citations.yaml" `isSuffixOf` fn.docPath
              then T.pack (takeFileName fn.docPath) <> ":"
              else ""
      TIO.putStrLn $
        "    [FAIL] [^"
          <> fn.footnoteId
          <> "] ("
          <> locPrefix
          <> "line "
          <> T.pack (show fn.lineNum)
          <> "): "
          <> f.errorMsg
      forM_ fn.source $ \src ->
        TIO.putStrLn $ "           Source: " <> src
      forM_ fn.quote $ \qt ->
        TIO.putStrLn $ "           Quote: \"" <> qt <> "\""

    putStrLn ""

  let totalCitations = sum (map (.structuredCitations) activeResults)
      totalPassed = sum (map (.passed) activeResults)
      totalFailed = sum (map (.failed) activeResults)
      totalVetted = sum (map (.vetted) activeResults)
      totalUnverified = sum (map (.unverified) activeResults)
      totalUpdatesNeeded = sum (map (.locatorUpdatesNeeded) activeResults)
      totalUpdatesWritten = sum (map (.locatorUpdatesWritten) activeResults)

  putStrLn "================================================================================"
  putStrLn " Citation Audit Summary"
  putStrLn "================================================================================"
  putStrLn $ "Total Structured Citations Audited: " ++ show totalCitations
  putStrLn $ "  Passed Verbatim Check:            " ++ show totalPassed
  putStrLn $ "  Failed Verbatim Check:            " ++ show totalFailed
  putStrLn $
    "  Status:                           "
      ++ show totalVetted
      ++ " human-vetted | "
      ++ show totalUnverified
      ++ " unverified"
  putStrLn "================================================================================"

  if totalUpdatesWritten > 0
    then
      putStrLn $
        "\nSuccessfully wrote " ++ show totalUpdatesWritten ++ " clickable locator link(s) to disk."
    else when (totalUpdatesNeeded > 0 && not args.updateLocators) $ do
      putStrLn $
        "\nTip: "
          ++ show totalUpdatesNeeded
          ++ " locator(s) can be automatically updated with clickable vault line links."
      putStrLn "     Run './scripts/audit-citations -u' to update documents on disk."

  if totalFailed > 0
    then do
      hPutStrLn stderr $ "\nAudit failed with " ++ show totalFailed ++ " citation error(s)."
      exitFailure
    else do
      putStrLn "\nAll structured citation quotes successfully verified against source vault!"
      exitSuccess
