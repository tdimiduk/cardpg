# Impact-to-Severity Threshold Tables

> **Status:** Working Best Bet (Orthogonal Stage 3 mapping primitive; Domain-Harm / Bespoke-Outcome split with Defender-owned structural tables, up to 3 armor qualifiers, and `Out` on the base table)
>
> **Related Documents:**
>
> - [placement-and-rationale.md](placement-and-rationale.md) — Architectural rationale, Model A/B/C placement comparison, alpha-strike math, and legacy post-mortem
> - [threat-ladder-and-voluntary-outs/README.md](../threat-ladder-and-voluntary-outs/README.md) — Primary companion candidate supplying the fresh-peer Voluntary Outs buffer
> - [open-design-space.md](../../open-design-space.md) — Resolution pipeline stages and core tensions

---

## 1. Core Mechanism

An **Impact-to-Severity Threshold Table** maps Stage 2 unabsorbed `Impact` ($I_{\text{rem}}$—after reactive defenses, Voluntary Outs, and pre-lookup modifiers) into discrete consequence severity bands.

### Working 4-Rung Core Baseline _(Provisional)_

When a resolving target has no specialized defense card covering the incoming domain, it uses the universal **Core Baseline**:

| Unabsorbed Impact ($I_{\text{rem}}$) | Severity Tier |
| :----------------------------------- | :------------ |
| `1–2`                                | **Minor**     |
| `3–4`                                | **Moderate**  |
| `5–6`                                | **Severe**    |
| `7+`                                 | **Out**       |

- **`Out` stays on the base table.** Taking a character out of a scene or fight is a native rung of the same resolution curve, requiring no separate HP track or knock-out subsystem.
- **Provisional Calibration:** The 4-rung structure and exact breakpoints (`1–2 / 3–4 / 5–6 / 7+`) are working defaults subject to realism and pacing playtests.

---

## 2. Table Ownership: Domain Harm vs. Bespoke Outcomes

To eliminate two-sided override collisions and keep Crisis Time scanning low, table ownership splits cleanly by **whether an action inflicts standard severity-tiered harm or bespoke non-tiered outcomes**:

| Action Type                                                                                                | Who Owns the Table?                                                                    | How Attacks Are Written                                                      | How Defender Abilities Interact                                                                                                                 |
| :--------------------------------------------------------------------------------------------------------- | :------------------------------------------------------------------------------------- | :--------------------------------------------------------------------------- | :---------------------------------------------------------------------------------------------------------------------------------------------- |
| **Domain Harm Attacks** (`[Cut]`, `[Blunt]`, `[Pierce]`, `[Fire]`, `[Psychic]`, `[Social]`, etc.)          | **Defender** (applicable Armor / Domain Defense / Creature card, else Core Baseline)   | Modality tag only; **no threshold table printed on the attack**              | Defender's domain card provides a stretched threshold line + up to 3 modality/situational qualifiers                                            |
| **Bespoke-Outcome Actions** (tactical maneuvers like `Low Sweep`, `Disarm`, `Feint`; custom scene hazards) | **Action / Hazard Card** (prints 2–3 compact numeric rungs directly alongside effects) | Compact local rungs (e.g., `1–2` Off-Balance · `3–4` Prone · `5+` Hard Fall) | Pre-lookup modifiers (`-X Impact vs. [Balance]`, Ready Loadout Outs) or tag caps (e.g., _"cannot be knocked `Prone`"_); never table replacement |

### Why This Boundary Scales Across Genres

- **Genre & Domain Portability:** A `Mind Blast` (`[Psychic]`) prints no threshold table. In a standard fantasy campaign without mental armor, it resolves cleanly against the Core Baseline using the `[Psychic]` / `[Mental]` Harm deck. Drop that exact same card into a psionics campaign where characters equip a `Psionic Aegis`, and the Aegis supplies a defender-side `[Psychic]` threshold table—with zero re-authoring of attack cards.
- **Clean Maneuver Defenses:** Because defender cards like `Acrobatic Stance` or `Sure-Footed` apply **before** the lookup (via `-X Impact`, a Ready Loadout Out, or a specific condition immunity), they defend smoothly against `Low Sweep` without colliding with its printed rungs.
- **Non-Combat Scenes:** Routine exploration, social, and stealth challenges resolve against the Core Baseline (or GM-improvised bespoke rungs for special hazards).

---

## 3. Defender Tables: Armor, Domain Defenses & Creatures

### Armor Format: 1 Structural Line + Up to 3 Qualifiers

To provide appreciable survival gains at every armor tier without creating 3×4 `Modality × Severity` grids, each worn armor card prints:

1. **One Primary Threshold Line:** The armor's baseline structural curve (its worst-case physical protection, typically `[Blunt]`), using **stretched upper rungs** (`Severe` / `Out`) so heavier armor meaningfully resists lethal blows without penalizing small `Cost 0–2` attacks.
2. **Up to 3 Short Qualifiers:** Modality-specific `-X Impact` bounce, modality conversion, or conditional vulnerabilities. Qualifiers are strictly protective (or conditionally disable protection)—armor never _adds_ Impact.

#### Illustrative Armor Progression _(Working Examples)_

- **Unarmored Baseline:** `1–2` Minor · `3–4` Moderate · `5–6` Severe · `7+` Out
- **Gambeson:** `1–2` Minor · `3–5` Moderate · `6–7` Severe · `8+` Out
- **Breastplate & Open Helm:** `1–2` Minor · `3–4` Moderate · `5–7` Severe · `8+` Out
  - `vs. [Cut] / [Pierce]:` `-1 Impact`
- **Full Harness:** `1` None · `2–4` Minor · `5–7` Moderate · `8–9` Severe · `10+` Out
  - `vs. [Cut]:` `-3 Impact`, convert remaining harm to `[Blunt]`
  - `vs. [Pierce]:` `-2 Impact`
  - `while Prone / Grappled:` ignore `[Pierce]` qualifier

_(Note: Flat `-X` qualifiers are used deliberately for **modality rock-paper-scissors**—e.g., Full Harness shrugging off routine sword `[Cut]`s to push attackers toward `[Blunt]`, maneuvers, or gap-seeking—while the stretched primary line handles general survival and anti-alpha-strike scaling.)_

### Symmetrical Minion & Boss Curves

Fragile minions and hulking foes use the exact same defender-table primitive without bespoke monster subsystems:

- **Goblin Minion:** `1` Minor · `2+` Out
- **Cave Troll:** `1–3` Minor · `4–6` Moderate · `7–9` Severe · `10+` Out

---

## 4. Interface Contract & Companion Assumptions

This primitive only maps unabsorbed $I_{\text{rem}}$ to a severity tier. Its working numbers (`7+` Out) assume it is paired with a **companion Stage 3 fresh-peer buffer**—such as [Voluntary Outs](../threat-ladder-and-voluntary-outs/README.md)—that:

1. **Absorbs Alpha Strikes for Fresh Peers (~3–6 Impact on demand):** Keeps fresh PCs and peer foes out of single-blow `Out` range without imposing artificial caps on attack stack size or freeform narrative actions.
2. **Erodes Over a Fight:** Small `Cost 0–2` attacks (`I = 2–4`) either land real intermediate harm or force the defender to spend/degrade Loadout Outs and accept positional sacrifices (`Cornered`, `Prone`) that narrow future outs—so once a defender's buffer collapses, a committed hit lands cleanly on `Out` through the same base table.
3. **Differentiates Minions Naturally:** Minions simply lack Voluntary Outs (and/or carry a compressed `2+` Out table).

> [!NOTE]
> **Standalone Use:** If these threshold tables are paired with a resolution engine that has _no_ Stage 3 Voluntary Out / mitigation buffer, the Core Baseline breakpoints (especially `Severe` and `Out`) will need upward retuning to preserve anti-one-shot protection for fresh PCs.

---

## 5. Open Calibration & Testing Questions

1. **4-Rung Realism & Pacing Test:** Validate whether 4 tiers (`Minor / Moderate / Severe / Out`) at `1–2 / 3–4 / 5–6 / 7+` produce the right wound cadence and lethality in playtraces—both for unarmored skirmishes and for armored knights paired with Voluntary Outs.
2. **Armor Qualifier Tuning:** Verify that the Breastplate and Full Harness primary curves + qualifiers give every step from Unarmored → Gambeson → Mail → Breastplate → Full Harness an unmistakable survival upgrade without re-introducing alpha-strike hoarding.
3. **Stretched Thresholds vs. Voluntary Out Buy-Off Feel:** Test how stretched upper rungs (`5–7 / 8+` or `8–9 / 10+`) feel when buying down an incoming hit with Voluntary Outs compared to flat `-X` qualifiers.
4. **Harm-Kind Deck Granularity:** Confirm how many severity decks per domain (`Minor / Moderate / Severe`, with `Out` either drawn or resolved directly) balance variety against table footprint.
