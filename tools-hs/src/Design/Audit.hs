{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}

module Design.Audit
  ( AuditOptions (..)
  , AuditResult (..)
  , runAudit
  , getRepoFiles
  ) where

import Control.Exception (SomeException, try)
import Control.Monad (forM)
import Data.List (isSuffixOf)
import Data.Maybe (isJust)
import Data.Set (Set)
import Data.Set qualified as Set
import Design.Glossary
  ( glossaryHaskellRelPath
  , glossaryMarkdownRelPath
  , updateOrVerifyGlossary
  )
import System.Directory
  ( doesDirectoryExist
  , doesFileExist
  , listDirectory
  )
import System.Exit (ExitCode (ExitSuccess))
import System.FilePath ((</>))
import System.Process (CreateProcess (..), proc, readCreateProcessWithExitCode)

data AuditOptions = AuditOptions
  { fix :: Bool
  , repoRoot :: FilePath
  , designRoot :: FilePath
  }
  deriving stock (Show, Eq)

data AuditResult = AuditResult
  { hasFatalError :: Bool
  , orphanSidecars :: Set FilePath
  , glossaryError :: Maybe String
  }
  deriving stock (Show, Eq)

-- | Run git ls-files on design root or fallback to recursive filesystem walk
getRepoFiles :: FilePath -> IO (Set FilePath, Bool)
getRepoFiles designRoot = do
  let gitProc = (proc "git" ["ls-files", "."]){cwd = Just designRoot}
  gitResult <-
    try (readCreateProcessWithExitCode gitProc "")
      :: IO (Either SomeException (ExitCode, String, String))
  case gitResult of
    Right (ExitSuccess, stdoutStr, _) -> do
      let rawLines = lines stdoutStr
          normFiles =
            [ norm
            | line <- rawLines
            , let norm = normaliseRel line
            , not (null norm)
            ]
      existingFiles <- forM normFiles $ \f -> do
        exists <- doesFileExist (designRoot </> f)
        pure [f | exists]
      pure (Set.fromList (concat existingFiles), True)
    _ -> do
      files <- walkDir designRoot ""
      pure (Set.fromList files, False)
  where
    walkDir base relDir = do
      let currentDir = base </> relDir
      entries <- listDirectory currentDir
      let skipDirs = [".git", ".gemini", "node_modules", "__pycache__", "sources"]
      paths <- forM entries $ \e -> do
        if e `elem` skipDirs
          then pure []
          else do
            let full = currentDir </> e
                rel = if null relDir then e else relDir </> e
            isDir <- doesDirectoryExist full
            if isDir
              then walkDir base rel
              else pure [normaliseRel rel]
      pure (concat paths)

    normaliseRel = map (\c -> if c == '\\' then '/' else c)

-- | Core audit runner
runAudit :: AuditOptions -> IO AuditResult
runAudit opts = do
  (repoFiles, _) <- getRepoFiles opts.designRoot

  let isCitationSidecar f = ".citations.yaml" `isSuffixOf` f
      partnerForSidecar f = take (length f - length (".citations.yaml" :: String)) f ++ ".md"
      (sidecarFiles, docFiles) = Set.partition isCitationSidecar repoFiles
      orphanSidecars =
        Set.filter (\sc -> partnerForSidecar sc `Set.notMember` docFiles) sidecarFiles

  -- Check Keyword Glossary sync
  let mdGlossaryPath = opts.designRoot </> glossaryMarkdownRelPath
      hsGlossaryPath = opts.repoRoot </> glossaryHaskellRelPath
  (glossaryRes, _) <- updateOrVerifyGlossary mdGlossaryPath hsGlossaryPath opts.fix
  let glossaryErr = case glossaryRes of
        Left err -> Just err
        Right () -> Nothing

  let hasFatal = not (Set.null orphanSidecars) || isJust glossaryErr

  pure
    AuditResult
      { hasFatalError = hasFatal
      , orphanSidecars = orphanSidecars
      , glossaryError = glossaryErr
      }
