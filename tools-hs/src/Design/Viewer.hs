{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}

module Design.Viewer
  ( ViewerConfig (..)
  , runViewerServer
  , viewerApp
  , safeResolveRepoPath
  , rewriteRelativeDocLink
  ) where

import Control.Concurrent (forkIO)
import Control.Exception (IOException, catch)
import Control.Monad (forM, forM_, void, when)
import Core.Glossary (canonicalSlug, glossary)
import Data.Aeson (FromJSON (..), ToJSON (..), decode, encode, object, withObject, (.:), (.=))
import Data.ByteString qualified as BS
import Data.ByteString.Lazy qualified as LBS
import Data.Char (toLower)
import Data.FileEmbed (embedStringFile, makeRelativeToProject)
import Data.List (isPrefixOf, isSuffixOf, sort, sortOn)
import Data.Map.Strict qualified as Map
import Data.Maybe (catMaybes, fromMaybe, isJust)
import Data.Text (Text)
import Data.Text qualified as T
import Data.Text.Encoding qualified as TE
import Data.Text.Encoding.Error (lenientDecode)
import Data.Time (defaultTimeLocale, formatTime, getZonedTime)
import Design.Citations
  ( CitationFootnote (..)
  , ResolvedCitationSource (..)
  , extractMarkdownCitationRefs
  , isVetted
  , loadAllDocumentCitations
  , parseSidecarCitations
  , relativePathTo
  , resolveCitationSource
  , setCitationStatus
  , sidecarPathFor
  , splitSourceLines
  )
import Design.Markdown
  ( CitationRenderInfo (..)
  , MarkdownRenderConfig (..)
  , RenderedMarkdown (..)
  , renderMarkdown
  )
import Lucid
import Network.HTTP.Types
  ( Status
  , hCacheControl
  , hContentType
  , methodGet
  , methodPost
  , status200
  , status400
  , status403
  , status404
  , status405
  , status500
  )
import Network.Wai
  ( Application
  , Request
  , Response
  , pathInfo
  , requestMethod
  , responseLBS
  , strictRequestBody
  )
import Network.Wai.Handler.Warp qualified as Warp
import System.Directory
  ( canonicalizePath
  , doesDirectoryExist
  , doesFileExist
  , findExecutable
  , listDirectory
  )
import System.FilePath
  ( normalise
  , splitDirectories
  , takeDirectory
  , takeExtension
  , takeFileName
  , (</>)
  )
import System.Info (os)
import System.Process
  ( CreateProcess (..)
  , StdStream (..)
  , createProcess
  , proc
  )

data ViewerConfig = ViewerConfig
  { repoRoot :: !FilePath
  , port :: !Int
  , reviewerName :: !Text
  , autoOpen :: !Bool
  , mermaidJsPath :: !(Maybe FilePath)
  }
  deriving stock (Show, Eq)

data TreeNode
  = TreeDir !Text !FilePath ![TreeNode]
  | TreeFile !Text !FilePath !Int !Int -- name, repoRelPath, vettedCount, totalCount
  deriving stock (Show, Eq)

data ContextLine = ContextLine
  { lineNum :: !Int
  , text :: !Text
  , highlighted :: !Bool
  }
  deriving stock (Show, Eq)

instance ToJSON ContextLine where
  toJSON cl =
    object
      [ "line" .= cl.lineNum
      , "text" .= cl.text
      , "highlighted" .= cl.highlighted
      ]

data CitationPayload = CitationPayload
  { citeId :: !Text
  , citeNumber :: !Int
  , fromSidecar :: !Bool
  , sourceRaw :: !(Maybe Text)
  , sourceRelPath :: !(Maybe Text)
  , sourceUrl :: !(Maybe Text)
  , sourceDocUrl :: !(Maybe Text)
  , locator :: !(Maybe Text)
  , quote :: !(Maybe Text)
  , status :: !Text
  , vetted :: !Bool
  , startLine :: !(Maybe Int)
  , endLine :: !(Maybe Int)
  , contextLines :: ![ContextLine]
  }
  deriving stock (Show, Eq)

instance ToJSON CitationPayload where
  toJSON c =
    object
      [ "id" .= c.citeId
      , "number" .= c.citeNumber
      , "fromSidecar" .= c.fromSidecar
      , "sourceRaw" .= c.sourceRaw
      , "sourceRelPath" .= c.sourceRelPath
      , "sourceUrl" .= c.sourceUrl
      , "sourceDocUrl" .= c.sourceDocUrl
      , "locator" .= c.locator
      , "quote" .= c.quote
      , "status" .= c.status
      , "vetted" .= c.vetted
      , "startLine" .= c.startLine
      , "endLine" .= c.endLine
      , "contextLines" .= c.contextLines
      ]

data StatusUpdateRequest = StatusUpdateRequest
  { doc :: !Text
  , citeId :: !Text
  , action :: !Text
  }
  deriving stock (Show, Eq)

instance FromJSON StatusUpdateRequest where
  parseJSON = withObject "StatusUpdateRequest" $ \o ->
    StatusUpdateRequest
      <$> o .: "doc"
      <*> o .: "id"
      <*> o .: "action"

runViewerServer :: ViewerConfig -> IO ()
runViewerServer cfg = do
  let url = "http://127.0.0.1:" ++ show cfg.port
      settings =
        Warp.setBeforeMainLoop
          ( do
              putStrLn $ "CardPG Design Viewer listening at " ++ url
              putStrLn $ "  Repo root: " ++ cfg.repoRoot
              putStrLn $ "  Reviewer:  " ++ T.unpack cfg.reviewerName
              putStrLn $ "  Mermaid:   " ++ fromMaybe "(not configured)" cfg.mermaidJsPath
              putStrLn "  Press Ctrl-C to stop."
              when cfg.autoOpen $
                void (forkIO (openUrlInBrowser url))
          )
          (Warp.setHost "127.0.0.1" (Warp.setPort cfg.port Warp.defaultSettings))
  Warp.runSettings settings (viewerApp cfg)

openUrlInBrowser :: String -> IO ()
openUrlInBrowser url = do
  let (cmd, args) = case os of
        "darwin" -> ("open", [url])
        "mingw32" -> ("cmd", ["/c", "start", "", url])
        _ -> ("xdg-open", [url])
  mExe <- findExecutable cmd
  case mExe of
    Nothing -> pure ()
    Just exe ->
      void
        ( createProcess
            (proc exe args)
              { std_in = NoStream
              , std_out = NoStream
              , std_err = NoStream
              }
        )
        `catch` (\(_ :: IOException) -> pure ())

viewerApp :: ViewerConfig -> Application
viewerApp cfg req respond =
  case (requestMethod req, pathInfo req) of
    (m, [])
      | m == methodGet ->
          handleOverview cfg >>= respond
    (m, "doc" : segs)
      | m == methodGet && not (null segs) ->
          handleDocPage cfg (T.unpack (T.intercalate "/" segs)) >>= respond
    (m, "source" : segs)
      | m == methodGet && not (null segs) ->
          handleSourcePage cfg (T.unpack (T.intercalate "/" segs)) >>= respond
    (m, ["assets", "mermaid.min.js"])
      | m == methodGet ->
          handleMermaidAsset cfg >>= respond
    (m, ["api", "citation", "status"])
      | m == methodPost ->
          handleStatusUpdate cfg req >>= respond
    (m, ["api", "citation", "status"]) ->
      respond
        ( jsonResp
            status405
            (object ["ok" .= False, "error" .= ("Method not allowed: " <> TE.decodeUtf8With lenientDecode m)])
        )
    _ ->
      respond
        (htmlResp status404 (renderErrorPage "404 — Not Found" "The requested route does not exist."))

-- ---------------------------------------------------------------------------
-- Security: Safe Path Resolution Inside Repo Root
-- ---------------------------------------------------------------------------

safeResolveRepoPath :: FilePath -> FilePath -> IO (Either Text FilePath)
safeResolveRepoPath repoRoot relPath = do
  canonRoot <- canonicalizePath repoRoot
  let candidate = normalise (canonRoot </> relPath)
  exists <- doesFileExist candidate
  if not exists
    then pure (Left ("File not found: " <> T.pack relPath))
    else do
      canonCand <- canonicalizePath candidate
      if splitDirectories canonRoot `isPrefixOf` splitDirectories canonCand
        then pure (Right canonCand)
        else pure (Left "Access denied: path escapes repository root")

-- ---------------------------------------------------------------------------
-- Sidebar Tree & Overview Dashboard
-- ---------------------------------------------------------------------------

buildDesignTree :: FilePath -> IO [TreeNode]
buildDesignTree repoRoot = do
  let designDir = repoRoot </> "design"
  exists <- doesDirectoryExist designDir
  if not exists
    then pure []
    else walkDir repoRoot designDir

walkDir :: FilePath -> FilePath -> IO [TreeNode]
walkDir repoRoot dir = do
  entries <- sort <$> listDirectory dir
  nodes <- forM entries $ \e -> do
    let p = dir </> e
    isDir <- doesDirectoryExist p
    if isDir
      then
        if e `elem` ["sources", ".git", "archive"]
          then pure Nothing
          else do
            children <- walkDir repoRoot p
            if null children
              then pure Nothing
              else pure (Just (TreeDir (T.pack e) (relativePathTo repoRoot p) children))
      else
        if map toLower (takeExtension e) == ".md"
          then do
            (vCnt, tCnt) <- quickCitationCounts p
            pure (Just (TreeFile (T.pack e) (relativePathTo repoRoot p) vCnt tCnt))
          else pure Nothing
  let (dirs, files) = foldr splitNode ([], []) (catMaybes nodes)
  pure (dirs ++ files)
  where
    splitNode n@(TreeDir{}) (ds, fs) = (n : ds, fs)
    splitNode n@(TreeFile{}) (ds, fs) = (ds, n : fs)

quickCitationCounts :: FilePath -> IO (Int, Int)
quickCitationCounts mdPath = do
  let scPath = sidecarPathFor mdPath
  hasSc <- doesFileExist scPath
  if not hasSc
    then pure (0, 0)
    else do
      bytes <- BS.readFile scPath
      let content = TE.decodeUtf8With lenientDecode bytes
      case parseSidecarCitations scPath content of
        Left _ -> pure (0, 0)
        Right fns ->
          let total = length fns
              vettedCnt = length (filter isVetted fns)
           in pure (vettedCnt, total)

collectTreeFiles :: [TreeNode] -> [(Text, FilePath, Int, Int)]
collectTreeFiles = concatMap go
  where
    go (TreeFile name rel v t) = [(name, rel, v, t)]
    go (TreeDir _ _ children) = collectTreeFiles children

handleOverview :: ViewerConfig -> IO Response
handleOverview cfg = do
  tree <- buildDesignTree cfg.repoRoot
  let allFiles = collectTreeFiles tree
      citedFiles = sortOn (\(_, _, v, t) -> (v - t, v)) (filter (\(_, _, _, t) -> t > 0) allFiles)
      totalDocs = length allFiles
      totalCites = sum [t | (_, _, _, t) <- citedFiles]
      totalVetted = sum [v | (_, _, v, _) <- citedFiles]
      totalUnverified = totalCites - totalVetted
      bodyHtml = div_ [class_ "overview-page"] $ do
        h1_ "CardPG Design Docs"
        p_
          [class_ "subtitle"]
          "Lightweight local viewer for Markdown docs, GFM tables, and sidecar citations."
        div_ [class_ "stats-grid"] $ do
          statCard "Design Docs" (tshow totalDocs) "stat-neutral"
          statCard "Sidecar Citations" (tshow totalCites) "stat-neutral"
          statCard "Human-Vetted" (tshow totalVetted) "stat-good"
          statCard
            "Unverified"
            (tshow totalUnverified)
            (if totalUnverified > 0 then "stat-warn" else "stat-good")
        h2_ "Documents with Citations"
        if null citedFiles
          then p_ $ do
            "No sidecar citation files found under "
            code_ "design/"
            "."
          else div_ [class_ "table-wrap"] $ table_ $ do
            thead_ $ tr_ $ do
              th_ "Document"
              th_ "Vetted"
              th_ "Unverified"
              th_ "Progress"
            tbody_ $ forM_ citedFiles renderCitedRow
  pure (htmlResp status200 (renderShell cfg tree Nothing Nothing bodyHtml Nothing Nothing False))
  where
    statCard :: Text -> Text -> Text -> Html ()
    statCard label val cls =
      div_ [class_ ("stat-card " <> cls)] $ do
        div_ [class_ "stat-val"] (toHtml val)
        div_ [class_ "stat-label"] (toHtml label)

    renderCitedRow :: (Text, FilePath, Int, Int) -> Html ()
    renderCitedRow (_, rel, v, t) =
      let unv = t - v
          pct = if t == 0 then (100 :: Int) else (v * 100) `div` t
          relT = T.pack rel
       in tr_ $ do
            td_ $ a_ [href_ ("/doc/" <> relT)] (toHtml relT)
            td_ $ toHtml (tshow v <> " / " <> tshow t)
            td_ $
              if unv > 0
                then span_ [class_ "pill pill-warn"] (toHtml (tshow unv))
                else span_ [class_ "pill pill-good"] "0"
            td_ $
              div_ [class_ "progress-bar"] $
                div_ [class_ "progress-fill", style_ ("width:" <> tshow pct <> "%")] mempty

-- ---------------------------------------------------------------------------
-- Document Rendering Route (/doc/<path>)
-- ---------------------------------------------------------------------------

collapsePath :: FilePath -> FilePath
collapsePath p =
  let parts = splitDirectories (normalise p)
      isAbs = case parts of
        ("/" : _) -> True
        _ -> False
      go acc [] = reverse acc
      go acc ("." : xs) = go acc xs
      go acc ("/" : xs) = go acc xs
      go (a : acc) (".." : xs)
        | a /= ".." = go acc xs
      go acc (x : xs) = go (x : acc) xs
      collapsed = go [] parts
      joined = T.unpack (T.intercalate "/" (map T.pack collapsed))
   in if isAbs then "/" ++ joined else joined

rewriteRelativeDocLink :: FilePath -> FilePath -> Text -> Text
rewriteRelativeDocLink repoRoot docAbsPath rawUrl
  | T.null rawUrl = rawUrl
  | "#" `T.isPrefixOf` rawUrl = rawUrl
  | "http://" `T.isPrefixOf` rawUrl
      || "https://" `T.isPrefixOf` rawUrl
      || "mailto:" `T.isPrefixOf` rawUrl =
      rawUrl
  | "/" `T.isPrefixOf` rawUrl = rawUrl
  | otherwise =
      let (pathPart, hashPart) = T.break (== '#') rawUrl
          targetAbs = collapsePath (takeDirectory docAbsPath </> T.unpack pathPart)
          relFromRepo = relativePathTo repoRoot targetAbs
          ext = map toLower (takeExtension targetAbs)
          prefix =
            if ext == ".md" && not ("design/research/sources/" `isPrefixOf` relFromRepo)
              then "/doc/"
              else "/source/"
       in prefix <> T.pack relFromRepo <> hashPart

handleDocPage :: ViewerConfig -> FilePath -> IO Response
handleDocPage cfg relPath = do
  resolved <- safeResolveRepoPath cfg.repoRoot relPath
  case resolved of
    Left err ->
      pure (htmlResp status404 (renderErrorPage "Document Not Found" err))
    Right absPath -> do
      bytes <- BS.readFile absPath
      let mdText = TE.decodeUtf8With lenientDecode bytes
          sourcesRoot = cfg.repoRoot </> "design" </> "research" </> "sources"
      eCites <- loadAllDocumentCitations absPath
      let (citeErr, rawCites) = case eCites of
            Left err -> (Just err, [])
            Right cs -> (Nothing, cs)
          refOrder = extractMarkdownCitationRefs mdText
          citeMapById = Map.fromList [(fn.footnoteId, (fromSc, fn)) | (fromSc, fn) <- rawCites]
          orderedIds =
            let seen = filter (`Map.member` citeMapById) refOrder
                extras = [fn.footnoteId | (_, fn) <- rawCites, fn.footnoteId `notElem` seen]
             in seen ++ extras
          numberedIds = zip [1 :: Int ..] orderedIds

      payloads <- forM numberedIds $ \(num, cid) -> do
        let (fromSc, fn) = citeMapById Map.! cid
        mResolved <- resolveCitationSource cfg.repoRoot sourcesRoot absPath fn
        (mSrcRel, mSrcUrl, mSrcDocUrl, mStart, mEnd, ctxLines) <- case mResolved of
          Nothing -> pure (Nothing, Nothing, Nothing, Nothing, Nothing, [])
          Just r -> do
            let relSrc = T.pack (relativePathTo cfg.repoRoot r.resolvedPath)
                anchor = formatLineAnchor r.startLine r.endLine
                srcUrl = "/source/" <> relSrc <> anchor
                srcDocUrl =
                  if map toLower (takeExtension r.resolvedPath) == ".md"
                    && not ("design/research/sources/" `T.isPrefixOf` relSrc)
                    then Just ("/doc/" <> relSrc <> anchor)
                    else Nothing
            ctx <- extractContextLines r.resolvedPath r.startLine r.endLine 7
            pure (Just relSrc, Just srcUrl, srcDocUrl, r.startLine, r.endLine, ctx)
        pure
          CitationPayload
            { citeId = cid
            , citeNumber = num
            , fromSidecar = fromSc
            , sourceRaw = fn.source
            , sourceRelPath = mSrcRel
            , sourceUrl = mSrcUrl
            , sourceDocUrl = mSrcDocUrl
            , locator = fn.locator
            , quote = fn.quote
            , status = fn.status
            , vetted = isVetted fn
            , startLine = mStart
            , endLine = mEnd
            , contextLines = ctxLines
            }

      let renderInfoMap =
            Map.fromList
              [ ( p.citeId
                , CitationRenderInfo
                    { citeNumber = p.citeNumber
                    , citeVetted = p.vetted
                    , citeStatus = p.status
                    , citeTooltip =
                        "["
                          <> tshow p.citeNumber
                          <> "] "
                          <> p.citeId
                          <> " ("
                          <> (if p.vetted then "vetted" else "unverified")
                          <> ")"
                    }
                )
              | p <- payloads
              ]
          mdCfg =
            MarkdownRenderConfig
              { citations = renderInfoMap
              , resolveLink = rewriteRelativeDocLink cfg.repoRoot absPath
              , resolveWikilink = \kw -> "/doc/design/rules/keyword-glossary.md#" <> canonicalSlug kw glossary
              }
          rendered = renderMarkdown mdCfg mdText
          vettedCount = length (filter (.vetted) payloads)
          totalCount = length payloads
          docBody :: Html ()
          docBody = do
            forM_ citeErr $ \e ->
              div_ [class_ "callout callout-warning"] $ do
                div_ [class_ "callout-title"] "Citation Sidecar Warning"
                p_ (toHtml e)
            forM_ rendered.frontmatter $ \fm ->
              details_ [class_ "frontmatter"] $ do
                summary_ "Frontmatter"
                pre_ $ code_ (toHtml fm)
            article_ [class_ "markdown-body"] (toHtmlRaw rendered.renderedHtml)
          payloadJson =
            T.replace "</" "<\\/" (TE.decodeUtf8With lenientDecode (LBS.toStrict (encode payloads)))

      tree <- buildDesignTree cfg.repoRoot
      let docMeta = Just (T.pack relPath, vettedCount, totalCount)
          includeMermaid = rendered.hasMermaid && isJust cfg.mermaidJsPath
      pure
        ( htmlResp
            status200
            ( renderShell
                cfg
                tree
                (Just (T.pack relPath))
                docMeta
                docBody
                (Just payloadJson)
                (Just rendered.toc)
                includeMermaid
            )
        )

formatLineAnchor :: Maybe Int -> Maybe Int -> Text
formatLineAnchor Nothing _ = ""
formatLineAnchor (Just s) (Just e)
  | e /= s = "#L" <> tshow s <> "-L" <> tshow e
formatLineAnchor (Just s) _ = "#L" <> tshow s

extractContextLines :: FilePath -> Maybe Int -> Maybe Int -> Int -> IO [ContextLine]
extractContextLines path mStart mEnd pad = do
  exists <- doesFileExist path
  if not exists
    then pure []
    else do
      bytes <- BS.readFile path
      let allLines = zip [1 :: Int ..] (splitSourceLines (TE.decodeUtf8With lenientDecode bytes))
      case mStart of
        Nothing ->
          pure
            [ ContextLine{lineNum = ln, text = txt, highlighted = False}
            | (ln, txt) <- take 18 allLines
            ]
        Just s ->
          let e = fromMaybe s mEnd
              lo = max 1 (s - pad)
              hi = e + pad
              slice = filter (\(ln, _) -> ln >= lo && ln <= hi) allLines
           in pure
                [ ContextLine{lineNum = ln, text = txt, highlighted = ln >= s && ln <= e}
                | (ln, txt) <- slice
                ]

-- ---------------------------------------------------------------------------
-- Raw Source Viewer Route (/source/<path>)
-- ---------------------------------------------------------------------------

handleSourcePage :: ViewerConfig -> FilePath -> IO Response
handleSourcePage cfg relPath = do
  resolved <- safeResolveRepoPath cfg.repoRoot relPath
  case resolved of
    Left err ->
      pure (htmlResp status404 (renderErrorPage "Source File Not Found" err))
    Right absPath -> do
      bytes <- BS.readFile absPath
      let content = TE.decodeUtf8With lenientDecode bytes
          lns = zip [1 :: Int ..] (splitSourceLines content)
          relT = T.pack relPath
          isMd = map toLower (takeExtension absPath) == ".md"
          bodyHtml :: Html ()
          bodyHtml = div_ [class_ "source-page"] $ do
            div_ [class_ "source-header"] $ do
              h1_ (toHtml (takeFileName absPath))
              div_ [class_ "source-actions"] $
                when isMd $
                  a_ [class_ "btn btn-subtle", href_ ("/doc/" <> relT)] "Render as Markdown"
            div_ [class_ "source-path"] $
              toHtml (relT <> " (" <> tshow (length lns) <> " lines)")
            div_ [class_ "source-table-wrap"] $
              table_ [class_ "source-table"] $
                tbody_ $
                  forM_ lns $ \(ln, txt) ->
                    let lnT = tshow ln
                     in tr_ [id_ ("L" <> lnT), data_ "line" lnT] $ do
                          td_ [class_ "src-ln"] $
                            a_ [href_ ("#L" <> lnT)] (toHtml lnT)
                          td_ [class_ "src-code"] (toHtml txt)
      tree <- buildDesignTree cfg.repoRoot
      pure (htmlResp status200 (renderShell cfg tree (Just relT) Nothing bodyHtml Nothing Nothing False))

-- ---------------------------------------------------------------------------
-- Static Asset Route (/assets/mermaid.min.js)
-- ---------------------------------------------------------------------------

handleMermaidAsset :: ViewerConfig -> IO Response
handleMermaidAsset cfg =
  case cfg.mermaidJsPath of
    Nothing ->
      pure
        (responseLBS status404 [(hContentType, "text/plain; charset=utf-8")] "Mermaid bundle not configured")
    Just path -> do
      exists <- doesFileExist path
      if not exists
        then
          pure
            (responseLBS status404 [(hContentType, "text/plain; charset=utf-8")] "Mermaid bundle file not found")
        else do
          bytes <- LBS.readFile path
          pure
            ( responseLBS
                status200
                [ (hContentType, "application/javascript; charset=utf-8")
                , (hCacheControl, "public, max-age=86400")
                ]
                bytes
            )

-- ---------------------------------------------------------------------------
-- Vetting API Endpoint (POST /api/citation/status)
-- ---------------------------------------------------------------------------

handleStatusUpdate :: ViewerConfig -> Request -> IO Response
handleStatusUpdate cfg req = do
  body <- strictRequestBody req
  case decode body :: Maybe StatusUpdateRequest of
    Nothing ->
      pure (jsonResp status400 (object ["ok" .= False, "error" .= ("Invalid JSON request body" :: Text)]))
    Just upd -> do
      let relDoc = T.unpack upd.doc
      resolved <- safeResolveRepoPath cfg.repoRoot relDoc
      case resolved of
        Left err ->
          pure (jsonResp status403 (object ["ok" .= False, "error" .= err]))
        Right absDoc -> do
          now <- getZonedTime
          let dateStr = T.pack (formatTime defaultTimeLocale "%Y-%m-%d" now)
              (newStatus, vettedBool) = case T.toLower upd.action of
                "vet" -> ("[vetted: " <> cfg.reviewerName <> " " <> dateStr <> "]", True)
                "unverify" -> ("unverified", False)
                _ -> ("unverified", False)
          res <- setCitationStatus absDoc upd.citeId newStatus
          case res of
            Left err ->
              pure (jsonResp status500 (object ["ok" .= False, "error" .= err]))
            Right updatedFile ->
              pure $
                jsonResp
                  status200
                  ( object
                      [ "ok" .= True
                      , "id" .= upd.citeId
                      , "status" .= newStatus
                      , "vetted" .= vettedBool
                      , "updatedFile" .= T.pack (relativePathTo cfg.repoRoot updatedFile)
                      ]
                  )

-- ---------------------------------------------------------------------------
-- HTML Shell & Components (Lucid)
-- ---------------------------------------------------------------------------

renderShell
  :: ViewerConfig
  -> [TreeNode]
  -> Maybe Text -- active repo-relative path
  -> Maybe (Text, Int, Int) -- (docRelPath, vettedCount, totalCount)
  -> Html () -- main HTML body
  -> Maybe Text -- JSON citations payload
  -> Maybe [(Int, Text, Text)] -- TOC
  -> Bool -- include Mermaid.js bundle
  -> Html ()
renderShell cfg tree mActivePath mDocMeta bodyHtml mCitationsJson mToc includeMermaid = do
  doctype_
  html_ [lang_ "en"] $ do
    head_ $ do
      meta_ [charset_ "utf-8"]
      meta_ [name_ "viewport", content_ "width=device-width, initial-scale=1"]
      title_ $ toHtml (fromMaybe "CardPG Design Viewer" mActivePath <> " — CardPG Design")
      style_ appCss
    body_ $ do
      div_ [class_ "app-layout"] $ do
        -- Sidebar
        aside_ [class_ "sidebar", id_ "sidebar"] $ do
          div_ [class_ "sidebar-header"] $ do
            a_ [class_ "brand", href_ "/"] "CardPG Design"
            button_
              [type_ "button", id_ "theme-toggle", class_ "icon-btn", title_ "Toggle light/dark theme"]
              "◐"
          div_ [class_ "sidebar-search"] $
            input_
              [ type_ "search"
              , id_ "file-filter"
              , placeholder_ "Filter docs (/) ..."
              , autocomplete_ "off"
              ]
          nav_ [class_ "file-tree", id_ "file-tree"] $
            renderTreeNodes mActivePath tree
        -- Main Area
        div_ [class_ "main-area"] $ do
          renderTopBar mActivePath mDocMeta mToc
          div_ [class_ "workspace"] $ do
            main_ [class_ "content-pane", id_ "content-pane"] bodyHtml
            -- Citation Inspector Drawer
            forM_ mCitationsJson $ \_ -> renderInspectorDrawer cfg.reviewerName
      div_ [id_ "toast", class_ "toast", hidden_ ""] mempty
      forM_ mCitationsJson $ \jsonTxt ->
        script_ [id_ "citations-data", type_ "application/json"] jsonTxt
      forM_ mDocMeta $ \(docRel, _, _) ->
        script_
          ( "window.__CARDPG_DOC__ = "
              <> TE.decodeUtf8With lenientDecode (LBS.toStrict (encode docRel))
              <> ";"
          )
      when includeMermaid $
        script_ [src_ "/assets/mermaid.min.js"] ("" :: Text)
      script_ appJs

renderTopBar :: Maybe Text -> Maybe (Text, Int, Int) -> Maybe [(Int, Text, Text)] -> Html ()
renderTopBar mActivePath mDocMeta mToc =
  header_ [class_ "topbar"] $ do
    div_ [class_ "breadcrumb"] $
      toHtml (fromMaybe "Overview" mActivePath)
    div_ [class_ "topbar-controls"] $ do
      case mDocMeta of
        Just (_, v, t)
          | t > 0 -> do
              span_
                [ id_ "doc-vet-summary"
                , class_ ("pill " <> if v == t then "pill-good" else "pill-warn")
                ]
                (toHtml (tshow v <> " / " <> tshow t <> " vetted"))
              button_
                [ type_ "button"
                , id_ "btn-next-unverified"
                , class_ "btn btn-subtle"
                , title_ "Jump to next unverified citation (n)"
                ]
                "Next unverified (n)"
              button_
                [ type_ "button"
                , id_ "btn-cite-mode"
                , class_ "btn btn-subtle"
                , title_ "Cycle citation badge display (c)"
                ]
                "Citations: Full"
              button_
                [ type_ "button"
                , id_ "btn-toggle-inspector"
                , class_ "btn btn-subtle"
                , title_ "Toggle citation inspector (i)"
                ]
                "Inspector"
        _ -> mempty
      case mToc of
        Just items
          | length items > 2 ->
              details_ [class_ "toc-dropdown"] $ do
                summary_ [class_ "btn btn-subtle"] "Outline"
                ul_ [class_ "toc-list"] $
                  forM_ [item | item@(lvl, _, _) <- items, lvl <= 3] $ \(lvl, slug, titleTxt) ->
                    li_ [class_ ("toc-l" <> tshow lvl)] $
                      a_ [href_ ("#" <> slug)] (toHtml titleTxt)
        _ -> mempty

renderInspectorDrawer :: Text -> Html ()
renderInspectorDrawer reviewer =
  aside_ [class_ "inspector", id_ "inspector", hidden_ ""] $ do
    div_ [class_ "inspector-header"] $ do
      div_ [class_ "inspector-nav"] $ do
        button_
          [type_ "button", id_ "btn-prev-cite", class_ "icon-btn", title_ "Previous citation ([)"]
          "←"
        span_ [id_ "insp-counter", class_ "insp-counter"] "—"
        button_
          [type_ "button", id_ "btn-next-cite", class_ "icon-btn", title_ "Next citation (])"]
          "→"
      button_
        [type_ "button", id_ "btn-close-inspector", class_ "icon-btn", title_ "Close (Esc)"]
        "✕"
    div_ [class_ "inspector-body", id_ "inspector-body"] $
      p_
        [class_ "muted"]
        "Click any citation badge in the document to inspect its source quote and vetting status."
    div_ [class_ "inspector-footer", id_ "inspector-footer", hidden_ ""] $ do
      button_
        [ type_ "button"
        , id_ "btn-vet-cite"
        , class_ "btn btn-primary"
        , title_ "Mark citation as vetted (v)"
        ]
        (toHtml ("✓ Mark Vetted as " <> reviewer <> " (v)"))
      button_
        [type_ "button", id_ "btn-unverify-cite", class_ "btn btn-subtle", hidden_ ""]
        "Reset to Unverified"

renderTreeNodes :: Maybe Text -> [TreeNode] -> Html ()
renderTreeNodes mActive = mapM_ go
  where
    go :: TreeNode -> Html ()
    go (TreeDir name rel children) =
      let relT = T.pack rel
          isOpen = case mActive of
            Just active -> (relT <> "/") `T.isPrefixOf` active
            Nothing -> name `elem` ["research", "rules"]
          attrs = class_ "tree-dir" : [open_ "" | isOpen]
       in details_ attrs $ do
            summary_ (toHtml name)
            div_ [class_ "tree-children"] $ mapM_ go children
    go (TreeFile name rel v t) =
      let relT = T.pack rel
          isActive = mActive == Just relT
          unv = t - v
          fileClass = if isActive then "tree-file active" else "tree-file"
       in a_ [class_ fileClass, data_ "path" (T.toLower relT), href_ ("/doc/" <> relT)] $ do
            span_ [class_ "tree-file-name"] (toHtml (stripMdExt (T.unpack name)))
            when (t > 0) $
              if unv > 0
                then
                  span_
                    [class_ "tree-badge tree-badge-warn", title_ (tshow unv <> " unverified")]
                    (toHtml (tshow unv))
                else
                  span_
                    [class_ "tree-badge tree-badge-good", title_ ("All " <> tshow t <> " vetted")]
                    "✓"

    stripMdExt s
      | ".md" `isSuffixOf` map toLower s = take (length s - 3) s
      | otherwise = s

renderErrorPage :: Text -> Text -> Html ()
renderErrorPage errTitle msg = do
  doctype_
  html_ $ do
    head_ $ do
      meta_ [charset_ "utf-8"]
      title_ (toHtml errTitle)
      style_
        ( "body{font-family:system-ui,sans-serif;max-width:640px;margin:4rem auto;padding:0 1rem;background:#000000;color:#f0f3f6;}a{color:#60a5fa;}"
            :: Text
        )
    body_ $ do
      h1_ (toHtml errTitle)
      p_ (toHtml msg)
      p_ $ a_ [href_ "/"] "← Back to Overview"

tshow :: (Show a) => a -> Text
tshow = T.pack . show

htmlResp :: Status -> Html () -> Response
htmlResp st body =
  responseLBS st [(hContentType, "text/html; charset=utf-8")] (renderBS body)

jsonResp :: (ToJSON a) => Status -> a -> Response
jsonResp st val =
  responseLBS st [(hContentType, "application/json; charset=utf-8")] (encode val)

-- ---------------------------------------------------------------------------
-- Embedded CSS & JS Assets (tools-hs/assets/)
-- ---------------------------------------------------------------------------

appCss :: Text
appCss = $(makeRelativeToProject "assets/viewer.css" >>= embedStringFile)

appJs :: Text
appJs = $(makeRelativeToProject "assets/viewer.js" >>= embedStringFile)
