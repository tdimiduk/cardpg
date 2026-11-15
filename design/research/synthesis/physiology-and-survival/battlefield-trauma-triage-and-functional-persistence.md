---
title: "Battlefield Trauma Triage and Functional Persistence"
doc_type: "synthesis"
track: "verisimilitude"
origin: "AI synthesized from peer-reviewed literature"
epistemic_status:
  confidence: "high"
  audited_by: "Gemini 3.8 Flash (Antigravity)"
  vetted_by_human: false
  vetting_notes: "Grounded in peer-reviewed clinical trauma protocols (Tien et al. 2011 / Can J Surg PMC3255140, StatPearls Hemorrhagic Shock 2023), biomechanical studies (Wang et al. 2022 / Comput Math Methods Med PMC9683955, StatPearls Whiplash 2023), and stress-induced analgesia trials (Matre et al. 2022 / Pain Rep PMC8826964, Marques et al. 2024 / Biomedicines PMC10813752)."
related_files:
  - "design/research/synthesis/physiology-and-survival/stress-induced-analgesia.md"
  - "design/research/synthesis/combat/martial-defensive-yielding-and-shield-triage.md"
  - "design/research/synthesis/load-and-locomotion/postural-perturbation-and-balance-recovery.md"
---

# Battlefield Trauma Triage and Functional Persistence

## Executive Summary

Survival in acute mortal confrontations depends on managing two opposing physiological realities: the rapid kinetics of exsanguinating trauma and the operational dissociation between perceptual analgesia and mechanical tissue integrity. Under active hostile engagement, medical interventions are constrained by tactical urgency; the primary objective remains fire superiority, while clinical aid is restricted to rapid extremity tourniquet application and airway positioning.

Concurrently, while neuroendocrine stress-induced analgesia (SIA) blunts initial pain perception, it provides zero structural fortification to damaged musculoskeletal tissues. Joint stability, reflex latencies, and vascular containment degrade according to strict mechanical and hemodynamic thresholds, creating acute functional failure risks that cannot be overridden by conscious effort or pain suppression.

---

## 1. Acute Trauma & Exsanguination Threat Thresholds

Systemic tissue perfusion requires maintaining minimum intravascular volume and arterial pressure. The human body contains approximately 5,000 mL of circulating blood (7% of adult body weight). Acute hemorrhage progresses across four standardized Advanced Trauma Life Support (ATLS) physiological stages:

| Trauma / Threat Domain               | Quantitative Value / Threshold                                                   | Physiological / Experimental Context                                                                                              | Citation                                                      |
| :----------------------------------- | :------------------------------------------------------------------------------- | :-------------------------------------------------------------------------------------------------------------------------------- | :------------------------------------------------------------ |
| **Circulating Blood Volume**         | ~5,000 mL (~7% body weight in 70 kg adult)                                       | Physiological baseline for hypovolemic shock calculations                                                                         | [^statpearls-2023-hemorrhagic-blood-volume]                   |
| **Concealed Internal Hemorrhage**    | 1,000 mL to 2,000 mL sequestration                                               | Closed anatomical compartment capacity (intact thigh compartment)                                                                 | [^statpearls-2023-hemorrhagic-thigh-sequestration]            |
| **ATLS Class 1 Hemorrhagic Shock**   | ≤15% blood volume loss (≤750 mL)                                                 | Minimally elevated/normal heart rate; normal blood pressure, pulse pressure, and respiratory rate                                 | [^statpearls-2023-hemorrhagic-class1]                         |
| **ATLS Class 2 Hemorrhagic Shock**   | 15% to 30% volume loss (750–1,500 mL)                                            | Heart rate 100–120 BPM; respiratory rate 20–24 breaths/min; narrowing pulse pressure; systolic BP maintained                      | [^statpearls-2023-hemorrhagic-class2]                         |
| **ATLS Class 3 Hemorrhagic Shock**   | 30% to 40% volume loss (1,500–2,000 mL)                                          | Decompensated shock; marked hypotension, heart rate >120 BPM, altered mental status, delayed capillary refill                     | [^statpearls-2023-hemorrhagic-class3]                         |
| **ATLS Class 4 Hemorrhagic Shock**   | >40% volume loss (>2,000 mL)                                                     | Critical collapse; profound tachycardia (>120 BPM), severe hypotension (pulse pressure <25 mmHg), absent urine, altered sensorium | [^statpearls-2023-hemorrhagic-class4]                         |
| **Early Shock Indicator**            | Tachycardia (earliest abnormal sign)                                             | Sympathetic peripheral vasoconstriction shunting flow from extremities to heart and brain                                         | [^statpearls-2023-hemorrhagic-early-recognition]              |
| **Functional Hypotension Threshold** | Systolic blood pressure ≤ 110 mmHg                                               | Patients with pre-existing hypertension exhibiting functional shock at absolute normotensive pressures                            | [^statpearls-2023-hemorrhagic-functional-hypotension]         |
| **Preventable Combat Mortality**     | Extremity hemorrhage: 9%; tension pneumothorax: 5%; airway: 1%                   | Historical combat casualty mortality data across WWII, Korean War, and Vietnam War                                                | [^tien-2011-preventable-causes]                               |
| **Pre-Resuscitation Coagulopathy**   | 25% to 56% trauma incidence                                                      | Acute coagulopathy of trauma developing prior to fluid administration or hemodilution                                             | [^statpearls-2023-hemorrhagic-pre-resuscitation-coagulopathy] |
| **Lethal Triad Synergism**           | Synergistic cascade: acidosis, hypothermia, coagulopathy                         | Mutual reinforcement of metabolic and hematologic failure in major trauma                                                         | [^statpearls-2023-hemorrhagic-lethal-triad]                   |
| **Hypothermic Coagulation Collapse** | Core body temperature < 34 °C                                                    | Compounding coagulopathy and independent risk factor for mortality                                                                | [^statpearls-2023-hemorrhagic-hypothermia-threshold]          |
| **Acidotic Coagulopathy Escalation** | Impaired coagulation factor activity, fibrinogen depletion, platelet suppression | Cellular anaerobic metabolism driven by uncorrected tissue hypoperfusion                                                          | [^statpearls-2023-hemorrhagic-acidosis-coagulopathy]          |

---

## 2. Care Under Fire Triage & Self-Aid Concessions ("The Bailout Menu")

Under tactical threat, the standard clinical doctrine of immediate comprehensive medical intervention is inverted. In Tactical Combat Casualty Care (TCCC), the tactical situation governs intervention: attempts to deliver complex medical care under direct fire substantially increase casualty rates among care providers without altering casualty salvageability. Operators voluntarily concede non-immediate medical priorities—such as cervical immobilization, definitive airway placement, and normotensive fluid resuscitation—to maintain combat tempo and suppression.

| Triage Concession / Trade-Off           | Voluntary Concession / Sacrificed Asset                           | Primary Operational Benefit                                                                               | Citation                                               |
| :-------------------------------------- | :---------------------------------------------------------------- | :-------------------------------------------------------------------------------------------------------- | :----------------------------------------------------- |
| **Fire Superiority over Medical Care**  | Immediate wound treatment and casualty evaluation deferred        | Tactical suppression and containment of hostile threat; prevents primary and provider death               | [^tien-2011-cuf-prioritization]                        |
| **Care Under Fire Intervention Limits** | All complex medical interventions prohibited (strictly 2 allowed) | Tourniquet application for massive hemorrhage and recovery position for airway obstruction                | [^tien-2011-cuf-interventions]                         |
| **Pre-Shock Tourniquet Occlusion**      | Temporary limb ischemia tolerated                                 | Maximum survival benefit achieved when applied prior to the onset of hemorrhagic shock                    | [^tien-2011-tourniquet-efficacy-timing]                |
| **Circulation / BIFT Reassessment**     | Continued vascular occlusion time during tactical progression     | Tourniquet reassessment and conversion scheduled upon transitioning to tactical field care                | [^tien-2011-marche-tourniquet-removal]                 |
| **Permissive Hypotension Target**       | Normotensive perfusion sacrificed (target systolic BP 90 mmHg)    | Prevents clot disruption and secondary re-bleeding while accepting brief suboptimal end-organ perfusion   | [^statpearls-2023-hemorrhagic-permissive-hypotension]  |
| **Balanced Hemostatic Resuscitation**   | Crystalloid volume resuscitation abandoned                        | 1:1:1 plasma-to-platelet-to-RBC ratio reduces 24-hour exsanguination mortality and accelerates hemostasis | [^statpearls-2023-hemorrhagic-hemostatic-ratio]        |
| **Early Antifibrinolytic Window**       | Conservative post-surgical clotting delay                         | Tranexamic acid within 3–8 hours decreases overall trauma mortality                                       | [^statpearls-2023-hemorrhagic-antifibrinolytic-timing] |
| **Definitive Airway Prioritization**    | Supraglottic airway ease-of-insertion abandoned                   | Surgical cricothyrotomy preferred for severe facial/neck trauma due to conscious tolerance limits         | [^tien-2011-airway-cricothyrotomy-preference]          |
| **Spinal Immobilization Abandonment**   | Full cervical spine immobilization omitted in penetrating trauma  | Eliminates 5-minute dual-provider immobilization delay and 10% secondary casualty care vulnerability      | [^tien-2011-spinal-immobilization-latency-risk]        |
| **Hemostatic Gauze Transition**         | Mineral granular agents (zeolite) abandoned                       | Impregnated gauze eliminates wind dispersal under rotor-wash and severe exothermic tissue burning         | [^tien-2011-granular-hemostatic-failure-modes]         |
| **Concurrent Hypothermia Prevention**   | Standalone environmental comfort deferred                         | Active thermal protection prioritized concurrently with severe brain injury assessment under MARCHE       | [^tien-2011-hypothermia-prevention]                    |

---

## 3. Biphasic SIA Masking vs. Structural Mechanical Deficit

A fundamental clinical paradox in acute trauma is the divergence between subjective nociceptive awareness and objective tissue biomechanics. Stress-Induced Analgesia (SIA) deploys descending neurochemical inhibition that temporarily suppresses the distress of an initial injury. However, nociceptive blunting provides zero structural stabilization: torn ligaments, strained facet capsules, and ruptured vessels undergo accelerated mechanical degeneration when loaded under analgesia. Furthermore, repetitive impacts rapidly override analgesic protection through uninhibited central spinal wind-up.

| Failure / Impairment Domain                   | Quantitative Value / Threshold                              | Biomechanical / Neurophysiological Failure Mode                                                             | Citation                                             |
| :-------------------------------------------- | :---------------------------------------------------------- | :---------------------------------------------------------------------------------------------------------- | :--------------------------------------------------- |
| **Initial Strike Pain Blunting**              | $b = -3.43$ intercept reduction ($p < 0.001$)               | Acute stress suppresses initial pain threshold without altering central nociceptive transmission            | [^matre-2022-initial-vs-slope]                       |
| **Repetitive Impact Wind-Up Invariance**      | Summation slope $b = 0.12$ ($p = 0.50$, zero stress effect) | Repetitive noxious stimulation drives uninhibited C-fiber NMDA-mediated spinal wind-up, overriding SIA      | [^matre-2022-initial-vs-slope]                       |
| **Tissue Destruction vs. Pain Cut-Off**       | 500 g mechanical pressure safety threshold                  | Subjects tolerate supra-physiological pressure exceeding tissue failure thresholds without motor withdrawal | [^marques-2024-500g-cutoff]                          |
| **"Walking Wounded" Biomechanical Breakdown** | Minimal pain reported despite compound trauma               | Locomotion under analgesia shears stable microtrauma into displaced fractures and accelerates hemorrhage    | [^marques-2024-beecher-battlefield]                  |
| **Primary Joint Static Restraint Loss**       | 85% anterior displacement resistance abolished              | Loss of anterior cruciate ligament destroys primary static knee stabilization                               | [^wang-2022-ligament-anterior-restraint]             |
| **Protective Reflex Latency Doubling**        | ~2× latency (~100% prolongation) post-tear                  | Doubling of hamstring contraction latency directly produces mechanical giving way ("soft legs")             | [^wang-2022-ligament-hamstring-latency]              |
| **Ligament-Muscular Reflex Inhibition**       | Complete transient cessation of isometric activity          | Direct tensile deformation of joint capsule triggers acute reflexive muscular shutdown                      | [^wang-2022-ligament-reflex-inhibition]              |
| **Somatosensory Cortical Abolition**          | 70% loss rate (7 of 10 patients lose P27 potential)         | Rupture abolishes ascending mechanical input, degrading central joint position sense                        | [^wang-2022-ligament-cortical-potential-loss]        |
| **Passive Laxity vs. Stability Dissociation** | Weakest correlation with functional satisfaction            | Mechanical laxity does not predict stability; proprioceptive feedback governs functional performance        | [^wang-2022-ligament-mechanical-laxity-dissociation] |
| **Cervical S-Curve Kinematic Distortion**     | Hyperextension of lower segments, flexion of upper          | Acceleration-deceleration forces exceed physiologic spinal mobility, causing facet impaction                | [^statpearls-2023-whiplash-kinematics]               |
| **Facet Joint Capsular Shearing Strain**      | Microscopic subfailure strain under tension-rotation        | Richly innervated zygapophysial capsules suffer shearing compression, triggering EMG hyperactivity          | [^statpearls-2023-whiplash-capsular-strain]          |

---

## 4. Post-Stress Analgesic Decay & Secondary Vulnerability Cascades

Following acute survival encounters, combatants face a predictable physiological and biomechanical cascade. As neurochemical antinociception decays, accumulated tissue trauma registers simultaneously. In parallel, secondary vulnerabilities emerge: tourniquet ischemia clocks expire, non-immobilized joint capsules undergo chronic reflex blunting and muscle atrophy, unmonitored airway or decompression interventions fail mechanistically, and occult soft-tissue strains transition from initial numbness into debilitating myofascial spasm.

| Vulnerability Cascade / Recovery Stage         | Temporal Window / Quantitative Threshold     | Physiological Deficit / Cascade Mechanism                                                      | Citation                                           |
| :--------------------------------------------- | :------------------------------------------- | :--------------------------------------------------------------------------------------------- | :------------------------------------------------- |
| **Active Antinociceptive Maintenance**         | 0 to 40 minutes post-stress                  | Endocannabinoid CB1 and descending monoaminergic tone maintain elevated pain threshold         | [^marques-2024-cold-sia]                           |
| **Physiological Analgesic Decay**              | Decays by ~50 minutes                        | Natural normalization of descending inhibition restores baseline nociception                   | [^marques-2024-cold-sia]                           |
| **Exhaustion Rebound Hyperalgesia**            | Collapse by 20 min; hyperalgesia 30–50 min   | CB1 exhaustion or blockade causes acute loss of analgesia and severe rebound hypersensitivity  | [^marques-2024-cb1-post-maintenance]               |
| **Acute Soft-Tissue Spasm Cascade**            | Immediate pain followed by delayed spasm     | Neck pain and reduced ROM transition into paraspinal, trapezius, and suboccipital spasm        | [^statpearls-2023-whiplash-acute-presentation]     |
| **Uncomplicated Soft-Tissue Recovery**         | Days to several weeks                        | Natural healing course for uncomplicated cervical ligament and muscular sprains                | [^statpearls-2023-whiplash-uncomplicated-recovery] |
| **Critical Prognostic Recovery Benchmark**     | 6 to 12 weeks disability benchmark           | High disability at 6–12 weeks marks high risk for permanent chronic symptomatic status         | [^statpearls-2023-whiplash-recovery-window]        |
| **Chronic Morbidity & Secondary Pain**         | ~25% chronic WAD; ~25% new chronic pain      | Long-term functional impairment; ~50% of casualties remain symptomatic at 1 year               | [^statpearls-2023-whiplash-chronic-incidence]      |
| **Facet Joint Chronic Pain Generator**         | ~50% of chronic post-whiplash pain           | Richly innervated facet capsule identified as primary peripheral lesion in refractory pain     | [^statpearls-2023-whiplash-facet-prevalence]       |
| **Post-Rupture Thigh Muscular Atrophy**        | 10% quadriceps shrinkage; hamstrings at 1 yr | Denervation and unloading trigger chronic thigh muscle volume loss post-ligament rupture       | [^wang-2022-ligament-muscle-atrophy]               |
| **Long-Term Bilateral Proprioceptive Deficit** | Persistent deficits 2 years post-injury      | Unreconstructed or reconstructed ligaments leave lasting bilateral joint position error        | [^wang-2022-ligament-chronic-bilateral-deficit]    |
| **Recurrent Ligament Sprain Vulnerability**    | 70% to 80% reinjury rate                     | Impaired mechanoreceptor proprioception drives extremely high rates of repeat joint failure    | [^wang-2022-ligament-sprain-recurrence-rate]       |
| **Needle Thoracostomy Decompression Failure**  | Up to 75% procedural failure rate            | Military casualty chest wall thickness frequently exceeds standard decompression needle length | [^tien-2011-needle-decompression-failure-rate]     |
| **Lateral Catheter Occlusion Hazard**          | High risk of catheter kinking                | Patient upper limb adduction occludes lateral anterior axillary decompression catheters        | [^tien-2011-needle-decompression-lateral-kinking]  |
| **Cut-Down Airway Bronchial Migration**        | Right mainstem bronchial displacement        | Improvised cut-down endotracheal tubes migrate, causing hypoxia and false tension pneumothorax | [^tien-2011-cricothyrotomy-tube-migration-risk]    |
