---
title: "Physiology & Survival Research Overview"
doc_type: "overview"
track: "verisimilitude"
origin: "Gemini 4 Hydrogen (Antigravity)"
epistemic_status:
  confidence: "medium"
  vetted_by_human: false
  vetting_notes: "Layer 1 domain overview routing to the 6 Track A syntheses in design/research/synthesis/physiology-and-survival/. Note: hardship-and-exertion.md is flagged NEEDS SOURCE CHECK (no .citations.yaml sidecar; candidate for source verification, retirement, or replacement), and cold-water-immersion-and-hypothermia.md tracks deferred peripheral cooling curves pending Giesbrecht (2000)."
purpose: "Layer 1 domain overview summarizing hemorrhagic shock triage, stress-induced analgesia, dehydration kinetics, cold-water immersion, subterranean gas toxicity, and flagging legacy hardship-and-exertion verification status in synthesis/physiology-and-survival/."
tags:
  - pillar:combat
  - pillar:exploration
  - core-concept:hardship
  - core-concept:harm
  - core-concept:injury
  - core-concept:attrition
  - core-concept:consequences
  - core-concept:verisimilitude
related_files:
  - "design/research/synthesis/physiology-and-survival/battlefield-trauma-triage-and-functional-persistence.md"
  - "design/research/synthesis/physiology-and-survival/stress-induced-analgesia.md"
  - "design/research/synthesis/physiology-and-survival/hydration-and-fluid-deficit-kinetics.md"
  - "design/research/synthesis/physiology-and-survival/cold-water-immersion-and-hypothermia.md"
  - "design/research/synthesis/physiology-and-survival/subterranean-gases-and-blackdamp-toxicity.md"
  - "design/research/synthesis/physiology-and-survival/hardship-and-exertion.md"
  - "design/research/consequences/consequences-exploration.md"
  - "design/research/consequences/consequences-combat.md"
---

# Physiology & Survival Research Overview

This Layer 1 overview summarizes verified empirical constraints for acute hemorrhagic shock and tactical triage, stress-induced analgesia, dehydration and rehydration kinetics, cold-water immersion and systemic hypothermia, subterranean gas hazards, and multi-day physiological attrition, routing readers into `design/research/synthesis/physiology-and-survival/`.

---

## Start Here: Synthesis Routing Table

| Topic Synthesis                                                                                                 | Primary Scope & Key Phenomena                                                                                                                                                                                                           | Headline Empirical Anchor                                                                                                                                                                                                                                                                                                                                                         | Citation Status                                                                                               |
| :-------------------------------------------------------------------------------------------------------------- | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :------------------------------------------------------------------------------------------------------------ |
| [Battlefield Trauma Triage and Functional Persistence](battlefield-trauma-triage-and-functional-persistence.md) | ATLS Class 1–4 hemorrhagic shock, lethal triad (acidosis, hypothermia <34 °C, coagulopathy), Care Under Fire priorities, permissive hypotension, and ligament/cervical structural failure vs. analgesia.                                | Adult blood volume is ~5,000 mL with decompensated Class 3 shock at 30%–40% loss (1,500–2,000 mL); Care Under Fire restricts aid to extremity tourniquets and airway positioning while ACL loss abolishes 85% anterior knee restraint and doubles hamstring reflex latency.[^phys-trauma-shock]                                                                                   | Sidecar Verified                                                                                              |
| [Stress-Induced Analgesia and Acute Trauma Dissociation](stress-induced-analgesia.md)                           | Opioid vs. non-opioid ($\text{CB}_1$ / $5\text{-HT}_{1\text{A}}$) SIA pathways, first-pulse pain blunting vs. invariant repetitive wind-up, post-stress decay (~50 min), rebound hyperalgesia, and "walking wounded" tissue damage.     | Acute stress lowers initial pain ratings ($b = -3.43, p < 0.001$) while leaving repetitive wind-up slope untouched ($b = 0.12, p = 0.50$), maintaining antinociception for ~40 min (decaying ~50 min) without protecting tissue structure.[^phys-sia-dissociation]                                                                                                                | Sidecar Verified                                                                                              |
| [Hydration, Fluid Deficit Kinetics, and Clinical Dehydration Grading](hydration-and-fluid-deficit-kinetics.md)  | Class I–IV dehydration (% BM deficit), isotonic vs. hypertonic vs. hypotonic loss, hourly sweat/dysentery flux, serum/urine biomarkers, SGLT-1 oral absorption ceiling, and cerebral edema / osmotic demyelination rate limits.         | Class I begins at 1%–2% BML (2% BML + $+2^\circ\text{C}$ hyperthermia cuts visuomotor tracking `-16.2 ± 3.9%` and doubles math errors); Class III (6%–9% BML) brings delirium/syncope, while oral gut absorption caps at 0.80–1.20 L/h and hypernatremia correction caps at $\le 10\text{ mEq/L}$ per 24 h.[^phys-hydration-limits]                                               | Sidecar Verified (7 vaulted sources)                                                                          |
| [Cold Water Immersion and Hypothermia Kinetics](cold-water-immersion-and-hypothermia.md)                        | 1-10-1 separation of acute cold shock (0–1 min), autonomic conflict arrhythmias, pre-hypothermic cognitive decline, systemic hypothermia staging (<35 °C / <32 °C / <28 °C), cold diuresis, and rewarming hazards.                      | Immersion in $<15^\circ\text{C}$ water with breath-holding triggers autonomic-conflict arrhythmias in 62%–82% of healthy subjects (81% within 10 s of release); shivering ceases at 30–32 °C, and 83.3% of trials show cognitive impairment before core drops below 35 °C (1-10-1 peripheral swim-failure timing remains deferred pending Giesbrecht 2000).[^phys-cold-immersion] | Sidecar Verified (3 vaulted sources; 1 deferred gap)                                                          |
| [Subterranean Gases and Blackdamp Toxicity](subterranean-gases-and-blackdamp-toxicity.md)                       | Buoyancy, flame extinction vs. human survival margins, and toxicity thresholds for blackdamp ($N_2/CO_2$), firedamp ($CH_4$), stinkdamp ($H_2S$), and after-damp ($CO$).                                                                | Tallow candles extinguish at 17.6% $O_2$ (~15% blackdamp) well before resting human collapse (~50% blackdamp), whereas CO (200–300× Hb affinity) remains lethal where lamps burn, $<1\text{–}2\%\ O_2$ causes syncope in 40–50 s, and $H_2S$ paralyzes olfaction at 100–150 ppm with 1–2 breath knockdown at 700–1000 ppm.[^phys-mine-gases]                                      | Sidecar Verified (3 vaulted sources)                                                                          |
| [Hardship and Exertion](hardship-and-exertion.md)                                                               | Joint sprain proprioception, loaded cognitive attrition and central-fatigue RPE amplification, overuse progression (blisters, stress fractures, trench foot), glycogen "bonk" vs. 2.5× BMR alimentary ceiling, and bacillary dysentery. | _[NEEDS SOURCE CHECK]_ Synthesizes 2–3 h glycogen exhaustion ("the bonk") vs. 24–48 h starvation ketosis, a multi-day ~2.5× BMR (~4,500 kcal/day) alimentary ceiling, and 14–22 h / 1–3 day trench foot onset (for verified hydration and stress-fracture numbers, prefer the sidecar-verified syntheses above and in `load-and-locomotion/`).[^phys-legacy-hardship]             | **NEEDS SOURCE CHECK** (no `.citations.yaml` sidecar; candidate for source check, retirement, or replacement) |

---

## Headline Domain Invariants & Benchmarks

| Domain Mechanism                                     | Quantitative Benchmark / Threshold                                                                                                                                                                                                                                                                          | Citation                    |
| :--------------------------------------------------- | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :-------------------------- |
| **Hemorrhage & Coagulopathy Cascade**                | Class 1 ($\le 15\%$, $\le 750\text{ mL}$), Class 2 (15%–30%), Class 3 (30%–40%, hypotension/altered mental status), Class 4 ($>40\%$); core temp $<34^\circ\text{C}$ compounds acidosis and coagulopathy, while pre-shock tourniquets and 1:1:1 plasma:platelet:RBC ratios reduce exsanguination mortality. | [^phys-atls-triage]         |
| **Post-Stress Crash & Rebound Hyperalgesia**         | Following 0–40 min endocannabinoid ($\text{CB}_1$) analgesic maintenance, sympathetic withdrawal within 15–30 min triggers peripheral vasodilation and tremors while $\text{CB}_1$ exhaustion or blockade precipitates rebound hyperalgesia at 30–50 min.                                                   | [^phys-sia-rebound]         |
| **Fluid Flux vs. Rehydration Bottlenecks**           | Heavy marches shed 0.50–1.50 L/h (up to 2.50 L/h in >38 °C heat) and secretory dysentery loses 0.30–1.00 L/h; IV isotonic crystalloids leave only 200–250 mL per liter intravascularly after 60–90 min, while rapid chronic sodium correction risks cerebral edema or osmotic demyelination.                | [^phys-fluid-flux-iv]       |
| **Hypothermia Staging & Rewarming Collapse**         | Clinical hypothermia begins $<35^\circ\text{C}$ (delirium/ataxia in mild 32–35 °C, atrial fibrillation/shivering loss in moderate 28–32 °C, unresponsiveness/VF $<28^\circ\text{C}$); post-immersion afterdrop degrades executive inhibition even after immersion ends.                                     | [^phys-hypothermia-staging] |
| **Flame Indicators vs. Silent Subterranean Killers** | In non-fiery workings, dense blackdamp (SG ~1.037) pools along floors while buoyant firedamp (SG 0.5545; explosive 5%–15% with $\ge 12.1\%\ O_2$) collects at roofs; $CO$ requires ~6 h for severe clearance recovery and can trigger post-rescue cool-air syncope.                                         | [^phys-gas-stratification]  |

---

## Cross-Domain & Consequence Links

- **Consequence Registries:** [Exploration Consequence Database](../../consequences/consequences-exploration.md), [Combat Consequence Database](../../consequences/consequences-combat.md)
- **Cross-Domain Syntheses:** [Dynamics of the Duel](../combat/dynamics-of-duel.md) (post-combat autonomic rebound); [Cognitive Overload, Task Shedding, and Error Breakdown Under Stress](../cognition-and-social/cognitive-overload-and-task-shedding-under-stress.md) (cold executive impairment and 25%/24 h sleep-loss decline); [Load Strain, Terrain Perturbation, and Locomotor Bailout Mechanics](../load-and-locomotion/load-strain-and-terrain-bailout-mechanics.md) (ankle sprains and stress fractures).
