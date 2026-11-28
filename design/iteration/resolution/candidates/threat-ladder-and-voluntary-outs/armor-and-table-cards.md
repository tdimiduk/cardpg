# Prototype Armor, Shields & Non-Combat Table Cards

> **Status:** Early Concrete Prototype (Testing how tag-based Threat Ladder modifiers and Ready Loadout Outs read on actual cards)
>
> **Related Documents:**
>
> - [README.md](README.md) — Core Threat Ladder & Voluntary Outs seed
> - [armor-protection-and-combat-dynamics.md](../../../../research/synthesis/armor-protection-and-combat-dynamics.md) — Empirical grounding for material × modality regimes, BABT, zone coverage, and step-function shield degradation

---

## 1. Design Intent

These prototypes test two card-local mechanisms (10x Rule) without introducing global lookup tables:

1. **Passive Worn Armor (Threat Ladder Modifiers by Tag):** Modifies incoming Harm-Kind ladders at Stage 3 via **modality conversion** (`Convert [Cut] → [Blunt]`), **severity caps** (`Cap [Cut] at Moderate`), and **tag-specific Impact reduction** (`-1` or `-2` Impact vs. `[Blunt]`). Notice that applying `-2` Impact to `[Blunt]` _after_ converting `[Cut]` → `[Blunt]` gives Full Harness both cut-shrugging and meaningful blunt attenuation in two short lines of text, while still letting heavy `[Blunt]` blows (`I ≥ 7`) reach `Severe`.
2. **Active Shields & Gear (Ready Loadout Outs):** Sit in one of the defender's `1–2` **Ready** slots and provide a visible Voluntary Out that degrades via **step-function damage/consumption** (`Splintered`, `Spent`) rather than HP erosion.

---

## 2. Passive Worn Armor Prototypes

```yaml
- name: Padded Gambeson
  burden: 1
  tags:
    - Equipped
    - Armor
    - Textile
  rules:
    - "passive: -1 Impact vs. [Blunt]."
  notes: >
    Light quilted textile cushions minor glancing impacts (I = 1 blunt bounces off,
    and moderate blunt blows are 1 point easier to buy down), but sharp blades ([Cut])
    and narrow points ([Pierce]) cut straight through.

- name: Mail Hauberk (over Gambeson)
  burden: 2
  tags:
    - Equipped
    - Armor
    - Mail
  rules:
    - "passive: Convert [Cut] to [Blunt]."
    - "passive: -1 Impact vs. [Blunt]."
  notes: >
    Flexible steel rings stop open-measure slashes from slicing flesh—converting [Cut]
    into [Blunt] trauma—and the underlying gambeson still shrugs off glancing I = 1 blows.
    However, mail adds almost no rigid load distribution against heavy warhammers/maces
    (same -1 Blunt as gambeson) and offers no passive reduction against narrow [Pierce]
    thrusts or bodkins that wedge open riveted rings.

- name: Breastplate & Open Helm
  burden: 1
  tags:
    - Equipped
    - Armor
    - Partial Plate
  rules:
    - "passive: Cap [Cut] and [Pierce] at Moderate (Rung 2)."
    - "passive: -1 Impact vs. [Blunt]."
    - "passive: Bypassed while Prone or Grappled."
  notes: >
    Rigid steel over the torso and crown prevents open-measure cuts or thrusts from
    reaching Severe vitals, while leaving limbs and face exposed to Minor/Moderate wounds.
    Lighter and less encumbering than full harness, with modest blunt load distribution.

- name: Full Harness (Plate)
  burden: 2
  tags:
    - Equipped
    - Armor
    - Plate Harness
  rules:
    - "passive: Convert [Cut] to [Blunt]."
    - "passive: -2 Impact vs. [Blunt]; -1 Impact vs. [Pierce]."
    - "passive: Bypassed while Prone or Grappled (and against Gap-Seeking attacks)."
  notes: >
    Covers main surfaces in shaped steel over a padded arming doublet.
    - Routine sword [Cut] (I = 1–2): converts to [Blunt], -2 Impact -> 0 (shrugged off
      as Stage 2 deck flips / physical effort only).
    - Heavy sword [Cut] (I = 5–6): converts to [Blunt], -2 Impact -> I = 3–4 (Moderate BABT,
      never a Severe slash).
    - Warhammer / Mace [Blunt] (I = 4): -2 Impact -> I = 2 (Minor Blunt—clearly better
      than gambeson/mail, yet a massive I = 7+ warhammer or Troll Slam still lands Severe).
    - Maneuvers (Low Sweep, Grapple) carry no [Cut]/[Blunt]/[Pierce] tag and bypass plate
      entirely—setting up Prone/Grappled to strip the harness's passive protection.
```

---

## 3. Active Shield Prototypes (Ready Loadout Outs)

```yaml
- name: Wooden Round Shield
  burden: 1
  tags:
    - Equipped
    - Shield
    - Ready Out
  rules:
    - "ready out: Interpose Shield Rim (-3 Impact vs. [Cut], [Blunt], or [Pierce]) -> Mark shield Splintered."
    - "ready out (if Splintered): Sacrifice Shield (-3 Impact vs. [Cut], [Blunt], or [Pierce]) -> Shield is Shattered (unusable)."
  notes: >
    Occupies 1 Ready slot. Models step-function structural failure: one solid rim
    interception splinters the plank (blocking further clean rim blocks), leaving only
    a final desperate sacrifice before the board splits apart.

- name: Steel Buckler
  burden: 0
  tags:
    - Equipped
    - Shield
    - Ready Out
  rules:
    - "ready out: Deflect Bind (-2 Impact vs. melee [Cut] or [Pierce]) -> Lose Ready (must spend an action to re-ready)."
  notes: >
    Does not splinter like a wooden board, so instead of structural destruction it trades
    tempo/guard—losing its Ready state until the fighter re-establishes the bind.
    Smaller absorption (-2) and narrow coverage (melee only, no heavy [Blunt] soak).
```

---

## 4. Non-Combat Table Card Prototypes (Mirror Test)

To verify the same two primitives work seamlessly outside combat:

```yaml
- name: Ironclad Alibi
  tags:
    - Prep
    - Social
  rules:
    - "passive: Convert [Scandal] to [Suspicion]."
    - "passive: -1 Impact vs. [Suspicion]."
  notes: >
    Passive social "armor": deflects outright reputational ruin into manageable suspicion
    and shrugs off trivial I = 1 social jabs, while still being vulnerable to direct
    [Leverage] or [Exposure] maneuvers that undermine the alibi.

- name: Climbing Kit
  burden: 1
  tags:
    - Gear
    - Exploration
    - Ready Out
  rules:
    - "ready out: Anchor Piton & Rope (-2 Impact vs. [Fall] or [Slip]) -> Expend 1 Gear Use (or mark Tangled/Lost)."
  notes: >
    Active exploration Loadout Out: sits in a Ready slot during a treacherous climb and
    can be combined with a Situational Out (e.g., 'Lose Time (-2)') to survive a bad rockslide.
```

---

## 5. Quick Comparison Matrix (Baseline Rungs: `1–2` Minor · `3–4` Moderate · `5+` Severe)

| Incoming Attack (Unmitigated $I$)        | Unarmored          | Padded Gambeson              | Mail Hauberk                 | Breastplate & Helm           | Full Harness (Plate)          |
| :--------------------------------------- | :----------------- | :--------------------------- | :--------------------------- | :--------------------------- | :---------------------------- |
| **Sword `[Cut]` (`I = 2`)**              | Minor `[Cut]`      | Minor `[Cut]`                | Minor `[Blunt]` (`I = 1`)    | Minor `[Cut]`                | **No Consequence (`0`)**      |
| **Sword `[Cut]` (`I = 5`)**              | Severe `[Cut]`     | Severe `[Cut]`               | Moderate `[Blunt]` (`I = 4`) | Moderate `[Cut]` (capped)    | Moderate `[Blunt]` (`I = 3`)  |
| **Warhammer `[Blunt]` (`I = 4`)**        | Moderate `[Blunt]` | Moderate `[Blunt]` (`I = 3`) | Moderate `[Blunt]` (`I = 3`) | Moderate `[Blunt]` (`I = 3`) | Minor `[Blunt]` (`I = 2`)     |
| **Warhammer / Slam `[Blunt]` (`I = 7`)** | Severe `[Blunt]`   | Severe `[Blunt]` (`I = 6`)   | Severe `[Blunt]` (`I = 6`)   | Severe `[Blunt]` (`I = 6`)   | Severe `[Blunt]` (`I = 5`)    |
| **Spear / Bodkin `[Pierce]` (`I = 5`)**  | Severe `[Pierce]`  | Severe `[Pierce]`            | Severe `[Pierce]`            | Moderate `[Pierce]` (capped) | Moderate `[Pierce]` (`I = 4`) |
| **`Low Sweep` / `Grapple` (`I = 4`)**    | Knocked Prone      | Knocked Prone                | Knocked Prone                | Knocked Prone                | Knocked Prone                 |

### Immediate Observations to Stress-Test

1. **Conversion + `-X Impact` is doing heavy lifting cleanly:** Full Harness only needs two passive rules (`Convert [Cut] → [Blunt]` + `-2 vs [Blunt]; -1 vs [Pierce]`) to produce historically grounded behavior across swords, warhammers, spears, and grappling—without any lookup table.
2. **Watch `Gap-Seeking` / `Half-Sword`:** Should `Half-Sword` ignore Full Harness's `-1 vs [Pierce]` altogether, or just downgrade Plate to Partial/Unarmored while imposing a close-reach/maneuver cost on the attacker?
3. **Check `Breastplate` vs. `Mail Hauberk`:** Right now Breastplate caps `[Cut]` and `[Pierce]` at `Moderate`, whereas Mail converts `[Cut]` → `[Blunt]` and takes `Severe [Pierce]`. That feels like a very crisp real-world distinction (partial rigid plate protects vitals from severe thrusts/cuts; full-sleeve mail turns slashes into bruises everywhere but loses to bodkins/warhammers).
4. **Check `I = 1–2` Gambeson vs. Mail against `[Cut]`:** Against `I = 2` `[Cut]`, Mail still takes `I = 1` (`Minor [Blunt]`), which is easily zeroed out by a single `-1` Voluntary Out (or `-2` if we want mail to shrug off `I = 1` cuts completely, which it already does: `1 - 1 = 0`).
