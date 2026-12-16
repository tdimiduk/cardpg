{-# LANGUAGE OverloadedStrings #-}

-- | Core types and functions for the purpose-built CSS system.
--
-- This module provides the foundational types for composable, type-safe
-- CSS utilities. Styles compose with (<>) and produce utility CSS classes.
--
-- @
-- cardStyle :: Style
-- cardStyle = flexCol <> (S.bg S.Gray 10) <> roundedXl <> shadowXl
--
-- widget = divS cardStyle $ text "Hello"
-- @
module Reflex.AtomicCss.Core
  ( -- * Core Types
    Prop (..)
  , Style (..)
  , getProps

    -- * Clash Detection
  , ModifierContext (..)
  , StyleClash (..)
  , propModifierContext
  , detectClashes
  , detectStyleClashes

    -- * Atomic Constructors
  , css
  , css'
  , cls
  , customSelector

    -- * Modifiers
  , hover
  , hoverProp
  , active
  , activeProp
  , pseudo
  , pseudoProp
  , media
  , mediaProp
  , lastChild
  , lastChildProp

    -- * Rendering
  , classNames
  , renderAll
  , renderProp

    -- * Utilities
  , escapeCss
  , tshow
  ) where

import Data.List (nubBy)
import Data.Map.Strict qualified as Map
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as T

--------------------------------------------------------------------------------
-- Core Types
--------------------------------------------------------------------------------

-- | A single CSS rule: class name + property declarations.
data Prop = Prop
  { propClassName :: !Text
  -- ^ The class name (e.g. "flex-col", "hover\\:bg-slate-700")
  , propSelector :: !Text
  -- ^ The full CSS selector (e.g. ".flex-col", ".hover\\:bg-slate-700:hover")
  , propDecls :: ![(Text, Text)]
  -- ^ CSS property declarations (e.g. [("display","flex")])
  , propMediaQuery :: !(Maybe Text)
  -- ^ Optional media query (e.g. "print", "(min-width: 768px)")
  , propPseudos :: ![Text]
  -- ^ Applied pseudo-classes (e.g. ["hover"], ["focus"], ["last-child"])
  , propIsCustomSelector :: !Bool
  -- ^ True for rules created via 'customSelector' with arbitrary selectors
  }
  deriving (Show, Eq)

-- | The selector/media context in which a 'Prop' applies.
-- Two declarations can only clash if they share the same 'ModifierContext'.
data ModifierContext = ModifierContext
  { ctxMediaQuery :: !(Maybe Text)
  , ctxPseudos :: ![Text]
  , ctxCustomSelector :: !(Maybe Text)
  }
  deriving (Show, Eq, Ord)

-- | Extract the 'ModifierContext' for a 'Prop'.
propModifierContext :: Prop -> ModifierContext
propModifierContext p =
  ModifierContext
    { ctxMediaQuery = p.propMediaQuery
    , ctxPseudos = p.propPseudos
    , ctxCustomSelector = if p.propIsCustomSelector then Just p.propSelector else Nothing
    }

-- | A detected CSS property clash between two rules in the same 'ModifierContext'.
data StyleClash = StyleClash
  { clashProperty :: !Text
  -- ^ Canonical CSS property name that clashed (e.g. "padding-left", "width")
  , clashContext :: !ModifierContext
  -- ^ Modifier context shared by both rules
  , clashFirstClass :: !Text
  -- ^ Class name of the earlier rule
  , clashFirstDecl :: !(Text, Text)
  -- ^ Original (property, value) declaration of the earlier rule
  , clashSecondClass :: !Text
  -- ^ Class name of the later rule
  , clashSecondDecl :: !(Text, Text)
  -- ^ Original (property, value) declaration of the later rule
  }
  deriving (Show, Eq)

-- | A composable collection of CSS properties. Compose with (<>):
--
-- @
-- myStyle = flexCol <> gap 4 <> (S.bg S.Gray 10)
-- classes = classNames myStyle   -- "flex-col gap-4 bg-slate-800"
-- @
newtype Style = Style [Prop]
  deriving (Show, Eq)

getProps :: Style -> [Prop]
getProps (Style props) = props

instance Semigroup Style where
  Style a <> Style b = Style (a <> b)

instance Monoid Style where
  mempty = Style []

--------------------------------------------------------------------------------
-- Atomic Constructors
--------------------------------------------------------------------------------

-- | Define a single-property atomic style.
--
-- @
-- flexCol = css' "flex-col" [("display","flex"), ("flex-direction","column")]
-- (S.bg S.Gray 10) = css "bg-slate-800" "background-color" "#1e293b"
-- @
css :: Text -> Text -> Text -> Style
css name property value =
  Style [Prop name ("." <> escapeCss name) [(property, value)] Nothing [] False]

-- | Define a multi-property atomic style.
css' :: Text -> [(Text, Text)] -> Style
css' name decls =
  Style [Prop name ("." <> escapeCss name) decls Nothing [] False]

-- | Define a custom selector style with custom class name, selector and declarations.
customSelector :: Text -> Text -> [(Text, Text)] -> Style
customSelector name selector decls =
  Style [Prop name selector decls Nothing [] True]

-- | An external class name with no generated CSS.
-- Use for classes defined elsewhere (e.g. "action", "scaler-target").
cls :: Text -> Style
cls name =
  Style [Prop name ("." <> name) [] Nothing [] False]

--------------------------------------------------------------------------------
-- Modifiers
--------------------------------------------------------------------------------

-- | Apply a style only on :hover.
--
-- @
-- cardHover = hover (S.bg S.Gray 9)
-- @
hover :: Style -> Style
hover (Style props) = Style (map hoverProp props)

-- | Add hover styling to a single Prop. Useful for GenCss generation.
hoverProp :: Prop -> Prop
hoverProp p =
  p
    { propClassName = "hover\\:" <> p.propClassName
    , propSelector = "." <> escapeCss ("hover:" <> p.propClassName) <> ":hover"
    , propPseudos = p.propPseudos ++ ["hover"]
    }

-- | Apply a style only on :active.
active :: Style -> Style
active (Style props) = Style (map activeProp props)

-- | Add active styling to a single Prop. Useful for GenCss generation.
activeProp :: Prop -> Prop
activeProp p =
  p
    { propClassName = "active\\:" <> p.propClassName
    , propSelector = "." <> escapeCss ("active:" <> p.propClassName) <> ":active"
    , propPseudos = p.propPseudos ++ ["active"]
    }

-- | Apply a style with a custom pseudo-class.
--
-- @
-- focusVisible = pseudo "focus-visible" ((S.ring S.Blue 5) . ring2)
-- @
pseudo :: Text -> Style -> Style
pseudo pseudoClass (Style props) = Style (map (pseudoProp pseudoClass) props)

-- | Add pseudo-class styling to a single Prop.
pseudoProp :: Text -> Prop -> Prop
pseudoProp pseudoClass p =
  p
    { propClassName = pseudoClass <> "\\:" <> p.propClassName
    , propSelector =
        "." <> escapeCss (pseudoClass <> ":" <> p.propClassName) <> ":" <> pseudoClass
    , propPseudos = p.propPseudos ++ [pseudoClass]
    }

-- | Wrap a style in a @media query.
--
-- @
-- printOnly = media "print" textBlack
-- responsive = media "(min-width: 768px)" (fontSize 18)
-- @
media :: Text -> Style -> Style
media query (Style props) = Style (map (mediaProp query) props)

-- | Add media query styling to a single Prop.
mediaProp :: Text -> Prop -> Prop
mediaProp q p =
  p
    { propClassName = mediaPrefix <> "\\:" <> p.propClassName
    , propSelector = "." <> escapeCss (mediaPrefix <> ":" <> p.propClassName)
    , propMediaQuery = Just q
    }
  where
    -- Use a short prefix for the class name
    mediaPrefix = T.filter (\c -> c /= ' ' && c /= '(' && c /= ')' && c /= ':') q

-- | Apply a style to the last child.
lastChild :: Style -> Style
lastChild (Style props) = Style (map lastChildProp props)

-- | Add last-child styling to a single Prop.
lastChildProp :: Prop -> Prop
lastChildProp prop =
  prop
    { propClassName = "last\\:" <> prop.propClassName
    , propSelector = "." <> escapeCss ("last:" <> prop.propClassName) <> ":last-child"
    , propPseudos = prop.propPseudos ++ ["last-child"]
    }

--------------------------------------------------------------------------------
-- Clash Detection
--------------------------------------------------------------------------------

-- | Expand CSS shorthand properties into the constituent longhands they affect.
expandCssShorthand :: Text -> [Text]
expandCssShorthand = \case
  "padding" -> ["padding-top", "padding-right", "padding-bottom", "padding-left"]
  "margin" -> ["margin-top", "margin-right", "margin-bottom", "margin-left"]
  "inset" -> ["top", "right", "bottom", "left"]
  "overflow" -> ["overflow-x", "overflow-y"]
  "border-width" -> ["border-top-width", "border-right-width", "border-bottom-width", "border-left-width"]
  "border" ->
    [ "border-top-width"
    , "border-right-width"
    , "border-bottom-width"
    , "border-left-width"
    , "border-color"
    , "border-style"
    ]
  "flex" -> ["flex-grow", "flex-shrink", "flex-basis"]
  "background" -> ["background-color", "background-image"]
  other -> [other]

-- | Detect CSS property clashes within a list of 'Prop's.
--
-- Two rules clash when they share the same 'ModifierContext', affect the same
-- (possibly shorthand-expanded) CSS property, have different class names, and
-- declare different values. Clashes between the same pair of classes in the
-- same context are deduplicated so shorthand overlaps report once.
detectClashes :: [Prop] -> [StyleClash]
detectClashes props =
  let entries =
        [ ((propModifierContext p, expandedProp), (p.propClassName, (origProp, val)))
        | p <- props
        , (origProp, val) <- p.propDecls
        , expandedProp <- expandCssShorthand origProp
        ]
      step (seen, reportedPairs, clashes) (key@(ctx, cssProp), cur@(clsName, curDecl@(_, curVal))) =
        case Map.lookup key seen of
          Nothing ->
            (Map.insert key cur seen, reportedPairs, clashes)
          Just (prevCls, prevDecl@(_, prevVal))
            | prevCls == clsName || prevVal == curVal ->
                (seen, reportedPairs, clashes)
            | Set.member (ctx, prevCls, clsName) reportedPairs ->
                (Map.insert key cur seen, reportedPairs, clashes)
            | otherwise ->
                let clash =
                      StyleClash
                        { clashProperty = cssProp
                        , clashContext = ctx
                        , clashFirstClass = prevCls
                        , clashFirstDecl = prevDecl
                        , clashSecondClass = clsName
                        , clashSecondDecl = curDecl
                        }
                 in ( Map.insert key cur seen
                    , Set.insert (ctx, prevCls, clsName) reportedPairs
                    , clash : clashes
                    )
      (_, _, revClashes) = foldl' step (Map.empty, Set.empty, []) entries
   in reverse revClashes

-- | Detect CSS property clashes within a 'Style'.
detectStyleClashes :: Style -> [StyleClash]
detectStyleClashes = detectClashes . getProps

--------------------------------------------------------------------------------
-- Rendering
--------------------------------------------------------------------------------

-- | Extract the space-separated class names from a Style.
classNames :: Style -> Text
classNames (Style props) = T.unwords $ map (.propClassName) props

-- | Render a list of Props to CSS text (for file generation).
-- Deduplicates by class name.
renderAll :: [Prop] -> Text
renderAll = T.unlines . map renderProp . nubBy (\a b -> a.propClassName == b.propClassName)

-- | Render a single Prop to a CSS rule string.
renderProp :: Prop -> Text
renderProp (Prop _ _ [] _ _ _) = "" -- cls-only props produce no CSS
renderProp (Prop _ sel decls mQuery _ _) =
  case mQuery of
    Nothing -> rule
    Just q -> "@media " <> q <> " { " <> rule <> " }"
  where
    rule = sel <> " { " <> T.intercalate "; " (map renderDecl decls) <> " }"
    renderDecl (prop, val) = prop <> ": " <> val

--------------------------------------------------------------------------------
-- Utilities
--------------------------------------------------------------------------------

-- | Escape special characters for CSS class selectors.
escapeCss :: Text -> Text
escapeCss = T.concatMap escapeChar
  where
    escapeChar c
      | c `elem` ("!\"#$%&'()*+,./:;<=>?@[\\]^`{|}~ " :: String) = "\\" <> T.singleton c
      | otherwise = T.singleton c

-- | Show a value as Text.
tshow :: (Show a) => a -> Text
tshow = T.pack . show
