{-# LANGUAGE GADTs #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE RankNTypes #-}

module Reflex.AtomicCss.Parser
  ( Parser
  , StyleEnv
  , ParamFn (..)
  , LocatedClash (..)
  , knownParams
  , staticStyles
  , collectStyleBindings
  , collectUniqueStyleBindings
  , scanContent
  , scanContentWithEnv
  , scanContents
  , scanClashesInFiles
  , scanClashesWithEnv
  , formatLocatedClash
  , parseAny
  , parseParam
  , parseSize
  , parseInt
  , parseNumber
  , parseColor
  , parseColorAndTone
  , parseColorToneAlpha
  , parseFloat
  , parseStringLiteral
  , escapedChar
  , parseThreeStrings
  , parseMedia
  , parseStyle
  , parseStatic
  , parseNameAndDecls
  , parseDecl
  ) where

import Control.Monad (void)
import Data.Char (isAlphaNum, toUpper)
import Data.Function (on)
import Data.List qualified as List
import Data.Map.Strict qualified as Map
import Data.Maybe (catMaybes, fromMaybe)
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as T
import Data.Void (Void)
import Text.Megaparsec
import Text.Megaparsec.Char
import Text.Megaparsec.Char.Lexer qualified as L

import Reflex.AtomicCss.Core
  ( ModifierContext (..)
  , Prop (..)
  , Style (..)
  , StyleClash (..)
  , detectClashes
  , getProps
  )
import Reflex.AtomicCss.DSL qualified as S

type Parser = Parsec Void Text

-- | Map from Haskell style binding names to their resolved atomic 'Prop's.
type StyleEnv = Map.Map Text [Prop]

-- | Convert a CSS class name back to its Haskell DSL identifier name.
classNameToHaskell :: Text -> Text
classNameToHaskell = \case
  -- Semantic / Custom aliases
  "truncate" -> "textTruncate"
  "h-pct-40" -> "h2_5"
  "border-0.2mm" -> "border02mm"
  "aspect-4/3" -> "aspect43"
  "border" -> "border1" -- S.border1 uses class name "border"

  -- Fallback to standard camelCase translation
  className ->
    let parts = T.splitOn "-" className
     in case parts of
          [] -> ""
          (x : xs) -> T.concat (x : map capitalize xs)
  where
    capitalize w =
      case T.uncons w of
        Nothing -> ""
        Just (c, rest) ->
          let c' = toUpper c
           in if
                | c' == '3' && rest == "xl" -> "3Xl"
                | c' == '2' && rest == "xl" -> "2Xl"
                | otherwise -> T.cons c' rest

-- | Extract Haskell identifier name from a list of Props
propsToHaskellName :: [Prop] -> Text
propsToHaskellName props =
  let classNamesList = map (.propClassName) props
   in case classNamesList of
        ["w-full", "h-full"] -> "full" -- Special compound style 'full'
        [clsName] -> classNameToHaskell clsName
        _ -> error $ "Unknown or unhandled compound style: " ++ show classNamesList

-- | Helper to build a static style tuple from its DSL value
mkStatic :: Style -> (Text, [Prop])
mkStatic style =
  let props = getProps style
   in (propsToHaskellName props, props)

-- | Static styles that don't take parameters
staticStyles :: [(Text, [Prop])]
staticStyles =
  map
    mkStatic
    [ S.flex
    , S.flexRow
    , S.flexCol
    , S.itemsCenter
    , S.itemsEnd
    , S.itemsStretch
    , S.justifyStart
    , S.justifyCenter
    , S.justifyBetween
    , S.justifyAround
    , S.grow
    , S.grow0
    , S.shrink0
    , S.absolute
    , S.relative
    , S.fixed
    , S.hidden
    , S.overflowHidden
    , S.overflowYAuto
    , S.cursorPointer
    , S.cursorNotAllowed
    , S.pointerEventsNone
    , S.pointerEventsAuto
    , S.group
    , S.inlineBlock
    , S.alignTextBottom
    , S.flexWrap
    , S.contentStart
    , S.wFull
    , S.hFull
    , S.wFit
    , S.hScreen
    , S.h2_5
    , S.bottom0
    , S.left0
    , S.right0
    , S.inset0
    , S.bgWhite
    , S.bgTransparent
    , S.textBlack
    , S.textWhite
    , S.borderBlack
    , S.borderTransparent
    , S.border1
    , S.border0
    , S.border2
    , S.borderB
    , S.borderT
    , S.borderL
    , S.borderR
    , S.border02mm
    , S.rounded
    , S.roundedNone
    , S.roundedXl
    , S.rounded3Xl
    , S.roundedFull
    , S.fontBold
    , S.textSm
    , S.textXs
    , S.textXl
    , S.text2Xl
    , S.textLg
    , S.textBase
    , S.textCenter
    , S.leadingTight
    , S.uppercase
    , S.trackingWider
    , S.whitespaceNowrap
    , S.textTruncate
    , S.textLeft
    , S.shadow2Xl
    , S.shadowXl
    , S.shadowLg
    , S.shadowSm
    , S.grayscale
    , S.grayscale50
    , S.opacity75
    , S.opacity50
    , S.backdropBlurMd
    , S.aspect43
    , S.aspectSquare
    , S.spaceY2
    , S.transitionAll
    , S.transitionTransform
    , S.transitionColors
    , S.duration200
    , S.easeOut
    , S.selectNone
    , S.ring2
    , S.ringOffset2
    , S.flex1
    , S.full
    , S.mb0
    , S.minW0
    , S.minH0
    , S.fontMono
    , S.overflowAuto
    , S.borderB2
    , S.borderL4
    , S.roundedLg
    , S.fontCinzel
    , S.fontLora
    , S.leadingRelaxed
    , S.underline
    , S.listDisc
    , S.listDecimal
    , S.minHScreen
    , S.maxW4Xl
    , S.mxAuto
    , S.bgStone900
    , S.bgStoneDark
    , S.bgStoneMed
    , S.borderStoneMed
    , S.textGoldBright
    , S.textGoldMuted
    , S.borderGoldBright
    , S.borderGoldMuted
    , S.textStone100
    ]

-- | Parameterized functions
data ParamFn = forall a. ParamFn
  { fnName :: Text
  , fnParse :: Parser a
  , fnApply :: a -> [Prop]
  }

-- | Class for providing default values to evaluate parameterized style functions.
class Dummy a where
  dummy :: a

instance Dummy S.Size where
  dummy = S.S0

instance Dummy Int where
  dummy = 0

instance Dummy Double where
  dummy = 0.0

instance Dummy S.Color where
  dummy = S.Gray

instance (Dummy a, Dummy b) => Dummy (a, b) where
  dummy = (dummy, dummy)

-- | Derive Haskell identifier name from the class name of the style.
deriveParamName :: Style -> Text
deriveParamName style =
  case getProps style of
    (p : _) ->
      let cls = p.propClassName
          parts = T.splitOn "-" cls
       in case parts of
            ("min" : "w" : _) -> "minW"
            ("min" : "h" : _) -> "minH"
            ("border" : _ : _) -> "border"
            (x : _) -> classNameToHaskell x
            _ -> error $ "Could not derive param name from class: " ++ show cls
    _ -> error "Empty style in deriveParamName"

-- | Helper to build a ParamFn with derived name.
param :: (Dummy a) => (a -> Style) -> Parser a -> ParamFn
param f parser =
  let name = deriveParamName (f dummy)
   in ParamFn name parser (getProps . f)

-- | Helper for 2-parameter functions.
param2 :: (Dummy a, Dummy b) => (a -> b -> Style) -> Parser (a, b) -> ParamFn
param2 f parser =
  let name = deriveParamName (f dummy dummy)
   in ParamFn name parser (\(a, b) -> getProps (f a b))

knownParams :: [ParamFn]
knownParams =
  [ param S.gap parseSize
  , param S.p parseSize
  , param S.px parseSize
  , param S.py parseSize
  , param S.pt parseSize
  , param S.pb parseSize
  , param S.pl parseSize
  , param S.pr parseSize
  , param S.mt parseSize
  , param S.mb parseSize
  , param S.ml parseSize
  , param S.mr parseSize
  , param S.mx parseSize
  , param S.my parseSize
  , param S.bottom parseSize
  , param S.left parseSize
  , param S.right parseSize
  , param S.top parseSize
  , ParamFn "fontSize" parseInt (getProps . S.fontSize)
  , param S.w parseSize
  , param S.h parseSize
  , param S.z parseInt
  , param S.opacity parseFloat
  , ParamFn "css" parseThreeStrings (\(n, p, v) -> getProps (S.css n p v))
  , ParamFn "css'" parseNameAndDecls (\(n, ds) -> getProps (S.css' n ds))
  , param2 S.bg parseColorAndTone
  , ParamFn "bgAlpha" parseColorToneAlpha (\(c, n, a) -> getProps (S.bgAlpha c n a))
  , ParamFn "bgVar" parseStringLiteral (getProps . S.bgVar)
  , ParamFn "bgVarAlpha" parseStringAndInt (\(name, a) -> getProps (S.bgVarAlpha name a))
  , param2 S.text parseColorAndTone
  , ParamFn "textVar" parseStringLiteral (getProps . S.textVar)
  , param2 S.border parseColorAndTone
  , ParamFn "borderVar" parseStringLiteral (getProps . S.borderVar)
  , ParamFn "borderVarAlpha" parseStringAndInt (\(name, a) -> getProps (S.borderVarAlpha name a))
  , param2 S.ring parseColorAndTone
  , ParamFn "media" parseMedia snd
  , ParamFn "cls" parseStringLiteral (getProps . S.cls)
  , ParamFn "roundedS" parseSize (getProps . S.roundedS)
  , param S.surface parseInt
  , ParamFn "borderAlpha" parseColorToneAlpha (\(c, n, a) -> getProps (S.borderAlpha c n a))
  , param S.minW parseSize
  , param S.minH parseSize
  , param S.shadow parseInt
  ]

staticStylesMap :: Map.Map Text [Prop]
staticStylesMap = Map.fromList staticStyles

knownParamsMap :: Map.Map Text ParamFn
knownParamsMap = Map.fromList [(fn.fnName, fn) | fn <- knownParams]

optionalSPrefix :: Parser ()
optionalSPrefix = void (optional (string "S."))

-- | Optional Haskell module qualifier such as @S.@, @Style.@, or @Frontend.Style.@.
optionalQualifier :: Parser ()
optionalQualifier =
  void . many . try $ do
    _ <- upperChar
    _ <- many (alphaNumChar <|> char '_')
    _ <- char '.'
    pure ()

parseIdentifier :: Parser Text
parseIdentifier = do
  first <- letterChar <|> char '_'
  rest <- many (alphaNumChar <|> char '_' <|> char '\'')
  return $ T.pack (first : rest)

parseLowerIdentifier :: Parser Text
parseLowerIdentifier = do
  first <- lowerChar <|> char '_'
  rest <- many (alphaNumChar <|> char '_' <|> char '\'')
  return $ T.pack (first : rest)

parseDecls :: Parser [(Text, Text)]
parseDecls = do
  _ <- char '['
  space
  ds <- sepBy parseDecl (space >> char ',' >> space)
  space
  _ <- char ']'
  return ds

-- | Parse a single style term.
--
-- @mEnv@ controls whether bound identifiers from 'StyleEnv' are resolved directly:
--
-- * @Just env@ (used inside modifiers like @hover@/@active@/@media@ and on the RHS
--   of style bindings) resolves identifiers against @env@ as a fallback.
-- * @Nothing@ (used at top-level scanning) only matches built-in static/param styles
--   and modifiers, passing @Just env@ down when entering a modifier so bare variable
--   references in normal Haskell code do not emit duplicate props.
parseStyleTermWith :: StyleEnv -> Maybe StyleEnv -> Parser [Prop]
parseStyleTermWith fullEnv mEnv = do
  choice
    [ char '(' *> space *> parseStyleExprWith fullEnv mEnv <* space <* char ')'
    , do
        optionalQualifier
        ident <- parseIdentifier
        if
          | ident == "hover" -> do
              space1
              map S.hoverProp <$> parseStyleTermWith fullEnv (Just fullEnv)
          | ident == "active" -> do
              space1
              map S.activeProp <$> parseStyleTermWith fullEnv (Just fullEnv)
          | ident == "lastChild" -> do
              space1
              map S.lastChildProp <$> parseStyleTermWith fullEnv (Just fullEnv)
          | ident == "pseudo" -> do
              space1
              pseudoClass <- parseStringLiteral
              space1
              map (S.pseudoProp pseudoClass) <$> parseStyleTermWith fullEnv (Just fullEnv)
          | ident == "media" -> do
              space1
              q <- parseStringLiteral
              space1
              map (S.mediaProp q) <$> parseStyleTermWith fullEnv (Just fullEnv)
          | ident == "customSelector" -> do
              space1
              name <- parseStringLiteral
              space1
              selector <- parseStringLiteral
              space1
              getProps . S.customSelector name selector <$> parseDecls
          | otherwise -> case Map.lookup ident staticStylesMap of
              Just props -> return props
              Nothing -> case Map.lookup ident knownParamsMap of
                Just (ParamFn _ parser applyFn) -> do
                  space1
                  applyFn <$> parser
                Nothing -> case mEnv >>= Map.lookup ident of
                  Just props -> return props
                  Nothing -> fail $ "Unknown identifier: " ++ T.unpack ident
    ]

parseStyleExprWith :: StyleEnv -> Maybe StyleEnv -> Parser [Prop]
parseStyleExprWith fullEnv mEnv = do
  first <- parseStyleDotChainWith fullEnv mEnv
  rest <- many (try (space *> char '$' *> space *> parseStyleDotChainWith fullEnv mEnv))
  return $ concat (first : rest)

parseStyleDotChainWith :: StyleEnv -> Maybe StyleEnv -> Parser [Prop]
parseStyleDotChainWith fullEnv mEnv = do
  first <- parseStyleTermWith fullEnv mEnv
  rest <- many (try (space *> string "<>" *> space *> parseStyleTermWith fullEnv mEnv))
  return $ concat (first : rest)

-- | Parse a single 0-argument Haskell style binding of the form @name = <styleExpr>@.
-- Returns @(isTopLevel, name, props)@ where @isTopLevel@ is @True@ when the
-- binding starts at column 1 (module scope).
parseBindingLocated :: StyleEnv -> Parser (Bool, Text, [Prop])
parseBindingLocated env = do
  pos <- getSourcePos
  name <- parseLowerIdentifier
  hspace
  _ <- char '='
  notFollowedBy (oneOf ("=:<>|!#$%&*+./?@^~-" :: String))
  space
  props <- parseStyleExprWith env (Just env)
  pure (sourceColumn pos == mkPos 1, name, props)

isIdentChar :: Char -> Bool
isIdentChar c = isAlphaNum c || c == '_' || c == '\''

scanBindingsOnce :: StyleEnv -> Text -> [(Text, [Prop])]
scanBindingsOnce env content =
  map (\(_, name, props) -> (name, props)) (scanBindingsLocatedOnce env content)

scanBindingsLocatedOnce :: StyleEnv -> Text -> [(Bool, Text, [Prop])]
scanBindingsLocatedOnce env content =
  case parse (many step) "" content of
    Left err -> error $ "Binding scan error: " ++ errorBundlePretty err
    Right items -> catMaybes items
  where
    step =
      choice
        [ Just <$> try (parseBindingLocated env)
        , Nothing <$ takeWhile1P Nothing isIdentChar
        , Nothing <$ anySingle
        ]

nubProps :: [Prop] -> [Prop]
nubProps = List.nubBy ((==) `on` (.propClassName))

mergeBindings :: StyleEnv -> [(Text, [Prop])] -> StyleEnv
mergeBindings =
  List.foldl'
    ( \acc (name, props) ->
        if null props
          then acc
          else Map.insertWith (\new old -> nubProps (old ++ new)) name (nubProps props) acc
    )

-- | Collect 0-argument Haskell style bindings across multiple source files,
-- resolving transitive references between bindings to a fixpoint.
collectStyleBindings :: [Text] -> StyleEnv
collectStyleBindings contents = go (0 :: Int) Map.empty
  where
    maxPasses = 8
    signature = Map.map (map (.propClassName))
    go n env
      | n >= maxPasses = env
      | otherwise =
          let found = concatMap (scanBindingsOnce env) contents
              nextEnv = mergeBindings env found
           in if signature nextEnv == signature env
                then nextEnv
                else go (n + 1) nextEnv

-- | Like 'collectStyleBindings', but only collects top-level (column 1)
-- bindings whose names appear uniquely across the scanned files. Indented
-- @let@/@where@ bindings never leak across modules, and duplicate names are
-- excluded so unrelated definitions are never merged during clash detection.
collectUniqueStyleBindings :: [Text] -> StyleEnv
collectUniqueStyleBindings contents = go (0 :: Int) Set.empty Map.empty
  where
    maxPasses = 8
    signature = Map.map (map (.propClassName))
    go n ambiguous env
      | n >= maxPasses = env
      | otherwise =
          let found =
                [ (name, props)
                | content <- contents
                , (True, name, props) <- scanBindingsLocatedOnce env content
                ]
              counts =
                List.foldl'
                  (\acc (name, _) -> Map.insertWith (+) name (1 :: Int) acc)
                  Map.empty
                  found
              newlyAmbiguous = Map.keysSet (Map.filter (> 1) counts)
              nextAmbiguous = Set.union ambiguous newlyAmbiguous
              uniqueFound = filter (\(name, _) -> not (Set.member name nextAmbiguous)) found
              nextEnv =
                Map.withoutKeys
                  (mergeBindings (Map.withoutKeys env nextAmbiguous) uniqueFound)
                  nextAmbiguous
           in if nextAmbiguous == ambiguous && signature nextEnv == signature env
                then nextEnv
                else go (n + 1) nextAmbiguous nextEnv

-- | Overlay unique local (indented) bindings from a single file onto a
-- top-level 'StyleEnv' so same-file @where@/@let@ bindings resolve locally
-- without leaking to other files.
overlayFileLocalBindings :: StyleEnv -> Text -> StyleEnv
overlayFileLocalBindings topEnv content =
  let locals =
        [ (name, props)
        | (False, name, props) <- scanBindingsLocatedOnce topEnv content
        ]
      counts =
        List.foldl'
          (\acc (name, _) -> Map.insertWith (+) name (1 :: Int) acc)
          Map.empty
          locals
      uniqueLocals =
        filter (\(name, _) -> Map.findWithDefault 0 name counts == 1 && not (Map.member name topEnv)) locals
   in mergeBindings topEnv uniqueLocals

-- | A style clash located at a specific file and 1-based line number.
data LocatedClash = LocatedClash
  { clashFile :: !FilePath
  , clashLine :: !Int
  , clashDetail :: !StyleClash
  }
  deriving (Show, Eq)

-- | Parse a single style term, tagging whether it was resolved from a bound
-- identifier in 'StyleEnv' (@True@) or parsed directly (@False@).
parseClashTermWith :: StyleEnv -> Parser (Bool, [Prop])
parseClashTermWith env =
  choice
    [ do
        _ <- char '('
        space
        terms <- parseClashChainWith env
        space
        _ <- char ')'
        pure (False, concatMap snd terms)
    , do
        optionalQualifier
        ident <- parseIdentifier
        if
          | ident == "hover" -> do
              space1
              (_, props) <- parseClashTermWith env
              pure (False, map S.hoverProp props)
          | ident == "active" -> do
              space1
              (_, props) <- parseClashTermWith env
              pure (False, map S.activeProp props)
          | ident == "lastChild" -> do
              space1
              (_, props) <- parseClashTermWith env
              pure (False, map S.lastChildProp props)
          | ident == "pseudo" -> do
              space1
              pseudoClass <- parseStringLiteral
              space1
              (_, props) <- parseClashTermWith env
              pure (False, map (S.pseudoProp pseudoClass) props)
          | ident == "media" -> do
              space1
              q <- parseStringLiteral
              space1
              (_, props) <- parseClashTermWith env
              pure (False, map (S.mediaProp q) props)
          | ident == "customSelector" -> do
              space1
              name <- parseStringLiteral
              space1
              selector <- parseStringLiteral
              space1
              props <- getProps . S.customSelector name selector <$> parseDecls
              pure (False, props)
          | otherwise -> case Map.lookup ident staticStylesMap of
              Just props -> pure (False, props)
              Nothing -> case Map.lookup ident knownParamsMap of
                Just (ParamFn _ parser applyFn) -> do
                  space1
                  props <- applyFn <$> parser
                  pure (False, props)
                Nothing -> case Map.lookup ident env of
                  Just props -> pure (True, props)
                  Nothing -> fail $ "Unknown identifier: " ++ T.unpack ident
    ]

parseClashChainWith :: StyleEnv -> Parser [(Bool, [Prop])]
parseClashChainWith env = do
  first <- parseClashTermWith env
  rest <- many (try (space *> string "<>" *> space *> parseClashTermWith env))
  pure (first : rest)

-- | Scan a single file for static style clashes using a precomputed unique
-- binding environment.
--
-- Single bare bound identifiers (e.g., export lists or type signatures) are
-- skipped, and clashes already internal to a single bound identifier are not
-- re-reported at its call sites.
scanClashesWithEnv :: StyleEnv -> FilePath -> Text -> [LocatedClash]
scanClashesWithEnv env filePath content =
  maybe [] concat (parseMaybe (many step) content)
  where
    step =
      try
        ( do
            pos <- getSourcePos
            terms <- parseClashChainWith env
            pure $ case terms of
              [(True, _)] -> []
              _ ->
                let allClashes = detectClashes (concatMap snd terms)
                    internalBound =
                      Set.fromList
                        [ (c.clashContext, c.clashFirstClass, c.clashSecondClass)
                        | (True, ps) <- terms
                        , c <- detectClashes ps
                        ]
                    newClashes =
                      filter
                        (\c -> not (Set.member (c.clashContext, c.clashFirstClass, c.clashSecondClass) internalBound))
                        allClashes
                    lineNo = unPos (sourceLine pos)
                 in map (LocatedClash filePath lineNo) newClashes
        )
        <|> (anySingle >> pure [])

-- | Scan multiple Haskell source files for static CSS property clashes.
scanClashesInFiles :: [(FilePath, Text)] -> [LocatedClash]
scanClashesInFiles files =
  let topEnv = collectUniqueStyleBindings (map snd files)
   in concatMap
        (\(fp, content) -> scanClashesWithEnv (overlayFileLocalBindings topEnv content) fp content)
        files

-- | Format a 'LocatedClash' as a human-readable warning line.
formatLocatedClash :: LocatedClash -> Text
formatLocatedClash lc =
  let c = lc.clashDetail
      (p1, v1) = c.clashFirstDecl
      (p2, v2) = c.clashSecondDecl
      ctxSuffix = formatContext c.clashContext
   in T.pack lc.clashFile
        <> ":"
        <> T.pack (show lc.clashLine)
        <> ": style clash on `"
        <> c.clashProperty
        <> "`"
        <> ctxSuffix
        <> ": "
        <> c.clashFirstClass
        <> " ("
        <> p1
        <> ": "
        <> v1
        <> ") vs "
        <> c.clashSecondClass
        <> " ("
        <> p2
        <> ": "
        <> v2
        <> ")"
  where
    formatContext ctx =
      let parts =
            maybe [] (\q -> ["@media " <> q]) ctx.ctxMediaQuery
              ++ map (":" <>) ctx.ctxPseudos
              ++ maybe [] (\s -> ["selector " <> s]) ctx.ctxCustomSelector
       in if null parts
            then ""
            else " [" <> T.intercalate ", " parts <> "]"

scanContent :: Text -> [Prop]
scanContent content = scanContents [content]

scanContents :: [Text] -> [Prop]
scanContents contents =
  let env = collectStyleBindings contents
   in concatMap (scanContentWithEnv env) contents

scanContentWithEnv :: StyleEnv -> Text -> [Prop]
scanContentWithEnv env content = case parse (many (parseAnyWithEnv env)) "" content of
  Left err -> error $ "Parse error: " ++ errorBundlePretty err
  Right parsedChunks -> concat parsedChunks

parseAny :: Parser [Prop]
parseAny = parseAnyWithEnv Map.empty

parseAnyWithEnv :: StyleEnv -> Parser [Prop]
parseAnyWithEnv env = try (parseStyleExprWith env Nothing) <|> (anySingle >> return [])

parseParam :: Parser [Prop]
parseParam = do
  optionalSPrefix
  ident <- parseIdentifier
  case Map.lookup ident knownParamsMap of
    Just (ParamFn _ parser applyFn) -> do
      space1
      applyFn <$> parser
    Nothing -> fail $ "Not a known parameterized style: " ++ T.unpack ident

-- | Parsers
parseSize :: Parser S.Size
parseSize = do
  optionalSPrefix
  (char '(' *> space *> pSize <* space <* char ')') <|> pSize
  where
    parseS s = s <$ string (T.pack $ show s)
    parseCon name constructor = try $ constructor <$> (string name *> space *> parseFloat)
    pSize = do
      optionalSPrefix
      choice $
        fmap
          parseS
          [ S.S0_5
          , S.S10
          , S.S11
          , S.S12
          , S.S13
          , S.S14
          , S.S15
          , S.S0
          , S.S1
          , S.S2
          , S.S3
          , S.S4
          , S.S5
          , S.S6
          , S.S7
          , S.S8
          , S.S9
          ]
          <> [ parseCon "Rem" S.Rem
             , parseCon "Px" S.Px
             , parseCon "Vh" S.Vh
             , parseCon "Vw" S.Vw
             , parseCon "Percent" S.Percent
             , parseCon "Mm" S.Mm
             , parseCon "Em" S.Em
             , try $ S.Rem . (/ 4) . fromIntegral <$> parseInt
             ]

parseInt :: Parser Int
parseInt = L.signed space L.decimal

parseNumber :: Parser Int
parseNumber = L.decimal

parseEnum :: (Show a, Bounded a, Enum a) => Parser a
parseEnum = choice [val <$ chunk (T.pack $ show val) | val <- [minBound .. maxBound]]

parseColor :: Parser S.Color
parseColor = do
  let pColor = do
        optionalSPrefix
        parseEnum
  (char '(' *> space *> pColor <* space <* char ')') <|> pColor

parseColorAndTone :: Parser (S.Color, Int)
parseColorAndTone = do
  optionalSPrefix
  c <- parseColor
  space1
  n <- parseNumber
  return (c, n)

parseColorToneAlpha :: Parser (S.Color, Int, Int)
parseColorToneAlpha = do
  optionalSPrefix
  c <- parseColor
  space1
  n <- parseNumber
  space1
  a <- parseNumber
  return (c, n, a)

parseFloat :: Parser Double
parseFloat = (char '(' *> space *> pFloat <* space <* char ')') <|> pFloat
  where
    pFloat = try (L.signed space L.float) <|> (fromIntegral <$> parseInt)

parseStringLiteral :: Parser Text
parseStringLiteral = do
  _ <- char '"'
  content <- many (try escapedChar <|> noneOf ("\"\\" :: String))
  _ <- char '"'
  return $ T.pack content

escapedChar :: Parser Char
escapedChar = do
  _ <- char '\\'
  c <- anySingle
  return $ case c of
    'n' -> '\n'
    'r' -> '\r'
    't' -> '\t'
    '\\' -> '\\'
    '"' -> '"'
    _ -> c

parseStringAndInt :: Parser (Text, Int)
parseStringAndInt = do
  s <- parseStringLiteral
  space1
  n <- parseNumber
  return (s, n)

parseThreeStrings :: Parser (Text, Text, Text)
parseThreeStrings = do
  n <- parseStringLiteral
  space1
  p <- parseStringLiteral
  space1
  v <- parseStringLiteral
  return (n, p, v)

parseMedia :: Parser (Text, [Prop])
parseMedia = do
  q <- parseStringLiteral
  space1
  props <- parseStyle
  return (q, map (S.mediaProp q) props)

parseStyle :: Parser [Prop]
parseStyle = try parseParam <|> parseStatic

parseStatic :: Parser [Prop]
parseStatic = do
  optionalSPrefix
  ident <- parseIdentifier
  case Map.lookup ident staticStylesMap of
    Just props -> return props
    Nothing -> fail $ "Not a static style: " ++ T.unpack ident

parseNameAndDecls :: Parser (Text, [(Text, Text)])
parseNameAndDecls = do
  n <- parseStringLiteral
  space1
  _ <- char '['
  space
  ds <- sepBy parseDecl (space >> char ',' >> space)
  space
  _ <- char ']'
  return (n, ds)

parseDecl :: Parser (Text, Text)
parseDecl = do
  _ <- char '('
  space
  p <- parseStringLiteral
  space
  _ <- char ','
  space
  v <- parseStringLiteral
  space
  _ <- char ')'
  return (p, v)
