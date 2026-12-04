# Design Sketch: Abstracted Ranks Movement Module

## Purpose

Sketch an optional, low-overhead spatial rules module for **Crisis Time** (with direct VTT support via `MapModeRank`) that introduces meaningful positioning, frontline screening, and disengagement costs without requiring grid coordinates, distance measuring, or facing vectors.

For related work on simultaneous interception and disengagement, see [Movement, Area Control, and Reach Priority Brief](movement-area-control-and-reach-priority-brief.md) and [Combat Spacing and Reach](../research/extractions/combat-spacing-and-reach.md).

---

## 1. Core Spatial Model

Combatants on each side occupy one of two abstract formations relative to the clash:

- **Front Rank (_Krieg_ / Engaged Line):** The active melee vanguard. Combatants in the Front Rank are within immediate striking measure of the opposing Front Rank.
- **Back Rank (_Zufechten_ / Rear Line):** Standoff distance behind the vanguard, used by archers, casters, resting fighters cycling out of the line, or unengaged reserves.

```
[ Enemy Back Rank ]      (Ranged / Support / Reserve)
        ↕
[ Enemy Front Rank ]     (Melee Vanguard)
 ══════════════════      <-- Line of Engagement (Melee Measure)
[ Party Front Rank ]     (Melee Vanguard)
        ↕
[ Party Back Rank ]      (Ranged / Support / Reserve)
```

### Targeting Constraints

- **Melee Attacks:** May only be declared by an actor in their **Front Rank**, targeting an opponent in the opposing **Front Rank**.
- **Ranged Attacks (and Non-Contact Actions):** May be declared from either rank and may target opponents in either rank.
- **Empty Vanguard Rule (Collapse):** If one side's Front Rank has no active combatants at the start of the **Plan Step**, their Back Rank is unscreened—either automatically collapsing forward into the Front Rank, or allowing opposing Front Rank melee attacks to target their Back Rank directly. _(Prevents mutual Back Rank stalemates.)_

---

## 2. Changing Ranks

During the **Plan Step**, a participant may plan a rank transition between Front Rank and Back Rank.

### Candidate Cost & Action-Economy Models

1. **Symmetric Auxiliary Spend (Current VTT Prototype — `planRankMove`):**
   - Spend **1 card from hand** during the Plan Step (alongside your declared Action Stack or Pass) to move between Front Rank and Back Rank.
   - _Trade-off:_ Clean, uniform UI/engine rule; stepping forward and stepping back both tax stamina/hand size by 1 card without consuming your round's primary action.
2. **Asymmetric Advance / Withdraw (Free Advance, Paid Withdraw):**
   - **Advance (Back → Front):** **0 cards** alongside any declared Action Stack or Pass (closing eagerly into melee measure is folded into your attack).
   - **Withdraw (Front → Back):** Spend **1 card from hand** (or play a dedicated Disengage/Retreat card) to safely yield ground out of measure.
   - _Trade-off:_ Matches physical plausibility—closing into a clash is effortless, whereas breaking away from an active opponent requires controlled defensive footwork. Prevents free Front/Back kiting while keeping melee entry frictionless.
3. **Dedicated Action vs. Auxiliary Spend:**
   - Keeping rank changes as an _auxiliary card spend_ (rather than consuming your sole Action Stack) allows a fighter to step into the Front Rank and swing in the same round, or pay extra stamina to fall back while playing a defensive stance.

---

## 3. Simultaneous Resolution & Edge Cases

Because Crisis Time resolves simultaneously, **when** a planned rank change takes effect during the **Resolve Step** determines whether rank-shifting can be exploited as an automatic dodge:

- **Exploit Risk (Pre-Attack Shift):** If withdrawing to the Back Rank resolves _before_ declared attacks, spending 1 card automatically invalidates all incoming melee attacks for the round—turning a 1-card spend into perfect melee immunity.
- **Recommended Timing (End-of-Resolve / Fighting Withdrawal):**
  - **Advancing (Back → Front):** Takes effect immediately upon **Reveal**, allowing the advancing fighter to deliver a declared melee attack (and be struck in melee if targeted or intercepted).
  - **Withdrawing (Front → Back):** Completes at the **end of the Resolve Step** (before Cleanup). The withdrawing actor must still weather any melee attacks already declared against them during that round's exchange, then begins the next round safely in the Back Rank.
  - _Card Exception:_ Specific printed cards (e.g., an agile evasive leap or smoke-screen maneuver with high `Divert` or explicit evade text) may explicitly break melee targeting mid-round.

---

## 4. Open Hooks & Future Extensions

- **Polearms & Reach Weapons:** Spears and halberds ([Combat Spacing and Reach](../research/extractions/combat-spacing-and-reach.md)) could carry a `Reach` tag permitting melee attacks from the **Back Rank into the opposing Front Rank** so long as at least one ally holds the Front Rank.
- **Ranged Vulnerability in the Front Rank:** Should firing a bow or channeling a complex action while standing in the Front Rank carry a disadvantage (e.g., cannot `Divert`, or suffers disruption on taking a Consequence)?
- **Forced Displacement Consequences:** Heavy blows, shield bashes, or grappling hooks can inflict displacement (`Knocked Back to Back Rank` or `Pulled to Front Rank`), giving martial control decks tactile spatial payoff even without a grid.
