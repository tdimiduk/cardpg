---
title: "Design Brief: Consequence Progression and Non-Linear Cliffs"
doc_type: "iteration"
track: "ludology"
origin: "AI drafted"
epistemic_status:
  confidence: "high"
  vetted_by_human: false
  vetting_notes: "Design space exploration translating design/research/synthesis/crisis-progression-and-warning-signs.md into consequence progression axes, aligned with guiding-principles.md. Stripped Section 3 (Empirical Research Gaps) after evaluating proposed investigations and distilling viable follow-ups into scratch/distill/."
related_files:
  - "design/research/synthesis/crisis-progression-and-warning-signs.md"
  - "design/philosophy/guiding-principles.md"
  - "design/philosophy/design-precepts.md"
  - "design/iteration/resolution/open-design-space.md"
  - "design/iteration/resolution/constraints.md"
---

# Design Brief: Consequence Progression and Non-Linear Cliffs

## Purpose of This Document

This brief bridges our empirical synthesis on crisis escalation ([crisis-progression-and-warning-signs.md](../../research/synthesis/crisis-progression-and-warning-signs.md)) with our core design philosophy ([guiding-principles.md](../../philosophy/guiding-principles.md) and [design-precepts.md](../../philosophy/design-precepts.md)) to map out the **open design space for Consequence Progression Rules**—without prematurely locking into a single candidate mechanic or rigid rulebook syntax.

---

## 1. Alignment & Reconciliation with Guiding Principles

Before exploring mechanical axes, we evaluated whether empirical crisis progression realities conflict with [guiding-principles.md](../../philosophy/guiding-principles.md):

### 1.1. "False Reassurance" vs. "Tension Through Informed Risk"

- **The Empirical Finding:** Real-world crises frequently mask their own severity until a threshold cliff is crossed—e.g., stress-induced analgesia (SIA) masks structural microtrauma for `>= 40 min`; chronic sleep debt plateaus subjective sleepiness while microsleeps climb linearly; `H2S >= 100 ppm` paralyzes olfaction; nocturnal krait bites are painless with zero swelling before respiratory collapse; and upper-airway thermal burns look benign on initial exam before swelling shut hours later.
- **The Design Alignment (Player Transparency over Character Ignorance):**
  - Our guiding principle of **Tension Through Informed Risk** requires that danger be a telegraphed process where players recognize mounting risk and choose whether to push past warning signs.
  - **Resolution:** We consciously break the character/player fourth wall. Even when a _character_ is experiencing false reassurance (adrenaline analgesia masking a cracked bone, or carbon monoxide creeping up without extinguishing a lamp), if there is a real physiological or situational effect, **the player sees a physical card on their tableau**. The tension comes from the player looking at a ticking or brittle card in front of them and deciding whether to press on.
  - _(Optional Module Note:_ A "Hidden / Masked Consequences" rule—where certain cards enter face-down or concealed by the VTT until triggered—could exist as an optional module for masochistic tables, primarily in the VTT, but is out of scope for the core engine.)

### 1.2. "First-Contact Catastrophes" vs. "No Instant Death & Competence"

- **The Empirical Finding:** Certain hazards (Type III in the synthesis) have zero progressive build-up window once contact occurs: `<1–2% O2` or `700+ ppm H2S` causes knockdown in seconds; `<15 °C` cold-water submersion with breath-holding triggers autonomic arrhythmia within `10 s`; carotid strangulation causes unconsciousness in `~6.8 s`; and melee strikes inside broken measure (`<200 ms`) bypass voluntary visual reaction (`<1%` defense).
- **The Design Alignment:**
  - In **Grounded Heroism**, characters are presumed competent (**Competence Over Clumsiness**), and **No Instant Death** is a non-negotiable invariant (maximum severity triggers an actionable crisis/rescue clock, never an instant "you die" wipe).
  - **Resolution:** In gameplay, "First-Contact" hazards are really **Two-Step Precaution Gates**:
    1. **The Precaution / Telegraph Step:** Competent heroes and environmental cues interact _before_ terminal breach (e.g., a tallow candle flickers out at `17.6% O2` long before `<2% O2` knockdown; pre-attack turmoil and spatial encroachment precede street assaults in `41/42` cases; defensive guard/reach maintains standoff distance).
    2. **The Terminal Breach:** Only when precautions are absent, stripped away, or deliberately bypassed does the hazard jump straight to high-severity consequences or an incapacitating crisis clock (`Severity 3–4`).

---

## 2. The Open Design Space for Consequence Progression

Rather than forcing every consequence into a single progression model (or anchoring exclusively on `Vulnerable:` tags), the research suggests that consequences can progress and compound along **three distinct axes**:

```mermaid
flowchart TD
    ONSET["Consequence Enters Tableau\n(Severity 1 or 2 Baseline)"] --> D1["Axis A: What Drives Progression?\n(Challenge-Driven vs. Phase-Gated vs. Autonomous Clock)"]
    ONSET --> D2["Axis B: How Do Conditions Compound to a Cliff?\n(Context Resonance vs. Resource-Lock Collapse vs. Direct Card Triggers)"]
    ONSET --> D3["Axis C: How Do Actors Bail Out or Inherit Load?\n(Right to Abort vs. Time-Horizon Contraction vs. Rescuer Inheritance)"]
```

### Axis A: What Drives a Consequence to Progress Once on the Table?

Different physical and social realities escalate on different clocks. All three of these drivers can coexist in the system (primarily expressed through card rules):

1. **Challenge-Driven ("Flat Until Tested"):**
   - _Empirical Basis:_ Blisters, joint sprains with lost mechanoreceptors, or postural off-balance states do not kill you while you sit still; they degrade performance or spike failure odds when you load the joint or take another blow.
   - _Design Space:_ The card sits passively on the tableau imposing friction on specific actions/defenses, and only escalates when a subsequent challenge or attack interacts with it.
2. **Phase-Gated / Transition-Triggered ("Post-Crisis Unmasking & Delayed Onset"):**
   - _Empirical Basis:_ Stress-induced analgesia blunts initial trauma pain during and after acute stress (`>= 40 min`) without protecting tissue, leaving injuries unperceived until nociception returns; rough handling during severe hypothermia triggers cardiac instability upon extrication; and thermal airway edema or exertional heat/rhabdomyolysis injury peaks hours to days after exposure.
   - _Design Space:_ Cards that remain mild (or even helpful/suppressed) during `Crisis Time`, but carry an explicit phase trigger: _"When Crisis Time ends..."_, _"When you trigger a Fatigue Cycle..."_, or _"When you make Camp..."_—transforming into a lingering injury, demanding an immediate stabilization task, or adding status attrition once the adrenaline drops.
3. **Autonomous / Living Clocks ("Ticking Hazards"):**
   - _Empirical Basis:_ Arterial hemorrhage (`6 s` to `20 min`), compartment fire smoke/heat (`128–308 s`), elapid neurotoxic paralysis (`<= 30 min`), or uncompensated heat storage (`21 min` zero-loss ceiling) progress relentlessly with time even if the victim takes no offensive actions.
   - _Design Space:_ Reserved for high-severity crisis cards (`Severity 3–4` or extreme environmental fronts) that trigger at the start/end of every Crisis round or Exploration Turn Wheel tick unless actively suppressed or treated.

---

### Axis B: Non-Linear Threshold Cliffs (Jumping to Severity 2, 3, or 4)

The synthesis demonstrates that real-world systems rarely fail through uniform linear subtraction; instead, an organism or group compensates across minor stressors until a threshold is crossed, causing an abrupt **non-linear jump** in severity (e.g., `+1 °C` heat and `2%` dehydration each spare cognitive accuracy alone, yet pairing `2%` dehydration with `+2 °C` heat cuts tracking `-16.2%` and doubles math errors; balance stays in-place until Margin of Stability crosses `-0.04 FL`, forcing a step where `30.8%` revert to multi-step stumbles).

In _caRdPG_, **crossing a non-linear threshold cliff maps naturally to jumping up to a Severity 2, 3, or 4 consequence**. We have three promising mechanical directions to explore for how active consequences cause that severity jump:

#### 1. Context-Matched Resonance (Domain / Tag / Anatomical Coupling)

- **Concept:** An active consequence only lowers the cliff threshold for incoming challenges that physically or functionally interact with it—preserving **Bounded Asymmetric Bleed** while preventing **Unified Doom** (a social humiliation in court won't make a club in an alley knock you out, but a wrenched ankle on the trail _will_ lower your cliff against a sweeping kick in combat).
- **Design Explorations:**
  - _Draw Promotion (e.g., the `Vulnerable:` Tag Web):_ Active conditions list tags they expose; matching draws during resolution pull bonus cards from the next higher Severity tier ($K \to K+1$).
  - _Resilience / Threshold Compression:_ An active condition reduces your effective `Resilience` (or severity threshold) by 1 specifically against challenges sharing its tag/domain, making moderate Impact spill directly into Severity 2–3.
  - _Impact Amplification:_ An active condition adds flat `+Impact` whenever you flip cards against a matching challenge type, pushing the flip count over the native Severity 2/3 cliff.

#### 2. Active Compensation & Resource-Lock Collapse ("Holding Back the Cliff")

- **Concept:** Many real-world Type II cliffs involve an active compensation buffer (e.g., isometric forearm grip holding above `SmO2min = 21.6%` before sudden hand release; holding direct pressure on a deep laceration; or maintaining cognitive task prioritization under load). As long as you dedicate bandwidth to compensating, you stay above the cliff; when a shock breaks your compensation or drains your buffer, you plunge off the cliff.
- **Design Explorations:**
  - _Tactile Card Covering / Bandwidth Commitment:_ To keep a dangerous condition compensated (suppressing its escalation or passive penalty), the player physically places 1–2 cards from hand (or Vigilance) on top of the condition card.
  - _The Cliff Drop:_ While those cards are locked on the condition, your effective hand/deck cycling capacity is smaller (accelerating Fatigue Cycles). Worse, if a jarring hit, movement demand, or defensive collapse forces you to let go of those committed cards, the uncompensated condition immediately triggers its higher-severity cliff effect.

#### 3. Direct Severity-Shifting Triggers on Consequence Cards

- **Concept:** Following the **10x Rule of Core Complexity**, the core resolution engine stays ultra-simple, and non-linear cliffs are written directly onto specific consequence cards as self-contained conditional rules.
- **Design Explorations:**
  - _Compound Triggers:_ E.g., a `Parched Throat (Dehydration)` card that states: _"If you suffer an [Exertion] or [Heat] consequence while this is in play, escalate it by +1 Severity."_
  - _Threshold Triggers:_ E.g., a `Hairline Stress Fracture` or `Analgesic Adrenaline` card that states: _"If you flip 4+ cards during a physical action or defense, replace this card with a Severity 3 `Broken Bone` consequence."_
  - _Social Escalation Thresholds:_ E.g., a standoff or confrontation card where crossing a spatial-encroachment or hostility threshold degrades non-forceful `Blue`/`Yellow` de-escalation and shifts future social consequences by `+1 Severity`.

---

### Axis C: Warning Windows, Bailout Agency, and Rescuer Inheritance

The research synthesis highlights four behavioral dynamics around how actors respond to approaching cliffs:

#### 1. The "Right to Abort" & Pre-Cliff Bailouts

- **Research Anchor:** Nearly every Type I and Type II crisis emits an observable pre-cliff cue inside a viable bailout window (`8–39 s` between forearm `TTmin` and grip failure; `128–236 s` before compartment smoke blocks egress; visible pre-attack turmoil in `41/42` street fights; hot spots at `1–4 h` before deep blisters).
- **Design Space:** Connects directly to [guiding-principles.md](../../philosophy/guiding-principles.md) (**The Right to Abort**). When a player sees that an action or hazard is about to cross a Severity 2/3/4 cliff (either before committing or upon seeing the Impact/cost), what can they trade to bail out below the cliff?
  - _Abandoning the Objective / Retreating:_ Abort the climb, retreat from the smoke-filled corridor, or close the burn-room door (which empirically stretches hallway tenability from `~150 s` to `1,067–1,922 s`), trading expedition time/progress to take 0 trauma.
  - _The Three Orthogonal Concession Channels:_ As established in [option-generation-and-bailout-bandwidth.md](../../research/synthesis/option-generation-and-bailout-bandwidth.md), bailing out below a cliff can trade:
    1. **Position / Tempo** (giving ground, dropping prone, taking a defensive ward),
    2. **Tool / Asset / Load** (jettisoning a heavy pack, sacrificing a shield rim, dropping loot), or
    3. **Somatic / Expressive Strain** (taking immediate Fatigue or social penance to prevent structural collapse).

#### 2. Time-Horizon Agency Contraction

- **Research Anchor:** Available bailout bandwidth shrinks as time compresses:
  - _Hours / Minutes (Exploration & Travel):_ Wide agency—actors can adjust pace (`-10%`), shed load (`-50%`), set work-rest cycles, or perform 4-move social corrective rituals.
  - _Seconds (`0.4–3 s` Crisis Time Exchanges):_ Bandwidth contracts to `2.0–2.1` serial options; non-forceful verbal persuasion fails once spatial encroachment occurs (`OR = 0.815–1.716` n.s.), leaving only physical separation or immediate tactical concessions.
  - _Sub-Second / Terminal Breach (`<200 ms` or Unwarned Gas/Submersion):_ Voluntary re-planning drops to zero; survival depends entirely on prior posture, armor, or pre-established precautions.
- **Design Space:** Our dual-mode architecture (`Adventuring Time` General Actions vs. `Crisis Time` rounds) naturally mirrors this contraction. In Adventuring Time, players can negotiate wide narrative concessions or abort tasks; in Crisis Time, choices must stay tightly bounded (1–2 cards offered or a binary Yield/Resist); and if a character walks into a terminal hazard after ignoring telegraphed precautions, post-hoc hand defense can be restricted or barred.

#### 3. "Rescuers Inherit the Crisis" (Asymmetric Triage & Extraction Burden)

- **Research Anchor:** Saving an incapacitated or cliff-bound ally is never a free action:
  - Dragging an `80.2 kg` casualty just `48 m` (`87 s`) drives a single rescuer to near-maximal cardiovascular and anaerobic exhaustion (`184 bpm` HR, `9.4 mmol/L` blood lactate, Borg RPE `17`), governed by anaerobic capacity (`r = -0.78`) and maximal strength (`r = -0.69`).
  - Under fire (TCCC Care Under Fire), complex treatment is prohibited to prevent provider casualties; in street confrontations, forceful third-party intervention halves violence continuation for `3 s` (`OR = 0.416`) but decays to insignificance by `6 s` (`OR = 1.430` n.s.) unless sustained.
  - Rushed or ignorant field interventions actively worsen outcomes (`90–98%` of snakebite victims receive harmful tourniquets causing gangrene; leaving iced sheets on an EHS victim `>6 min` without re-wetting flips cooling into `+50–75 W` heat gain; rough handling in severe hypothermia triggers fatal arrhythmias).
- **Design Space:**
  - _Shared Bandwidth on Crisis Clocks:_ Stabilizing a `Severity 4` ally in Crisis Time should physically lock the rescuer's cards/actions onto the victim's card (e.g., holding 2 cards on `Mortal Bleedout` to pause the clock, or bearing massive `Burden` to drag them out).
  - _Stabilization vs. Botched Field Care:_ Out-of-combat `Task:` checks on severe consequences (envenomation, heat stroke, hypothermia, deep trauma) can distinguish between **proper stabilization** (requiring the right knowledge/tools) and **desperate/improvised field aid** (which halts the immediate death clock at the cost of inflicting a secondary complication or lingering injury).

#### 4. Social & Group Contagion Thresholds

- **Research Anchor:** Group cohesion exhibits sharp non-linear contagion cliffs:
  - In street violence, a single combatant stumbling or falling triggers a `<2 s` simultaneous group "forward panic" burst.
  - In military companies, once peer desertion begins, endogenous social contagion overwhelms baseline mortality covariates, while proactive leader status pushes (`1.24/min`) buffer team overload.
- **Design Space:**
  - _Morale & Rout Contagion for NPCs/Companions:_ When a visible peer or leader suffers a `Severity 3–4` consequence (or flees/falls prone), it can act as a direct cliff trigger on nearby allies or enemies—either forcing an immediate composure challenge or allowing attackers to surge against a staggered target.
  - _Leadership Buffering:_ Leader characters can spend `Blue`/`Red` bandwidth (proactive status pushes) to shield allies from panic contagion.
