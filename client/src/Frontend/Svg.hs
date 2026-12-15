{-# LANGUAGE ImportQualifiedPost #-}
{-# LANGUAGE OverloadedStrings #-}

module Frontend.Svg
  ( svgEl
  , renderSvgShape
  , renderSquare
  , renderCircle
  , renderDiamond
  , renderHexagon
  , svgPath
  ) where

import Data.Map qualified as Map
import Data.Text (Text)
import Reflex.Dom.Core

import Frontend.Style.Common (Style, classNames)

type ElAttrs = Map.Map Text Text

svgXMLNamespace :: Namespace
svgXMLNamespace = "http://www.w3.org/2000/svg"

elAttrNS'
  :: (DomBuilder t m)
  => Maybe Namespace
  -> Text
  -> Map.Map Text Text
  -> m a
  -> m (Element EventResult (DomBuilderSpace m) t, a)
elAttrNS' mns elementTag attrs =
  element elementTag $
    def
      & elementConfig_namespace
      .~ mns
      & initialAttributes
      .~ Map.mapKeys (AttributeName Nothing) attrs

svgEl :: (DomBuilder t m) => Text -> ElAttrs -> m a -> m a
svgEl elementTag attrs child = snd <$> elAttrNS' (Just svgXMLNamespace) elementTag attrs child

svgPath :: (DomBuilder t m) => Text -> m ()
svgPath d = svgEl "path" ("d" =: d) blank

-- | Renders text centered in the SVG with custom Almendra typography, white fill, and thick black outline for maximum legibility.
renderLabel :: (DomBuilder t m) => Maybe Text -> m ()
renderLabel Nothing = blank
renderLabel (Just t) = do
  svgEl
    "text"
    ( "x" =: "50"
        <> "y" =: "49" -- adjusted for baseline centering of Almendra font
        <> "dominant-baseline" =: "central"
        <> "text-anchor" =: "middle"
        <> "font-size" =: "54" -- larger for readability
        <> "font-family" =: "'Almendra', Georgia, serif"
        <> "font-weight" =: "700" -- bold weight for Almendra numbers
        <> "fill" =: "#ffffff" -- high-contrast white fill for all shapes
        <> "stroke" =: "var(--color-obsidian)" -- deep dark outline
        <> "stroke-width" =: "10" -- thick readable border
        <> "stroke-linejoin" =: "round"
        <> "paint-order" =: "stroke fill"
    )
    $ text t

-- | Higher-order parameterized SVG shape builder that handles viewBox scaffolding and labeling.
-- Avoids document-global <defs> IDs (gradients/filters) so icons render reliably even when
-- earlier instances exist inside display:none containers (e.g., hidden tooltips or popovers).
renderSvgShape
  :: (DomBuilder t m)
  => Text
  -- ^ Semantic icon identifier (emitted as data-icon)
  -> Text
  -- ^ Inline CSS filter (e.g. drop-shadow)
  -> Style
  -- ^ Extra classes
  -> Maybe Text
  -- ^ Label text
  -> m ()
  -- ^ SVG shape rendering block (e.g. rect, circle, polygon)
  -> m ()
renderSvgShape iconName cssFilter extraStyle mLabel shapeBuilder = do
  let cls = classNames extraStyle
  svgEl
    "svg"
    ( "viewBox" =: "0 0 100 100"
        <> "class" =: cls
        <> "data-icon" =: iconName
        <> "style" =: ("filter: " <> cssFilter)
    )
    $ do
      shapeBuilder
      renderLabel mLabel

-- | Renders a square icon (Ruby/Red).
renderSquare :: (DomBuilder t m) => Style -> Maybe Text -> m ()
renderSquare extraStyle mLabel =
  renderSvgShape
    "ruby"
    "drop-shadow(0 2px 3px rgba(255, 75, 75, 0.5))"
    extraStyle
    mLabel
    $ do
      svgEl
        "rect"
        ( "x" =: "12.5"
            <> "y" =: "12.5"
            <> "width" =: "75"
            <> "height" =: "75"
            <> "rx" =: "12"
            <> "ry" =: "12"
            <> "fill" =: "#c92a2a"
            <> "stroke" =: "var(--color-gold-muted)"
            <> "stroke-width" =: "3"
        )
        blank
      svgEl
        "rect"
        ( "x" =: "17"
            <> "y" =: "17"
            <> "width" =: "60"
            <> "height" =: "60"
            <> "rx" =: "9"
            <> "ry" =: "9"
            <> "fill" =: "#ff4b4b"
            <> "opacity" =: "0.85"
        )
        blank
      svgEl
        "ellipse"
        ( "cx" =: "38"
            <> "cy" =: "34"
            <> "rx" =: "18"
            <> "ry" =: "14"
            <> "fill" =: "#ffa8a8"
            <> "opacity" =: "0.55"
        )
        blank

-- | Renders a circle icon (Topaz/Yellow).
renderCircle :: (DomBuilder t m) => Style -> Maybe Text -> m ()
renderCircle extraStyle mLabel =
  renderSvgShape
    "topaz"
    "drop-shadow(0 2px 3px rgba(245, 158, 11, 0.5))"
    extraStyle
    mLabel
    $ do
      svgEl
        "circle"
        ( "cx" =: "50"
            <> "cy" =: "50"
            <> "r" =: "40"
            <> "fill" =: "#b45309"
            <> "stroke" =: "var(--color-gold-bright)"
            <> "stroke-width" =: "3"
        )
        blank
      svgEl
        "circle"
        ( "cx" =: "47"
            <> "cy" =: "47"
            <> "r" =: "33"
            <> "fill" =: "#f59e0b"
            <> "opacity" =: "0.9"
        )
        blank
      svgEl
        "ellipse"
        ( "cx" =: "39"
            <> "cy" =: "36"
            <> "rx" =: "16"
            <> "ry" =: "12"
            <> "fill" =: "#ffec99"
            <> "opacity" =: "0.6"
        )
        blank

-- | Renders a diamond icon (Sapphire/Blue).
renderDiamond :: (DomBuilder t m) => Style -> Maybe Text -> m ()
renderDiamond extraStyle mLabel =
  renderSvgShape
    "sapphire"
    "drop-shadow(0 2px 3px rgba(34, 139, 230, 0.5))"
    extraStyle
    mLabel
    $ do
      svgEl
        "rect"
        ( "x" =: "19"
            <> "y" =: "19"
            <> "width" =: "62"
            <> "height" =: "62"
            <> "rx" =: "8"
            <> "ry" =: "8"
            <> "transform" =: "rotate(45 50 50)"
            <> "fill" =: "#1c7ed6"
            <> "stroke" =: "var(--color-silver-bright)"
            <> "stroke-width" =: "3"
        )
        blank
      svgEl
        "rect"
        ( "x" =: "24"
            <> "y" =: "24"
            <> "width" =: "50"
            <> "height" =: "50"
            <> "rx" =: "6"
            <> "ry" =: "6"
            <> "transform" =: "rotate(45 50 50)"
            <> "fill" =: "#228be6"
            <> "opacity" =: "0.9"
        )
        blank
      svgEl
        "ellipse"
        ( "cx" =: "42"
            <> "cy" =: "36"
            <> "rx" =: "14"
            <> "ry" =: "11"
            <> "fill" =: "#a5d8ff"
            <> "opacity" =: "0.55"
        )
        blank

-- | Renders a hexagon icon (Cost Hexagon).
renderHexagon :: (DomBuilder t m) => Style -> Maybe Text -> m ()
renderHexagon extraStyle mLabel =
  renderSvgShape
    "hex"
    "drop-shadow(0 3px 4px rgba(0, 0, 0, 0.6))"
    extraStyle
    mLabel
    $ do
      svgEl
        "polygon"
        ( "points" =: "50,5 95,27.5 95,72.5 50,95 5,72.5 5,27.5"
            <> "fill" =: "var(--color-stone-dark)"
            <> "stroke" =: "var(--color-gold-bright)"
            <> "stroke-width" =: "4.5"
        )
        blank
      svgEl
        "polygon"
        ( "points" =: "50,10 88,29 50,50 12,29"
            <> "fill" =: "var(--color-stone-light)"
            <> "opacity" =: "0.45"
        )
        blank
