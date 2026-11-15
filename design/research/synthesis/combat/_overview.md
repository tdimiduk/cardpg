---
title: "Combat & Kinematics Research Overview"
doc_type: "overview"
track: "verisimilitude"
origin: "Gemini 4 Hydrogen (Antigravity)"
epistemic_status:
  confidence: "medium"
  vetted_by_human: false
  vetting_notes: "Layer 1 domain overview routing to the 6 Track A syntheses in design/research/synthesis/combat/. Note: movement-interception-and-kinematics.md is flagged NEEDS SOURCE CHECK (no .citations.yaml sidecar; candidate for source verification, retirement, or replacement)."
purpose: "Layer 1 domain overview summarizing human combat chronometrics, duel bioenergetics, haptic bind switching, weapon reach/lunge kinematics, and defensive yielding/shield triage, and routing readers to topic syntheses in synthesis/combat/."
tags:
  - pillar:combat
  - core-concept:pacing
  - core-concept:tempo
  - core-concept:reach
  - core-concept:spacing
  - core-concept:movement
  - core-concept:consequences
  - core-concept:verisimilitude
related_files:
  - "design/research/synthesis/combat/action-duration-and-perceptual-present.md"
  - "design/research/synthesis/combat/combat-timelines-and-tempos.md"
  - "design/research/synthesis/combat/dynamics-of-duel.md"
  - "design/research/synthesis/combat/martial-defensive-yielding-and-shield-triage.md"
  - "design/research/synthesis/combat/combat-spacing-and-reach.md"
  - "design/research/synthesis/combat/movement-interception-and-kinematics.md"
  - "design/research/consequences/consequences-combat.md"
  - "design/research/open-threads/armor-penetration-and-ergonomics.md"
---

# Combat & Kinematics Research Overview

This Layer 1 overview summarizes verified empirical constraints for sensorimotor reaction and action windows, bioenergetic duel pacing, weapon reach and lunge biomechanics, haptic blade binding, and defensive yielding/shield cleavage, routing readers into `design/research/synthesis/combat/`.

---

## Start Here: Synthesis Routing Table

| Topic Synthesis                                                                                              | Primary Scope & Key Phenomena                                                                                                                                                                                                                   | Headline Empirical Anchor                                                                                                                                                                                                                                                                                                                          | Citation Status                                                                                               |
| :----------------------------------------------------------------------------------------------------------- | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :------------------------------------------------------------------------------------------------------------ |
| [Action Duration, the Perceptual Present, and Motor Control](action-duration-and-perceptual-present.md)      | Discrete 300–400 ms perceptual time slices, 1.8 s predictive motor synchronization ceiling, ballistic triphasic EMG (150–250 ms), ~200 ms motor point of no return, PRP central bottleneck, OODA reset, and Eagleman time-dilation testing.     | Conscious visual rendering completes in ~300–400 ms slices, the motor point of no return occurs ~200 ms before EMG onset, and predictive timing breaks down beyond ~1.8 s; survival terror dilates memory retrospectively (+36%) without speeding real-time perception.[^cbt-action-slices]                                                        | Sidecar Verified                                                                                              |
| [Combat Timelines and Tempos](combat-timelines-and-tempos.md)                                                | Measure (_Mensa_) and Tempo (_Vor/Nach/Indes_), ATP-PCr vs. glycolytic vs. aerobic timescales, discrete ranged/movement/handling action durations, and Askew (2012) steel plate armor metabolic penalties.                                      | Wearing 30–50 kg steel plate harness raises walking metabolic cost by 2.1–2.3× and running cost by 1.9×, driven by distal limb inertia (4–6× torso cost on feet) and restricted chest expansion.[^cbt-armor-cost]                                                                                                                                  | Sidecar Verified                                                                                              |
| [Dynamics of the Duel](dynamics-of-duel.md)                                                                  | Time-motion chronometry across sabre, foil, épée, boxing, and MMA; staccato burst/pause ratios; tactile vs. visual transduction in the bind (_fühlen_); fatigue-induced RT variance surges; kinetic-chain cross-fatigue; and post-combat crash. | Striking exchanges compress into 1.4–2.0 s bursts with mandatory 1:2 to 1:9 work-to-rest recovery; tactile mechanoreception (~2 ms transduction) bypasses ~50 ms retinal lag and suffers zero divided-attention penalty, while anaerobic fatigue drives a 14.7% variance surge and up to 70% impact collapse.[^cbt-duel-rhythm]                    | Sidecar Verified                                                                                              |
| [Martial Defensive Yielding and Shield Triage](martial-defensive-yielding-and-shield-triage.md)              | Passive shield cleavage vs. active angled boss/rim deflection, linear retreat failure vs. circular traverse, armored half-swording and elbow redirection, and ventilatory/tactical pause dilation.                                              | Static perpendicular shield presentation splits boards (4.4 cm cut) and linear backward retreat carries a +30% metabolic penalty and is overtaken; survival depends on active angled deflection, traverse footwork, and 2–4 in. gardant buffers.[^cbt-yielding-shield]                                                                             | Sidecar Verified                                                                                              |
| [Combat Spacing and Reach](combat-spacing-and-reach.md)                                                      | Three Liechtenauer Measures (_Zufechten_, _Krieg_, _Ringen am Schwert_), five-phase lunge kinematics, weapon mass velocity effects, and static vs. dynamic reach envelopes across historical weapon pairings.                                   | Explosive force concentrates in the first 200–300 ms of a lunge with elite weapon velocity reaching $2.90 \pm 0.30\text{ m/s}$ (vs. $2.52 \pm 0.29\text{ m/s}$ in novices), while heavier weapons and $35 \pm 5\text{ kg}$ plate compress dynamic reach.[^cbt-spacing-lunge]                                                                       | Sidecar Verified (3 vaulted sources)                                                                          |
| [Movement Interception, Kinematics, and Close-Proximity Engagement](movement-interception-and-kinematics.md) | Crossing-chord exposure windows, minimum turning radii ($r_{\min} = v^2/a_{\text{lat}}$), change-of-direction velocity losses, inelastic body collision impulse, braced-point impalement, and trip angular velocity.                            | _[NEEDS SOURCE CHECK]_ Models 370–520 ms reaction + 200–550 ms execution (570–1,070 ms total) against 241–333 ms sword crossing windows at 7.5 m/s sprint (requiring anticipatory lead or $\ge 2.5\text{ m}$ polearms for 530–610 ms chords), plus 4.8–7.2 m sprint turning radii and 40%–55% velocity loss on 90° cuts.[^cbt-legacy-interception] | **NEEDS SOURCE CHECK** (no `.citations.yaml` sidecar; candidate for source check, retirement, or replacement) |

---

## Headline Domain Invariants & Benchmarks

| Domain Mechanism                             | Quantitative Benchmark / Threshold                                                                                                                                                                                                                                                                                                          | Citation                       |
| :------------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | :----------------------------- |
| **Ballistic Co-Action vs. Reactive Defense** | Visual cortical arrival consumes ~100–120 ms, making actions launched within 0–150 ms biologically simultaneous (épée double-touch lockout 40–50 ms); reactive choice defenses require $\ge 250\text{–}300\text{ ms}$, while feints inject 200–400 ms of PRP central bottleneck slack and unpredicted shocks force a 450–700 ms OODA reset. | [^cbt-coaction-prp]            |
| **Energy Systems & Exchange Cadence**        | Alactic ATP-PCr powers $\le 15\text{ s}$ bursts (2–4 s ATP, 5–10 s PCr; 2–5 min oxidative replenishment), anaerobic glycolysis drives 15–90 s acidotic exchanges, and prolonged duels rely 80%–90% on aerobic maneuvering (~130 s MMA prep) between 1.7 s sabre / 1.4–1.7 s boxing bursts.                                                  | [^cbt-energy-cadence]          |
| **Discrete Ranged & Handling Tempos**        | Warbows (>100 lb) fire at 10–20 s aimed (6–10 s burst), short bows 3–5 s, mechanical crossbows 30–60 s, slings 5–8.5 s, javelin delivery 0.24–0.40 s (1.5–2.2 s full cycle), and plate harness slows 180° pivots from 0.7–1.0 s to 1.1–1.6 s and obstacle vaults from 1.5–2.5 s to 4.0–6.0 s.                                               | [^cbt-ranged-handling]         |
| **Fatigue Cross-Chain & Post-Clash Ataxia**  | Lower-body exhaustion slows punching RT by 10.5%–11.4% (upper-body fatigue leaves kicking unaffected), while mTBI disrupts sensory balance integration in up to 60% of cases (3–5 days static, up to 28 days under cognitive-motor dual tasking).                                                                                           | [^cbt-crossfatigue-concussion] |

---

## Cross-Domain & Consequence Links

- **Consequence Registries:** [Combat Consequence Database](../../consequences/consequences-combat.md)
- **Open Research Threads:** [Armor Penetration and Ergonomics](../../open-threads/armor-penetration-and-ergonomics.md) (tracked gap for Alan Williams 2003 metallurgical/impact synthesis)
- **Cross-Domain Syntheses:** [Battlefield Trauma Triage and Functional Persistence](../physiology-and-survival/battlefield-trauma-triage-and-functional-persistence.md) (hemorrhagic shock and TCCC); [Stress-Induced Analgesia and Acute Trauma Dissociation](../physiology-and-survival/stress-induced-analgesia.md) (first-strike blunting vs. wind-up invariance); [Postural Perturbation, Loss of Equilibrium & Dynamic Recovery Mechanics](../load-and-locomotion/postural-perturbation-and-balance-recovery.md) (stepping and clinching under perturbation); [Cognitive Overload, Task Shedding, and Error Breakdown Under Stress](../cognition-and-social/cognitive-overload-and-task-shedding-under-stress.md).
