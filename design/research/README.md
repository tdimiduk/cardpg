---
title: Research Directory
doc_type: meta
track: ludology
origin: AI drafted
epistemic_status:
  confidence: medium
  vetted_by_human: false
---

# Research Directory

This directory houses the analytical and empirical foundation of **caRdPG**. Its purpose is to provide evidence-based grounding for game mechanics, separating _what is real_ and _how game systems function_ from _how we iterate on specific rules_ (which belongs in `/iteration`).

---

## The Two Research Tracks

Research in caRdPG operates across two distinct epistemological tracks:

### Track A: Verisimilitude Research (Physical Reality & Factual Bedrock)

The evidence-based foundation for our "Casual Realism" guiding principle. Governed by [.agent/standards/empirical_research_standards.md](../../.agent/standards/empirical_research_standards.md) and investigated by specialized subagents (`source_harvester`, `empirical_synthesizer`, `verisimilitude_auditor`).

- **[verisimilitude-sources.yaml](verisimilitude-sources.yaml)**: Master bibliography of vetted historical treatises, archaeological data, and scientific/medical publications.
- **[synthesis/](synthesis/)**: Domain-grouped empirical syntheses (`combat/`, `physiology-and-survival/`, `load-and-locomotion/`, `cognition-and-social/`, `craft-and-material/`). Start at each domain's `_overview.md` (`doc_type: "overview"`) for headline invariants and a routing table into the deeper topic syntheses (without prescribing game mechanics).
- **[consequences/](consequences/)**: Rules-independent trauma, failure, and hardship consequence databases (`consequence-database.md` hub and `consequences-*.md` domain registries) calibrated against empirical syntheses.

### Track B: Ludology & Game Design Theory (Systems & Secondary Sources)

The structural analysis of how tabletop mechanics generate player dynamics, tension, and agency.

- **[ludology-sources.yaml](ludology-sources.yaml)**: Curated catalog of secondary game design theory, analytical essays, system post-mortems, and ludological frameworks.
- **[theory/readings/](theory/readings/)**: Analytical literature notes on substantive game design essays, post-mortems, and critical analyses (e.g., `exploration-is-logistics.md`, `calibrating-your-expectations.md`). Analyzes how external systems work and how caRdPG adapts their insights to its card economy.
- **[inspiration-sources.yaml](inspiration-sources.yaml)**: Curated library of creative media touchstones (books, games, films) establishing a common aesthetic and thematic vocabulary.

---

## Epistemic Provenance & Frontmatter Standard

All internal syntheses and literature notes must include standardized YAML frontmatter tracking their origin, AI generation tool, and human vetting status:

```yaml
---
title: "Logistics & Equipment Consequence Database"
doc_type: "synthesis" # overview | report | synthesis | literature-note | card-database
track: "verisimilitude" # verisimilitude | ludology
origin: "Gemini 2.5 Pro" # Tool or human that laid the foundation
epistemic_status:
  confidence: "medium-low" # speculative | medium-low | medium | high
  audited_by: "Gemini 3.8" # Optional: Set when a newer model reviews/corrects the document
  vetted_by_human: false # false | "Tom Dimiduk (YYYY-MM)"
  vetting_notes: "Unvetted AI draft. Contains placeholder citations needing empirical validation."
related_files:
  - "design/research/synthesis/physiology-and-survival/hardship-and-exertion.md"
---
```

### Document Revision Rules:

- **Human Vetting Invariant (`vetted_by_human`):** AI agents must **never** set `vetted_by_human: true` (or assign a human reviewer identifier). Only human designers may mark a document as vetted by a human. When an agent makes substantial edits, structural rewrites, or conceptual additions to any document, the agent **must flip `vetted_by_human` to `false`** and summarize the changes in `vetting_notes` for human re-review.
- **Living Syntheses (`synthesis/`):** **Update in place.** Never spawn `-v2.md` files or delete living databases, as rules, card registries, and modules link to them directly. When a newer AI model audits or expands a file, update `audited_by` or `origin`, and update `confidence`. Git permanently preserves prior revisions.

---

## Contribution & Research Guidelines

- **Style:** Objective, analytical, and concise. Prioritize structured tables, timelines, and clear metrics over conversational exposition.
- **Quantification Standard:** When researching physical exertion, prioritize quantifiable metrics of energy expenditure. **Metabolic Equivalent of Task (METs)** is our system-agnostic standard for comparing action costs.
- **External Archival Mandate:** Whenever an agent or researcher fetches an external paper, report, or essay, archive a clean local copy into `design/research/sources/` (`verisimilitude/`, `ludology/`, or `ephemera/`), commit it to the nested repository, and link it in the appropriate catalog via `local_archive`.
- **Literature Sourcing & Human Escalation Protocol:** Follow the verified 5-tier open-access hierarchy (Internet Archive, Extension Bulletins, CDC Stacks/Federal guides, StatPearls, PMC) detailed in [.agent/standards/empirical_research_standards.md](../../.agent/standards/empirical_research_standards.md#4-literature-sourcing-ingestion-hierarchy--human-escalation) and [sources/README.md](sources/README.md). If a critical source is trapped behind an interactive gate/CAPTCHA, agents are explicitly empowered to request human web UI retrieval. If behind a paywall with no open-access equivalent, request human institutional library retrieval as a last resort.
- **Constraint:** **Do not propose specific game mechanics here.** This directory establishes facts and theoretical frameworks. Mechanic design and rule brainstorming belong in `design/iteration/` and `design/rules/`.<!-- BEGIN AUTO-TOC -->

## Research Catalog

### Bibliographies & Bedrock

| Document                                              | Summary                                                                                |
| :---------------------------------------------------- | :------------------------------------------------------------------------------------- |
| [Verisimilitude Sources](verisimilitude-sources.yaml) | A list of historical and scientific sources used to ground the game in casual realism. |
| [Inspiration Sources](inspiration-sources.yaml)       | A curated library of media (books, games, films) and their key design lessons.         |
| [Ludology Sources](ludology-sources.yaml)             | Catalog of secondary game design theory, essays, and ludological frameworks.           |

### Living Research Syntheses (`synthesis/`)

#### Combat & Kinematics (`synthesis/combat/`)

| Document                                                                                                                      | Summary                                                                                                                                                          |
| :---------------------------------------------------------------------------------------------------------------------------- | :--------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [Combat & Kinematics Research Overview](synthesis/combat/_overview.md)                                                        | Layer 1 domain overview summarizing human combat chronometrics, duel bioenergetics, haptic bind switching, weapon reach/lunge kinematics, and defensive yield... |
| [Dynamics of the Duel](synthesis/combat/dynamics-of-duel.md)                                                                  | Synthesizes the key findings from 'The Dynamics of the Duel' report into a concise summary of actionable design principles for combat pacing.                    |
| [Combat Spacing and Reach](synthesis/combat/combat-spacing-and-reach.md)                                                      | Synthesis of historical weapon lengths, armor, and fighting styles establishing a factual basis for a combatant's tactical threat bubble and reach.              |
| [Combat Timelines and Tempos](synthesis/combat/combat-timelines-and-tempos.md)                                                | Synthesis of combat timescales covering physiological phases, performance degradation, and discrete tactical action durations.                                   |
| [Action Duration, the Perceptual Present, and Motor Control](synthesis/combat/action-duration-and-perceptual-present.md)      | Cognitive neuroscience and motor-control synthesis of human action duration, the 2-3s perceptual present, and simultaneous action limits under stress.           |
| [Movement Interception, Kinematics, and Close-Proximity Engagement](synthesis/combat/movement-interception-and-kinematics.md) | Biomechanical synthesis of close-proximity (1-4 m) movement interception, reaction latencies, turning radii, weapon reach chords, and counter-rush mechanics.    |
| [Martial Defensive Yielding and Shield Triage](synthesis/combat/martial-defensive-yielding-and-shield-triage.md)              | Biomechanical and historical martial arts synthesis of defensive yielding, mitigation concessions (ward, deflection, footwork), cleavage limits, and recovery.   |

#### Physiology & Survival (`synthesis/physiology-and-survival/`)

| Document                                                                                                                                          | Summary                                                                                                                                                          |
| :------------------------------------------------------------------------------------------------------------------------------------------------ | :--------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [Physiology & Survival Research Overview](synthesis/physiology-and-survival/_overview.md)                                                         | Layer 1 domain overview summarizing hemorrhagic shock triage, stress-induced analgesia, dehydration kinetics, cold-water immersion, subterranean gas toxicity... |
| [Hardship and Exertion](synthesis/physiology-and-survival/hardship-and-exertion.md)                                                               | Synthesis of the functional impact of physical hardship, mapping real-world physiological stressors to severity levels for athletics, survival, and exploration. |
| [Cold Water Immersion and Hypothermia Kinetics](synthesis/physiology-and-survival/cold-water-immersion-and-hypothermia.md)                        | Synthesis of cold-water immersion physiology and hypothermia kinetics, distinguishing acute cold shock and incapacitation from slow core cooling.                |
| [Subterranean Gases and Blackdamp Toxicity](synthesis/physiology-and-survival/subterranean-gases-and-blackdamp-toxicity.md)                       | A synthesis of subterranean gas behavior, mine damps, flame extinction thresholds, and hypoxic syncope timelines grounded in Haldane (1895).                     |
| [Hydration, Fluid Deficit Kinetics, and Clinical Dehydration Grading](synthesis/physiology-and-survival/hydration-and-fluid-deficit-kinetics.md)  | Clinical synthesis of adult dehydration grading (% total body water deficit), osmolar thresholds, systemic degradation, and oral vs. IV rehydration kinetics.    |
| [Stress-Induced Analgesia and Acute Trauma Dissociation](synthesis/physiology-and-survival/stress-induced-analgesia.md)                           | Neurobiological synthesis of stress-induced analgesia, opioid and endocannabinoid pathways, threshold blunting vs. wind-up invariance, and decay kinetics.       |
| [Battlefield Trauma Triage and Functional Persistence](synthesis/physiology-and-survival/battlefield-trauma-triage-and-functional-persistence.md) | Clinical trauma triage and shock kinetics synthesis covering blood-loss thresholds, lethal triad failure, TCCC concessions, and post-stress impairment cascades. |

#### Load & Locomotion (`synthesis/load-and-locomotion/`)

| Document                                                                                                                                               | Summary                                                                                                                                                          |
| :----------------------------------------------------------------------------------------------------------------------------------------------------- | :--------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [Load & Locomotion Research Overview](synthesis/load-and-locomotion/_overview.md)                                                                      | Layer 1 domain overview summarizing load carriage energetics, uneven-terrain mechanics, postural stability recovery, and flagging legacy load-carriage verifi... |
| [Load Carriage, Rigging Biomechanics, and Transport Energetics](synthesis/load-and-locomotion/load-carriage-and-pack-biomechanics.md)                  | Quantitative synthesis of human and quadrupedal load carriage energetics, pack-frame pelvic force transfer, carry awkwardness, and equid carrying thresholds.    |
| [Load Strain, Terrain Perturbation, and Locomotor Bailout Mechanics](synthesis/load-and-locomotion/load-strain-and-terrain-bailout-mechanics.md)       | Biomechanical synthesis of loaded locomotion on uneven terrain, covering metabolic cost surges, bailout concessions, and acute injury thresholds.                |
| [Postural Perturbation, Loss of Equilibrium & Dynamic Recovery Mechanics](synthesis/load-and-locomotion/postural-perturbation-and-balance-recovery.md) | Biomechanical synthesis of postural perturbation thresholds, compensatory stepping and clinching concessions, fall failure kinematics, and recovery curves.      |

#### Cognition & Social (`synthesis/cognition-and-social/`)

| Document                                                                                                                                                   | Summary                                                                                                                                                          |
| :--------------------------------------------------------------------------------------------------------------------------------------------------------- | :--------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [Cognition & Social Research Overview](synthesis/cognition-and-social/_overview.md)                                                                        | Layer 1 domain overview summarizing cognitive load-shedding, sleep debt, acoustic panic/C2 breakdown, and interpersonal face-work/trust repair, and routing r... |
| [Cognitive Overload, Task Shedding, and Error Breakdown Under Stress](synthesis/cognition-and-social/cognitive-overload-and-task-shedding-under-stress.md) | Cognitive human-factors synthesis of attentional narrowing, adaptive task-shedding concessions, error breakdown modes, vigilance decrement, and sleep debt loss. |
| [Interpersonal Face-Work, Poise Breakdown & Trust Repair](synthesis/cognition-and-social/interpersonal-face-work-and-trust-repair.md)                      | Psychosocial, neuroendocrine, and legal-historical synthesis of face-work threats, corrective rituals, deception cognitive costs, and trust recovery kinetics.   |
| [Acute Panic and Command Cohesion Breakdown](synthesis/cognition-and-social/acute-panic-and-command-cohesion-breakdown.md)                                 | Quantitative synthesis of C2 communication overload, acute panic, acoustic trauma thresholds, task-shedding concessions, and recovery kinetics.                  |

#### Craft & Material (`synthesis/craft-and-material/`)

| Document                                                                                                                                                      | Summary                                                                                                                                                          |
| :------------------------------------------------------------------------------------------------------------------------------------------------------------ | :--------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [Craft & Material Research Overview](synthesis/craft-and-material/_overview.md)                                                                               | Layer 1 domain overview summarizing material failure limits, craft triage trade-offs, and workshop trauma timelines, and routing readers to topic syntheses i... |
| [Craft Process Failure, Material Strain Triage & Workshop Trauma Mechanics](synthesis/craft-and-material/craft-process-failure-and-material-strain-triage.md) | Quantitative synthesis of craft material failure, workshop trauma thresholds (burns, fumes, strain), field triage concessions, and healing timelines.            |

### Consequence Databases (`consequences/`)

| Document                                                                             | Summary                                                                                                                                              |
| :----------------------------------------------------------------------------------- | :--------------------------------------------------------------------------------------------------------------------------------------------------- |
| [Consequence Database Hub](consequences/consequence-database.md)                     | A central hub and calibration guide for the structured, rules-independent databases of physical, cognitive, environmental, and social stress states. |
| [Combat Consequence Database](consequences/consequences-combat.md)                   | A structured, rules-independent database of physical injuries, tactical disruptions, and combat-related trauma.                                      |
| [Exploration Consequence Database](consequences/consequences-exploration.md)         | A structured, rules-independent database of environmental hazards, travel-related hardship, and wilderness trauma.                                   |
| [Social Consequence Database](consequences/consequences-social.md)                   | A structured, rules-independent database of social fallout, reputational damage, and psychological stress.                                           |
| [Crafting and Labor Consequence Database](consequences/consequences-crafting.md)     | A structured, rules-independent database of workplace accidents, industrial hazards, downtime exhaustion, and material strain.                       |
| [Arcane & Alchemical Consequence Database](consequences/consequences-arcane.md)      | A structured, rules-independent database of magical backdrafts, alchemical toxicity, elemental exposure, and runic failures.                         |
| [Logistics & Equipment Consequence Database](consequences/consequences-logistics.md) | A structured, rules-independent database of equipment wear, transport breakdowns, supply contamination, and pack animal injuries.                    |

### Game Design Theory (`theory/readings/`)

| Document                                                                                                                                                     | Summary                                                                                                                                                          |
| :----------------------------------------------------------------------------------------------------------------------------------------------------------- | :--------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [Literature Note: How OSR Teaches Us That Exploration Is Logistics](theory/readings/exploration-is-logistics.md)                                             | Analysis of OSR resource management and its application to CardPG's card economy and exploration pacing.                                                         |
| [Literature Note: Calibrating Your Expectations](theory/readings/calibrating-your-expectations.md)                                                           | Analysis of Justin Alexander's Casual Realism, mortal power thresholds, and their application to CardPG's grounded heroism.                                      |
| [Literature Note: Granular Tempos, Non-Interrupt Spatial Engagement, and Physical Card Action Tracking](theory/readings/temporal-spatial-card-mechanisms.md) | A comparative ludological analysis of tabletop RPGs, wargames, and card systems modeling short round durations (1-3s), non-interrupt spatial engagement, and ... |

_Last synced from `research/index.yaml` via `audit-index`._

<!-- END AUTO-TOC -->
