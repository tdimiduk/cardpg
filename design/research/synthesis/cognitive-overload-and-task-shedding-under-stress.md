---
title: "Cognitive Overload, Task Shedding, and Error Breakdown Under Stress"
doc_type: "synthesis"
track: "verisimilitude"
origin: "Gemini 3.8 Flash (Antigravity)"
epistemic_status:
  confidence: "high"
  audited_by: "Gemini 3.8 Flash (empirical_synthesizer)"
  vetted_by_human: false
  vetting_notes: "Vault-bound empirical synthesis integrating 9 vaulted sources on Easterbrook attentional narrowing, Sperandio ATC strategy shifts, Raby & Wickens hierarchical task shedding, Breton C-OODA/RPD decision loops, HFACS unsafe acts error taxonomy, 75-year vigilance decrement kinetics, continuous combat sleep deprivation throughput loss, chronic sleep restriction dose-response, load carriage cognitive dual-task conflict, and cold exposure executive dysfunction."
related_files:
  - "design/research/synthesis/action-failure-modes-and-error-mechanisms.md"
  - "design/research/synthesis/crisis-agency-and-sacrifice-tradeoffs.md"
  - "design/research/synthesis/action-duration-and-perceptual-present.md"
  - "design/research/synthesis/consequences-combat.md"
  - "design/research/synthesis/consequences-exploration.md"
vault_sources:
  - "design/research/sources/verisimilitude/staal-2004-stress-cognition-human-performance"
  - "design/research/sources/verisimilitude/breton-2005-c-ooda-cognitive-decision-loop"
  - "design/research/sources/verisimilitude/shappell-2000-hfacs-human-error"
  - "design/research/sources/verisimilitude/klein-2025-vigilance-decrement-75-years"
  - "design/research/sources/verisimilitude/esteban-2019-vigilance-decrement-review"
  - "design/research/sources/verisimilitude/drain-2023-cognitive-performance-load-carriage"
  - "design/research/sources/verisimilitude/cmnr-1994-food-components-performance"
  - "design/research/sources/verisimilitude/banks-2007-sleep-restriction-recovery"
  - "design/research/sources/verisimilitude/taylor-2021-cold-exposure-cognitive-performance"
---

# Cognitive Overload, Task Shedding, and Error Breakdown Under Stress

This synthesis establishes the empirical boundaries governing human cognitive capacity, intentional load-shedding concessions, and involuntary error breakdown under acute time pressure, continuous mental workload, sleep debt, physical carriage strain, and environmental cold stress.

---

## 1. Acute Time Pressure, Fatigue & Environmental Stressors on Cognition

| Parameter / Phenomenon                                         | Quantitative Value / Threshold                                                                                                                                                                                                                  | Experimental / Physical Context                                                                                                                                 | Citation                                      |
| :------------------------------------------------------------- | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :-------------------------------------------------------------------------------------------------------------------------------------------------------------- | :-------------------------------------------- |
| Time-stress ratio and cognitive overload                       | Ratio of time available to time required $T_{\text{available}} / T_{\text{required}} < 1.0$; constrains decision-maker to act quickly, neglects relevant information, processes incorrect/irrelevant cues, and reduces decision quality         | Dynamic operational environments with internally or externally imposed time urgency                                                                             | [^breton-2005-time-stress-ratio]              |
| Operational time expiration and loop truncation                | Total available time elapses before completing analytical decision cycle; downstream evaluation bypassed, forcing decision-maker to act on incomplete processing "at the best of his knowledge"                                                 | High-stress command-and-control environments where operational tempo exceeds decision cycle duration                                                            | [^breton-2005-loop-truncation]                |
| Time-pressure heuristic simplification                         | 7-second decision deadline causes heuristic simplification, relying on gross proxy metric (larger sum) instead of calculating means despite inaccuracies                                                                                        | Numerical judgment task comparing means of two number sets under severe time pressure                                                                           | [^staal-2004-rothstein-time-simplification]   |
| Peripheral cue exclusion under physiological stress            | Overestimation of central object size relative to controls due to failure to incorporate peripheral foreground cues (shadow, texture, position); replicated via stimulants (epinephrine, methamphetamine), reversed via sedatives (amobarbital) | Visual size judgments under physiological stress (amyl nitrite, ice-water immersion) and pharmacological manipulation                                           | [^staal-2004-callaway-dembo-tunneling]        |
| Heavy load carriage cognitive impairment thresholds            | Carried mass $\ge 40\text{ kg}$: significant vigilance decrement (reduced accuracy and decreased sensitivity) and auditory Go/No-Go declines; carried mass $\ge 61\text{ kg}$: impaired target detection and memory recall                      | Benchmark operational literature for dismounted combatants under concurrent dual-task physical and cognitive demands                                            | [^drain-2023-heavy-load-cognitive-thresholds] |
| Dual-task neural resource competition                          | Complex physical locomotion and cognitive processing compete for shared central neural resources; dual-task conditions (e.g., running combined with word recall) impair performance relative to single-task baselines                           | Neurocognitive model of shared processing capacity between physical task demands and executive cognitive operations                                             | [^drain-2023-dual-task-neural-competition]    |
| Dual-task carried mass conflict scaling                        | Increasing carried load mass directly escalates conflict between physical and cognitive task execution, amplifying the physical carriage task's disruptive impact on behavioral cognitive performance                                           | Comparative evaluation across 20.94 kg, 26.12 kg, 33.28 kg, and 43.37 kg loaded marching                                                                        | [^drain-2023-dual-task-mass-scaling]          |
| Cognitive degradation prior to accidental hypothermia          | Impairment in 15 of 18 experimental settings (83.3%) before accidental hypothermia is established (core body temperature maintained >35.0 °C)                                                                                                   | Systematic review of 18 simulated acute cold exposure studies (8 climate chamber air, 10 water immersion) in healthy adults                                     | [^taylor-2021-pre-hypothermia-impairment]     |
| Mild hypothermia clinical delirium threshold                   | Core body temperature ($T_{\text{co}}$) between 32–35 °C (<35 °C threshold) induces transient organic brain syndrome (delirium)                                                                                                                 | Thermoregulatory heat production failure to defend normal 37 °C core body temperature                                                                           | [^taylor-2021-mild-hypothermia-threshold]     |
| Environmental exposure modality disparity (water vs. air)      | Impairment in 9 of 10 (90%) cold water immersion studies (clear $T_{\text{co}}$ and $T_{\text{sk}}$ drop) vs. 6 of 8 (75%) cold air studies (pronounced $T_{\text{sk}}$ drop without significant $T_{\text{co}}$ alteration)                    | Convective thermal transfer disparity between cold air environments (−10 °C to 10 °C) and cold water immersion (4.7 °C to 15 °C) across 18 laboratory protocols | [^taylor-2021-air-vs-water-modality]          |
| Cognitive throughput decline rate under continuous wakefulness | 25% decline in useful mental work per successive 24 h awake                                                                                                                                                                                     | Computer-based cognitive throughput battery (speed × accuracy) across 72 h total sleep deprivation in healthy adult volunteers                                  | [^cmnr-1994-useful-mental-work-decline]       |

---

## 2. Adaptive Cognitive Concessions & Strategic Load-Shedding (The Bailout Menu)

| Parameter / Phenomenon                                     | Quantitative Value / Threshold                                                                                                                                                                                                                              | Experimental / Physical Context                                                                                     | Citation                                          |
| :--------------------------------------------------------- | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :------------------------------------------------------------------------------------------------------------------ | :------------------------------------------------ |
| Strategy shifting and variable reduction under workload    | Shift from direct approach (multi-variable: performance data, flight levels, geographical positions) to standard approach (single variable: flight levels alone), trading precision for cognitive economy                                                   | Air traffic control operations under escalating traffic load                                                        | [^staal-2004-sperandio-atc-strategy-shift]        |
| Hierarchical task-shedding sequence                        | 3-tier sequential shedding order: 1) "can do" dropped first, 2) "should do" dropped second, 3) "must do" (critical flight tasks) dropped last                                                                                                               | Aeronautical decision-making and cockpit workload regulation under task saturation and stress                       | [^staal-2004-raby-wickens-load-shedding]          |
| RPD operational decision hierarchy                         | 3 operational levels of cognitive adaptation: Level 1 (Simple Match), Level 2 (Diagnosis), and Level 3 (Evaluation of Course of Action)                                                                                                                     | Cognitive adaptation hierarchy under time stress across varying levels of situation familiarity and task complexity | [^breton-2005-rpd-levels]                         |
| RPD Level 1 Simple Match bypass                            | Direct recognition-action pairing; Decide phase is bypassed or skipped; feature perception directly activates validated mental models; automatic and effortless execution requiring minimal mental workload                                                 | Simple, straightforward situations where crucial cues, goals, and standard responses are immediately identified     | [^breton-2005-simple-match]                       |
| Serial evaluation vs. multi-alternative comparison         | Elimination of multi-attribute weighting matrices; zero parallel comparative choice amongst alternative sets. Evaluates a single course of action independently via forward mental visualization from the first attempt                                     | Naturalistic time-pressured decision-making contrasting traditional rational choice theory                          | [^breton-2005-serial-evaluation]                  |
| Sub-threshold action selection (satisficing truncation)    | Selection of degraded / lesser-confidence actions: when action execution is mandatory and available time has expired or further iterations are useless, the threshold shifts from an optimistic story prognostic to satisficing with sub-optimal confidence | Dynamic operational environments with strict forcing functions preventing further analytical iteration              | [^breton-2005-satisficing-truncation]             |
| Sensory modality disparity under physical carriage demands | Auditory cognitive processing remains resilient under heavy load carriage because auditory listening imposes zero postural neck-extension demand, avoiding the biomechanical conflict inherent in visual display monitoring                                 | Modality comparison between screen-projected visual tasks and headphone auditory tasks during loaded marching       | [^drain-2023-sensory-modality-postural-disparity] |
| Continuous vigil reaction time inflation & pause recovery  | Detection RT increases over 40–50 min vigils; 30 s interruptions every 5 min markedly attenuate detection loss and RT inflation                                                                                                                             | Visual monitoring and dual-task light flash detection                                                               | [^klein-2025-rt-interruption-recovery]            |
| Vigilance performance restoration via rest breaks          | Resting break during a period of continuous monitoring is an effective countermeasure for restoring the performance in auditory and visual vigilance tasks                                                                                                  | Continuous auditory and visual monitoring vigilance tasks                                                           | [^esteban-2019-rest-break-restoration]            |
| Knowledge of results feedback on hit and false alarm rates | Complete feedback (specifically Hit and False Alarm rates) maintains sustained attention, producing high proportion of correct detections and suppressing false alarm rates                                                                                 | Target detection monitoring tasks with complete feedback                                                            | [^esteban-2019-feedback-fa-rates]                 |

---

## 3. Involuntary Breakdown Modes, Attentional Tunneling & Human Error

| Parameter / Phenomenon                                        | Quantitative Value / Threshold                                                                                                                                                                                                                 | Experimental / Physical Context                                                                                          | Citation                                              |
| :------------------------------------------------------------ | :--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :----------------------------------------------------------------------------------------------------------------------- | :---------------------------------------------------- |
| Easterbrook attentional narrowing under arousal               | Restriction of attended cue range; reduction in cue utilization and perceptive field under stress                                                                                                                                              | Synthesis of drive, arousal, and cue utilization across operational/laboratory tasks                                     | [^staal-2004-easterbrook-tunneling]                   |
| Perceptual field constriction under threat (Kohn 1954)        | Perceptual field constricted to most threatening elements or direct behavioral drivers; recall selective for main features over peripheral details                                                                                             | Threat of electric shock during social-perception and story comprehension/recall tasks                                   | [^staal-2004-kohn-perceptual-narrowing]               |
| Cyclical appraisal-performance decrement (Kohn 1954)          | Self-amplifying feedback loop: perceived performance decrement escalates emotional intensity, further reducing performance efficiency                                                                                                          | Cognitive appraisal dynamics under electric shock threat                                                                 | [^staal-2004-kohn-appraisal-cycle]                    |
| Operational danger attentional tunneling (Baddeley 1972)      | Narrowed attentional breadth focused strictly on primary/salient aspects; impairment mediated/mitigated by operational experience via anxiety inhibition                                                                                       | Real-world operational underwater diving in hazardous environments                                                       | [^staal-2004-baddeley-danger-attention]               |
| Hypervigilance and frantic search breakdown                   | Disorganized, haphazard attentional processing; frantic visual/cognitive search; rapid attentional shifting; severe reduction in number and quality of alternatives evaluated                                                                  | Judgment and decision making under acute stress (noise, fatigue, threat)                                                 | [^staal-2004-hypervigilance-frantic-search]           |
| Strategy rigidity and perseverative recursion                 | Recursive cycling through previously sampled options regardless of outcome failure; perseverative adherence to well-learned legacy routines after utility ceases                                                                               | High-stress decision making under cognitive overload                                                                     | [^staal-2004-strategy-rigidity-recursion]             |
| Task-shedding breakdown under severe stress                   | Degradation from orderly, systematic paring of non-essential tasks to unorganized, less-reasoned shedding as stress/workload reaches dramatic levels                                                                                           | Resource management under escalating stress and task saturation                                                          | [^staal-2004-unorganized-shedding-breakdown]          |
| Skill-based attention failures                                | Breakdown in visual scan patterns, task fixation, inadvertent activation of controls, and misordering of steps during automatized behavior                                                                                                     | Inflight troubleshooting distraction (e.g., warning light) leading to fatal controlled flight into terrain               | [^shappell-2000-attention-failures]                   |
| Skill-based memory failures                                   | Omitted checklist items, place losing, and forgotten intentions under emergency stress and routine flight operations                                                                                                                           | Inflight emergency procedural execution and landing configuration gaffes                                                 | [^shappell-2000-memory-failures]                      |
| Skill-based technique errors                                  | Divergent maneuvering styles (smooth vs. rough/darting) among identically qualified aircrew; sets up specific failure modes rooted in innate ability, aptitude, and personality                                                                | Advanced flight maneuvers, aerodynamic transitions, and emergency recovery dynamics                                      | [^shappell-2000-technique-errors]                     |
| Decision errors: general taxonomy ("honest mistakes")         | Intentional behavior proceeding as intended, yet the plan proves inadequate or inappropriate                                                                                                                                                   | Post-flight operational evaluation across procedural, choice, and problem-solving contexts                               | [^shappell-2000-decision-errors]                      |
| Procedural decision errors (rule-based mistakes)              | Structured "if X, then do Y" failures; misdiagnosis of situation and application of wrong procedure under time-critical emergencies                                                                                                            | Highly structured operational phases and time-critical flight emergencies (e.g., engine malfunction on takeoff)          | [^shappell-2000-procedural-decision-errors]           |
| Perceptual errors: visual illusions                           | Brain "fills in the gaps" in visually impoverished environments (night/weather); "black-hole" illusion produces false perception of excessive altitude over dark featureless terrain                                                           | Night approaches over dark terrain or water leading to controlled flight into terrain                                    | [^shappell-2000-visual-illusions]                     |
| Perceptual errors: spatial disorientation                     | Vestibular system makes "best guess" when visual horizon cues are absent at night or in adverse weather, causing decisions based on faulty spatial orientation                                                                                 | Flight in instrument meteorological conditions (IMC) or featureless night regimes                                        | [^shappell-2000-spatial-disorientation]               |
| Complex mental adaptation collapse vs. physical endurance     | Severe degradation in understanding, dynamic planning, and novel adaptation; 0% degradation in simple psychomotor performance and physical strength/endurance                                                                                  | Sustained wakefulness operational and laboratory stress testing                                                          | [^cmnr-1994-complex-adaptation-vs-physical-endurance] |
| Marksmanship differential: fixed targets vs. pop-up targets   | 0% degradation (tight shot clustering) at fixed targets after 90 h wakefulness; drops below 10% of baseline when shooting unpredictable pop-up targets                                                                                         | Live firing range marksmanship testing after 90 h continuous sleep deprivation                                           | [^cmnr-1994-marksmanship-fixed-vs-popup]              |
| Artillery FDC differential: calculations vs. situational map  | 0% impairment in ballistic computation (range, bearing, elevation, charge) across 36 h; total cessation of situation map updating and target preplanning at ~24 h, causing loss of situational grasp                                           | 36 h continuous simulated artillery fire direction center (FDC) team operations                                          | [^cmnr-1994-fdc-computations-vs-situational-map]      |
| Mounted combat differential: gunnery vs. tactical orientation | Reticle laying and trigger engagement intact; complete loss of orientation and spatial situational grasp ("where front was") after 48+ h continuous operations, resulting in friendly fire                                                     | After-action debriefings of night friendly fire engagement among Bradley fighting vehicles during Operation Desert Storm | [^cmnr-1994-tactical-orientation-loss]                |
| Cold distraction mechanism (omission vs. execution errors)    | Cold discomfort deviates central attentional resources away from primary tasks, manifesting as missing signals (omission errors) and reaction time slowing rather than rapid execution errors                                                  | Cognitive vigilance and choice reaction time performance under cold discomfort and shivering strain                      | [^taylor-2021-distraction-mechanism]                  |
| Post-immersion recovery and afterdrop impairment              | Selective attention and cognitive inhibition (Stroop test) performance unaffected during cold water immersion, but significantly degraded during post-immersion recovery; impairment correlated with metabolic rate elevation during afterdrop | Lower-body water immersion at 13 ± 1 °C for 60 min followed by rewarming recovery                                        | [^taylor-2021-post-immersion-recovery-afterdrop]      |

---

## 4. Vigilance Decrement, Sleep Debt Kinetics & Recovery Windows

| Parameter / Phenomenon                                            | Quantitative Value / Threshold                                                                                                                                                                                        | Experimental / Physical Context                                                                                  | Citation                                                       |
| :---------------------------------------------------------------- | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :--------------------------------------------------------------------------------------------------------------- | :------------------------------------------------------------- |
| Vigilance decrement onset latency                                 | Robust performance decline manifests within 30 min (first half hour); eliminated by rest pauses, salient interruptions, or feedback                                                                                   | Prolonged visual search (Mackworth Clock) and auditory target monitoring vigils                                  | [^klein-2025-decrement-onset]                                  |
| Attentional lapse threshold & detection window                    | Attentional lapses defined as RT $\ge 500\text{ ms}$; decrements detectable in sessions $\le 10\text{ min}$ (and as brief as 3 min under sleep loss)                                                                  | Psychomotor Vigilance Task (PVT) visual reaction time monitoring                                                 | [^klein-2025-pvt-lapse-threshold]                              |
| Perceptual sensitivity decrement magnitude vs. criterion drift    | Statistically significant sensitivity ($d'$) declines average ~20%, but standard vigils are dominated by progressively stricter decision criteria ($\beta$)                                                           | Signal Detection Theory (SDT) analysis across sustained vigilance experiments                                    | [^klein-2025-sensitivity-magnitude-swets]                      |
| Concurrent tripartite decrement mechanisms                        | Vigilance decrement comprises three concurrent mechanisms: perceptual sensitivity decline, conservative response bias drift, and increased lapse rate                                                                 | Psychometric curve fitting across variable signal strengths in early vs. late vigil periods                      | [^klein-2025-tripartite-mechanisms]                            |
| Target detection decrement rate in monotonous tasks               | 15% decrease in target detection performance within 30 minutes; accompanied by increased reaction time and error rate                                                                                                 | Monotonous visual monitoring task                                                                                | [^esteban-2019-monotonous-decrement-rate]                      |
| Vigilance decrement experimental confirmation threshold           | Minimum of 30 minutes continuous measurement required to induce and confirm vigilance decrement                                                                                                                       | Sustained attention experiment protocol duration guidelines                                                      | [^esteban-2019-vigilance-decrement-threshold]                  |
| Working memory temporal degradation under heavy patrol load       | Main effect of time under 33.28 kg load: 1-back working memory accuracy decreased significantly during Hour 3 vs. Hour 1 ($p = 0.003, r = -0.7$) and Hour 2 ($p = 0.045, r = -0.5$)                                   | Continuous updating of 1-back working memory over a 3-hour loaded march                                          | [^drain-2023-nback-1back-temporal-degradation]                 |
| Visual response inhibition accuracy degradation under load        | Main effect of load during Hour 1 ($p = 0.024$); accuracy highest under 20.94 kg; accuracy ranged 69%–89% in men, 65%–90% in women across loaded marching                                                             | Visual Go/No-Go task (80% Go / 20% No-Go) administered during loaded marching                                    | [^drain-2023-visual-gono-go-accuracy-load]                     |
| Cumulative sleep debt dose-response (4h vs. 6h vs. 8h)            | Deficits accumulate across 14 consecutive nights of 4 h and 6 h time in bed (TIB) to levels equivalent to 1, 2, and 3 nights (24–72 h) of acute total sleep loss; 8 h maintains stable baseline                       | Inpatient laboratory study of healthy adults randomized to 4 h, 6 h, or 8 h nocturnal TIB for 14 nights          | [^banks-2007-dose-response-14d]                                |
| Sleep duration threshold for neurobehavioral accumulation         | Critical threshold $\le 7.0\text{ h}$ sleep duration per night; daytime cognitive deficits and attentional lapses accumulate in direct proportion to sleep restriction dosage and consecutive days                    | Synthesis of large-scale inpatient dose-response trials measuring daily PVT lapses and working memory throughput | [^banks-2007-threshold-7h]                                     |
| PVT behavioral lapses & microsleep progression                    | Behavioral lapses range from 0.5 s to > 10 s; continuous sleep debt causes lapses to progress to full-blown involuntary sleep attacks requiring external stimulation to awaken                                        | Sustained attention vigilance paradigms; lapses operationalized as microsleep events                             | [^banks-2007-pvt-lapses-microsleeps]                           |
| Wake state instability and throughput degradation                 | Dynamic, moment-to-moment instability between wake-active and sleep-initiating circuits; simultaneous impairment of sustained attention and working memory throughput                                                 | Repeated-measures bi-hourly cognitive testing during partial sleep restriction protocols                         | [^banks-2007-wake-state-instability]                           |
| Subjective sleepiness saturation vs. objective deficit divergence | Subjective sleepiness ratings plateau after the first few days (rated as only "moderately sleepy"), while objective PVT lapses continue linear accumulation across 14 days, creating severe miscalibration of fitness | Standardized psychometric sleepiness scales administered in parallel with bi-hourly objective PVT testing        | [^banks-2007-subjective-objective-divergence]                  |
| Sleep fragmentation impact on recuperative efficacy               | Periodic arousals every 2–3 min (full awakening, postural adjustment, or EEG-only change) completely destroy recuperation despite near-normal total sleep time                                                        | Controlled auditory sleep fragmentation protocol with next-day alertness and performance evaluation              | [^cmnr-1994-sleep-fragmentation-arousal]                       |
| Chronic partial sleep restriction and cognitive "droning"         | 3.2 to 3.6 h sleep per 24 h in fragmented naps over 58 days in Ranger School produces marginal cognition and "droning" (automatic motor stepping without comprehension or initiative)                                 | U.S. Army Ranger School continuous simulated light infantry operations across 58 days                            | [^cmnr-1994-chronic-sleep-restriction-droning]                 |
| Partial sleep restriction unit productivity tipping point         | 4 h/night sleep gives higher daily output for only 2–3 days; by Day 3, 4 h sleep unit output falls below 7 h sleep unit despite 3 extra working hours per day, continuing progressive decline                         | Army Unit Resiliency Analysis (AURA) simulation of artillery company performance over 21 operational days        | [^cmnr-1994-partial-restriction-output-tipping-point]          |
| Oesophageal cooling rate and executive processing decline         | Magnitude of oesophageal temperature decrement significantly correlated with lengthened Stroop completion time and decreased correct responses in digit symbol coding, backward digit span, and PASAT                 | Stirred cold water immersion at 10 °C up to 65 min across variable thermal protection                            | [^taylor-2021-cold-water-head-immersion-tes-correlation]       |
| Acclimatization divergence: working memory vs. attention          | 7 consecutive daily cold water immersions produced insulative acclimation and recovered working memory, but sustained psychomotor vigilance attention remained impaired across all sessions                           | Repeated cold water immersion protocol evaluating cognitive adaptation                                           | [^taylor-2021-acclimation-wm-vs-attention]                     |
| Passive rewarming deficit persistence                             | Cognitive deficits in attention and working memory persisted 60–300 min into the passive rewarming phase despite core and skin temperatures returning to baseline; hypothesized acute cerebral vasoconstriction       | Climate chamber cold air exposure (10 °C for 2 h) followed by passive rewarming at 25 °C                         | [^taylor-2021-rewarming-persistence-cerebral-vasoconstriction] |

---

## Primary Evidence Anchors

[^breton-2005-time-stress-ratio]:
    source: breton-2005-c-ooda-cognitive-decision-loop
    locator: "p. 15, Section: Setting the control parameters ([extracted.txt#L676-L682](../sources/verisimilitude/breton-2005-c-ooda-cognitive-decision-loop/extracted.txt#L676-L682))"
    quote: "In the context of a decision-making task, time-stress, defined as the ratio of the time available to perform a task to the time required, constrains the decision maker to act quickly, which may lead to neglecting relevant information, processing the incorrect or irrelevant information, omitting or delaying action, and then reducing the quality of decision. Time-stress is one factor responsible for cognitive overload in military settings. Overall, time-stress may influence decision-making in terms of reducing information searching and processing (Orasanu & Backer, 1996)."
    status: unverified

[^breton-2005-loop-truncation]:
    source: breton-2005-c-ooda-cognitive-decision-loop
    locator: "p. 14, Section: Specific and General criteria ([extracted.txt#L618-L623](../sources/verisimilitude/breton-2005-c-ooda-cognitive-decision-loop/extracted.txt#L618-L623))"
    quote: "However, there is still a general time constraint that affects the total C-OODA cycle. In some circumstances, when the time available to execute the complete decision-making process has elapsed, the final decision will be based on incomplete processing. If an action is absolutely required, the decision-maker will act at the best of his knowledge. The notion of general time constraint raises the importance of scheduling the time allowed to execute the different C-OODA phases."
    status: unverified

[^staal-2004-rothstein-time-simplification]:
    source: staal-2004-stress-cognition-human-performance
    locator: "p. 76 ([extracted.txt#L4011-L4016](../sources/verisimilitude/staal-2004-stress-cognition-human-performance/extracted.txt#L4011-L4016))"
    quote: "Rothstein and Markowitz (1982) investigated task-shedding under the stress of time pressure. In their investigation they provided subjects with seven seconds to decide which of two sets of numbers had the largest mean. They found that subjects tended to simplify the task under the pressures of limited time. The most common approach was to use the larger sum as the indicator, even when this strategy was inaccurate."
    status: unverified

[^staal-2004-callaway-dembo-tunneling]:
    source: staal-2004-stress-cognition-human-performance
    locator: "pp. 33-34 ([extracted.txt#L1844-L1852](../sources/verisimilitude/staal-2004-stress-cognition-human-performance/extracted.txt#L1844-L1852))"
    quote: "The authors found that subjects of both groups tended to judge the objects as larger than controls. Due to the fact that size judgments typically require the incorporation of peripheral cues such as elements in the foreground (shadow, texture, relative position of other objects, etc.) the authors concluded that subjects had not attended to these cues, focusing instead on the central object. These judgments did not appear to be related to ophthalmic changes, and Callaway and Dembo (1958) surmised that some physiological mechanism seemed to increase the selectivity of an individual’s attention. These effects were then replicated using epinephrine and methamphetamine injections (Callaway, 1959). Interestingly, in yet another examination of the pharmacological effect on attentional processes, Callaway (1959) found that amorbarbital tended to widen attention."
    status: unverified

[^drain-2023-heavy-load-cognitive-thresholds]:
    source: drain-2023-cognitive-performance-load-carriage
    locator: "Introduction, line 36 ([extracted.md#L36](../sources/verisimilitude/drain-2023-cognitive-performance-load-carriage/extracted.md#L36))"
    quote: "Under these dual-task conditions, there is evidence that increased cognitive demands are placed on a soldier as the mass carried rises. Reductions in accuracy and decreased sensitivity have been observed during a vigilance task in participants wearing 40 kg in comparison with no load... impaired target detection and memory recall reported with 61 kg loads... and performance declines (demonstrated by reductions in accuracy and decreased sensitivity) during an auditory Go/No Go task when loads ≥40 kg were carried in both laboratory... and field settings."
    status: unverified

[^drain-2023-dual-task-neural-competition]:
    source: drain-2023-cognitive-performance-load-carriage
    locator: "Introduction, line 38 ([extracted.md#L38](../sources/verisimilitude/drain-2023-cognitive-performance-load-carriage/extracted.md#L38))"
    quote: "The cognitive demands placed on the wearer during load carriage... are compounded by complex movements, such as navigating obstacles... suggesting that physical movement and cognitive processing compete for shared neural resources. This is supported by findings showing that dual-task conditions, for example, combining running while completing a word recall task, result in impaired performance of one of the tasks compared with single-task performance."
    status: unverified

[^drain-2023-dual-task-mass-scaling]:
    source: drain-2023-cognitive-performance-load-carriage
    locator: "Discussion, line 272 ([extracted.md#L272](../sources/verisimilitude/drain-2023-cognitive-performance-load-carriage/extracted.md#L272))"
    quote: "Our data suggest that increasing the mass carried led to increased conflict between the dual cognitive/physical task conditions, that is, there was a greater impact of the physical task on the behavioural ability to complete the cognitive task, and there are initial indications that this occurred to a greater extent in the women."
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

[^cmnr-1994-useful-mental-work-decline]:
    source: cmnr-1994-food-components-performance
    locator: "p. 128 ([extracted.txt#L1111-L7007](../sources/verisimilitude/cmnr-1994-food-components-performance/extracted.txt#L1111-L7007))"
    quote: "The ability to do useful mental work declines by 25 percent for every successive 24 h that an individual is awake."
    status: unverified

[^staal-2004-sperandio-atc-strategy-shift]:
    source: staal-2004-stress-cognition-human-performance
    locator: "p. 76 ([extracted.txt#L4022-L4035](../sources/verisimilitude/staal-2004-stress-cognition-human-performance/extracted.txt#L4022-L4035))"
    quote: "Strategy-shifting and task-shedding often result in economical savings in cognitive resources as workload increases. Sperandio (1971) explored this strategy ... In short, “when the traffic level increases, the controller reduces the number of variables that he must process.” (p. 574). ... Sperandio concluded that controllers are economizing their workload with a shift in strategy or method, reducing any redundant information or non-essential information from being processed."
    status: unverified

[^staal-2004-raby-wickens-load-shedding]:
    source: staal-2004-stress-cognition-human-performance
    locator: "p. 76 ([extracted.txt#L4016-L4020](../sources/verisimilitude/staal-2004-stress-cognition-human-performance/extracted.txt#L4016-L4020))"
    quote: "Raby and Wickens (1990) also examined task-shedding strategies in an aeronautical decision making task. In their experiment, pilots reduced their workload when task saturated and stressed. This tended to occur in expected directions. They initially dropped tasks that fell into the “can do” category, followed by those considered as “should do” items and lastly by more critical tasks falling into the “must do” category."
    status: unverified

[^breton-2005-rpd-levels]:
    source: breton-2005-c-ooda-cognitive-decision-loop
    locator: "p. 10, Section: The cognitive background of the C-OODA ([extracted.txt#L415-L418](../sources/verisimilitude/breton-2005-c-ooda-cognitive-decision-loop/extracted.txt#L415-L418))"
    quote: "From the RPD model, decision-making can be achieved at three different levels: Simple Match, Diagnosis of the situation, and Evaluation of the Course of Action. ... However, each includes various steps allowing for adaptation to the complexity and familiarity of the situation."
    status: unverified

[^breton-2005-simple-match]:
    source: breton-2005-c-ooda-cognitive-decision-loop
    locator: "pp. 16-17, Section: The Simple Match decision cycle ([extracted.txt#L701-L782](../sources/verisimilitude/breton-2005-c-ooda-cognitive-decision-loop/extracted.txt#L701-L782))"
    quote: "The Simple Match level depends on the environmental features that are registered. It is activated when the current situation is simple and straightforward; that is when the crucial elements of the situation, the objectives, and the typical course of action to implement are easily recognized and identified (Klein, 1996; 1997)... In very familiar situations, it is believed that a known adequate alternative is already identified following the Orient phase. It is typical of the Simple Match in which the Decide phase may be simply skipped or bypassed."
    status: unverified

[^breton-2005-serial-evaluation]:
    source: breton-2005-c-ooda-cognitive-decision-loop
    locator: "pp. 9-10, Section: The cognitive background of the C-OODA ([extracted.txt#L393-L414](../sources/verisimilitude/breton-2005-c-ooda-cognitive-decision-loop/extracted.txt#L393-L414))"
    quote: "the RPD model stipulates that rather than weighting advantages and disadvantages of several alternatives, experienced decision makers use their experience to evaluate a situation and determine a solution or a possible course of action from the first attempt. In that sense, it can be applied to represent situations characterized by uncertain and incomplete information and marked by time pressure... Recognition of a valid situation directly activates a process of evaluation. There is no computation of a recognition index leading to a choice amongst a set of alternatives... Each action is then evaluated independently; that is, not in comparison with other alternatives, as is the case with traditional decision models. Thus, the decision maker mentally visualizes how the situation could potentially evolve if a particular action were implemented."
    status: unverified

[^breton-2005-satisficing-truncation]:
    source: breton-2005-c-ooda-cognitive-decision-loop
    locator: "p. 19, Section: The Evaluate Course of Action decision cycle ([extracted.txt#L945-L951](../sources/verisimilitude/breton-2005-c-ooda-cognitive-decision-loop/extracted.txt#L945-L951))"
    quote: "Following the recall of potential actions, a mental simulation process evaluates the pros and cons of selecting those actions in the current situation. As it is shown in Figure 9, if the result of the evaluation stage through the mental simulation is optimistic, the prototypical action is selected to be implemented. In some situations, actions with lesser level of confidence can be selected (as shown by the thin dotted blue arrows). These situations happen when an action must absolutely be implemented, the story does not provide a high-level of optimism, further iterations seem useless or the time to execute them is not available."
    status: unverified

[^drain-2023-sensory-modality-postural-disparity]:
    source: drain-2023-cognitive-performance-load-carriage
    locator: "Discussion, line 277 ([extracted.md#L277](../sources/verisimilitude/drain-2023-cognitive-performance-load-carriage/extracted.md#L277))"
    quote: "It is also interesting to note that reductions in accuracy were not observed during the auditory Go/No Go test which conflicts with the findings of others who have used auditory tests to assess cognitive performance during load carriage... In the current study, there was no requirement to look at the projector screen during the auditory tests which could have reduced the conflict between the posture needed to look at the screen and the limitations associated with the load configurations resulting in reduced demands placed on the participant during this test."
    status: unverified

[^klein-2025-rt-interruption-recovery]:
    source: klein-2025-vigilance-decrement-75-years
    locator: "Section 2 ([extracted.md#L17](../sources/verisimilitude/klein-2025-vigilance-decrement-75-years/extracted.md#L17))"
    quote: "McCormack (1958), for example, reported that detection response times increased during the course of a 40–50-min vigil and that an interruption after 40 min generated an improvement (reduction) in RT that was greater with a longer interruption. ... In a group with regular (every 5 min) interruptions (30-s duration), both of these effects were markedly reduced."
    status: unverified

[^esteban-2019-rest-break-restoration]:
    source: esteban-2019-vigilance-decrement-review
    locator: "Section 7.2.2 ([extracted.md#L302](../sources/verisimilitude/esteban-2019-vigilance-decrement-review/extracted.md#L302))"
    quote: "Resting break during a period of continuous monitoring is an effective countermeasure for restoring the performance in auditory and visual vigilance tasks [37]."
    status: unverified

[^esteban-2019-feedback-fa-rates]:
    source: esteban-2019-vigilance-decrement-review
    locator: "Section 3.2 ([extracted.md#L120](../sources/verisimilitude/esteban-2019-vigilance-decrement-review/extracted.md#L120))"
    quote: "In particular, complete feedback (specifically Hit and False Alarm (FA) rates), provides the player with the information on signal characteristics in the task. When players are alerted to signals in this way they display the tendency to maintain sustained attention. Also, the proportion of correct detections will be high while the number of FA committed remains low."
    status: unverified

[^staal-2004-easterbrook-tunneling]:
    source: staal-2004-stress-cognition-human-performance
    locator: "p. 33 ([extracted.txt#L1797-L1802](../sources/verisimilitude/staal-2004-stress-cognition-human-performance/extracted.txt#L1797-L1802))"
    quote: "The majority of the field has converged on the notion that stress and workload reduce cue utilization, shrink the perceptive field, or reduce an individual’s environmental scan. Much of this perspective has reverberated from Easterbrook’s (1959) article that demonstrated the relationship between motivation, drive, arousal, and cue utilization, ultimately concluding that there was a restriction in the range of cues attended to under stress conditions."
    status: unverified

[^staal-2004-kohn-perceptual-narrowing]:
    source: staal-2004-stress-cognition-human-performance
    locator: "p. 33 ([extracted.txt#L1810-L1817](../sources/verisimilitude/staal-2004-stress-cognition-human-performance/extracted.txt#L1810-L1817))"
    quote: "Specifically, he postulated that intense emotion disorganizes perceptual relationships, “Under conditions of stress.. .the perceptual field is constricted or narrowed, and the scope or span of behavior tends to be restricted to those elements which contribute most to the direction of behavior, or to those elements which appear to be the most threatening.” (p. 290). Kohn (1954) conducted two experiments using threat of electric shock on social-perception comprehension (comic strip analysis) and story comprehension and recall. The results of this study found that recall and analysis of details were worse under emotional conditions than under those of low or no threat. In addition, he found that recall tended to be selective for main features over peripheral details."
    status: unverified

[^staal-2004-kohn-appraisal-cycle]:
    source: staal-2004-stress-cognition-human-performance
    locator: "p. 33 ([extracted.txt#L1823-L1827](../sources/verisimilitude/staal-2004-stress-cognition-human-performance/extracted.txt#L1823-L1827))"
    quote: "“A vicious circle may be effected such that the perception of a poor performance results in an emotional experience, which acts to further decrease the efficiency of performance. Perception of this performance decrement then again increases emotional intensity.. .Emotion, then, is the conscious correlate of the person’s perception of the stresses and the strains of the environment, and his perception of his reactions.” (p. 301)."
    status: unverified

[^staal-2004-baddeley-danger-attention]:
    source: staal-2004-stress-cognition-human-performance
    locator: "p. 34 ([extracted.txt#L1860-L1866](../sources/verisimilitude/staal-2004-stress-cognition-human-performance/extracted.txt#L1860-L1866))"
    quote: "Baddeley (1972) supported the notion of attentional tunneling through numerous experiments primarily in real-world operational studies (Le., underwater diving). He concluded, “danger affects performance.. .through its influence on an individual’s breadth of attention.” Furthermore, he conjectured that an “increase [in] level of arousal.. .will focus an individual’s attentioh.. .on those aspects of the situation he considers most important.” (p. 545). Interestingly, Baddeley found that experience mediated this effect. He asserted that it was due to an inhibition of anxiety in the dangerous situation, which thereby reduced the impairment on performance."
    status: unverified

[^staal-2004-hypervigilance-frantic-search]:
    source: staal-2004-stress-cognition-human-performance
    locator: "p. 77 ([extracted.txt#L4047-L3679](../sources/verisimilitude/staal-2004-stress-cognition-human-performance/extracted.txt#L4047-L3679))"
    quote: "Stress can lead to hypervigilance, a state of disorganized and somewhat haphazard attentional processing. This condition often results in a frantic search, rapid attentional shifting and a reduction in the number and quality of alternatives considered."
    status: unverified

[^staal-2004-strategy-rigidity-recursion]:
    source: staal-2004-stress-cognition-human-performance
    locator: "p. 77 ([extracted.txt#L4050-L4054](../sources/verisimilitude/staal-2004-stress-cognition-human-performance/extracted.txt#L4050-L4054))"
    quote: "As fewer alternatives are considered, there is a recursion to previously sampled possibilities. Individuals tend to rely on these previous responses regardless of their previous response success. Thus, in addition to experiencing greater rigidity, individuals may tend to persist with a method or strategy even after it has ceased to be helpful. This assumes that the previous strategy or approach is well-learned."
    status: unverified

[^staal-2004-unorganized-shedding-breakdown]:
    source: staal-2004-stress-cognition-human-performance
    locator: "p. 77 ([extracted.txt#L4080-L4085](../sources/verisimilitude/staal-2004-stress-cognition-human-performance/extracted.txt#L4080-L4085))"
    quote: "This type of resource management seems to happen logically and/or systematically at first (paring tasks appropriately) but may result in less-organized and less-reasoned shedding as workload and stress increase to dramatic levels."
    status: unverified

[^shappell-2000-attention-failures]:
    source: shappell-2000-hfacs-human-error
    locator: "p. 3-4 ([extracted.txt#L242-L246](../sources/verisimilitude/shappell-2000-hfacs-human-error/extracted.txt#L242-L246))"
    quote: "attention failures have been linked to many skill-based errors ... such as the breakdown in visual scan patterns, task ... fixation, the inadvertent activation of controls, and ... the misordering of steps in a procedure"
    status: unverified

[^shappell-2000-memory-failures]:
    source: shappell-2000-hfacs-human-error
    locator: "p. 4 ([extracted.txt#L308-L310](../sources/verisimilitude/shappell-2000-hfacs-human-error/extracted.txt#L308-L310))"
    quote: "In contrast to attention failures, memory failures ... often appear as omitted items in a checklist, place ... losing, or forgotten intentions."
    status: unverified

[^shappell-2000-technique-errors]:
    source: shappell-2000-hfacs-human-error
    locator: "p. 4 ([extracted.txt#L308-L311](../sources/verisimilitude/shappell-2000-hfacs-human-error/extracted.txt#L308-L311))"
    quote: "techniques they employ could set them up for specific ... failure modes. In fact, such techniques are as much a ... factor of innate ability and aptitude as they are an ... overt expression of one’s own personality"
    status: unverified

[^shappell-2000-decision-errors]:
    source: shappell-2000-hfacs-human-error
    locator: "p. 4-5 ([extracted.txt#L314-L317](../sources/verisimilitude/shappell-2000-hfacs-human-error/extracted.txt#L314-L317))"
    quote: "Decision errors. The second error form, decision ... errors, represents intentional behavior that proceeds ... as intended, yet the plan proves inadequate or inap- ... propriate for the situation."
    status: unverified

[^shappell-2000-procedural-decision-errors]:
    source: shappell-2000-hfacs-human-error
    locator: "p. 5 ([extracted.txt#L339](../sources/verisimilitude/shappell-2000-hfacs-human-error/extracted.txt#L339))"
    quote: "Procedural ... decision errors ... or rule-based mis- ... takes, as described by Rasmussen (1982), occur dur- ... ing highly structured tasks of the sorts, if X, then do ... Y. ... when a situation ... is either not recognized or misdiagnosed, and the ... wrong procedure is applied."
    status: unverified

[^shappell-2000-visual-illusions]:
    source: shappell-2000-hfacs-human-error
    locator: "p. 5 ([extracted.txt#L335](../sources/verisimilitude/shappell-2000-hfacs-human-error/extracted.txt#L335))"
    quote: "Visual illu- ... sions, for example, occur when the brain tries to “fill ... in the gaps” with what it feels belongs in a visually ... impoverished environment, like that seen at night or ... when flying in adverse weather."
    status: unverified

[^shappell-2000-spatial-disorientation]:
    source: shappell-2000-hfacs-human-error
    locator: "p. 5 ([extracted.txt](../sources/verisimilitude/shappell-2000-hfacs-human-error/extracted.txt)) ([extracted.txt](../sources/verisimilitude/shappell-2000-hfacs-human-error/extracted.txt)) ([extracted.txt](../sources/verisimilitude/shappell-2000-hfacs-human-error/extracted.txt)) ([extracted.txt](../sources/verisimilitude/shappell-2000-hfacs-human-error/extracted.txt))"
    quote: "spatial ... disorientation occurs when the vestibular system ... cannot resolve one’s orientation in space and there- ... fore makes a “best guess” — typically when visual ... (horizon) cues are absent at night or when flying in ... adverse weather."
    status: unverified

[^cmnr-1994-complex-adaptation-vs-physical-endurance]:
    source: cmnr-1994-food-components-performance
    locator: "pp. 128-129 ([extracted.txt#L7015-L7040](../sources/verisimilitude/cmnr-1994-food-components-performance/extracted.txt#L7015-L7040))"
    quote: "Sleep deprivation degrades the most complex mental functions, including the ability to understand, adapt, and plan under rapidly changing circumstances. In contrast, simple psychomotor performance and physical strength... endurance are unaffected."
    status: unverified

[^cmnr-1994-marksmanship-fixed-vs-popup]:
    source: cmnr-1994-food-components-performance
    locator: "pp. 128-129 ([extracted.txt#L7040-L7049](../sources/verisimilitude/cmnr-1994-food-components-performance/extracted.txt#L7040-L7049))"
    quote: "For example, a soldier can shoot as tight a cluster of rounds at a fixed target after 90 h without sleep as he or she can when well... rested, but if he or she has to shoot at targets that pop up at random at random locations on a firing range, then his or her performance drops to below 10 percent of baseline (Haslam and Abraham, 1987)."
    status: unverified

[^cmnr-1994-fdc-computations-vs-situational-map]:
    source: cmnr-1994-food-components-performance
    locator: "p. 132 ([extracted.txt#L7227-L7233](../sources/verisimilitude/cmnr-1994-food-components-performance/extracted.txt#L7227-L7233))"
    quote: "Throughout the 36 h, their ability to accurately derive range, bearing, elevation, and charge was unimpaired. However, after about 24 h they stopped keeping up their situation map and stopped computing their preplanned targets immediately upon receipt. They lost their grasp of their place in the operation. They no longer knew where they were located relative to friendly and enemy units. They no longer knew what they were firing at."
    status: unverified

[^cmnr-1994-tactical-orientation-loss]:
    source: cmnr-1994-food-components-performance
    locator: "pp. 133-134 ([extracted.txt#L7299-L7303](../sources/verisimilitude/cmnr-1994-food-components-performance/extracted.txt#L7299-L7303))"
    quote: "The ability to lay cross hairs on a target and accurately squeeze off rounds remained intact. What was lost was orientation and grasp of the tactical situation. The crews of the Bradley fighting vehicles that fired on their own comrades held to the sound tactical idea that “if it’s in front of us it dies.” However, they were no longer clear as to where front was."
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

[^klein-2025-decrement-onset]:
    source: klein-2025-vigilance-decrement-75-years
    locator: "Section 1 Introduction ([extracted.md#L11](../sources/verisimilitude/klein-2025-vigilance-decrement-75-years/extracted.md#L11))"
    quote: "wherein a decrement in performance with both visual and auditory targets was shown to be robust after the first half hour on the task. Importantly, in this monograph, Mackworth discovered that a salient interruption (telephone call or a half-hour break from the task) or the provision of performance feedback could reduce or eliminate the decrement while urging the subject to be especially attentive had no effect."
    status: unverified

[^klein-2025-pvt-lapse-threshold]:
    source: klein-2025-vigilance-decrement-75-years
    locator: "Section 6 ([extracted.md#L256](../sources/verisimilitude/klein-2025-vigilance-decrement-75-years/extracted.md#L256))"
    quote: "allows for collecting upward of several hundred trials within a short testing session (typically 10 min or less). Researchers focus on various features of the RT distribution, with typical measures being the mean RT, the standard deviation of RT, the mean 10% slowest RT, and the proportion of “lapsed” responses, defined as RTs exceeding some threshold (conventionally, % of RTs ≥ 500 ms). ... even in PVT administrations as short as 3 min"
    status: unverified

[^klein-2025-sensitivity-magnitude-swets]:
    source: klein-2025-vigilance-decrement-75-years
    locator: "Section 4 ([extracted.md#L171](../sources/verisimilitude/klein-2025-vigilance-decrement-75-years/extracted.md#L171))"
    quote: "A vigilance decrement attributable to a decline in sensitivity cannot be taken for granted, and indeed, is not very likely across a set of experiments with typical display parameters. The consistent result of passing time is a progressively stricter decision criterion; according to the SDT analysis, this process frequently accounts for all of the decrement in the proportion of true detections, and almost always accounts for at least a part of that decrement. When a statistically significant decrement in d′ did occur, it was on the order of 20%."
    status: unverified

[^klein-2025-tripartite-mechanisms]:
    source: klein-2025-vigilance-decrement-75-years
    locator: "Section 7 ([extracted.md#L306](../sources/verisimilitude/klein-2025-vigilance-decrement-75-years/extracted.md#L306))"
    quote: "By comparing curves generated from early vs. late performance, highly credible (in the Bayesian sense) evidence was found in favor of a sensitivity decline, a conservative drift in bias, and an increase in lapse rate (failures to respond)."
    status: unverified

[^esteban-2019-monotonous-decrement-rate]:
    source: esteban-2019-vigilance-decrement-review
    locator: "Section 1 ([extracted.md#L9](../sources/verisimilitude/esteban-2019-vigilance-decrement-review/extracted.md#L9))"
    quote: "A study has shown that target detection performance decreases by 15% in 30 minutes during a monotonous task [9]. This reduction in cognitive efficiency results in increased reaction time, error rate, and may even have fatal consequences."
    status: unverified

[^esteban-2019-vigilance-decrement-threshold]:
    source: esteban-2019-vigilance-decrement-review
    locator: "Section 7.2.1 ([extracted.md#L298](../sources/verisimilitude/esteban-2019-vigilance-decrement-review/extracted.md#L298))"
    quote: "Vigilance decrement typically requires performance over an extended period of time and enhancement techniques should demonstrate improvements over the entire length of experiment. Thus, researchers in future studies should consider the duration of experiment. At least 30 minutes of measurement should be undertaken to confirm vigilance decrements, as per the prior studies."
    status: unverified

[^drain-2023-nback-1back-temporal-degradation]:
    source: drain-2023-cognitive-performance-load-carriage
    locator: "Results > N-back working memory test > Accuracy, lines 194–195 ([extracted.md#L194-L195](../sources/verisimilitude/drain-2023-cognitive-performance-load-carriage/extracted.md#L194-L195))"
    quote: "During the 1-backs, there was a main effect of time in participants wearing HIGH (χ2 (2)=9.160, p=0.010). Accuracy decreased during hour 3 when compared with hour 1 (_p_=0.003, _r_=−0.7) and hour 2 (_p_=0.045, _r_=−0.5)."
    status: unverified

[^drain-2023-visual-gono-go-accuracy-load]:
    source: drain-2023-cognitive-performance-load-carriage
    locator: "Results > Visual Go/No Go test > Accuracy, lines 224–227 ([extracted.md#L224-L227](../sources/verisimilitude/drain-2023-cognitive-performance-load-carriage/extracted.md#L224-L227))"
    quote: "During hour 1, there was a main effect of load (χ2 (3)=9.478, _p_=0.024). Accuracy was greatest in LOW when compared with MED (_p_=0.010, _r_=−0.5), HIGH (_p_=0.002, _r_=−0.6) and V-HIGH (_p_=0.017, _r_=−0.5)... Accuracy ranged from 89% to 69% in men and 90% to 65% in women"
    status: unverified

[^banks-2007-dose-response-14d]:
    source: banks-2007-sleep-restriction-recovery
    locator: "p. 521, Section: Effects of Sleep Reduction on Behavioral Alertness and Cognitive Performance ([extracted.md#L64](../sources/verisimilitude/banks-2007-sleep-restriction-recovery/extracted.md#L64))"
    quote: "A similar experiment completed in our laboratory12 kept healthy adults (mean age 28 y) in the laboratory for 20 days, randomizing them to either 4, 6, or 8 h time in bed per night for 14 consecutive nights. Psychomotor vigilance test performance and working memory performance were tested every 2 hours throughout each day. Cumulative daytime deficits in both PVT and cognitive throughput were observed for the 4- and 6-h sleep restriction conditions, but not the 8-h condition. In order to quantify the magnitude of cognitive deficits experienced during 14 days of restricted sleep, the effects of sleep restriction were compared to 1, 2, and 3 nights of total sleep deprivation.12 This comparison revealed that both 4- and 6-h sleep periods resulted in the development of impairments of behavioral alertness that increased to levels found after 1, 2, and even 3 nights of total sleep deprivation.12"
    status: unverified

[^banks-2007-threshold-7h]:
    source: banks-2007-sleep-restriction-recovery
    locator: "pp. 521-522, Section: Effects of Sleep Reduction on Behavioral Alertness and Cognitive Performance ([extracted.md#L66](../sources/verisimilitude/banks-2007-sleep-restriction-recovery/extracted.md#L66))"
    quote: "The remarkable similarity and internal consistency of the dependence of severity of PVT lapsing on the chronic sleep dose suggests that when the nightly sleep period is restricted to ≤7 h, healthy adults have increasing numbers of lapses of attention in proportion to the dose of sleep allowed (between subjects) and the number of days of sleep restriction (within subjects). A similar finding was observed for cognitive throughput performance on a working memory task,12 which is shown in Figure 3."
    status: unverified

[^banks-2007-pvt-lapses-microsleeps]:
    source: banks-2007-sleep-restriction-recovery
    locator: "p. 521, Section: Effects of Sleep Reduction on Behavioral Alertness and Cognitive Performance ([extracted.md#L62](../sources/verisimilitude/banks-2007-sleep-restriction-recovery/extracted.md#L62))"
    quote: "Performance on psychomotor vigilance tasks requiring vigilant attention is very sensitive to sleep loss in general and sleep restriction in particular.33,34 Many experiments have demonstrated that sleep deprivation increases behavioral lapses during performance,33,34 which are assumed to reflect microsleeps.35,36 As sleep loss continues, lapses can range in duration from 0.5 seconds to well over 10 sec, and they can progress to full blown sleep attacks (i.e., lapses from which subjects will not spontaneously arise without additional stimulation).35,36"
    status: unverified

[^banks-2007-wake-state-instability]:
    source: banks-2007-sleep-restriction-recovery
    locator: "p. 521, Section: Effects of Sleep Reduction on Behavioral Alertness and Cognitive Performance ([extracted.md#L62](../sources/verisimilitude/banks-2007-sleep-restriction-recovery/extracted.md#L62))"
    quote: "It has been hypothesized37,38 that the lapses produced by sleep loss may originate in sleep-initiating subcortical systems (e.g., hypothalamus, thalamus, and brainstem).39 This has been conceptualized as “wake state instability,”33,34,37 which refers to moment-to-moment shifts in the relationship between neurobiological systems mediating wake maintenance and those mediating sleep initiation.39,40 Behavioral alertness as measured by psychomotor vigilance tasks—or other sustained attention tasks—has proven to be very sensitive to sleep restriction.35,37,38"
    status: unverified

[^banks-2007-subjective-objective-divergence]:
    source: banks-2007-sleep-restriction-recovery
    locator: "pp. 522-523, Section: Sleep Restriction Effect on Subjective Reports of Sleepiness and Mood ([extracted.md#L74](../sources/verisimilitude/banks-2007-sleep-restriction-recovery/extracted.md#L74))"
    quote: "Like NREM SWA, subjective sleepiness responses during chronic sleep restriction show a different dynamic profile than those found for total sleep deprivation. While the latter results in immediate increases in feelings of sleepiness, fatigue and cognitive confusion, with concomitant decreases in vigor and alertness21,35,36,38,46,47 chronic sleep restriction yields much smaller changes in these psychometric ratings of internal state.10,12 Thus, in contrast to the continuing accumulation of cognitive performance deficits associated with nightly restriction of sleep <8 h, ratings of sleepiness repeatedly made by subjects on standardized sleepiness scales did not parallel performance deficits.12 As a consequence, after a week or two of sleep restriction, subjects were markedly impaired and less alert, but rated themselves subjectively as only moderately sleepy (see Figure 4). This suggests that people frequently underestimate the cognitive impact of sleep restriction and overestimate their performance readiness when sleep restricted."
    status: unverified

[^cmnr-1994-sleep-fragmentation-arousal]:
    source: cmnr-1994-food-components-performance
    locator: "p. 129 ([extracted.txt#L7064-L7068](../sources/verisimilitude/cmnr-1994-food-components-performance/extracted.txt#L7064-L7068))"
    quote: "All three arousal criteria destroyed the recuperative value of sleep as measured by the subjects’ alertness and performance on the next day. Bonnet’s results were not the result of sleep restriction, as subjects in all groups had near normal total sleep times, but rather they were the result of sleep fragmentation."
    status: unverified

[^cmnr-1994-chronic-sleep-restriction-droning]:
    source: cmnr-1994-food-components-performance
    locator: "p. 130 ([extracted.txt#L7107-L7115](../sources/verisimilitude/cmnr-1994-food-components-performance/extracted.txt#L7107-L7115))"
    quote: "In one study of one class, Ranger candidates averaged 3.2 h of sleep each night over the 58 days of the school (Pleban et al., 1990). In a second study of two classes, Ranger candidates averaged 3.6 h of sleep each night (Popp and Redmond, in preparation). This sleep was not accrued in a single sleep period but in a several naps over each 24-h period. Anecdotally, cognitive performance in Ranger candidates was marginal, with frequent episodes of what the Rangers call “droning,” in which candidates can put one foot in front of another and respond if challenged but have difficulty grasping their situation or acting on their own initiative."
    status: unverified

[^cmnr-1994-partial-restriction-output-tipping-point]:
    source: cmnr-1994-food-components-performance
    locator: "pp. 130-131 ([extracted.txt#L7144-L7172](../sources/verisimilitude/cmnr-1994-food-components-performance/extracted.txt#L7144-L7172))"
    quote: "For 2–3 days, the unit that slept less was able, by virtue of having more time in which to work, to put more... Even though the unit that slept for 4 h each night had 3 h more in each 24-h period in which to work, their overall output for the 24-h period fell below that for the unit that slept for 7 h each night by the third day of operations. In addition, according to the model, the unit’s aggregate output continued to fall as the days passed."
    status: unverified

[^taylor-2021-cold-water-head-immersion-tes-correlation]:
    source: taylor-2021-cold-exposure-cognitive-performance
    locator: "Table 3 ([extracted.md#L150-L153](../sources/verisimilitude/taylor-2021-cold-exposure-cognitive-performance/extracted.md#L150-L153))"
    quote: "Tes at 65 min (drysuit: −0.4 ± 0.2 °C; PDF1: −1.5 ± 0.7 °C; PDF2: −2.8 ± 1.6 °C) ... Increased time to complete SCWT and decreased number of correct responses for digit symbol coding, backward digit span, and the third set of the PASAT with Tes decrease"
    status: unverified

[^taylor-2021-acclimation-wm-vs-attention]:
    source: taylor-2021-cold-exposure-cognitive-performance
    locator: "4.1.2. Water Immersion Cold Exposure Studies ([extracted.md#L198](../sources/verisimilitude/taylor-2021-cold-exposure-cognitive-performance/extracted.md#L198))"
    quote: "Participants were repeatedly immersed in cold water for 7 days and showed that insulative cold acclimation occurred. Attention (evaluated with the psychomotor vigilance task) worsened during all immersions suggesting no effects of cold acclimation, while WM improved after repeated immersions."
    status: unverified

[^taylor-2021-rewarming-persistence-cerebral-vasoconstriction]:
    source: taylor-2021-cold-exposure-cognitive-performance
    locator: "4.1.1. Climate Chamber Cold Air Exposure Studies ([extracted.md#L192](../sources/verisimilitude/taylor-2021-cold-exposure-cognitive-performance/extracted.md#L192))"
    quote: "Muller et al. [20] found that CP was reduced both during cold exposure and during the rewarming phase despite the physiological values (e.g., temperature) returning to baseline levels during the rewarming phase; both the distraction theory and the arousal hypothesis could not explain these findings, but authors hypothesized that possible acute brain vascular changes (e.g., vasoconstriction) could provoke the cognitive dysfunctions [31]."
    status: unverified
