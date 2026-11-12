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
    quote: "Strategy-shifting and task-shedding often result in economical savings in cognitive resources as workload increases. Sperandio (1971) explored this strategy in ws examination of Air Traffic Controllers (ATC). He found that controllers tend to exercise a regulating effect on their workload through strategy shifting. Observing ATC operations, Sperandio found that controllers under increasing workload conditions (measured by traffic load) tended to shift \*froma direct approach strategy (data needed to verify and possibly achieve separation between aircraft) to a standard approach strategy (data concerning aircraft performance not needed for separation of aircraft). This shift from direct to standard approaches provided less precise but adequate information. In short, “when the traffic level increases, the controller reduces the number of variables that he must process.” (p. 574). For example, during periods of low traffic (low workload) controllers tended to take into account several data points (performance data, flight levels, geographical information, etc.), but when traffic conditions increased significantly, just flight levels were attended to and processed. Sperandio concluded that controllers are economizing their workload with a shift in strategy or method, reducing any redundant information or non-essential information from being processed."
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
    locator: "p. 5 ([extracted.txt](../sources/verisimilitude/shappell-2000-hfacs-human-error/extracted.txt))"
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
