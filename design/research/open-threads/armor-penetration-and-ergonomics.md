---
title: "Open Research Thread: Armor Penetration, Metallurgy & Ergonomics"
doc_type: "meta"
track: "verisimilitude"
origin: "Collaborative"
epistemic_status:
  confidence: "medium-low"
  vetted_by_human: false
  vetting_notes: "Open research thread and physical library reading checklist created prior to retiring legacy armor.md and armor_effectiveness/report.md."
related_files:
  - "design/research/verisimilitude-sources.yaml"
  - "design/research/synthesis/load-and-locomotion/load-carriage-and-pack-biomechanics.md"
---

# Open Research Thread: Armor Penetration, Metallurgy & Ergonomics

This note tracks the open empirical gaps left by retiring the legacy unvaulted `armor.md` synthesis and `armor_effectiveness` / `metabolic-cost-of-armor` reports, so a future synthesis can be built cleanly from vaulted primary sources without keeping speculative/forum-backed files in `synthesis/`.

---

## 1. Already Vaulted (Ready for Extraction When Thread Resumes)

### Penetration, Blunt Trauma & Mail

- [`williams-2007-churburg-armour-metallurgy`](../sources/verisimilitude/williams-2007-churburg-armour-metallurgy/extracted.txt) — Williams (2011), Milanese Churburg plate metallography, carbon content (`~0.1–0.6% C`), late-14th vs. mid-15th c. slack-quenching consistency (`~300–400 VPH`), and component weights (`CH 14/16/18/21`).
- [`stone-2012-chainmail-tensile-strengths`](../sources/verisimilitude/stone-2012-chainmail-tensile-strengths/extracted.txt) — Warner (2015), MIT thesis on relative tensile strengths of chainmail weaves.
- [`prather-2012-behind-armor-blunt-trauma`](../sources/verisimilitude/prather-2012-behind-armor-blunt-trauma/extracted.md) — Hanlon & Gillich (2012), `DTIC_ADA567902` review of the 44-mm behind-armor blunt trauma (BABT) standard.
- [`finan-2015-brain-impact-penetration-biomechanics`](../sources/verisimilitude/finan-2015-brain-impact-penetration-biomechanics/extracted.md) — Young et al. (2015), `PMC4423508` low/high-velocity blunt impact and penetration biomechanics to the brain.

### Armor Ergonomics & Metabolic Cost

- [`askew-2012-armour-locomotor-performance`](../sources/verisimilitude/askew-2012-armour-locomotor-performance/extracted.md) — Askew, Formenti & Minetti (2012), `PMC3248716` (`Proc. R. Soc. B`), treadmill respirometry of 15th-c. steel plate harness (`35 ± 5 kg`): `2.1–2.3x` net walking cost (`C_met`), `1.9x` running cost, `+63%` lower-limb swing work, and thoracic breathing restriction (already cited in [`combat-timelines-and-tempos.md`](../synthesis/combat/combat-timelines-and-tempos.md) and [`martial-defensive-yielding-and-shield-triage.md`](../synthesis/combat/martial-defensive-yielding-and-shield-triage.md); note that the `~1.6x` maille+gambeson figure used in [`carrying-capacity-benchmarks.md`](../../iteration/carrying-capacity-benchmarks.md) was an unvalidated heuristic extrapolation from `ricciardi-2008`, not a measurement in Askew 2012).
- [`jaquet-2016-armour-locomotion-energy`](../sources/verisimilitude/jaquet-2016-armour-locomotion-energy/extracted.md) — Jaquet et al. (2016), bespoke/tailored 15th-c. plate harness locomotion energy (`+66%` / `~1.7x` baseline) and joint ROM.
- [`ricciardi-2008-body-armor-metabolic-demands`](../sources/verisimilitude/ricciardi-2008-body-armor-metabolic-demands/extracted.txt) — Ricciardi, Deuster & Talbot (2008), torso-only body armor metabolic demands and strength-endurance decrements.
- [`browning-2007-distal-limb-loading-cost`](../sources/verisimilitude/browning-2007-distal-limb-loading-cost/extracted.md) — Browning et al. (2007), thigh/shank/foot distal limb loading metabolic penalties.
- [`us-army-2008-body-armor-effects-ada504354`](../sources/verisimilitude/us-army-2008-body-armor-effects-ada504354/extracted.txt) — Hasselquist et al. (2008), limb vs. torso armor cost (partially synthesized in [`load-carriage-and-pack-biomechanics.md`](../synthesis/load-and-locomotion/load-carriage-and-pack-biomechanics.md)).

---

## 2. Physical Library Reading Checklist: Williams (2003), _The Knight and the Blast Furnace_

_ISBN `978-90-04-12498-1` (Brill, ~958 pp.)._ Since `williams-2007-churburg-armour-metallurgy` already covers Milanese Churburg VPH hardness and carbon microstructures, **skip the regional museum catalogs (Sections 3–8)** and focus on **Section 9 ("Protection")** and **Section 2 ("Mail")**.

Check, transcribe, or photograph (with exact page numbers) the following datasets—currently known only via unverified secondary forum/blog citations in the retired legacy report:

1. **Plate Penetration Energy Equation & Mild Steel Baseline (Section 9 — _Resistance of armour_ / _Estimating the effectiveness of armour_):**
   - Exact empirical penetration-energy formula (including thickness power-law exponent) and 90° impact table in Joules.
   - Verify legacy claims (`~55 J` at 1.0 mm, `~175 J` at 2.0 mm, `~300 J` at 3.0 mm for arrows; `~450 J` / `~750 J` / `~1700 J` for bullets), penetrator tip shapes, and Williams's operational definition of "defeat" (e.g., penetration depth threshold).
2. **Material Quality Multipliers (Section 9):**
   - Exact comparative multipliers and corresponding VPH / carbon / slag bands across wrought iron, low-carbon steel, medium-carbon steel, and quenched-and-tempered steel (legacy report claimed `0.5x`, `0.75x`, `1.1x`, `1.5x`).
3. **Textile Padding / Gambeson & Mail+Padding Thresholds (Section 2 & Section 9):**
   - Primary measurements for **layered linen / gambesons** vs. cuts and thrusts (legacy report cited forums for 16 layers $\approx$ 5 mm _cuir bouilli_, `~80 J` cut, `~50 J` thrust).
   - Penetration thresholds for **riveted mail over padding** (legacy report claimed `~120 J` arrow defeat) to complement [`stone-2012-chainmail-tensile-strengths`](../sources/verisimilitude/stone-2012-chainmail-tensile-strengths/extracted.txt).
4. **Harness Thickness Distributions (Section 9 — _Thickness of armour_):**
   - Measured thickness ranges (mm) across anatomical zones: breastplate center vs. flanks/edges, helm/visor, pauldrons, vambraces, and greaves (legacy report cited 3–4 mm center, 1.0–1.5 mm periphery, ~1.0 mm limb defenses).
5. **Oblique Impact, Ricochet & Shatter Gap (Section 9 — _Attack on armour_ / _Defeating armour_):**
   - Empirical angle-of-incidence scaling (e.g., 45° effective thickness / energy gain, critical ricochet angles) and projectile tip flattening/shattering against hardened steel.
6. **Weapon Energy Benchmarks & Krenn's Graz Firing Tests (Section 9 & Appendices):**
   - Williams's Joules ranges for sword cuts/thrusts, warbows, crossbows, polearms, and Krenn's Graz Arsenal early firearms tests so weapon and armor energy models share a consistent primary baseline.
