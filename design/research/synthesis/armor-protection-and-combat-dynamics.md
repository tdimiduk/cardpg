# Armor Protection and Combat Dynamics

This synthesis integrates empirical findings on armor metallurgy, textile and hide mechanics, mail weaves, lamellar/brigandine construction, active shields, weapon impact kinematics, behind-armor blunt trauma (BABT), and clinical trauma timelines into a **rules-independent Casual Realism foundation** for grounded combat design.

> **Companion Syntheses:**
>
> - **Reference Lookup Tables:** For the full `0–10` ordinal tier rubric, `Band A/B/C` attack quality definitions, and multi-axis lookup matrices (passive armor classes × attack modalities, active shield archetypes, and clinical consequence coupling), see [armor-protection-reference-matrices.md](armor-protection-reference-matrices.md).
> - **Armored Ergonomics, Fatigue & Sensory Strain:** For metabolic load carriage, distal limb inertia, joint ROM restriction, armored combat strike-velocity decay, unilateral shield shoulder fatigue, respiratory/thermal collapse, and visual/acoustic occlusion, see [armored-ergonomics-fatigue-and-sensory-strain.md](armored-ergonomics-fatigue-and-sensory-strain.md).

---

## 1. Passive Worn Armor vs. Active Shields

Worn armor and shields operate through two physically distinct mechanisms that cannot be collapsed into a single additive resistance value:

1. **Passive Worn Armor (Classes 1–6):** Forms a posture-independent anatomical shell (divided into **Main Surface**, **Articulated Seam/Voider**, and **Open Void** zones) that continues to intercept threats even when the wearer is mid-action, visually occluded, or struck from an unguarded angle. Its trade-off is continuous whole-body locomotor, respiratory, joint-ROM, sensory, and thermal burden (detailed in [armored-ergonomics-fatigue-and-sensory-strain.md](armored-ergonomics-fatigue-and-sensory-strain.md)).
2. **Active Shield Interception (Class 7: 7a–7e):** Forms a directional, mobile spatial plane held outside the body envelope. In an `n = 1` experimental-archaeology plausibility trial of a Viking round shield, **active boss deflection** of a right-hand `1H` sword cut to the left head produced nil shield damage while twisting the striker's arm (`Trial 6`), whereas **less-active rim interception** (`Trial 5`; not a static fixture) suffered a `4.4 cm` deep rim cut, severed rawhide edging, and `2`-place local plank splintering[^warming-2016-boss-trial6]. Shields impose unilateral shoulder isometric fatigue and forward visual occlusion (see [armored-ergonomics-fatigue-and-sensory-strain.md](armored-ergonomics-fatigue-and-sensory-strain.md)), while failing outside their instantaneous intercept arc or when incoming strikes outrun defensive reaction time (unarmed karate blocking RT averages `~300–400 ms`; armed shield blocking RT `TBD`)[^incapacitation-strikes-hemorrhage-thorax-skull].

---

## 2. Non-Linear Material × Modality Matrix

### Empirical Mechanism & Thresholds

Armor and weapon physics are governed by **material-by-modality mismatches** rather than linear subtraction:

- **Textile (`Class 1`) vs. Point Geometry:** On unquilted edge-sewn linen swatches (`16–40 × 365 g/m²`, shot from unchronographed `76–82 lb` bows over straw bales—depth not equivalent to tissue), bladeless or thick-ribbed points mostly bounce at `16` layers (`10/10` on Tudor bodkin `F`; `9/10` on thick-ribbed `G`, with `1/10` at `120 mm`; `8/10` on conical `H`), whereas narrow Type 7 bodkin `E` still penetrates `28–62 mm` into straw across `16–32` layers (`11/11` and `6/6`) before stalling at the socket[^textile-linen-bodkin-arrest]. By contrast, `40`-layer linen (`27 mm`, `14.6 kg/m²`) fails to sharpened broad-bladed arrows (`254 ± 31 mm` into straw, `6/6`) that sever yarns ahead of the socket[^textile-linen-broadhead-sharpness-obliquity].
- **Hide & Leather (`Class 2`) Inversion:** Against `~40 J` air-gun bolts (explicitly below late-medieval longbow energy), natural and beeswax-lubricated veg-tan leather yield (`>250 mm` est. flesh; waxed leather allowed `88 mm` rear projection, `>200 mm` est. flesh), whereas boiled rawhide (_cuir bouilli_, `7.4 mm`, `8.8 kg/m²`) backed by a heavy `7.8 kg/m²` aketon (`16.5 kg/m²` total) arrests the bolt at `19 mm` rear projection with `0` plasticine cut (`12 mm` dent; thin aketon allowed `24 mm` projection and a `19 mm` plasticine wound)[^cuir-bouilli-40j-trials]. Against unchronographed `82 lb` bows over straw bales, `1` layer of modern roller-compressed shoe-sole leather (`5.5 mm`, `5.47 kg/m²`) fails `6/6` to all heads (`103–171 mm` into straw), while `3` layers (`16.5 mm`, `16.4 kg/m²`) **invert** head performance relative to linen—narrow bodkin `E` (`28 ± 7 mm`, `6/6`) penetrates deeper than broadhead `C` (`16 ± 3 mm`, `6/6`, `p < 0.05`)—though all `6/6` shots still reach shallow-organ depths (`<20 mm` tissue benchmarks; straw depth not equivalent to flesh)[^soling-leather-82lb-trials].
- **Mail (`Class 3`):** On `7.95 kg/m²` (stretched) slag-free mild-steel 4-in-1 alternating solid/riveted mail[^mail-historical-vs-repro-dimensions] over plain-weave linen and polyurethane foam, single `37 J` M8 bodkins wedge open centered riveted rings (via rivet failure or slender-wire break) or severely distort solid rings, penetrating `24.8–45.2 mm` (all-shots means) across `3–8` unwaxed linen layers; beeswax lubrication raises all-shots means to `44.8–45.0 mm` (`+9.0 mm` at `5` layers, `+20.2 mm` at `8` layers) and riveted-centered means by `>20 mm` (`39.8 → 62.5 mm`, `p = 0.0427` at `5` layers; `25.5 → 53.3 mm`, `p = 0.0052` at `8` layers), while `24` waxed layers (`19 mm`) still allow `5.6 mm` mean depth (`2/10` at `12 mm`)[^mail-dynamic-37j-bodkin-broadhead] _(caveat: `37 J` into foam on slag-free mild steel understates historical bloomery-iron mail vulnerability vs. warbows and crossbows; broadheads were not fired in the 2022 trials)_.
- **Plate (`Classes 5–6`):** In the `1410–1510` normative foot-duel Fight Book corpus (single combat, not battlefield warfare), the _Shortened sword_ treatise (`14` MSS, `42` techniques) records `0` two-handed grip edge cuts against full harness[^ergonomics-jaquet-fight-book-corpus]. Against `75–92 J` `140 lb` warbow arrows on **bare, flat, unannealed munitions-grade Victorian wrought-iron plates** over `35°C` Plastalina clay (inferior to `300–400 VPH` Milanese steel), `1.15 mm` puddle iron (`206 Hv`) fails (`100 mm` warbow clay depth for `86 J` Head 2; `70–80 mm` in `77.1–87.5 J` air-cannon controls), `2 mm` charcoal-rolled iron (`180 Hv`) stops `75 J` Type 7 (`0 mm`) and holds `86 J` Head 2 (`230–250 Hv`) and `92 J` bonemeal case-hardened Head 3 (`480–500 Hv`) to `9–16 mm` non-fatal clay entry, and `3.25 mm` puddle iron (`172 Hv`) stops all tested arrows (`0 mm`)[^plate-wrought-iron-warbow-defeat]. Heavy mechanical crossbows such as `1,200 lb` Genoese siege crossbows (`460 yd` range) remain unchronographed (`~100 J` est. / `200 J` modern limit)[^ballistics-crossbows-nonchronographed].
- **Shields (`Class 7`):** In Tier 4 unreviewed _EXARC_ trials (`N = 2` flat `9 mm` limewood boards, modern fibre-reinforced `72 lb` bow at `49 m/s`), bare limewood broke in two halves after two hits (bodkin + barbed broadhead), whereas `2.5 mm` fish-glued cow leather held the board intact (`5–6 cm` entry, `~15–30 cm` cleavage)[^shield-riesch-72lb-arrow-trials]; in an `n = 1` Viking round-shield plausibility trial, active boss deflection of a right-hand `1H` sword cut produced nil shield damage versus a `4.4 cm` rim cut and `2`-place local plank splintering under less-active rim interception[^warming-2016-boss-trial6].

### Explicit Empirical Gaps (`TBD`)

- `TBD (pending Williams 2003 — Stage 2C)`: penetration energy (`J`) curves and thickness equations for quenched `300–400 VPH` steel across arrows, crossbows, and melee threats[^plate-metallurgy-empirical-gaps].
- `TBD (empirical gap — dynamic J/N impact datasets)`: lamellar/brigandine under all 5 modalities[^lamellar-brigandine-empirical-gaps]; standalone quilted gambeson melee cuts/thrusts[^textile-leather-empirical-gaps]; `>37 J` warbows, crossbows, and sword/spear thrusts on riveted mail[^mail-empirical-gaps]; instrumented sword/poleaxe/mace and `300–1,200+ lb` crossbow `m/s` and `J`[^ballistics-empirical-gaps]; and dynamic trials on bucklers, kites/heaters, _scuta_, and pavises[^shield-empirical-gaps].

### Casual Realism Design Constraint (Genre-Portable)

A grounded combat model must evaluate **armor class × attack modality** using distinct material-interaction regimes rather than a single flat armor rating. Textile and leather invert against broad cutting edges vs. narrow wedging points; rigid plate neutralizes open-measure cuts while remaining vulnerable to gap-seeking and high-momentum blunt/melee impacts; and active shields depend on angular presentation rather than static wall thickness.

---

## 3. Attack Quality, Alignment & Deflection Thresholds

### Empirical Mechanism & Thresholds

- **Band A (Blunt Edges):** Edge sharpness governs textile entry: blunt Head A bounced `4/6` times on `16 × 365` linen where sharpened A penetrated `12/12` (`217 ± 49 mm`)[^textile-linen-broadhead-sharpness-obliquity]. _(For fatigue-induced strike-velocity collapse in armored and unarmored combat, see [armored-ergonomics-fatigue-and-sensory-strain.md](armored-ergonomics-fatigue-and-sensory-strain.md).)_
- **Band B (Follow-Through & Tip Lubrication):** In untipped wooden spruce spear trials, two-handed military thrusts into PermaGel™ generated `362–1,120 N` (`n = 11`, `39` thrusts, `2.80–6.26 m/s`), while separate uninstrumented practitioner thrusts into an adult horse thorax carcass (`n = 2`, `11` thrusts, `3.52–7.55 m/s`) demonstrated post-impact body-mass follow-through[^ballistics-spear-throw-and-thrust]. Beeswax lubrication on `37 J` M8 bodkins adds `>20 mm` to mean **riveted-ring** mail+linen penetration into foam (`39.8 → 62.5 mm`, `p = 0.0427` at `5` layers; `25.5 → 53.3 mm`, `p = 0.0052` at `8` layers; all-shots means `+9.0 mm` and `+20.2 mm`)[^mail-dynamic-37j-bodkin-broadhead].
- **Obliquity Divergence Across Materials:** Unquilted linen shows **zero** penetration loss at `45°` obliquity for sharp broadhead `C` (`259 ± 32 mm` vs. `258 ± 33 mm` at `0°`) and on `1` modern soling-leather + `28` linen layers (unchronographed `82 lb` bow, straw depth, `6/6`) the arrow swung inward on impact (`38.2 ± 9.4` vs. `38.5 ± 7.1 mm`)[^textile-linen-broadhead-sharpness-obliquity][^textile-leather-linen-composite]. By contrast, crushed-marble hard-faced boiled rawhide ricocheted a `~40 J` bolt at `30°` (`n = 1`, Trial 58; `0.29 ms`, `0` injury; below warbow energy)[^cuir-bouilli-40j-trials], and on flat unannealed munitions-grade wrought iron, `2 mm` plate shattered an `86 J` Type 10 bodkin (`230–250 Hv`) at `60°` (`n = 1`), whereas `1.15 mm` plate was defeated up to `40°` by `86 J` Head 2 and at `60°` by `92 J` case-hardened Head 3 (`480–500 Hv`)[^plate-wrought-iron-warbow-defeat].

### Explicit Empirical Gaps (`TBD`)

- `TBD (pending Williams 2003 — Stage 2C)`: critical ricochet angles (`°`) on curved `300–400 VPH` steel plates[^plate-metallurgy-empirical-gaps].
- `TBD (empirical gap — melee obliquity, draw-cut & thrust-buckling curves)`: controlled blade-edge obliquity, draw-cut pullback angles, and thrust-buckling thresholds across steel, mail, leather, and linen[^ballistics-empirical-gaps]; empirical validation of off-CoP hand shock, blade-flex energy loss, closing/parting velocity energy transfer, and steel-on-steel impact restitution ($e(v)$) also remains `TBD`.

### Casual Realism Design Constraint (Genre-Portable)

Attack quality shifts outcomes non-uniformly by material: in single-shot (`n = 1`) trials, oblique incidence deflected a sub-warbow `~40 J` bolt off crushed-marble hard-faced _cuir bouilli_ (`30°`)[^cuir-bouilli-40j-trials] and shattered an `86 J` bodkin on flat unannealed munitions-grade `2 mm` wrought iron (`60°`)[^plate-wrought-iron-warbow-defeat], yet offered negligible protection against sharp broadheads slicing unquilted linen (`45°`)[^textile-linen-broadhead-sharpness-obliquity], while critical ricochet angles on curved mid-15th-century Milanese quenched steel plate (`300–400 VPH`)[^plate-churburg-metallurgy-shift] remain `TBD (pending Williams 2003 — Stage 2C)`[^plate-metallurgy-empirical-gaps] and melee blade-edge obliquity, draw-cut, and thrust-buckling curves remain `TBD (empirical gap)`[^ballistics-empirical-gaps]. Blunt edges bounce off textile weaves that sharpened blades slice cleanly[^textile-linen-broadhead-sharpness-obliquity], whereas body-mass follow-through and tip lubrication deepen penetration[^ballistics-spear-throw-and-thrust][^mail-dynamic-37j-bodkin-broadhead].

---

## 4. Separation of Breach from Behind-Armor Blunt Trauma (BABT)

### Empirical Mechanism & Thresholds

- **Why Soft-Kevlar Clay Standards Fail for Rigid Armor:** `44 mm` _Roma Plastilina 1_ clay BFS was derived as a compliance pass/fail gate for `7-ply Kevlar-29` soft vests against `.38 Special`/`.22 LR` handgun rounds on `40–50 kg` goats (`0` armored goat deaths within `24 h`; the `6%` lethality figure comes from an unarmored blunt-impactor goat-thorax curve linked via `"some very tenuous relationships"`)[^babt-soft-kevlar-clay-negative-control]. Clay flows viscoplastically without elastic recovery and reaches peak depth faster than biological thoraces; Hanlon & Gillich (2012) state explicitly that `"This correlation of BFS measures to BABT injuries still does not exist"` and warn that hard-armor plates load the torso differently and remain unvalidated under this standard[^babt-soft-kevlar-clay-negative-control].
- **Thoracic Viscoelasticity & Padding Attenuation:** In unarmored human-thorax baselines (automotive `23.4 kg` circular-hub impacts at `4–7 m/s` vs. clinical CPR at `0.25 m/s`), comparable sternal deflections (`50–70 mm` vs. `38–51 mm`) generate `1,000–3,500 N` dynamically versus `100–600 N` quasi-statically, demonstrating pronounced thoracic viscoelasticity (adult rib fractures are frequent in both regimes)[^babt-pmhs-hub-cpr-age-cartilage]. Beneath `7.4 mm` boiled rawhide against `~40 J` bolts (sub-warbow energy), a heavy `7.8 kg/m²` aketon absorbed `19 mm` of rear projection with `0` plasticine cut (`12 mm` dent), whereas a thin aketon allowed `24 mm` projection and a `19 mm` plasticine wound[^cuir-bouilli-40j-trials].
- **Cranial Biomechanics & Liner Compliance (Out-of-Domain Proxies; Steel Helmets `TBD`):** Linear head acceleration generates transient intracranial pressure gradients (focal injury), whereas rotational acceleration generates skull-brain shear strain (diffuse concussion/DAI), with real-world impacts combining both[^babt-helmet-liner-endurance-concussion]. In modern polymeric helmet proxies, thin padding must be stiffer to avoid bottoming out under high-energy impacts (transmitting higher accelerations at lower energies), whereas `2–3×` thicker padding (e.g., football vs. hockey) remains compliant across both low and high energies; similarly, in `~4 m/s` (`1.5 m`) manikin drop proxies using modern thermoplastic Type I construction helmets on a bare aluminum headform (which exaggerates linear `G`/`HIC` and lacks rotational sensors), adding a foam layer behind web-belt suspension lowered linear `HIC15` substantially relative to suspension alone or barehead[^babt-helmet-liner-endurance-concussion]. Instrumented blunt-impact thresholds (`g`, `HIC`, `rad/s²`) for medieval steel helmets remain `TBD`[^babt-empirical-gaps].

### Explicit Empirical Gaps (`TBD`)

- `TBD (empirical gap — biological/PMHS thoracic BABT behind mail+gambeson or rigid steel cuirass under high-momentum melee blows [maces, poleaxes, couched lances]; instrumented replica medieval steel-helmet drop g/HIC/rad/s² and liner endurance; paywalled VCmax = 1.0 m/s [Lau & Viano 1986] and primary Kroell/Bir papers)`[^babt-empirical-gaps].

### Casual Realism Design Constraint (Genre-Portable)

Breach and BABT must be resolved as **independent injury pathways**[^babt-soft-kevlar-clay-negative-control]. Unbreached armor still permits non-penetrating blunt thoracic or cranial injury whenever transmitted high-momentum impulse exceeds underlying padding capacity (thickness/bottoming-out) or tissue tolerance; in modern polymeric helmet proxies, thicker compliant suspension+foam liners reduce linear impact transfer[^babt-helmet-liner-endurance-concussion], whereas quantitative behind-medieval-plate thoracic BABT and steel-helmet blunt thresholds remain `TBD (empirical gap)`[^babt-empirical-gaps].

---

## 5. Zone Coverage Heterogeneity & Gap-Seeking Mechanics

### Empirical Mechanism & Thresholds

- **Anatomical Thickness & Coverage Gradients:** Historical plate harnesses concentrate mass over central/cranial zones (`2.6–3.7 kg` Churburg breastplates/backplates, `2.87–4.09 kg` Churburg helms[^plate-churburg-component-masses], `≤3 kg` warfare sallets vs. `5.9 kg` foot-combat tourney great bacinet[^ergonomics-jaquet-harness-specs-locomotion]; secondary citations report `~2 mm` breastplate fronts [Williams 2003] and thinner peripheral limbs on non-standard `n = 1` Wallace Collection harness `A.22` at `0.7–0.8 mm` cuisses/legs, max `1.5 mm` [Jones 1995][^plate-historical-thickness-hardness]) while leaving flexible **Seam-Voiders** (armpit half-sleeves and pelvic mail voiders in Jaquet's replica arming doublet)[^ergonomics-jaquet-harness-specs-locomotion] and **Open Voids** (open face, eye-slits/breath, inner elbow, wrists, hands, soles; plus neck/coif seam, rear armpit, buttocks, and knee back noted in `1409` treatise doctrine)[^ergonomics-jaquet-fight-book-corpus][^yielding-fechtbuch-shield-tactics].
- **Anti-Armor Gap-Seeking (`1410–1510` Normative Foot-Duel Corpus):** Across `13` armored foot-combat treatises (`36` MSS; normative single-combat duels and chivalric games, with no direct link to battlefield warfare), `"close to half of all techniques"` across spear, poleaxe, sword, and dagger involve **throws/grappling**[^ergonomics-jaquet-fight-book-corpus]. Within the _Shortened sword_ treatise (`14` MSS, `42` techniques), `0` two-handed grip edge cuts occur; instead, fighters shorten their grip to **half-sword** (`41×` _ansetzen_, `26` verb / `+10` noun _stechen_ into face, under shoulders, hand hollows, behind gloves, elbow/knee joints, between legs, and soles) or execute **pommel strikes** (`9×`)[^ergonomics-jaquet-fight-book-corpus], and—in `1409` treatise doctrine (Fiore)—face-targeted pommel strikes, manual visor-lifting, and rotational elbow pushes exposing rear voids[^yielding-fechtbuch-shield-tactics]. Even unarmored skeletal geometry exhibits sharp heterogeneity: `2H` untipped wooden spruce spear thrusts into an adult horse thorax carcass (`n = 2`, `11` thrusts) slipped into `20–30 mm` intercostal spaces (`0–326 mm` DoP) while stopping on the scapula (`n = 3`, `≤150 mm`)[^ballistics-spear-throw-and-thrust], and the human orbital roof, temporal squama, and cribriform plate are far weaker than the parietal bone (quasi-static penetration `980–1,334 N` with a `200–297 mm²` impactor; thin sharp-weapon thresholds remain unknown)[^incapacitation-strikes-hemorrhage-thorax-skull].

### Explicit Empirical Gaps (`TBD`)

- `TBD (pending Williams 2003 — Stage 2C)`: comprehensive historical anatomical thickness (`mm`) distributions across breastplates, flanks, visors, and limb plates[^plate-metallurgy-empirical-gaps].
- `TBD (empirical gap — quantitative surface-area % void maps per harness class)`.

### Casual Realism Design Constraint (Genre-Portable)

Heavy rigid armor does not confer uniform invulnerability; it creates a **steep spatial protection gradient** that redirects combat from open-measure cutting toward close-measure precision thrusts, grappling, throws, and visor/rear-void exploitation.

---

## 6. Active Shield Timing vs. Passive Armor Baseline Across Sub-Second Windows

### Empirical Mechanism & Thresholds

- **Mid-Swing Cancellation & Less-Active Shield Interception:** Armed strike-cancellation and shield re-angling latencies remain **`TBD (empirical gap)`** _(stripped: Schultze-Kraft et al. 2016 measured a `~200 ms` pre-EMG initiation point of no return in a seated `N = 10` foot-pedal task and explicitly noted unfolding movements can still be altered after EMG onset)_. When a defender cannot actively angle into a cut, Warming's `n = 1` round-shield trial (`Trial 5`, less-active rim interception; not a static fixture) recorded a `4.4 cm` deep rim cut, severed rawhide edging, and `2`-place local plank splintering[^warming-2016-boss-trial6].
- **Tactile vs. Visual Simple-RT Lab Baseline (Armed Bind Transfer `TBD`):** In an `N = 5` bare-finger solenoid simple-RT psychophysics study, cutaneous mechanoreceptors (`~2 ms` transduction vs. `~50 ms` retinal phototransduction) yielded unimodal simple RT of `192.3 ms` tactile vs. `206.9 ms` visual with no latency penalty under crossmodal divided attention, whereas visual simple RT slowed `+14.7 to +29.1 ms`[^duel-bioenergetics-bind-fatigue]. Transfer to armed blade/shield binds (choice discrimination + weapon inertia) remains **`TBD (empirical gap)`**.
- **`400 ms–2 s` Exchange Window:** Unarmed karate strikes span `430–660 ms`, while trained unarmed blocking RT averages `~300–400 ms` (lab video choice RT `552 ms` vs. `657 ms` novice; `96%` vs. `80%` accuracy at frame 7 [`33 ms/frame`] temporal occlusion; armed weapon/shield RT `TBD`)[^incapacitation-strikes-hemorrhage-thorax-skull], and unloaded barefoot lab compensatory stepping executes a `260–350 ms` liftoff plus `180–200 ms` swing (armored balance recovery `TBD`)[^balance-step-clinch-concussion]. In Warming's `n = 1` Viking round-shield plausibility trial (`Trial 6`, right-hand `1H` sword cut to left head; Warming cautions right-side guard is questionable), active boss deflection halted momentum with nil shield damage and twisted the attacker's arm[^warming-2016-boss-trial6].

### Explicit Empirical Gaps (`TBD`)

- `TBD (empirical gap — instrumented active-deflection vs. passive-cleavage timing across bucklers, strapped heaters/kites, scuta, and pavises)`[^shield-empirical-gaps].

### Casual Realism Design Constraint (Genre-Portable)

Active shields and passive armor occupy **non-overlapping agency windows**: in an `n = 1` round-shield plausibility trial, active boss deflection neutralized a right-hand `1H` cut with nil shield damage whereas less-active rim interception suffered a `4.4 cm` rim cut and local splintering[^warming-2016-boss-trial6]. Active interception requires sufficient visual anticipation (unarmed karate blocking RT averages `~300–400 ms`; armed shield RT and mid-swing abort latency remain `TBD`)[^incapacitation-strikes-hemorrhage-thorax-skull]; when a strike outruns defensive reaction or bypasses the shield arc onto unguarded flanks, only passive worn armor still protects.

---

## 7. Cumulative Armor & Shield Structural Degradation Rates

### Empirical Mechanism & Thresholds

- **Wooden & Hide-Faced Shields (`Class 7`):** In Tier 4 unreviewed _EXARC_ trials (`N = 2` boards, modern fibre-reinforced `72 lb` longbow at `49 m/s`), an uncovered `9 mm` limewood shield (`90 cm`) broke in two halves after two hits (bodkin + barbed broadhead; `10–11 cm` penetration), whereas `2.5 mm` fish-glued cow leather held the board together despite `~15–30 cm` cleavage (`8/10` two-winged hits parallel to grain)[^shield-riesch-72lb-arrow-trials]. Less-active rim interception (`Trial 5`, `n = 1`; not a static fixture) on a center-grip wooden round shield with rawhide rim severed the rawhide edging and splintered the inner plank in `2` places (`4.4 cm` deep cut)[^warming-2016-boss-trial6]. In era-bounded Bronze Age controls (`n = 1` stationary replica), `3.5–4 mm` boiled/waxed leather degraded and bent back onto the bearer's arm after `~25` bronze sword strokes to the upper-right quadrant[^shield-bronze-age-controls].
- **Mail, Brigandine & Leather (`Classes 2–4`):** Single centered `37 J` M8 bodkin hits open riveted mild-steel mail rings (rivet failure or slender-wire break) and severely distort solid rings (`1` solid-ring breakage observed); repairing `1` broken solid ring requires cutting and replacing `4` surrounding riveted rings[^mail-dynamic-37j-bodkin-broadhead]. In modern roller-compressed `5.5 mm` shoe-sole leather (`82 lb` bow over straw), hits `<25 mm` from a prior shot hole or edge crack to the rim and lose shaft friction[^soling-leather-82lb-trials]. Archival and curatorial records (not combat-hit trials) show that brigandines/coats of plates collapse into loose plates when textile/leather carriers wear out or decay over service/storage, requiring re-riveting onto new canvas (early 15th-c. Genoese _clavare de novo_ statutes)[^brigandine-italian-architecture-evolution]; acute combat tearing and rivet-failure rates remain `TBD`[^lamellar-brigandine-empirical-gaps].

### Explicit Empirical Gaps (`TBD`)

- `TBD (empirical gap — multi-hit strike-count failure curves for Iron Age/medieval wooden shields`[^shield-empirical-gaps]`, lamellar/brigandine rivet/lace shear N`[^lamellar-brigandine-empirical-gaps]`, and wet rawhide/cuir bouilli wetting degradation`[^textile-leather-empirical-gaps]`; riveted mail seam fatigue, steel-plate denting/visor-hinge jamming, and steel-helmet liner/suspension fatigue`[^babt-empirical-gaps]`)`.

### Casual Realism Design Constraint (Genre-Portable)

Equipment degradation follows **step-function structural failure**, not smooth hit-point erosion: un-faced limewood broke in two halves after two arrow hits (bodkin + barbed broadhead; `8/10` two-winged hits aligned parallel to grain), while leather-faced boards accumulated `~15–30 cm` grain cleavage while holding together (Tier 4 _EXARC_, `N = 2`)[^shield-riesch-72lb-arrow-trials], and mail suffers localized ring openings/distortions requiring multi-ring repair when solid rings break[^mail-dynamic-37j-bodkin-broadhead] (multi-hit steel-plate degradation curves remain `TBD`, as do steel-helmet liner degradation curves[^babt-empirical-gaps]).

---

## 8. Anti-Armor Commitment, Transition Latency & Failure Exposure

### Empirical Mechanism & Thresholds

- **Reach Compression & Grappling Exposure:** In `1409` treatise doctrine (Fiore), half-swording shifts the grip onto the blade middle to maximize point control and crossing leverage (`niente` at tip vs. `meno` at middle), sacrificing reach and two-handed cut velocity[^yielding-fechtbuch-shield-tactics]. Closing from blade measure (_Krieg_) into _Ringen am Schwert_ / _stretto_ bypasses plate deflection via joint locks (_chiave forte_) and throws (`"close to half"` of normative `1410–1510` foot-duel Fight Book techniques across spear, poleaxe, sword, and dagger—not battlefield warfare; armored clinch/grappling durations **`TBD [empirical gap]`**)[^yielding-fechtbuch-shield-tactics][^ergonomics-jaquet-fight-book-corpus].
- **Rear-Void Exposure & Reload Cadence:** In `1409` treatise doctrine (Fiore), rotational elbow redirection exposes unarmored rear voids (armpit, coif base, buttocks, knee back) to immediate strike from behind (armored `90°`/`180°` pivot durations, recovery pace counts, and mid-swing strike-abort latencies remain **`TBD [empirical gap]`**)[^yielding-fechtbuch-shield-tactics]. In Payne-Gallwey's (`1903`) historical trials, mechanical crossbows drew in `12 s` (`1 bolt/min`, windlass) or `35 s` (`2 bolts/3 min`, cranequin) vs. `6 aimed arrows/min` for a longbow (empirical warbow/short-bow and mechanical-crossbow shot-cycle distributions remain **`TBD [empirical gap]`**)[^ballistics-crossbows-nonchronographed]. _(For armored locomotor surcharges, backward-retreat metabolic costs, burst-recovery cadence, and fatigue stumble reversion, see [armored-ergonomics-fatigue-and-sensory-strain.md](armored-ergonomics-fatigue-and-sensory-strain.md).)_

### Explicit Empirical Gaps (`TBD`)

- `TBD (empirical gap — laboratory motion-capture transition latencies for armored half-swording, grappling entry, and post-miss heavy polearm/two-handed axe recovery times)`.

### Casual Realism Design Constraint (Genre-Portable)

Anti-armor tactics impose **symmetric commitment costs**: in `1409`–`1510` Fight Book doctrine, closing to half-swording or grappling trades standoff reach for close-quarters joint-lock/throw exchanges (armored clinch durations `TBD`)[^yielding-fechtbuch-shield-tactics], and being turned exposes unarmored rear voids (armpit, coif base, buttocks, knee back; armored pivot and strike-abort latencies `TBD`)[^yielding-fechtbuch-shield-tactics]; meanwhile, heavy mechanical crossbows trade standoff range for `12–35 s` spanning windows (Payne-Gallwey `1903` historical trials; empirical cadence distributions `TBD`)[^ballistics-crossbows-nonchronographed].
