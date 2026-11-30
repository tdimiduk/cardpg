# Impact-to-Severity Threshold Tables

> **Status:** Working Best Bet (Stage 3 Impact-to-severity mapping primitive)
>
> **Related Documents:**
>
> - [placement-and-rationale.md](placement-and-rationale.md) — Architectural rationale, placement model comparison, alpha-strike math, and historical context
> - [voluntary-outs/README.md](../voluntary-outs/README.md) — Primary companion candidate supplying the Stage 3 Voluntary Outs buffer
> - [open-design-space.md](../../open-design-space.md) — Resolution pipeline stages and core design tensions

---

## 1. Core Mechanism

In Stage 3 of resolution, an **Impact-to-Severity Threshold Table** maps unabsorbed `Impact` ($I_{\text{rem}}$—what remains after Stage 2 resolution, active defenses or Voluntary Outs, and pre-lookup modifiers) into a discrete consequence tier.

### Core Baseline _(Provisional)_

When a target has no specialized defense card covering the incoming harm domain, it resolves against the universal **Core Baseline**:

| Unabsorbed Impact ($I_{\text{rem}}$) | Severity Tier | Resolution                                             |
| :----------------------------------- | :------------ | :----------------------------------------------------- |
| `1–2`                                | **Minor**     | Draw/apply a Minor consequence from the domain deck    |
| `3–4`                                | **Moderate**  | Draw/apply a Moderate consequence from the domain deck |
| `5–6`                                | **Severe**    | Draw/apply a Severe consequence from the domain deck   |
| `7+`                                 | **Out**       | Target is taken out of the scene or fight              |

- **Provisional Calibration:** Both the 4-rung structure and the exact breakpoints (`1–2 / 3–4 / 5–6 / 7+`) are working defaults pending realism and pacing playtests.

---

## 2. Table Ownership: Domain Harm vs. Bespoke Outcomes

Table ownership splits cleanly by whether an action inflicts standard severity-tiered harm or bespoke non-tiered outcomes:

| Action Type                                                                                    | Table Owner                                                                      | How the Action Is Written                                                    | How Defender Abilities Interact                                                                                        |
| :--------------------------------------------------------------------------------------------- | :------------------------------------------------------------------------------- | :--------------------------------------------------------------------------- | :--------------------------------------------------------------------------------------------------------------------- |
| **Domain Harm Attacks** (`[Cut]`, `[Blunt]`, `[Pierce]`, `[Fire]`, `[Psychic]`, `[Social]`, …) | **Defender** (applicable Armor, Domain Defense, or Creature card; else Baseline) | Modality tag and special rules; no threshold table printed on the attack     | Defender's card supplies a stretched threshold line plus up to 3 modality/situational qualifiers                       |
| **Bespoke-Outcome Actions** (tactical maneuvers like `Low Sweep`, `Disarm`, `Feint`; hazards)  | **Action / Hazard Card** (prints 2–3 compact numeric rungs alongside effects)    | Local numeric rungs (e.g., `1–2` Off-Balance · `3–4` Prone · `5+` Hard Fall) | Pre-lookup modifiers (`-X Impact vs. [Balance]`, active outs) or condition immunities (e.g., _"cannot be made Prone"_) |

### Genre & Scene Portability

- **Cross-Genre Scaling:** Because Domain Harm attacks carry only their modality tag, the same card adapts automatically to different settings. A `Mind Blast` (`[Psychic]`) resolves against the Core Baseline (drawing from the `[Psychic]`/`[Mental]` Harm deck) in a fantasy campaign, and against a defender's `Psionic Aegis` threshold table in a psionics campaign—using the exact same attack card.
- **Maneuver Defenses:** Defensive traits such as `Acrobatic Stance` or `Sure-Footed` apply before the rung lookup (via `-X Impact`, active outs, or specific condition immunities), interacting cleanly with bespoke maneuver rungs.
- **Non-Combat Scenes:** Routine exploration, social, and stealth challenges resolve against the Core Baseline, with GM-improvised bespoke rungs available for custom hazards.

---

## 3. Defender Tables: Armor, Domain Defenses & Creatures

### Armor Format: 1 Primary Line + Up to 3 Qualifiers

Each worn armor or domain defense card uses a compact two-part structure:

1. **One Primary Threshold Line:** The card's baseline structural curve (for physical armor, its worst-case protection—typically `[Blunt]`). Heavier armor stretches the upper rungs (`Severe` and `Out`) so each tier provides a clear survival upgrade against heavy blows while leaving light hits on the lower rungs.
2. **Up to 3 Short Qualifiers:** Modality-specific `-X Impact` reductions, modality conversions, or conditional lapses (e.g., when `Prone` or `Grappled`).

#### Illustrative Armor Progression _(Working Examples)_

- **Unarmored Baseline:** `1–2` Minor · `3–4` Moderate · `5–6` Severe · `7+` Out
- **Gambeson:** `1–2` Minor · `3–5` Moderate · `6–7` Severe · `8+` Out
- **Breastplate & Open Helm:** `1–2` Minor · `3–4` Moderate · `5–7` Severe · `8+` Out
  - `vs. [Cut] / [Pierce] (3+ Impact):` `-1 Impact` _(protects vitals on Moderate+ hits without zeroing out glancing `1–2` limb/face wounds or needing a `min` floor)_
- **Full Harness:** `1` None · `2–4` Minor · `5–7` Moderate · `8–9` Severe · `10+` Out
  - `vs. [Cut]:` `-3 Impact`, convert remaining harm to `[Blunt]`
  - `vs. [Pierce]:` `-2 Impact`
  - `while Prone / Grappled:` ignore `[Pierce]` qualifier

The two layers serve complementary roles: the **stretched primary line** governs general survival scaling across hit sizes, while **flat `-X` qualifiers** create modality rock-paper-scissors—for example, Full Harness shrugging off routine sword `[Cut]`s to incentivize `[Blunt]` weapons, maneuvers, or gap-seeking.

### Minions & Bosses

Creature durability uses the exact same defender-table primitive:

- **Goblin Minion:** `1` Minor · `2+` Out
- **Cave Troll:** `1–3` Minor · `4–6` Moderate · `7–9` Severe · `10+` Out

---

## 4. Pipeline Interface & Companion Buffer

This primitive is strictly a Stage 3 mapping from unabsorbed $I_{\text{rem}}$ to a severity tier. Resolution order in Stage 3 is: **1. Stage 2 raw $I$ → 2. Passive Defender Qualifiers & conversions → 3. Voluntary Outs → 4. Threshold Table Lookup**. Its working Core Baseline (`7+` Out) is calibrated to pair with a **Stage 3 fresh-peer mitigation buffer**—such as [Voluntary Outs](../voluntary-outs/README.md)—with three expected properties:

1. **Fresh-Peer Buffer (~`3–6` Impact on demand):** Keeps fresh PCs and peer foes out of single-blow `Out` range even against large committed or freeform attacks.
2. **Gradual Erosion Over a Fight:** Light-to-medium hits (`I = 2–4`) either land intermediate harm or force the defender to spend gear/loadout outs and accept positional sacrifices (`Cornered`, `Prone`) that narrow future options. Once that buffer wears down, a solid hit lands cleanly on `Out` through the same base table.
3. **Natural Minion Fragility:** Minions lack Voluntary Outs (and/or carry a compressed table such as `2+` Out), so a single solid strike dispatches them.

> [!NOTE]
> **Standalone Calibration:** If these threshold tables are used in a resolution engine with no Stage 3 mitigation buffer, the Core Baseline's upper breakpoints (`Severe` and `Out`) will need to be tuned higher to preserve single-blow survival for fresh PCs.

---

## 5. Open Calibration Questions

1. **4-Rung Realism & Pacing:** Confirm in playtraces whether 4 tiers (`Minor / Moderate / Severe / Out`) at `1–2 / 3–4 / 5–6 / 7+` deliver the right wound cadence and lethality across both unarmored skirmishes and armored fights paired with Voluntary Outs.
2. **Armor Tier Progression:** Tune the primary curves and qualifiers across Unarmored → Gambeson → Mail → Breastplate → Full Harness so every step feels like an unmistakable survival upgrade while keeping light attacks viable alongside heavy committed strikes.
3. **Stretched Rungs vs. Buy-Off Feel:** Test how stretched upper rungs (`5–7 / 8+`, `8–9 / 10+`) feel when buying down incoming Impact with Voluntary Outs compared to flat `-X` qualifiers.
4. **Harm-Kind Deck Granularity & Shared Crisis Exit Menu:** Determine the right balance of severity decks per domain (`Minor / Moderate / Severe`) for variety versus table footprint. Consolidating `Catestrophic` (Tier 4) into a compact **shared Crisis Exit menu or deck**—rather than maintaining separate `Out` sub-decks per damage type—cuts ~25% of sub-deck footprint for a terminal tier triggered at most once per combatant (see [consequence-authoring.md](../../consequence-authoring.md#2-4-tier-qualitative-content-architecture)).
