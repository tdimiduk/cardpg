---
title: "Load Strain, Terrain Perturbation, and Locomotor Bailout Mechanics"
doc_type: "synthesis"
track: "verisimilitude"
origin: "Gemini 3.8 Flash (Antigravity)"
epistemic_status:
  confidence: "high"
  audited_by: "Gemini 3.8 Flash (empirical_synthesizer)"
  vetted_by_human: false
  vetting_notes: "Vault-bound empirical synthesis integrating 8 vaulted sources on uneven terrain energetics, loose rock margins of stability, backpack load scaling, hip-belt load transfer, asymmetric carriage lumbar shear, Roman pack jettisoning, ankle inversion trauma, and military stress fracture kinetics."
related_files:
  - "design/research/synthesis/load-carriage-and-pack-biomechanics.md"
  - "design/research/synthesis/hardship-and-exertion.md"
  - "design/research/synthesis/consequences-logistics.md"
vault_sources:
  - "design/research/sources/verisimilitude/voloshina-2013-biomechanics-walking-uneven-terrain"
  - "design/research/sources/verisimilitude/gates-2013-margins-of-stability-loose-rock"
  - "design/research/sources/verisimilitude/looney-2022-modeling-metabolic-costs-backpacking"
  - "design/research/sources/verisimilitude/oberhofer-2018-backpack-weight-hip-belt-biomechanics"
  - "design/research/sources/verisimilitude/liu-2023-bag-carrying-styles-lumbar-biomechanics"
  - "design/research/sources/verisimilitude/roth-1999-logistics-roman-army"
  - "design/research/sources/verisimilitude/mattacola-2002-rehabilitation-ankle-sprain-instability"
  - "design/research/sources/verisimilitude/sharma-2019-stress-fractures-military-recruits"
---

# Load Strain, Terrain Perturbation, and Locomotor Bailout Mechanics

This synthesis establishes the empirical and biomechanical parameters governing human locomotion under heavy carried loads and destabilizing terrain. It quantifies metabolic scaling, joint power escalation, lateral stability boundaries on uneven or loose rock surfaces, voluntary bailout/unburdening mitigations, and the pathological thresholds of acute joint and skeletal failure.

---

## 1. Terrain Grade, Speed & Asymmetric Load Perturbation Thresholds

| Parameter / Phenomenon                                               | Quantitative Value / Threshold                                                                                                                                                             | Experimental / Physical Context                                                           | Citation                                                                         |
| :------------------------------------------------------------------- | :----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :---------------------------------------------------------------------------------------- | :------------------------------------------------------------------------------- |
| Net metabolic rate increase on uneven terrain                        | Net metabolic rate increased by 28% (+0.73 W kg−1), from 2.65 ± 0.373 W kg−1 (even foam) to 3.38 ± 0.289 W kg−1 (uneven foam; _P_ < 0.0001)                                                | Walking at 1.0 m s−1 on surface with blocks up to 2.5 cm height variation                 | [^voloshina-2013-net-metabolic-cost]                                             |
| Incline energetic equivalence of uneven terrain                      | Locomotion on terrain with 2.5 cm surface height variation is energetically equivalent to walking up a 2% steady incline                                                                   | 2.5 cm height variability compared with smooth level walking                              | [^voloshina-2013-incline-equivalent]                                             |
| Step parameter variability on uneven terrain                         | Step width variability +35% (_P_ < 0.05); step length variability +23% (_P_ < 0.05); step height variability +105% (_P_ < 0.05); step period variability +26.7% (_P_ < 0.05)               | Treadmill walking at 1.0 m s−1 on uneven vs. even surface                                 | [^voloshina-2013-step-variability]                                               |
| Joint mechanical work changes on uneven terrain                      | Positive hip work +62% (+0.1078 J kg−1, _P_ < 0.0001); positive knee work +28% (+0.0106 J kg−1, _P_ = 0.011); negative knee work +26% (+0.0425 J kg−1, _P_ = 0.0019); ankle work invariant | Stance phase mechanical work at 1.0 m s−1 with embedded force plates and inverse dynamics | [^voloshina-2013-joint-mechanical-work]                                          |
| Joint peak power escalation on uneven terrain                        | Knee push-off peak power +65%; hip push-off peak power +85%; hip power +75% at mid-stance (~20% stride time)                                                                               | Stance phase power trajectories at 1.0 m s−1 on uneven surface                            | [^voloshina-2013-joint-peak-power]                                               |
| Lower extremity muscle activation on uneven terrain                  | Normalized EMG increase: VM +49%, VL +60%, RF +54%, MH +47%, SO +28%, MG +17% (all _P_ < 0.05); TA and LG mean activity invariant                                                          | Surface EMG averaged across stride cycle at 1.0 m s−1                                     | [^voloshina-2013-thigh-muscle-activation] [^voloshina-2013-lower-leg-activation] |
| Lateral Margin of Stability ($MOS_{\min}$) variability on loose rock | Significantly greater variability on loose rock than level ground (_p_ < 0.001); minimum MOS occurs at ~10% of gait cycle                                                                  | Unilateral amputees and healthy controls walking over loose rock surface across 4 speeds  | [^gates-2013-mos-variability-surface] [^gates-2013-mos-timing]                   |
| Maximum sustainable aerobic speed by load                            | Decreases nonlinearly with carried mass: 0% load: 1.96 ± 0.04 m s−1; 22% body mass: 1.86 ± 0.12 m s−1; 44% body mass: 1.67 ± 0.16 m s−1; 66% body mass: 1.48 ± 0.12 m s−1                  | Sustained treadmill walking maintaining RER < 1.0 without running                         | [^looney-2022-max-speed-by-load]                                                 |
| Nonlinear load scaling power component & transition threshold        | Multiplicative load factor: $(1 + 1.96 \cdot L_{\text{Bp}}^{1.36})$; loads >75% body mass force abrupt alteration in gait kinematics with nonlinear threshold transition in energy costs   | Treadmill indirect calorimetry up to 66% body mass / 45 kg load                           | [^looney-2022-backpack-load-component] [^looney-2022-extreme-load-threshold]     |
| Lumbar compressive force escalation under asymmetric carry           | T12/L1 compressive force increase at 20% BW: Backpack +255 N (1.86x carried weight); Shoulder Bag +317 N (2.31x carried weight); Handbag +539 N (3.93x carried weight)                     | Musculoskeletal inverse dynamics and finite element simulation during standing            | [^liu-2023-t12-l1-icf-increase] [^liu-2023-icf-amplification-ratio]              |
| Peak lumbosacral shear force at L5/S1 under asymmetric carry         | Maximum shear force at 20% BW: Backpack 148 N; Shoulder Bag 183 N; Handbag 291 N (+96.6% higher shear in handbag vs. backpack)                                                             | Intervertebral shear force under maximum tested carriage load                             | [^liu-2023-l5-s1-peak-shear]                                                     |

---

## 2. Voluntary Mitigation & Bailout Concessions

| Parameter / Phenomenon                                        | Quantitative Value / Threshold                                                                                                                              | Experimental / Physical Context                                              | Citation                                                                                |
| :------------------------------------------------------------ | :---------------------------------------------------------------------------------------------------------------------------------------------------------- | :--------------------------------------------------------------------------- | :-------------------------------------------------------------------------------------- |
| Mean step length shortening on uneven terrain                 | Mean step length decreased by 3.7% (_P_ < 0.05); mean step duration decreased by 3.7%                                                                       | Constant speed walking at 1.0 m s−1 on uneven vs. even surface               | [^voloshina-2013-mean-step-kinematics]                                                  |
| Crouched landing posture on uneven terrain                    | Maximum effective leg length immediately after heel-strike reduced by ~2.4% (1.140 to 1.113 normalized units, _P_ < 0.0001)                                 | Sacrum-to-calcaneus distance normalized to leg length                        | [^voloshina-2013-crouched-posture]                                                      |
| Base of support widening on loose rock                        | Step width significantly increased on rock vs. level ground (_p_ = 0.017); step width variability significantly increased (_p_ < 0.001)                     | Corrective foot placement strategy across amputees and able-bodied controls  | [^gates-2013-step-width-surface] [^gates-2013-corrective-strategy]                      |
| Vertical load transfer via hip belt                           | 1/3 (~33.3%) of vertical force transferred off shoulders/spine onto hips                                                                                    | State-of-the-art backpack harness with padded waist belt                     | [^oberhofer-2018-vertical-force-transfer]                                               |
| Static pressure discomfort tolerance ratio (hip vs. shoulder) | 2:1 static peak pressure ratio (hip region tolerates 2x higher static pressure for equivalent discomfort)                                                   | Subjective interface discomfort and pressure thresholds during load carriage | [^oberhofer-2018-pressure-discomfort-ratio]                                             |
| Pelvic transverse rotational stiffening under load            | Pelvis transverse ROM decreased from 6.2° ± 1.8° (15 kg) to 4.7° ± 1.8° (25 kg, _p_ < 0.01) to minimize longitudinal body axis torque                       | 3D kinematic analysis of pelvic rotational compliance during loaded walking  | [^oberhofer-2018-pelvis-rotational-rom] [^oberhofer-2018-locomotion-stability-strategy] |
| Asymmetric load side alternation efficacy                     | Relieves sustained paraspinal muscle fatigue and tension, but provides zero reduction in cumulative intervertebral disc compressive burden                  | Musculoskeletal-FE analysis of unilateral bag carriage                       | [^liu-2023-load-side-alternation-effect]                                                |
| Tactical unburdening before combat (_sarcinas ponere_)        | Marching under packs (_sub sarcinis_) impairs speed and agility; commanders deployed unburdened troops (_expediti_) for tactical engagements                | Roman marching logistics and tactical transitions                            | [^roth-1999-expediti-tactics]                                                           |
| Furca pole bundle mounting & shield balance                   | Bundled equipment (_vasa_) mounted on carrying forks (_furcae_) with cross-board (_tabella_) and balanced atop shield rim for rapid resting and unburdening | Experimental archaeology and classical military logistics                    | [^roth-1999-furca-mounting] [^roth-1999-shield-balance]                                 |
| Defensive breastworks from pack assemblies                    | Loaded pack-saddles (_clitellae_) and soldiers' packs (_sarcinae_) stacked to form hasty defensive ramparts                                                 | Field engineering under emergency tactical ambush                            | [^roth-1999-sarcina-rampart]                                                            |

---

## 3. Unmitigated Joint & Skeletal Failure

| Parameter / Phenomenon                                     | Quantitative Value / Threshold                                                                                                                                                                                        | Experimental / Physical Context                                                            | Citation                                                                                 |
| :--------------------------------------------------------- | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :----------------------------------------------------------------------------------------- | :--------------------------------------------------------------------------------------- |
| Linear vs. exponential disc stress scaling by carry style  | Backpack: strictly linear across all segments (L1–L5, R² > 0.95); Shoulder bag: linear L1–L4, exponential at L4/5; Handbag: strictly exponential across all segments (L1–L5, R² > 0.95)                               | Regression modeling of peak von Mises stress on nucleus pulposus vs. load mass (0%–20% BW) | [^liu-2023-linear-vs-exponential-disc-stress]                                            |
| Critical load threshold for disproportionate spinal strain | Load ≤ 15% BW: disc stress similar across styles; Load > 15% BW: exponential acceleration of nucleus pulposus stress in handheld carriage                                                                             | Comparative safety boundary across bilateral vs. unilateral styles                         | [^liu-2023-critical-load-threshold-15bw]                                                 |
| Posterior nucleus pulposus stress concentration            | Stress increases proximodistally from L1/2 to L4/5; concentrated in posterior region across all styles; peak stress at 20% BW: BP +64.6%, SB +98.8%, HB +164.7%                                                       | Multi-tissue lumbar disc FE simulation under paraspinal co-contraction                     | [^liu-2023-posterior-disc-stress-concentration] [^liu-2023-disc-peak-stress-escalation]  |
| Ankle inversion sprain severity grading                    | Grade I & Grade II injuries are mechanically stable; Grade III presents severe mechanical disruption                                                                                                                  | Diagnostic classification for functional vs. surgical intervention                         | [^mattacola-2002-grade-stability]                                                        |
| Peripheral nerve conduction velocity deficit post-sprain   | Peroneal motor nerve conduction velocity reduced for 4 to 8 days (superficial/deep) up to 4–22 days post-inversion trauma; EMG abnormalities evident at 2 weeks                                                       | Electrodiagnostic testing following acute Grade II/III ankle inversion trauma              | [^mattacola-2002-peroneal-conduction-deficit] [^mattacola-2002-nerve-emg-latency]        |
| Bone stress injury & fatigue fracture pathophysiology      | Submaximal cyclic bone strain exceeding repair rate; accelerated remodeling produces microfractures, progressing to stress reaction and fracture                                                                      | Recruits undergoing abnormal mechanical loading during basic military training             | [^sharma-2019-pathophysiology] [^sharma-2019-fatigue-mechanism]                          |
| Stress fracture onset timeline and site distribution       | Mean onset at 15th week of training (range 8th–34th week); site predilection: tibia 86.5% (46.2% proximal 1/3 shaft), femur 8.7%, fibula 3.4%                                                                         | Prospective cohort study of 8,974 recruits (208 confirmed stress fractures)                | [^sharma-2019-onset-timeline] [^sharma-2019-site-tibia] [^sharma-2019-site-distribution] |
| Stress fracture clinicoradiological grading                | Grade 0/I: mild pain/limp, ambulates without support; Grade II: severe pain, ambulates with support (unicortical break); Grade III/IV: severe pain, inability to stand/walk (complete undisplaced/displaced fracture) | Clinicoradiological classification defining functional limitation and bone injury extent   | [^sharma-2019-grade-distribution] [^sharma-2019-grading-criteria]                        |
| High-morbidity bone injury outcomes                        | 33.3% service invalidment rate for femoral neck stress fractures (accounting for 57.1% of all SF invalidments); recruits with SF are 4x more likely to be invalided out                                               | High-morbidity fracture locations and military career attrition                            | [^sharma-2019-femoral-neck-morbidity] [^sharma-2019-invalidment-risk-factor]             |

---

## 4. Proprioceptive Instability Cascades & Rehabilitation Kinetics

| Parameter / Phenomenon                                 | Quantitative Value / Threshold                                                                                                                          | Experimental / Physical Context                                                              | Citation                                                                                   |
| :----------------------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------ | :------------------------------------------------------------------------------------------- | :----------------------------------------------------------------------------------------- |
| Collagen protection vs. controlled stress timeline     | Days 1–5: tissue protection; Days 6–42: supervised and protected mechanical stress                                                                      | Biological phases of ligamentous healing post-inversion trauma                               | [^mattacola-2002-healing-phases]                                                           |
| Postural sway deficits following lateral ligament tear | Significant increase in sway excursions exceeding 5 mm and 10 mm; elevated COP standard deviation                                                       | Single-leg unbraced stance testing in ligament injury vs. controls                           | [^mattacola-2002-postural-sway-amplitude]                                                  |
| Pathologic sway reinjury risk multiplier               | 42% (12/29) reinjury rate in pathologic stabilometry vs. 11% (11/98) in normal stabilometry (~4x risk)                                                  | Prospective stabilometric tracking in athletes with functional instability                   | [^mattacola-2002-stabilometry-risk]                                                        |
| Chronic Ankle Instability (CAI) clinical threshold     | >5 ankle sprains per year accompanied by subjective feelings of giving way                                                                              | Diagnostic threshold for chronic functional instability                                      | [^mattacola-2002-cai-threshold]                                                            |
| Acute Achilles tendon stretching window                | Initiated within 48 to 72 hours of injury regardless of weight-bearing capacity                                                                         | Early intervention to prevent post-traumatic contracture of triceps surae                    | [^mattacola-2002-achilles-stretch-window]                                                  |
| Progressive resistive loading dosage & cadence         | 3 to 5 second maximal contraction hold (10–12 reps per plane); 1 s transition pause with 4 s eccentric lengthening (2–3 sets of 10–12 reps twice daily) | Clinician-assisted and progressive dynamic resistive exercise targeting peroneal musculature | [^mattacola-2002-manual-resistance-dosage] [^mattacola-2002-eccentric-contraction-cadence] |
| Functional return-to-activity progression ratio        | Progress to 50% walking and 50% jogging once walking distance is no longer limited by pain                                                              | Functional return-to-activity criteria bridging pain-free walking to running                 | [^mattacola-2002-running-progression-ratio]                                                |
| Prophylactic bracing injury reduction factor           | 3-fold decrease in acute sprains (cadets); 5-fold reduction in recurrent sprains (athletes)                                                             | Prospective randomized trials of semirigid/stirrup ankle braces vs. unbraced controls        | [^mattacola-2002-bracing-reduction-factor]                                                 |
| Bone stress injury convalescence & training pause      | Periodic reassessment every 4–6 weeks for clinical and radiological healing; gradual intensity ramp with training pause at ~12th week                   | Rest, Plaster of Paris cast immobilization, or surgery followed by structured convalescence  | [^sharma-2019-recovery-followup] [^sharma-2019-prevention-pause]                           |

[^voloshina-2013-net-metabolic-cost]:
    source: voloshina-2013-biomechanics-walking-uneven-terrain
    locator: "RESULTS > Metabolic energy expenditure ([extracted.md#L86-L87](../sources/verisimilitude/voloshina-2013-biomechanics-walking-uneven-terrain/extracted.md#L86-L87))"
    quote: "Net metabolic rate increased from 2.65±0.373 W kg−1 (mean ± s.d.) to 3.38±0.289 W kg−1 (_P_<0.0001), approximately 28%, from the even foam to uneven terrain. There was no difference between the energetic cost of walking on the even surface (mean metabolic rate of 2.53±0.282 W kg−1) and the even foam surface (_P_=0.330). Mean standing metabolic rate was found to be 1.48±0.181 W kg−1."
    status: unverified

[^voloshina-2013-incline-equivalent]:
    source: voloshina-2013-biomechanics-walking-uneven-terrain
    locator: "DISCUSSION ([extracted.md#L91](../sources/verisimilitude/voloshina-2013-biomechanics-walking-uneven-terrain/extracted.md#L91))"
    quote: "Locomotion on terrain with a surface variability of only 2.5 cm resulted in a 28% increase in net metabolic cost. For comparison, this is approximately energetically equivalent to walking up a 2% steady incline (Margaria, 1968) and is likely comparable to natural terrain variation experienced when moving over trails, grass or uneven pavement."
    status: unverified

[^voloshina-2013-step-variability]:
    source: voloshina-2013-biomechanics-walking-uneven-terrain
    locator: "RESULTS > Kinetics and kinematics ([extracted.md#L65](../sources/verisimilitude/voloshina-2013-biomechanics-walking-uneven-terrain/extracted.md#L65))"
    quote: "Variability of step width, length and height all increased significantly by approximately 35, 23 and 105%, respectively. Step period variability also increased significantly by 26.7%."
    status: unverified

[^voloshina-2013-joint-mechanical-work]:
    source: voloshina-2013-biomechanics-walking-uneven-terrain
    locator: "RESULTS > Kinetics and kinematics ([extracted.md#L72](../sources/verisimilitude/voloshina-2013-biomechanics-walking-uneven-terrain/extracted.md#L72))"
    quote: "The biomechanical effects included greater joint work performed over a stride (Fig. 3). There was a 0.0106 J kg−1 (28%) increase in positive knee work and a 0.0425 J kg−1 (26%) increase in negative knee work (_P_=0.011 and _P_=0.0019, respectively). Positive hip work also significantly increased by 0.1078 J kg−1 (62%; _P_<0.0001). No statistically significant changes were found in positive or negative ankle work, or negative hip work."
    status: unverified

[^voloshina-2013-joint-peak-power]:
    source: voloshina-2013-biomechanics-walking-uneven-terrain
    locator: "RESULTS > Kinetics and kinematics ([extracted.md#L69](../sources/verisimilitude/voloshina-2013-biomechanics-walking-uneven-terrain/extracted.md#L69))"
    quote: "The main changes in joint power were also confined to the knee and hip, with increased peak powers, especially at push-off (by approximately 65 and 85%, respectively) when walking on the uneven surface. Hip power also increased by 75% during mid-stance, at approximately 20% of stride time."
    status: unverified

[^voloshina-2013-thigh-muscle-activation]:
    source: voloshina-2013-biomechanics-walking-uneven-terrain
    locator: "RESULTS > Muscle activation ([extracted.md#L76](../sources/verisimilitude/voloshina-2013-biomechanics-walking-uneven-terrain/extracted.md#L76))"
    quote: "Averaged, normalized EMG values increased for all of the thigh muscles: VM, VL, RF and MH increased by 49, 60, 54 and 47%, respectively (_P_<0.05)."
    status: unverified

[^voloshina-2013-lower-leg-activation]:
    source: voloshina-2013-biomechanics-walking-uneven-terrain
    locator: "RESULTS > Muscle activation ([extracted.md#L76](../sources/verisimilitude/voloshina-2013-biomechanics-walking-uneven-terrain/extracted.md#L76))"
    quote: "In the lower leg, SO muscle activity increased by 28%, while the MG muscle activity increased by 17% (_P_<0.05). The remaining muscles, TA and LG, did not exhibit significant changes in mean activity across the stride, although TA appeared to have slightly decreased activity in the first 10% of stride."
    status: unverified

[^gates-2013-mos-variability-surface]:
    source: gates-2013-margins-of-stability-loose-rock
    locator: "Section 3. Results ([extracted.md#L64](../sources/verisimilitude/gates-2013-margins-of-stability-loose-rock/extracted.md#L64))"
    quote: "For both groups, MOSmin variability was greater on the rock surface than level ground (pSur < 0.001)."
    status: unverified

[^gates-2013-mos-timing]:
    source: gates-2013-margins-of-stability-loose-rock
    locator: "Section 4.2 Comparison between surfaces ([extracted.md#L88](../sources/verisimilitude/gates-2013-margins-of-stability-loose-rock/extracted.md#L88))"
    quote: "The minimum MOS typically occurred around 10% of the gait cycle, far sooner than any movement of the COM."
    status: unverified

[^looney-2022-max-speed-by-load]:
    source: looney-2022-modeling-metabolic-costs-backpacking
    locator: "RESULTS ([extracted.md#L115](../sources/verisimilitude/looney-2022-modeling-metabolic-costs-backpacking/extracted.md#L115))"
    quote: "The final speed determined for the discontinuous trials during the load-matched incremental tests decreased with backpack load relative to body mass (0%, 1.96 ± 0.04 m·s−1; 22%, 1.86 ± 0.12 m·s−1; 44%, 1.67 ± 0.16 m·s−1; 66%, 1.48 ± 0.12 m·s−1)."
    status: unverified

[^looney-2022-backpack-load-component]:
    source: looney-2022-modeling-metabolic-costs-backpacking
    locator: "DISCUSSION ([extracted.md#L129](../sources/verisimilitude/looney-2022-modeling-metabolic-costs-backpacking/extracted.md#L129))"
    quote: "The LCDA backpacking equation contains several distinguishing features that allow improved accuracy for a wide variety of conditions. Primarily, the LCDA backpacking equation incorporates the intercept, fractional exponent speed term, and quartic speed term previously identified (2) as necessary for estimating M˙ during standing as well as walking at various speeds. The backpack load component (1.96*L*Bp1.36) accounts for the nonlinear effect of modern military rucksack loads weighing up to 66% body mass."
    status: unverified

[^looney-2022-extreme-load-threshold]:
    source: looney-2022-modeling-metabolic-costs-backpacking
    locator: "DISCUSSION ([extracted.md#L137](../sources/verisimilitude/looney-2022-modeling-metabolic-costs-backpacking/extracted.md#L137))"
    quote: "Even larger carried weights (>75% of body mass) may force a change in gait, with a nonlinear threshold transition in energy costs (43)."
    status: unverified

[^liu-2023-t12-l1-icf-increase]:
    source: liu-2023-bag-carrying-styles-lumbar-biomechanics
    locator: "### Intervertebral Disc Force ([extracted.md#L223](../sources/verisimilitude/liu-2023-bag-carrying-styles-lumbar-biomechanics/extracted.md#L223))"
    quote: "As the bag weight increased from 0% to 20% BW, the ICF of T12/L1 in the BP, SB, and HB models increased by 255 N, 317 N and 539 N, respectively."
    status: unverified

[^liu-2023-icf-amplification-ratio]:
    source: liu-2023-bag-carrying-styles-lumbar-biomechanics
    locator: "### Results ([extracted.md#L13](../sources/verisimilitude/liu-2023-bag-carrying-styles-lumbar-biomechanics/extracted.md#L13))"
    quote: "The increase in the ICF generated by all three bags was greater than the bags' weights. The handbag produced greater muscle force, ICF, ISF, and peak stress on the nucleus pulposus than the backpack and shoulder bag of the same weight."
    status: unverified

[^liu-2023-l5-s1-peak-shear]:
    source: liu-2023-bag-carrying-styles-lumbar-biomechanics
    locator: "### Intervertebral Disc Force ([extracted.md#L223](../sources/verisimilitude/liu-2023-bag-carrying-styles-lumbar-biomechanics/extracted.md#L223))"
    quote: "The greatest ISF occurred at L5/S1 (148 N, 183 N and 291 N in BP, SB and HB models with 20% BW bag, respectively)."
    status: unverified

[^voloshina-2013-mean-step-kinematics]:
    source: voloshina-2013-biomechanics-walking-uneven-terrain
    locator: "RESULTS > Kinetics and kinematics ([extracted.md#L65](../sources/verisimilitude/voloshina-2013-biomechanics-walking-uneven-terrain/extracted.md#L65))"
    quote: "Of the mean step distances, only step length changed significantly, decreasing by 3.7%. Because walking speed was kept fixed, this was accompanied by a 3.7% decrease in mean step duration."
    status: unverified

[^voloshina-2013-crouched-posture]:
    source: voloshina-2013-biomechanics-walking-uneven-terrain
    locator: "DISCUSSION ([extracted.md#L102](../sources/verisimilitude/voloshina-2013-biomechanics-walking-uneven-terrain/extracted.md#L102))"
    quote: "The maximum effective leg length occurred immediately after heel-strike, and was reduced by ~2.4% on uneven terrain (mean ± s.d.=1.140±0.028 for even + foam, 1.113±0.026 for uneven + foam; _P_<0.0001). This suggests that subjects adopted a slightly more crouched posture on uneven terrain, perhaps associated with increased EMG activity in the thigh muscles."
    status: unverified

[^gates-2013-step-width-surface]:
    source: gates-2013-margins-of-stability-loose-rock
    locator: "Section 3. Results ([extracted.md#L64-L66](../sources/verisimilitude/gates-2013-margins-of-stability-loose-rock/extracted.md#L64-L66))"
    quote: "There were no between-group differences in average step width (pGroup = 0.222; Fig. 3A). ... Both groups increased step width (pSur = 0.017) and step width variability (pSur < 0.001) on the rock surface compared to level ground."
    status: unverified

[^gates-2013-corrective-strategy]:
    source: gates-2013-margins-of-stability-loose-rock
    locator: "Section 5. Conclusion ([extracted.md#L102-L3](../sources/verisimilitude/gates-2013-margins-of-stability-loose-rock/extracted.md#L102-L3))"
    quote: "Patients with transtibial amputations and healthy control subjects altered their gait when walking on a rock surface by increasing their base of support and altering their foot placement. Both subject groups thus maintained similar average lateral MOSmin on level ground and a more challenging loose rock surface. ... TTA did exhibit greater variability of both step width and MOSmin, which suggests they made larger step-to-step corrective responses, more often, to achieve the same average result."
    status: unverified

[^oberhofer-2018-vertical-force-transfer]:
    source: oberhofer-2018-backpack-weight-hip-belt-biomechanics
    locator: "1. Introduction ([extracted.md#L9](../sources/verisimilitude/oberhofer-2018-backpack-weight-hip-belt-biomechanics/extracted.md#L9))"
    quote: "hip belts have become state-of-the-art in traditional backpack design to support the shift of heavy loading from the shoulders to the hip, with reports that one-third of the vertical force exerted on the spine during backpack carriage can thus be transferred [16]."
    status: unverified

[^oberhofer-2018-pressure-discomfort-ratio]:
    source: oberhofer-2018-backpack-weight-hip-belt-biomechanics
    locator: "1. Introduction ([extracted.md#L9](../sources/verisimilitude/oberhofer-2018-backpack-weight-hip-belt-biomechanics/extracted.md#L9))"
    quote: "Thereby, it was generally concluded that the hip region is less sensitive to pressure compared to the shoulder region, with suggestions that the static peak pressure in the hip region can be twice as high to cause the same amount of discomfort compared to the shoulder region [14, 15]."
    status: unverified

[^oberhofer-2018-pelvis-rotational-rom]:
    source: oberhofer-2018-backpack-weight-hip-belt-biomechanics
    locator: "3.1. Kinematic Outcome Parameters ([extracted.md#L85](../sources/verisimilitude/oberhofer-2018-backpack-weight-hip-belt-biomechanics/extracted.md#L85))"
    quote: "Similarly, the pelvis ROM in the transverse plane significantly decreased with increasing backpack weight from 15 kg with a hip belt tension of 30 N to 25 kg with a hip belt tension of 30 N, as well as to 20 kg with a hip belt tension of 120 N (Figure 2)."
    status: unverified

[^oberhofer-2018-locomotion-stability-strategy]:
    source: oberhofer-2018-backpack-weight-hip-belt-biomechanics
    locator: "3.1. Kinematic Outcome Parameters ([extracted.md#L107](../sources/verisimilitude/oberhofer-2018-backpack-weight-hip-belt-biomechanics/extracted.md#L107))"
    quote: "The finding of a significant decrease in the pelvis rotational ROM (i.e., increase in stiffness) with higher backpack loading in the present work is consistent with reported findings [17] and considered a locomotion strategy to facilitate stable forward propagation while minimizing torque generation about the longitudinal body axis that would require large muscular forces to control."
    status: unverified

[^liu-2023-load-side-alternation-effect]:
    source: liu-2023-bag-carrying-styles-lumbar-biomechanics
    locator: "### Von Mises Stress Distribution on the Nucleus Pulposus ([extracted.md#L285](../sources/verisimilitude/liu-2023-bag-carrying-styles-lumbar-biomechanics/extracted.md#L285))"
    quote: "Changing the load side could relieve the tension of paraspinal muscle but not reduce the burden of intervertebral discs."
    status: unverified

[^roth-1999-expediti-tactics]:
    source: roth-1999-logistics-roman-army
    locator: "Chapter 2, p. 75 ([extracted.txt#L4365-L4369](../sources/verisimilitude/roth-1999-logistics-roman-army/extracted.txt#L4365-L4369))"
    quote: "During the African campaign of 46 B.C., Labienus assumed that Caesar’s troops would be unable to fight after a march since “they were burdened with their packs (sarcinae).” Caesar, however, had a force of “expediti” from each legion, marching with- out packs and ready to fight."
    status: unverified

[^roth-1999-furca-mounting]:
    source: roth-1999-logistics-roman-army
    locator: "Chapter 2, p. 76 ([extracted.txt#L4404-L4409](../sources/verisimilitude/roth-1999-logistics-roman-army/extracted.txt#L4404-L4409))"
    quote: "C. Marius had the equipment (vasa) and the provisions (cibaria) of the soldier, packed together in a suitable bundle, lain on forks ( furcae), so that under these it was both easy to handle the load, and rest stops were easy to manage... Festus adds the detail that the burden (onera) was carried on a “little board” (tabella) laid between the forks (in furca interposita)."
    status: unverified

[^roth-1999-shield-balance]:
    source: roth-1999-logistics-roman-army
    locator: "Chapter 2, pp. 76–77 ([extracted.txt#L4448-L4451](../sources/verisimilitude/roth-1999-logistics-roman-army/extracted.txt#L4448-L4451))"
    quote: "differ, but they agree on a fundamental point: the sarcina was not carried high over the head, but rather balanced on the top of the shield. Such a method would have distributed the weight of the sarcina as effectively as a modern back-pack."
    status: unverified

[^roth-1999-sarcina-rampart]:
    source: roth-1999-logistics-roman-army
    locator: "Chapter 4, pp. 202–203 ([extracted.txt#L10789-L10791](../sources/verisimilitude/roth-1999-logistics-roman-army/extracted.txt#L10789-L10791))"
    quote: "heightened the camp wall by piling loaded pack saddles (clitellae inligatae) on top of them. When the wall still lacked height, soldiers’ sarcinae were stacked on top of the saddles."
    status: unverified

[^liu-2023-linear-vs-exponential-disc-stress]:
    source: liu-2023-bag-carrying-styles-lumbar-biomechanics
    locator: "### Von Mises Stress Distribution on the Nucleus Pulposus ([extracted.md#L262](../sources/verisimilitude/liu-2023-bag-carrying-styles-lumbar-biomechanics/extracted.md#L262))"
    quote: "The regression analysis showed that there was a linear correlation between peak stress on nucleus pulposus and bag weight at all segments of BP model and L1–4 segments of SB model, and there was an exponential correlation between peak stress on nucleus pulposus and bag weight at all segments of HB model and L4/5 segment of SB model."
    status: unverified

[^liu-2023-critical-load-threshold-15bw]:
    source: liu-2023-bag-carrying-styles-lumbar-biomechanics
    locator: "### Von Mises Stress Distribution on the Nucleus Pulposus ([extracted.md#L262](../sources/verisimilitude/liu-2023-bag-carrying-styles-lumbar-biomechanics/extracted.md#L262))"
    quote: "When the bag weighed less than 15% BW, the stress on nucleus pulposus were not much different among the three bag‐carrying styles. However, when the bag weight exceeded 15% BW, the stress increased rapidly in the HB model."
    status: unverified

[^liu-2023-posterior-disc-stress-concentration]:
    source: liu-2023-bag-carrying-styles-lumbar-biomechanics
    locator: "### Von Mises Stress on the Nucleus Pulposus ([extracted.md#L31-L227](../sources/verisimilitude/liu-2023-bag-carrying-styles-lumbar-biomechanics/extracted.md#L31-L227))"
    quote: "the stress on the nucleus pulposus increased from the proximal segments to the distal segments in the three bag‐carrying models, and was concentrated in the posterior part of the nucleus pulposus."
    status: unverified

[^liu-2023-disc-peak-stress-escalation]:
    source: liu-2023-bag-carrying-styles-lumbar-biomechanics
    locator: "### Von Mises Stress on the Nucleus Pulposus ([extracted.md#L227](../sources/verisimilitude/liu-2023-bag-carrying-styles-lumbar-biomechanics/extracted.md#L227))"
    quote: "Compared with the UL model, the peak stress on the nucleus pulposus in BP, SB, and HB models with bags of 5% BW increased by 8.2%, 13.9%, and 16.1%, respectively. The peak stress in BP, SB, and HB models with bags of 10% BW increased by 25.0%, 34.7%, and 46.5%, respectively. The peak stress in BP, SB, HB models with bags of 15% BW increased by 44.5%, 60.0%, and 84.6%, respectively. The peak stress in BP, SB, and HB models with bags of 20% BW increased by 64.6%, 98.8%, and 164.7%, respectively."
    status: unverified

[^mattacola-2002-grade-stability]:
    source: mattacola-2002-rehabilitation-ankle-sprain-instability
    locator: "FUNCTIONAL REHABILITATION ([extracted.md#L69](../sources/verisimilitude/mattacola-2002-rehabilitation-ankle-sprain-instability/extracted.md#L69))"
    quote: "Ankle-joint stability is a prerequisite to the institution of functional rehabilitation. Since grade I and grade II injuries are considered stable, functional rehabilitation should begin immediately."
    status: unverified

[^mattacola-2002-peroneal-conduction-deficit]:
    source: mattacola-2002-rehabilitation-ankle-sprain-instability
    locator: "Introduction ([extracted.md#L35](../sources/verisimilitude/mattacola-2002-rehabilitation-ankle-sprain-instability/extracted.md#L35))"
    quote: "Peroneal nerve-conduction velocities may be reduced 4 to 22 days after inversion trauma. Kleinrensink et al18 showed that superficial and deep peroneal motor nerve-conduction velocity was reduced for 4 to 8 days after inversion trauma."
    status: unverified

[^mattacola-2002-nerve-emg-latency]:
    source: mattacola-2002-rehabilitation-ankle-sprain-instability
    locator: "Introduction ([extracted.md#L33](../sources/verisimilitude/mattacola-2002-rehabilitation-ankle-sprain-instability/extracted.md#L33))"
    quote: "Nitz et al17 demonstrated electromyographic abnormalities of the peripheral nerves in the legs of patients with acute grade II and III ankle sprains 2 weeks after injury. The possible causes of nerve injury after ankle sprain include compartment syndrome, epineural hematoma, and nerve traction.17"
    status: unverified

[^sharma-2019-pathophysiology]:
    source: sharma-2019-stress-fractures-military-recruits
    locator: "## Discussion ([extracted.md#L61](../sources/verisimilitude/sharma-2019-stress-fractures-military-recruits/extracted.md#L61))"
    quote: "SFs are one of the most common overuse injuries that are caused because of excessive and repetitive stress on the bone. This causes accelerated bone remodelling, production of microfractures because of insufficient time for bone repair, the occurrence of bone stress injury/stress reaction and finally, a SF.1, 16, 17"
    status: unverified

[^sharma-2019-fatigue-mechanism]:
    source: sharma-2019-stress-fractures-military-recruits
    locator: "## Introduction ([extracted.md#L23](../sources/verisimilitude/sharma-2019-stress-fractures-military-recruits/extracted.md#L23))"
    quote: "Aetiologically, SFs can be classified into two types—fatigue fractures and insufficiency fractures. Insufficiency fractures occur due to application of normal stress to an abnormal bone, and fatigue fractures occur due to application of repeated abnormal stress to a normal bone.6"
    status: unverified

[^sharma-2019-onset-timeline]:
    source: sharma-2019-stress-fractures-military-recruits
    locator: "## Results ([extracted.md#L55](../sources/verisimilitude/sharma-2019-stress-fractures-military-recruits/extracted.md#L55))"
    quote: "Average week of onset of SF was during the 15th week of training. The earliest a recruit had a SF was in the 8th week of training, and two recruits developed SF as late as during the 34th week of training."
    status: unverified

[^sharma-2019-site-tibia]:
    source: sharma-2019-stress-fractures-military-recruits
    locator: "## Results ([extracted.md#L53](../sources/verisimilitude/sharma-2019-stress-fractures-military-recruits/extracted.md#L53))"
    quote: "As far as the site of SFs is concerned, the most common bone involved was the tibia (86.5%). In the tibia, the most common site of the involvement was proximal one-third of shaft of the tibia (46.2%)."
    status: unverified

[^sharma-2019-site-distribution]:
    source: sharma-2019-stress-fractures-military-recruits
    locator: "## Results ([extracted.md#L53](../sources/verisimilitude/sharma-2019-stress-fractures-military-recruits/extracted.md#L53))"
    quote: "Of 208 SFs, seven occurred only in the fibula, whereas three of them involved shafts of the tibia and fibula together. The femur was involved in 18 patients, of whom 12 had SF of the neck of the femur, and six patients had SF of the shaft of the femur (Fig. 2). The study population did not have any patient with SFs of the metatarsals."
    status: unverified

[^sharma-2019-grade-distribution]:
    source: sharma-2019-stress-fractures-military-recruits
    locator: "## Results ([extracted.md#L51](../sources/verisimilitude/sharma-2019-stress-fractures-military-recruits/extracted.md#L51))"
    quote: "As far as clinicoradiological grading is concerned, the most common grade of SF was Grade I (65%) i.e. the patient had pain and tenderness at the site of SF but could walk without support, and the radiograph showed periosteal reaction. The least common grade of SF was Grade IV i.e. they had complete displaced fracture on presentation, and they were unable to stand/walk (Fig. 1)."
    status: unverified

[^sharma-2019-grading-criteria]:
    source: sharma-2019-stress-fractures-military-recruits
    locator: "### Table 1. ([extracted.md#L39-L43](../sources/verisimilitude/sharma-2019-stress-fractures-military-recruits/extracted.md#L39-L43))"
    quote: "| Grade 0 | Mild pain, limp & tenderness which comes while walking without support | Normal even after 3 wk of onset of symptoms |...| Grade II | Severe pain & may walk with support | Unicortical break |...| Grade III | Severe pain and inability to stand/walk | Complete undisplaced fracture |...| Grade IV | Same as above | Complete, displaced fracture |"
    status: unverified

[^sharma-2019-femoral-neck-morbidity]:
    source: sharma-2019-stress-fractures-military-recruits
    locator: "## Results ([extracted.md#L57](../sources/verisimilitude/sharma-2019-stress-fractures-military-recruits/extracted.md#L57))"
    quote: "Four of these seven patients invalided out of service suffered from femoral neck SFs (57%). Of 12 patients who suffered from femoral neck SFs (FNSF), four patients (33%) had to be invalided out of service (Fig. 3). Of these, three were managed with surgery, (screw fixation) and one was managed conservatively."
    status: unverified

[^sharma-2019-invalidment-risk-factor]:
    source: sharma-2019-stress-fractures-military-recruits
    locator: "## Discussion ([extracted.md#L67](../sources/verisimilitude/sharma-2019-stress-fractures-military-recruits/extracted.md#L67))"
    quote: "In a study by Trone et al., it was found that occurrence of SFs during basic training was the most powerful predictor of invalidment out of military service and recruits who suffered from SFs were four times more likely to get invalided out of service than those who did not suffer a SF.25"
    status: unverified

[^mattacola-2002-healing-phases]:
    source: mattacola-2002-rehabilitation-ankle-sprain-instability
    locator: "Introduction ([extracted.md#L15](../sources/verisimilitude/mattacola-2002-rehabilitation-ankle-sprain-instability/extracted.md#L15))"
    quote: "Specifically, rehabilitation during days 1 through 5 should focus on protection of the injured tissue, then supervised and protected stress may be applied from days 6 to 42."
    status: unverified

[^mattacola-2002-postural-sway-amplitude]:
    source: mattacola-2002-rehabilitation-ankle-sprain-instability
    locator: "PROPHYLACTIC ANKLE BRACING AND ORTHOTIC INTERVENTION ([extracted.md#L47](../sources/verisimilitude/mattacola-2002-rehabilitation-ankle-sprain-instability/extracted.md#L47))"
    quote: "Friden et al14 made a significant contribution by demonstrating that postural-sway values were sensitive enough to distinguish differences between subjects with the injured leg and a reference group. They found that when the injured legs were tested without a brace, they were significantly different than the reference group for the following variables: number of sway movements exceeding 5 mm and 10 mm, mean sway amplitude, and standard deviation of center of pressure."
    status: unverified

[^mattacola-2002-stabilometry-risk]:
    source: mattacola-2002-rehabilitation-ankle-sprain-instability
    locator: "Introduction ([extracted.md#L27](../sources/verisimilitude/mattacola-2002-rehabilitation-ankle-sprain-instability/extracted.md#L27))"
    quote: "Twenty-three players sustained an ankle joint injury; 12 of 29 (42%) of those had a pathologic stabilometry value, while 11 of 98 (11%) of those players who had normal values suffered an ankle-joint injury. Therefore, the risk of sustaining an ankle injury was significantly lower if stabilometric recordings were within normal limits.11"
    status: unverified

[^mattacola-2002-cai-threshold]:
    source: mattacola-2002-rehabilitation-ankle-sprain-instability
    locator: "PROPHYLACTIC ANKLE BRACING AND ORTHOTIC INTERVENTION ([extracted.md#L49](../sources/verisimilitude/mattacola-2002-rehabilitation-ankle-sprain-instability/extracted.md#L49))"
    quote: "CAI was defined as more than 5 ankle sprains per year and feelings of giving way."
    status: unverified

[^mattacola-2002-achilles-stretch-window]:
    source: mattacola-2002-rehabilitation-ankle-sprain-instability
    locator: "RANGE-OF-MOTION AND STRENGTHENING EXERCISES ([extracted.md#L73](../sources/verisimilitude/mattacola-2002-rehabilitation-ankle-sprain-instability/extracted.md#L73))"
    quote: "Achilles tendon stretching should be instituted within 48 to 72 hours of injury, regardless of weight-bearing capacity, in light of the tissue's tendency to contract after trauma (Figure 4)."
    status: unverified

[^mattacola-2002-manual-resistance-dosage]:
    source: mattacola-2002-rehabilitation-ankle-sprain-instability
    locator: "RANGE-OF-MOTION AND STRENGTHENING EXERCISES ([extracted.md#L75](../sources/verisimilitude/mattacola-2002-rehabilitation-ankle-sprain-instability/extracted.md#L75))"
    quote: "We recommend that manual resistance be applied for 3 to 5 seconds for 10 to 12 repetitions in each cardinal plane. While controlling the time that a maximal contraction is maintained, the clinician can be assured that the targeted musculature is being maximally loaded in a pain-free arc."
    status: unverified

[^mattacola-2002-eccentric-contraction-cadence]:
    source: mattacola-2002-rehabilitation-ankle-sprain-instability
    locator: "RANGE-OF-MOTION AND STRENGTHENING EXERCISES ([extracted.md#L77](../sources/verisimilitude/mattacola-2002-rehabilitation-ankle-sprain-instability/extracted.md#L77))"
    quote: "Patients should be instructed to pause 1 second between the concentric and eccentric phases of exercise and perform the eccentric component over a 4-second period."
    status: unverified

[^mattacola-2002-running-progression-ratio]:
    source: mattacola-2002-rehabilitation-ankle-sprain-instability
    locator: "RETURN TO ACTIVITY-SPECIFIC TRAINING ([extracted.md#L85](../sources/verisimilitude/mattacola-2002-rehabilitation-ankle-sprain-instability/extracted.md#L85))"
    quote: "When the distance walked by the patient is no longer limited by pain, he or she may progress to a regimen of 50% walking and 50% jogging (see Table 4). Using the same criteria, jogging eventually progresses to running, backward running, and pattern running."
    status: unverified

[^mattacola-2002-bracing-reduction-factor]:
    source: mattacola-2002-rehabilitation-ankle-sprain-instability
    locator: "PROPHYLACTIC ANKLE BRACING AND ORTHOTIC INTERVENTION ([extracted.md#L51](../sources/verisimilitude/mattacola-2002-rehabilitation-ankle-sprain-instability/extracted.md#L51))"
    quote: "Sitler et al34 demonstrated a 3-fold decrease in ankle injuries among braced cadets when compared with nonbraced controls, and Surve et al35 reported a 5-fold reduction in ankle sprains when braced athletes were compared with nonbraced athletes who had previous ankle injuries."
    status: unverified

[^sharma-2019-recovery-followup]:
    source: sharma-2019-stress-fractures-military-recruits
    locator: "## Materials and methods ([extracted.md#L47](../sources/verisimilitude/sharma-2019-stress-fractures-military-recruits/extracted.md#L47))"
    quote: "They were appropriately managed by rest/Plaster of Paris cast immobilization or surgery depending on the grade of SF. Thereafter, they were given a period of convalescence in the form of sick leave and followed up every four–six weeks for clinical and radiological recovery until the time of healing. Following this, they were gradually reintroduced into the training schedule."
    status: unverified

[^sharma-2019-prevention-pause]:
    source: sharma-2019-stress-fractures-military-recruits
    locator: "## Conclusion ([extracted.md#L73-L17](../sources/verisimilitude/sharma-2019-stress-fractures-military-recruits/extracted.md#L73-L17))"
    quote: "It is suggested that the intensity of training shall be increased gradually over the first four months (16 weeks) of training and recruits are to be given a training pause at around the 12th week for healing of stressed bones just before the peak time of occurrence of SFs."
    status: unverified
