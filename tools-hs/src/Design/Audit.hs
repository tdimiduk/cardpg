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
import Control.Monad (forM, unless)
import Data.Char (toUpper)
import Data.List (isPrefixOf, isSuffixOf, sort)
import Data.Map.Strict (Map)
import Data.Map.Strict qualified as Map
import Data.Maybe (catMaybes, fromMaybe, isJust)
import Data.Set (Set)
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as T
import Data.Text.IO qualified as TIO
import Design.Glossary
  ( glossaryHaskellRelPath
  , glossaryMarkdownRelPath
  , updateOrVerifyGlossary
  )
import Design.Index
  ( IndexData (..)
  , insertEntryIntoIndex
  , loadAllIndexData
  , resolveIndexTarget
  , syncAggregatedTags
  )
import Design.TOC
  ( extractMarkdownTitle
  , generateArchiveToc
  , generateIterationToc
  , generateResearchToc
  , generateRootToc
  , updateOrVerifyReadmeToc
  )
import Design.Types
import System.Directory
  ( doesDirectoryExist
  , doesFileExist
  , listDirectory
  )
import System.Exit (ExitCode (ExitSuccess), exitFailure)
import System.FilePath
  ( makeRelative
  , splitDirectories
  , takeBaseName
  , takeFileName
  , (</>)
  )
import System.Process (CreateProcess (..), proc, readCreateProcessWithExitCode)

data AuditOptions = AuditOptions
  { fix :: Bool
  , repoRoot :: FilePath
  , designRoot :: FilePath
  }
  deriving stock (Show, Eq)

data AuditResult = AuditResult
  { hasFatalError :: Bool
  , missingFromDisk :: Set FilePath
  , untrackedInGit :: Set FilePath
  , unindexedInRepo :: Set FilePath
  , orphanSidecars :: Set FilePath
  , tagErrors :: [String]
  , tocErrors :: Map FilePath String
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
            , norm /= "index.yaml"
            , not ("/index.yaml" `isSuffixOf` norm)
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
              else do
                let norm = normaliseRel rel
                if norm == "index.yaml" || "/index.yaml" `isSuffixOf` norm
                  then pure []
                  else pure [norm]
      pure (concat paths)

    normaliseRel = map (\c -> if c == '\\' then '/' else c)

-- | Core audit runner
runAudit :: AuditOptions -> IO AuditResult
runAudit opts = do
  let rootIndexAbs = opts.designRoot </> "index.yaml"
  indexExists <- doesFileExist rootIndexAbs
  unless indexExists $ do
    putStrLn $ "Error: index.yaml not found at " ++ rootIndexAbs
    exitFailure

  initIdxData <- loadAllIndexData opts.designRoot rootIndexAbs
  (initRepoFiles, isGit) <- getRepoFiles opts.designRoot

  let getMissingFromDisk idxFiles missingIdxs =
        let fromIdx = Set.toList idxFiles
         in do
              missingFiles <- forM fromIdx $ \f -> do
                isFile <- doesFileExist (opts.designRoot </> f)
                isDir <- doesDirectoryExist (opts.designRoot </> f)
                pure [f | not (isFile || isDir)]
              let relMissingIdxs = map (normaliseRel . makeRelative opts.designRoot) missingIdxs
              pure $ Set.fromList (concat missingFiles ++ relMissingIdxs)

      getIndexFilesInDesign =
        Set.filter
          ( \f ->
              not (".." `isPrefixOf` f)
                && not ("/" `isPrefixOf` f)
                && not ("index.yaml" `isSuffixOf` f)
                && not ("http://" `isPrefixOf` f)
                && not ("https://" `isPrefixOf` f)
          )

  initMissingFromDisk <- getMissingFromDisk initIdxData.allFiles initIdxData.missingIndexes
  let isCitationSidecar f = ".citations.yaml" `isSuffixOf` f
      partnerForSidecar f = take (length f - length (".citations.yaml" :: String)) f ++ ".md"
      initIndexInDesign = getIndexFilesInDesign initIdxData.allFiles
      initDocFiles = Set.filter (not . isCitationSidecar) initRepoFiles
      initUnindexed = Set.difference initDocFiles initIndexInDesign

  -- 1. If fix is requested, auto-index unindexed files
  (_idxData, repoFiles, indexInDesign, unindexedInRepo, missingFromDisk) <-
    if opts.fix && not (Set.null initUnindexed)
      then do
        putStrLn $ "--- Auto-indexing " ++ show (Set.size initUnindexed) ++ " unindexed file(s) ---\n"
        fixedCount <- autoIndexFiles opts.designRoot (Set.toList initUnindexed)
        if fixedCount > 0
          then do
            reloaded <- loadAllIndexData opts.designRoot rootIndexAbs
            (reloadedRepo, _) <- getRepoFiles opts.designRoot
            reMissing <- getMissingFromDisk reloaded.allFiles reloaded.missingIndexes
            let reIndexInDesign = getIndexFilesInDesign reloaded.allFiles
                reDocFiles = Set.filter (not . isCitationSidecar) reloadedRepo
                reUnindexed = Set.difference reDocFiles reIndexInDesign
            pure (reloaded, reloadedRepo, reIndexInDesign, reUnindexed, reMissing)
          else pure (initIdxData, initRepoFiles, initIndexInDesign, initUnindexed, initMissingFromDisk)
      else pure (initIdxData, initRepoFiles, initIndexInDesign, initUnindexed, initMissingFromDisk)

  let (sidecarFiles, docFiles) = Set.partition isCitationSidecar repoFiles
      orphanSidecars =
        Set.filter (\sc -> partnerForSidecar sc `Set.notMember` docFiles) sidecarFiles
      untrackedInGit =
        if isGit
          then Set.difference (Set.difference indexInDesign repoFiles) missingFromDisk
          else Set.empty

  -- 2. Audit and optionally sync aggregated tags
  (tagErrs, _) <- syncAggregatedTags opts.designRoot rootIndexAbs opts.fix

  -- 3. Audit and optionally update README tables of contents
  let tocGenerators =
        [ ("README.md", generateRootToc)
        , ("iteration/README.md", generateIterationToc)
        , ("research/README.md", generateResearchToc)
        , ("archive/README.md", generateArchiveToc)
        ]
  tocResults <- forM tocGenerators $ \(relReadme, genFn) -> do
    let readmeAbs = opts.designRoot </> relReadme
    body <- genFn opts.designRoot
    (verifyRes, _) <- updateOrVerifyReadmeToc readmeAbs body opts.fix
    case verifyRes of
      Left err -> pure (Just (relReadme, err))
      Right () -> pure Nothing
  let tocErrs = Map.fromList (catMaybes tocResults)

  -- 4. Check Keyword Glossary sync
  let mdGlossaryPath = opts.designRoot </> glossaryMarkdownRelPath
      hsGlossaryPath = opts.repoRoot </> glossaryHaskellRelPath
  (glossaryRes, _) <- updateOrVerifyGlossary mdGlossaryPath hsGlossaryPath opts.fix
  let glossaryErr = case glossaryRes of
        Left err -> Just err
        Right () -> Nothing

  let hasFatal =
        not (Set.null missingFromDisk)
          || not (Set.null untrackedInGit)
          || not (Set.null unindexedInRepo)
          || not (Set.null orphanSidecars)
          || not (null tagErrs)
          || not (Map.null tocErrs)
          || isJust glossaryErr

  pure
    AuditResult
      { hasFatalError = hasFatal
      , missingFromDisk = missingFromDisk
      , untrackedInGit = untrackedInGit
      , unindexedInRepo = unindexedInRepo
      , orphanSidecars = orphanSidecars
      , tagErrors = tagErrs
      , tocErrors = tocErrs
      , glossaryError = glossaryErr
      }
  where
    normaliseRel = map (\c -> if c == '\\' then '/' else c)

-- | Auto-index list of unindexed files
autoIndexFiles :: FilePath -> [FilePath] -> IO Int
autoIndexFiles designRoot unindexed = do
  results <- forM (sort unindexed) $ \relPath -> do
    if not (".md" `isSuffixOf` relPath)
      then do
        putStrLn $
          "[SKIP] Cannot auto-index non-markdown file '" ++ relPath ++ "'. Manual indexing required."
        pure False
      else do
        let absPath = designRoot </> relPath
        content <- TIO.readFile absPath
        let docType = inferDocTypeFromPath relPath
            title = fromMaybe (humanizeTitle (takeBaseName relPath)) (extractMarkdownTitle content)
            (targetIdxRel, sectionKeys) = resolveIndexTarget relPath docType
            targetIdxAbs = designRoot </> targetIdxRel
            firstPara = extractFirstParagraph content
            purposeText =
              if not (T.null firstPara)
                then firstPara
                else "Documentation and design specifications for " <> title <> "."

            isModule = "rules/modules/" `isPrefixOf` relPath || docType == "module"
            dtTag = if isModule then "doc-type:module" else docTypeCanonicalTag docType
            audienceTag =
              if "rules/" `isPrefixOf` relPath
                then "audience:player-facing"
                else "audience:designer-facing"
            extraGmTag =
              [ "audience:gm-facing"
              | "rules/" `isPrefixOf` relPath
              , "rules/modules/" `isPrefixOf` relPath
                  || "gamemaster" `isPrefixOf` relPath
                  || "gm" `isPrefixOf` relPath
              ]
            allTags = [dtTag, audienceTag] ++ extraGmTag

            entry =
              IndexItem
                { path = Just relPath
                , name = Nothing
                , purpose = Just purposeText
                , tags = allTags
                , sourceType = Nothing
                , itemType = Nothing
                , aggregatedTags = Nothing
                , components = Nothing
                , sheets = Nothing
                , rawFields = Map.empty
                }

        insRes <- insertEntryIntoIndex targetIdxAbs sectionKeys entry
        case insRes of
          Left err -> do
            putStrLn $ "[ERROR] Failed to insert '" ++ relPath ++ "' into " ++ targetIdxRel ++ ": " ++ err
            pure False
          Right () -> do
            putStrLn $
              "[FIX] Auto-indexed '"
                ++ relPath
                ++ "' -> "
                ++ targetIdxRel
                ++ " ["
                ++ T.unpack (T.intercalate "." sectionKeys)
                ++ "]"
            pure True
  pure $ length (filter id results)
  where
    inferDocTypeFromPath :: FilePath -> Text
    inferDocTypeFromPath p = case splitDirectories p of
      ("research" : "extractions" : _) -> "extraction"
      ("research" : "synthesis" : _) ->
        if takeFileName p == "_overview.md" then "overview" else "synthesis"
      ("research" : "consequences" : _) -> "synthesis"
      ("research" : "theory" : "readings" : _) -> "literature-note"
      ("research" : "reports" : _) -> "report"
      ("rules" : _) -> "rules"
      ("iteration" : _) -> "iteration"
      ("philosophy" : _) -> "meta"
      _ -> "iteration"

    humanizeTitle :: String -> Text
    humanizeTitle s =
      let replaced = map (\c -> if c == '-' || c == '_' then ' ' else c) s
          wordsList = words replaced
          cap (c : cs) = toUpper c : cs
          cap [] = []
       in T.pack (unwords (map cap wordsList))

-- | Extract first prose paragraph from markdown content
extractFirstParagraph :: Text -> Text
extractFirstParagraph content =
  let linesList = T.lines content
      isSpecialLine l =
        let s = T.strip l
         in T.isPrefixOf "#" s
              || T.isPrefixOf "|" s
              || T.isPrefixOf "```" s
              || T.isPrefixOf ">" s
              || T.isPrefixOf "**Context Date:" s
              || T.isPrefixOf "**Related Design Brief:" s
      gather [] acc = acc
      gather (l : ls) acc
        | T.null (T.strip l) = if null acc then gather ls [] else acc
        | isSpecialLine l = if null acc then gather ls [] else acc
        | otherwise = gather ls (acc ++ [T.strip l])
      para = T.unwords (gather linesList [])
   in if T.null para
        then ""
        else truncateClean para
  where
    truncateClean :: Text -> Text
    truncateClean txt
      | T.length txt <= 200 = txt
      | otherwise =
          let searchSpan = T.drop 60 (T.take 250 txt)
           in case T.breakOn ". " searchSpan of
                (beforeDot, afterDot)
                  | not (T.null afterDot) ->
                      T.take 60 txt <> beforeDot <> "."
                _ -> T.take 197 txt <> "..."
