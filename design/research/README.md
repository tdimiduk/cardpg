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

The evidence-based foundation for our "Casual Realism" guiding principle. Governed by [.agent/standards/empirical_research_standards.md](../../.agent/standards/empirical_research_standards.md) and investigated by specialized subagents (`source_harvester`, `empirical_synthesizer`).

Research in `design/research/` separates raw empirical findings from cross-cutting design syntheses in a **3-layer architecture** (`sources/` $\to$ `extractions/` $\to$ `synthesis/`), so neither layer fights the epistemological rules of the other:

- **[verisimilitude-sources.yaml](verisimilitude-sources.yaml)** & **[sources/](sources/)**: Master bibliography and local vault of vetted historical treatises, archaeological data, and scientific/medical publications (`extracted.md` / `extracted.txt`).
- **[extractions/](extractions/)**: Flat directory of narrow, single-phenomenon empirical reference files (`doc_type: "extraction"`) paired 1:1 with machine-audited `.citations.yaml` sidecars. Strictly domain-pure (zero game concepts or rules). **Answers:** _"What is empirically true in physical/historical reality?"_
- **[synthesis/](synthesis/)**: Flat directory of cross-cutting, game-concept-organized analytical syntheses (`doc_type: "synthesis"`) paired with `.citations.yaml` sidecars referencing `extractions/` and Track B readings (`[^id]` tags for empirical claims; original design-mapping prose remains un-footnoted). Bridges `extractions/` and Track B readings to Casual Realism design goals. **Answers:** _"How does empirical reality map to Casual Realism design goals and tabletop game concepts?"_ **Portability Test:** A synthesis document should be something a designer could pick up with minimal friction if writing a _different_ game in the same genre with completely different rules—mapping from reality to Casual Realism goals without getting anchored or bogged down in CardPG's current rules.
- **[consequences/](consequences/)**: Rules-independent trauma, failure, and hardship consequence databases (`consequence-database.md` hub and `consequences-*.md` domain registries) calibrated against empirical extractions.

#### The Boundary Check

| Layer                       | Question Answered                                                                             | Epistemological Scope                                                                                                                   |
| :-------------------------- | :-------------------------------------------------------------------------------------------- | :-------------------------------------------------------------------------------------------------------------------------------------- |
| **`research/extractions/`** | _"What is empirically true in physical/historical reality?"_                                  | Narrow, single-phenomenon facts backed 1:1 by verbatim quotes from `sources/`. Zero game rules or tabletop concepts.                    |
| **`research/synthesis/`**   | _"How does empirical reality map to Casual Realism design goals and tabletop game concepts?"_ | Cross-cutting, genre-portable design syntheses linking `extractions/` and Track B readings without anchoring to CardPG's current rules. |
| **`iteration/` & `rules/`** | _"How do we implement this in CardPG's specific card economy, schemas, and rules right now?"_ | Concrete CardPG mechanics, card schemas, Mini-DSL, and rules modules.                                                                   |

### Track B: Ludology & Game Design Theory (Systems & Secondary Sources)

The structural analysis of how tabletop mechanics generate player dynamics, tension, and agency.

- **[ludology-sources.yaml](ludology-sources.yaml)**: Curated catalog of secondary game design theory, analytical essays, system post-mortems, and ludological frameworks.
- **[theory/readings/](theory/readings/)**: Analytical literature notes on substantive game design essays, post-mortems, and critical analyses (e.g., `exploration-is-logistics.md`, `calibrating-your-expectations.md`). Analyzes how external systems work and how caRdPG adapts their insights to its card economy.
- **[inspiration-sources.yaml](inspiration-sources.yaml)**: Curated library of creative media touchstones (books, games, films) establishing a common aesthetic and thematic vocabulary.

---

## Epistemic Provenance & Frontmatter Standard

All internal syntheses and literature notes must include standardized YAML frontmatter tracking their origin, AI generation tool, and human vetting status (source manifests for `extractions/` and `synthesis/` live in paired `<topic>.citations.yaml` sidecars rather than `vault_sources:` or cited `related_files:` lists):

```yaml
---
title: "Option-Generation Bandwidth, Bailout Selection, and Protective Concessions Across Time Horizons"
doc_type: "synthesis" # extraction | synthesis | literature-note | card-database | meta
track: "verisimilitude" # verisimilitude | ludology
origin: "Gemini 4 Argon (Antigravity)" # Tool or human that laid the foundation
epistemic_status:
  confidence: "high" # speculative | medium-low | medium | high
  audited_by: "Gemini 4 Argon (Antigravity)" # Optional: Set when a newer model reviews/corrects the document
  vetted_by_human: false # false | "Tom Dimiduk (YYYY-MM)"
  vetting_notes: "Unvetted AI draft."
---
```

### Document Revision Rules:

- **Human Vetting Invariant (`vetted_by_human`):** AI agents must **never** set `vetted_by_human: true` (or assign a human reviewer identifier). Only human designers may mark a document as vetted by a human. When an agent makes substantial edits, structural rewrites, or conceptual additions to any document, the agent **must flip `vetted_by_human` to `false`** and summarize the changes in `vetting_notes` for human re-review.
- **Living Extractions (`extractions/`) & Syntheses (`synthesis/`):** **Update in place.** Never spawn `-v2.md` files or delete living databases, as rules, syntheses, and modules link to them directly. When a newer AI model audits or expands a file, update `audited_by` or `origin`, and update `confidence`. Git permanently preserves prior revisions.

---

## Contribution & Research Guidelines

- **Style:** Objective, analytical, and concise. Prioritize structured tables, timelines, and clear metrics over conversational exposition.
- **Quantification Standard:** When researching physical exertion, prioritize quantifiable metrics of energy expenditure. **Metabolic Equivalent of Task (METs)** is our system-agnostic standard for comparing action costs.
- **External Archival Mandate:** Whenever an agent or researcher fetches an external paper, report, or essay, archive a clean local copy into `design/research/sources/` (`verisimilitude/`, `ludology/`, or `ephemera/`), commit it to the nested repository, and link it in the appropriate catalog via `local_archive`.
- **Literature Sourcing & Human Escalation Protocol:** Follow the verified 5-tier open-access hierarchy (Internet Archive, Extension Bulletins, CDC Stacks/Federal guides, StatPearls, PMC) detailed in [.agent/standards/empirical_research_standards.md](../../.agent/standards/empirical_research_standards.md#4-literature-sourcing-ingestion-hierarchy--human-escalation) and [sources/README.md](sources/README.md). If a critical source is trapped behind an interactive gate/CAPTCHA, agents are explicitly empowered to request human web UI retrieval. If behind a paywall with no open-access equivalent, request human institutional library retrieval as a last resort.
- **Constraint:** **Do not propose specific CardPG game mechanics here.** This directory establishes empirical facts (`extractions/`) and genre-portable Casual Realism design syntheses and theoretical frameworks (`synthesis/`, `theory/readings/`). CardPG-specific mechanic design and rule brainstorming belong in `design/iteration/` and `design/rules/`.

<!-- BEGIN AUTO-TOC -->

## Research Catalog

### Bibliographies & Bedrock

| Document                                              | Summary                                                                                |
| :---------------------------------------------------- | :------------------------------------------------------------------------------------- |
| [Verisimilitude Sources](verisimilitude-sources.yaml) | A list of historical and scientific sources used to ground the game in casual realism. |
| [Inspiration Sources](inspiration-sources.yaml)       | A curated library of media (books, games, films) and their key design lessons.         |
| [Ludology Sources](ludology-sources.yaml)             | Catalog of secondary game design theory, essays, and ludological frameworks.           |

### Living Research Syntheses (`synthesis/`)

| Document                                                                                                                                                | Summary                                                                                                                                                          |
| :------------------------------------------------------------------------------------------------------------------------------------------------------ | :--------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [Option-Generation Bandwidth, Bailout Selection, and Protective Concessions Across Time Horizons](synthesis/option-generation-and-bailout-bandwidth.md) | Cross-cutting synthesis bridging empirical extractions on option-generation bandwidth, sensorimotor timing, martial yielding, postural recovery, load carriag... |
| [Crisis Progression Archetypes, Compounding Cascades, and Observable Warning Windows](synthesis/crisis-progression-and-warning-signs.md)                | Cross-cutting synthesis integrating 22 empirical extractions into three progression archetypes (eroding, threshold cliffs, first-contact), six cross-domain c... |
| [Armor Protection and Combat Dynamics](synthesis/armor-protection-and-combat-dynamics.md)                                                               | Cross-cutting synthesis integrating vaulted empirical extractions on worn armor (textile/hide, mail, lamellar/brigandine, plate), active shields, impact ball... |
| [Armored Ergonomics, Fatigue, and Sensory Strain](synthesis/armored-ergonomics-fatigue-and-sensory-strain.md)                                           | Cross-cutting synthesis integrating vaulted empirical extractions on armored load carriage, distal limb inertia, joint ROM restriction, armored combat strike... |
| [Armor Protection Reference Matrices](synthesis/armor-protection-reference-matrices.md)                                                                 | Companion reference matrices and 0-10 ordinal tier rubric backing armor-protection-and-combat-dynamics.md, detailing passive armor classes, attack modality m... |

### Empirical Extractions (`extractions/`)

| Document                                                                                                                                                                        | Summary                                                                                                                                                          |
| :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | :--------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [Load Carriage, Rigging Biomechanics, and Transport Energetics](extractions/load-carriage-and-pack-biomechanics.md)                                                             | Quantitative extraction of human and quadrupedal load carriage energetics, pack-frame pelvic force transfer, carry awkwardness, and equid carrying thresholds.   |
| [Hardship and Exertion](extractions/hardship-and-exertion.md)                                                                                                                   | Empirical extraction of the functional impact of physical hardship, mapping real-world physiological stressors to severity levels for athletics, survival, an... |
| [Dynamics of the Duel](extractions/dynamics-of-duel.md)                                                                                                                         | Empirical extraction of duel bioenergetics, work-to-rest ratios, and action phase durations from combat sports and HEMA time-motion data.                        |
| [Combat Spacing and Reach](extractions/combat-spacing-and-reach.md)                                                                                                             | Empirical extraction of historical weapon lengths, armor, and lunge/reach kinematics establishing physical threat distances.                                     |
| [Combat Timelines and Tempos](extractions/combat-timelines-and-tempos.md)                                                                                                       | Empirical extraction of combat timescales covering physiological phases, performance degradation, and discrete tactical action durations.                        |
| [Cold Water Immersion and Hypothermia Kinetics](extractions/cold-water-immersion-and-hypothermia.md)                                                                            | Empirical extraction of cold-water immersion physiology and hypothermia kinetics, distinguishing acute cold shock and incapacitation from slow core cooling.     |
| [Subterranean Gases and Blackdamp Toxicity](extractions/subterranean-gases-and-blackdamp-toxicity.md)                                                                           | Empirical extraction of subterranean gas behavior, mine damps, flame extinction thresholds, and hypoxic syncope timelines grounded in Haldane (1895).            |
| [Action Duration, the Perceptual Present, and Motor Control](extractions/action-duration-and-perceptual-present.md)                                                             | Cognitive neuroscience and motor-control extraction of human action duration, the 2-3s perceptual present, and simultaneous action limits under stress.          |
| [Movement Interception, Kinematics, and Close-Proximity Engagement](extractions/movement-interception-and-kinematics.md)                                                        | Biomechanical extraction of close-proximity (1-4 m) movement interception, reaction latencies, turning radii, weapon reach chords, and counter-rush kinematics.  |
| [Hydration, Fluid Deficit Kinetics, and Clinical Dehydration Grading](extractions/hydration-and-fluid-deficit-kinetics.md)                                                      | Clinical extraction of adult dehydration grading (% total body water deficit), osmolar thresholds, systemic degradation, and oral vs. IV rehydration kinetics.   |
| [Stress-Induced Analgesia and Acute Trauma Dissociation](extractions/stress-induced-analgesia.md)                                                                               | Neurobiological extraction of stress-induced analgesia, opioid and endocannabinoid pathways, threshold blunting vs. wind-up invariance, and decay kinetics.      |
| [Load Strain, Terrain Perturbation, and Locomotor Bailout Mechanics](extractions/load-strain-and-terrain-bailout-mechanics.md)                                                  | Biomechanical extraction of loaded locomotion on uneven terrain, covering metabolic cost surges, compensatory adjustments, and acute injury thresholds.          |
| [Martial Defensive Yielding and Shield Triage](extractions/martial-defensive-yielding-and-shield-triage.md)                                                                     | Biomechanical and historical martial arts extraction of defensive yielding, mitigation mechanics (ward, deflection, footwork), cleavage limits, and recovery.    |
| [Cognitive Overload, Task Shedding, and Error Breakdown Under Stress](extractions/cognitive-overload-and-task-shedding-under-stress.md)                                         | Cognitive human-factors extraction of attentional narrowing, adaptive task-shedding, error breakdown modes, vigilance decrement, and sleep debt loss.            |
| [Postural Perturbation, Loss of Equilibrium & Dynamic Recovery Mechanics](extractions/postural-perturbation-and-balance-recovery.md)                                            | Biomechanical extraction of postural perturbation thresholds, compensatory stepping and clinching responses, fall failure kinematics, and recovery curves.       |
| [Battlefield Trauma Triage and Functional Persistence](extractions/battlefield-trauma-triage-and-functional-persistence.md)                                                     | Clinical trauma triage and shock kinetics extraction covering blood-loss thresholds, lethal triad failure, TCCC interventions, and post-stress impairment cas... |
| [Craft Process Failure, Material Strain Triage & Workshop Trauma Mechanics](extractions/craft-process-failure-and-material-strain-triage.md)                                    | Quantitative extraction of craft material failure, workshop trauma thresholds (burns, fumes, strain), field repair kinetics, and healing timelines.              |
| [Interpersonal Face-Work, Poise Breakdown & Trust Repair](extractions/interpersonal-face-work-and-trust-repair.md)                                                              | Psychosocial, neuroendocrine, and legal-historical extraction of face-work threats, corrective rituals, deception cognitive costs, and trust recovery kinetics.  |
| [Acute Panic and Command Cohesion Breakdown](extractions/acute-panic-and-command-cohesion-breakdown.md)                                                                         | Quantitative extraction of C2 communication overload, acute panic, acoustic trauma thresholds, task-shedding, and recovery kinetics.                             |
| [Option-Generation Bandwidth, Take-the-First Heuristics, and Perceptual-Cognitive Decision Making](extractions/option-generation-and-decision-bandwidth.md)                     | Vault-bound empirical extraction of real-time option-generation volume, serial option quality decay, Take-the-First heuristics, temporal occlusion windows, s... |
| [Wilderness Incident Cascades, Mountain Rescue Mortality Time-Courses, and Field Casualty Evacuation Burden](extractions/wilderness-incident-cascades-and-evacuation-burden.md) | Vault-bound empirical extraction of mountain rescue fatality rates, trauma-to-hypothermia cascades, twilight/solo/hazardous-terrain co-occurrence, prehospita... |
| [Climbing Forearm Flexor Fatigue and Harness Suspension Intolerance](extractions/climbing-fatigue-fall-impact-and-belay-failure.md)                                             | Vault-bound empirical extraction of climbing forearm flexor ischemic fatigue and endurance decay alongside harness suspension intolerance, vagal syncope late... |
| [Enclosed-Compartment Fire Smoke Obscuration, Gas Toxicity, and Airway Thermal Trauma](extractions/enclosed-fire-smoke-and-thermal-inhalation.md)                               | Vault-bound empirical extraction of enclosed-compartment smoke obscuration, convected-heat and asphyxiant-gas (CO, HCN) FED untenability timelines, and upper... |
| [Crisis Negotiation, Standoff Escalation, and Interpersonal Confrontation Sequencing](extractions/crisis-negotiation-and-standoff-escalation.md)                                | Vault-bound empirical extraction of crisis negotiation expressive vs.                                                                                            |
| [Small-Group Cohesion Breakdown, Peer Contagion, and Acute Threat Flight Behavior](extractions/small-group-cohesion-and-panic-rout.md)                                          | Vault-bound empirical extraction of small-unit mortality attrition, social fragmentation, peer desertion contagion, leadership legitimacy, and controlled eme... |
| [Dangerous Wildlife Encounters and Acute Envenomation](extractions/dangerous-wildlife-encounters-and-envenomation.md)                                                           | Vault-bound empirical extraction of global brown bear attack triggers, group-size deterrence, and South Asian viperid/elapid snakebite envenomation timelines... |
| [Exertional Heat Illness Progression, Thermal Strain Multipliers, Cooling Kinetics, and End-Organ Damage](extractions/exertional-heat-illness-progression.md)                   | Vault-bound empirical extraction of exertional heat strain (CHS vs.                                                                                              |
| [Real-World Violent Encounter Cues and Rapid Incapacitation Kinetics](extractions/violent-assault-cues-and-rapid-incapacitation.md)                                             | Vault-bound empirical extraction of martial visual anticipation latencies, arterial exsanguination and carotid strangulation timelines, thoracic/cranial trau... |
| [Plate Armor Metallurgy and Hardness](extractions/plate-armor-metallurgy-and-hardness.md)                                                                                       | Vault-bound extraction of Churburg Milanese steel (1365-1470, 300-400 VPH) and 75-99 J warbow/cannon defeat on flat wrought iron (1.15-3.25 mm, 172-206 Hv).     |
| [Armored Ergonomics and Joint Range-of-Motion](extractions/armored-ergonomics-and-joint-rom.md)                                                                                 | Vault-bound empirical extraction of 39.8 kg mid-15th-century steel harness ROM restrictions, Fight Book technique distributions, distal lower-limb rotational... |
| [Mail Weave Mechanics](extractions/mail-weave-mechanics.md)                                                                                                                     | Vault-bound empirical extraction of quasi-static (0.05 mm/s) uniaxial tensile strength and 2-ring FEA across butted, riveted, and forge-welded mild-steel mai... |
| [Melee Weapon Impact Kinematics](extractions/melee-weapon-impact-kinematics.md)                                                                                                 | Tier 4 analytical extraction of rigid-body melee weapon mechanics covering Center of Percussion, conjugate pivots, moment of inertia, effective blade mass, i... |
| [Behind-Armor Blunt Trauma (BABT) Baseline & Negative Control](extractions/behind-armor-blunt-trauma.md)                                                                        | Vault-bound extraction of soft-Kevlar 44-mm clay BFS negative-control limits, SurHUByx/PMHS rib and lung BABT, and padded/rigid helmet impact attenuation.       |
| [Textile, Rawhide, and Leather Armor Resistance](extractions/textile-and-leather-armor-resistance.md)                                                                           | Vault-bound extraction of rawhide, cuir bouilli, veg-tan/soling leather, and mail-backed or standalone edge-sewn linen against 37-40 J and 76-82 lb arrows.      |
| [Lamellar, Coat-of-Plates, and Brigandine Mechanics](extractions/lamellar-and-brigandine-mechanics.md)                                                                          | Vault-bound empirical extraction of late 14th-early 15th-century Vilnius lamellar plate geometry, 50% overlap, lacing, and leather reinforcement alongside 13... |
| [Shield Ballistics, Structural Defeat, and Upper-Limb Endurance](extractions/shield-ballistics-and-structural-defeat.md)                                                        | Vault-bound extraction of shield carpentry, hide chemistry, 72 lb arrow cleavage, era-bounded Bronze Age trials, and unilateral shoulder posture/EMG fatigue.    |
| [Projectile and Melee Impact Ballistics](extractions/projectile-and-melee-impact-ballistics.md)                                                                                 | Vault-bound extraction of spear throwing/thrusting, 1H stab forces, armored hand/kick kinematics, crossbows, torsion artillery, and warbow terminal ballistics.  |
| [Helmet Sensory Restriction, Acoustic Attenuation, and Encapsulated Armor Thermal Ergonomics](extractions/helmet-sensory-and-thermal-ergonomics.md)                             | Vault-bound extraction of helmet visual restriction, respirator/chest breathing limits, ear-covered localization loss, and encapsulated armor heat strain.       |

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
