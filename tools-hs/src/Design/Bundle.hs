{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}

module Design.Bundle
  ( AuthorityTier (..)
  , authorityTierTitle
  , displayPath
  , classifyAuthority
  , FileBundleEntry (..)
  , BundleConfig (..)
  , BundleSummary (..)
  , computeDynamicFence
  , maxConsecutiveBackticks
  , extensionToLang
  , buildFileBundleEntry
  , renderBundle
  , createBundle
  ) where

import Data.List (isPrefixOf, isSuffixOf)
import Data.Text (Text)
import Data.Text qualified as T
import Data.Text.IO qualified as TIO
import System.Directory (createDirectoryIfMissing, doesFileExist)
import System.FilePath (normalise, takeDirectory, takeExtension, (</>))

-- | Path-derived role / authority tier for bundled CardPG documents
data AuthorityTier
  = CanonicalRule
  | DesignPhilosophy
  | SystemDesignStandard
  | CanonicalMathBaseline
  | ActiveIteration
  | EmpiricalResearch
  | CanonicalCardYaml
  | EngineHaskellAst
  | ArchivedDeprecated
  | ProjectDocument
  deriving stock (Show, Eq, Ord)

-- | Concise human-readable role label
authorityTierTitle :: AuthorityTier -> Text
authorityTierTitle CanonicalRule = "Canonical Rule"
authorityTierTitle DesignPhilosophy = "Design Philosophy"
authorityTierTitle SystemDesignStandard = "Design Standard"
authorityTierTitle CanonicalMathBaseline = "Math Baseline"
authorityTierTitle ActiveIteration = "Active Iteration / Draft — Not Yet Law"
authorityTierTitle EmpiricalResearch = "Empirical Research"
authorityTierTitle CanonicalCardYaml = "Card Data"
authorityTierTitle EngineHaskellAst = "Engine Code"
authorityTierTitle ArchivedDeprecated = "Archived / Deprecated"
authorityTierTitle ProjectDocument = "Project Document"

-- | Clean and normalize path separators to forward slashes
cleanPath :: FilePath -> FilePath
cleanPath p =
  let norm = map (\c -> if c == '\\' then '/' else c) (normalise p)
   in case norm of
        '.' : '/' : rest -> rest
        '/' : rest -> rest
        other -> other

-- | Strip leading "design/" prefix for display; keep non-design paths qualified
displayPath :: FilePath -> FilePath
displayPath rawPath =
  let p = cleanPath rawPath
   in maybe p T.unpack (T.stripPrefix "design/" (T.pack p))

-- | Classify a document's role purely from its repository-relative path
classifyAuthority :: FilePath -> AuthorityTier
classifyAuthority rawPath =
  let p = cleanPath rawPath
   in if
        | ".outdated" `isSuffixOf` p
            || "design/archive/" `isPrefixOf` p
            || "archive/" `isPrefixOf` p ->
            ArchivedDeprecated
        | "design/rules/" `isPrefixOf` p || "rules/" `isPrefixOf` p ->
            CanonicalRule
        | "design/philosophy/" `isPrefixOf` p || "philosophy/" `isPrefixOf` p ->
            DesignPhilosophy
        | "design/.agent/standards/" `isPrefixOf` p
            || ".agent/standards/" `isPrefixOf` p
            || "standards/" `isPrefixOf` p ->
            SystemDesignStandard
        | p == "data/math-baseline.md" || p == "math-baseline.md" ->
            CanonicalMathBaseline
        | "design/iteration/" `isPrefixOf` p || "iteration/" `isPrefixOf` p ->
            ActiveIteration
        | "design/research/" `isPrefixOf` p || "research/" `isPrefixOf` p ->
            EmpiricalResearch
        | "data/cards/" `isPrefixOf` p || "cards/" `isPrefixOf` p ->
            CanonicalCardYaml
        | "core/src/" `isPrefixOf` p || "core/" `isPrefixOf` p ->
            EngineHaskellAst
        | otherwise ->
            ProjectDocument

-- | Find maximum consecutive backtick count in document text
maxConsecutiveBackticks :: Text -> Int
maxConsecutiveBackticks txt =
  let runs = filter (\g -> not (T.null g) && T.head g == '`') (T.group txt)
   in if null runs then 0 else maximum (map T.length runs)

-- | Compute a dynamic backtick fence safely exceeding any nested fences
computeDynamicFence :: Text -> Text
computeDynamicFence content =
  let n = max 5 (maxConsecutiveBackticks content + 1)
   in T.replicate n "`"

-- | Map file extension to markdown code fence syntax tag
extensionToLang :: FilePath -> Text
extensionToLang p =
  case takeExtension p of
    ".md" -> "markdown"
    ".markdown" -> "markdown"
    ".yaml" -> "yaml"
    ".yml" -> "yaml"
    ".hs" -> "haskell"
    ".json" -> "json"
    ".toml" -> "toml"
    ".sh" -> "bash"
    ".bash" -> "bash"
    _ -> ""

-- | Extracted metadata and contents for an individual bundled file
data FileBundleEntry = FileBundleEntry
  { relPath :: FilePath
  , shownPath :: FilePath
  , authorityTier :: AuthorityTier
  , content :: Text
  , lineCount :: Int
  , charCount :: Int
  , estimatedTokens :: Int
  , fence :: Text
  , langTag :: Text
  }
  deriving stock (Show, Eq)

-- | Configuration parameters for creating a bundle
data BundleConfig = BundleConfig
  { topic :: Maybe Text
  , framing :: Maybe Text
  , output :: FilePath
  , inputFiles :: [FilePath]
  }
  deriving stock (Show, Eq)

-- | Aggregate summary metrics for a generated bundle
data BundleSummary = BundleSummary
  { totalFiles :: Int
  , totalLines :: Int
  , totalChars :: Int
  , totalEstimatedTokens :: Int
  , outputPath :: FilePath
  , entries :: [FileBundleEntry]
  }
  deriving stock (Show, Eq)

-- | Build a FileBundleEntry from disk content
buildFileBundleEntry :: FilePath -> Text -> FileBundleEntry
buildFileBundleEntry rawP fileContent =
  let p = cleanPath rawP
      shown = displayPath p
      tier = classifyAuthority p
      lCount = length (T.lines fileContent)
      cCount = T.length fileContent
      tokens = cCount `div` 4
      f = computeDynamicFence fileContent
      lang = extensionToLang p
   in FileBundleEntry
        { relPath = p
        , shownPath = shown
        , authorityTier = tier
        , content = fileContent
        , lineCount = lCount
        , charCount = cCount
        , estimatedTokens = tokens
        , fence = f
        , langTag = lang
        }

-- | Render the markdown bundle text from configuration and file entries
renderBundle :: BundleConfig -> [FileBundleEntry] -> Text
renderBundle cfg fileEntries =
  let topicSection = case cfg.topic of
        Just t | not (T.null (T.strip t)) -> ["# " <> T.strip t, ""]
        _ -> []
      boundarySection =
        [ "### Repository Context & Boundary Awareness"
        , ""
        , "- This bundle is a curated slice extracted from the larger CardPG repository, focused on this topic."
        , "- Do NOT assume concepts referenced but not fully defined here are missing from the game."
        , "- If a core dependency or subsystem is needed to resolve this topic, ask the user if a document exists."
        , "- A large body of empirical grounding research and sources is available on request."
        , ""
        ]
      framingSection = case cfg.framing of
        Just f | not (T.null (T.strip f)) -> ["## Framing", "", T.strip f, ""]
        _ -> []
      verbatimEntries =
        [ T.unlines
            [ "### `" <> T.pack e.shownPath <> "` — " <> authorityTierTitle e.authorityTier
            , ""
            , e.fence <> e.langTag
            , e.content
            , e.fence
            ]
        | e <- fileEntries
        ]
      sourceSection =
        "## Verbatim Source Documents"
          : ""
          : verbatimEntries
   in T.unlines (topicSection ++ boundarySection ++ framingSection ++ sourceSection)

-- | Assemble bundle, write output file, and return summary metrics
createBundle :: FilePath -> BundleConfig -> IO (Either [FilePath] BundleSummary)
createBundle repoRoot cfg = do
  -- 1. Validate existence of all input files
  checks <- mapM (\p -> (p,) <$> doesFileExist (repoRoot </> p)) cfg.inputFiles
  let missingFiles = [p | (p, False) <- checks]

  if not (null missingFiles)
    then pure (Left missingFiles)
    else do
      -- 2. Read file contents and build entries
      entries <-
        mapM
          ( \p -> do
              txt <- TIO.readFile (repoRoot </> p)
              pure $ buildFileBundleEntry p txt
          )
          cfg.inputFiles

      -- 3. Render markdown content
      let rendered = renderBundle cfg entries
          outPath = repoRoot </> cfg.output

      -- 4. Write to disk
      createDirectoryIfMissing True (takeDirectory outPath)
      TIO.writeFile outPath rendered

      -- 5. Calculate summary metrics
      let summary =
            BundleSummary
              { totalFiles = length entries
              , totalLines = sum [e.lineCount | e <- entries]
              , totalChars = sum [e.charCount | e <- entries]
              , totalEstimatedTokens = sum [e.estimatedTokens | e <- entries]
              , outputPath = cfg.output
              , entries = entries
              }
      pure (Right summary)
