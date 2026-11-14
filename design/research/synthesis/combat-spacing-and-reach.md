---
title: "Combat Spacing and Reach"
doc_type: "synthesis"
track: "verisimilitude"
origin: "Gemini 2.5 Pro"
epistemic_status:
  confidence: "medium"
  audited_by: "Gemini 4 Hydrogen (Antigravity)"
  vetted_by_human: false
  vetting_notes: "Grounded in vaulted fencing lunge biomechanics (Chen et al. 2017), experimental archaeology on active shield deflection vs. passive cleavage (Warming 2016), and armored locomotor energetics (Askew et al. 2012). Historical German fencing measures (Zufechten, Krieg, Ringen am Schwert) and approximate weapon-reach geometry remain medium-confidence taxonomic baselines pending primary Fechtbuch archival."
related_files:
  - "design/research/synthesis/combat-timelines-and-tempos.md"
  - "design/research/synthesis/movement-interception-and-kinematics.md"
  - "design/research/synthesis/martial-defensive-yielding-and-shield-triage.md"
vault_sources:
  - "design/research/sources/verisimilitude/chen-2017-fencing-biomechanics-review"
  - "design/research/sources/verisimilitude/warming-2016-shield-experimental-archaeology"
  - "design/research/sources/verisimilitude/askew-2012-armour-locomotor-performance"
---

# Combat Spacing and Reach

This document synthesizes empirical biomechanics and historical fencing distance frameworks to model static and dynamic engagement envelopes, reach geometry, and equipment-driven mobility constraints in close-quarters armed combat. For interception chord math and momentum collision dynamics, see [Movement Interception, Kinematics, and Close-Proximity Engagement](file:///home/tdimiduk/cardpg/cardpg/design/research/synthesis/movement-interception-and-kinematics.md); for shield failure and active deflection mechanics, see [Martial Defensive Yielding and Shield Triage](file:///home/tdimiduk/cardpg/cardpg/design/research/synthesis/martial-defensive-yielding-and-shield-triage.md).

## Core Concepts: The Three Measures

In historical German fencing treatises (Liechtenauer tradition), engagement distance is divided into three qualitative "Measures" (_Mensa_), where relative distance dictates viable tactical actions:

- **_Zufechten_** **("Fighting Towards"):** The **Outer Range**, or approach phase. Combatants are too far apart to strike with a single, committed action; at least one preparatory step is required to close distance.
- **_Krieg_** **("War"):** The **Threatened Range**, the primary fighting distance where a combatant can strike with a single committed action (such as a lunge or passing step combined with an attack).
- **_Ringen am Schwert_** **("Wrestling at the Sword"):** The **Grappling Range**, entered when combatants close inside the effective leverage arc of a weapon's primary striking surfaces (point and edge), shifting combat to grappling, pommel strikes, half-swording, and close-range levering.

## A Lexicon of Reach & Lunge Biomechanics

Quantitative engagement envelopes distinguish between stationary arm-and-weapon extension and forward-stepped lunging reach (consistent with [Movement Interception, Kinematics, and Close-Proximity Engagement](file:///home/tdimiduk/cardpg/cardpg/design/research/synthesis/movement-interception-and-kinematics.md)):

- **Static Reach:** The immediate threat radius commanded with minimal torso or foot displacement, governed by arm length (~0.65–0.70 m anthropometric baseline) plus effective weapon grip-to-tip projection.
- **Dynamic Reach:** The maximum threat distance achievable via a single committed forward lunge or passing step. Biomechanical scoping review of fencing kinematics shows the lunge proceeds sequentially through five phases (on-guard, lead-leg lift, flight with trail-leg push-off, lead-foot landing with full weapon-arm extension, and final lunge)[^chen-2017-fencing-biomechanics-review-lunge-phases]. Elite combatants initiate weapon-arm extension prior to lifting the front foot and generate sequential hip-to-knee-to-ankle angular velocity acceleration to maximize lunge distance and sword velocity ($2.90 \pm 0.30\text{ m/s}$ vs. $2.52 \pm 0.29\text{ m/s}$ in novices)[^chen-2017-fencing-biomechanics-review-hand-before-foot-distance][^chen-2017-fencing-biomechanics-review-elite-novice-lunge-velocity][^chen-2017-fencing-biomechanics-review-emg-onset-sequence].
- **Explosive Propulsion & Weapon Mass Effects:** Explosive force development concentrates in the first 200–300 ms of a lunge[^chen-2017-fencing-biomechanics-review-lunge-force-window], while heavier weapon mass slows peak center-of-mass ($1.72$ vs. $1.92\text{ m/s}$), weapon ($2.49$ vs. $2.91\text{ m/s}$), and front-foot ($4.10$ vs. $4.56\text{ m/s}$) lunge velocities[^chen-2017-fencing-biomechanics-review-foil-epee-lunge-velocities]. Wearing full 15th-century steel plate harness ($35 \pm 5\text{ kg}$, $44 \pm 3\%$ of body mass) increases walking metabolic cost by $2.1\text{–}2.3\times$ and running cost by $1.9\times$ while restricting thoracic expansion[^askew-2012-armour-mass][^askew-2012-net-cost-walking], shortening explosive lunges and encouraging conservative, energy-efficient footwork.

The following table provides approximate geometric reach envelopes across common historical weapon pairings (dimensional estimates cross-checked against [Movement Interception, Kinematics, and Close-Proximity Engagement](file:///home/tdimiduk/cardpg/cardpg/design/research/synthesis/movement-interception-and-kinematics.md)):

| Combat Stance                    | Weapon Length (Approx.) | Static Reach (m) | Dynamic Reach (m) | Biomechanical & Tactical Summary                                                                                                                                                                                                                                                                                                                                                    |
| :------------------------------- | :---------------------- | :--------------- | :---------------- | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Unarmed**                      | N/A                     | ~0.65–0.70       | ~1.60–1.65        | Baseline human reach; requires closing distance into grappling range (_Ringen_).                                                                                                                                                                                                                                                                                                    |
| **Dagger / Armored Grappler**    | 30 cm                   | ~0.95            | ~1.75             | Sacrifices reach to fight in _Ringen_, relying on armor coverage to close distance and employ short blades where longer weapons lose leverage.                                                                                                                                                                                                                                      |
| **Arming Sword & Buckler**       | 75 cm                   | ~1.35–1.40       | ~2.25–2.40        | Mobile, active style; center-grip buckler actively intercepts and binds incoming blades at range.                                                                                                                                                                                                                                                                                   |
| **Axe/Mace & Round Shield**      | 70 cm                   | ~1.35            | ~2.25             | Center-grip round shield supports active angled deflection via the boss/rim, twisting the attacker's weapon arm and interrupting strike momentum rather than absorbing perpendicular blows[^warming-2016-boss-deflection][^warming-2016-shield-deflection].                                                                                                                         |
| **Arming Sword & Heater Shield** | 75 cm                   | ~1.40            | ~2.25             | Strapped forearm-grip geometry trades the rotational freedom of a center-grip boss for steady passive coverage; per experimental trials, wooden shield boards split under static perpendicular impacts[^warming-2016-passive-cleavage] and still require active angled deflection[^warming-2016-shield-deflection] to avoid structural cleavage and create counter-attack openings. |
| **Two-Handed Axe / Maul**        | 135 cm                  | ~2.00            | ~2.90             | High-inertia cutting/percussive head extends reach but slows recovery after missed swings.                                                                                                                                                                                                                                                                                          |
| **Longsword (Unarmored)**        | 95 cm                   | ~1.60            | ~2.55–2.60        | Sacrifices a shield for superior blade reach, two-handed leverage in the bind, and rapid lunge/recovery transitions.                                                                                                                                                                                                                                                                |
| **Longsword (Armored)**          | 95 cm                   | ~1.60            | ~2.40             | Steel harness ($35 \pm 5\text{ kg}$) imposes a $2.1\text{–}2.3\times$ walking / $1.9\times$ running metabolic penalty[^askew-2012-armour-mass][^askew-2012-net-cost-walking], compressing explosive dynamic reach and favoring deliberate footwork.                                                                                                                                 |
| **Spear (Two-Handed)**           | 2.4 m                   | ~2.50            | ~3.45             | Zone-control polearm keeping opponents in _Zufechten_ and extending crossing-target exposure windows to 400–611 ms.                                                                                                                                                                                                                                                                 |
| **Pike (Formation Fighter)**     | 4.5 m                   | ~4.15            | ~4.55             | Extreme formation polearm maximizing static standoff reach; unwieldy mass/length limits individual explosive lunging, yielding minimal Static-to-Dynamic reach expansion.                                                                                                                                                                                                           |

---

## Primary Evidence Anchors

[^chen-2017-fencing-biomechanics-review-lunge-phases]:
    source: chen-2017-fencing-biomechanics-review
    locator: "Section 3.1 Search results ([extracted.md#L67](../sources/verisimilitude/chen-2017-fencing-biomechanics-review/extracted.md#L67))"
    quote: "(A) on-guard position; (B) lifting of the lead leg; (C) forward flying phase of the lead leg and push-off with the trail leg; (D) landing of the lead foot with the armed upper limb in full extension; and (E) final lunge position."
    status: unverified

[^chen-2017-fencing-biomechanics-review-hand-before-foot-distance]:
    source: chen-2017-fencing-biomechanics-review
    locator: "Section 4.3.2 Joint coordination and synergy ([extracted.md#L133](../sources/verisimilitude/chen-2017-fencing-biomechanics-review/extracted.md#L133))"
    quote: "Elite fencers extended the weapon arm prior to initiating front foot movement during lunge [18]. Focusing specifically on the coordination among lower limb joints, Mulloy et al. [37] identified that elite fencers exhibited greater peak horizontal sword velocity and lunge distance in comparison to novice fencers through a clearly sequential increase in angular velocity of joint extension from the hip, to the knee, to the ankle."
    status: unverified

[^chen-2017-fencing-biomechanics-review-elite-novice-lunge-velocity]:
    source: chen-2017-fencing-biomechanics-review
    locator: "Section 4.2.3 Training and conditioning ([extracted.md#L119](../sources/verisimilitude/chen-2017-fencing-biomechanics-review/extracted.md#L119))"
    quote: "When coordinating touché and lunge movements, elite fencers produced higher sword velocity (2.90±0.30m/s VS 2.52±0.29m/s) and body center velocity (0.41±0.20m/s VS 0.04±0.10m/s), compared to novice fencers [36, 40]."
    status: unverified

[^chen-2017-fencing-biomechanics-review-emg-onset-sequence]:
    source: chen-2017-fencing-biomechanics-review
    locator: "Section 4.3.3 Muscle coordination and synergy ([extracted.md#L137](../sources/verisimilitude/chen-2017-fencing-biomechanics-review/extracted.md#L137))"
    quote: "The proximal-to-distal sequence was also reported for muscle activation, with activation of the anterior deltoid of the armed upper limb, with extension of the armed hand, preceding the lifting of the lead foot at the initiation of lunging in expert fencers [40]. In contrast, novice fencers exhibited a delayed onset of upper limb muscle activity, associated with shortened propulsion phase by the trailing leg resulting in an earlier “kick off” of the trailing leg in novice fencers [18, 67]."
    status: unverified

[^chen-2017-fencing-biomechanics-review-lunge-force-window]:
    source: chen-2017-fencing-biomechanics-review
    locator: "Section 4.2.3 Training and conditioning ([extracted.md#L117](../sources/verisimilitude/chen-2017-fencing-biomechanics-review/extracted.md#L117))"
    quote: "Therefore, ballistic training is recommended to increase the rate of muscle force generation [62], with most of the improvements occurring within the first 200 to 300 milliseconds of a single lunge movement [63, 64]."
    status: unverified

[^chen-2017-fencing-biomechanics-review-foil-epee-lunge-velocities]:
    source: chen-2017-fencing-biomechanics-review
    locator: "Section 4.2.1 Weapon ([extracted.md#L105](../sources/verisimilitude/chen-2017-fencing-biomechanics-review/extracted.md#L105))"
    quote: "Both epee and foil are thrusting weapons which score only by landing their tips on the valid area, while epee is heavier (775g VS 350-500g, same in blade length: 90cm) than foil. In spite of the limited evidence from existing studies, there was a trend in the numbers present that foil fencers had slightly higher peak velocity in mass center (1.92m/s VS 1.72m/s), weapon (2.91m/s VS 2.49m/s), and the front foot (4.56m/s VS 4.10m/s) than epee fencers during the execution of simple lunge attack [16, 18, 24, 25, 29, 33, 40–42]."
    status: unverified

[^warming-2016-shield-deflection]:
    source: warming-2016-shield-experimental-archaeology
    locator: "p. 15 ([extracted.txt#L496-L497](../sources/verisimilitude/warming-2016-shield-experimental-archaeology/extracted.txt#L496-L497))"
    quote: "The trials undertaken in this experiment illustrate the importance of the element of deflection in combative encounters with Viking Age round shields."
    status: unverified

[^warming-2016-boss-deflection]:
    source: warming-2016-shield-experimental-archaeology
    locator: "Trial 6 ([extracted.txt#L378-L381](../sources/verisimilitude/warming-2016-shield-experimental-archaeology/extracted.txt#L378-L381))"
    quote: "Damage: Nil. Other observations: The sword only came in contact with the shield boss which deflected the attack so effectively that it severely twisted the sword arm of the attacker and interrupted the momentum of the strike."
    status: unverified

[^warming-2016-passive-cleavage]:
    source: warming-2016-shield-experimental-archaeology
    locator: "Trial 5 ([extracted.txt#L369-L371](../sources/verisimilitude/warming-2016-shield-experimental-archaeology/extracted.txt#L369-L371))"
    quote: "The rim of the shield received a 4.4 cm deep cut, completely severing the rawhide edging. An examination of the inner surface revealed that the attack had caused the plank to splinter in two places. The outer surface displayed damage in the form of a 5.9 cm long cut."
    status: unverified

[^askew-2012-armour-mass]:
    source: askew-2012-armour-locomotor-performance
    locator: "Section 2(a). Subjects, armour and respirometry ([extracted.md#L17](../sources/verisimilitude/askew-2012-armour-locomotor-performance/extracted.md#L17))"
    quote: "The mass of the armour (including arming doublet—a padded garment to which parts of the armour are attached with protective mail gussets) averaged 35 ± 5 kg, representing 44 ± 3% of the individual's body mass."
    status: unverified

[^askew-2012-net-cost-walking]:
    source: askew-2012-armour-locomotor-performance
    locator: "Section 3. Results and discussion ([extracted.md#L37](../sources/verisimilitude/askew-2012-armour-locomotor-performance/extracted.md#L37))"
    quote: "The net mass-specific metabolic cost of locomotion (calculated from gross metabolic rate minus resting metabolic rate divided by speed and expressed relative to unloaded body mass; *C*met; J kg−1 m−1) in armour was 2.1–2.3 times higher than unloaded walking, and 1.9 times higher than unloaded running (_p_ = 0.009; figure 2)."
    status: unverified
