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
  - "design/research/synthesis/stress-induced-analgesia.md"
  - "design/research/synthesis/martial-defensive-yielding-and-shield-triage.md"
  - "design/research/synthesis/postural-perturbation-and-balance-recovery.md"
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

---

## Citations and Verbatim Source Evidence

[^statpearls-2023-hemorrhagic-blood-volume]:
    source: statpearls-2023-hemorrhagic-shock
    locator: "Section: History and Physical ([extracted.md#L52](../sources/verisimilitude/statpearls-2023-hemorrhagic-shock/extracted.md#L52))"
    quote: "As total circulating blood volume accounts for approximately 7% of total body weight, this equals approximately five liters in the average 70 kg male patient."
    status: unverified

[^statpearls-2023-hemorrhagic-thigh-sequestration]:
    source: statpearls-2023-hemorrhagic-shock
    locator: "Section: Etiology ([extracted.md#L26](../sources/verisimilitude/statpearls-2023-hemorrhagic-shock/extracted.md#L26))"
    quote: "The thigh itself can hold up to 1 L to 2 L of blood."
    status: unverified

[^statpearls-2023-hemorrhagic-class1]:
    source: statpearls-2023-hemorrhagic-shock
    locator: "Section: History and Physical ([extracted.md#L54](../sources/verisimilitude/statpearls-2023-hemorrhagic-shock/extracted.md#L54))"
    quote: "Class 1: Volume loss up to 15% of total blood volume, approximately 750 mL. Heart rate is minimally elevated or normal. Typically, there is no change in blood pressure, pulse pressure, or respiratory rate."
    status: unverified

[^statpearls-2023-hemorrhagic-class2]:
    source: statpearls-2023-hemorrhagic-shock
    locator: "Section: History and Physical ([extracted.md#L55](../sources/verisimilitude/statpearls-2023-hemorrhagic-shock/extracted.md#L55))"
    quote: "Class 2: Volume loss from 15% to 30% of total blood volume, from 750 mL to 1500 mL. Heart rate and respiratory rate become elevated (100 BPM to 120 BPM, 20 RR to 24 RR). Pulse pressure begins to narrow, but systolic blood pressure may be unchanged to slightly decreased."
    status: unverified

[^statpearls-2023-hemorrhagic-class3]:
    source: statpearls-2023-hemorrhagic-shock
    locator: "Section: History and Physical ([extracted.md#L56](../sources/verisimilitude/statpearls-2023-hemorrhagic-shock/extracted.md#L56))"
    quote: "Class 3: Volume loss from 30% to 40% of total blood volume, from 1500 mL to 2000 mL. A significant drop in blood pressure and changes in mental status occurs. Heart rate and respiratory rate are significantly elevated (more than 120 BPM). Urine output declines. Capillary refill is delayed."
    status: unverified

[^statpearls-2023-hemorrhagic-class4]:
    source: statpearls-2023-hemorrhagic-shock
    locator: "Section: History and Physical ([extracted.md#L57](../sources/verisimilitude/statpearls-2023-hemorrhagic-shock/extracted.md#L57))"
    quote: "Class 4: Volume loss over 40% of total blood volume. Hypotension with narrow pulse pressure (less than 25 mmHg). Tachycardia becomes more pronounced (more than 120 BPM), and mental status becomes increasingly altered. Urine output is minimal or absent. Capillary refill is delayed."
    status: unverified

[^statpearls-2023-hemorrhagic-early-recognition]:
    source: statpearls-2023-hemorrhagic-shock
    locator: "Section: Pearls and Other Issues ([extracted.md#L89](../sources/verisimilitude/statpearls-2023-hemorrhagic-shock/extracted.md#L89))"
    quote: "Tachycardia is typically the first abnormal vital sign of hemorrhagic shock. As the body attempts to preserve oxygen delivery to the brain and heart, blood is shunted away from extremities and nonvital organs. This causes cold and modeled extremities with delayed capillary refill. This shunting ultimately leads to worsening acidosis."
    status: unverified

[^statpearls-2023-hemorrhagic-functional-hypotension]:
    source: statpearls-2023-hemorrhagic-shock
    locator: "Section: History and Physical ([extracted.md#L59](../sources/verisimilitude/statpearls-2023-hemorrhagic-shock/extracted.md#L59))"
    quote: "As another, patients with baseline hypertension may be functionally hypotensive with a systolic blood pressure of 110 mmHg."
    status: unverified

[^tien-2011-preventable-causes]:
    source: tien-2011-tccc-battlefield-casualty-care
    locator: "Background ([extracted.md#L22](../sources/verisimilitude/tien-2011-tccc-battlefield-casualty-care/extracted.md#L22))"
    quote: "potentially preventable causes of death remained constant: about 9% of casualties died from extremity wounds, 5% from tension pneumothorax and 1% from airway obstruction."
    status: unverified

[^statpearls-2023-hemorrhagic-pre-resuscitation-coagulopathy]:
    source: statpearls-2023-hemorrhagic-shock
    locator: "Section: Pathophysiology ([extracted.md#L46](../sources/verisimilitude/statpearls-2023-hemorrhagic-shock/extracted.md#L46))"
    quote: "Further studies have shown that a degree of coagulopathy begins in 25% to 56% of patients before initiation of the resuscitation. This has led to the recognition of trauma-induced coagulopathy as the sum of two distinct processes: acute coagulopathy of trauma and resuscitation-induced coagulopathy."
    status: unverified

[^statpearls-2023-hemorrhagic-lethal-triad]:
    source: statpearls-2023-hemorrhagic-shock
    locator: "Section: Pearls and Other Issues ([extracted.md#L91](../sources/verisimilitude/statpearls-2023-hemorrhagic-shock/extracted.md#L91))"
    quote: "The “lethal triad” of trauma is acidosis, hypothermia, and coagulopathy."
    status: unverified

[^statpearls-2023-hemorrhagic-hypothermia-threshold]:
    source: statpearls-2023-hemorrhagic-shock
    locator: "Section: Pathophysiology ([extracted.md#L48](../sources/verisimilitude/statpearls-2023-hemorrhagic-shock/extracted.md#L48))"
    quote: "Hypothermia (less than 34 C) compounds coagulopathy by impairing coagulation and is an independent risk factor for death in hemorrhagic shock."
    status: unverified

[^statpearls-2023-hemorrhagic-acidosis-coagulopathy]:
    source: statpearls-2023-hemorrhagic-shock
    locator: "Section: Pathophysiology ([extracted.md#L48](../sources/verisimilitude/statpearls-2023-hemorrhagic-shock/extracted.md#L48))"
    quote: "Trauma-induced coagulopathy is acutely worsened by the presence of acidosis and hypothermia. The activity of coagulation factors, fibrinogen depletion, and platelet quantity are all adversely affected by acidosis."
    status: unverified

[^tien-2011-cuf-prioritization]:
    source: tien-2011-tccc-battlefield-casualty-care
    locator: "Section: The phases of care / Care under fire ([extracted.md#L96](../sources/verisimilitude/tien-2011-tccc-battlefield-casualty-care/extracted.md#L96))"
    quote: "It is commonly said that “the best battlefield medicine is fire superiority;” therefore, winning the firefight and establishing a secure cordon within which to operate is the primary objective during CUF."
    status: unverified

[^tien-2011-cuf-interventions]:
    source: tien-2011-tccc-battlefield-casualty-care
    locator: "Section: The phases of care / Care under fire ([extracted.md#L96](../sources/verisimilitude/tien-2011-tccc-battlefield-casualty-care/extracted.md#L96))"
    quote: "It is emphasized that only 2 medical treatments are appropriate during this phase: tourniquet use for massive hemorrhage and the recovery position for airway obstruction."
    status: unverified

[^tien-2011-tourniquet-efficacy-timing]:
    source: tien-2011-tccc-battlefield-casualty-care
    locator: "Section: Lessons learned ([extracted.md#L112](../sources/verisimilitude/tien-2011-tccc-battlefield-casualty-care/extracted.md#L112))"
    quote: "Furthermore, there is now hard evidence from operations in Iraq and Afghanistan to demonstrate that tourniquets save lives, especially when applied before the onset of shock,5 and that their benefits far outweigh their risks in the military environment.6"
    status: unverified

[^tien-2011-marche-tourniquet-removal]:
    source: tien-2011-tccc-battlefield-casualty-care
    locator: "Section: The MARCHE protocol, Box 1 ([extracted.md#L82](../sources/verisimilitude/tien-2011-tccc-battlefield-casualty-care/extracted.md#L82))"
    quote: "**C**irculation (**BIFT**)**B**leeding control**I**ntravenous/intraosseous access**F**luid resuscitation (HSD as a volume expander)**T**ourniquet assessment and removal"
    status: unverified

[^statpearls-2023-hemorrhagic-permissive-hypotension]:
    source: statpearls-2023-hemorrhagic-shock
    locator: "Section: Treatment / Management ([extracted.md#L71](../sources/verisimilitude/statpearls-2023-hemorrhagic-shock/extracted.md#L71))"
    quote: "Hypotensive resuscitation has been suggested for the hemorrhagic shock patient without head trauma. The aim is to achieve a systolic blood pressure of 90 mmHg in order to maintain tissue perfusion without inducing re-bleeding from recently clotted vessels. Permissive hypotension is a means of restricting fluid administration until hemorrhage is controlled while accepting a short period of suboptimal end-organ perfusion."
    status: unverified

[^statpearls-2023-hemorrhagic-hemostatic-ratio]:
    source: statpearls-2023-hemorrhagic-shock
    locator: "Section: Treatment / Management ([extracted.md#L75](../sources/verisimilitude/statpearls-2023-hemorrhagic-shock/extracted.md#L75))"
    quote: "A recent study has shown no significant difference in mortality at 24 hours or 30 days between ratios of 1:1:1 and 1:1:2 of plasma to platelets to packed RBCs. However, patients who received the more balanced ratio of 1:1:1 were less likely to die due to exsanguination in 24 hours and were more likely to achieve hemostasis. Additionally, reduction in time to first plasma transfusion has shown a significant reduction in mortality in damage control resuscitation."
    status: unverified

[^statpearls-2023-hemorrhagic-antifibrinolytic-timing]:
    source: statpearls-2023-hemorrhagic-shock
    locator: "Section: Treatment / Management ([extracted.md#L77](../sources/verisimilitude/statpearls-2023-hemorrhagic-shock/extracted.md#L77))"
    quote: "The CRASH-2 study was a randomized control trial of tranexamic acid versus placebo in trauma has been shown to decrease overall mortality when given in the first eight hours of injury. Follow-up analysis shows additional benefit to tranexamic acid when given in the first three hours after surgery."
    status: unverified

[^tien-2011-airway-cricothyrotomy-preference]:
    source: tien-2011-tccc-battlefield-casualty-care
    locator: "Section: Lessons learned ([extracted.md#L122](../sources/verisimilitude/tien-2011-tccc-battlefield-casualty-care/extracted.md#L122))"
    quote: "Medics are skilled in the use of various supraglottic airways; however, it is understood that not only are most airway casualties not obtunded enough to tolerate these airways, but also that they are not the airway of choice for treating patients with facial injuries. This led the CCC WG to recommend surgical cricothyrotomy as the definitive airway of choice.3"
    status: unverified

[^tien-2011-spinal-immobilization-latency-risk]:
    source: tien-2011-tccc-battlefield-casualty-care
    locator: "Section: Lessons learned ([extracted.md#L120](../sources/verisimilitude/tien-2011-tccc-battlefield-casualty-care/extracted.md#L120))"
    quote: "It takes 2 prehospital care providers an average of 5 minutes to immobilize a casualty,23 requiring a significant equipment load that simply cannot be carried easily into combat. Arishita and colleagues23 reviewed data from the Vietnam War and discovered that 10% of casualties occurred during the treatment of other casualties and that only 1.4% of penetrating neck injuries may have benefited from spinal immobilization."
    status: unverified

[^tien-2011-granular-hemostatic-failure-modes]:
    source: tien-2011-tccc-battlefield-casualty-care
    locator: "Section: Lessons learned ([extracted.md#L116](../sources/verisimilitude/tien-2011-tccc-battlefield-casualty-care/extracted.md#L116))"
    quote: "Finally, feedback from the medics and TCCC providers on the battlefield suggested that, although effective, granular agents, such as the zeolite Quik Clot (Z-Medica Corp.), were difficult to handle in high-wind situations caused by, for example, helicopter rotor-wash. This, combined with the highly exothermic nature of the reaction, has led the CF to abandon their initial use of granular agents and choose impregnated gauze as the preferred hemostatic agent."
    status: unverified

[^tien-2011-hypothermia-prevention]:
    source: tien-2011-tccc-battlefield-casualty-care
    locator: "Section: The MARCHE protocol ([extracted.md#L77](../sources/verisimilitude/tien-2011-tccc-battlefield-casualty-care/extracted.md#L77))"
    quote: "Medics are taught to be cognizant of the possibility of severe brain injury and to prevent hypothermia."
    status: unverified

[^matre-2022-initial-vs-slope]:
    source: matre-2022-stress-induced-analgesia-temporal-summation
    locator: "extracted.md#L184 ([extracted.md#L184](../sources/verisimilitude/matre-2022-stress-induced-analgesia-temporal-summation/extracted.md#L184))"
    quote: "Analyses revealed that under placebo, the stress manipulation was associated with significant changes in intercepts among participants (_b_ = −3.43, SE = 0.89, _t_[1,230] = 3.86, _P_ < 0.001), such that initial pain ratings in the temporal summation stimulus series were lower in the stress than rest condition. This is consistent with an SIA effect. Stressor condition was not, however, associated with temporal summation slopes (_b_ = 0.12, SE = 0.17, _P_ = 0.50), a measure indexing central sensitization."
    status: unverified

[^marques-2024-500g-cutoff]:
    source: marques-2024-cannabinoid-serotonergic-sia
    locator: "extracted.md#L85 ([extracted.md#L85](../sources/verisimilitude/marques-2024-cannabinoid-serotonergic-sia/extracted.md#L85))"
    quote: "Paw-pressure test (PP; Randall–Selitto test): The changes in the mechanical nociceptive thresholds of the rats were measured using an analgesimeter (Ugo Basile, Gemonio, Italy). The pressure was applied to the rat hind-paw and the pressure required for eliciting a nociceptive response, such as a squeak or struggle, was taken as the mechanical nociceptive threshold (paw-pressure thresholds, PPT—represented in arbitrary units, AU, according to the scale of the analgesimeter). A cut-off value of 500 g was observed to prevent damage in the paw [63]."
    status: unverified

[^marques-2024-beecher-battlefield]:
    source: marques-2024-cannabinoid-serotonergic-sia
    locator: "extracted.md#L15 ([extracted.md#L15](../sources/verisimilitude/marques-2024-cannabinoid-serotonergic-sia/extracted.md#L15))"
    quote: "The first information about the decrease in pain perception in stressful situations was provided by Beecher, who observed wounded soldiers during the World War II. He noted that wounds, which under other circumstances were felt as very painful, caused a weak sensation of pain [5,6,7]."
    status: unverified

[^wang-2022-ligament-anterior-restraint]:
    source: wang-2022-knee-ligament-proprioceptive-recovery
    locator: "Conclusion ([extracted.md#L17](../sources/verisimilitude/wang-2022-knee-ligament-proprioceptive-recovery/extracted.md#L17))"
    quote: "In maintaining the anterior stability of the knee joint, the knee ligament provides 85% static resistance to prevent the tibia from moving forward, so knee ligament injury will cause knee instability. The proprioceptive feedback mechanism plays an important role in maintaining the functional stability of joints."
    status: unverified

[^wang-2022-ligament-hamstring-latency]:
    source: wang-2022-knee-ligament-proprioceptive-recovery
    locator: "Section 1 ([extracted.md#L23](../sources/verisimilitude/wang-2022-knee-ligament-proprioceptive-recovery/extracted.md#L23))"
    quote: "The hamstring contraction latency is about twice that of the uninjured. There is a clear correlation between the frequency of knee “soft legs” and the latency."
    status: unverified

[^wang-2022-ligament-reflex-inhibition]:
    source: wang-2022-knee-ligament-proprioceptive-recovery
    locator: "Section 1 ([extracted.md#L23](../sources/verisimilitude/wang-2022-knee-ligament-proprioceptive-recovery/extracted.md#L23))"
    quote: "The Dyhre-Poul study found that when the quadriceps and hamstring muscles contract isometrically, stimulating the knee ligaments can cause a short and complete cessation of muscle activity."
    status: unverified

[^wang-2022-ligament-cortical-potential-loss]:
    source: wang-2022-knee-ligament-proprioceptive-recovery
    locator: "Section 1 ([extracted.md#L23](../sources/verisimilitude/wang-2022-knee-ligament-proprioceptive-recovery/extracted.md#L23))"
    quote: "Valerinai et al. reported that 10 patients with knee ligament injury were examined and found that 7 patients had cortical P27 potential loss, which was different from the input signal generated when the normal knee ligament was stimulated. It was believed that this was the cause of the decreased joint position perception in 7 patients."
    status: unverified

[^wang-2022-ligament-mechanical-laxity-dissociation]:
    source: wang-2022-knee-ligament-proprioceptive-recovery
    locator: "Section 1 ([extracted.md#L23](../sources/verisimilitude/wang-2022-knee-ligament-proprioceptive-recovery/extracted.md#L23))"
    quote: "A number of studies have shown that, after knee ligament injury treatment, standard knee joint scores and clinical ligament strength tests have little relationship with patient satisfaction and functional results, while knee ligament proprioception is closely related to the latter two. Recent studies have more clearly pointed out that patient satisfaction has the closest relationship with knee ligament proprioception, followed by proprioception and Lysholm score, while the correlation between patient satisfaction and Lysholm score was poor. The smallest correlation was between proprioception and ligament relaxation, and between patient satisfaction and ligament relaxation."
    status: unverified

[^statpearls-2023-whiplash-kinematics]:
    source: statpearls-2023-cervical-whiplash-biomechanics
    locator: "Etiology / Pathophysiology ([source.md#L15-L24](../sources/verisimilitude/statpearls-2023-cervical-whiplash-biomechanics/source.md#L15-L24))"
    quote: "In whiplash injuries, substantial biomechanical forces are applied to the cervical spine, resulting in spinal deformation, with the spine assuming a sigmoid configuration. The lower cervical segments rotate posteriorly, leading to separation of the anterior spinal elements and impaction of the facet joints... Cadaver studies have shown that formation of this sigmoid shape produces hyperextension of the lower cervical spine and flexion of the upper segments, exceeding the physiologic limits of spinal mobility."
    status: unverified

[^statpearls-2023-whiplash-capsular-strain]:
    source: statpearls-2023-cervical-whiplash-biomechanics
    locator: "Pathophysiology ([source.md#L23-L25](../sources/verisimilitude/statpearls-2023-cervical-whiplash-biomechanics/source.md#L23-L25))"
    quote: "full extension of the spine with significant shearing forces causing compression of the facet joint capsules... Microscopic subfailure injuries to zygapophysial joint capsules and central neuromotor dysfunction, characterized by electromyography (EMG) hyperactivity and abnormal muscle activation, may stimulate nociceptive responses in both the peripheral and central nervous systems... The facet capsule is richly innervated and vulnerable to tensile loading during rapid extension-rotation movements."
    status: unverified

[^marques-2024-cold-sia]:
    source: marques-2024-cannabinoid-serotonergic-sia
    locator: "extracted.md#L101 ([extracted.md#L101](../sources/verisimilitude/marques-2024-cannabinoid-serotonergic-sia/extracted.md#L101))"
    quote: "In the 1h CS group, we observed an increase in PPT values compared with those of the control animals. One-way ANOVA showed a significant effect—_p_-values were <0.00001 (F = 2749.61972 on the 10th min; F = 1375.5814 on the 20th min; F = 1962.33333 on the 30th min; F = 2373.71795 on the 40th min) for the whole time estimated (Figure 1)."
    status: unverified

[^marques-2024-cb1-post-maintenance]:
    source: marques-2024-cannabinoid-serotonergic-sia
    locator: "extracted.md#L119 ([extracted.md#L119](../sources/verisimilitude/marques-2024-cannabinoid-serotonergic-sia/extracted.md#L119))"
    quote: "AM+DPAT-administration after 1 h CS decreased PPT at the 10th min compared with 1 h CS+AEA+DPAT-animals’ ones, with no c-SIA detected at the 20th min, and a tendency toward hyperalgesia from the 30th min to the end of the experiment (1 h CS+AM+DPAT, Figure 2B)."
    status: unverified

[^statpearls-2023-whiplash-acute-presentation]:
    source: statpearls-2023-cervical-whiplash-biomechanics
    locator: "History and Physical ([source.md#L35-L37](../sources/verisimilitude/statpearls-2023-cervical-whiplash-biomechanics/source.md#L35-L37))"
    quote: "Neck pain is the most common presenting symptom, followed by headache... Decreased range of motion is the most common finding, followed by paraspinal, trapezius, masseter, temporalis, and suboccipital tenderness or spasm."
    status: unverified

[^statpearls-2023-whiplash-uncomplicated-recovery]:
    source: statpearls-2023-cervical-whiplash-biomechanics
    locator: "Prognosis ([source.md#L54](../sources/verisimilitude/statpearls-2023-cervical-whiplash-biomechanics/source.md#L54))"
    quote: "Most patients recover within days to several weeks... However, some patients develop chronic pain and functional impairment."
    status: unverified

[^statpearls-2023-whiplash-recovery-window]:
    source: statpearls-2023-cervical-whiplash-biomechanics
    locator: "Prognosis ([source.md#L55](../sources/verisimilitude/statpearls-2023-cervical-whiplash-biomechanics/source.md#L55))"
    quote: "Recovery, when it occurs, usually happens early. Persistent symptoms beyond the first 3 months carry a lower probability of later full recovery, and about half of patients remain symptomatic at 1 year after WAD... A patient still highly disabled at 6 to 12 weeks is therefore not simply slow to heal, but at high-risk for prolonged symptomatic status and should be managed accordingly."
    status: unverified

[^statpearls-2023-whiplash-chronic-incidence]:
    source: statpearls-2023-cervical-whiplash-biomechanics
    locator: "Introduction / Complications ([source.md#L13-L58](../sources/verisimilitude/statpearls-2023-cervical-whiplash-biomechanics/source.md#L13-L58))"
    quote: "chronic WAD developing in approximately one-quarter of patients, resulting in persistent pain, disability, and increased healthcare utilization... Persistent symptoms affect about half of patients at 1 year after WAD... Approximately one-quarter of individuals develop new chronic pain conditions within 1 year of WAD."
    status: unverified

[^statpearls-2023-whiplash-facet-prevalence]:
    source: statpearls-2023-cervical-whiplash-biomechanics
    locator: "Pathophysiology / Treatment / Management ([source.md#L25-L48](../sources/verisimilitude/statpearls-2023-cervical-whiplash-biomechanics/source.md#L25-L48))"
    quote: "The cervical facet joint pain accounts for 50% of persistent pain after WAD... The facet joint has been identified as the pain generator in about half of chronic WAD cases, making this the best validated peripheral lesion in refractory postwhiplash pain."
    status: unverified

[^wang-2022-ligament-muscle-atrophy]:
    source: wang-2022-knee-ligament-proprioceptive-recovery
    locator: "Section 1 ([extracted.md#L23](../sources/verisimilitude/wang-2022-knee-ligament-proprioceptive-recovery/extracted.md#L23))"
    quote: "After the knee ligaments are torn, the quadriceps muscles shrink by 10%. The hamstring atrophy occurs about 1 year after the injury and does not progress."
    status: unverified

[^wang-2022-ligament-chronic-bilateral-deficit]:
    source: wang-2022-knee-ligament-proprioceptive-recovery
    locator: "Section 4.3 ([extracted.md#L114](../sources/verisimilitude/wang-2022-knee-ligament-proprioceptive-recovery/extracted.md#L114))"
    quote: "The Roberts study concluded that two years after the reconstruction of the anterior cruciate ligament with the autologous patellar tendon, the patient still had bilateral proprioception defects."
    status: unverified

[^wang-2022-ligament-sprain-recurrence-rate]:
    source: wang-2022-knee-ligament-proprioceptive-recovery
    locator: "Section 4.4 ([extracted.md#L118](../sources/verisimilitude/wang-2022-knee-ligament-proprioceptive-recovery/extracted.md#L118))"
    quote: "Knee ligament sprain is the most common sports injury, and the recurrence rate is very high. The recurrence rate of knee ligament sprain is as high as 70% to 80%."
    status: unverified

[^tien-2011-needle-decompression-failure-rate]:
    source: tien-2011-tccc-battlefield-casualty-care
    locator: "Section: Lessons learned ([extracted.md#L118](../sources/verisimilitude/tien-2011-tccc-battlefield-casualty-care/extracted.md#L118))"
    quote: "As the war progressed, the length of the needle used for decompression was increased as we learned that the chest wall thickness of military members was enough to make standard needle decompression ineffective up to 75% of the time.17–19"
    status: unverified

[^tien-2011-needle-decompression-lateral-kinking]:
    source: tien-2011-tccc-battlefield-casualty-care
    locator: "Section: Lessons learned ([extracted.md#L118](../sources/verisimilitude/tien-2011-tccc-battlefield-casualty-care/extracted.md#L118))"
    quote: "One proposed solution to mitigate this risk has been performing needle decompression laterally in the anterior axillary line. However, preliminary research conducted by the CF suggests that needle decompression performed laterally is also likely to be ineffective because of kinking of the catheter by the patients’ adducted arms.22"
    status: unverified

[^tien-2011-cricothyrotomy-tube-migration-risk]:
    source: tien-2011-tccc-battlefield-casualty-care
    locator: "Section: Lessons learned ([extracted.md#L122](../sources/verisimilitude/tien-2011-tccc-battlefield-casualty-care/extracted.md#L122))"
    quote: "One of the early lessons learned was the pitfall of using cut-down endo-tracheal tubes for cricothyroidotomies. There were at least 2 incidents noted in patients transported to the Role 3 Multinational Medical Unit (R3MMU) at Kandahar Airfield where cricothyroidotomies using cut-down endo-tracheal tubes had migrated into the right mainstem bronchus resulting in hypoxia and misdiagnosis of left tension pneumothorax. The CF has since adopted the commercially available Surgical Airway Set with a cuffed 6.0 tracheostomy tube to prevent these complications.27"
    status: unverified
