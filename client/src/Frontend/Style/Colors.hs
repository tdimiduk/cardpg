{-# LANGUAGE OverloadedStrings #-}

-- | Semantic color tokens for the CardPG dark-fantasy theme.
--
-- All theme colors reference CSS custom properties defined in
-- @client/static/base.css@ via 'bgVar', 'bgVarAlpha', 'textVar',
-- 'borderVar', and 'borderVarAlpha' so @gen-css@ generates unique,
-- collision-free atomic classes.
module Frontend.Style.Colors
  ( -- * Surfaces (Obsidian & Stone)
    bgObsidian
  , bgStoneDark
  , bgStoneMed
  , bgStoneLight
  , hoverBgStoneLight
  , bgStoneDark50
  , bgStoneDark85
  , bgStoneDark92
  , bgStoneDark98
  , bgStoneMed40
  , bgStoneLight50
  , bgOverlay
  , bgOverlayDim
  , bgMysticArt

    -- * Borders
  , borderStoneDark
  , borderStoneMed
  , borderStoneLight
  , borderStoneBorder
  , borderGoldBright
  , borderGoldMuted
  , borderWhiteSubtle
  , hoverBorderWhiteMuted
  , borderRingActive
  , borderRingDefeated

    -- * Text
  , textGoldBright
  , textGoldMuted
  , textCrimsonLight
  , textEmerald

    -- * Accents & Effects
  , bgCrimsonDim
  , ringDiscard
  , shadowGoldActive
  ) where

import Reflex.AtomicCss.DSL
  ( Color (..)
  , Style
  , bgAlpha
  , bgStoneDark
  , bgStoneMed
  , bgVar
  , bgVarAlpha
  , borderAlpha
  , borderGoldBright
  , borderGoldMuted
  , borderStoneMed
  , borderVar
  , css
  , hover
  , textGoldBright
  , textGoldMuted
  , textVar
  )

--------------------------------------------------------------------------------
-- Surfaces (Obsidian & Stone)
--------------------------------------------------------------------------------

bgObsidian :: Style
bgObsidian = bgVar "obsidian"

bgStoneLight :: Style
bgStoneLight = bgVar "stone-light"

hoverBgStoneLight :: Style
hoverBgStoneLight = hover (bgVar "stone-light")

bgStoneDark50 :: Style
bgStoneDark50 = bgVarAlpha "stone-dark" 50

-- | Standard semi-opaque card / widget textbox surface (85% stone-dark).
bgStoneDark85 :: Style
bgStoneDark85 = bgVarAlpha "stone-dark" 85

-- | Elevated translucent panel surface (92% stone-dark).
bgStoneDark92 :: Style
bgStoneDark92 = bgVarAlpha "stone-dark" 92

-- | Modal container surface (98% stone-dark).
bgStoneDark98 :: Style
bgStoneDark98 = bgVarAlpha "stone-dark" 98

-- | Subtle translucent lane surface (40% stone-med).
bgStoneMed40 :: Style
bgStoneMed40 = bgVarAlpha "stone-med" 40

-- | Subtle divider surface (50% stone-light).
bgStoneLight50 :: Style
bgStoneLight50 = bgVarAlpha "stone-light" 50

-- | Standard modal backdrop overlay (75% black).
bgOverlay :: Style
bgOverlay = bgAlpha Black 12 75

-- | Lighter dimming overlay (50% black).
bgOverlayDim :: Style
bgOverlayDim = bgAlpha Black 12 50

-- | Radial vignette background for card artwork frames.
bgMysticArt :: Style
bgMysticArt =
  css
    "bg-mystic-art"
    "background"
    "radial-gradient(circle, var(--color-stone-light) 0%, var(--color-stone-dark) 100%)"

--------------------------------------------------------------------------------
-- Borders
--------------------------------------------------------------------------------

borderStoneDark :: Style
borderStoneDark = borderVar "stone-dark"

borderStoneLight :: Style
borderStoneLight = borderVar "stone-light"

borderStoneBorder :: Style
borderStoneBorder = borderVar "stone-border"

borderWhiteSubtle :: Style
borderWhiteSubtle = borderAlpha White 0 20

hoverBorderWhiteMuted :: Style
hoverBorderWhiteMuted = hover (borderAlpha White 0 50)

borderRingActive :: Style
borderRingActive = css "border-ring-active" "border" "2px dashed var(--color-gold-bright)"

borderRingDefeated :: Style
borderRingDefeated = css "border-ring-defeated" "border" "2px dashed var(--color-crimson-dark)"

--------------------------------------------------------------------------------
-- Text
--------------------------------------------------------------------------------

textCrimsonLight :: Style
textCrimsonLight = textVar "crimson-light"

textEmerald :: Style
textEmerald = textVar "emerald"

--------------------------------------------------------------------------------
-- Accents & Effects
--------------------------------------------------------------------------------

bgCrimsonDim :: Style
bgCrimsonDim = bgVarAlpha "crimson" 40

ringDiscard :: Style
ringDiscard = css "ring-discard" "box-shadow" "0 0 0 3px var(--color-crimson-bright)"

shadowGoldActive :: Style
shadowGoldActive = css "shadow-gold-active" "box-shadow" "0 0 15px var(--color-gold-glow-strong)"
