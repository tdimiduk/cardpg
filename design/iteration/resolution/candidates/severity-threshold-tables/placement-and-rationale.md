# Placement Analysis & Design Rationale: Severity Threshold Tables

> **Companion to:** [README.md](README.md) — Current best-bet specification for Impact-to-Severity Threshold Tables.
>
> **Related Documents:**
>
> - [open-design-space.md](../../open-design-space.md) — Pipeline stages and core tensions
> - [pitfalls.md](../../pitfalls.md) — Catalog of recurring failure modes
> - [history.md](../../history.md#13-legacy-mechanic-allowed-severity-tables) — Post-mortem on legacy Allowed Severity Tables
> - [discarded-ideas.md](../../discarded-ideas.md#32-allowed-severity-tables) — Clearinghouse entry for legacy Allowed Severity Tables

---

## 1. Why Revisit Lookup Tables Now

We previously moved away from **Allowed Severity Tables** ([history.md §1.3](../../history.md#13-legacy-mechanic-allowed-severity-tables)), but the failure modes that killed that generation were specific to its surrounding machinery rather than threshold mapping itself:

- Drawing $I$ candidate cards from a mixed-severity deck created heavy table fiddling and rigid deck-ratio requirements.
- Printing full tables in the core rulebook caused rulebook bloat.
- Having no defender agency or meaningful low-tier value fed the alpha-strike hoarding trap ([Pitfall 3](../../pitfalls.md#pitfall-3-the-hoard-for-the-alpha-strike-trap-lack-of-tactical-solutions-to-heavy-defense)).

When separated from mixed-deck candidate drawing—and paired with Harm-Kind Decks, bespoke maneuver rungs, and a fresh-peer Stage 3 buffer such as Voluntary Outs—a compact threshold table becomes one of the cleanest primitives in the Stage 3 design space.

---

## 2. Hard Constraints & Structural Laws

Any threshold-table architecture had to satisfy three hard constraints:

1. **Appreciable Armor Progression:** Stepping up to materially heavier armor (Unarmored → Gambeson → Mail → Breastplate → Full Harness) must always provide clear, meaningful survival benefits.
2. **No Alpha-Strike Hoarding (The Killer of Legacy Tables):** Saving up 8–10 cards to play one massive attack must _not_ be strictly more efficient than spending ~9 cards across three 2-cost attacks. Smaller attacks must reliably land meaningful effects so players are not fools for attacking instead of hoarding.
3. **No One-Shotting Fresh Peers—Without Capping Attack Cost:** Outside minions or badly outclassed foes, fresh peers should almost never be taken out in a single blow. We strongly prefer **not** to enforce this by capping how high-cost attacks can be written (which breaks down or requires awkward GM nerf guidelines for freeform narrative attacks where players choose the stack size).

### Why `Out` Stays on the Base Table

A tempting trap is to "solve" Constraint 3 by removing `Out` from the base threshold table (capping the top rung at `Severe`). Removing "takes a character out of a fight" from base resolution forces a separate subsystem to define how fights actually end, which quickly slides back into pseudo-HP or ad-hoc escalation rules ([Pitfall 7](../../pitfalls.md#pitfall-7-pseudo-hit-points-the-linear-attrition-trap)).

Keeping `Out` on the top rung and pairing it with a dynamic fresh-peer buffer (such as Voluntary Outs) solves both halves:

- **Fresh Peer Buffer:** A fresh defender absorbs ~`3–6` Impact on demand, pushing effective `Out` out of single-blow reach even against huge freeform stacks, while minions lack that buffer (or have a compressed `Out` rung).
- **Obfuscated Progression Toward Doom:** Smaller `Cost 2` attacks (`I = 2–4`) either land real harm or erode the defender's buffer and positional options. Once outs collapse, a solid committed hit lands straight on `Out` through the exact same table.

### Flat `-X` Subtraction vs. Stretched Upper Thresholds (Alpha-Strike Math)

How armor modifies the table directly affects Constraint 2 (Anti-Alpha-Strike):

- **Flat `-X Impact` favors hoarding:** Because `-X` resets on every attack, `-2` armor removes `6` total Impact from three `I = 3` attacks (`1, 1, 1`), but only `2` Impact from one hoarded `I = 9` attack (`7`). Flat subtraction punishes small attacks proportionally far more than big ones.
  - _Where flat `-X` / `0`-bounce still makes sense:_ Deliberate **modality rock-paper-scissors** (e.g., Full Harness shrugging off `I = 1–3` sword `[Cut]`s to push attackers toward maneuvers, `[Blunt]`, or gap-seeking—not toward hoarding a 10-card sword cut).
- **Stretched upper thresholds fight hoarding:** Pushing `Severe` and `Out` upward (e.g., `1–2` Minor · `3–5` Moderate · `6–8` Severe · `9+` Out) leaves small `I = 3` attacks completely unpenalized while dragging big alpha-strikes down from `Out` to `Severe` or `Moderate`—and gives heavier armor an unmistakable survival step _even after_ Voluntary Outs are eroded.

### The Conservation Law: Modality × Severity Complexity

- If passive armor only applies **1D adjustments** (flat `-X` by modality, modality conversion, or situational triggers), moving the threshold table _off_ armor frees the armor card's textbox cleanly.
- The moment we want **2D protection**—independent values for _both_ modality (`[Cut]` / `[Blunt]` / `[Pierce]`) _and_ severity (`Minor` vs. `Severe` vs. `Out`)—we pay the full `Modality × Severity` matrix complexity _somewhere_ regardless of where the baseline table lives.
- Our best-bet compromise (**1 primary structural curve + up to 3 short modality qualifiers** in [README.md](README.md#3-defender-tables-armor-domain-defenses--creatures)) captures non-linear survival progression on the primary line while keeping modality differences compact.

---

## 3. Placement Models Evaluated

### Model A: Pure Defender-Centric Tables (Armor / Character / Monster Cards)

The resolving target owns all threshold tables. Attacks stay threshold-free: routine strikes declare modality (`[Cut]`), and bespoke maneuvers map standardized tier names (`Minor: Off-Balance · Moderate: Prone · Severe: Hard Fall`).

- **Strengths:** Non-linear stretched armor curves; symmetrical Minion & Boss curves; low scanning & authoring cost (players memorize their own table); zero ping-pong on routine strikes.
- **Weaknesses:** Full 3-modality tables turn heavy armor into a 3×4 grid; bespoke maneuvers suffer table ping-pong (check defender's table to get `Moderate`, then look back at the maneuver card); no per-attack threshold tuning; forces maneuvers onto `Minor/Moderate/Severe/Out` even when they only have 2 meaningful rungs.

### Model B: Pure Attacker-Centric Tables (Attacks / Maneuvers / Hazards)

Each attack, maneuver, monster action, or scene hazard prints its own Impact thresholds directly alongside its outcomes. Armor carries no threshold table, using flat `-X Impact`, conversions, and situational rules.

- **Strengths:** Compact notation (`4:` is shorter than `Moderate:`); strong per-attack balance knobs (can tune daggers vs. axes or cheap utility pokes); single-card resolution; roomy armor textboxes (if armor stays 1D).
- **Weaknesses:** High cognitive scanning tax during Crisis Time (two `Red 6` attacks can have different breakpoints); pushes armor toward flat `-X` subtraction (alpha-strike hoarding pressure); loses defender-side non-linear curves unless re-creating the 2D matrix; needs a separate lever for Minions & Bosses.

### Model C: Universal Baseline + Unconstrained Two-Sided Overrides _(Rejected)_

A core baseline selectively overridden by _both_ armor cards (`+2 to Severe/Out`) and attack cards (custom breakpoints) breaks down for two reasons:

1. **Mental-math reconstruction beats printed tables:** Because Constraint 1 requires appreciable benefits at every armor tier, almost every armor ends up overriding the baseline anyway—forcing players to mentally reconstruct a virtual table from deltas on every hit.
2. **Two-sided override collisions:** If a `Minion (2+: Out)` is hit by a `Quick Feint (1: Off-Balance / 3+: Exposed)`, or a `Breastplate (+2 to Severe)` is hit by a `Low Sweep (1–2 / 3–4 / 5+)`, the rules have to define precedence for every collision.

### Model C1 → Refined Domain-Harm / Bespoke-Outcome Split _(Selected Best Bet)_

A clean domain split avoids both cracks so attacker and defender tables never collide:

- **Domain Harm Attacks** (`[Cut]`, `[Blunt]`, `[Pierce]`, `[Fire]`, `[Psychic]`, `[Social]`, etc.) never print thresholds; the **Defender** owns the printed table (Armor / Domain Defense / Creature card, falling back to Core Baseline). This keeps scanning near zero on routine strikes, preserves stretched armor & minion curves, and guarantees cross-genre portability (e.g., a `Mind Blast` card works unchanged in both fantasy and psionics settings).
- **Bespoke-Outcome Actions** (tactical maneuvers and custom hazards) print their own 2–3 numeric rungs directly on the card. Defender abilities that counter them (like `Acrobatic Stance`) act **before the lookup** via `-X Impact`, Ready Loadout Outs, or tag-based caps/immunities rather than replacing the table.

---

## 4. Model Comparison Summary

| Dimension                       | Model A: Defender-Centric | Model B: Attacker-Centric   | Selected Split (Domain Harm / Bespoke)  |
| :------------------------------ | :------------------------ | :-------------------------- | :-------------------------------------- |
| **Table scanning load**         | Low (memorize your own)   | High (varies per attack)    | Low (routine) / Local (bespoke)         |
| **Authoring footprint**         | Low (few armors)          | High (many attacks)         | Low–Medium                              |
| **Non-linear armor curves**     | Native (risks 3×4 matrix) | Awkward (re-creates matrix) | Native via 1 line + ≤3 qualifiers       |
| **Anti-alpha-strike armor**     | Strong (stretched uppers) | Harder (flat `-X` pressure) | Strong (stretched uppers)               |
| **Armor situational text room** | Crowded by 3×4 grid       | High (if 1D modifiers only) | Good (1 line + ≤3 qualifiers)           |
| **Per-attack balance knobs**    | Weak                      | Strong                      | Bespoke maneuvers only                  |
| **Minion / Boss curves**        | Native                    | Needs separate lever        | Native on Domain Harm                   |
| **Bespoke maneuver flow**       | Minor ping-pong           | Single-card lookup          | Single-card lookup                      |
| **Cross-genre portability**     | Strong                    | Re-authoring risk           | Strong (any Domain Harm scales cleanly) |

---

## 5. Remaining Architectural Watch-Items

- **Do routine weapons ever need distinct threshold curves?** If swords, axes, maces, and daggers feel distinct enough via Stage 1 `Strength`, `Color`, Cost, modality tags (`[Cut]`/`[Blunt]`/`[Pierce]`), and special rules, the selected split wins decisively on scanning clarity. If playtesting reveals a strong need for routine weapons to have bespoke severity curves (e.g., daggers easier to land `Minor`, axes harder to land `Minor` with a lower `Out` threshold), Model B would warrant revisiting.
