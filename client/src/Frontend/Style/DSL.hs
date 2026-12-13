{-# LANGUAGE OverloadedStrings #-}

-- | Thin wrapper around Reflex.AtomicCss.DSL that exposes generic atomic styles
-- alongside CardPG game-specific layout constants.
module Frontend.Style.DSL
  ( module Reflex.AtomicCss.DSL

    -- * Game Sizing & Layout
  , wCard
  , hCard
  , wCardHand
  , spaceXTuckedOverlap
  , originBottom
  , translateYNeg4
  , translateYNeg8
  , scale105
  , aspectCard
  , altarStagingPanel
  , ringDiscard

    -- * Tooltip & Popover Tokens
  , groupHoverBlock
  , bottomFull
  ) where

import Reflex.AtomicCss.DSL

wCard :: Style
wCard = w (Mm 63)

hCard :: Style
hCard = h (Mm 88)

wCardHand :: Style
wCardHand = w (Vh 16)

spaceXTuckedOverlap :: Style
spaceXTuckedOverlap =
  customSelector
    "space-x-tucked-overlap"
    ".space-x-tucked-overlap > * + *"
    [("margin-left", "-12.3vh")]

originBottom :: Style
originBottom = css "origin-bottom" "transform-origin" "bottom"

translateYNeg4 :: Style
translateYNeg4 = css "-translate-y-4" "transform" "translateY(calc(var(--size-4) * -1))"

translateYNeg8 :: Style
translateYNeg8 = css "-translate-y-8" "transform" "translateY(calc(var(--size-8) * -1))"

scale105 :: Style
scale105 = css "scale-105" "transform" "scale(1.05)"

aspectCard :: Style
aspectCard = css "aspect-card" "aspect-ratio" "63/88"

altarStagingPanel :: Style
altarStagingPanel =
  flexCol
    <> pointerEventsAuto
    <> itemsCenter
    <> gap S3
    <> minW (Px 320)
    <> cls "altar-glowing-gold"
    <> backdropBlurMd
    <> roundedXl
    <> p S4

ringDiscard :: Style
ringDiscard = css "ring-discard" "box-shadow" "0 0 0 3px #ef4444"

groupHoverBlock :: Style
groupHoverBlock =
  customSelector
    "group-hover:block"
    ".group:hover .group-hover\\:block, .group:focus-within .group-hover\\:block, .group.active-kw .group-hover\\:block"
    [("display", "block")]

bottomFull :: Style
bottomFull = css "bottom-full" "bottom" "100%"
