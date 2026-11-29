# Candidate Seed: Impact-to-Severity Threshold Tables

> **Status:** Exploration Seed (Orthogonal Stage 3 mapping primitive; compares Defender-Centric, Attacker-Centric, and Hybrid placement models against alpha-strike and anti-one-shot constraints)
>
> **Related Documents:**
>
> - [threat-ladder-and-voluntary-outs/README.md](threat-ladder-and-voluntary-outs/README.md) — Candidate seed using a Visible Threat Ladder alongside Voluntary Outs
> - [threat-ladder-and-voluntary-outs/armor-and-table-cards.md](threat-ladder-and-voluntary-outs/armor-and-table-cards.md) — Flat `-X Impact` + `(min 1)` armor prototypes
> - [open-design-space.md](../open-design-space.md) — Pipeline stages and core tensions
> - [history.md](../history.md#13-legacy-mechanic-allowed-severity-tables) — Post-mortem on legacy Allowed Severity Tables
> - [discarded-ideas.md](../discarded-ideas.md#32-allowed-severity-tables) — Clearinghouse entry for legacy Allowed Severity Tables

---

## 1. Core Pitch & Why Revisit Lookup Tables Now

At its core, an **Impact-to-Severity Threshold Table** maps Stage 2 `Impact` ($I$)—or unabsorbed `Impact` ($I_{\text{rem}}$) after defensive modifiers/outs—into discrete severity bands (e.g., `1–2` Minor · `3–4` Moderate · `5–6` Severe · `7+` Out; exact rung count and numbers TBD).

We previously moved away from **Allowed Severity Tables** ([history.md §1.3](../history.md#13-legacy-mechanic-allowed-severity-tables)), but the failure modes that killed that generation were specific to its surrounding machinery rather than threshold mapping itself:

- Drawing $I$ candidate cards from a mixed-severity deck created heavy table fiddling and rigid deck-ratio requirements.
- Printing full tables in the core rulebook caused rulebook bloat.
- Having no defender agency or meaningful low-tier value fed the alpha-strike hoarding trap ([Pitfall 3](../pitfalls.md#pitfall-3-the-hoard-for-the-alpha-strike-trap-lack-of-tactical-solutions-to-heavy-defense)).

When separated from mixed-deck candidate drawing—and paired with Harm-Kind Decks, bespoke maneuver rungs, or Voluntary Outs—a compact threshold table is one of the cleanest primitives in the Stage 3 design space.

The central architectural question is: **Where should the threshold table live, and how does it avoid the alpha-strike and one-shot traps?**

---

## 2. Hard Constraints & Structural Laws

Any threshold-table architecture must satisfy three hard constraints:

1. **Appreciable Armor Progression:** Stepping up to materially heavier armor (Unarmored → Gambeson → Mail → Breastplate → Full Harness) must always provide clear, meaningful survival benefits.
2. **No Alpha-Strike Hoarding (The Killer of Legacy Tables):** Saving up 8–10 cards to play one massive attack must _not_ be strictly more efficient than spending ~9 cards across three 2-cost attacks. Smaller attacks must reliably land meaningful effects so players are not fools for attacking instead of hoarding.
3. **No One-Shotting Fresh Peers—Without Capping Attack Cost:** Outside minions or badly outclassed foes, fresh peers should almost never be taken out in a single blow. We strongly prefer **not** to enforce this by capping how high-cost attacks can be written (which breaks down or requires awkward GM nerf guidelines for freeform narrative attacks where players choose the stack size).

### Keeping `Out` on the Base Table (Why Voluntary Outs Matter)

A tempting trap is to "solve" Constraint 3 by removing `Out` from the base threshold table (capping the top rung at `Severe`). **Avoid this:** removing "takes a character out of a fight" from the base resolution system forces a separate subsystem to define how fights actually end (which quickly slides back into pseudo-HP or ad-hoc escalation rules).

Instead, **`Out` remains the top rung of the threshold table**, and **Voluntary Outs** ([threat-ladder-and-voluntary-outs/README.md](threat-ladder-and-voluntary-outs/README.md)) supply the dynamic anti-one-shot buffer:

- **Fresh Peer Buffer:** A fresh defender with full posture (`1 Situational Out + 1 Ready Loadout Out`) absorbs roughly `3–6` Impact on demand—pushing their effective `Out` threshold way out of single-blow reach even against a huge freeform stack, while minions simply lack Voluntary Outs (or have a lower `Out` rung).
- **Intermediate Hits Drive Obfuscated Progression Toward Doom:** Smaller `Cost 2` attacks (`I = 2–4`) either land real harm (degrading the defender's deck and blocking future outs) or force the defender to spend/degrade Ready Loadout Outs and take positional sacrifices (`Cornered`, `Prone`) that turn future Situational Outs into dead draws. Once a defender's outs collapse, a solid committed hit lands straight on `Out` through the exact same base table—giving clear, diegetic warning signs without linear HP bean-counting ([Pitfall 7](../pitfalls.md#pitfall-7-pseudo-hit-points-the-linear-attrition-trap)).

### Flat `-X` Subtraction vs. Stretched Upper Thresholds (Alpha-Strike Math)

How armor modifies the table directly affects Constraint 2 (Anti-Alpha-Strike):

- **Flat `-X Impact` favors hoarding:** Because `-X` resets on every attack, `-2` armor removes `6` total Impact from three `I = 3` attacks (`1, 1, 1`), but only `2` Impact from one hoarded `I = 9` attack (`7`). Flat subtraction punishes small attacks proportionally far more than big ones.
  - _Where flat `-X` / `0`-bounce still makes sense:_ Deliberate **modality rock-paper-scissors** (e.g., Full Harness shrugging off `I = 1–3` sword `[Cut]`s to push attackers toward maneuvers, `[Blunt]`, or gap-seeking—not toward hoarding a 10-card sword cut).
- **Stretched upper thresholds fight hoarding:** Pushing `Severe` and `Out` upward (e.g., `1–2` Minor · `3–5` Moderate · `6–8` Severe · `9+` Out) leaves small `I = 3` attacks completely unpenalized (all three still land as `Moderate` / strip Outs) while dragging big alpha-strikes down from `Out` to `Severe` or `Moderate`—and gives heavier armor an unmistakable survival step _even after_ Voluntary Outs are eroded.

### The Conservation Law: Modality × Severity Complexity

- If passive armor only applies **1D adjustments** (flat `-X` by modality, modality conversion, or situational triggers), moving the threshold table _off_ armor frees the armor card's textbox cleanly.
- The moment we want **2D protection**—independent values for _both_ modality (`[Cut]` / `[Blunt]` / `[Pierce]`) _and_ severity (`Minor` vs. `Severe` vs. `Out`)—we pay the full `Modality × Severity` matrix complexity _somewhere_ regardless of where the baseline table lives.

---

## 3. Placement Model A: Defender-Centric Tables (Armor / Character / Monster Cards)

The resolving target owns the threshold table—printed on worn armor (for combat), on a monster/minion stat card, or inherited from a character/core baseline when unarmored or outside combat.

### What It Looks Like

- **Unarmored PC / Non-Combat Baseline:** `1–2` Minor · `3–4` Moderate · `5–6` Severe · `7+` Out
- **Goblin Minion:** `1` Minor · `2+` Out
- **Cave Troll:** `1–3` Minor · `4–6` Moderate · `7–9` Severe · `10+` Out
- **Breastplate & Open Helm (stretched upper curve):**
  - `vs. [Cut]/[Pierce]:` `1–2` Minor · `3–5` Moderate · `6–8` Severe · `9+` Out
  - `vs. [Blunt]:` `1–2` Minor · `3–4` Moderate · `5–6` Severe · `7+` Out
- **Full Harness (modality bounce + stretched upper curve):**
  - `vs. [Cut]:` `1–3` None · `4–6` Minor `[Blunt]` · `7–9` Moderate `[Blunt]` · `10+` Severe `[Blunt]`
  - `vs. [Pierce]:` `1–2` None · `3–5` Minor · `6–8` Moderate · `9+` Severe
  - `vs. [Blunt]:` `1` None · `2–4` Minor · `5–6` Moderate · `7–8` Severe · `9+` Out
- **Attacks** stay threshold-free: routine strikes simply declare modality (`[Cut]`), while bespoke maneuvers map standardized tier names (`Minor: Off-Balance · Moderate: Prone · Severe: Hard Fall`).

### Tradeoffs

- **Pros:**
  - **Non-linear armor shaping (anti-alpha-strike + partial-coverage realism):** Upper rungs (`Severe` / `Out`) stretch cleanly without penalizing small hits or needing `-X (min 1)` floors. Models partial coverage (exposed limbs taking `Minor` cuts while vitals are shielded from `Severe`/`Out`) naturally and gives every heavier armor tier an appreciable survival step.
  - **Symmetrical Minion & Boss curves:** Fragile minions (`2+: Out`) and hulking bosses (`10+: Out`) drop out of the exact same primitive.
  - **Low scanning & authoring cost:** Far fewer armors than attacks; players memorize their own thresholds instead of scanning new numbers on every incoming card.
  - **No ping-pong on routine strikes:** Harm-Kind strikes only supply the tag (`[Cut]`); the defender's table supplies the severity tier, and you draw directly from that deck.
- **Cons:**
  - **Modality × Severity matrix bloat:** Differentiating three physical modalities across 3–4 severity bands quickly turns a single heavy-armor card into a 3×4 grid of numbers.
  - **Table ping-pong on bespoke maneuvers:** For custom maneuvers (`Low Sweep`), you check the defender's table (`I → Moderate`), then look back at the attack card to read what `Moderate` does.
  - **Still needs an unarmored / non-combat baseline:** Armor cannot be the sole owner of thresholds when characters are unarmored or in social/exploration scenes.
  - **No per-attack threshold tuning:** Cannot nudge a single attack's thresholds independently of Stage 1 `Strength`.

---

## 4. Placement Model B: Attacker-Centric Tables (Attacks / Maneuvers / Hazards)

Each attack, maneuver, monster action, or scene hazard prints its own Impact thresholds directly alongside its outcomes. Armor and defensive Table Cards carry **no threshold table**, spending their textbox on flat `-X Impact` modifiers, modality conversions, and situational defensive rules.

### What It Looks Like

- **Routine Strike (`Longsword Cut` — `[Cut]`):** `1–2` Minor · `3–4` Moderate · `5–6` Severe · `7+` Out
- **Low-Cost Utility Poke (`Quick Feint` — Cost 0):** `1` Off-Balance · `3+` Exposed _(lower bar, no Out rung)_
- **Heavy / Tuned Finisher (`Overhead Cleave` — `[Cut]`):** `1–2` Minor · `3–5` Moderate · `6–7` Severe · `8+` Out _(top rungs nudged up for balance)_
- **Signature Maneuver (`Low Sweep`):** `1–2` Off-Balance · `3–4` Prone · `5+` Prone + Sprained Ankle
- **Armor (`Full Harness`):** Freed from holding a table, so its textbox stays compact and situational:
  - `passive: -4 Impact vs. [Cut] (convert remaining harm to [Blunt]).`
  - `passive: -3 Impact vs. [Pierce]; -2 Impact vs. [Blunt].`
  - _(Room left over for situational rules like gap-seeking vulnerabilities, posture bonuses, or brace triggers.)_

### Tradeoffs

- **Pros:**
  - **Compact card notation:** Physically, printing `4:` on an attack card is shorter than printing `Moderate:`—so card real estate is not a real penalty.
  - **Per-attack shaping & balance knobs:** Cheap low-impact attacks targeting smaller goals can use lower thresholds; dominant big attacks can have their upper thresholds nudged up; maneuvers with only 1–2 meaningful outcomes don't have to invent unused rungs.
  - **Single-card resolution (no ping-pong):** After applying armor's `-X Impact`, everything needed to interpret $I_{\text{rem}}$ sits on the attacking card.
  - **Frees armor textboxes for situational modifiers:** Works cleanly _so long as_ armor stays in the 1D adjustment regime (§2).
- **Cons:**
  - **Cognitive scanning tax during Crisis Time:** Because we author far more attacks than armors, players cannot just memorize one set of thresholds. In simultaneous planning, if two `Red 6` attacks have different thresholds, defenders must parse _both_ Stage 1 `Strength` and Stage 3 thresholds to judge threat.
  - **Flat `-X` alpha-strike pressure:** Because armor is pushed toward flat `-X Impact` subtraction, heavier armor risks penalizing small attacks more than big hoarded strikes unless offset by Voluntary Out erosion and maneuver/modality variety.
  - **Loses defender-side non-linear curves:** Re-introducing modality-specific upper-rung stretching on armor pulls the 2D matrix right back in.
  - **Needs another lever for Minions & Bosses:** Fragile minions and tough bosses must be differentiated via Voluntary Outs availability, flat `-X` soak, or bespoke monster traits.

---

## 5. Placement Model C: Universal Baseline + Overrides (Critique & Clean C1 Variant)

### Why Naive "Selective Overrides on Both Sides" Cracks

An unconstrained hybrid—where a core baseline (`1–2 / 3–4 / 5–6 / 7+`) can be selectively overridden by _both_ armor cards (e.g., `-1 Impact`, `+2 to Severe/Out`) and attack cards (e.g., custom breakpoints)—breaks down under pressure:

1. **Mental-math reconstruction beats printed tables:** Because Constraint 1 requires appreciable benefits for every step up in armor weight, _almost every armor_ ends up overriding the baseline anyway. Writing those overrides as deltas (`+2 to Severe/Out vs. [Cut]/[Pierce]`) forces players to mentally reconstruct a virtual table on every hit instead of simply reading printed numbers.
2. **Two-sided override collisions:** If a `Minion (2+: Out)` is hit by a `Quick Feint (1: Off-Balance / 3+: Exposed)`, or a `Breastplate (+2 to Severe)` is hit by a `Low Sweep (1–2 / 3–4 / 5+)`, the rules have to define precedence for every collision between attacker overrides and defender overrides.

### Variant C1: Strict Harm-vs.-Maneuver Split (The Clean Hybrid)

The one way a hybrid avoids both cracks is a **clean domain split** so attacker and defender tables never collide:

- **Harm-Kind Strikes (`[Cut]`, `[Blunt]`, `[Pierce]`):** Attacks _never_ print thresholds—only their modality tag. The **Defender** (Unarmored core baseline, Armor card, or Minion/Boss card) owns the printed `Minor / Moderate / Severe / Out` thresholds.
- **Tactical Maneuvers (`Low Sweep`, `Feint`, `Grapple`):** Print their own compact 2–3 numeric rungs directly on the attack card and **bypass armor's Harm-Kind table** (matching physical intuition: plate armor does not stop a trip, feint, or grapple).
- **Non-Combat Scenes:** Use the unarmored core baseline (or GM-improvised bespoke rungs for special hazards).

This eliminates override collisions, keeps scanning near zero on routine strikes, preserves defender-side non-linear armor and minion curves, and still gives maneuvers clean single-card resolution—at the cost of still needing to manage modality matrix size on heavy armor cards.

---

## 6. Quick Comparison & Open Questions

| Dimension                       | Model A: Defender-Centric | Model B: Attacker-Centric   | Model C1: Harm/Maneuver Split     |
| :------------------------------ | :------------------------ | :-------------------------- | :-------------------------------- |
| **Table scanning load**         | Low (memorize your own)   | High (varies per attack)    | Low (routine) / Local (maneuver)  |
| **Authoring footprint**         | Low (few armors)          | High (many attacks)         | Low–Medium                        |
| **Non-linear armor curves**     | Native (risks 3×4 matrix) | Awkward (re-creates matrix) | Native on Harm (risks 3×4 matrix) |
| **Anti-alpha-strike armor**     | Strong (stretched uppers) | Harder (flat `-X` pressure) | Strong (stretched uppers)         |
| **Armor situational text room** | Crowded by table          | High (if 1D modifiers only) | Crowded if full 3-modality grid   |
| **Per-attack balance knobs**    | Weak                      | Strong                      | Maneuvers only (not routine hits) |
| **Minion / Boss curves**        | Native                    | Needs separate lever        | Native on Harm                    |
| **Bespoke maneuver flow**       | Minor ping-pong           | Single-card lookup          | Single-card lookup                |

### Open Questions to Pressure-Test

1. **Compressing the Defender-Side Armor Matrix:** In Models A and C1, can heavy armor keep non-linear upper-rung protection _without_ printing a 3×4 grid? (For example, printing _one_ primary threshold line on the armor card plus a one-line modality exception like `vs. [Blunt]: use baseline` or `vs. [Cut]: -2 Impact and convert to [Blunt]`.)
2. **Playtesting Voluntary Out Erosion vs. Hoarding:** With `Out` on the top rung (e.g., `7+`) and fresh Voluntary Outs absorbing `3–6`, do 3× `Cost 2` attacks actually erode a defender's outs reliably enough to beat hoarding 9 cards—and does the "obfuscated, probabilistic progression toward doom" feel tense and readable at the table?
3. **Interaction Between Stretched Thresholds and Voluntary Outs:** Flat `-2 Impact` reduces the Voluntary Out cost to reach `0`, `Minor`, `Moderate`, _and_ `Severe` equally; stretching `Severe`/`Out` upward (`5–6 / 7+ → 6–8 / 9+`) lowers the buy-off cost to dodge `Out` without making `Minor` free to zero out. Which buy-off feel produces better Crisis Time decisions?
4. **How Often Do Routine Weapons Want Different Curves?** If swords, axes, maces, and daggers all feel distinct enough via Stage 1 `Strength`, `Color`, Cost, modality tags (`[Cut]`/`[Blunt]`/`[Pierce]`), and special rules, Model C1 wins on scanning clarity. If we specifically want weapons to have distinct threshold curves (e.g., daggers easier to land `Minor`, axes harder to land `Minor` but lower `Out` threshold), Model B becomes much more compelling.
