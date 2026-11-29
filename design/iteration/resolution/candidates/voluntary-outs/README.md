# Candidate Seed: Voluntary Sacrifice Outs (Stage 3 Defender Buffer)

> **Status:** Working Candidate Seed (Depends on [severity-threshold-tables/README.md](../severity-threshold-tables/README.md); Split-Source Voluntary Outs + Orthogonal Stacking + Tableau-Blocked Dead Draws are the current working core)
>
> **Related Documents:**
>
> - [severity-threshold-tables/README.md](../severity-threshold-tables/README.md) — Companion Stage 3 mapping primitive (owns Domain-Harm Defender tables, Passive Worn Armor curves, `Out` on the base table, and Bespoke-Outcome Action rungs)
> - [ready-loadout-outs.md](ready-loadout-outs.md) — Concrete prototypes for active shields and non-combat Ready Loadout Out Table Cards
> - [open-design-space.md](../../open-design-space.md) — Pipeline stages and core tensions
> - [table-card-buffer-module.md](../table-card-buffer-module.md) — Optional orthogonal `[[Table Card]]` Domain Buffer module / character option
> - [sacrifice-economy-exploration-seeds.md](../sacrifice-economy-exploration-seeds.md) — Variations on sacrifice menus and debt paydown
> - [resolution-as-negotiation.md](../resolution-as-negotiation.md) — Prior exploration of stated intent and structured concessions
> - [armor-protection-and-combat-dynamics.md](../../../../research/synthesis/armor-protection-and-combat-dynamics.md) — Empirical grounding for active shields vs. passive worn armor and step-function gear degradation
> - [option-generation-and-bailout-bandwidth.md](../../../../research/synthesis/option-generation-and-bailout-bandwidth.md) — Empirical grounding for the 2–3 option ceiling, orthogonal concession channels, and time-horizon bailout limits

---

## 1. Core Pitch & Pipeline Dependency

This candidate supplies the **dynamic, eroding Stage 3 mitigation buffer** paired with [Impact-to-Severity Threshold Tables](../severity-threshold-tables/README.md).

While Threshold Tables map unabsorbed `Impact` ($I_{\text{rem}}$) into discrete severity tiers (`Minor / Moderate / Severe / Out` on the Defender's card for Domain Harm, or 2–3 printed rungs on the Action card for Bespoke Maneuvers/Hazards), **Voluntary Outs** give the defender a compact, reveal-first menu of **tactical, positional, or gear sacrifices** to buy down incoming Impact before the final lookup:

1. **Stage 2** produces raw `Impact` ($I$).
2. **Passive Defender Qualifiers** (from the defender's Armor or Domain Defense table, e.g., `-3 Impact vs. [Cut], convert to [Blunt]`) apply first.
3. **Voluntary Outs (This Candidate):** Seeing both the remaining Impact and the threshold rung they are currently facing, the defender may pay **Voluntary Outs** from a visible menu of **2–4 options** (each absorbing a fixed `1–3` Impact) to step the blow down.
4. **Threshold Table Lookup:** Whatever $I_{\text{rem}}$ remains resolves against the applicable Threshold Table.

### Why This Pairing Works

- **Anti-One-Shot Fresh-Peer Buffer (`~3–6` Impact on demand):** Keeps fresh PCs and peer foes out of single-blow `Out` (`7+` baseline) even against large committed or freeform attacks, without capping attack costs.
- **Organic Escalation Without Global HP:** Light-to-medium hits either land intermediate harm or force the defender to spend gear/loadout outs and accept positional sacrifices (`Cornered`, `Prone`) that block future outs as dead draws. Once outs erode, a solid hit lands cleanly on `Out` through the exact same base table.
- **Single Reveal-First Decision Gate:** Avoids both blind buffer commitment and the "Big Hit vs. Small Hit" flat-deck inversion.
- **Clean Minion Dispatch:** Fragile minions simply have **no (or minimal) Voluntary Outs** (often alongside a compressed table like `2+ Out`), so a single solid hit takes them out.

---

## 2. Working Core Primitives

### Primitive 1: Split-Source Voluntary Outs (2–4 Visible Options)

After Stage 2 finishes and passive qualifiers are applied, the defender sees a compact menu drawn from two sources—keeping total choices within the empirical 2–3 option bandwidth ceiling ([option-generation-and-bailout-bandwidth.md](../../../../research/synthesis/option-generation-and-bailout-bandwidth.md)):

- **1–2 Situational Outs:** Drawn from a small set of shared decks (with optional tag filtering) specified by the attack or scene (e.g., melee footwork/tempo vs. area-hazard evasion vs. mental/social composure).
- **1–2 Ready Loadout Outs:** Standing outs provided by the defender's currently **Ready** Table Cards (equipped shields, parrying tools, stances, climbing gear, political favors—see [ready-loadout-outs.md](ready-loadout-outs.md)). A small **Ready limit** (`1–2` active Table Cards) keeps the menu readable; gear/prep outs degrade via **step-function spend/damage** (e.g., `Splintered` shield, spent `Favor`), while swapping or re-readying costs a Crisis Time action/tempo.

### Primitive 2: Fixed Impact Absorption (`-1` to `-3`)

Each Voluntary Out absorbs a printed chunk of Impact (`1–3`) in exchange for a concrete sacrifice (e.g., `Yield Ground (-2)`, `Interpose Shield Rim (-3)`, `Lose Tempo (-1)`, `Burn Leverage (-2)`):

- **Works Across All Hit Sizes:** Because absorption is fixed and applied before the threshold lookup, a `-2` out is useful against both a `2`-Impact jab (zeroing it out) and a `7`-Impact cleave (stepping it down from `Out` to `Severe`).
- **Why Fixed Impact Over "Step Down 1 Rung":** Fixed Impact preserves threshold-barrier overflow on extreme blows (a single `-2` out cannot step an `I = 20` giant slam down from `Out` to `Severe`) and keeps every point of Stage 2 Impact meaningful even inside banded rungs (walking `4` down to `2` takes `2` points of outs, whereas `3` down to `2` only takes `1`).
  - _Accepted Tradeoff (Stretched-Rung Dead Zones):_ On wide `3`-point rungs (such as Full Harness's `5–7` Moderate), a single `-2` out on `I = 7` leaves you in `Moderate` (`5`). We accept this rather than adding extra tiers above `Out` or letting outs scale up in heavy armor; in practice, heavy armor has already absorbed the worst of the blow, encouraging defenders to either stack outs or save them for `Severe`/`Out` thresholds.

### Primitive 3: Orthogonal Channel Stacking & Speed Caps

- **Cross-Channel Stacking:** Against standard/telegraphed threats (`400 ms–2 s` exchange window), a defender may **combine outs across orthogonal sources/channels**—e.g., up to **1 Situational Out + 1 Ready Loadout Out** (`Yield Ground (-2)` + `Interpose Shield Rim (-3)` = `-5` to survive a giant blow)—while capping stacking within the same channel to prevent tableau clutter.
- **Card-Local Speed Caps:** Fast, tricky, or sudden actions print speed caps directly on the attack:
  - **`Fast` (Max 1 Out):** Quick feints, ripostes, and snap-shots (`150–300 ms` binary switch).
  - **`Sudden` (No Outs):** Ambushes, traps, and terminal breaches (`< 200 ms`).

### Primitive 4: Tableau-Blocked Dead Draws (Organic Bandwidth Collapse)

Existing consequences on the defender's tableau **disqualify** matching-tag outs in the menu:

- Already being `Prone` or `Cornered` blocks picking another positional Situational Out, turning it into a dead draw.
- A `Splintered` or `Shattered` shield loses or degrades its Ready Loadout Out.
- Combined with `Burden`-taxed Fatigue Cycles and armor-cracking/grappling maneuvers, this ensures even heavily armored tanks eventually run out of bailouts and take clean `Severe` or `Out` hits.

### Primitive 5: Non-Combat Voluntary Outs (Persistent Costs)

In 1–2 exchange non-combat scenes (a treacherous climb, a tense audience at court), multi-exchange combat erosion doesn't have time to run. To keep a fresh `3–6` Impact buffer from making single-roll hazards toothless—and to uphold _Success at a Cost_—non-combat Situational and Ready Loadout Outs should carry **persistent, scene-meaningful sacrifices** (burning a Favor, expending supplies, blowing cover, losing critical time) rather than transient tempo penalties that vanish when the scene ends.

---

## 3. Open Design Questions

1. **Shields & Ready-Action Economics:**
   - **Stage 3 Shield Sacrifice Availability:** Now that active deflection lives in Stage 2 (hand-card pitching with size-based card caps, and `Steel Buckler` excluded from shield sacrifice), should larger shields' Stage 3 rim-sacrifice Out always be available in a Ready slot, gated on committing ≥1 card in Stage 2, or probabilistically available (e.g., flip-triggered or drawn from a small shield/situational pool)?
   - **Stage 2 Hand-Pitch Pacing & Metal Wear:** Verify in playtraces that pitching `1–3` hand cards into shields doesn't enable Pass-and-turtle stalling in 1v1s, and decide whether/when metal shields suffer structural wear (`Dented`/`Bent` on heavy `[Blunt]` or high-Impact hits).
   - **Ready-Out Swap/Re-Ready Costs:** How much should swapping or re-readying non-shield Loadout Outs cost in Crisis Time so it feels tactical without enabling "whack-a-mole" stalling?
2. **Situational Out Decks, Tag Filtering & Stage 2 Flip Signals:**
   - How many Situational Out decks and tags do we need so a `Dominate` spell, a `Fireball`, and a `Sword Swing` feel distinct without deck bloat?
   - Should Stage 2 flipped cards inform Stage 3 at all (e.g., flipping `Fatigue`/`Injury` cards shrinking the menu), vs. keeping Stage 2 purely numeric `I` to avoid multi-card scanning?
   - Should the defender have any further agency over menu construction beyond choosing which `1–2` Loadout Table Cards are Ready?
   - Do we want `1–3` Impact chunks only, or rare "Desperate Outs" absorbing larger chunks (`-4`)?
3. **Bespoke Maneuver Interactions:**
   - On bespoke maneuvers (e.g., `Low Sweep: 1–2 Off-Balance · 3–4 Prone · 5+ Hard Fall`), verify that Situational Out decks don't offer redundant "free" sacrifices (e.g., taking `Prone` to avoid `Prone`, though voluntarily dropping prone as a controlled breakfall to avoid `5+ Hard Fall` is a neat edge case).
4. **Heavy Armor + Shield Pacing:**
   - Validate in playtraces that Full Harness + Shield + Situational Outs feels appropriately tanky (for a party frontliner) without turning routine skirmishes into uncrackable slogs once maneuvers, Fatigue, and anti-armor tools are in play.

---

## 4. Tensions to Verify Against Prior Art

- **vs. [discarded-ideas.md §1.3](file:///home/tdimiduk/cardpg/cardpg/design/iteration/resolution/discarded-ideas.md#13-impact-bands-with-defender-choice) (_Impact Bands with Defender Choice_):** _Still needs verification._ Because Situational Outs are drawn (not freely chosen), Loadout Outs degrade via step-function damage/spend, and existing tableau conditions block matching outs as dead draws, stalling indefinitely in `Minor` rungs should break down over a few exchanges—but this needs playtrace validation to confirm fights close cleanly.
- **vs. [discarded-ideas.md §2.2](file:///home/tdimiduk/cardpg/cardpg/design/iteration/resolution/discarded-ideas.md#22-push-your-luck--consequence-buy-off) (_Push Your Luck & Buy-Off_):** Stage 2 flips resolve all at once (no per-flip halting), and collapsing conceding/outs into a single reveal-first Stage 3 decision gate with fixed absorption and orthogonal stacking caps (`1 Situational + 1 Loadout`, tightened by `Fast`/`Sudden` tags) avoids infinite buy-offs—_provided_ the Voluntary Outs menu stays small (`2–4` cards) and genuinely painful to spend.
