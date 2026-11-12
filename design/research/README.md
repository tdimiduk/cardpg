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
- **[reports/](reports/)**: Legacy archive of prior external Gemini Deep Research reports (e.g., trauma timelines, metabolic costs of armor). Each report contains its historical findings (`report.md`), research mandate (`prompt.md`), and tooling metadata (`meta.yaml`). Agents must never author new report folders here; all new research produces living syntheses in `synthesis/` or literature notes in `theory/readings/`.
- **[synthesis/](synthesis/)**: Pure domain syntheses and consequence databases (e.g., `armor.md`, `consequences-combat.md`). Synthesizes raw empirical data into structured reference tables of physical constraints, failure modes, and recovery kinetics (without prescribing game mechanics).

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
doc_type: "synthesis" # report | synthesis | literature-note | card-database
track: "verisimilitude" # verisimilitude | ludology
origin: "Gemini 2.5 Pro" # Tool or human that laid the foundation
epistemic_status:
  confidence: "medium-low" # speculative | medium-low | medium | high
  audited_by: "Gemini 3.8" # Optional: Set when a newer model reviews/corrects the document
  vetted_by_human: false # false | "Tom Dimiduk (YYYY-MM)"
  vetting_notes: "Unvetted AI draft. Contains placeholder citations needing empirical validation."
related_files:
  - "design/research/reports/functional-decline-under-physical-hardship/report.md"
---
```

### Document Revision Rules:

- **Human Vetting Invariant (`vetted_by_human`):** AI agents must **never** set `vetted_by_human: true` (or assign a human reviewer identifier). Only human designers may mark a document as vetted by a human. When an agent makes substantial edits, structural rewrites, or conceptual additions to any document, the agent **must flip `vetted_by_human` to `false`** and summarize the changes in `vetting_notes` for human re-review.
- **Living Syntheses (`synthesis/`):** **Update in place.** Never spawn `-v2.md` files or delete living databases, as rules, card registries, and modules link to them directly. When a newer AI model audits or expands a file, update `audited_by` or `origin`, and update `confidence`. Git permanently preserves prior revisions.
- **Raw Reports (`reports/`):** Immutable legacy archive of prior external Gemini Deep Research runs. Retained for historical provenance and bibliography links. Agents must never author new report folders in `reports/`; all new research updates living syntheses in `synthesis/` or literature notes in `theory/readings/`.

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

| Document                                                                                                                                   | Summary                                                                                                                                                          |
| :----------------------------------------------------------------------------------------------------------------------------------------- | :--------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [The Armor Tradeoff](synthesis/armor.md)                                                                                                   | A synthesis of research on historical armor, analyzing the fundamental tradeoff between protection and the physiological costs of exertion (metabolic energy,... |
| [Load Carriage, Rigging Biomechanics, and Transport Energetics](synthesis/load-carriage-and-pack-biomechanics.md)                          | A quantitative synthesis of human and quadrupedal load carriage energetics (LCDA model), pack frame and hip-belt pelvic force transfer, hand/shoulder awkward... |
| [Tactical Movement & Positioning](synthesis/tactical-movement.md)                                                                          | A synthesis of research on historical combat locomotion, providing a factual basis for designing mechanics related to tactical movement, positioning, disenga... |
| [Physical Harm and Trauma](synthesis/physical-harm-and-trauma.md)                                                                          | A synthesis of research reports on battlefield injuries and physical hardship, providing a factual basis for designing consequences related to physical harm.    |
| [Consequence Database Hub](synthesis/consequence-database.md)                                                                              | A central hub and calibration guide for the structured, rules-independent databases of physical, cognitive, environmental, and social stress states.             |
| [Combat Consequence Database](synthesis/consequences-combat.md)                                                                            | A structured, rules-independent database of physical injuries, tactical disruptions, and combat-related trauma.                                                  |
| [Exploration Consequence Database](synthesis/consequences-exploration.md)                                                                  | A structured, rules-independent database of environmental hazards, travel-related hardship, and wilderness trauma.                                               |
| [Social Consequence Database](synthesis/consequences-social.md)                                                                            | A structured, rules-independent database of social fallout, reputational damage, and psychological stress.                                                       |
| [Crafting and Labor Consequence Database](synthesis/consequences-crafting.md)                                                              | A structured, rules-independent database of workplace accidents, industrial hazards, downtime exhaustion, and material strain.                                   |
| [Arcane & Alchemical Consequence Database](synthesis/consequences-arcane.md)                                                               | A structured, rules-independent database of magical backdrafts, alchemical toxicity, elemental exposure, and runic failures.                                     |
| [Logistics & Equipment Consequence Database](synthesis/consequences-logistics.md)                                                          | A structured, rules-independent database of equipment wear, transport breakdowns, supply contamination, and pack animal injuries.                                |
| [Hardship and Exertion](synthesis/hardship-and-exertion.md)                                                                                | A synthesis of research on the functional impact of physical hardship, providing a factual basis for designing consequences related to athletics, survival, a... |
| [Catastrophic Trauma & Lethality](synthesis/catastrophic-trauma-and-lethality.md)                                                          | Translates quantitative research on physiological timelines of death following catastrophic trauma into an evidence-based framework for high-severity consequ... |
| [Dynamics of the Duel](synthesis/dynamics-of-duel.md)                                                                                      | Synthesizes the key findings from 'The Dynamics of the Duel' report into a concise summary of actionable design principles for combat pacing.                    |
| [Combat Spacing and Reach](synthesis/combat-spacing-and-reach.md)                                                                          | A synthesis of research on historical weapon lengths, armor, and fighting styles, providing a factual basis and reference table for modeling a combatant's ta... |
| [Combat Timelines and Tempos](synthesis/combat-timelines-and-tempos.md)                                                                    | A consolidated synthesis of research on the timescales of combat, providing reference tables for physiological phases, performance degradation, and the durat... |
| [Cold Water Immersion and Hypothermia Kinetics](synthesis/cold-water-immersion-and-hypothermia.md)                                         | A synthesis of cold-water immersion physiology and hypothermia kinetics, establishing the 1-10-1 principle and distinguishing acute cold shock and neuromuscu... |
| [Subterranean Gases and Blackdamp Toxicity](synthesis/subterranean-gases-and-blackdamp-toxicity.md)                                        | A synthesis of subterranean gas behavior, mine damps, flame extinction thresholds, and hypoxic syncope timelines grounded in Haldane (1895).                     |
| [Action Duration, the Perceptual Present, and Motor Control](synthesis/action-duration-and-perceptual-present.md)                          | An empirical cognitive neuroscience and motor control analysis of human action duration, the 2-3 second 'perceptual present', feed-forward vs.                   |
| [Movement Interception, Kinematics, and Close-Proximity Engagement](synthesis/movement-interception-and-kinematics.md)                     | A quantitative biomechanical and kinematic investigation into movement interception, reaction latencies, turning radiuses, weapon reach chords, historical co... |
| [Hydration, Fluid Deficit Kinetics, and Clinical Dehydration Grading](synthesis/hydration-and-fluid-deficit-kinetics.md)                   | A quantitative clinical and physiological synthesis of adult dehydration grading (% total body water deficit), fluid loss etiology, plasma and urinary osmola... |
| [Stress-Induced Analgesia and Acute Trauma Dissociation](synthesis/stress-induced-analgesia.md)                                            | A quantitative clinical and neurobiological synthesis of stress-induced analgesia (SIA), dual opioid and non-opioid (endocannabinoid/serotonergic) pathways, ... |
| [Crisis Agency and Tactical Sacrifice Trade-Offs](synthesis/crisis-agency-and-sacrifice-tradeoffs.md)                                      | A multidisciplinary empirical synthesis of human agency and tactical triage during crisis failure, establishing the five realistic axes of sacrifice (Positio... |
| [Action Failure Modes, Human Error Vectors, and Biomechanical Breakdown](synthesis/action-failure-modes-and-error-mechanisms.md)           | An empirical taxonomy and comprehensive classification of human action breakdown across physical, sensory, and cognitive systems, classifying every action ca... |
| [Load Strain, Terrain Perturbation, and Locomotor Bailout Mechanics](synthesis/load-strain-and-terrain-bailout-mechanics.md)               | A quantitative biomechanical and orthopedic synthesis of human locomotion under carried loads and uneven/loose rock terrain, establishing metabolic cost esca... |
| [Martial Defensive Yielding and Shield Triage](synthesis/martial-defensive-yielding-and-shield-triage.md)                                  | A quantitative biomechanical, experimental archaeology, and historical martial arts synthesis of defensive yielding, establishing the 4 canonical tables of p... |
| [Cognitive Overload, Task Shedding, and Error Breakdown Under Stress](synthesis/cognitive-overload-and-task-shedding-under-stress.md)      | A quantitative cognitive neuroscience and human factors synthesis establishing empirical boundaries for attentional narrowing, adaptive load-shedding concess... |
| [Postural Perturbation, Loss of Equilibrium & Dynamic Recovery Mechanics](synthesis/postural-perturbation-and-balance-recovery.md)         | A quantitative biomechanics, perturbation, and neuro-motor recovery synthesis establishing the 4 canonical tables of perturbation thresholds (Hof/Carty MoS, ... |
| [Craft Process Failure, Material Strain Triage & Workshop Trauma Mechanics](synthesis/craft-process-failure-and-material-strain-triage.md) | A quantitative craft process failure, material strain triage, and workshop trauma synthesis establishing the 4 canonical tables of threat thresholds (wheel a... |
| [Interpersonal Face-Work, Poise Breakdown & Trust Repair](synthesis/interpersonal-face-work-and-trust-repair.md)                           | A quantitative psychosocial, neuroendocrine, cognitive, and legal-historical synthesis establishing the 4 canonical tables of social-evaluative threat thresh... |
| [Acute Panic and Command Cohesion Breakdown](synthesis/acute-panic-and-command-cohesion-breakdown.md)                                      | A quantitative C2 communication, acute panic pathophysiology, acoustic trauma, and crew coordination breakdown synthesis establishing the 4 canonical tables ... |

### Empirical Reports (`reports/`)

| Report                                                                                                     | Summary                                                                                                                                                          |
| :--------------------------------------------------------------------------------------------------------- | :--------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [Pre-Modern Battlefield Injury](reports/pre-modern_battlefield_injury/report.md)                           | A detailed analysis of pre-modern battlefield trauma, its functional impacts, and progression. Used for designing injury, death, and healing mechanics.          |
| [Functional Decline Under Physical Hardship](reports/functional-decline-under-physical-hardship/report.md) | A scientific analysis of how real-world injuries and hardship affect the human body, providing a factual basis for the game's consequence and harm mechanics.    |
| [Catastrophic Trauma Timelines](reports/catastrophic-trauma-timelines/report.md)                           | A quantitative analysis of the physiological timelines of death following catastrophic trauma.                                                                   |
| [Combat Dynamics Analysis](reports/combat-dynamics-analysis/report.md)                                     | A detailed tactical and mechanical analysis of pre-modern combat.                                                                                                |
| [Combat Locomotion](reports/combat-locomotion/report.md)                                                   | A detailed biomechanical analysis of pre-modern combat locomotion.                                                                                               |
| [Metabolic Cost Of Armor](reports/metabolic-cost-of-armor/report.md)                                       | A deep-dive research report on the metabolic and biomechanical costs of wearing replica medieval armor, providing quantitative multipliers for plate and maille. |
| [Exertion Recovery Dynamics](reports/exertion-recovery-dynamics/report.md)                                 | A quantitative analysis of the physiological dynamics of exertion, stress, and multi-stage recovery.                                                             |
| [Positional Advantage](reports/positional-advantage/report.md)                                             | A biomechanical, perceptual, and cognitive analysis of positional advantage in pre-modern melee.                                                                 |
| [Armor Effectiveness](reports/armor_effectiveness/report.md)                                               | Research on armor effectiveness against different damage types.                                                                                                  |

### Game Design Theory (`theory/readings/`)

| Document                                                                                                                                                     | Summary                                                                                                                                                          |
| :----------------------------------------------------------------------------------------------------------------------------------------------------------- | :--------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [Literature Note: How OSR Teaches Us That Exploration Is Logistics](theory/readings/exploration-is-logistics.md)                                             | Analysis of OSR resource management and its application to CardPG's card economy and exploration pacing.                                                         |
| [Literature Note: Calibrating Your Expectations](theory/readings/calibrating-your-expectations.md)                                                           | Analysis of Justin Alexander's Casual Realism, mortal power thresholds, and their application to CardPG's grounded heroism.                                      |
| [Literature Note: Granular Tempos, Non-Interrupt Spatial Engagement, and Physical Card Action Tracking](theory/readings/temporal-spatial-card-mechanisms.md) | A comparative ludological analysis of tabletop RPGs, wargames, and card systems modeling short round durations (1-3s), non-interrupt spatial engagement, and ... |

_Last synced from `research/index.yaml` via `audit-index`._

<!-- END AUTO-TOC -->
