{-# LANGUAGE OverloadedStrings #-}

-- | Thin wrapper around Reflex.AtomicCss.Common that exposes generic element helpers
-- alongside CardPG game-specific icon and text styles.
module Frontend.Style.Common
  ( module Reflex.AtomicCss.Common

    -- * Composite Styles (multi-atom combinations)
  , iconBlock
  , iconResponsive
  , iconInline
  , textGoldBright
  , textGoldMuted
  , textCrimsonLight
  , bgCrimsonDim
  , textEmerald
  ) where

import Frontend.Style.DSL (textGoldBright, textGoldMuted)
import Frontend.Style.DSL qualified as S
import Reflex.AtomicCss.Common

--------------------------------------------------------------------------------
-- Composite Styles (multi-atom combinations)
--------------------------------------------------------------------------------

-- | Block icon style (fixed size)
iconBlock :: Style
iconBlock = S.w (S.Rem 2.5) <> S.h (S.Rem 2.5) <> S.fontBold <> S.textXl

-- | Responsive icon (percentage height)
iconResponsive :: Style
iconResponsive =
  S.css "h-30pct" "height" "30%"
    <> S.css "w-auto" "width" "auto"
    <> S.aspectSquare
    <> S.fontBold

-- | Inline icon (fits text line height, vertically centered on text midline)
iconInline :: Style
iconInline =
  S.inlineBlock
    <> S.css "h-0.9em" "height" "0.9em"
    <> S.css "w-auto" "width" "auto"
    <> S.css "align-middle" "vertical-align" "middle"
    <> S.css "icon-inline-nudge" "margin-bottom" "0.1em"

textCrimsonLight :: Style
textCrimsonLight = S.css "text-crimson-light" "color" "#fca5a5"

bgCrimsonDim :: Style
bgCrimsonDim = S.css "bg-crimson-dim" "background-color" "rgba(153, 27, 27, 0.4)"

textEmerald :: Style
textEmerald = S.css "text-emerald" "color" "#10b981"
