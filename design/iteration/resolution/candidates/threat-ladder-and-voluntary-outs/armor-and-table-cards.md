# Prototype Armor, Shields & Non-Combat Table Cards

> **Status:** Revised Concrete Prototype (Stage 3 `-X Impact` + Modality Conversion baseline; Shields flagged for dedicated follow-up iteration)
>
> **Related Documents:**
>
> - [README.md](README.md) — Core Threat Ladder & Voluntary Outs seed
> - [core-rules.md](../../../../rules/core-rules.md) — Settled `Burden` and Fatigue Cycle rules (`2 + Burden` Fatigue cards per cycle)
> - [armor-protection-and-combat-dynamics.md](../../../../research/synthesis/armor-protection-and-combat-dynamics.md) — Empirical grounding for material × modality regimes, BABT, zone coverage, and step-function shield degradation
> - [armored-ergonomics-fatigue-and-sensory-strain.md](../../../../research/synthesis/armored-ergonomics-fatigue-and-sensory-strain.md) — Empirical grounding for metabolic load, ROM restriction, and sensory strain

---

## 1. Design Intent & Stage 3 Order of Operations

These prototypes keep passive worn armor entirely in **Stage 3** using **tag-specific `-X Impact`** and **modality conversion**:

1. **Scale-Invariant & No Zeroed-Out Attacks:** Because armor acts on `Impact` ($I$) in Stage 3 rather than subtracting flat `Strength` in Stage 2, low-cost attacks still force deck flips (pushing the defender toward `Burden`-taxed Fatigue Cycles) while heavy armor shrugs off minor blows as zero on-table wounds.
2. **Threshold-Barrier Physics & Extreme-Impact Overflow:** Flat `-X Impact` naturally behaves like a physical defeat threshold—shutting down sub-threshold blows (`I = 1–4 → 0`) while letting extreme force (e.g., a Giant's `I = 20` axe) overflow cleanly into `Severe` without needing virtual higher rungs.
3. **Partial Coverage via `(min 1)` Floor:** Partial armor uses a `(min 1)` floor rather than a hard severity cap, keeping exposed limbs/face vulnerable to `Minor` hits while still preventing routine blows from reaching `Severe`—and without artificially capping monstrous impacts.
4. **Deferred Bypass Hooks (`Prone`, `Grappled`, `Gap-Seeking`):** Exact bypass rules are TBD; they will likely live on conditions (`Prone`, `Grappled`) or anti-armor attacks (`Half-Sword`, `Rondel Dagger`, `Bodkin`), but could end up on armor in some cases.

### Stage 3 Order of Operations

When resolving an incoming attack after Stage 2 produces raw `Impact` ($I$):

1. **Passive Armor:** Match the incoming attack's harm tag (`[Cut]`, `[Blunt]`, `[Pierce]`), apply that tag's `-X Impact` reduction (respecting any `(min 1)` floor), and apply any modality conversion (e.g., remaining `[Cut]` harm resolves on the `[Blunt]` Threat Ladder).
2. **Voluntary Outs:** The defender may pay Voluntary Outs against the remaining `Impact` to step it down further.
3. **Threat Ladder Lookup:** Resolve the final remaining `Impact` ($I_{\text{rem}}$) against the Threat Ladder (`1–2` Minor · `3–4` Moderate · `5+` Severe).

---

## 2. Passive Worn Armor Prototypes

> **Metabolic Cost (`Burden`):** Armor's primary endurance tax is already handled by the core Fatigue Cycle rule (`2 + Burden` Fatigue cards on reshuffle; see [core-rules.md](../../../../rules/core-rules.md#L40)). Heavier harnesses carry higher `Burden` justifying strong combat protection.

```yaml
- name: Padded Gambeson
  burden: 1
  tags:
    - Equipped
    - Armor
    - Textile
  rules:
    - "passive: -1 Impact vs. [Cut], [Blunt], and [Pierce]."
  notes: >
    Thick quilted linen (16-32 layers) shrugs off glancing I = 1 cuts, blunt edges,
    narrow bodkin points, and minor knocks, and softens moderate blows by 1 point
    so Voluntary Outs go further. Sharp heavy cuts and committed thrusts still
    slice cleanly through textile layers.

- name: Mail Hauberk (over Gambeson)
  burden: 2
  tags:
    - Equipped
    - Armor
    - Mail
  rules:
    - "passive: -3 Impact vs. [Cut] (and convert remaining harm to [Blunt])."
    - "passive: -1 Impact vs. [Blunt]."
  notes: >
    Riveted steel rings stop open-measure slashes cold—shrugging off routine I = 1-3
    sword cuts completely and turning heavy I = 5 cuts into Minor [Blunt] bruising
    (a sword is a poor blunt weapon against steel). Flexible rings add minimal rigid
    load distribution against warhammers (-1 Blunt from underlying gambeson) and
    offer no passive reduction against narrow [Pierce] thrusts or bodkins that
    wedge open riveted links.

- name: Breastplate & Open Helm
  burden: 2
  tags:
    - Equipped
    - Armor
    - Partial Plate
  rules:
    - "passive: -2 Impact vs. [Cut] and [Pierce] (minimum 1)."
    - "passive: -1 Impact vs. [Blunt]."
  notes: >
    Rigid steel over torso and cranium shields vitals from routine lethal strikes
    (pushing I = 5 cuts/thrusts down to Moderate) while the (min 1) floor reflects
    exposed limbs and open face taking Minor wounds from glancing blows. Avoids
    hard severity caps so extreme impacts (e.g., I = 20) still land Severe.

- name: Full Harness (Plate)
  burden: 3
  tags:
    - Equipped
    - Armor
    - Plate Harness
  rules:
    - "passive: -4 Impact vs. [Cut] (and convert remaining harm to [Blunt])."
    - "passive: -3 Impact vs. [Pierce]."
    - "passive: -2 Impact vs. [Blunt]."
  notes: >
    Shaped, hardened steel over a padded arming doublet forces human foes to
    abandon open-measure sword cuts (I = 1-4 -> 0; I = 5 -> Minor [Blunt]) and
    stops routine arrows/spears (I = 1-3 -> 0; I = 5 -> Minor [Pierce]).
    Warhammers/poleaxes (-2 Blunt), grappling/throws (untagged maneuvers),
    anti-armor Gap-Seeking techniques, and relentless deck attrition into
    Burden 3 Fatigue Cycles remain real threats.
```

---

## 3. Gear Quality & Upgrade Axes (Setting-Dependent)

Keeping armor in Stage 3 leaves clean room for historical quality tiers, fantasy materials, and enchantments without mandating a flat-stat treadmill:

1. **Burden Reduction (Tailoring / Exotic Materials):** Better suspension/tailoring (e.g., laced Milanese harness) or fantasy materials (e.g., mithril) drop `Burden` (`3 → 2` or `1`)—a major advantage in CardPG's Fatigue Cycle economy.
2. **Incremental Impact Tiers:** Tight `±1` steps separate munitions iron (`-3 Cut / -2 Pierce / -1 Blunt`) from quenched Milanese steel (`-4 / -3 / -2`) or enchanted/adamantine harness (`-5 / -4 / -3`).
3. **Modality Expansion & Active Wards:** Fantasy or enchanted armor can add reductions against non-physical tags (`-2 vs. [Fire]`, `[Acid]`, `[Magic]`) or grant a Ready Loadout Out.

---

## 4. Active Shield Prototypes (Ready Loadout Outs — Needs Dedicated Iteration)

> [!NOTE]
> **Open Iteration Thread:** Both shield prototypes below are placeholders pending a dedicated shields design thread. In particular, `Steel Buckler`'s repeatable `-2 Impact` → `Lose Ready` loop is currently too compelling and repetitive if re-readying is cheap.

```yaml
- name: Wooden Round Shield
  burden: 1
  tags:
    - Equipped
    - Shield
    - Ready Out
  rules:
    - "ready out (Intact): Interpose Shield Rim (-3 Impact vs. [Cut], [Blunt], or [Pierce]) -> Mark shield Splintered."
    - "ready out (Splintered): Sacrifice Shield (-3 Impact vs. [Cut], [Blunt], or [Pierce]) -> Shield is Shattered (unusable)."
  notes: >
    Occupies 1 Ready slot; its single available Ready Out transforms once the
    board is marked Splintered (not two simultaneous Ready Outs). Models
    step-function structural failure.

- name: Steel Buckler # [NEEDS ITERATION: re-ready loop too strong/repetitive]
  burden: 0
  tags:
    - Equipped
    - Shield
    - Ready Out
  rules:
    - "ready out: Deflect Bind (-2 Impact vs. melee [Cut] or [Pierce]) -> Lose Ready (must spend an action to re-ready)."
  notes: >
    Placeholder. Needs redesign so metal shields do not degenerate into a
    repetitive spend-and-re-ready -2 Impact loop.
```

---

## 5. Non-Combat Table Card Prototypes (Mirror Test)

Using the same Stage 3 syntax outside combat:

```yaml
- name: Ironclad Alibi
  tags:
    - Prep
    - Social
  rules:
    - "passive: -2 Impact vs. [Scandal] (and convert remaining harm to [Suspicion])."
    - "passive: -1 Impact vs. [Suspicion]."
  notes: >
    Passive social "armor": shrugs off routine I = 1-2 scandal jabs and converts
    heavier accusations into manageable suspicion, while remaining vulnerable to
    direct [Leverage] or [Exposure] maneuvers that undermine the alibi.

- name: Climbing Kit
  burden: 1
  tags:
    - Gear
    - Exploration
    - Ready Out
  rules:
    - "ready out: Anchor Piton & Rope (-2 Impact vs. [Fall] or [Slip]) -> Expend 1 Gear Use (or mark Tangled/Lost)."
  notes: >
    Active exploration Loadout Out: sits in a Ready slot during a treacherous climb
    and can be combined with a Situational Out (e.g., 'Lose Time (-2)') to survive
    a bad rockslide.
```

---

## 6. Quick Comparison Matrix (Baseline Rungs: `1–2` Minor · `3–4` Moderate · `5+` Severe)

| Incoming Attack (Raw Stage 2 $I$)        | Unarmored          | Padded Gambeson (`B1`)        | Mail Hauberk (`B2`)          | Breastplate & Helm (`B2`)     | Full Harness (`B3`)         |
| :--------------------------------------- | :----------------- | :---------------------------- | :--------------------------- | :---------------------------- | :-------------------------- |
| **Sword `[Cut]` (`I = 2`)**              | Minor `[Cut]`      | Minor `[Cut]` (`I = 1`)       | **No Consequence (`0`)**     | Minor `[Cut]` (`I = 1`, min)  | **No Consequence (`0`)**    |
| **Sword `[Cut]` (`I = 5`)**              | Severe `[Cut]`     | Moderate `[Cut]` (`I = 4`)    | Minor `[Blunt]` (`I = 2`)    | Moderate `[Cut]` (`I = 3`)    | Minor `[Blunt]` (`I = 1`)   |
| **Warhammer `[Blunt]` (`I = 4`)**        | Moderate `[Blunt]` | Moderate `[Blunt]` (`I = 3`)  | Moderate `[Blunt]` (`I = 3`) | Moderate `[Blunt]` (`I = 3`)  | Minor `[Blunt]` (`I = 2`)   |
| **Warhammer / Slam `[Blunt]` (`I = 7`)** | Severe `[Blunt]`   | Severe `[Blunt]` (`I = 6`)    | Severe `[Blunt]` (`I = 6`)   | Severe `[Blunt]` (`I = 6`)    | Severe `[Blunt]` (`I = 5`)  |
| **Spear / Bodkin `[Pierce]` (`I = 2`)**  | Minor `[Pierce]`   | Minor `[Pierce]` (`I = 1`)    | Minor `[Pierce]` (`I = 2`)   | Minor `[Pierce]` (`I = 1`)    | **No Consequence (`0`)**    |
| **Spear / Bodkin `[Pierce]` (`I = 5`)**  | Severe `[Pierce]`  | Moderate `[Pierce]` (`I = 4`) | Severe `[Pierce]` (`I = 5`)  | Moderate `[Pierce]` (`I = 3`) | Minor `[Pierce]` (`I = 2`)  |
| **Giant Axe `[Cut]` (`I = 20`)**         | Severe `[Cut]`     | Severe `[Cut]` (`I = 19`)     | Severe `[Blunt]` (`I = 17`)  | Severe `[Cut]` (`I = 18`)     | Severe `[Blunt]` (`I = 16`) |
| **`Low Sweep` / `Grapple` (`I = 4`)**    | Knocked Prone      | Knocked Prone                 | Knocked Prone                | Knocked Prone                 | Knocked Prone               |
