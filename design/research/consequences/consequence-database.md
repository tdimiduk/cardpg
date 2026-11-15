---
title: "Consequence Database Hub"
doc_type: "synthesis"
track: "verisimilitude"
origin: "Gemini 2.5 Pro"
epistemic_status:
  confidence: "medium"
  audited_by: "Gemini 4 Hydrogen (Antigravity)"
  vetted_by_human: false
  vetting_notes: "NEEDS SOURCE CHECK (no .citations.yaml sidecar): Hub and calibration registry lacking structured .citations.yaml coverage (and domain databases aside from partial consequences-social.md lack sidecars). Removed retired physical-harm-and-trauma.md reference, linked active domain syntheses, and updated decade-density table after stripping ungrounded legacy-report consequence rows."
related_files:
  - "design/research/consequences/consequences-combat.md"
  - "design/research/consequences/consequences-exploration.md"
  - "design/research/consequences/consequences-social.md"
  - "design/research/consequences/consequences-crafting.md"
  - "design/research/consequences/consequences-arcane.md"
  - "design/research/consequences/consequences-logistics.md"
  - "design/research/synthesis/physiology-and-survival/battlefield-trauma-triage-and-functional-persistence.md"
  - "design/research/synthesis/physiology-and-survival/cold-water-immersion-and-hypothermia.md"
  - "design/research/synthesis/physiology-and-survival/hydration-and-fluid-deficit-kinetics.md"
  - "design/research/synthesis/load-and-locomotion/load-strain-and-terrain-bailout-mechanics.md"
  - "design/research/synthesis/load-and-locomotion/postural-perturbation-and-balance-recovery.md"
  - "design/research/synthesis/craft-and-material/craft-process-failure-and-material-strain-triage.md"
  - "design/research/synthesis/physiology-and-survival/hardship-and-exertion.md"
  - "design/research/synthesis/combat/dynamics-of-duel.md"
---

# Consequence Database Hub

This file serves as the central hub and calibration guide for the structured, rules-independent databases of physical, cognitive, environmental, and social stress states for **caRdPG**, grounded in clinical medicine, biomechanics, wilderness survival, and historical research.

These databases are located in the research directory to prioritize factual verisimilitude. **Do not add card mechanics or game rules here.**

---

## AI Calibration Registry & Anchors

When brainstorming new entries, the AI must align its ratings with the calibration brackets below. Refer to these brackets to ensure consistent severity scaling across all sub-databases.

> [!NOTE]
> While the baseline calibration brackets below are defined in terms of physical trauma, **each domain-specific database contains its own specialized calibration guidelines** (e.g., mapping social ruin, psychological stress, environmental exposure, and crafting/labor accidents to the 1-100 scales). Refer to those files directly when generating entries for those domains.

### Calibration Brackets

#### Onset Impact (1-100) - Severity when it occurs:

- **1–10 (Minor)**: Mild distraction or nuisance pain. Easily ignored under adrenaline; minor stance shifts or temporary disorientation (e.g., Stumbled, Winded, Dust in Eyes).
- **11–30 (Moderate)**: Sharp/throbbing pain; partial impairment of a limb or sensory organ, noticeable bleeding. Noticeably degrades fine motor control and focus (e.g., Sprained Wrist, Shallow Laceration, Ringing Ears).
- **31–60 (Severe)**: Excruciating pain requiring muscle guarding; full impairment of a limb or sensory organ, simple bone fracture, moderate concussion (e.g., Broken Arm, Rib Fracture, Severe Concussion).
- **61–90 (Critical)**: Shock-inducing trauma; life-threatening internal organ damage, severe hemorrhaging, or systemic collapse/unconsciousness (e.g., Ruptured Spleen, Sucking Chest Wound, Compound Leg Fracture).
- **91–100 (Fatal)**: Instant death or permanent total incapacitation (e.g., Decapitation, Crushed Windpipe).

#### Terminal Impact (1-100) - Peak escalation if left untreated:

- **1–10 (Minor)**: Resolves or remains minor; no progressive threat or risk of complications.
- **11–30 (Moderate)**: Escalates to moderate distraction, minor secondary issues, or slight localized wear.
- **31–60 (Severe)**: Escalates to severe structural impairment, localized necrosis, or severe non-fatal systemic illness if neglected.
- **61–90 (Critical)**: Progresses to highly critical status, severe shock, massive infection, or major asset loss.
- **91–100 (Fatal)**: Guaranteed death or total destruction of the asset if not aggressively treated or mitigated (e.g., systemic sepsis, fatal blood loss, complete supply washout).
- **`-` (No Escalation)**: The consequence does not escalate over time. Its peak severity remains at its Onset Impact value.

> [!NOTE]
> **Non-Physical Escalation**: For Social consequences, Terminal Impact represents rumor-spreading, blackmail leaking, or panic escalating to persistent phobias. For Logistics consequences, it represents minor wear deteriorating to catastrophic structural failures (e.g., frayed rope snapping under tension).

#### Recovery Difficulty (1-100) - Care, time, and resources needed to clear:

- **1–10 (Trivial)**: Resolves naturally in seconds to minutes with deep breaths, basic cleaning, or minor tool adjustments.
- **11–30 (Minor)**: Resolves in hours to 1 week with basic field care, bandages, sleep, rehydration, or simple tool repairs (e.g., replacing small harness straps).
- **31–60 (Moderate)**: Resolves in 1 week to 2 months; requires clinical attention (stitches, splints, casting), specialized smithing/craft tools, or veterinary care.
- **61–90 (Major)**: Resolves in 2 months to 1 year; requires surgical intervention, rare antidotes, reconstructing destroyed facilities/wagons, or long-term convalescence.
- **91–100 (Permanent)**: Permanent, irreversible tissue loss, destruction of legendary assets, or permanent loss of a mount/capability.

> [!IMPORTANT]
> **Baseline Recovery Assumptions**: Ratings assume that recovery efforts occur under standard conditions (e.g., access to basic field tools, local village resources, clean water, or safe rest periods). If stranded in extreme wilderness or hostile territory, the effective Recovery Difficulty scales upward by **+20**.

> **Magic can modify these assumptions** In the Heroic setting, no consequence is truely permanent. It may be a whole quest to access the magic to do so for more severe consequences

> **Magic does not trivialize recovery** Magic can allow recovery where it would not otherwise be possible, accelerate the course, and shift the const around, but it does not just _poof_ injuries away.

---

## Canonical Tag Taxonomy

To maintain structured consistency across all sub-databases and prevent tag fragmentation, all entries must draw their tags from the following taxonomy:

### 1. Primary Categories (Pillars of Impact)

- `Physical`: Direct damage to anatomy, tissue, or bones.
- `Cognitive`: Disruption of logical thought, memory, concentration, or reaction speeds.
- `Sensory`: Impairments affecting sight, hearing, touch, or equilibrium.
- `Relational`: Damage to reputation, credibility, social status, or alliances.
- `Mental`: Severe psychological distress, anxiety, fear, or trauma.
- `Environmental`: Extreme weather, exposure (heat/cold), or wilderness hazards.
- `Alchemical`: Chemical exposure, toxicity, ingestion, or corrosive burns.
- `Arcane`: Unstable magical energy feedback, Ley-line static, or planar distortion.
- `Equipment`: Wear, breakage, or functional decline of weapons, armor, or tools.
- `Supply`: Depletion, spoilage, or loss of food, water, raw materials, or cargo.
- `Logistics`: Breakdowns in transport vehicles (wagons, carriages) or pack animal health.

### 2. Sub-Tags & Locations

- **Anatomy / Focus**: `Hands`, `Arms`, `Legs`, `Torso`, `Head`, `Eyes`, `Lung`, `Internal`, `Skin`, `Animal`, `Transport`.
- **Status / Progression**: `Bleeding`, `Sepsis`, `Exertion`, `Balance`, `Psych`, `Fatal`, `Status`, `Fire`, `Cold`, `Wear`, `Food`.

---

## Domain Databases

To keep file sizes manageable and organize consequences logically by the pillar of play, the database is partitioned into the following registries:

1. **[Combat Consequences](file:///home/tdimiduk/cardpg/cardpg/design/research/consequences/consequences-combat.md)**
   - _Scope:_ Direct martial engagements, weapon trauma (slashing, piercing, blunt), and tactical posture/movement penalties.
2. **[Exploration Consequences](file:///home/tdimiduk/cardpg/cardpg/design/research/consequences/consequences-exploration.md)**
   - _Scope:_ Traversing rugged terrain, environmental exposure (hypothermia, heatstroke), survival deprivations (water, food, sleep), and wilderness pathogens.
3. **[Social Consequences](file:///home/tdimiduk/cardpg/cardpg/design/research/consequences/consequences-social.md)**
   - _Scope:_ Interpersonal failures, psychological stress (panic, paranoia), reputation loss, blackmail, and systemic social exclusion.
4. **[Crafting Consequences](file:///home/tdimiduk/cardpg/cardpg/design/research/consequences/consequences-crafting.md)**
   - _Scope:_ Industrial accidents (smelting/acid burns, smoke inhalation), tool failures, repetitive strain/ergonomic injury, and labor fatigue.
5. **[Arcane & Alchemical Consequences](file:///home/tdimiduk/cardpg/cardpg/design/research/consequences/consequences-arcane.md)**
   - _Scope:_ Magical backdrafts, spellcasting feedback, elemental exposure (frost, flame), alchemical toxicity, and runic failures.
6. **[Logistics & Equipment Consequences](file:///home/tdimiduk/cardpg/cardpg/design/research/consequences/consequences-logistics.md)**
   - _Scope:_ Equipment wear, structural transport breakdowns, supply contamination, and pack animal injuries.

---

## Decade-Density Distribution

<!-- START_DENSITY_TABLE -->

| Decade     | Combat | Exploration | Social | Crafting | Arcane | Logistics | Total  |
| :--------- | :----: | :---------: | :----: | :------: | :----: | :-------: | :----: |
| **1–10**   |   1    |      0      |   1    |    1     |   1    |     2     | **6**  |
| **11–20**  |   1    |      0      |   1    |    2     |   0    |     1     | **5**  |
| **21–30**  |   2    |      2      |   1    |    1     |   2    |     2     | **10** |
| **31–40**  |   0    |      0      |   2    |    1     |   1    |     0     | **4**  |
| **41–50**  |   0    |      0      |   1    |    1     |   1    |     1     | **4**  |
| **51–60**  |   0    |      1      |   0    |    1     |   0    |     1     | **3**  |
| **61–70**  |   0    |      1      |   0    |    0     |   1    |     0     | **2**  |
| **71–80**  |   0    |      1      |   1    |    1     |   0    |     0     | **3**  |
| **81–90**  |   0    |      0      |   0    |    1     |   0    |     1     | **2**  |
| **91–100** |   0    |      0      |   1    |    1     |   0    |     0     | **2**  |

<!-- END_DENSITY_TABLE -->
