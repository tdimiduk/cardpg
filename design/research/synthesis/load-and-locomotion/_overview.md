---
title: "Load & Locomotion Research Overview"
doc_type: "overview"
track: "verisimilitude"
origin: "Gemini 4 Hydrogen (Antigravity)"
epistemic_status:
  confidence: "medium"
  vetted_by_human: false
  vetting_notes: "Layer 1 domain overview routing to the 3 Track A syntheses in design/research/synthesis/load-and-locomotion/. Note: load-carriage-and-pack-biomechanics.md is flagged NEEDS SOURCE CHECK (no .citations.yaml sidecar; candidate for source verification, retirement, or replacement)."
purpose: "Layer 1 domain overview summarizing load carriage energetics, uneven-terrain mechanics, postural stability recovery, and flagging legacy load-carriage verification status in synthesis/load-and-locomotion/."
tags:
  - pillar:exploration
  - pillar:combat
  - core-concept:encumbrance
  - core-concept:movement
  - core-concept:fatigue
  - core-concept:consequences
  - core-concept:verisimilitude
related_files:
  - "design/research/synthesis/load-and-locomotion/load-strain-and-terrain-bailout-mechanics.md"
  - "design/research/synthesis/load-and-locomotion/postural-perturbation-and-balance-recovery.md"
  - "design/research/synthesis/load-and-locomotion/load-carriage-and-pack-biomechanics.md"
  - "design/research/consequences/consequences-logistics.md"
  - "design/research/consequences/consequences-exploration.md"
---

# Load & Locomotion Research Overview

This Layer 1 overview summarizes verified empirical constraints for human load scaling, uneven-terrain locomotion, asymmetric carriage spinal strain, compensatory stepping and balance recovery, and pack-animal transport, routing readers into `design/research/synthesis/load-and-locomotion/`.

---

## Start Here: Synthesis Routing Table

| Topic Synthesis                                                                                                          | Primary Scope & Key Phenomena                                                                                                                                                                                             | Headline Empirical Anchor                                                                                                                                                                                                                                                                                                                               | Citation Status                                                                                               |
| :----------------------------------------------------------------------------------------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | :------------------------------------------------------------------------------------------------------------ |
| [Load Strain, Terrain Perturbation, and Locomotor Bailout Mechanics](load-strain-and-terrain-bailout-mechanics.md)       | Uneven-terrain metabolic surge, loose-rock lateral stability, nonlinear backpack scaling, hip-belt pelvic transfer, asymmetric lumbar disc stress, ankle sprain proprioceptive loss, and tibial/femoral stress fractures. | Walking on 2.5 cm uneven terrain elevates net metabolic rate by +28% (2% incline equivalent); backpack load scales nonlinearly as $(1 + 1.96 \cdot L_{\text{Bp}}^{1.36})$ with an abrupt gait transition above 75% body mass.[^loco-terrain-load]                                                                                                       | Sidecar Verified (8 vaulted sources)                                                                          |
| [Postural Perturbation, Loss of Equilibrium & Dynamic Recovery Mechanics](postural-perturbation-and-balance-recovery.md) | Margin of stability ($\text{MoS}$), 50 ms spinal reflex horizon, compensatory stepping latencies, tactical clinching under fatigue, fall failure kinematics, and acute-to-28-day post-concussive dual-task sway.          | Once extrapolated CoM breaches support ($\text{MoS}_{\text{onset}} = -0.04$ to $-0.05$ FL), single-step recoveries complete touchdown in 450–520 ms and achieve 3.7× higher MoS than multi-step stumble failures.[^loco-mos-step]                                                                                                                       | Sidecar Verified (8 vaulted sources)                                                                          |
| [Load Carriage, Rigging Biomechanics, and Transport Energetics](load-carriage-and-pack-biomechanics.md)                  | LCDA vs. Pandolf models, lean body mass anchoring, distal extremity mass penalties, Roman _sarcina_/_furca_ rigs, equid vs. donkey carrying ratios, and rucksack/lumbar neuropathies.                                     | _[NEEDS SOURCE CHECK]_ Reports distal foot-mass penalties of 4.0–6.0× torso cost and aerobic pack ceilings of 20%–22.7% BWR for horses vs. 40%–50% BWR for donkeys (for verified human load/rig numbers, prefer [Load Strain, Terrain Perturbation, and Locomotor Bailout Mechanics](load-strain-and-terrain-bailout-mechanics.md)).[^loco-legacy-pack] | **NEEDS SOURCE CHECK** (no `.citations.yaml` sidecar; candidate for source check, retirement, or replacement) |

---

## Headline Domain Invariants & Benchmarks

| Domain Mechanism                                       | Quantitative Benchmark / Threshold                                                                                                                                                                                                                                                     | Citation                  |
| :----------------------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :------------------------ |
| **Max Aerobic Speed & Hip-Belt Transfer**              | Maximum sustainable walking speed drops from $1.96 \pm 0.04\text{ m s}^{-1}$ (0% load) to $1.48 \pm 0.12\text{ m s}^{-1}$ (66% BM); a padded waist belt transfers ~1/3 (33.3%) of vertical load off shoulders onto the hips (2:1 pressure tolerance ratio).                            | [^loco-speed-hipbelt]     |
| **Carrying Geometry & Asymmetric Lumbar Shear**        | At 20% BW, handbag carry inflates T12/L1 compression by +539 N (3.93× carried weight) and L5/S1 shear to 291 N (+96.6% over backpack), driving exponential L1–L5 disc stress above 15% BW; switching sides relieves paraspinal fatigue without reducing disc compression.              | [^loco-asymmetric-lumbar] |
| **Joint & Bone Overuse Failure Horizons**              | Ankle inversion sprains reduce peroneal nerve conduction velocity for 4–22 days and elevate reinjury rate ~4× (42% vs. 11%) when stabilometric sway is pathologic; military recruit stress fractures peak around week 15 (86.5% tibial; 33.3% invalidment for femoral neck).           | [^loco-sprain-stressfx]   |
| **Balance Recovery, Clinching & Post-Concussion Sway** | Compensatory step liftoff takes 260–350 ms with a 180–200 ms swing phase (30.8% of adapted steppers revert to multi-step failures); exhausted fighters shift into 4.06 s clinches (22.9% of heavyweight actions), while concussion elevates dual-task mediolateral sway up to 28 days. | [^loco-clinch-concussion] |

---

## Cross-Domain & Consequence Links

- **Consequence Registries:** [Logistics & Equipment Consequence Database](../../consequences/consequences-logistics.md), [Exploration Consequence Database](../../consequences/consequences-exploration.md)
- **Cross-Domain Syntheses:** [Combat Timelines and Tempos](../combat/combat-timelines-and-tempos.md) (armored distal-limb mass penalties); [Movement Interception, Kinematics, and Close-Proximity Engagement](../combat/movement-interception-and-kinematics.md) (turning radii and change-of-direction braking); [Hardship and Exertion](../physiology-and-survival/hardship-and-exertion.md) (ligament proprioception and overuse cascades).
