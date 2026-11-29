# Candidate Seed: Visible Threat Ladder & Voluntary Sacrifice Outs

> **Status:** Early Exploration Seed (Nothing locked in; Threat Ladder + Split-Source Voluntary Outs + Tag-Based Armor Modifiers & Ready Loadout Outs are the current working core)
>
> **Related Documents:**
>
> - [armor-and-table-cards.md](armor-and-table-cards.md) — Inital (flawed) AI draft of concrete prototypes for passive worn armor, active shields (Ready Loadout Outs), and non-combat Table Cards
> - [severity-threshold-tables/README.md](../severity-threshold-tables/README.md) — Orthogonal Stage 3 mapping primitive (4-rung Domain-Harm / Bespoke-Outcome threshold tables with Defender-owned armor curves and `Out` on the base table)
> - [open-design-space.md](../../open-design-space.md) — Pipeline stages and core tensions
> - [table-card-buffer-module.md](../table-card-buffer-module.md) — Optional orthogonal `[[Table Card]]` Domain Buffer module / character option
> - [sacrifice-economy-exploration-seeds.md](../sacrifice-economy-exploration-seeds.md) — Variations on sacrifice menus and debt paydown
> - [resolution-as-negotiation.md](../resolution-as-negotiation.md) — Prior exploration of stated intent and structured concessions
> - [armor-protection-and-combat-dynamics.md](../../../../research/synthesis/armor-protection-and-combat-dynamics.md) — Empirical grounding for passive armor vs. active shields, BABT, coverage gradients, and step-function gear degradation
> - [option-generation-and-bailout-bandwidth.md](../../../../research/synthesis/option-generation-and-bailout-bandwidth.md) — Empirical grounding for the 2–3 option ceiling, orthogonal concession channels, and time-horizon bailout limits

---

## 1. Core Pitch

Rather than converting Stage 2 `Impact` ($I$) into consequences via a passive lookup table, blind buffer commitment, or flat linear attrition, Stage 3 splits cleanly into **two distinct, simultaneously visible halves**:

1. **The Visible Threat Ladder (Unmitigated Harm):** The incoming attack, maneuver, monster action, or non-combat hazard declares 2–3 outcome rungs keyed to unabsorbed Impact ($I_{\text{rem}}$)—either pointing to **Harm-Kind Decks** (by modality/domain) or printing bespoke rungs directly on the card/scene. Passive armor and defensive Table Cards modify or convert these rungs by tag.
2. **Voluntary Outs (Defender's Split-Source Sacrifice Menu):** After Stage 2 produces raw Impact ($I$), the defender sees a compact menu of **2–4 Voluntary Outs** drawn from two sources—**1–2 Situational Outs** (from an attack/scene-specified deck/tag) plus **1–2 Ready Loadout Outs** (from equipped gear, stances, or scene prep). Each out absorbs a fixed `1–3` Impact. The defender may pay outs across orthogonal channels to **walk the blow down the Threat Ladder**, then suffers whatever rung $I_{\text{rem}}$ lands on.

Separating **Voluntary Outs** (fixed `-1` to `-3` Impact absorption) from **Unmitigated Harm** (the Threat Ladder) aims to avoid both the "Big Hit vs. Small Hit" flat-deck inversion and blind commitment traps, while keeping Stage 3 to a **single reveal-first decision gate**.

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

### Primitive 2: Split-Source Voluntary Outs, Channel Stacking & Dead Draws

When Stage 2 finishes with raw Impact $I$, the defender sees **both** the Threat Ladder rung they are currently facing **and** a compact menu of Voluntary Outs before committing anything:

- **Two Sources (2–4 Visible Options):**
  - **1–2 Situational Outs:** Drawn from a small-to-moderate set of shared decks (with optional tag filtering) specified by the attack or scene (e.g., melee footwork/tempo vs. area-hazard evasion vs. mental/social composure).
  - **1–2 Ready Loadout Outs:** Standing outs provided by the defender's currently **Ready** Table Cards (equipped shields, stances, climbing gear, political favors). A small **Ready limit** (`1–2` active Table Cards) keeps the menu readable and within the empirical 2–3 option bandwidth ceiling; gear/prep outs degrade via **step-function spend/damage** (e.g., `Splintered` shield, spent `Favor`), while swapping or re-readying costs a Crisis Time action/tempo.
- **Fixed Impact Absorption:** Each out absorbs a printed chunk of Impact (`1–3`) in exchange for a concrete tactical, positional, or resource sacrifice (e.g., `Yield Ground (-2)`, `Interpose Shield Rim (-3)`, `Lose Tempo (-1)`, `Burn Leverage (-2)`). Because absorption is fixed and applied against the Threat Ladder, a `-2` out is useful against both a `2`-Impact jab (zeroing it out) and a `5`-Impact cleave (stepping it down from `Severe` to `Moderate`).
- **Orthogonal Channel Stacking & Speed Caps:**
  - Against standard/telegraphed threats (`400 ms–2 s` exchange window), a defender may **combine outs across orthogonal sources/channels**—e.g., up to **1 Situational Out + 1 Ready Loadout Out** (such as `Yield Ground (-2)` + `Interpose Shield Rim (-3)` to survive a giant blow), while capping stacking within the same channel to prevent tableau clutter.
  - Fast, tricky, or sudden actions can print card-local speed caps directly on the attack (10x Rule): e.g., **`Fast` (Max 1 Out)** for quick feints/ripostes (`150–300 ms` binary switch) or **`Sudden` (No Outs)** for ambushes and terminal breaches (`< 200 ms`).
- **Tableau-Blocked Dead Draws (Organic Escalation & Bandwidth Collapse):** Existing consequences on the defender's tableau can **disqualify** matching-tag outs in the menu (e.g., already being `Prone` or `Cornered` blocks picking another positional out, turning it into a dead draw; a `Splintered` shield blocks shield outs).
  - _Why this is promising:_ Fresh PCs have live situational + loadout outs to soften opening blows (Anti-One-Shot protection), while battered defenders see their outs shrink organically—allowing subsequent hits to land unmitigated on higher rungs without a separate global HP track.
  - _Clean Minion Dispatch:_ Fragile minions can simply have **no (or minimal) Voluntary Outs**, causing a single solid hit to land unmitigated on their top rung.

### Primitive 3: Tag-Based Passive Armor & Non-Combat Table Cards

Mirroring the empirical split between **passive worn armor** and **active shields** in [armor-protection-and-combat-dynamics.md](../../../../research/synthesis/armor-protection-and-combat-dynamics.md), defensive Table Cards operate through two distinct, card-local mechanisms rather than flat Stage 2 subtraction (see [armor-and-table-cards.md](armor-and-table-cards.md) for concrete prototypes):

- **Active Gear, Stances & Prep → Ready Loadout Outs:** Shields, parrying tools, climbing kits, and social leverage contribute active Voluntary Outs (subject to the `1–2` Ready limit and step-function damage/consumption).
- **Passive Worn Armor → Threat Ladder Modifiers by Tag:** Worn armor rewrites or shifts the incoming Threat Ladder based on attack modality and coverage:
  - _Partial Coverage (e.g., Breastplate, Mail Shirt):_ **Severity Caps** by modality (e.g., cap `[Cut]` at Rung 2 `Moderate`—unarmored limbs/face can still be slashed, but open-measure cuts cannot cleave straight into `Severe` vitals).
  - _Full Harness (Plate):_ **Modality Conversion + Blunt Attenuation**—converts `[Cut]` → `[Blunt]` at `-1` rung (so routine `1–2` sword cuts bounce off as pure deck flips / `Fatigue` with zero on-table wounds, while massive `5+` cuts become behind-armor blunt trauma) **and** still attenuates direct `[Blunt]` threats relative to gambeson or mail (e.g., `-1` rung or Impact soak against `[Blunt]`, reflecting rigid load distribution and underlying padding—making a warhammer still dangerous in full plate, just meaningfully less devastating than in textile/mail). Maneuvers (`Low Sweep`, `Grapple`) and gap-seeking threats bypass these caps, or they drop while `Prone`/`Grappled`.
  - _Non-Combat Mirror:_ The same card-local syntax handles non-combat passive protection (e.g., _Ironclad Alibi_ converting `[Scandal]` → `[Suspicion]` at `-1` rung; _Safety Harness_ capping `[Fall]` at `Moderate`).

---

## 3. Open Design Questions

1. **Armor Blunt Attenuation & Ready-Action Economics:**
   - What is the cleanest way to express Full Plate's partial protection against `[Blunt]` (e.g., `-1` rung vs. `-1` to `-2` Stage 3 Impact reduction vs. a threshold shift) so warhammers/poleaxes remain real anti-armor threats while Plate clearly outperforms gambeson and mail?
   - How much should swapping/re-readying a Loadout Out cost in Crisis Time so it feels tactical without enabling "whack-a-mole" stalling (`that one got knocked down, let me ready another`)?
2. **Harm-Kind Deck Efficiency & Granularity:**
   - How many Harm-Kind decks do we need in combat (`Cut`, `Blunt`, `Pierce`, `Burn/Hazard`?) and how many severity tiers per deck (`2` vs. `3`) before deck sprawl outweighs the variety benefit?
   - How should duplicate named conditions on bespoke Monster/Maneuver ladders behave (e.g., bump up 1 rung, or draw from the domain Harm deck)?
3. **Situational Out Decks, Tag Filtering & Stage 2 Flip Signals:**
   - How many Situational Out decks and tags do we need so a `Dominate` spell, a `Fireball`, and a `Sword Swing` feel distinct without deck bloat?
   - Should Stage 2 flipped cards inform Stage 3 at all (e.g., a zero-extra-text trigger when flipping `Fatigue`/`Injury` cards shrinks the menu, vs. keeping Stage 2 purely numeric `I` to avoid multi-card scanning and extra text on every deck card)?
   - Should the defender have any further agency over menu construction beyond choosing which `1–2` Loadout Table Cards are Ready?
   - Do we want `1–3` Impact chunks only, or rare "Desperate Outs" absorbing larger chunks (`-4`)?
4. **Exact Rung Breakpoints & Scale:**
   - Are `1–2` / `3–4` / `5+` the right baseline rungs, and how do they interact with `1 Situational + 1 Loadout` stacking, armored knights, and fragile minions without breaking Stage 2 scale-invariance? Do we want different cards/scenes to use different breakpoints?

---

## 4. Tensions to Verify Against Prior Art

- **vs. [discarded-ideas.md §1.3](file:///home/tdimiduk/cardpg/cardpg/design/iteration/resolution/discarded-ideas.md#13-impact-bands-with-defender-choice) (_Impact Bands with Defender Choice_):** _Still needs verification._ Because Situational Outs are drawn (not freely chosen), Loadout Outs degrade via step-function damage/spend, and existing tableau conditions block matching outs as dead draws, stalling indefinitely in `1–2` rungs should break down over a few exchanges—but this needs playtrace validation to confirm fights actually close cleanly.
- **vs. [discarded-ideas.md §2.2](file:///home/tdimiduk/cardpg/cardpg/design/iteration/resolution/discarded-ideas.md#22-push-your-luck--consequence-buy-off) (_Push Your Luck & Buy-Off_):** Stage 2 flips resolve all at once (no per-flip halting), and collapsing conceding/outs into a single reveal-first Stage 3 decision gate with fixed absorption and orthogonal stacking caps (`1 Situational + 1 Loadout`, tightened by `Fast`/`Sudden` tags) avoids infinite buy-offs—_provided_ the Voluntary Outs menu stays small (`2–4` cards) and genuinely painful to spend.
- **vs. [discarded-ideas.md §3.2](file:///home/tdimiduk/cardpg/cardpg/design/iteration/resolution/discarded-ideas.md#32-allowed-severity-tables) (_Allowed Severity Tables_):** Printing 2–3 rungs directly on maneuvers/monsters and expressing Armor as short tag-based ladder modifiers (`cap` / `convert`) directly on the armor card avoids per-armor lookup tables (10x Rule).
