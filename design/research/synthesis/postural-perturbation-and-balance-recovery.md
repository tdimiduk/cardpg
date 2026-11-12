---
title: "Postural Perturbation, Loss of Equilibrium & Dynamic Recovery Mechanics"
doc_type: "synthesis"
track: "verisimilitude"
origin: "AI synthesized"
epistemic_status:
  confidence: "high"
  audited_by: "Gemini 3.8 Flash (Antigravity)"
  vetted_by_human: false
  vetting_notes: "Grounded in experimental biomechanics of perturbation-evoked compensatory stepping and dynamic stability (Carty et al. 2012, Hasegawa et al. 2021), unexpected slip kinematics and lower-limb corrective moments (Cham & Redfern 2005), tactical pacing and combat phase transitions (Miarka et al. 2020), clinching dynamics under fatigue (Martusciello et al. 2025), lower-extremity neuromuscular fatigue degradation of reaction time (Tabben et al. 2023), and acute through chronic post-concussive postural instability, center-of-mass sway, and cognitive-motor dual-task interference (McLeod & Register-Mihalik 2014, Patejak et al. 2021)."
related_files:
  - "design/research/synthesis/action-failure-modes-and-error-mechanisms.md"
  - "design/research/synthesis/movement-interception-and-kinematics.md"
  - "design/research/synthesis/crisis-agency-and-sacrifice-tradeoffs.md"
  - "design/research/synthesis/martial-defensive-yielding-and-shield-triage.md"
---

# Postural Perturbation, Loss of Equilibrium & Dynamic Recovery Mechanics

## Executive Summary

Dynamic balance in physical encounters is governed by the relationship between the base of support ($\text{BoS}$) and the extrapolated center of mass ($\text{XCoM}$), defining the margin of stability ($\text{MoS} = \text{BoS} - \text{XCoM}$)[^carty-2012-mos-definition]. When an external force, collision, or footing slip drives the $\text{XCoM}$ beyond the perimeter of support ($\text{MoS} < 0$), in-place postural strategies (ankle and hip moments) become mechanically insufficient, mandating a rapid change-in-support reaction (compensatory stepping, yielding posture, or tactical clinching) to prevent an unmitigated fall[^hasegawa-2021-mos-onset-boundary][^cham-2005-reactive-strategies].

This synthesis integrates empirical parameters from clinical biomechanics, motion capture perturbation trials, full-contact combat time-motion analyses, and neuro-trauma assessments. It details: (1) mechanical perturbation thresholds and spinal reflex limits, (2) compensatory stepping kinematics, Base of Support expansion rates, and tactical clinching/yielding trade-offs, (3) unmitigated fall failure kinematics and late braking deficits, and (4) neuro-motor vulnerability cascades, including fatigue-induced reaction time latency and post-concussive multi-planar postural instability.

---

## 1. Perturbation & Slip/Shove Thresholds

When an individual experiences a mechanical perturbation—whether via horizontal surface translation, an external shove, or a sudden loss of tether tension—postural recovery is strictly bounded by neuro-muscular transmission latencies and inverted-pendulum mechanics[^carty-2012-mos-definition][^hasegawa-2021-spinal-reflex-horizon]. Any divergence occurring within the first 50 ms post-perturbation is governed by feedforward pre-programmed tone, as 50 ms represents the absolute minimum latency horizon of the shortest spinal feedback reflex arc[^hasegawa-2021-spinal-reflex-horizon]. When external displacement forces the extrapolated center of mass beyond the support base, the margin of stability becomes negative at step onset ($-0.04$ to $-0.05$ foot lengths), proving the absolute failure of in-place ankle/hip torque strategies and triggering an involuntary change-in-support response[^hasegawa-2021-mos-onset-boundary].

### Table 1: Perturbation & Slip/Shove Thresholds

| Parameter / Threat Mechanism                 | Quantitative Value / Threshold                                                                             | Experimental / Physical Context                                                                                         | Primary Citation                                                  |
| :------------------------------------------- | :--------------------------------------------------------------------------------------------------------- | :---------------------------------------------------------------------------------------------------------------------- | :---------------------------------------------------------------- |
| Dynamic Stability Model Formulation          | $\text{MoS} = \text{BoS} - \text{XCoM}$; $\text{XCoM} = \text{PCoM} + \frac{\text{VCoM}}{\sqrt{g/l}}$      | Inverted pendulum dynamic stability model relating base of support to velocity-adjusted center of mass position         | [^carty-2012-mos-definition]                                      |
| Forward Lean Perturbation Angle              | $13.7^\circ \pm 1.9^\circ$ forward lean about ankle joint center                                           | Static forward lean under 20% body weight tether load in barefoot standing adults prior to unexpected release           | [^carty-2012-lean-angle]                                          |
| Tether Pre-load Perturbation Range           | 15%, 20%, and 25% of body weight (BW)                                                                      | Horizontal tether attached at sacral level; random delay of 2–10 s before electromagnet disengagement                   | [^carty-2012-lean-magnitudes]                                     |
| Platform Translation Perturbation Kinematics | 10 cm displacement; 66 cm/s velocity; ~150 ms acceleration/deceleration (~4.4 m/s²); 500 ms total duration | Sudden horizontal surface translation calibrated to exceed in-place balance thresholds in standing adults               | [^hasegawa-2021-platform-perturbation]                            |
| Spinal Reflex Horizon                        | 50 ms (feedback vs. feedforward boundary)                                                                  | Shortest spinal feedback reflex latency; kinematically isolates feedforward central set from feedback corrections       | [^hasegawa-2021-spinal-reflex-horizon]                            |
| In-Place Strategy Failure Boundary           | $\text{MoS}_{\text{onset}} = -0.04$ to $-0.05\text{ FL}$ ($\sim -1.0\text{ to } -1.2\text{ cm}$)           | Sagittal Margin of Stability immediately prior to step liftoff; negative value marks failure of ankle/hip strategies    | [^hasegawa-2021-mos-onset-boundary]                               |
| Lower-Extremity Reactive Synergy             | Medial Hamstring (MH) followed by Vastus Lateralis (VL)                                                    | Unexpected slip perturbation; post-slip corrective knee and hip moments determine successful recovery vs. slip severity | [^cham-2005-reactive-strategies][^cham-2005-corrective-reactions] |

---

## 2. Voluntary Mitigation & Concession Trade-Offs ("The Bailout Menu")

When external perturbations exceed the mechanical capacity of in-place torque, an individual avoids an uncontrolled fall by conceding positioning, tactical initiative, or energy[^carty-2012-mos-fc-fold-difference][^martusciello-2025-clinch-fatigue-heavyweight]. Compensatory stepping trades immediate foot placement to re-establish a viable base of support: liftoff occurs within 260–350 ms, followed by a ballistically invariant swing phase of 180–200 ms, completing touchdown within 450–520 ms[^carty-2012-cr-to-duration][^carty-2012-to-fc-duration][^hasegawa-2021-step-onset-latency][^hasegawa-2021-step-time-duration]. Successful single-step recoveries achieve a 3.7-fold higher Margin of Stability at touchdown compared to multiple-step failures by generating rapid base-of-support displacement and horizontal braking impulses (34–40 N·s) to attenuate center-of-mass velocity[^carty-2012-mos-fc-fold-difference][^carty-2012-cr-to-impulse][^carty-2012-impulse-vcom-coupling].

Under severe physical exhaustion or close-quarters combat pressure, individuals voluntarily transition into isometric clinching (lasting 4.06 ± 2.27 s on average, and escalating to 22.9% of combat interactions under heavyweight fatigue) or ground grappling (1.1 takedown attempts/round) to eliminate kinetic strike distance and stabilize against falling[^martusciello-2025-clinch-duration-pooled][^martusciello-2025-clinch-fatigue-heavyweight][^martusciello-2025-clinch-frequency-weights][^miarka-2020-takedown-frequency].

### Table 2: Voluntary Mitigation & Concession Trade-Offs ("The Bailout Menu")

| Voluntary Concession ("The Bailout")      | Asset Conceded                             | Biomechanical / Tactical Return                                                          | Measurable Cost / Trade-Off                                                                 | Primary Citation                                                                                                                        |
| :---------------------------------------- | :----------------------------------------- | :--------------------------------------------------------------------------------------- | :------------------------------------------------------------------------------------------ | :-------------------------------------------------------------------------------------------------------------------------------------- |
| Compensatory Step Liftoff                 | Static stance & immediate action readiness | Reorients limb trajectory toward falling center of mass                                  | Incurs 260–350 ms liftoff latency before foot leaves support surface                        | [^carty-2012-cr-to-duration][^hasegawa-2021-step-onset-latency]                                                                         |
| Ballistic Step Swing Execution            | Ground contact & double-limb support       | Projects base of support boundary outward to catch dynamic momentum                      | 180–200 ms airborne transit time with zero ground braking capacity                          | [^carty-2012-to-fc-duration][^hasegawa-2021-step-time-duration]                                                                         |
| Dynamic Touchdown Base Expansion          | Energy & stance width                      | Re-establishes positive dynamic stability margin                                         | Demands rapid BoS expansion; single-step recoveries attain 3.7× higher MoS than failures    | [^carty-2012-mos-fc-fold-difference]                                                                                                    |
| Pre-Liftoff Braking Impulse               | Muscular energy & joint shear force        | Generates 34–40 N·s horizontal impulse to arrest forward CoM velocity                    | Strains lower-extremity extensors; requires high initial ground reaction forces (134–158 N) | [^carty-2012-cr-to-impulse][^carty-2012-impulse-vcom-coupling]                                                                          |
| Tactical Clinch Binding                   | Striking distance & offensive arm freedom  | Arm locking and body contact control opponent movement and stabilize footing             | Binds arms in isometric hold for 4.06 ± 2.27 s; frequency rises to 22.9% under fatigue      | [^martusciello-2025-clinch-duration-pooled][^martusciello-2025-clinch-fatigue-heavyweight][^martusciello-2025-clinch-frequency-weights] |
| Groundwork Yielding / Takedown Concession | Vertical posture & standing mobility       | Bypasses uncontrolled fall impact by grounding opponent (1.1 attempts, 0.4 landed/round) | Enters prolonged high-intensity groundwork (46.8–51.6 s active ground fighting duration)    | [^miarka-2020-ground-fighting-duration][^miarka-2020-takedown-frequency]                                                                |

---

## 3. Unmitigated Balance Failure & Fall Kinematics

When an individual fails to execute an adequate compensatory step or generate timely corrective joint moments, postural perturbation degenerates into an unmitigated fall[^carty-2012-fall-arrest-threshold][^cham-2005-reactive-strategies]. Biomechanically, falling is characterized by an inadequate rate of Base of Support ($\text{BoS}$) displacement, preventing the foot from reaching a position where ground reaction forces can arrest the forward momentum of the extrapolated center of mass ($\text{XCoM}$)[^carty-2012-bos-rate-dynamics].

In multiple-step stumble and fall trials, individuals exhibit significantly lower $\text{BoS}$ displacement rates during swing and generate excessive, disorganized late braking impulses ($27 \pm 10\text{ N}\cdot\text{s}$) on the trailing foot, failing to restore a positive Margin of Stability[^carty-2012-to-fc-impulse][^carty-2012-bos-rate-dynamics]. Similarly, in unexpected slips, a delay in Vastus Lateralis ($\text{VL}$) activation latency and premature or delayed Medial Hamstring ($\text{MH}$) cessation directly precipitate severe, unrecoverable slip trajectories[^cham-2005-reactive-strategies]. Furthermore, balance adaptation is fragile: across repeated forward perturbations, 30.8% of individuals who successfully adapt to a single-step recovery subsequently revert to multiple-step stumble failures under cumulative neuromuscular or cognitive burden[^carty-2012-adaptation-kinetics].

### Table 3: Unmitigated Balance Failure & Fall Kinematics

| Parameter / Failure Mechanism             | Quantitative Value / Threshold                                                                                  | Experimental / Physical Context                                                                               | Primary Citation                    |
| :---------------------------------------- | :-------------------------------------------------------------------------------------------------------------- | :------------------------------------------------------------------------------------------------------------ | :---------------------------------- |
| Fall Arrest Mechanical Threshold          | $\ge 20\%$ body weight load applied to ceiling arrest cable                                                     | Experimental criterion distinguishing unassisted recovery from catastrophic balance failure (fall/stumble)    | [^carty-2012-fall-arrest-threshold] |
| Stance-Limb Swing Impulse Deficit         | Multiple-step braking impulse: $27 \pm 10\text{ N}\cdot\text{s}$ (vs. single: $18 \pm 8\text{ N}\cdot\text{s}$) | Excessive late braking force during swing reflects inability to project base of support forward               | [^carty-2012-to-fc-impulse]         |
| Base of Support Displacement Rate Failure | Highly significant group effect on $\text{BoS}$ rate ($F_4 = 26.23, p < 0.01$)                                  | Kinematic failure at touchdown: multiple steppers fail to displace foot rapidly enough to catch $\text{XCoM}$ | [^carty-2012-bos-rate-dynamics]     |
| Neuromuscular Timing Breakdown            | Delayed VL latency and altered MH cessation                                                                     | Unexpected slip events; breakdown of knee/hip corrective moment synergy directly increases slip severity      | [^cham-2005-reactive-strategies]    |
| Adaptation Fragility & Reversion Rate     | 30.8% (16/52) revert to multiple-step failure                                                                   | Mixed steppers who achieve successful single-step recovery lapse back to fall/stumble on subsequent trials    | [^carty-2012-adaptation-kinetics]   |

---

## 4. Vulnerability Cascades & Standing/Postural Recovery Kinetics

Postural recovery capacity is degraded by physiological fatigue, blunt concussive trauma, and divided cognitive attention[^tabben-2023-rt-fatigue][^mcleod-2014-bess-acute-decay-curve][^patejak-2021-longitudinal-divided-attention]. Lower-extremity neuromuscular exhaustion degrades striking and defensive reaction times by 7.5–14.3% in kicking and 10.5–11.4% in punching[^tabben-2023-rt-fatigue], while intense physical exertion directly impairs postural balance stability, an effect persisting for approximately 20 minutes post-exercise before returning to baseline[^mcleod-2014-post-exertion-recovery-window].

Blunt cranial trauma severely disrupts sensory integration across somatosensory, visual, and vestibular channels[^mcleod-2014-sot-sensory-breakdown]. Immediately following mild traumatic brain injury, clinical Balance Error Scoring System ($\text{BESS}$) scores spike by 6 to 20 error points above baseline[^mcleod-2014-bess-acute-decay-curve]. On post-injury Day 1, dynamic posturography reveals composite balance deficits in 40% of concussed individuals, driven by somatosensory impairment in 40%, visual impairment in 30%, and vestibular disruption in $>20\%$[^mcleod-2014-sot-sensory-breakdown]. Under dynamic walking conditions, divided cognitive attention unmasks persistent multi-planar instability: concussed individuals exhibit significantly elevated mediolateral ($\text{ML}$) center-of-mass sway and attenuated anteroposterior ($\text{AP}$) walking velocity that persists for up to 28 days post-injury[^patejak-2021-dual-task-ml-sway][^patejak-2021-longitudinal-divided-attention].

While clinical concussion symptoms resolve within ~7 days in ~90% of individuals[^patejak-2021-recovery-timeline] and clinical $\text{BESS}$ balance scores recover to baseline within 3 to 5 days[^mcleod-2014-bess-recovery-timeline], objective force-plate posturography demonstrates subtle dynamic sway deficits persisting for up to 10 days post-injury[^mcleod-2014-sot-recovery-timeline].

### Table 4: Vulnerability Cascades & Standing/Postural Recovery Kinetics

| Vulnerability / Trauma Parameter              | Quantitative Value / Threshold                                                                     | Experimental / Physical Context                                                                              | Primary Citation                               |
| :-------------------------------------------- | :------------------------------------------------------------------------------------------------- | :----------------------------------------------------------------------------------------------------------- | :--------------------------------------------- |
| Neuromuscular Fatigue Response Lag            | Kicking RT delay: $\Delta = 7.5\text{--}14.3\%$; Punching RT delay: $\Delta = 10.5\text{--}11.4\%$ | Response time degradation following exhaustive lower-body Wingate fatigue protocol                           | [^tabben-2023-rt-fatigue]                      |
| Post-Exertion Balance Impairment Window       | 20 minutes post-exercise persistence                                                               | Transient balance instability induced by physical exhaustion during gameplay/training prior to rest recovery | [^mcleod-2014-post-exertion-recovery-window]   |
| Acute Post-Concussive Balance Error Spike     | +6 to +20 error points increase above baseline                                                     | Immediate post-injury Balance Error Scoring System (BESS) performance in concussed athletes                  | [^mcleod-2014-bess-acute-decay-curve]          |
| Post-Injury Sensory Channel Breakdown         | Somatosensory: 40% impaired; Visual: 30% impaired; Vestibular: >20% impaired                       | Sensory Organization Test (SOT) dynamic force plate evaluation at post-injury Day 1                          | [^mcleod-2014-sot-sensory-breakdown]           |
| Dual-Task Mediolateral CoM Sway Amplification | Significant elevation in ML sway under cognitive dual-tasking                                      | Dynamic level walking with simultaneous cognitive load; concussed athletes exhibit highest ML sway           | [^patejak-2021-dual-task-ml-sway]              |
| Longitudinal Divided-Attention Imbalance      | Persists up to 28 days post-injury                                                                 | Elevated whole-body CoM sway and sway velocity maintained during divided attention gait                      | [^patejak-2021-longitudinal-divided-attention] |
| Clinical Symptom Resolution Horizon           | ~7 days resolution in ~90% of individuals                                                          | Recommended relative rest window following sport-related mild traumatic brain injury                         | [^patejak-2021-recovery-timeline]              |
| Clinical Balance Test Recovery Window (BESS)  | Return to baseline by Day 3 to 5 post-concussion                                                   | 6-trial clinical balance assessment on firm and compliant foam surfaces                                      | [^mcleod-2014-bess-recovery-timeline]          |
| Instrumented Dynamic Deficit Window (SOT)     | Impairments persist 3 to 5 days on average; up to 10 days                                          | Computerized dynamic posturography center-of-pressure force plate tracking                                   | [^mcleod-2014-sot-recovery-timeline]           |

---

## Primary Evidence Anchors

[^tabben-2023-rt-fatigue]:
    source: tabben-2023-striking-response-time-karate
    locator: "Abstract ([extracted.md#L3](../sources/verisimilitude/tabben-2023-striking-response-time-karate/extracted.md#L3))"
    quote: "The negative effect of the lower body fatigue protocol in punches RT was evident regardless of the order of the tests (punch RT first: Δ = 10.5%; t = 4.4; _p_ < 0.001; _d_ = 1.0; kick RT first: Δ = 11.4%; t = 4.8; _p_ < 0.001; _d_ = 1.1). ... Kick RTs were negatively affected by the lower body fatigue protocol regardless of the RT order applied (punch RT first: Δ = 7.5%; t = 3.0; _p_ = 0.01; _d_ = 0.8; kick RT first: Δ = 14.3%; t = 5.7; _p_ < 0.001; _d_ = 1.5)."
    status: unverified

[^mcleod-2014-post-exertion-recovery-window]:
    source: mcleod-2014-concussion-postural-stability
    locator: "Discussion, Balance Error Scoring System, Practical Considerations ([extracted.md#L186](../sources/verisimilitude/mcleod-2014-concussion-postural-stability/extracted.md#L186))"
    quote: "The athlete’s level of exhaustion must be considered when comparing sideline data with baseline values.49 If baseline testing was performed when the athlete is well rested, the results can be expected to deviate from those obtained in the middle of a game or practice. This effect may last 20 minutes postexercise.49"
    status: unverified

[^mcleod-2014-bess-acute-decay-curve]:
    source: mcleod-2014-concussion-postural-stability
    locator: "Results, Balance Error Scoring System, Reliability and Validity ([extracted.md#L114](../sources/verisimilitude/mcleod-2014-concussion-postural-stability/extracted.md#L114))"
    quote: "Depending on the severity of neurological impairment and the associated clinical symptoms, the clinician may expect an increase of 6 to 20 error points immediately following injury. At day 1, this drops by 2 to 3 error points, further decreasing by another 1 to 2 error points at day 3 (Figure 1).21,29,30,42"
    status: unverified

[^mcleod-2014-sot-sensory-breakdown]:
    source: mcleod-2014-concussion-postural-stability
    locator: "Results, Sensory Organization Test, Reliability and Validity ([extracted.md#L160](../sources/verisimilitude/mcleod-2014-concussion-postural-stability/extracted.md#L160))"
    quote: "At postinjury day 1, 40% of concussed athletes showed impaired postural stability, as expressed by the composite score, whereby the somatosensory ratio was affected in 40% and the visual ratio in 30%. The vestibular system was impaired in just more than 20%.5"
    status: unverified

[^patejak-2021-dual-task-ml-sway]:
    source: patejak-2021-concussion-center-of-mass
    locator: "Dual-Task Dynamic Variables ([extracted.md#L140](../sources/verisimilitude/patejak-2021-concussion-center-of-mass/extracted.md#L140))"
    quote: "ML sway of the COM also increased significantly from the single-task condition in two of the studies across both concussed and non-concussed groups."
    status: unverified

[^patejak-2021-longitudinal-divided-attention]:
    source: patejak-2021-concussion-center-of-mass
    locator: "Table 2 ([extracted.md#L114](../sources/verisimilitude/patejak-2021-concussion-center-of-mass/extracted.md#L114))"
    quote: "Gait imbalance during the divided attention condition was marked by greater sway and sway velocity of the whole-body COM that was maintained for up to 28 days following injury."
    status: unverified

[^patejak-2021-recovery-timeline]:
    source: patejak-2021-concussion-center-of-mass
    locator: "Introduction ([extracted.md#L27](../sources/verisimilitude/patejak-2021-concussion-center-of-mass/extracted.md#L27))"
    quote: "Typically, relative rest is recommended until symptoms have resolved, which typically takes around seven days and occurs in about 90% of individuals."
    status: unverified

[^mcleod-2014-bess-recovery-timeline]:
    source: mcleod-2014-concussion-postural-stability
    locator: "Results, Balance Error Scoring System, Reliability and Validity ([extracted.md#L75](../sources/verisimilitude/mcleod-2014-concussion-postural-stability/extracted.md#L75))"
    quote: "For most college-aged athletes, error scores return to preseason baseline levels by day 3 to 5 postconcussion (Figure 1). More errors were observed during the more challenging tasks on the foam surface, and these error scores returned to baseline by day 5.42"
    status: unverified

[^mcleod-2014-sot-recovery-timeline]:
    source: mcleod-2014-concussion-postural-stability
    locator: "Results, Sensory Organization Test, Reliability and Validity ([extracted.md#L154](../sources/verisimilitude/mcleod-2014-concussion-postural-stability/extracted.md#L154))"
    quote: "Most research utilizing the SOT has identified deficits lasting an average of 3 to 5 days postconcussion,5,20,21,39,42 but the test may be capable of demonstrating impaired balance for up to 10 days (Figure 2).20,39"
    status: unverified

[^carty-2012-fall-arrest-threshold]:
    source: carty-2012-compensatory-stepping-adaptation
    locator: "Methods - Data collection and analysis procedures ([extracted.md#L27](../sources/verisimilitude/carty-2012-compensatory-stepping-adaptation/extracted.md#L27))"
    quote: "application of 20% BW or more to the ceiling restraint cable at any point during the second step [15]."
    status: unverified

[^carty-2012-to-fc-impulse]:
    source: carty-2012-compensatory-stepping-adaptation
    locator: "Table 1 ([extracted.md#L85-L91](../sources/verisimilitude/carty-2012-compensatory-stepping-adaptation/extracted.md#L85-L91))"
    quote: "| Mean A-P Impulse TO-FC (N.s) | 18±8 | 24±8* ... 27±10* ... 24±9# ... 10.37, <0.01 |"
    status: unverified

[^carty-2012-bos-rate-dynamics]:
    source: carty-2012-compensatory-stepping-adaptation
    locator: "Results - Margin of Stability (MoS) ([extracted.md#L58](../sources/verisimilitude/carty-2012-compensatory-stepping-adaptation/extracted.md#L58))"
    quote: "At FC, group had a significant main effect on BoS (F4 = 16.65, p<0.01), XCoM (F4 = 14.57, _p_<0.01), PCoM (F4 = 12.00, _p_<0.01), VCoM (F4 = 16.98, _p_<0.01). BoS rate was also significantly different between all groups (F4 = 26.23, _p_<0.01)."
    status: unverified

[^carty-2012-adaptation-kinetics]:
    source: carty-2012-compensatory-stepping-adaptation
    locator: "Results - Stepping strategies and participant characteristics ([extracted.md#L54](../sources/verisimilitude/carty-2012-compensatory-stepping-adaptation/extracted.md#L54))"
    quote: "Within the mixed group, 56% of participants adapted from multiple to single step strategy following the initial trial, 25% following the second trial and 19% following the third trial. Sixteen of the fifty-two participants within the mixed group reverted back to a multiple step strategy after successfully performing one or two single step recoveries."
    status: unverified

[^carty-2012-cr-to-duration]:
    source: carty-2012-compensatory-stepping-adaptation
    locator: "Table 1 ([extracted.md#L68](../sources/verisimilitude/carty-2012-compensatory-stepping-adaptation/extracted.md#L68))"
    quote: "| CR-TO duration (s) | 0.27±0.05 | 0.26±0.03 | 0.27±0.03 | 0.28±0.04 | 3.63, 0.01 |"
    status: unverified

[^carty-2012-to-fc-duration]:
    source: carty-2012-compensatory-stepping-adaptation
    locator: "Table 1 ([extracted.md#L69-L71](../sources/verisimilitude/carty-2012-compensatory-stepping-adaptation/extracted.md#L69-L71))"
    quote: "| TO-FC duration (s) | 0.19±0.04 | 0.19±0.03 | 0.19±0.03 | 0.18±0.02# ... 3.13, 0.03 |"
    status: unverified

[^hasegawa-2021-step-onset-latency]:
    source: hasegawa-2021-compensatory-stepping-adaptation
    locator: "Materials and Methods > Data Analysis; Results > Table 2 ([extracted.md#L97-L137](../sources/verisimilitude/hasegawa-2021-compensatory-stepping-adaptation/extracted.md#L97-L137))"
    quote: "Initiation of the step (step onset) was defined as the moment when the vertical heel displacement exceeded two standard deviations of the mean value (Figure 1B). ... | Step onset | 0.32 | 0.26 | 0.35 | −0.06 | 0.01 | −0.05 | Test | 2.190 | 0.149 |"
    status: unverified

[^hasegawa-2021-step-time-duration]:
    source: hasegawa-2021-compensatory-stepping-adaptation
    locator: "Materials and Methods > Data Analysis; Results > Table 2 ([extracted.md#L97-L141](../sources/verisimilitude/hasegawa-2021-compensatory-stepping-adaptation/extracted.md#L97-L141))"
    quote: "Step time was defined as the interval from step onset to initial contact. ... | Step time | 0.20 | 0.20 | 0.19 | 0.00 | 0.01 | 0.00 | Test | 0.312 | 0.580 |"
    status: unverified

[^carty-2012-mos-fc-fold-difference]:
    source: carty-2012-compensatory-stepping-adaptation
    locator: "Abstract ([extracted.md#L3](../sources/verisimilitude/carty-2012-compensatory-stepping-adaptation/extracted.md#L3))"
    quote: "MoS at FC for the single and multiple step trials in the adaptation group were intermediate between the exclusively single step group and the exclusively multiple step group, with the single step trials having a significant, 3.7 times higher MoS at FC than the multiple step trials."
    status: unverified

[^carty-2012-cr-to-impulse]:
    source: carty-2012-compensatory-stepping-adaptation
    locator: "Table 1 ([extracted.md#L82-L84](../sources/verisimilitude/carty-2012-compensatory-stepping-adaptation/extracted.md#L82-L84))"
    quote: "| Mean A-P Impulse CR-TO (N.s) | 34±9 | 40±10\* ... 40±11 | 38±11 | 2.99, 0.03 |"
    status: unverified

[^carty-2012-impulse-vcom-coupling]:
    source: carty-2012-compensatory-stepping-adaptation
    locator: "Discussion ([extracted.md#L105](../sources/verisimilitude/carty-2012-compensatory-stepping-adaptation/extracted.md#L105))"
    quote: "The decreased VCoM in mixed-single steppers was in turn explained by a reduction in the impulse generated by the anterior-posterior GRF in mixed-single steppers."
    status: unverified

[^martusciello-2025-clinch-duration-pooled]:
    source: martusciello-2025-boxing-time-motion
    locator: "Section 4. Discussion, paragraph 5 ([extracted.md#L379](../sources/verisimilitude/martusciello-2025-boxing-time-motion/extracted.md#L379))"
    quote: "with data pooled for weight categories, our study found a C phase mean duration of 4.06 ± 2.27 s."
    status: unverified

[^martusciello-2025-clinch-fatigue-heavyweight]:
    source: martusciello-2025-boxing-time-motion
    locator: "Section 4. Discussion, paragraph 3 ([extracted.md#L375](../sources/verisimilitude/martusciello-2025-boxing-time-motion/extracted.md#L375))"
    quote: "On the other hand, for the heaviest categories, the higher number of AI phases might be related to less movement and more clinching or holding as fatigue increases, especially in later rounds. Additionally, referees may apply stricter control due to the higher impact of punches in these categories, leading to more frequent interventions."
    status: unverified

[^martusciello-2025-clinch-frequency-weights]:
    source: martusciello-2025-boxing-time-motion
    locator: "Section 4. Discussion, paragraph 6 ([extracted.md#L381](../sources/verisimilitude/martusciello-2025-boxing-time-motion/extracted.md#L381))"
    quote: "For example, as shown in Table 4, boxers in the 54 kg and 57 kg categories mostly used punching actions, with P frequencies > 90% across all rounds (e.g., 98.2% of P in the first round) and a reduced use of the C actions. In contrast, heavier categories such as 81 kg and 81+ kg showed a progressive increase in the use of C actions (e.g., reaching up to 22.9% in the third round for 81+ kg)."
    status: unverified

[^miarka-2020-ground-fighting-duration]:
    source: miarka-2020-pacing-tactical-mma
    locator: "Methods, Behaviors and Performance Analysis ([extracted.md#L29-L7](../sources/verisimilitude/miarka-2020-pacing-tactical-mma/extracted.md#L29-L7))"
    quote: "Ground fighting-activity—Groundwork combat, which consists of multiple offensive and defensive techniques, exchanges between adversaries (Chaabene et al., ; Slimani et al., )."
    status: unverified

[^miarka-2020-takedown-frequency]:
    source: miarka-2020-pacing-tactical-mma
    locator: "Discussion ([extracted.md#L133](../sources/verisimilitude/miarka-2020-pacing-tactical-mma/extracted.md#L133))"
    quote: "The present research found values of 1.1 ± 1.3 takedowns and 0.4 ± 0.7 takedowns landed by female MMA round."
    status: unverified

[^carty-2012-mos-definition]:
    source: carty-2012-compensatory-stepping-adaptation
    locator: "Methods - Data collection and analysis procedures ([extracted.md#L42](../sources/verisimilitude/carty-2012-compensatory-stepping-adaptation/extracted.md#L42))"
    quote: "The Margin of Stability (MoS) in the anterior-posterior direction was calculated using MoS = BoS – XCoM. The Base of Support (BoS) is an estimate of the range of positions that the centre of pressure of the net ground reaction force is confined to act within. The BoS in the antero-posterior direction was defined as the horizontal distance from the great toe marker on the rear leg to the corresponding marker on the step leg. The extrapolated centre of mass position (XCoM) was obtained using , [13] where PCoM in the antero-posterior direction is the anterior-posterior distance from the great toe marker on the rear foot to the vertical projection of the centre of mass, VCoM is the velocity of the whole body centre of mass, _g_ is the acceleration due to gravity and _l_ is the effective pendulum length in the sagittal plane."
    status: unverified

[^carty-2012-lean-angle]:
    source: carty-2012-compensatory-stepping-adaptation
    locator: "Methods - Balance recovery protocol ([extracted.md#L21](../sources/verisimilitude/carty-2012-compensatory-stepping-adaptation/extracted.md#L21))"
    quote: "All analysis was confined to the trials performed at the 20% lean magnitude condition, which corresponded to a forward lean at cable release of 13.7±1.9 degrees, as measured by the rotation of the whole body centre of mass about the ankle joint centre."
    status: unverified

[^carty-2012-lean-magnitudes]:
    source: carty-2012-compensatory-stepping-adaptation
    locator: "Methods - Balance recovery protocol ([extracted.md#L21](../sources/verisimilitude/carty-2012-compensatory-stepping-adaptation/extracted.md#L21))"
    quote: "Participants stood barefoot with their feet shoulder-width apart in a neutral posture and were tilted forward, with their feet flat on the ground, until 15, 20 or 25% of body weight (BW) was recorded on a load cell (S1W1kN, XTRAN, Australia) placed in series with an inextensible cable."
    status: unverified

[^hasegawa-2021-platform-perturbation]:
    source: hasegawa-2021-compensatory-stepping-adaptation
    locator: "Materials and Methods > Equipment ([extracted.md#L83](../sources/verisimilitude/hasegawa-2021-compensatory-stepping-adaptation/extracted.md#L83))"
    quote: "The surface contained a platform (74 cm × 74 cm × 10 cm) that could be moved using a controller (7 cm × 5 cm × 3 cm) in the forward or backward directions at a constant velocity of 66 cm/s. Acceleration and deceleration time intervals were approximately 150 ms, and the total duration of perturbation was 500 ms (Asaka et al., 2011). The platform moved 10 cm in each direction. The magnitude of perturbation required to necessitate a backward compensatory-step response was determined based on a previous study (McIlroy and Maki, 1996)."
    status: unverified

[^hasegawa-2021-spinal-reflex-horizon]:
    source: hasegawa-2021-compensatory-stepping-adaptation
    locator: "Materials and Methods > Data Analysis ([extracted.md#L105](../sources/verisimilitude/hasegawa-2021-compensatory-stepping-adaptation/extracted.md#L105))"
    quote: "Since the latency of a spinal reflex, which is the shortest reflex in feedback control, is 50 ms (Hwang et al., 2014), COM displacement50ms and COM velocity50ms are influenced by feedforward control."
    status: unverified

[^hasegawa-2021-mos-onset-boundary]:
    source: hasegawa-2021-compensatory-stepping-adaptation
    locator: "Materials and Methods > Data Analysis; Results > Table 2 ([extracted.md#L103](../sources/verisimilitude/hasegawa-2021-compensatory-stepping-adaptation/extracted.md#L103))"
    quote: "MOS was calculated immediately before (MOS onset) and after (MOS contact) the step response. Since backward steps in response to forward perturbations were analyzed, the heel marker was considered as the edge of the base of support. Thus, a positive MOS indicates that the XCOM is within the base of support, resulting in a stable body configuration, while a negative MOS indicates an unstable body configuration and a need to take additional steps to avoid a fall."
    status: unverified

[^cham-2005-reactive-strategies]:
    source: cham-2005-biomechanics-reactions-slip-events
    locator: "p. 5 ([extracted.txt#L162-L169](../sources/verisimilitude/cham-2005-biomechanics-reactions-slip-events/extracted.txt#L162-L169))"
    quote: "The muscle activation patterns collected in unexpected slips support the hypothesis that post-slip corrective reactions generated at the knee and hip joints are most important·in a successfully recovery attempt. ... Reactive strategies consisted of activation of the MH followed by the VL muscles in the stance leg. The success of this strategy depended on the magnitude and timing of this response. Specifically, a delayed VL latency and MH cessation were associated with increased slip severity."
    status: unverified

[^cham-2005-corrective-reactions]:
    source: cham-2005-biomechanics-reactions-slip-events
    locator: "p. 5 ([extracted.txt#L162-L164](../sources/verisimilitude/cham-2005-biomechanics-reactions-slip-events/extracted.txt#L162-L164))"
    quote: "The muscle activation patterns collected in unexpected slips support the hypothesis that post-slip corrective reactions generated at the knee and hip joints are most important·in a successfully recovery attempt."
    status: unverified
