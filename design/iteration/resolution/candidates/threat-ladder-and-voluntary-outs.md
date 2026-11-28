# Candidate Seed: Visible Threat Ladder & Voluntary Sacrifice Outs

> **Status:** Early Exploration Seed (Nothing locked in; Threat Ladder + Harm-Kind Decks + Reveal-First Sacrifice Outs are the current working core; Armor & non-combat Table Cards are the primary next question)
>
> **Related Documents:**
>
> - [open-design-space.md](../open-design-space.md) — Pipeline stages and core tensions
> - [table-card-buffer-module.md](table-card-buffer-module.md) — Split-out orthogonal `[[Table Card]]` Buffer module / character option
> - [sacrifice-economy-exploration-seeds.md](sacrifice-economy-exploration-seeds.md) — Variations on sacrifice menus and debt paydown
> - [resolution-as-negotiation.md](resolution-as-negotiation.md) — Prior exploration of stated intent and structured concessions
> - [armor-protection-and-combat-dynamics.md](../../../research/synthesis/armor-protection-and-combat-dynamics.md) — Empirical grounding for passive armor vs. active yielding, posture breaking, and equipment sacrifice

---

## 1. Core Pitch

Rather than converting Stage 2 `Impact` ($I$) into consequences via a passive lookup table, blind buffer commitment, or flat linear attrition, Stage 3 splits cleanly into **two distinct, simultaneously visible halves**:

1. **The Visible Threat Ladder (Unmitigated Harm):** The incoming attack, maneuver, monster action, or non-combat hazard declares 2–3 outcome rungs keyed to unabsorbed Impact ($I_{\text{rem}}$)—either pointing to **Harm-Kind Decks** (by modality/domain) or printing bespoke rungs directly on the card/scene.
2. **Voluntary Outs (Defender's Drawn Sacrifice Menu):** After Stage 2 produces raw Impact ($I$), the defender sees a small drawn menu of **2–3 Voluntary Outs** (positional, gear, tempo, or resource trade-offs, each absorbing a fixed `1–3` Impact). The defender chooses which outs to pay to **walk the blow down the Threat Ladder**, then suffers whatever rung $I_{\text{rem}}$ lands on.

Separating **Voluntary Outs** (fixed `-1` to `-3` Impact absorption) from **Unmitigated Harm** (the Threat Ladder) aims to avoid both the "Big Hit vs. Small Hit" flat-deck inversion and blind commitment traps, while keeping Stage 3 to a **single reveal-first decision gate**.

_(Note: An optional `[[Table Card]]` Buffer layer was previously bundled here and has been split into [table-card-buffer-module.md](table-card-buffer-module.md) as an orthogonal rules module / character option that can slot onto this or any other Impact-based resolution engine.)_

---

## 2. Working Core Primitives

### Primitive 1: The Visible Threat Ladder + Harm-Kind Decks

Stage 1 actions and hazards carry a visible **Threat Ladder**—typically 2–3 rungs keyed to unabsorbed Impact $I_{\text{rem}}$ (e.g., `1–2` / `3–4` / `5+`, exact breakpoints TBD).

- **Combat Strikes (Harm-Kind Decks):** To avoid repetition and duplicate named wounds across standard weapons, routine strikes point to **Harm-Kind / Modality Decks** (e.g., `1–2: Minor [Cut]`, `3–4: Moderate [Cut]`, `5+: Severe [Cut]`; similarly for `[Blunt]`, `[Pierce]`, etc.).
- **Maneuvers & Signature Monster Attacks (Printed Rungs):** Tactical maneuvers and signature monster actions can print 2–3 bespoke rungs directly on the card:
  - _Example (`Low Sweep`):_ `1–2: Off-Balance` · `3–4: Knocked Prone` · `5+: Hard Fall (Prone + Sprained Ankle)`
  - _Example (`Cave Troll Slam`):_ `1–2: Bruised Ribs` · `3–4: Cracked Ribs + Prone` · `5+: Crushed Torso (Out)`
  - This unifies **Strikes and Maneuvers** into a single resolution loop—eliminating the need for a separate "Yield or Resist" subsystem or dual Pre-Flip / Post-Flip conceding windows.
- **Non-Combat Scenes (GM Improv + Lightweight Templates):**
  - The GM is always free to improvise bespoke rungs that fit the immediate fiction of the scene.
  - To keep GM improv load low during routine exploration or social play, the _Gamemaster's Guide_ can provide lightweight domain fallback templates using flat **Domain Complication Decks** (e.g., `Athletic`, `Social`, `Stealth`):
    - _Important Design Guardrail:_ Fail your intent can exist here, but it should not be a "default" (preserving _Presumption of Competence / Success at a Cost_). "Fail Intent" should be one tool among several (alongside escalating complications, lost leverage, time/supply costs, or forced aborts), with `Fail Intent + Complication` reserved for severe unmitigated overflow (`5+`) or scenes where outright failure is the natural stake.
- **Why Banded Rungs Still Value Every Point of Impact:** Even though `I = 3` and `I = 4` sit in the same `3–4` rung, that extra point of Impact still tightens the defender's buy-off math—walking `4` down to `2` requires `2` points of Voluntary Outs, whereas walking `3` down to `2` only requires `1`.

### Primitive 2: Reveal-First Voluntary Outs & Tableau-Blocked Dead Draws

When Stage 2 finishes with raw Impact $I$, the defender sees **both** the Threat Ladder rung they are currently facing **and** a bandwidth-limited menu of **2–3 drawn Voluntary Outs** before committing anything:

- **Fixed Impact Absorption:** Each out absorbs a printed chunk of Impact (`1–3`) in exchange for a concrete tactical, positional, or resource sacrifice (e.g., `Yield Ground (-2)`, `Interpose Shield Rim (-3)`, `Lose Tempo (-1)`, `Burn Leverage (-2)`). Because absorption is fixed and applied against the Threat Ladder, a `-2` out is useful against both a `2`-Impact jab (zeroing it out) and a `5`-Impact cleave (stepping it down from `Severe` to `Moderate`).
- **Tableau-Blocked Dead Draws (Organic Escalation & Bandwidth Collapse):** Existing consequences on the defender's tableau can **disqualify** matching-tag outs in the drawn menu (e.g., already being `Prone` or `Cornered` blocks picking another positional out, turning it into a dead draw; a `Splintered` shield blocks shield outs).
  - _Why this is promising:_ Fresh PCs have 2–3 live outs to soften opening blows (Anti-One-Shot protection), while battered defenders see their outs shrink organically—allowing subsequent hits to land unmitigated on the higher rungs without requiring a separate global HP track or mandatory escalation math.
  - _Clean Minion Dispatch:_ Fragile minions can simply have **no (or minimal) Voluntary Outs**, causing a single solid hit to land unmitigated on their top rung.

---

## 3. Open Design Questions (Next to Explore)

1. **Armor & Non-Combat Table Cards (Primary Next Question):**
   - What should **Armor** (and equivalent non-combat Table Cards like social standing, climbing gear, or tactical prep) actually do in this architecture?
   - Candidate levers to compare:
     - _Stage 2 Impact reduction_ (reduces $I$ before Stage 3, as today—watch for small `Cost 0–2` attacks bouncing off completely).
     - _Threat Ladder modality caps / shifts_ (e.g., Full Plate caps `[Cut]` threats at the `1–2` rung unless the defender is `Prone` or `Exposed`, while `[Blunt]` and maneuvers still reach higher rungs).
     - _Loadout-seeded Voluntary Outs_ (equipped shields, gear, or social preparation add personal sacrificeable outs to the defender's menu—see [sacrifice-economy-exploration-seeds.md Seed D](sacrifice-economy-exploration-seeds.md)).
2. **Harm-Kind Deck Efficiency & Granularity:**
   - How many Harm-Kind decks do we need in combat (`Cut`, `Blunt`, `Pierce`, `Burn/Hazard`?) and how many severity tiers per deck (`2` vs. `3`) before deck sprawl outweighs the variety benefit?
   - How should duplicate named conditions on bespoke Monster/Maneuver ladders behave (e.g., bump up 1 rung, or draw from the domain Harm deck)?
3. **Menu Construction (Where Do Voluntary Outs Come From?):**
   - Shared domain sacrifice deck + tag filtering vs. split offer (Situational + Loadout-seeded)?
   - How do we ensure `Tableau-Blocked Dead Draws` feel tense and readable rather than arbitrary when a defender draws 2–3 dead cards in a row?
4. **Exact Rung Breakpoints & Scale:**
   - Are `1–2` / `3–4` / `5+` the right baseline rungs, and how do they interact with fresh PCs, armored knights, and fragile minions without breaking Stage 2 scale-invariance?

---

## 4. Tensions to Verify Against Prior Art

- **vs. [discarded-ideas.md §1.3](file:///home/tdimiduk/cardpg/cardpg/design/iteration/resolution/discarded-ideas.md#13-impact-bands-with-defender-choice) (_Impact Bands with Defender Choice_):** _Still needs verification._ Because Voluntary Outs are drawn (not freely chosen) and existing tableau conditions block matching outs as dead draws, stalling indefinitely in `1–2` rungs should break down over a few exchanges—but this needs playtrace validation to confirm fights actually close cleanly.
- **vs. [discarded-ideas.md §2.2](file:///home/tdimiduk/cardpg/cardpg/design/iteration/resolution/discarded-ideas.md#22-push-your-luck--consequence-buy-off) (_Push Your Luck & Buy-Off_):** Stage 2 flips resolve all at once (no per-flip halting), and collapsing conceding/outs into a single reveal-first Stage 3 decision gate with fixed absorption avoids infinite buy-offs—_provided_ the Voluntary Outs menu stays small (2–3 cards) and genuinely painful to spend.
- **vs. [discarded-ideas.md §3.2](file:///home/tdimiduk/cardpg/cardpg/design/iteration/resolution/discarded-ideas.md#32-allowed-severity-tables) (_Allowed Severity Tables_):** Printing 2–3 rungs directly on maneuvers/monsters and using standard Harm-Kind ladders avoids per-armor lookup tables, _as long as_ Armor's interaction with the ladder stays simple and card-local (10x Rule).
