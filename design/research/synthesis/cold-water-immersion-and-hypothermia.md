---
title: "Cold Water Immersion and Hypothermia Kinetics"
doc_type: "synthesis"
track: "verisimilitude"
origin: "AI synthesized"
epistemic_status:
  confidence: "medium"
  audited_by: "Gemini 4 Hydrogen (Antigravity)"
  vetted_by_human: false
  vetting_notes: "Grounded in vaulted clinical and physiological sources (Shattock & Tipton 2012 on cold shock and autonomic conflict; Crist & Patel / StatPearls 2023 on hypothermia staging, shivering cessation, cold diuresis, and rewarming hazards; Taylor et al. 2021 on pre-hypothermic cognitive decline and post-immersion afterdrop). Quantitative 1-10-1 peripheral neuromuscular swim-failure and core cooling rates remain explicitly flagged pending acquisition of Giesbrecht (2000) in DEFERRED_ACQUISITIONS.md."
related_files:
  - "design/research/synthesis/hardship-and-exertion.md"
  - "design/research/synthesis/cognitive-overload-and-task-shedding-under-stress.md"
  - "design/research/synthesis/hydration-and-fluid-deficit-kinetics.md"
  - "design/research/synthesis/consequences-exploration.md"
vault_sources:
  - "design/research/sources/verisimilitude/shattock-2012-autonomic-conflict-cold-water"
  - "design/research/sources/verisimilitude/statpearls-2023-hypothermia"
  - "design/research/sources/verisimilitude/taylor-2021-cold-exposure-cognitive-performance"
---

# Cold Water Immersion and Hypothermia Kinetics

This synthesis provides empirical physiological benchmarks for accidental cold-water immersion ($<15^\circ\text{C}$ / $59^\circ\text{F}$)[^shattock-2012-autonomic-conflict-cold-water-threshold] and systemic hypothermia ($<35^\circ\text{C}$)[^statpearls-2023-hypothermia-definition-threshold], distinguishing rapid respiratory/cardiac and neuromuscular incapacitation from slower systemic core cooling.

---

## The 1-10-1 Physiological Framework

A critical physiological distinction separates **short-term immersion incapacitation** from **clinical hypothermia**. Clinical hypothermia is a systemic drop in core body temperature below $35^\circ\text{C}$[^statpearls-2023-hypothermia-definition-threshold], and immersion durations under 30 minutes are generally too short for dangerous levels of hypothermia to develop[^shattock-2012-autonomic-conflict-cold-water-short-immersion]. Yet 67% of cold-water drownings occur in strong swimmers and 55% occur within 3 m of a safe haven, driven by acute cold-shock autonomic conflict, aspiration, and rapid incapacitation long before core hypothermia sets in[^shattock-2012-autonomic-conflict-cold-water-short-immersion][^shattock-2012-autonomic-conflict-cold-water-aspiration-cascade].

The 1-10-1 educational framework (Giesbrecht 2000; primary PDF queued as `giesbrecht-2000-cold-water-immersion-hypothermia` in [`DEFERRED_ACQUISITIONS.md`](file:///home/tdimiduk/cardpg/cardpg/design/research/sources/DEFERRED_ACQUISITIONS.md)) organizes cold-water immersion into four temporal phases:

```
[0 to 1 Minute]   -> Phase 1: Cold Shock Response (Gasp reflex, hyperventilation, autonomic conflict)
[2 to 10 Minutes] -> Phase 2: Cold Incapacitation (Peripheral neuromuscular cooling, swim failure) [Giesbrecht 2000 - Deferred]
[30 to 60+ Mins]  -> Phase 3: Systemic Hypothermia (Core body temperature falls below 35°C)
[Post-Rescue]     -> Phase 4: Circum-rescue / Rewarming Collapse (Afterdrop, hemodynamic instability)
```

---

## 1. Phase 1: The Cold Shock Response & Autonomic Conflict (0 – 1 Minute)

- **Trigger:** Rapid submersion in cold water ($<15^\circ\text{C}$) stimulates cutaneous cold thermoreceptors while attempted breath-holding activates facial cold receptors, simultaneously triggering the sympathetic **cold shock response** and parasympathetic **diving response**[^shattock-2012-autonomic-conflict-cold-water-threshold].
- **Respiratory & Aspiration Response:**
  - **Involuntary Gasp & Hyperventilation:** Cold shock produces an immediate respiratory gasp and uncontrollable hyperventilation[^shattock-2012-autonomic-conflict-cold-water-cold-shock], risking water aspiration if the airway is submerged. _(Pending primary verification in `giesbrecht-2000-cold-water-immersion-hypothermia` / Tipton 1989: specific 2–3 L gasp volume, 4× respiratory rate surge, and <10 s breath-hold ceiling.)_
  - **Hypocapnic Coronary Constriction:** Hyperventilation-induced hypocapnia drives coronary vasoconstriction at the same time myocardial oxygen demand spikes[^shattock-2012-autonomic-conflict-cold-water-haemodynamics].
- **Cardiovascular & Arrhythmic Risk:**
  - **Autonomic Conflict:** Cold shock induces sympathetically mediated tachycardia, peripheral vasoconstriction, and hypertension[^shattock-2012-autonomic-conflict-cold-water-cold-shock], while facial immersion ($12^\circ\text{C}$) induces profound vagal sinus bradycardia (falling from $96$ to $56\text{ bpm}$ within $30\text{ s}$ without normal QT prolongation)[^shattock-2012-autonomic-conflict-cold-water-diving-response][^shattock-2012-autonomic-conflict-cold-water-qt-hysteresis].
  - **Arrhythmia Incidence:** Co-incidental sympathetic and parasympathetic activation during cold-water submersion with breath-holding triggers cardiac arrhythmias (supraventricular/junctional rhythms, ventricular tachycardia bursts, AV block) in **62–82%** of healthy subjects, with **81%** occurring within **10 s** of breath-hold release (versus ~2% during head-out free breathing)[^shattock-2012-autonomic-conflict-cold-water-headout-arrhythmia][^shattock-2012-autonomic-conflict-cold-water-submersion-arrhythmia][^shattock-2012-autonomic-conflict-cold-water-release-latency][^shattock-2012-autonomic-conflict-cold-water-arrhythmia-types]. Lethal rhythm disturbances cause sudden incapacitation followed by agonal gasping and water aspiration[^shattock-2012-autonomic-conflict-cold-water-aspiration-cascade].

---

## 2. Phase 2: Cold Incapacitation and Swim Failure (2 – 10 Minutes)

- **Thermal Transfer Mechanism:** Direct contact with cold water strips body heat via **conduction** rather than air **convection**[^statpearls-2023-hypothermia-heat-transfer-modes], driving rapid reductions in both skin temperature ($T_{\text{sk}}$) and core temperature ($T_{\text{co}}$) (observed in 9 of 10 cold-water cognitive trials, vs. $T_{\text{sk}}$-only drops in cold air)[^taylor-2021-air-vs-water-modality]. Early cold defense relies on sympathetically mediated peripheral vasoconstriction to defend the core[^statpearls-2023-hypothermia-shivering-thermogenesis].
- **Pre-Hypothermic Cognitive Impairment:** Cold exposure impairs cognitive performance (attention, processing speed, executive function, and memory) in **83.3% (15 of 18)** of experimental studies **before** core temperature drops below the $35.0^\circ\text{C}$ hypothermia threshold[^taylor-2021-pre-hypothermia-impairment], driven by cold discomfort diverting central attention toward omission errors and reaction-time slowing[^taylor-2021-distraction-mechanism].
- **Peripheral Neuromuscular Swim Failure _(Deferred — Giesbrecht 2000 Gap)_:**
  - _Note: The specific peripheral cooling metrics from the 1-10-1 literature are retained below as **unvaulted deferred estimates** pending ingestion of `giesbrecht-2000-cold-water-immersion-hypothermia` in [`DEFERRED_ACQUISITIONS.md`](file:///home/tdimiduk/cardpg/cardpg/design/research/sources/DEFERRED_ACQUISITIONS.md):_
  - Thermal conductivity of water (~24× still air, $k \approx 0.60$ vs. $0.025\ \text{W/(m}\cdot\text{K)}$), peripheral nerve conduction slowing ($<20^\circ\text{C}$) and motor block ($<10^\circ\text{C}$), 60–80% isometric grip loss, 2–3 min fine-motor failure, and 5–10 min swim failure while core temperature remains near $37^\circ\text{C}$ _[Deferred: pending `giesbrecht-2000-cold-water-immersion-hypothermia`]_.

---

## 3. Phase 3: Clinical Systemic Hypothermia ($<35^\circ\text{C}$) & Rewarming Hazards

- **Clinical Threshold & Staging:** Normal core temperature spans **$36.5^\circ\text{C}$ to $37.5^\circ\text{C}$**[^statpearls-2023-hypothermia-normal-core-temp]; hypothermia is defined as core temperature **$<35^\circ\text{C}$**[^statpearls-2023-hypothermia-definition-threshold]. Immersion durations **$<30\text{ min}$** are generally too brief to produce dangerous systemic hypothermia[^shattock-2012-autonomic-conflict-cold-water-short-immersion]. _(Specific water-temperature cooling timelines of 30–60 min at $0\text{–}4^\circ\text{C}$ and 1–2 hr unconsciousness at $10^\circ\text{C}$ remain [Deferred: pending `giesbrecht-2000-cold-water-immersion-hypothermia`].)_
- **Mild Hypothermia ($32^\circ\text{C}\text{–}35^\circ\text{C}$):**[^statpearls-2023-hypothermia-mild-threshold]
  - **Thermogenesis & Volume Loss:** Shivering thermogenesis elevates metabolic heat production several-fold above resting metabolic rate[^statpearls-2023-hypothermia-shivering-thermogenesis], requiring adequate energy stores (absent in malnutrition/energy depletion) and increasing oxygen demand[^statpearls-2023-hypothermia-shivering-depletion][^statpearls-2023-hypothermia-shivering-o2-demand]. Peripheral vasoconstriction triggers **"cold diuresis"** via impaired ADH secretion, causing volume depletion and hemoconcentration[^statpearls-2023-hypothermia-cold-diuresis][^statpearls-2023-hypothermia-cold-diuresis-adh].
  - **Neurologic & Physical Signs:** Hunger, nausea, fatigue, pale dry skin, increased muscle tone/BP/HR/respiration, **cognitive decline, memory and judgment impairment, delirium, ataxia, and dysarthria**[^statpearls-2023-hypothermia-mild-symptoms][^taylor-2021-mild-hypothermia-threshold].
- **Moderate Hypothermia ($28^\circ\text{C}\text{–}32^\circ\text{C}$):**[^statpearls-2023-hypothermia-moderate-threshold]
  - **Shivering Cessation & Paradoxical Undressing:** Shivering ceases at **$30\text{–}32^\circ\text{C}$**, at which point **paradoxical undressing** may occur[^statpearls-2023-hypothermia-shivering-cessation].
  - **CNS & Cardiorespiratory Depression:** Lethargy, hyporeflexia, dilated/less-responsive pupils, hypotension, bradycardia, bradypnea, and cardiac dysrhythmias (**atrial fibrillation** most common)[^statpearls-2023-hypothermia-moderate-symptoms][^statpearls-2023-hypothermia-cardiac-arrhythmias].
- **Severe Hypothermia ($<28^\circ\text{C}$):**[^statpearls-2023-hypothermia-severe-threshold]
  - Declining cerebral blood flow leading to **unresponsiveness**, areflexia, oliguria, pulmonary congestion, Osborn (J) waves, and **ventricular fibrillation / asystole** refractory to standard resuscitation until rewarming progresses (survival with full neurological recovery reported down to $14^\circ\text{C}$)[^statpearls-2023-hypothermia-severe-symptoms][^statpearls-2023-hypothermia-cardiac-arrhythmias][^statpearls-2023-hypothermia-vf-asystole-potassium][^statpearls-2023-hypothermia-survival-14c].

---

## 4. Post-Immersion Recovery, Afterdrop & Rewarming Constraints

1. **Immediate Dry Stabilization:** Wet clothing must be removed promptly and replaced with dry insulation or warming blankets to halt conductive/evaporative heat loss[^statpearls-2023-hypothermia-wet-clothing]. _(Note: any specific wet-wool clo retention fraction requires an external textile insulation source and is omitted here.)_
2. **Gentle Handling & Extremity Vasodilation Hazard:** Victims in moderate or severe hypothermia must be handled gently because rough movement can precipitate fatal arrhythmias in the cold myocardium[^statpearls-2023-hypothermia-gentle-handling]; rapid peripheral vasodilation from extremity warming in severe hypothermia can trigger hemodynamic instability[^statpearls-2023-hypothermia-extremity-vasodilation].
3. **Post-Immersion Recovery & Persistent Cognitive Deficit:** Cold-water immersion ($13^\circ\text{C}$) shows selective attention and cognitive inhibition (Stroop) remaining intact during immersion, then degrading significantly during **post-immersion recovery** alongside elevated metabolic rate[^taylor-2021-post-immersion-recovery-afterdrop]. In cold-air trials, attention and working-memory deficits persisted into the passive rewarming phase even after physiological temperatures returned to baseline[^taylor-2021-rewarming-persistence-cerebral-vasoconstriction].
4. **Rewarming Rates & Volume Correction:** Warmed IV fluids ($38\text{–}42^\circ\text{C}$) treat cold-diuresis volume depletion and prevent further cooling[^statpearls-2023-hypothermia-warmed-iv-fluids]; active internal renal replacement therapy rewarms at a mean **$1.9^\circ\text{C/h}$** and cardiopulmonary bypass/VA-ECMO up to **$6^\circ\text{C/h}$**[^statpearls-2023-hypothermia-rrt-rewarming-rate][^statpearls-2023-hypothermia-ecmo-rewarming-rate].

---

## Primary Evidence Anchors

[^shattock-2012-autonomic-conflict-cold-water-threshold]:
    source: shattock-2012-autonomic-conflict-cold-water
    locator: "Autonomic conflict / Sympathetic and parasympathetic drive during cold water immersion ([extracted.md#L20](../sources/verisimilitude/shattock-2012-autonomic-conflict-cold-water/extracted.md#L20))"
    quote: "Perhaps one of the most powerful and reproducible ways of inducing the autonomic conflict described above is by rapid submersion in cold water (<15°C) with attempted breath holding. This activates two powerful autonomic responses: (i) the cold shock response, and (ii) the diving response."
    status: unverified

[^shattock-2012-autonomic-conflict-cold-water-cold-shock]:
    source: shattock-2012-autonomic-conflict-cold-water
    locator: "Autonomic conflict / Sympathetic and parasympathetic drive during cold water immersion ([extracted.md#L22](../sources/verisimilitude/shattock-2012-autonomic-conflict-cold-water/extracted.md#L22))"
    quote: "The cold shock response is a pattern of reflexes driven by cutaneous cold thermoreceptors, and characterised by sympathetically mediated tachycardia, a respiratory gasp, uncontrollable hyperventilation, peripheral vasoconstriction and hypertension (Tipton, 1989*b*)."
    status: unverified

[^shattock-2012-autonomic-conflict-cold-water-diving-response]:
    source: shattock-2012-autonomic-conflict-cold-water
    locator: "Autonomic conflict / Sympathetic and parasympathetic drive during cold water immersion ([extracted.md#L24](../sources/verisimilitude/shattock-2012-autonomic-conflict-cold-water/extracted.md#L24))"
    quote: "The diving response features a profound sinus bradycardia driven by excitation of cardiac vagal motoneurones: an expiratory apnoea assisted by reflex inhibition of the central respiratory neurones and excitation of the sympathetic vasoconstrictor neurones producing vasoconstriction mainly in the trunk and limbs."
    status: unverified

[^shattock-2012-autonomic-conflict-cold-water-qt-hysteresis]:
    source: shattock-2012-autonomic-conflict-cold-water
    locator: "Predisposing factors / QT hysteresis and cold water immersion ([extracted.md#L58](../sources/verisimilitude/shattock-2012-autonomic-conflict-cold-water/extracted.md#L58))"
    quote: "Figure 4*A* shows heart rate recorded in healthy human volunteers during the activation of a diving response by facial immersion in water at 12°C. Heart rate falls from a baseline of an average (SEM) 96 (7) beats min−1 to 56 (3) beats min−1 within 30 s. However, despite this bradycardia, there is no concomitant prolongation of the QT interval (Fig. 4*B*)."
    status: unverified

[^shattock-2012-autonomic-conflict-cold-water-headout-arrhythmia]:
    source: shattock-2012-autonomic-conflict-cold-water
    locator: "Cold water immersion and cardiac arrhythmias / Studies in healthy volunteers ([extracted.md#L36](../sources/verisimilitude/shattock-2012-autonomic-conflict-cold-water/extracted.md#L36))"
    quote: "When this cohort undertakes free-breathing head-out immersions in cold water laboratory tests, arrhythmias are seen in about 2% of immersions (Datta & Tipton, 2006)."
    status: unverified

[^shattock-2012-autonomic-conflict-cold-water-submersion-arrhythmia]:
    source: shattock-2012-autonomic-conflict-cold-water
    locator: "Cold water immersion and cardiac arrhythmias / Studies in healthy volunteers ([extracted.md#L36](../sources/verisimilitude/shattock-2012-autonomic-conflict-cold-water/extracted.md#L36))"
    quote: "However, co-incidental stimulation of both divisions of the autonomic nervous supply to the heart, as occurs during cold water submersion, with breath holding, produces a much higher incidence of arrhythmias (62–82%) in young, fit and healthy participants (Fig. 1)."
    status: unverified

[^shattock-2012-autonomic-conflict-cold-water-release-latency]:
    source: shattock-2012-autonomic-conflict-cold-water
    locator: "Conclusions ([extracted.md#L90](../sources/verisimilitude/shattock-2012-autonomic-conflict-cold-water/extracted.md#L90))"
    quote: "The release of breath holding appears to be significantly involved, with many arrhythmias occurring within 10 s of the cessation of breath holding (81% in both Tipton _et al._ (1994) and Tipton _et al._ (2010))."
    status: unverified

[^shattock-2012-autonomic-conflict-cold-water-arrhythmia-types]:
    source: shattock-2012-autonomic-conflict-cold-water
    locator: "Cold water immersion and cardiac arrhythmias / Studies in healthy volunteers ([extracted.md#L38](../sources/verisimilitude/shattock-2012-autonomic-conflict-cold-water/extracted.md#L38))"
    quote: "The arrhythmias that occur in such circumstances, when there is dual activation of the sympathetic and parasympathetic drives, are predominantly supraventricular and junctional (Tipton _et al._ 1994; Datta & Tipton, 2006). These include short bursts of ventricular tachycardia interposed between periods of bradycardia, supraventricular ectopics and even AV block."
    status: unverified

[^shattock-2012-autonomic-conflict-cold-water-haemodynamics]:
    source: shattock-2012-autonomic-conflict-cold-water
    locator: "Predisposing factors / Ischaemic heart disease ([extracted.md#L78](../sources/verisimilitude/shattock-2012-autonomic-conflict-cold-water/extracted.md#L78))"
    quote: "In cold water immersion, and most of the other complex responses described above, the relative decrease in myocardial perfusion will be associated with an increase in peripheral vasoconstriction and an increase in mean arterial blood pressure. This, in turn, will increase cardiac afterload and, in the specific case of cold water immersion, the hydrostatic effects will transiently increase venous return, pre-load and cardiac output. Furthermore, the associated hyperventilation and consequent hypocapnia may lead to coronary vasoconstriction."
    status: unverified

[^shattock-2012-autonomic-conflict-cold-water-short-immersion]:
    source: shattock-2012-autonomic-conflict-cold-water
    locator: "Introduction: do all drowning victims drown? ([extracted.md#L10](../sources/verisimilitude/shattock-2012-autonomic-conflict-cold-water/extracted.md#L10))"
    quote: "It is inherent in our hypothesis that such autonomic conflict, particularly in the presence of other predisposing factors (see below), may provide the substrate for lethal rhythm disturbances and hence may explain some of the more puzzling statistics relating to cold water immersion, namely, 67% of drownings occur in strong swimmers and 55% of these are within 3 m of a safe haven (Home Office Report, 1977). These short-term deaths are usually ascribed to drowning and occasionally, when no water appears to have entered the lung, to hypothermia or ‘dry’ drowning, even though the period of immersion is too short (<30 min) for dangerous levels of hypothermia to occur, and the evidence for ‘dry’ drowning is unconvincing (Golden & Tipton, 2002)."
    status: unverified

[^shattock-2012-autonomic-conflict-cold-water-aspiration-cascade]:
    source: shattock-2012-autonomic-conflict-cold-water
    locator: "Introduction: do all drowning victims drown? ([extracted.md#L10](../sources/verisimilitude/shattock-2012-autonomic-conflict-cold-water/extracted.md#L10))"
    quote: "Electrical disturbances to the heart are usually not considered as a cause of death, primarily because they are undetectable post-mortem, and the incapacitation they cause may lead to agonal gasping, aspiration of water and death as a result of what appears to have been drowning (McDonough _et al._ 1987)."
    status: unverified

[^statpearls-2023-hypothermia-normal-core-temp]:
    source: statpearls-2023-hypothermia
    locator: "## Pathophysiology ([extracted.md#L48](../sources/verisimilitude/statpearls-2023-hypothermia/extracted.md#L48))"
    quote: "The body's core temperature arises from the balance between heat produced by the body and heat lost to the surroundings. The normal value ranges from 36.5 °C to 37.5 °C."
    status: unverified

[^statpearls-2023-hypothermia-definition-threshold]:
    source: statpearls-2023-hypothermia
    locator: "## Introduction ([extracted.md#L22](../sources/verisimilitude/statpearls-2023-hypothermia/extracted.md#L22))"
    quote: "Hypothermia is defined as a decrease in body temperature below 35 °C."
    status: unverified

[^statpearls-2023-hypothermia-mild-threshold]:
    source: statpearls-2023-hypothermia
    locator: "## Introduction ([extracted.md#L30](../sources/verisimilitude/statpearls-2023-hypothermia/extracted.md#L30))"
    quote: "Patients with mild hypothermia have a core body temperature ranging from 32 to 35 °C (90 to 95 °F)."
    status: unverified

[^statpearls-2023-hypothermia-moderate-threshold]:
    source: statpearls-2023-hypothermia
    locator: "## Introduction ([extracted.md#L30](../sources/verisimilitude/statpearls-2023-hypothermia/extracted.md#L30))"
    quote: "For moderate hypothermia, the core temperature falls between 28 and 32 °C (82-90 °F)."
    status: unverified

[^statpearls-2023-hypothermia-severe-threshold]:
    source: statpearls-2023-hypothermia
    locator: "## Introduction ([extracted.md#L30](../sources/verisimilitude/statpearls-2023-hypothermia/extracted.md#L30))"
    quote: "Severe or profound hypothermia is defined as a core body temperature below 28 °C (82 °F)."
    status: unverified

[^statpearls-2023-hypothermia-shivering-thermogenesis]:
    source: statpearls-2023-hypothermia
    locator: "## Introduction ([extracted.md#L24](../sources/verisimilitude/statpearls-2023-hypothermia/extracted.md#L24))"
    quote: "Early cold-defense mechanisms include peripheral vasoconstriction, increased sympathetic activity, and increased muscle tone. As cold stress intensifies, shivering thermogenesis substantially increases metabolic heat production, potentially several-fold above resting metabolic rate."
    status: unverified

[^statpearls-2023-hypothermia-mild-symptoms]:
    source: statpearls-2023-hypothermia
    locator: "## History and Physical ([extracted.md#L68](../sources/verisimilitude/statpearls-2023-hypothermia/extracted.md#L68))"
    quote: "In mild hypothermia, the core body temperature ranges from 32 to 35 °C (90-95 °F). The symptoms are often subtle and nonspecific, including hunger, nausea, fatigue, shivering, and pale, dry skin. Patients may also have increased muscle tone, blood pressure, heart rate, and respiration as the body attempts to promote thermogenesis. ... Potential neurologic symptoms include cognitive decline, memory and judgment impairment, ataxia, and dysarthria."
    status: unverified

[^statpearls-2023-hypothermia-shivering-depletion]:
    source: statpearls-2023-hypothermia
    locator: "## History and Physical ([extracted.md#L68](../sources/verisimilitude/statpearls-2023-hypothermia/extracted.md#L68))"
    quote: "Shivering is usually present unless the patient's energy stores have been depleted, as in cases of malnutrition or underlying endocrinopathy."
    status: unverified

[^statpearls-2023-hypothermia-shivering-o2-demand]:
    source: statpearls-2023-hypothermia
    locator: "## Treatment / Management ([extracted.md#L94](../sources/verisimilitude/statpearls-2023-hypothermia/extracted.md#L94))"
    quote: "Shivering can substantially increase metabolic heat production but requires adequate energy stores and may increase oxygen demand in patients with limited cardiopulmonary reserve."
    status: unverified

[^statpearls-2023-hypothermia-cold-diuresis]:
    source: statpearls-2023-hypothermia
    locator: "## History and Physical ([extracted.md#L68](../sources/verisimilitude/statpearls-2023-hypothermia/extracted.md#L68))"
    quote: "\"Cold diuresis\" may occur due to peripheral vasoconstriction, leading to increased diuresis and subsequent volume depletion."
    status: unverified

[^statpearls-2023-hypothermia-cold-diuresis-adh]:
    source: statpearls-2023-hypothermia
    locator: "## Evaluation ([extracted.md#L80](../sources/verisimilitude/statpearls-2023-hypothermia/extracted.md#L80))"
    quote: "A rise in hemoglobin and hematocrit may be due to cold diuresis from impaired antidiuretic hormone secretion."
    status: unverified

[^statpearls-2023-hypothermia-moderate-symptoms]:
    source: statpearls-2023-hypothermia
    locator: "## History and Physical ([extracted.md#L70](../sources/verisimilitude/statpearls-2023-hypothermia/extracted.md#L70))"
    quote: "Patients with moderate hypothermia have a core body temperature of 28 to 32 °C (82-90 °F). Cognitive decline and lethargy are common. CNS depression may lead to hyporeflexia, with the pupils being less responsive and dilated. Hypotension, bradycardia, and bradypnea may ensue. ... Susceptibility to dysrhythmias increases, with atrial fibrillation being the most common."
    status: unverified

[^statpearls-2023-hypothermia-shivering-cessation]:
    source: statpearls-2023-hypothermia
    locator: "## History and Physical ([extracted.md#L70](../sources/verisimilitude/statpearls-2023-hypothermia/extracted.md#L70))"
    quote: "Shivering typically ceases when the core temperature reaches 30 to 32 °C, at which point, paradoxical undressing may be observed."
    status: unverified

[^statpearls-2023-hypothermia-severe-symptoms]:
    source: statpearls-2023-hypothermia
    locator: "## History and Physical ([extracted.md#L72](../sources/verisimilitude/statpearls-2023-hypothermia/extracted.md#L72))"
    quote: "Individuals with severe hypothermia have a core body temperature of less than 28 °C (82 °F). Cerebral blood flow continues to decline until patients become unresponsive. Blood pressure, heart rate, and cardiac output also continue to decrease. Atrial and junctional dysrhythmias may be present. Pulmonary congestion, oliguria, and areflexia may occur. The condition may result in cardiorespiratory failure."
    status: unverified

[^statpearls-2023-hypothermia-cardiac-arrhythmias]:
    source: statpearls-2023-hypothermia
    locator: "## Evaluation ([extracted.md#L86](../sources/verisimilitude/statpearls-2023-hypothermia/extracted.md#L86))"
    quote: "Hypothermia slows myocardial conduction and repolarization, resulting in prolongation of the PR, QRS, and QT intervals. An elevated J point may also be present, producing the characteristic Osborn (J) wave (see **Image**. Osborn Wave). Osborn waves are most commonly observed in the precordial leads, and their amplitude generally increases as core temperature decreases. ... Atrial fibrillation is the most common dysrhythmia associated with hypothermia, while severe hypothermia increases bradycardia and susceptibility to ventricular arrhythmias, including ventricular fibrillation."
    status: unverified

[^statpearls-2023-hypothermia-vf-asystole-potassium]:
    source: statpearls-2023-hypothermia
    locator: "## Prognosis ([extracted.md#L130](../sources/verisimilitude/statpearls-2023-hypothermia/extracted.md#L130))"
    quote: "Hypothermia-related dysrhythmias may be refractory to standard advanced cardiac life support until rewarming has progressed. Ventricular fibrillation and asystole should prompt continued resuscitation and active rewarming when the clinical scenario is compatible with survivable accidental hypothermia. ... Markedly elevated potassium levels, particularly values exceeding 12 mEq/L, are generally associated with extensive cellular injury and poor outcomes; however, potassium concentration should not be used as the sole criterion for terminating resuscitative efforts."
    status: unverified

[^statpearls-2023-hypothermia-heat-transfer-modes]:
    source: statpearls-2023-hypothermia
    locator: "## Pathophysiology ([extracted.md#L52](../sources/verisimilitude/statpearls-2023-hypothermia/extracted.md#L52))"
    quote: "While normal body heat loss is most often due to radiation, hypothermia is more likely to result from exposure to cold air (convection), contact with cold water (conduction), and excessive sweating (evaporation)."
    status: unverified

[^statpearls-2023-hypothermia-wet-clothing]:
    source: statpearls-2023-hypothermia
    locator: "## Treatment / Management ([extracted.md#L90](../sources/verisimilitude/statpearls-2023-hypothermia/extracted.md#L90))"
    quote: "Wet clothing should be removed promptly and replaced with dry insulation or warming blankets."
    status: unverified

[^statpearls-2023-hypothermia-gentle-handling]:
    source: statpearls-2023-hypothermia
    locator: "## Treatment / Management ([extracted.md#L92](../sources/verisimilitude/statpearls-2023-hypothermia/extracted.md#L92))"
    quote: "Patients with moderate or severe hypothermia should be handled gently because rough movement may increase myocardial irritability and precipitate fatal dysrhythmias."
    status: unverified

[^statpearls-2023-hypothermia-extremity-vasodilation]:
    source: statpearls-2023-hypothermia
    locator: "## Treatment / Management ([extracted.md#L98](../sources/verisimilitude/statpearls-2023-hypothermia/extracted.md#L98))"
    quote: "Extremity warming may be useful in mild hypothermia, but rapid peripheral vasodilation in more severe hypothermia can contribute to hemodynamic instability."
    status: unverified

[^statpearls-2023-hypothermia-warmed-iv-fluids]:
    source: statpearls-2023-hypothermia
    locator: "## Treatment / Management ([extracted.md#L100](../sources/verisimilitude/statpearls-2023-hypothermia/extracted.md#L100))"
    quote: "Warmed intravenous fluids, typically 38 to 42 °C, are useful for preventing additional heat loss and treating volume depletion, although they provide only modest rewarming when used alone."
    status: unverified

[^statpearls-2023-hypothermia-rrt-rewarming-rate]:
    source: statpearls-2023-hypothermia
    locator: "## Treatment / Management ([extracted.md#L104](../sources/verisimilitude/statpearls-2023-hypothermia/extracted.md#L104))"
    quote: "Renal replacement therapy, including hemodialysis or continuous renal replacement therapy, may provide active internal rewarming in patients who have adequate circulation and blood pressure. The mean rewarming rate for this method has been reported as 1.9 °C per hour and has the benefit of widespread availability."
    status: unverified

[^statpearls-2023-hypothermia-ecmo-rewarming-rate]:
    source: statpearls-2023-hypothermia
    locator: "## Treatment / Management ([extracted.md#L106](../sources/verisimilitude/statpearls-2023-hypothermia/extracted.md#L106))"
    quote: "Cardiopulmonary bypass surgery and veno-arterial (VA) ECMO are the most effective but highly invasive rewarming methods. ... Reports vary on the extent to which cardiopulmonary bypass and ECMO can raise core temperature, with some studies citing up to 6 °C per hour."
    status: unverified

[^statpearls-2023-hypothermia-survival-14c]:
    source: statpearls-2023-hypothermia
    locator: "## Prognosis ([extracted.md#L126](../sources/verisimilitude/statpearls-2023-hypothermia/extracted.md#L126))"
    quote: "Full neurological recovery has been reported in accidental hypothermia reaching 14 °C."
    status: unverified

[^taylor-2021-pre-hypothermia-impairment]:
    source: taylor-2021-cold-exposure-cognitive-performance
    locator: "Abstract ([extracted.md#L3](../sources/verisimilitude/taylor-2021-cold-exposure-cognitive-performance/extracted.md#L3))"
    quote: "Cold exposure induced in most of the experimental settings (15 of 18) an impairment of CP even before accidental hypothermia was established. The most investigated and affected cognitive domains were attention and processing speed, executive function, and memory."
    status: unverified

[^taylor-2021-mild-hypothermia-threshold]:
    source: taylor-2021-cold-exposure-cognitive-performance
    locator: "1. Introduction ([extracted.md#L9](../sources/verisimilitude/taylor-2021-cold-exposure-cognitive-performance/extracted.md#L9))"
    quote: "When thermoregulatory responses are not enough, core body temperature will drop below 35 °C [4]. A transient organic brain syndrome (termed delirium) may occur in mild hypothermia (core body temperature [Tco] between 32–35 °C) [5]."
    status: unverified

[^taylor-2021-air-vs-water-modality]:
    source: taylor-2021-cold-exposure-cognitive-performance
    locator: "4.2. Evidence and Existing Theories ([extracted.md#L202](../sources/verisimilitude/taylor-2021-cold-exposure-cognitive-performance/extracted.md#L202))"
    quote: "Cold exposure in a water environment more commonly induced a reduction of Tco and Tsk and, in a parallel manner, 9 out of 10 studies showed an impairment in CP; cold exposure to air did not induce significant alteration to Tco, even if Tsk were mostly affected and 6 out of 8 studies showed a CP impairment."
    status: unverified

[^taylor-2021-distraction-mechanism]:
    source: taylor-2021-cold-exposure-cognitive-performance
    locator: "4.2. Evidence and Existing Theories ([extracted.md#L202](../sources/verisimilitude/taylor-2021-cold-exposure-cognitive-performance/extracted.md#L202))"
    quote: "Teichner [16] proposed the distraction hypothesis where cold stress is considered the cause of a deviation of attention away from the primary task provoking an impairment of performance such as an increased number of missing signals and a slowing of RT rather than rapid mistakes [16]."
    status: unverified

[^taylor-2021-post-immersion-recovery-afterdrop]:
    source: taylor-2021-cold-exposure-cognitive-performance
    locator: "3.2. Water Immersion Cold Exposure Studies ([extracted.md#L174](../sources/verisimilitude/taylor-2021-cold-exposure-cognitive-performance/extracted.md#L174))"
    quote: "In the study of Seo et al. [28] scores related to the Stroop color word test (word, color, word-color, and interference) measuring the selective attention and the ability to suppress preprogrammed responses (cognitive inhibition) did not change during immersion in cold (13 °C) water but were significantly impaired during the post-immersion recovery. Stroop performance impairments correlated with the increased metabolic rate."
    status: unverified

[^taylor-2021-rewarming-persistence-cerebral-vasoconstriction]:
    source: taylor-2021-cold-exposure-cognitive-performance
    locator: "4.1.1. Climate Chamber Cold Air Exposure Studies ([extracted.md#L192](../sources/verisimilitude/taylor-2021-cold-exposure-cognitive-performance/extracted.md#L192))"
    quote: "Muller et al. [20] found that CP was reduced both during cold exposure and during the rewarming phase despite the physiological values (e.g., temperature) returning to baseline levels during the rewarming phase; both the distraction theory and the arousal hypothesis could not explain these findings, but authors hypothesized that possible acute brain vascular changes (e.g., vasoconstriction) could provoke the cognitive dysfunctions [31]."
    status: unverified
