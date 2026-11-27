---
title: "Pre-Gunpowder Armor Protection and Combat Dynamics"
doc_type: "synthesis"
track: "verisimilitude"
origin: "AI synthesized"
epistemic_status:
  confidence: "medium"
  vetted_by_human: false
  vetting_notes: "Genre-portable synthesis built from vaulted empirical extractions on pre-gunpowder armor metallurgy, textile/hide, mail, lamellar/brigandine, shields, weapon kinematics, BABT, ergonomics, and clinical trauma. Split reference lookup tables and ordinal tier rubric into companion armor-protection-reference-matrices.md; institutional-library cells (Williams 2003) and unvaulted regimes remain explicitly marked TBD."
---

# Pre-Gunpowder Armor Protection and Combat Dynamics

This synthesis integrates empirical findings on pre-gunpowder armor metallurgy, textile and hide mechanics, mail weaves, lamellar/brigandine construction, active shields, weapon impact kinematics, behind-armor blunt trauma (BABT), armored ergonomics, and clinical trauma timelines into a **rules-independent Casual Realism foundation** for grounded combat design. Gunpowder firearms and modern synthetic/ceramic ballistic vests are excluded as direct armor models.

> **Reference Lookup Tables:** For the full `0–10` ordinal tier rubric, `Band A/B/C` attack quality definitions, and multi-axis lookup matrices (passive armor classes × attack modalities, active shield archetypes, and clinical consequence coupling), see [armor-protection-reference-matrices.md](armor-protection-reference-matrices.md).

---

## 1. Passive Worn Armor vs. Active Shields

Pre-gunpowder protection operates through two physically distinct mechanisms that cannot be collapsed into a single additive resistance value:

1. **Passive Worn Armor (Classes 1–6):** Forms a posture-independent anatomical shell (divided into **Main Surface**, **Articulated Seam/Voider**, and **Open Void** zones) that continues to intercept threats even inside the `~200 ms` motor point of no return where voluntary cancellation is biologically impossible[^tempo-point-of-no-return-and-pivots], across visual occlusion, or during multi-threat overload[^duel-bioenergetics-bind-fatigue]. Its trade-off is continuous whole-body locomotor, respiratory, joint-ROM, sensory, and thermal burden[^ergonomics-jaquet-harness-specs-locomotion][^helmet-visual-restriction][^helmet-encapsulated-thermal-strain].
2. **Active Shield Interception (Class 7: 7a–7e):** Forms a directional, mobile spatial plane held outside the body envelope. Experimental archaeology demonstrates that **active angling** against incoming cuts deflects blows off the iron shield boss with zero shield damage while twisting the striker's arm, whereas **passive shield presentation** suffers deep rim cleavage (`4.4 cm` cut, severed rawhide rim, `2`-place plank splintering)[^shield-warming-2016-active-vs-passive][^warming-2016-boss-trial6]. Shields impose unilateral shoulder isometric fatigue (`1.4–1.9×` torso walking cost for hand mass; shoulder is the most fatigable joint)[^shield-shoulder-endurance-hand-load] and forward visual occlusion, while failing outside their instantaneous intercept arc or inside `<200–400 ms` reaction floors[^tempo-point-of-no-return-and-pivots][^incapacitation-strikes-hemorrhage-thorax-skull].

---

## 2. Non-Linear Material × Modality Matrix

### Empirical Mechanism & Thresholds

Armor and weapon physics are governed by **material-by-modality mismatches** rather than linear subtraction:

- **Textile (`Class 1`) vs. Point Geometry:** Unquilted edge-sewn linen (`16–40 × 365 g/m²`) stops bladeless or thick-ribbed points (`10/10` bounce on Tudor bodkin `F`; `8/10` on conical `H`; Type 7 `E` stalled at socket `28–62 mm` in straw) because yarn friction arrests narrow wedges once shaft diameter widens[^textile-linen-bodkin-arrest]. Yet the same `40`-layer linen (`27 mm`, `14.6 kg/m²`) fails cleanly to sharpened broad-bladed arrows (`254 ± 31 mm`, `6/6`) that sever yarns ahead of the socket[^textile-linen-broadhead-sharpness-obliquity].
- **Hide & Leather (`Class 2`) Inversion:** Hydrothermal processing alters collagen radically: unboiled veg-tan leather yields easily to `~40 J` bolts (`>250 mm` est. flesh, `>200 mm` when waxed) and boiled veg-tan leather (`1–2 min`) turns brittle (`<1 J` Charpy, `3 N/mm²` tensile) and shatters (`~350 mm` est. flesh)[^rawhide-charpy-barcol-vs-leather][^cuir-bouilli-40j-trials]. Conversely, `8–12 min` boiled rawhide (_cuir bouilli_, `7.4 mm`, `8.8 kg/m²`) over thick aketon stops `~40 J` bolts completely (`0` clay cut, `1.6 ms` rebound)[^textile-leather-boiling-kinetics][^cuir-bouilli-40j-trials]. In `3`-layer `5.5 mm` compressed soling leather (`16.4 kg/m²`), head performance **inverts** relative to linen: narrow bodkin `E` (`28 ± 7 mm`) penetrates deeper than broadhead `C` (`16 ± 3 mm`, `p < 0.05`)[^soling-leather-82lb-trials].
- **Mail (`Class 3`):** Pairing `7.95 kg/m²` 4-in-1 mild-steel mail[^mail-historical-vs-repro-dimensions] with `≥3` linen layers (`~1.32 kg/m²`) negates sharp broadheads entirely, whereas `37 J` M8 bodkins wedge open riveted rings (via rivet shear or slender-wire break) or severely distort solid rings, penetrating `24.8–45.2 mm` across `3–8` linen layers (and `>20 mm` deeper when beeswaxed, `p < 0.05`) before `24` layers (`19 mm`) hold mean depth to `5.6 mm` (`2/10` at `12 mm`)[^mail-dynamic-37j-bodkin-broadhead].
- **Plate (`Classes 5–6`) & Restitution:** On rigid iron/steel, velocity-dependent restitution drops ($e: 1.0 \to \le 0.6$)[^melee-kinematics-cop-lost-ke-restitution], and `1410–1510` Fight Books record `0` two-handed edge cuts against full harness[^ergonomics-jaquet-fight-book-corpus]. Against `75–92 J` warbow arrows, flat `1.15 mm` wrought iron (`206 Hv`) fails (`70–100 mm` clay), `2 mm` charcoal-rolled iron (`180 Hv`) stops `75 J` Type 7 (`0 mm`) and holds `86–92 J` to `9–16 mm` non-fatal clay entry while transferring blunt energy, and `3.25 mm` puddle iron stops all arrows (`0 mm`)[^plate-wrought-iron-warbow-defeat][^plate-80j-blunt-transfer]. For projectile crossbows, chronographed pre-medieval `55.1 lb` _arcuballista_ (`50–51 m/s`) and torsion engines (`55–77 m/s`, `125–140 g`, `~189–415 J` calculated) bracket a wide impulse regime[^ballistics-dreyer-arcuballista-torsion], while `1,200 lb` Genoese siege crossbows (`460 yd` range) remain unchronographed (`~100 J` est. / `200 J` modern limit)[^ballistics-crossbows-nonchronographed].
- **Shields (`Class 7`):** Bare `9 mm` limewood splits in two under `72 lb` (`49 m/s`) arrows, whereas `2.5 mm` glued leather holds the board intact (`5–6 cm` entry, `~15–30 cm` cleavage)[^shield-riesch-72lb-arrow-trials]; angled boss presentation twists `1H` sword cuts with zero shield damage versus `4.4 cm` passive rim cleavage[^shield-warming-2016-active-vs-passive][^warming-2016-boss-trial6].

### Explicit Empirical Gaps (`TBD`)

- `TBD (pending Williams 2003 — Stage 2C)`: penetration energy (`J`) curves and thickness equations for quenched `300–400 VPH` steel across arrows, crossbows, and melee threats[^plate-metallurgy-empirical-gaps].
- `TBD (empirical gap — dynamic J/N impact datasets)`: lamellar/brigandine under all 5 modalities[^lamellar-brigandine-empirical-gaps]; standalone quilted gambeson melee cuts/thrusts[^textile-leather-empirical-gaps]; `>37 J` warbows, crossbows, and sword/spear thrusts on riveted mail[^mail-empirical-gaps]; instrumented sword/poleaxe/mace and `300–1,200+ lb` crossbow `m/s` and `J`[^ballistics-empirical-gaps]; and dynamic trials on bucklers, kites/heaters, _scuta_, and pavises[^shield-empirical-gaps].

### Casual Realism Design Constraint (Genre-Portable)

A grounded combat model must evaluate **armor class × attack modality** using distinct material-interaction regimes rather than a single flat armor rating. Textile and mail invert against broad cutting edges vs. narrow wedging points; rigid plate neutralizes open-measure cuts while transferring percussive shock; and active shields depend on angular presentation rather than static wall thickness.

---

## 3. Attack Quality, Alignment & Deflection Thresholds

### Empirical Mechanism & Thresholds

- **Band A (Fatigue, Alignment & Blade Flex):** Lower-body exhaustion reduces terminal impact force by up to `70%` (`43 → 13 g`) and spikes RT variability `+14.7%`[^duel-bioenergetics-bind-fatigue], while `~35 kg` armored rounds cut hand swing speeds `-34.3%` to `-38.3%`[^ballistics-stab-forces-buhurt-kinematics]. Edge sharpness governs textile entry: blunt Head A bounced `4/6` times on `16 × 365` linen where sharpened A penetrated `12/12` (`217 ± 49 mm`)[^textile-linen-broadhead-sharpness-obliquity]. Off-CoP strikes kick the hilt (`F_H/F_T = (r-Q)/(Q+x)`), and flatwise blade impacts bend `>100°` (`~1%` swing energy) without transmitting cutting force[^melee-kinematics-cop-lost-ke-restitution].
- **Band B (Momentum, Follow-Through & Tip Geometry):** Closing velocity (`+10 mph`) increases `1 kg` inelastic lost KE `+40%` (`87 → 122 J`), pulling optimal strike location inward toward COM[^melee-kinematics-cop-lost-ke-restitution]. Two-handed spear thrusts (`362–1,120 N`) add post-impact body-mass follow-through[^ballistics-spear-throw-and-thrust]. Beeswax lubrication on M8 bodkins adds `>20 mm` mean mail+linen penetration (`25.5 → 53.3 mm` riveted at `8` layers)[^mail-dynamic-37j-bodkin-broadhead].
- **Obliquity Divergence Across Materials:** Unquilted linen shows **zero** penetration loss at `45°` obliquity for sharp broadhead `C` (`259 ± 32 mm` vs. `258 ± 33 mm` at `0°`) and `1` leather + `28` linen swings inward (`38.2` vs. `38.5 mm`)[^textile-linen-broadhead-sharpness-obliquity][^textile-leather-linen-composite]. By contrast, hard-faced boiled rawhide ricochets `~40 J` bolts at `30°` (`0.29 ms`, `0` injury)[^cuir-bouilli-40j-trials], and `2 mm` wrought iron shatters `86 J` Type 10 bodkins (`230–250 Hv`) at `60°` obliquity (whereas `1.15 mm` plate is defeated at `40°–60°`)[^plate-wrought-iron-warbow-defeat]. At `10 m`, yawing warbow arrows out-penetrated zero-yaw `90°` air-cannon shots (`100` vs. `80 mm` on `1.15 mm`; `9–16` vs. `0–13 mm` on `2 mm`)[^ballistics-warbow-crowley-yaw-buckling].

### Explicit Empirical Gaps (`TBD`)

- `TBD (pending Williams 2003 — Stage 2C)`: critical ricochet angles (`°`) on curved `300–400 VPH` steel plates[^plate-metallurgy-empirical-gaps].
- `TBD (empirical gap — edge-alignment obliquity & draw-cut curves)`: controlled blade-edge obliquity, draw-cut pullback angles, and thrust-buckling thresholds across steel, mail, leather, and linen[^melee-kinematics-cop-lost-ke-restitution][^ballistics-empirical-gaps].

### Casual Realism Design Constraint (Genre-Portable)

Attack quality shifts outcomes non-uniformly by material: oblique incidence deflects `~40 J` bolts off hard-faced _cuir bouilli_ (`30°`)[^cuir-bouilli-40j-trials] and shatters `86 J` bodkins on flat `2 mm` wrought iron (`60°`)[^plate-wrought-iron-warbow-defeat], yet offers negligible protection against sharp broadheads slicing textile weaves (`45°`)[^textile-linen-broadhead-sharpness-obliquity], while critical ricochet angles on curved `300–400 VPH` steel plate[^plate-churburg-metallurgy-shift] remain `TBD (pending Williams 2003 — Stage 2C)`[^plate-metallurgy-empirical-gaps] and blade-edge obliquity curves remain `TBD (empirical gap)`[^melee-kinematics-cop-lost-ke-restitution]. Poor alignment, fatigue, or retreating movement collapses delivered energy into harmless grazing contact, whereas committed closing velocity amplifies blunt and structural loading.

---

## 4. Separation of Breach from Behind-Armor Blunt Trauma (BABT)

### Empirical Mechanism & Thresholds

- **Why Soft-Kevlar Clay Standards Fail for Rigid Armor:** `44 mm` _Roma Plastilina 1_ clay reflects `.38 Special`/`.22 LR` handgun impacts on `7-ply Kevlar-29` over `40–50 kg` goats (`6%` lethality)[^babt-soft-kevlar-clay-negative-control]. Clay flows viscoplastically without elastic recovery and reaches peak depth faster than biological thoraces, and Hanlon & Gillich (2012) state explicitly that `"This correlation of BFS measures to BABT injuries still does not exist"` and warn it is unvalidated for hard plates[^babt-soft-kevlar-clay-negative-control]. Even on the biofidelic human `SurHUByx FEM` (`77 kg` male), `44 mm` BFD already corresponds to **`44.84%`** rib-fracture risk (`50%` at `46.38 mm` BFD; `40.7 mm` Bustamante & Cronin) and **`52.45%`** lung-injury risk (`50%` at `43.19 mm` BFD and `0.248 MPa/ms`)[^babt-surhubyx-44mm-rib-lung-risk].
- **Thoracic Viscoelasticity & Padding Attenuation:** Slow CPR (`0.25 m/s`, `38–51 mm`) requires only `100–600 N`, whereas `4–7 m/s` high-mass hub blows (`23.4 kg`, `50–70 mm`) generate `1,000–3,500 N` and frequent adult rib fractures (with middle-to-elderly chest stiffness dropping `3–4×`, `Fel15` `280 → 183 N`)[^babt-pmhs-hub-cpr-age-cartilage]. Beneath armor, stopping distance $d$ inversely scales average deceleration force ($W = F \times d$: `30 mm` vs. `3 mm` aketon cuts force to `1/10`)[^textile-aketon-work-distance]. Beneath `7.4 mm` boiled rawhide at `~40 J`, thick `7.8 kg/m²` aketon gave `0` plasticine cut (`12 mm` dent), whereas thin aketon allowed a `19 mm` wound[^cuir-bouilli-40j-trials]. Rigid `2 mm` wrought iron (`180 Hv`) under `75–92 J` arrows deformed minimally and transferred energy widely into backing, matching the UK HSE `80 J` non-penetrating blunt lethality benchmark[^plate-80j-blunt-transfer].
- **Cranial BABT & Coupling Reversal:** On `4 m/s` (`1.5 m`) manikin drops, barehead impacts hit `411 G` / `HIC15 1473` (`>99%` AIS3/4 concrete), web-belt `Basic` suspension cut this to `138–197 G` / `HIC15 566–644` (`62–68%` AIS3 concrete), and suspension + foam (`Advanced`) dropped to `69–75 G` / `HIC15 211–339` (`10–28%` AIS3 concrete)[^babt-helmet-liner-endurance-concussion]. Cranial fracture occurs above `-0.4%` compressive strain, with `HIC15 < 519` (`AIS 1`), `520–899` (`AIS 2`, `<1 h` LOC, linear fracture), and `>1860` (`AIS 6`)[^babt-helmet-coupling-reversal-hic]; rotational shear drives diffuse concussion (`~98–105 g`, `5,022–6,432 rad/s²` football benchmarks)[^babt-helmet-liner-endurance-concussion]. Crucially, **rigid-applique coupling reversal** occurs when high impact energy outpaces pad lateral load-spreading: across the `N = 20` (`7-pad` + `5-pad`) `5 mm` ceramic-applique series, `14/20` (`70%`) suffered critical fractures (`>0.35 MPa` ICP)—including `100%` of `7-pad` `7.62×39` and all `7.62×51` shots vs. `2.8×` lower mean ICP in `5-pad` off-pad `7.62×39`—whereas thickening the rigid shell (`5 → 7 mm`) cut ICP **`7×`** (`<0.31 MPa`)[^babt-helmet-coupling-reversal-hic]. Similarly, `2–3×` thicker helmet padding stays compliant across both low and high impact energies[^babt-helmet-liner-endurance-concussion].

### Explicit Empirical Gaps (`TBD`)

- `TBD (empirical gap — biological/PMHS thoracic BABT behind mail+gambeson or rigid steel cuirass; instrumented replica medieval steel-helmet drop g/HIC/rad/s²; paywalled VCmax = 1.0 m/s primary Kroell/Bir papers)`[^babt-empirical-gaps].

### Casual Realism Design Constraint (Genre-Portable)

Breach and BABT must be resolved as **independent injury pathways**. Unbreached armor still permits Band 1–3 blunt injury (rib/sternal fracture, pulmonary contusion, concussion, knockdown) whenever transmitted kinetic impulse exceeds underlying padding capacity, shell stiffness (`5→7 mm` scaling)[^babt-helmet-coupling-reversal-hic], or cranial/thoracic tolerance[^babt-surhubyx-44mm-rib-lung-risk][^babt-pmhs-hub-cpr-age-cartilage]—while thick aketons[^cuir-bouilli-40j-trials][^textile-aketon-work-distance] and compliant suspension+foam liners[^babt-helmet-liner-endurance-concussion] remain the primary decouplers between kinetic arrest and internal trauma.

---

## 5. Zone Coverage Heterogeneity & Gap-Seeking Mechanics

### Empirical Mechanism & Thresholds

- **Anatomical Thickness & Coverage Gradients:** Historical plate harnesses concentrate mass over central/cranial zones (`2.6–3.7 kg` breastplates/backplates, `2.87–5.9 kg` helms, `~2 mm` breastplate fronts) while thinning peripheral limbs (`0.7–0.8 mm` cuisses/legs on `A.22`, max `1.5 mm`)[^plate-churburg-component-masses][^plate-historical-thickness-hardness][^ergonomics-jaquet-harness-specs-locomotion] and leaving flexible **Seam-Voiders** (`8 mm` riveted mail armpit/groin gussets)[^ergonomics-jaquet-harness-specs-locomotion] and **Open Voids** (open face, eye-slits/breath, inner elbow, wrists, hands, soles, neck/coif seam, rear armpit, buttocks, knee back)[^ergonomics-jaquet-fight-book-corpus][^yielding-fechtbuch-shield-tactics]. In brigandine/lamellar, tailored L-shaped armpit plates and stitched mail back patches mitigate gaps at joints and seams[^lamellar-vilnius-geometry-overlap][^brigandine-italian-architecture-evolution].
- **Anti-Armor Gap-Seeking (`1410–1510` Corpus):** Across `13` armored foot-combat treatises (`36` MSS), `0` two-handed grip edge cuts occur[^ergonomics-jaquet-fight-book-corpus]. Instead, fighters shorten their grip to **half-sword** (`41×` _ansetzen_, `26+10×` _stechen_ into face, under shoulders, hand hollows, behind gloves, elbow/knee joints, groin, and soles)[^ergonomics-jaquet-fight-book-corpus], execute **pommel strikes** (`9×` in _Shortened sword_; pommel strikes to the unprotected face bypass cuirass/skull-cap)[^ergonomics-jaquet-fight-book-corpus][^yielding-fechtbuch-shield-tactics], **lift articulated visors** to expose the unprotected face[^yielding-fechtbuch-shield-tactics], **throw/grapple** (`"Close to half of all techniques"` corpus-wide)[^ergonomics-jaquet-fight-book-corpus], or apply **rotational elbow pushes** exposing rear voids[^yielding-fechtbuch-shield-tactics]. Even unarmored skeletal geometry exhibits sharp heterogeneity: `2H` spear thrusts slip into `20–30 mm` intercostal spaces (`0–326 mm` DoP) while stopping on the scapula (`≤150 mm`)[^ballistics-spear-throw-and-thrust], and the orbital roof, temporal squama, and cribriform plate are far weaker than the `980–1,334 N` parietal bone[^incapacitation-strikes-hemorrhage-thorax-skull].

### Explicit Empirical Gaps (`TBD`)

- `TBD (pending Williams 2003 — Stage 2C)`: comprehensive historical anatomical thickness (`mm`) distributions across breastplates, flanks, visors, and limb plates[^plate-metallurgy-empirical-gaps].
- `TBD (empirical gap — quantitative surface-area % void maps per harness class)`.

### Casual Realism Design Constraint (Genre-Portable)

Heavy rigid armor does not confer uniform invulnerability; it creates a **steep spatial protection gradient** that redirects combat from open-measure cutting toward close-measure precision thrusts, grappling, throws, and visor/rear-void exploitation—where even `12.5 mm` of penetration into a neck void threatens the carotid artery (`5–10 s` LOC)[^mail-dynamic-37j-bodkin-broadhead][^incapacitation-strikes-hemorrhage-thorax-skull].

---

## 6. Active Shield Timing vs. Passive Armor Baseline Across Sub-Second Windows

### Empirical Mechanism & Thresholds

- **`<200 ms` Ballistic / Terminal Breach:** Voluntary motor cancellation becomes biologically impossible at `~200 ms` prior to muscle onset[^tempo-point-of-no-return-and-pivots]; once an attacker wins distance (`broken distance`), defensive success falls below `<1%`[^yielding-fechtbuch-shield-tactics]. Inside this window, active shield re-angling is impossible: only passive worn armor or an already-interposed static shield intercepts the blow—and a passive round-shield presentation splits (`4.4 cm` cut, severed rawhide rim, `2`-place inner splinter)[^shield-warming-2016-active-vs-passive][^warming-2016-boss-trial6].
- **`192.3 ms` Haptic / Reflexive Bind (vs. `~200 ms` Motor Point of No Return):** Cutaneous mechanoreceptors transduce in `~2 ms` (vs. `~50 ms` retinal phototransduction)[^duel-bioenergetics-bind-fatigue], yielding `192.3 ms` mean tactile simple RT (vs. `206.9 ms` visual) with zero latency cost under divided attention (pre-attentive processing)[^yielding-fechtbuch-shield-tactics] whereas visual RT slows `+14.7 to +29.1 ms`[^duel-bioenergetics-bind-fatigue][^yielding-fechtbuch-shield-tactics]. Physical weapon/shield contact preserves `192.3 ms` pre-attentive adjustments before visual divided-attention bottlenecks, while voluntary motor cancellation becomes biologically impossible once a movement reaches `~200 ms` prior to muscle onset[^tempo-point-of-no-return-and-pivots].
- **`400 ms–2 s` Exchange Window:** Offensive strikes span `430–660 ms`, while trained real defensive blocking RT takes `~300–400 ms` (lab video choice RT `552 ms` vs. `657 ms` novice; `96%` vs. `80%` accuracy at frame 7 (`33 ms/frame`) temporal occlusion)[^incapacitation-strikes-hemorrhage-thorax-skull], and compensatory balance stepping executes a `260–350 ms` liftoff plus `180–200 ms` swing[^balance-step-clinch-concussion]. Within this window, active angled shield boss deflection halts momentum with zero shield damage and twists the attacker's arm—provided the defender's feet are planted (moving feet while parrying heavy polearms causes knockdown flat)[^shield-warming-2016-active-vs-passive][^warming-2016-boss-trial6]. Any blow bypassing the shield arc (`right flank`, `lower legs`) resolves directly against passive worn armor (`Classes 1–6`)[^shield-carpentry-tapering-kite-pavise].

### Explicit Empirical Gaps (`TBD`)

- `TBD (empirical gap — instrumented active-deflection vs. passive-cleavage timing across bucklers, strapped heaters/kites, scuta, and pavises)`[^shield-empirical-gaps].

### Casual Realism Design Constraint (Genre-Portable)

Active shields and passive armor occupy **non-overlapping agency windows**: shields provide superior forward deflection (`Tier 5` vs. cuts)[^shield-warming-2016-active-vs-passive][^warming-2016-boss-trial6] when the defender has `~300–400 ms` visual anticipation[^incapacitation-strikes-hemorrhage-thorax-skull] or `192.3 ms` tactile contact[^yielding-fechtbuch-shield-tactics] and stable footing[^shield-warming-2016-active-vs-passive], but collapse to vulnerable static barriers (`Tier 2`)[^shield-warming-2016-active-vs-passive] or are bypassed entirely inside `<200 ms` terminal breaches[^tempo-point-of-no-return-and-pivots], multi-angle feints, or blind flanks—where only passive worn armor still protects.

---

## 7. Cumulative Armor & Shield Structural Degradation Rates

### Empirical Mechanism & Thresholds

- **Wooden & Hide-Faced Shields (`Class 7`):** An uncovered `9 mm` limewood shield (`90 cm`) split in two halves under single `72 lb` (`49 m/s`) bodkin/broadhead hits (`10–11 cm` penetration), whereas `2.5 mm` fish-glued cow leather held the board together despite `~15–30 cm` cleavage per hit[^shield-riesch-72lb-arrow-trials]. Passive presentation of a center-grip wooden round shield with rawhide rim severed the rawhide rim and splintered the inner plank in `2` places (`4.4 cm` deep cut) on a single trial[^shield-warming-2016-active-vs-passive][^warming-2016-boss-trial6]. In era-bounded Bronze Age controls, `3.5–4 mm` boiled/waxed leather degraded and folded onto the bearer's arm after `~25` bronze sword strokes[^shield-bronze-age-controls].
- **Mail, Brigandine & Leather (`Classes 2–4`):** Repeated `37 J` bodkin hits open riveted mail rings (rivet shear or slender-wire break) and distort solid rings; repairing `1` broken solid ring requires cutting and replacing `4` surrounding riveted rings[^mail-dynamic-37j-bodkin-broadhead]. In compressed `5.5 mm` leather, hits `<25 mm` from a prior shot hole or edge crack to the rim and lose shaft friction[^soling-leather-82lb-trials]. Brigandines collapse into loose plates when textile/leather carriers rot or tear, requiring full guild re-riveting (`clavare de novo`)[^brigandine-italian-architecture-evolution].
- **Helmets & Invisible Suspension Fatigue (`Classes 5–6`):** Repeated top-drop impacts (`3.6 kg` impactor) on Type I suspension-belt helmets reveal a sharp nonlinear endurance threshold: `10` blows at `≤43.1 J` (`1.22 m`) drift only `~5%` (`2.53 → 2.66 kN`), whereas above `1.52 m`, force stays stable for `n ≤ 3` blows, climbs sharply at `n ≥ 4`, and exceeds the `4.45 kN` failure cap by `n ≥ 5`—with **zero visible external damage**[^babt-helmet-liner-endurance-concussion].

### Explicit Empirical Gaps (`TBD`)

- `TBD (empirical gap — multi-hit strike-count failure curves for Iron Age/medieval wooden shields, riveted mail seams, brigandine rivet/lace shear N, wet rawhide % loss, and steel plate denting/visor-hinge jamming)`[^shield-empirical-gaps][^lamellar-brigandine-empirical-gaps][^textile-leather-empirical-gaps].

### Casual Realism Design Constraint (Genre-Portable)

Equipment degradation follows **step-function structural failure**, not smooth hit-point erosion: un-faced wood splits catastrophically on perpendicular hits, leather-faced boards accumulate internal grain cleavage while holding together[^shield-riesch-72lb-arrow-trials], mail develops localized breached pockets requiring multi-ring repair[^mail-dynamic-37j-bodkin-broadhead], and Type I suspension-belt helmets can suffer invisible suspension/anchor collapse after `4–5` heavy blows even when the outer shell appears intact[^babt-helmet-liner-endurance-concussion].

---

## 8. Anti-Armor Commitment, Transition Latency & Failure Exposure

### Empirical Mechanism & Thresholds

- **Reach Compression & Dagger Exposure:** Half-swording shifts the grip onto the blade middle to maximize point control and crossing leverage (`niente` at tip vs. `meno` at middle), sacrificing reach and two-handed cut velocity[^yielding-fechtbuch-shield-tactics]. Closing from blade measure (_Krieg_) into _Ringen am Schwert_ / _stretto_ bypasses plate deflection via joint locks (_chiave forte_) and throws (`~50%` of Fight Book plays across spear, poleaxe, sword, and dagger)[^yielding-fechtbuch-shield-tactics][^ergonomics-jaquet-fight-book-corpus].
- **Armored Pivot, Retreat & Stamina Penalties:** Armored `90°`/`180°` turning/pivot durations in `35 ± 5 kg` / `39.8 kg` plate are **`TBD (empirical gap)`** (no vaulted primary pivot-timing trials exist)[^ergonomics-askew-locomotor-respiratory][^ergonomics-jaquet-harness-specs-locomotion], although distal foot mass imposes `4–6×` torso metabolic cost[^tempo-point-of-no-return-and-pivots] and rotational elbow redirection exposes unarmored rear voids (armpit, coif base, buttocks, knee back) to immediate strike from behind (recovery pace count **`TBD [empirical gap]`**)[^yielding-fechtbuch-shield-tactics]. Backward retreat (_"flying back"_) incurs `+30%` metabolic cost (`-15%` mechanical efficiency) and is overtaken by forward attackers[^yielding-fechtbuch-shield-tactics].
- **Burst Cadence & Stumble Reversion:** High-intensity weapon exchanges last `1.48 ± 0.35 s` to `1.74 ± 0.32 s` (boxing punching means) / `1.7 ± 0.4 s` (sabre) to `17.9 ± 3.1 s` (épée), separated by `15.1–16.0 s` mean recovery pauses in fencing (`15.5 ± 5.5 s` épée, `15.1 ± 3.7 s` foil, `16.0 ± 3.0 s` sabre; discrete phosphagen/glycolytic/aerobic bracket boundaries **`TBD`**)[^duel-bioenergetics-bind-fatigue]. Mechanical crossbows draw in `12 s` (`1 bolt/min`, windlass) or `35 s` (`2 bolts/3 min`, cranequin; `<2 bolts/min` ceiling) vs. `6 aimed arrows/min` for a longbow (`10–12 un-aimed arrows/min`; warbow/short-bow shot-cycle distributions **`TBD`**)[^ballistics-crossbows-nonchronographed][^tempo-bioenergetic-windows-rof]. Under cumulative fatigue, isometric clinching (`4.06 ± 2.27 s`) rises to `22.9%` of interactions, `30.8%` of responders revert from single-step balance recovery (`260–350 ms` liftoff + `180–200 ms` swing) to multi-step stumbles, and missed committed strikes past `~200 ms` cannot be aborted[^balance-step-clinch-concussion][^tempo-point-of-no-return-and-pivots].

### Explicit Empirical Gaps (`TBD`)

- `TBD (empirical gap — laboratory motion-capture transition latencies for armored half-swording, grappling entry, and post-miss heavy polearm/two-handed axe recovery times)`[^ballistics-empirical-gaps].

### Casual Realism Design Constraint (Genre-Portable)

Anti-armor tactics impose **symmetric commitment costs**: closing to half-swording or grappling trades standoff reach for close-quarters joint-lock/throw exchanges and `4.06 ± 2.27 s` isometric clinches[^yielding-fechtbuch-shield-tactics][^balance-step-clinch-concussion]; turning or missing heavy commitments in plate locks in strikes past `~200 ms`[^tempo-point-of-no-return-and-pivots] and exposes unarmored rear voids (armpit, coif base, buttocks, knee back)[^yielding-fechtbuch-shield-tactics] (with exact armored `90°`/`180°` pivot durations and recovery pace counts **`TBD [empirical gap]`**); and multi-second sustained exchanges (`1.48 ± 0.35 s` to `1.74 ± 0.32 s` boxing punching means / `1.7 ± 0.4 s` sabre to `17.9 ± 3.1 s` épée) force mandatory recovery pauses (`15.1–16.0 s` fencing means) or `30.8%` balance-reversion stumbles[^duel-bioenergetics-bind-fatigue][^balance-step-clinch-concussion].

---

## 9. Ergonomic, Respiratory, Thermal & Sensory Feedback Thresholds

### Empirical Mechanism & Thresholds

- **Mass Distribution & Joint ROM:** Full 15th-century harnesses span `18–40 kg` (`20–26 kg` field avg; `35 ± 5 kg` replica)[^ergonomics-jaquet-harness-specs-locomotion][^ergonomics-askew-locomotor-respiratory], increasing walking metabolic cost `2.1–2.3×` (`+66%` when doublet-laced at `39.8 kg`) and running cost `1.9×` (cutting peak aerobic run speed `12 → 10 km/h`)[^ergonomics-jaquet-harness-specs-locomotion][^ergonomics-askew-locomotor-respiratory]. Distal foot mass drives `4–6×` torso metabolic cost: `8 kg` (`4 kg/foot`) raises $I_{\text{leg}}$ `+97%` and net rate `+48%` over `8 kg` waist (`8–16 kg` thigh `+14%`)[^ergonomics-browning-distal-limb-inertia][^tempo-point-of-no-return-and-pivots]. Maximal ROM drops `19.9°` on average (`-66.3°` shoulder flexion, `-64.9°` abduction, `-36.7°` elbow extension, `-21.4°` wrist flexion, `-30.3°` knee), while trunk bending remains nearly intact (`-2.3°`)[^ergonomics-jaquet-gait-rom].
- **Ventilation & Encapsulated Thermal Collapse:** Tight upper-torso strapping cuts `FVC` and `FEV1.0` `~150 mL` (`~5%` $\dot{V}\text{O}_{2\max}$ drop; `-100 mL` adds `~20%` $\text{O}_2$ cost at `90 L/min`)[^helmet-respiratory-restriction]; steel cuirasses hold tidal volume fixed (`p > 0.3`), forcing rapid shallow breathing (`p < 0.05`)[^helmet-respiratory-restriction]; and sealed facepieces accumulate `2.47–2.50%` dead-space $\text{CO}_2$ (`tcPCO2 > 45 mmHg` in `40–50%` during light walking)[^helmet-respiratory-restriction]. In `33.4 kg` encapsulated `EOD9` + helmet trials (`21–37 °C` WBGT), tolerance drops to `10–60 min` (`19.1–27.6 min` at `5.5 km/h`; `69.4%` ending at `>90% HRmax` before `39 °C` core; `1.11–2.7 kg/h` sweat)[^helmet-encapsulated-thermal-strain]. Core heating of `+1 °C` leaves cognitive-motor tasks intact (`P > 0.05`), whereas `+2 °C` (`39.2–39.3 °C`) degrades complex visuomotor tracking `-10.5%` (euhydrated) to `-16.2%` with `>2×` arithmetic errors at `-2%` dehydration (`-4%` dehydration causes severe impairment and doubles load penalties)[^heat-hyperthermic-dehydration-thresholds].
- **Visual & Acoustic Constriction:** Facial cage bars/visors degrade outer peripheral reaction (`52.5°–65.5°` rings) and lower quadrants (`p < 0.001`), while lower-face obstruction shifts lower visual angle threshold `+8.9°` (`11.4° → 20.3°`), cutting upright target visibility `~20%` and forcing downward head tilt (`6/9`)[^helmet-visual-restriction]. Ear-covering headgear attenuates `4–8 kHz` `>20 dB HL`, raises azimuthal localization error `24.7° → 42.6°`, multiplies front-back confusions `5×`, and double protection collapses localization to `14%–18%` (`12.5%` chance), while open-air steel-on-steel impacts reach `147–148 dB SPL` (`>140 dB` ceiling)[^helmet-acoustic-attenuation-and-impacts].

### Explicit Empirical Gaps (`TBD`)

- `TBD (empirical gap — slotted steel visor Goldmann ±° perimetry; ≥90 L/min unvalved visor respiration; internal ear-canal dB SPL inside struck steel helmet; controlled steel+gambeson chamber °C/hr thermal curves)`[^helmet-sensory-thermal-gaps].

### Casual Realism Design Constraint (Genre-Portable)

Heavy enclosed armor trades **acute protection for compounding endurance, sensory, and thermal ceilings**: distal limb mass and thoracic restriction accelerate anaerobic exhaustion (`5–10 min` heavy exertion)[^ergonomics-ricciardi-torso-vest-strain]; closed visors and ear-covering helms selectively blind lower/far-peripheral angles (`>52°`, `+8.9°` downward)[^helmet-visual-restriction] and induce `5×` front-back auditory confusion (`24.7°→42.6°`)[^helmet-acoustic-attenuation-and-impacts]; and encapsulated heat storage caps sustained exertion (`10–60 min`)[^helmet-encapsulated-thermal-strain] and degrades complex visuomotor control once core temperature reaches `+2 °C` (`~39.2–39.3 °C`) or dehydration reaches `-2%` to `-4%` body mass[^heat-hyperthermic-dehydration-thresholds].
