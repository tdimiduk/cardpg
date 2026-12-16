{-# LANGUAGE OverloadedStrings #-}
{-# OPTIONS_GHC -Wno-orphans #-}

module Main where

import Data.Text (Text)
import Data.Text qualified as T
import Reflex.AtomicCss.Core (Prop, StyleClash (..), detectStyleClashes, getProps)
import Reflex.AtomicCss.DSL qualified as S
import Reflex.AtomicCss.Parser
import Test.QuickCheck
import Test.Tasty
import Test.Tasty.QuickCheck
import Text.Megaparsec (parse)

main :: IO ()
main = defaultMain tests

tests :: TestTree
tests =
  testGroup
    "Reflex.AtomicCss.Parser Tests"
    [ testProperty "parseStringLiteral with escapes" prop_stringLiteral
    , testProperty "staticStyles parsing in isolation" prop_staticStyle
    , testProperty "gap (size) parsing in isolation" prop_gap
    , testProperty "p (size) parsing in isolation" prop_p
    , testProperty "fontSize (int) parsing in isolation" prop_fontSize
    , testProperty "opacity (float) parsing in isolation" prop_opacity
    , testProperty "bg (color + tone) parsing in isolation" prop_bg
    , testProperty "bgAlpha (color + tone + alpha) parsing in isolation" prop_bgAlpha
    , testProperty "bgVar (css var name) parsing in isolation" prop_bgVar
    , testProperty "bgVarAlpha (css var name + alpha) parsing in isolation" prop_bgVarAlpha
    , testProperty "textVar (css var name) parsing in isolation" prop_textVar
    , testProperty "borderVar (css var name) parsing in isolation" prop_borderVar
    , testProperty "borderVarAlpha (css var name + alpha) parsing in isolation" prop_borderVarAlpha
    , testProperty "css (name + prop + val) parsing in isolation" prop_css
    , testProperty "css' (name + decls) parsing in isolation" prop_cssPrime
    , testProperty "media (query + substyle) parsing in isolation" prop_media
    , testProperty "mixed content scanning (integration)" prop_mixedContent
    , testProperty "structural styling expression composition" prop_styleExprComposition
    , testProperty
        "composition with unknown style helpers preserves surrounding styles"
        prop_composeWithUnknownHelper
    , testProperty
        "hover resolves custom style bindings across files"
        prop_hoverResolvesCrossFileBinding
    , testProperty
        "hover resolves transitive composite bindings"
        prop_hoverResolvesTransitiveBinding
    , testProperty
        "hover resolves mixed built-in and bound styles in parens"
        prop_hoverResolvesMixedExpr
    , testProperty
        "detectStyleClashes catches direct and shorthand clashes"
        prop_detectStyleClashesBasic
    , testProperty
        "detectStyleClashes ignores same-value overlaps and distinct contexts"
        prop_detectStyleClashesContexts
    , testProperty
        "scanClashesInFiles resolves unique bindings without merging ambiguous locals"
        prop_scanClashesUniqueVsAmbiguous
    ]

--------------------------------------------------------------------------------
-- Arbitrary Instances & Generators
--------------------------------------------------------------------------------

-- | Generate double values that won't format in scientific notation.
genPosDouble :: Gen Double
genPosDouble = do
  n <- choose (1 :: Int, 1000)
  d <- choose (0 :: Int, 99)
  return (fromIntegral n + fromIntegral d / 100.0)

instance Arbitrary S.Size where
  arbitrary =
    oneof
      [ pure S.S0
      , pure S.S0_5
      , pure S.S1
      , pure S.S2
      , pure S.S3
      , pure S.S4
      , pure S.S5
      , pure S.S6
      , pure S.S7
      , pure S.S8
      , pure S.S9
      , pure S.S10
      , pure S.S11
      , pure S.S12
      , pure S.S13
      , pure S.S14
      , pure S.S15
      , S.Rem <$> genPosDouble
      , S.Px <$> genPosDouble
      , S.Vh <$> genPosDouble
      , S.Vw <$> genPosDouble
      , S.Percent <$> genPosDouble
      , S.Mm <$> genPosDouble
      , S.Em <$> genPosDouble
      ]

genColor :: Gen S.Color
genColor =
  elements
    [ S.Gray
    , S.Red
    , S.Blue
    , S.Indigo
    , S.Yellow
    , S.Amber
    , S.White
    , S.Black
    , S.Transparent
    ]

sizeToHaskell :: S.Size -> Gen Text
sizeToHaskell sz = do
  prefix <- elements ["", "S."]
  case sz of
    S.S0 -> return $ prefix <> "S0"
    S.S0_5 -> return $ prefix <> "S0_5"
    S.S1 -> return $ prefix <> "S1"
    S.S2 -> return $ prefix <> "S2"
    S.S3 -> return $ prefix <> "S3"
    S.S4 -> return $ prefix <> "S4"
    S.S5 -> return $ prefix <> "S5"
    S.S6 -> return $ prefix <> "S6"
    S.S7 -> return $ prefix <> "S7"
    S.S8 -> return $ prefix <> "S8"
    S.S9 -> return $ prefix <> "S9"
    S.S10 -> return $ prefix <> "S10"
    S.S11 -> return $ prefix <> "S11"
    S.S12 -> return $ prefix <> "S12"
    S.S13 -> return $ prefix <> "S13"
    S.S14 -> return $ prefix <> "S14"
    S.S15 -> return $ prefix <> "S15"
    S.Rem d -> genCon prefix "Rem" d
    S.Px d -> genCon prefix "Px" d
    S.Vh d -> genCon prefix "Vh" d
    S.Vw d -> genCon prefix "Vw" d
    S.Percent d -> genCon prefix "Percent" d
    S.Mm d -> genCon prefix "Mm" d
    S.Em d -> genCon prefix "Em" d
  where
    genCon prefix con d = do
      innerPrefix <- elements ["", "S."]
      let valStr = T.pack (show d)
      elements
        [ prefix <> con <> " " <> valStr
        , prefix <> con <> " (" <> valStr <> ")"
        , innerPrefix <> prefix <> con <> " (" <> valStr <> ")"
        ]

colorToHaskell :: S.Color -> Gen Text
colorToHaskell c = do
  prefix <- elements ["", "S."]
  let name = T.pack (show c)
  elements
    [ prefix <> name
    , "(" <> prefix <> name <> ")"
    ]

wrapNoise :: Text -> Gen Text
wrapNoise expr = do
  s1 <- genSpaces
  s2 <- genSpaces
  useParens <- arbitrary
  if useParens
    then do
      s3 <- genSpaces
      s4 <- genSpaces
      return $ s1 <> "(" <> s3 <> expr <> s4 <> ")" <> s2
    else
      return $ s1 <> expr <> s2
  where
    genSpaces = do
      n <- choose (0, 3)
      return $ T.replicate n " "

--------------------------------------------------------------------------------
-- Properties
-- All properties check that when we construct a style via Megaparsec scanner,
-- it evaluates to the same Prop list as evaluating it in Haskell directly.
--------------------------------------------------------------------------------

prop_stringLiteral :: Property
prop_stringLiteral = forAll genStringWithEscapes $ \s ->
  let printed = T.pack (show s)
      parsed = parse parseStringLiteral "" printed
   in case parsed of
        Left err ->
          counterexample
            ("String: " <> show s <> "\nPrinted: " <> T.unpack printed <> "\nError: " <> show err)
            False
        Right val -> val === T.pack s
  where
    genStringWithEscapes =
      listOf (elements $ ['a' .. 'z'] ++ ['A' .. 'Z'] ++ ['0' .. '9'] ++ [' ', '\n', '\t', '\\', '"'])

prop_staticStyle :: Property
prop_staticStyle = forAll (elements staticStyles) $ \(name, expected) ->
  forAll (genCall name) $ \callExpr ->
    let parsed = parse parseStatic "" callExpr
     in case parsed of
          Left err -> counterexample ("Expr: " <> T.unpack callExpr <> "\nError: " <> show err) False
          Right val -> val === expected
  where
    genCall name = do
      prefix <- elements ["", "S."]
      return (prefix <> name)

prop_sizeParamHelper :: Text -> (S.Size -> S.Style) -> S.Size -> Property
prop_sizeParamHelper name applyFn sz = forAll genCall $ \callExpr ->
  let parsed = scanContent callExpr
      expected = getProps (applyFn sz)
   in counterexample
        ("Expr: " <> T.unpack callExpr <> "\nExpected: " <> show expected <> "\nParsed: " <> show parsed)
        $ parsed === expected
  where
    genCall = do
      szStr <- sizeToHaskell sz
      fnPrefix <- elements ["", "S."]
      wrapNoise (fnPrefix <> name <> " " <> szStr)

prop_gap :: S.Size -> Property
prop_gap = prop_sizeParamHelper "gap" S.gap

prop_p :: S.Size -> Property
prop_p = prop_sizeParamHelper "p" S.p

prop_fontSize :: Property
prop_fontSize = forAll (choose (-100, 1000)) $ \val ->
  forAll (genCall val) $ \callExpr ->
    let parsed = scanContent callExpr
        expected = getProps (S.fontSize val)
     in counterexample
          ("Expr: " <> T.unpack callExpr <> "\nExpected: " <> show expected <> "\nParsed: " <> show parsed)
          $ parsed === expected
  where
    genCall val = do
      fnPrefix <- elements ["", "S."]
      let valStr = T.pack (show val)
      wrapNoise (fnPrefix <> "fontSize " <> valStr)

prop_opacity :: Property
prop_opacity = forAll (choose (0.0 :: Double, 1.0 :: Double)) $ \val ->
  forAll (genCall val) $ \callExpr ->
    let parsed = scanContent callExpr
        expected = getProps (S.opacity val)
     in counterexample
          ("Expr: " <> T.unpack callExpr <> "\nExpected: " <> show expected <> "\nParsed: " <> show parsed)
          $ parsed === expected
  where
    genCall val = do
      fnPrefix <- elements ["", "S."]
      let valStr = T.pack (show val)
      valStrWrapped <- elements [valStr, "(" <> valStr <> ")"]
      wrapNoise (fnPrefix <> "opacity " <> valStrWrapped)

prop_bg :: Property
prop_bg = forAll genColor $ \c ->
  forAll (choose (0, 100)) $ \tone ->
    forAll (genCall c tone) $ \callExpr ->
      let parsed = scanContent callExpr
          expected = getProps (S.bg c tone)
       in counterexample
            ("Expr: " <> T.unpack callExpr <> "\nExpected: " <> show expected <> "\nParsed: " <> show parsed)
            $ parsed === expected
  where
    genCall c tone = do
      fnPrefix <- elements ["", "S."]
      cStr <- colorToHaskell c
      let toneStr = T.pack (show tone)
      wrapNoise (fnPrefix <> "bg " <> cStr <> " " <> toneStr)

prop_bgAlpha :: Property
prop_bgAlpha = forAll genColor $ \c ->
  forAll (choose (0, 100)) $ \tone ->
    forAll (choose (0, 100)) $ \alpha ->
      forAll (genCall c tone alpha) $ \callExpr ->
        let parsed = scanContent callExpr
            expected = getProps (S.bgAlpha c tone alpha)
         in counterexample
              ("Expr: " <> T.unpack callExpr <> "\nExpected: " <> show expected <> "\nParsed: " <> show parsed)
              $ parsed === expected
  where
    genCall c tone alpha = do
      fnPrefix <- elements ["", "S."]
      cStr <- colorToHaskell c
      let toneStr = T.pack (show tone)
          alphaStr = T.pack (show alpha)
      wrapNoise (fnPrefix <> "bgAlpha " <> cStr <> " " <> toneStr <> " " <> alphaStr)

genSafeString :: Gen Text
genSafeString = do
  s <- listOf1 (elements (['a' .. 'z'] ++ ['A' .. 'Z'] ++ ['0' .. '9'] ++ ['-']))
  return $ T.pack s

prop_varParamHelper :: Text -> (Text -> S.Style) -> Property
prop_varParamHelper name applyFn = forAll genSafeString $ \v ->
  forAll (genCall v) $ \callExpr ->
    let parsed = scanContent callExpr
        expected = getProps (applyFn v)
     in counterexample
          ("Expr: " <> T.unpack callExpr <> "\nExpected: " <> show expected <> "\nParsed: " <> show parsed)
          $ parsed === expected
  where
    genCall v = do
      fnPrefix <- elements ["", "S."]
      wrapNoise (fnPrefix <> name <> " \"" <> v <> "\"")

prop_varAlphaParamHelper :: Text -> (Text -> Int -> S.Style) -> Property
prop_varAlphaParamHelper name applyFn = forAll genSafeString $ \v ->
  forAll (choose (0, 100)) $ \alpha ->
    forAll (genCall v alpha) $ \callExpr ->
      let parsed = scanContent callExpr
          expected = getProps (applyFn v alpha)
       in counterexample
            ("Expr: " <> T.unpack callExpr <> "\nExpected: " <> show expected <> "\nParsed: " <> show parsed)
            $ parsed === expected
  where
    genCall v alpha = do
      fnPrefix <- elements ["", "S."]
      wrapNoise (fnPrefix <> name <> " \"" <> v <> "\" " <> T.pack (show alpha))

prop_bgVar :: Property
prop_bgVar = prop_varParamHelper "bgVar" S.bgVar

prop_bgVarAlpha :: Property
prop_bgVarAlpha = prop_varAlphaParamHelper "bgVarAlpha" S.bgVarAlpha

prop_textVar :: Property
prop_textVar = prop_varParamHelper "textVar" S.textVar

prop_borderVar :: Property
prop_borderVar = prop_varParamHelper "borderVar" S.borderVar

prop_borderVarAlpha :: Property
prop_borderVarAlpha = prop_varAlphaParamHelper "borderVarAlpha" S.borderVarAlpha

prop_css :: Property
prop_css = forAll genSafeString $ \n ->
  forAll genSafeString $ \p ->
    forAll genSafeString $ \v ->
      forAll (genCall n p v) $ \callExpr ->
        let parsed = scanContent callExpr
            expected = getProps (S.css n p v)
         in counterexample
              ("Expr: " <> T.unpack callExpr <> "\nExpected: " <> show expected <> "\nParsed: " <> show parsed)
              $ parsed === expected
  where
    genCall n p v = do
      fnPrefix <- elements ["", "S."]
      let nStr = "\"" <> n <> "\""
          pStr = "\"" <> p <> "\""
          vStr = "\"" <> v <> "\""
      wrapNoise (fnPrefix <> "css " <> nStr <> " " <> pStr <> " " <> vStr)

prop_cssPrime :: Property
prop_cssPrime = forAll genSafeString $ \n ->
  forAll (listOf1 ((,) <$> genSafeString <*> genSafeString)) $ \decls ->
    forAll (genCall n decls) $ \callExpr ->
      let parsed = scanContent callExpr
          expected = getProps (S.css' n decls)
       in counterexample
            ("Expr: " <> T.unpack callExpr <> "\nExpected: " <> show expected <> "\nParsed: " <> show parsed)
            $ parsed === expected
  where
    genCall n decls = do
      fnPrefix <- elements ["", "S."]
      let nStr = "\"" <> n <> "\""
          declStr = "[" <> T.intercalate ", " (map (\(p, v) -> "(\"" <> p <> "\", \"" <> v <> "\")") decls) <> "]"
      wrapNoise (fnPrefix <> "css' " <> nStr <> " " <> declStr)

prop_media :: Property
prop_media = forAll genSafeString $ \q ->
  forAll genSubStyle $ \(subStr, subProps) ->
    forAll (genCall q subStr) $ \callExpr ->
      let parsed = scanContent callExpr
          expected = map (S.mediaProp q) subProps
       in counterexample
            ("Expr: " <> T.unpack callExpr <> "\nExpected: " <> show expected <> "\nParsed: " <> show parsed)
            $ parsed === expected
  where
    genSubStyle =
      oneof
        [ do
            (name, props) <- elements staticStyles
            prefix <- elements ["", "S."]
            return (prefix <> name, props)
        , do
            sz <- arbitrary
            szStr <- sizeToHaskell sz
            prefix <- elements ["", "S."]
            return (prefix <> "gap " <> szStr, getProps (S.gap sz))
        ]
    genCall q subStr = do
      fnPrefix <- elements ["", "S."]
      let qStr = "\"" <> q <> "\""
      wrapNoise (fnPrefix <> "media " <> qStr <> " " <> subStr)

prop_mixedContent :: Property
prop_mixedContent = forAll (listOf genItem) $ \items ->
  let fileContent = T.unlines (map fst items)
      expected = concatMap snd items
      parsed = scanContent fileContent
   in counterexample
        ( "Content:\n"
            <> T.unpack fileContent
            <> "\nExpected: "
            <> show expected
            <> "\nParsed: "
            <> show parsed
        )
        $ parsed === expected
  where
    genItem =
      oneof
        [ do
            sz <- arbitrary
            szStr <- sizeToHaskell sz
            prefix <- elements ["", "S."]
            expr <- wrapNoise (prefix <> "gap " <> szStr)
            return (expr, getProps (S.gap sz))
        , do
            word <-
              elements
                [ "module"
                , "import"
                , "where"
                , "Main"
                , "myWidget"
                , "::"
                , "DomBuilder"
                , "->"
                , "text"
                , "\"Hello\""
                , "class"
                , "instance"
                , "="
                , "+"
                , ","
                , "{"
                , "}"
                ]
            return (word, [])
        ]

prop_styleExprComposition :: Property
prop_styleExprComposition = forAll genStyleExpr $ \(expr, expected) ->
  let parsed = scanContent expr
   in counterexample
        ("Expr: " <> T.unpack expr <> "\nExpected: " <> show expected <> "\nParsed: " <> show parsed)
        $ parsed === expected

prop_composeWithUnknownHelper :: Property
prop_composeWithUnknownHelper =
  forAll genStyleExpr $ \(beforeExpr, beforeProps) ->
    forAll genStyleExpr $ \(afterExpr, afterProps) ->
      forAll (elements ["S.borderStoneBorder", "S.bgObsidian", "customHelperStyle"]) $ \helper ->
        let expr = "(" <> beforeExpr <> " <> " <> helper <> " <> " <> afterExpr <> ") $ do"
            parsed = scanContent expr
            expected = beforeProps ++ afterProps
         in counterexample
              ("Expr: " <> T.unpack expr <> "\nExpected: " <> show expected <> "\nParsed: " <> show parsed)
              $ parsed === expected

prop_hoverResolvesCrossFileBinding :: Property
prop_hoverResolvesCrossFileBinding =
  forAll genSafeString $ \varName ->
    forAll (elements ["", "S.", "Colors."]) $ \qual ->
      let defsFile =
            T.unlines
              [ "bgCustom :: Style"
              , "bgCustom = bgVar \"" <> varName <> "\""
              ]
          usageFile = "myWidget = divS (" <> qual <> "hover " <> qual <> "bgCustom) $ pure ()"
          parsed = scanContents [defsFile, usageFile]
          expectedHover = map S.hoverProp (getProps (S.bgVar varName))
       in counterexample
            ("Parsed: " <> show parsed <> "\nExpected hover: " <> show expectedHover)
            $ all (`elem` parsed) expectedHover

prop_hoverResolvesTransitiveBinding :: Property
prop_hoverResolvesTransitiveBinding =
  forAll genColor $ \c ->
    forAll (choose (0, 12)) $ \tone ->
      let fileA = "baseTone = S.bg S." <> T.pack (show c) <> " " <> T.pack (show tone)
          fileB = "compositeTone = baseTone <> S.border1"
          fileC = "widget = S.hover compositeTone"
          parsed = scanContents [fileC, fileB, fileA]
          expectedHover = map S.hoverProp (getProps (S.bg c tone <> S.border1))
       in counterexample
            ("Parsed: " <> show parsed <> "\nExpected hover: " <> show expectedHover)
            $ all (`elem` parsed) expectedHover

prop_hoverResolvesMixedExpr :: Property
prop_hoverResolvesMixedExpr =
  once $
    let dslFile =
          "translateYNeg4 = css \"-translate-y-4\" \"transform\" \"translateY(calc(var(--size-4) * -1))\""
        styleFile = "stagedResourceCard = S.hover (S.z 30 <> S.translateYNeg4)"
        parsed = scanContents [dslFile, styleFile]
        expected =
          map S.hoverProp $
            getProps
              (S.z 30 <> S.css "-translate-y-4" "transform" "translateY(calc(var(--size-4) * -1))")
     in counterexample
          ("Parsed: " <> show parsed <> "\nExpected: " <> show expected)
          $ all (`elem` parsed) expected

genStyleExpr :: Gen (Text, [Prop])
genStyleExpr = genStyleExprWithDepth 2

genStyleExprWithDepth :: Int -> Gen (Text, [Prop])
genStyleExprWithDepth depth
  | depth <= 0 = oneof [genStatic, genParam]
  | otherwise =
      oneof
        [ genStatic
        , genParam
        , genCompose depth
        , genModifier depth
        ]
  where
    genStatic = do
      (name, props) <- elements staticStyles
      prefix <- elements ["", "S."]
      return (prefix <> name, props)
    genParam = do
      sz <- arbitrary
      szStr <- sizeToHaskell sz
      prefix <- elements ["", "S."]
      return (prefix <> "gap " <> szStr, getProps (S.gap sz))
    genCompose d = do
      (expr1, props1) <- genStyleExprWithDepth (d - 1)
      (expr2, props2) <- genStyleExprWithDepth (d - 1)
      let combined = expr1 <> " <> " <> expr2
      return (combined, props1 ++ props2)
    genModifier d = do
      (expr, props) <- genStyleExprWithDepth (d - 1)
      prefix <- elements ["", "S."]
      modifier <- elements ["hover", "active", "lastChild"]
      let modifierFn = case modifier of
            "hover" -> S.hoverProp
            "active" -> S.activeProp
            "lastChild" -> S.lastChildProp
            _ -> id
      let expr' =
            if " " `T.isInfixOf` expr || "." `T.isInfixOf` expr || "$" `T.isInfixOf` expr
              then "(" <> expr <> ")"
              else expr
      return (prefix <> modifier <> " " <> expr', map modifierFn props)

--------------------------------------------------------------------------------
-- Clash Detection Tests
--------------------------------------------------------------------------------

prop_detectStyleClashesBasic :: Property
prop_detectStyleClashesBasic =
  once $
    conjoin
      [ counterexample "direct bg clash" $
          length (detectStyleClashes (S.bg S.Gray 10 <> S.bg S.Red 5)) === 1
      , counterexample "shorthand padding clash deduplicated to 1" $
          length (detectStyleClashes (S.px S.S3 <> S.p S.S2)) === 1
      , counterexample "flex shorthand vs flex-grow clash" $
          length (detectStyleClashes (S.flex1 <> S.grow)) === 1
      , counterexample "same pseudo context clash" $
          length (detectStyleClashes (S.hover (S.bg S.Gray 8) <> S.hover (S.bg S.Red 5))) === 1
      ]

prop_detectStyleClashesContexts :: Property
prop_detectStyleClashesContexts =
  once $
    conjoin
      [ counterexample "same-value overlap (flex <> flexCol) is not a clash" $
          detectStyleClashes (S.flex <> S.flexCol) === []
      , counterexample "repeated identical class is not a clash" $
          detectStyleClashes (S.border1 <> S.border1) === []
      , counterexample "base vs hover does not clash" $
          detectStyleClashes (S.bg S.Gray 10 <> S.hover (S.bg S.Gray 8)) === []
      , counterexample "base vs focus pseudo does not clash" $
          detectStyleClashes (S.border S.Gray 10 <> S.pseudo "focus" (S.border S.Yellow 5)) === []
      , counterexample "base vs media query does not clash" $
          detectStyleClashes (S.textBlack <> S.media "print" S.textWhite) === []
      , counterexample "base vs customSelector does not clash" $
          detectStyleClashes (S.mt S.S2 <> S.spaceY2) === []
      ]

prop_scanClashesUniqueVsAmbiguous :: Property
prop_scanClashesUniqueVsAmbiguous =
  once $
    let styleFile =
          ( "Style.hs"
          , T.unlines
              [ "module Style (cardBase, cardScreen, textboxBase) where"
              , "cardBase = S.wFull <> S.flexCol"
              , "cardScreen = S.w (S.Vh 16) <> S.p S.S2"
              , "textboxBase = S.flex1 <> S.grow"
              ]
          )
        cardFile =
          ( "Card.hs"
          , T.unlines
              [ "a = Style.cardBase <> Style.cardScreen"
              , "b = Style.textboxBase <> S.p S.S2"
              ]
          )
        localFile1 =
          ( "Local1.hs"
          , T.unlines
              [ "extraStyle = S.text S.Gray 4 <> S.p S.S1"
              , "widget = divS rowStyle"
              , "  where"
              , "    rowStyle = S.flexRow <> S.gap S.S2"
              ]
          )
        localFile2 =
          ( "Local2.hs"
          , T.unlines
              [ "extraStyle = S.text S.Red 5 <> S.p S.S2"
              , "otherWidget rowStyle = divS (S.flexCol <> S.gap S.S1 <> rowStyle)"
              ]
          )
        clashes = scanClashesInFiles [styleFile, cardFile, localFile1, localFile2]
        summary =
          map
            (\lc -> (lc.clashFile, lc.clashLine, lc.clashDetail.clashFirstClass, lc.clashDetail.clashSecondClass))
            clashes
     in summary
          === [ ("Style.hs", 4, "flex-1", "grow")
              , ("Card.hs", 1, "w-full", "w-vh-16")
              ]
