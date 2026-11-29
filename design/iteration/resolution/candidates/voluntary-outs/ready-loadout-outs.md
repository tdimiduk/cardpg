# Prototype Ready Loadout Outs: Active Shields & Non-Combat Table Cards

> **Status:** Working Prototypes (Active Ready Loadout Outs; Shields flagged for dedicated follow-up iteration)
>
> **Related Documents:**
>
> - [README.md](README.md) — Core Voluntary Outs candidate (Situational Outs + Ready Loadout Outs)
> - [severity-threshold-tables/README.md](../severity-threshold-tables/README.md) — Companion Stage 3 threshold tables (owns **Passive Worn Armor** and passive domain defenses like `Ironclad Alibi`)
> - [core-rules.md](../../../../rules/core-rules.md) — Settled `Burden` and Fatigue Cycle rules (`2 + Burden` Fatigue cards per cycle)
> - [armor-protection-and-combat-dynamics.md](../../../../research/synthesis/armor-protection-and-combat-dynamics.md) — Empirical grounding for active shields and step-function gear degradation

---

## 1. Scope: Active Ready Loadout Outs vs. Passive Defenses

Mirroring the empirical split between **passive worn armor** and **active shields** in [armor-protection-and-combat-dynamics.md](../../../../research/synthesis/armor-protection-and-combat-dynamics.md):

- **Passive Defenses** (worn armor, psionic wards, passive social defenses like an _Ironclad Alibi_) live on Defender Threshold Tables in [severity-threshold-tables/README.md](../severity-threshold-tables/README.md).
- **Active Ready Loadout Outs** (shields, parrying tools, stances, climbing kits, political favors) live here. A defender keeps `1–2` Loadout Table Cards **Ready**; each contributes a standing Voluntary Out (`-1` to `-3` Impact) that degrades via step-function damage, consumption, or tactical exposure rather than passive flat soak.

---

## 2. Active Shield Prototypes _(Working Direction — Open Sacrifice-Trigger Question)_

Active shields split their protection across **Stage 2 (Active Deflection)** and, for larger plank shields, **Stage 3 (Rim Interposition / Sacrifice)**:

- **Stage 2 Active Deflection (Standing Hand-Pitch Permission):** While wielding a shield in hand, you may pitch cards from hand directly to add their Color Strength against incoming **direct physical harm** (`[Cut]`, `[Pierce]`, `[Blunt]`, `[Missile]`—not `[Maneuver]` or `[Disengage]`) without playing a printed `Defend` card. Because pitching burns hand cards and accelerates `2 + Burden` Fatigue Cycles, active deflection pays an immediate tempo/stamina cost with no re-ready stall loop.
  - **Size Scaling:** Larger shields raise the per-defense card cap (`1` for Buckler, `2` for Round/Heater, `3` for Pavise) and allow **Defend Yellow with Red** (putting a wide barrier in front of a tricky strike or shot).
  - **Two-Handed / Off-Hand Exclusion:** Holding a shield occupies the hand (naturally excluding 2H attacks); any strapped shield that permits using that hand prints a card-local rule disabling shield blocking whenever that hand is used.
- **Stage 3 Shield Sacrifice (Larger Shields Only — Open Availability Question):** Small metal shields (`Steel Buckler`) do **not** grant a Stage 3 shield-sacrifice Out (a blown block with a buckler risks wrist/arm trauma rather than splintering a plank). Larger wooden/plank shields can still absorb Impact via step-function degradation (`Intact -> Splintered -> Shattered`), though **how that Stage 3 option becomes available** (always Ready, gated on committing ≥1 card in Stage 2, flip-triggered, or drawn probabilistically from a small shield/situational pool) remains an open question for follow-up iteration.

```yaml
- name: Steel Buckler
  burden: 0
  tags:
    - Equipped
    - Shield
  rules:
    - "defend (Stage 2): Against a melee [Cut], [Pierce], or [Blunt] attack, you may pitch up to 1 card from hand to add its matching Color Strength without accruing Impact."
  notes: >
    Pure Stage 2 active deflection tool—no Stage 3 shield-sacrifice Out (a blown
    block hits your wrist/arm rather than splintering a board). No re-ready loop:
    every deflection spends a hand card. Metal wear/denting on heavy [Blunt] hits
    is TBD.

- name: Wooden Round Shield
  burden: 1
  tags:
    - Equipped
    - Shield
    - Ready Out
  rules:
    - "defend (Stage 2): Against [Cut], [Pierce], [Blunt], or [Missile] attacks, you may pitch up to 2 cards from hand to add their Color Strength without accruing Impact. You may use Red values to defend Yellow attacks."
    - "ready out (Intact — availability TBD): Interpose Shield Rim (-3 Impact vs. [Cut], [Blunt], [Pierce], or [Missile]) -> Mark shield Splintered."
    - "ready out (Splintered — availability TBD): Sacrifice Shield (-3 Impact vs. [Cut], [Blunt], [Pierce], or [Missile]) -> Shield is Shattered (unusable)."
  notes: >
    Center-grip plank shield. Stage 2 hand-pitching models active boss/angled
    deflection (nil shield damage); Stage 3 step-function degradation models
    rim cleavage and plank splintering.

- name: Strapped Heater Shield
  burden: 1 # or 2 for heavier kite variants
  tags:
    - Equipped
    - Shield
    - Ready Out
  rules:
    - "defend (Stage 2): Against [Cut], [Pierce], [Blunt], or [Missile] attacks, you may pitch up to 2 cards from hand to add their Color Strength without accruing Impact. You may use Red values to defend Yellow attacks."
    - "passive: If you use your shield hand for another task or grip this round, you cannot use this shield to defend."
    - "ready out (Intact — availability TBD): Brace Plank (-3 Impact vs. [Cut], [Blunt], [Pierce], or [Missile]) -> Mark shield Splintered."
    - "ready out (Splintered — availability TBD): Sacrifice Shield (-3 Impact vs. [Cut], [Blunt], [Pierce], or [Missile]) -> Shield is Shattered (unusable)."
  notes: >
    Prototype strapped-arm variant illustrating the card-local off-hand rule.
    Further differentiation vs. center-grip round shields (e.g., Burden,
    mounted/brace synergy, or passive missile coverage) is TBD.

- name: Pavise
  burden: 2
  tags:
    - Equipped
    - Shield
    - Ready Out
  rules:
    - "defend (Stage 2): Against [Cut], [Pierce], [Blunt], or [Missile] attacks, you may pitch up to 3 cards from hand to add their Color Strength without accruing Impact. You may use Red values to defend Yellow attacks."
    - "ready out (Intact — availability TBD): Hide Behind Pavise (-3 Impact vs. [Cut], [Blunt], [Pierce], or [Missile]) -> Mark shield Splintered."
    - "ready out (Splintered — availability TBD): Sacrifice Pavise (-3 Impact vs. [Cut], [Blunt], [Pierce], or [Missile]) -> Shield is Shattered (unusable)."
  notes: >
    Heavy full-body plank shield; high Burden reflects unilateral shoulder
    fatigue (propped/deployed stationary rules TBD).
```

---

## 3. Non-Combat Ready Loadout Out Prototypes

In 1–2 exchange non-combat scenes (where multi-exchange combat erosion doesn't apply), Ready Loadout Outs should carry **persistent, scene-meaningful costs** (expended gear, burned favors, compromised cover) rather than transient tempo losses:

```yaml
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

- name: Courtly Favor
  tags:
    - Prep
    - Social
    - Ready Out
  rules:
    - "ready out: Call In a Patron (-3 Impact vs. [Scandal] or [Social]) -> Burn this Favor (permanently spent)."
  notes: >
    Active social Loadout Out: lets a PC survive a devastating social blow in a
    single-exchange audience, at the permanent cost of an ally's debt.
```
