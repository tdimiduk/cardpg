---
title: "Arcane & Alchemical Consequence Database"
doc_type: "synthesis"
track: "verisimilitude"
origin: "Gemini 2.5 Pro"
epistemic_status:
  confidence: "high"
  audited_by: "Gemini 4 Hydrogen (Antigravity)"
  vetted_by_human: false
  vetting_notes: "NEEDS SOURCE CHECK (no .citations.yaml sidecar): Consequence rows lack structured [^id] inline citations and a paired .citations.yaml sidecar for machine-verified quote checking. Stripped ungrounded legacy-report rows; Pyric Backdraft re-anchored to craft-process-failure-and-material-strain-triage (Walker & Zito 2023); remaining 5 entries grounded in vaulted thermodynamics, neurotoxicology, acoustic trauma, heterotopic ossification, and vestibular spatial disorientation."
related_files:
  - "design/research/consequences/consequence-database.md"
  - "design/research/consequences/consequences-combat.md"
  - "design/research/synthesis/craft-and-material/craft-process-failure-and-material-strain-triage.md"
  - "design/research/verisimilitude-sources.yaml"
---

# Arcane & Alchemical Consequence Database

This file serves as a structured, rules-independent database of magical backdrafts, alchemical toxicity, elemental exposure, and runic failures for **caRdPG**, grounded in thermodynamic principles, chemical toxicity, and cognitive psychology.

Refer to the central [Consequence Database Hub](file:///home/tdimiduk/cardpg/cardpg/design/research/consequences/consequence-database.md) for general guidelines.

---

## Domain-Specific Calibration Brackets

### Onset Impact (1-100) - Arcane and Alchemical:

- **1–10 (Minor)**: Minor magical residue, static charge, slight discoloration, or minor chemical smell. Annoying but does not impair casting or physical action (e.g., Singed Sleeves, Static Spark).
- **11–30 (Moderate)**: Light elemental burns, temporary sensory shifts (seeing colors, ringing ears from thunderclap), or moderate alchemical nausea. Slightly slows spellcasting or dexterity (e.g., Alchemical Nausea, Frost Nip, Mana Static).
- **31–60 (Severe)**: Severe magical backdraft. Severe elemental burns, temporary blindness/deafness, spellcasting block, or localized tissue crystallization (e.g., Pyric Backdraft, Runic Backlash, Cryogenic Frost Nip).
- **61–90 (Critical)**: Life-threatening magical anomaly or severe poisoning. Systemic mana burnout, organ crystallization, cognitive instability, or severe alchemical acid damage (e.g., Mana Burnout, Alchemical Acid Blast, Planar Distortion Shock).
- **91–100 (Fatal)**: Instant obliteration or permanent total mind-shatter (e.g., Arcane Disintegration, Permanent Mind Void).

### Recovery Difficulty (1-100) - Arcane and Alchemical:

- **1–10 (Trivial)**: Resolves naturally in minutes/hours with basic grounding, deep breaths, or washing skin.
- **11–30 (Minor)**: Resolves in hours to 1 week with basic herbal teas, standard ointments, or rest.
- **31–60 (Moderate)**: Resolves in weeks; requires specialized alchemical neutralizers, magic-nullifying environments, or clinical care.
- **61–90 (Major)**: Resolves in months; requires rare magical/alchemical antidotes, deep planar therapy, or specialized surgical intervention.
- **91–100 (Permanent)**: Permanent magic loss, irreversible tissue corruption, or complete loss of mind.

---

## Arcane, Alchemical, and Elemental Consequences

| Consequence Name               | Tags                    | Likely Causes / Triggers                                                                     | Physiological / Factual Basis (Verisimilitude)                                                                                                                                                                                       | Sensory / Narrative Description                                                                                                          | Onset Impact (1-100) | Terminal Impact (1-100) | Realistic Healing / Clearing Process                                                                                                                                             | Recovery Difficulty (1-100) | Citations                                                                                                                                                     |
| :----------------------------- | :---------------------- | :------------------------------------------------------------------------------------------- | :----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :--------------------------------------------------------------------------------------------------------------------------------------- | :------------------: | :---------------------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :-------------------------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Singed Sleeves**             | Arcane, Fire            | Casting minor fire spells, static spark from spellcasting focus, handling unstable ash.      | Low-energy electrical arc discharges produce rapid thermal radiant pulses (temperatures exceeding 5000°C at spark core). Natural wool carbonizes without melting, while linen scorches at >250°C. Superficial contact burns.         | A pungent smell of singed wool, tiny charred edges smoldering along your cuffs, and faint stinging warmth across the wrists.             |          8           |            -            | Extinguishing embers, brushing off soot, minor skin cooling/first-aid ointment, and mending or swapping cloth (1–3 days).                                                        |              5              | [CDC / NIOSH (2009)](file:///home/tdimiduk/cardpg/cardpg/design/research/sources/verisimilitude/cdc-niosh-2009-electrical-safety/source.pdf)                  |
| **Alchemical Nausea**          | Alchemical, Internal    | Inhaling fumes from brewing potions, swallowing unstable reagents or untested elixirs.       | Ingestion or inhalation of toxic chemical irritants activates vagal afferents and the area postrema (chemoreceptor trigger zone in the floor of fourth ventricle). Triggers gastric dysrhythmia, retrograde peristalsis, and emesis. | A sudden metallic, sour rush of saliva, violent diaphoresis, gastric cramping, and uncontrollable retching.                              |          25          |           45            | Copious hydration, gastric clearance, rest, and electrolyte replacement; resolves in 12–24 hours once toxins undergo hepatic/renal clearance.                                    |             18              | [Horn et al. (2014)](file:///home/tdimiduk/cardpg/cardpg/design/research/sources/verisimilitude/horn-2014-neurobiology-nausea-vomiting/source.md)             |
| **Mana Static (Ringing Mind)** | Arcane, Cognitive       | Absorbing stray magical energy, casting in highly saturated ley-line areas.                  | Acute neuro-sensory overstimulation exhausts GABAergic thalamic inhibitory gating mechanisms and cochlear auditory processing. Produces persistent phantom auditory ringing (tinnitus), photophobia, and executive distractibility.  | A high-pitched, metallic whine resonating inside the cranium, pulsing with each heartbeat; peripheral vision vibrates with faint static. |          28          |           40            | Sensory deprivation, absolute cognitive rest in an insulated or magic-null environment, and restful sleep (24–48 hours).                                                         |             22              | [StatPearls (2023)](file:///home/tdimiduk/cardpg/cardpg/design/research/sources/verisimilitude/statpearls-2023-tinnitus-auditory-processing/source.md)        |
| **Pyric Backdraft**            | Arcane, Fire, Hands     | Failed fire spellcasting, combustion feedback from spell focus, early reagent detonation.    | Superficial partial-thickness thermal burn involving papillary dermis with intact skin appendages; tri-zonal injury (coagulation, salvageable stasis, hyperemia).                                                                    | A sudden whoosh of reverse flame engulfing your hands, leaving painful, blistering red skin.                                             |          36          |           50            | Immediate 3–5 min cool water (no ice), clean dry barrier dressing protecting the zone of stasis; re-epithelialization in 10–15 days (deep partial-thickness requires 3–5 weeks). |             45              | [craft-process-failure](file:///home/tdimiduk/cardpg/cardpg/design/research/synthesis/craft-and-material/craft-process-failure-and-material-strain-triage.md) |
| **Runic Backlash**             | Arcane, Physical, Hands | Overcharging a focus rune, inscribing unstable wards, handling active runestones off-center. | Empirical analog for petrification: rapid pathobiological heterotopic ossification, forming lamellar bone within extra-skeletal muscular and periarticular soft tissues following neuro-electrical trauma. Joint ankylosis.          | A sharp crystalline snapping beneath the flesh; tendons and skin in the fingers lock into unyielding, cold, calcified rigidity.          |          50          |           70            | Aggressive mobilization therapy, alchemical enzymatic dissolving agents, or surgical debridement of ectopic mineralized deposits (3–6 weeks).                                    |             55              | [Meyers et al. (2019)](file:///home/tdimiduk/cardpg/cardpg/design/research/sources/verisimilitude/meyers-2019-heterotopic-ossification-review/source.md)      |
| **Planar Distortion Shock**    | Arcane, Cognitive       | Step-failed teleportation, planar boundary crossing without wards, spatial displacement.     | Acute vestibular disruption and Coriolis cross-coupling: angular velocity conflict between semicircular canal endolymph and otolith gravity sensing. Triggers severe rotary vertigo, spatial agnosia, and spontaneous nystagmus.     | The ground feels like it is tilting at 90 degrees; horizon violently spinning, limbs failing to locate the floor, and profound nausea.   |          68          |           85            | Lying supine on immovable solid ground, eyes closed in complete darkness; vestibular adaptation and re-anchoring to gravitational vertical (12–24h).                             |             35              | [FAA (2020)](file:///home/tdimiduk/cardpg/cardpg/design/research/sources/verisimilitude/faa-2020-spatial-disorientation-vestibular-illusions/source.pdf)      |
