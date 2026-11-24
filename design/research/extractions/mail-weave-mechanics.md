---
title: "Mail Weave Mechanics"
doc_type: "extraction"
track: "verisimilitude"
origin: "AI synthesized"
epistemic_status:
  confidence: "high"
  vetted_by_human: false
  vetting_notes: "Preserves Antonia J. N. Warner (2015) quasi-static (0.05 mm/s) unbacked mild-steel tensile/FEA baseline (vaulted under stone-2012-chainmail-tensile-strengths); extended with David Jones & Emma Herbert-Davies (2022) dynamic 37 J M8 bodkin impact tests on alternating solid + wedge-riveted 4-in-1 mild-steel mail over 3/5/8/24 woven linen layers (jones-2022-mail-horse-armour-arrow-tests), plus explicit empirical gaps (>37 J / crossbow / melee modalities, wrought-iron vs. mild-steel equivalence, behind-mail BABT/obliquity)."
---

# Mail Weave Mechanics

## 1. Source Attribution, Apparatus & Applicability Boundaries

Antonia J. N. Warner (**2015**; archived under misattributed vault directory slug `stone-2012-chainmail-tensile-strengths`) reports quasi-static uniaxial tensile testing and nonlinear dynamic 2-ring SolidWorks 2015 Simulation FEA from a MIT BS Mechanical Engineering thesis[^warner-2015-bibliographic-identity][^warner-2015-apparatus-and-sample-size][^warner-2015-fea-setup-and-bounds].

- **Experimental Apparatus & Metrics:** Unbacked, free-hanging mail specimens bolted through end rings in U-shaped mounts on an INSTRON load frame were pulled uniaxially at **`0.05 mm/s`** until breaking into two pieces (`n = 3` trials averaged per sample type; quantifiable caliper/INSTRON uncertainty `~0.1%`), extracting effective elastic modulus (`N/mm`), `0.2%` offset yield force (`N`), maximum force (`N`), necking, and strain hardening[^warner-2015-apparatus-and-sample-size][^warner-2015-tensile-curve-definitions].
- **Materials & FEA Bounds:** Specimens used modern **AISI 1018 mild steel** (`0.05–0.3%` carbon by weight; `E = 205 GPa`, `σ_y = 283 MPa`, `σ_UTS = 365 MPa`) and zinc-galvanized 1018 mild steel (assumed mechanically equivalent)[^warner-2015-mild-steel-properties]. Nonlinear dynamic SolidWorks 2015 FEA was limited to **2 interlocked rings** (yielding bilinear force-displacement curves with `4.5×`-length-scaled modulus and yield force, but **no maximum force**), and Pages 15–16 (ring dimension Tables 3.1–3.6 and Fig. 3.1) are missing from the scanned copy[^warner-2015-fea-setup-and-bounds][^warner-2015-missing-pages-15-16].
- **Explicit Domain Boundaries:** Warner treats uniaxial ring tension as an analytical analog to a wedge-shaped object prying a ring center open rather than cutting wire; the dataset tests **quasi-static (`0.05 mm/s`), unbacked modern mild steel** and does **not** measure dynamic historical weapon impacts (arrows, bolts, spears, swords), historical bloomery wrought iron or heat-treated steel, or mail worn over compliant textile padding[^warner-2015-primary-failure-mechanism][^warner-2015-apparatus-and-sample-size][^warner-2015-mild-steel-properties].

---

## 2. Tensile Strength & Failure Mechanics by Ring Closure Method

### Table 1: Butted, Riveted, and Forge-Welded Mild Steel Rings (`0.05 mm/s` Uniaxial Tension)

| Closure Method   | Sample Scope Tested                                                                                | Yield Force Comparison                                                            | Maximum Force (`N`)                                                                 | Effective Elastic Modulus (`N/mm`)                                                          | Failure Mode & Post-Yield Behavior                                                                     | Citation                                                                                                                                                                                                                                                                           |
| :--------------- | :------------------------------------------------------------------------------------------------- | :-------------------------------------------------------------------------------- | :---------------------------------------------------------------------------------- | :------------------------------------------------------------------------------------------ | :----------------------------------------------------------------------------------------------------- | :--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Butted**       | 16G (chain, spiral, European 4-in-1, box); 12G & 14G (chain, box)                                  | Baseline (`1×`)                                                                   | Plot-only bar charts (Figs. 5.4–5.5); no numeric table in text                      | Baseline (`1×`; `~41 N/mm` in 12G D2 2-ring FEA)                                            | Load carried on one side of ring only (negligible stress on split side); fails by unbending/slippage   | [^warner-2015-closure-methods][^warner-2015-closure-yield-ratios-detailed][^warner-2015-diameter-trend-and-scaling][^warner-2015-fea-stress-profile][^warner-2015-fea-split-width]                                                                                                 |
| **Riveted**      | 14G, 1 purchased size (D2 in Table 8.1 / D3 in Fig. 3.3c; `0.7 mm` rivet)                          | `~2.5×` butted at 14G (`≥2×` general rule)                                        | `234.9 N` (`240 N` rounded in Sec. 8.3; Sec. 9 cites `≥150%` butted & `20%` welded) | Comparable to welded at same gauge/diameter (`~3×` vs. `~6×` vs. constant across sections)  | Both sides of o-shape share load to yield; rivet remains weak point and fails shortly after yield      | [^warner-2015-sample-matrix-counts][^warner-2015-fea-setup-and-bounds][^warner-2015-closure-yield-ratios-detailed][^warner-2015-riveted-max-force-and-failure][^warner-2015-closure-modulus-discrepancy][^warner-2015-fea-validation-tables]                                       |
| **Forge-Welded** | 5 sample types: 10G & 14G across 3 diameters (Sec. 6); also 16G D2 (Fig. 4.2) & 12G D2 (Table 8.1) | `≥1.5×` riveted & `≥2×` butted overall; `~4×` butted at 14G; `~12×` butted at 12G | `2527.1–4266.6 N` (`~3000 N` order in Sec. 8.3; weld-quality scatter)               | Comparable to riveted at same gauge/diameter (`~3×` vs. `~6×` vs. constant across sections) | Both sides share load; neck stabilizes and strain-hardens; failure does not consistently occur at weld | [^warner-2015-sample-matrix-counts][^warner-2015-closure-methods][^warner-2015-closure-yield-ratios-abstract][^warner-2015-closure-yield-ratios-detailed][^warner-2015-welded-max-force-and-necking][^warner-2015-closure-modulus-discrepancy][^warner-2015-fea-validation-tables] |

- **Progressive Multi-Peak Failure:** Spiral, box, and occasionally European 4-in-1 weaves (and multi-rivet chains, Fig. 4.3) exhibited multiple force peaks before complete sample separation; the second ring peak reached a much lower maximum force because remaining rings had already accumulated plastic deformation during the first ring's failure[^warner-2015-multi-peak-failure].

---

## 3. Weave Pattern Topology Scaling (16-Gauge Galvanized Butted)

- **Direct `N_linked` Scaling & Edge Propagation:** Across 16-gauge galvanized butted weaves, yield and maximum forces scaled directly with the number of rings passing through each ring (`N_linked`), with an overall average scaling error of **`10.66 [±] 5.67%`** (modulus was not compared across weaves due to differing chain lengths)[^warner-2015-weave-scaling-summary]. Although interior European 4-in-1 rows link to `4` rings per ring, outer boundary rows link to only `2` rings per ring and propagate during sheet tearing, matching simple `2`-link chain strength (`2.90902%` yield difference); folding the sheet into a closed cylinder (**box weave**) eliminates the `2`-link edge and doubles tensile strength[^warner-2015-weave-topologies][^warner-2015-weave-table-5-1]. **6-in-1 and higher weaves were not tested**[^warner-2015-weave-topologies][^warner-2015-sample-matrix-counts].

### Table 2: Scaled Force Percent Differences Across 16G Butted Weaves (Table 5.1)

| Weaves Compared              | Linked Rings (`N_linked`) | Scaled Yield Force % Difference | Scaled Maximum Force % Difference | Experimental Anomaly Note                                    | Citation                                                                                          |
| :--------------------------- | :------------------------ | :------------------------------ | :-------------------------------- | :----------------------------------------------------------- | :------------------------------------------------------------------------------------------------ |
| **Chain : European 4-in-1**  | 2 vs. 2 (edge-limited)    | `2.90902%`                      | _(Blank in Table 5.1)_            | Within 10% error threshold                                   | [^warner-2015-weave-topologies][^warner-2015-weave-table-5-1]                                     |
| **Chain : Spiral**           | 2 vs. 4                   | `0.190476%`                     | `18.473590%` _(outlier)_          | Early separation with minimal plasticity when splits aligned | [^warner-2015-weave-topologies][^warner-2015-weave-table-5-1][^warner-2015-weave-scaling-summary] |
| **Chain : Box**              | 2 vs. 4                   | `6.03257%`                      | `12.1316%` _(outlier)_            | Early separation with minimal plasticity when splits aligned | [^warner-2015-weave-topologies][^warner-2015-weave-table-5-1][^warner-2015-weave-scaling-summary] |
| **Spiral : Box**             | 4 vs. 4                   | `5.85324%`                      | `5.35304%`                        | Both within 10% error threshold                              | [^warner-2015-weave-topologies][^warner-2015-weave-table-5-1]                                     |
| **Spiral : European 4-in-1** | 4 vs. 2 (edge-limited)    | `2.72374%`                      | _(Blank in Table 5.1)_            | Within 10% error threshold                                   | [^warner-2015-weave-topologies][^warner-2015-weave-table-5-1]                                     |
| **European 4-in-1 : Box**    | 2 (edge-limited) vs. 4    | `3.21713%`                      | _(Blank in Table 5.1)_            | Within 10% error threshold                                   | [^warner-2015-weave-topologies][^warner-2015-weave-table-5-1]                                     |

---

## 4. Ring Diameter (`D1–D4`) and Wire Gauge (`10G–16G`) Scaling

- **Inverse Diameter Scaling (`F ∝ 1/D`):** Increasing internal ring diameter (`D1 → D4`) decreased yield force, maximum force, and effective elastic modulus across butted chains/boxes (12G/14G) and welded chains (10G/14G), with inverse-diameter scaling yielding an overall error of **`14.63 [±] 5.61%`** (stronger agreement in chains than in boxes; exact `D1–D4` mm values are lost on missing Pages 15–16)[^warner-2015-diameter-trend-and-scaling][^warner-2015-welded-max-force-and-necking][^warner-2015-missing-pages-15-16].
- **Linear Modulus-Diameter Slope:** Effective elastic modulus (`N/mm`) decreased linearly with ring diameter across 12G and 14G chains and boxes at a mean slope of **`-5.7099 ± 0.5541 N/mm²`** (note Table 5.8 prints `N/mm` on the Chains row and `N/mm²` on the Boxes row)[^warner-2015-modulus-diameter-slope].

### Table 3: Effective Elastic Modulus vs. Diameter Slopes (Table 5.8)

| Weave & Gauge Series | Linear Slope (`dK_eff / dD`)        | Fit Uncertainty | Citation                              |
| :------------------- | :---------------------------------- | :-------------- | :------------------------------------ |
| **12-Gauge Chains**  | `-6.1210 N/mm` (unit per Table 5.8) | `3.7358`        | [^warner-2015-modulus-diameter-slope] |
| **14-Gauge Chains**  | `-5.7928 N/mm` (unit per Table 5.8) | `5.0255`        | [^warner-2015-modulus-diameter-slope] |
| **12-Gauge Boxes**   | `-6.0211 N/mm²`                     | `5.9056`        | [^warner-2015-modulus-diameter-slope] |
| **14-Gauge Boxes**   | `-4.9046 N/mm²`                     | `2.2977`        | [^warner-2015-modulus-diameter-slope] |

### Table 4: Inverse-Diameter Scaling (`F × D`) Percent Differences (Tables 5.2–5.5)

| Series & Pair                             | Yield % Difference                               | Maximum Force % Difference                                      | Source Table / OCR Note    | Citation                              |
| :---------------------------------------- | :----------------------------------------------- | :-------------------------------------------------------------- | :------------------------- | :------------------------------------ |
| **12G Chain `D1:D2` / `D1:D3` / `D1:D4`** | `25.1807%` / `15.2261%` / `[OCR: "4.49-182"]`    | `[OCR: "3.405,19,"]` / `[OCR: "2.26,553"]` / `[OCR: "6A30,22"]` | Table 5.2                  | [^warner-2015-diameter-table-5-2-5-3] |
| **12G Chain `D2:D3` / `D2:D4` / `D3:D4`** | `13.3050%` / `29.3855%` / `9.32117%`             | `5.87002%` / `11.6785%` / `0.986114%`                           | Table 5.2                  | [^warner-2015-diameter-table-5-2-5-3] |
| **14G Chain `D1:D2` / `D1:D3` / `D2:D3`** | `9.89494%` / `[OCR: "33.1860'260"]` / `47.8118%` | `3.40519%` / _(Merged)_ / `6.43022%`                            | Table 5.3                  | [^warner-2015-diameter-table-5-2-5-3] |
| **12G Box `D1:D2` / `D1:D4`**             | `12.2786%` / `[OCR: "4.3WA"]`                    | `32.3553%` / `7.73627%`                                         | Table 5.4 (`D1:D3` absent) | [^warner-2015-diameter-table-5-4-5-5] |
| **12G Box `D2:D3` / `D2:D4` / `D3:D4`**   | `[OCR: "D2 : D31747"]` / _(Blank)_ / _(Blank)_   | _(Blank)_ / `59.2680%` / `35.5914%`                             | Table 5.4                  | [^warner-2015-diameter-table-5-4-5-5] |
| **14G Box `D1:D2` / `D1:D3` / `D2:D3`**   | `15.4309%` / `23.7147%` / `9.79535%`             | `2.82631%` / `17.4757%` / `14.2458%`                            | Table 5.5                  | [^warner-2015-diameter-table-5-4-5-5] |

- **Wire Gauge Direction & Inconclusive Area Scaling (`F / r_wire²`):** Increasing wire gauge number (decreasing wire thickness across 12G, 14G, and 16G butted samples and 10G/14G welded samples) decreased yield force, maximum force, and effective elastic modulus[^warner-2015-diameter-trend-and-scaling][^warner-2015-welded-max-force-and-necking][^warner-2015-gauge-trend-and-inconclusive-area]. However, scaling forces by wire cross-sectional area (`r_wire²`, with diameter correction for chains) yielded `12.58–46.35%` differences across `12G:14G` pairs (only `7.11281%` for `12GD3:14GD3` box yield was under `10%`), leaving the exact functional relationship (linear, quadratic, etc.) unresolved[^warner-2015-gauge-trend-and-inconclusive-area].

### Table 5: Wire Cross-Sectional Area Scaling (`F / r_wire²`) Percent Differences (Tables 5.6–5.7)

| Gauge Comparison (`12G : 14G`) | Chain Yield % Diff (Table 5.6) | Chain Max % Diff (Table 5.6) | Box Yield % Diff (Table 5.7) | Box Max % Diff (Table 5.7) | Citation                                         |
| :----------------------------- | :----------------------------- | :--------------------------- | :--------------------------- | :------------------------- | :----------------------------------------------- |
| **`12GD1 : 14GD1`**            | `15.7138%`                     | `30.8456%`                   | `19.8119%`                   | `12.5806%`                 | [^warner-2015-gauge-trend-and-inconclusive-area] |
| **`12GD2 : 14GD2`**            | `30.0125%`                     | `35.0029%`                   | `15.6934%`                   | `41.7098%`                 | [^warner-2015-gauge-trend-and-inconclusive-area] |
| **`12GD3 : 14GD3`**            | `46.3512%`                     | `32.0664%`                   | `7.11281%`                   | `42.6200%`                 | [^warner-2015-gauge-trend-and-inconclusive-area] |

---

## 5. 2-Ring FEA Validation, Split Orientation & Split Gap Width

- **Stress Profile & Experimental Validation:** In 2-ring butted SolidWorks FEA (`12G D2`, `0.3 mm` gap at `90°`), stress concentrated at the top/bottom fixtures and the continuous bend opposite the split while the split side bore negligible force[^warner-2015-fea-stress-profile]. Simulated yield forces and `4.5×`-scaled effective elastic moduli matched experimental averages within `0.027%–11.39%` (Tables 8.1–8.2)[^warner-2015-fea-validation-tables][^warner-2015-fea-setup-and-bounds].

### Table 6: 2-Ring FEA vs. Experimental Validation Errors (Tables 8.1–8.2)

| Sample Configuration | Yield Force % Diff (Table 8.1) | Effective Elastic Modulus % Diff (Table 8.2) | Citation                             |
| :------------------- | :----------------------------- | :------------------------------------------- | :----------------------------------- |
| **`12GD2 Butted`**   | `-1.570%`                      | `-0.250%`                                    | [^warner-2015-fea-validation-tables] |
| **`14GD2 Butted`**   | `0.027%`                       | `-11.14%`                                    | [^warner-2015-fea-validation-tables] |
| **`12GD2 Welded`**   | `-5.310%`                      | `0.120%`                                     | [^warner-2015-fea-validation-tables] |
| **`14GD2 Welded`**   | `-7.340%`                      | `10.36%`                                     | [^warner-2015-fea-validation-tables] |
| **`14GD2 Riveted`**  | `11.39%`                       | `0.880%`                                     | [^warner-2015-fea-validation-tables] |

- **Split Orientation Sensitivity (2-Ring Split Angle, Not Sheet Anisotropy):** Rotating a `0.3 mm` butted split across `90°`, `0°`, and `180°` (offset half a wire width from vertical) left effective elastic modulus consistent while varying yield force by **`33.31%`** (`0°` vs. `90°`) and **`19.05%`** (`180°` vs. `90°`)—likely extending to riveted rings (which fail at the rivet) but not necessarily welded rings; **transverse vs. longitudinal pull orientation of a woven sheet was not tested**[^warner-2015-fea-split-orientation][^warner-2015-fea-setup-and-bounds][^warner-2015-weave-topologies].
- **Split Gap Width & Fabrication Variance:** Across `0.001 mm`, `0.3 mm`, and `0.7 mm` splits (`12G D2` at `90°`), effective elastic modulus remained constant at **`~41 N/mm`** while yield force decreased linearly at **`-100 N/mm`** of gap width[^warner-2015-fea-split-width]. Hand fabrication introduced unquantified variance in butted opening width/orientation, weld width, and rivet size, and slight fixture-alignment angles occasionally applied non-purely-tensile loads[^warner-2015-experimental-error-sources].

---

## 6. Source Gaps, OCR Anomalies, Internal Inconsistencies & Domain Boundaries

### Table 7: Methodological Gaps, OCR Anomalies & Internal Source Discrepancies in Warner (2015)

| Category                               | Observed Detail in Vaulted Text (`stone-2012-chainmail-tensile-strengths`)                                                                                                                                                                                                                        | Citation                                                                                                                                                                                    |
| :------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Missing Pages (`pp. 15–16`)**        | MIT Libraries scan omits Pages 15–16, removing Figure 3.1 and ring/wire dimension Tables 3.1–3.6 (and Sec. 3.1 truncates `"nominally 1/ inch"`), leaving exact `D1–D4` diameters and wire diameters absent outside isolated Fig. 3.3 FEA dimensions (`0.3 mm` gap, `0.6 mm` weld, `0.7 mm` rivet) | [^warner-2015-missing-pages-15-16][^warner-2015-missing-tables-list][^warner-2015-fea-setup-and-bounds]                                                                                     |
| **OCR Anomalies**                      | PDF text extraction drops `±` (`10.66   5.67 %`, `14.63     5.61 %`), misreads `°` as `0`/`'` (`900`, `1800`, `0'`), and produces corrupted table cells in Tables 5.2–5.4 (`3.405,19,`, `2.26,553`, `4.49-182`, `6A30,22`, `33.1860'260`, `4.3WA`, `D2 : D31747`)                                 | [^warner-2015-weave-scaling-summary][^warner-2015-diameter-trend-and-scaling][^warner-2015-fea-split-orientation][^warner-2015-diameter-table-5-2-5-3][^warner-2015-diameter-table-5-4-5-5] |
| **Modulus Multiplier Inconsistency**   | Abstract states effective elastic moduli `"held relatively constant"` across closure methods; Sec. 8.3 states welded and `"butted"` [typo for riveted] moduli are `~3×` butted; Sec. 9 states welded and riveted moduli are `~6×` butted                                                          | [^warner-2015-closure-modulus-discrepancy]                                                                                                                                                  |
| **Riveted vs. Welded Max Force Ratio** | Sec. 6 reports riveted max force `234.9 N` and welded `2527.1–4266.6 N` (Sec. 8.3 rounds to `240 N` vs. `~3000 N`, i.e., `~8%`), whereas Sec. 9 states riveted max force is `20%` of welded                                                                                                       | [^warner-2015-riveted-max-force-and-failure][^warner-2015-welded-max-force-and-necking]                                                                                                     |
| **Sample-Count & Label Discrepancies** | Abstract cites `8` diameters vs. Sec. 9 `7` diameters; Sec. 6/9 cite 2 welded gauges (`10G` & `14G` across 3 diameters), whereas Fig. 4.2 caption cites `D2, 16 Gauge` welded and Table 8.1 lists `12GD2 Welded`; Fig. 3.3c cites `14-gauge, D3 riveted` while Table 8.1 lists `14GD2 Riveted`    | [^warner-2015-sample-matrix-counts][^warner-2015-welded-max-force-and-necking][^warner-2015-fea-setup-and-bounds][^warner-2015-fea-validation-tables]                                       |
| **Untested Physical Regimes**          | Zero data on 6-in-1/8-in-1 weaves, transverse vs. longitudinal woven-sheet anisotropy, dynamic impact (arrows, bolts, spears, cuts), out-of-plane indentation, wrought iron/heat-treated steel, or compliant textile padding                                                                      | [^warner-2015-weave-topologies][^warner-2015-fea-split-orientation][^warner-2015-apparatus-and-sample-size][^warner-2015-mild-steel-properties][^warner-2015-primary-failure-mechanism]     |

---

## 7. Dynamic Arrow Impact Mechanics Over Linen Padding (Jones & Herbert-Davies, 2022)

### 7.1 Test Apparatus, Materials & Experimental Boundaries

David Jones and Emma Herbert-Davies (**2022**, `jones-2022-mail-horse-armour-arrow-tests`) evaluated reproduction 4-in-1 mail over woven linen padding against reproduction medieval bodkin arrows to test whether full arrow protection could fit within a medieval cavalry horse's operational carrying capacity (`150 kg` max load on a `450 kg` Connemara pony model, leaving `28 kg` for `~3 m²` horse armour after `122 kg` rider, rider kit, and tack)[^jones-2022-horse-load-budget].

- **Ballistic Setup & Target Backing:** A `0.2 × 0.2 m` square of alternating solid and wedge-riveted mild steel 4-in-1 mail pinned over `3`, `5`, `8`, or `24` layers of plain-weave unbleached upholstery linen (`11 threads/cm` warp and weft; `0.44 kg/m²`; `24` layers = `19 mm`) onto a **polyurethane foam target boss** was shot from **`9 m`** (`n = 10` replicate shots per condition; mail inspected every `≤5` hits and damaged rings replaced, where replacing one solid ring required replacing `4` surrounding riveted rings)[^jones-2022-mail-construction-and-linen][^jones-2022-shot-protocol].
- **Bow & M8 Bodkin Projectile (`37 J`):** A hand-forged `0.6%` carbon hardened-and-tempered M8 long bodkin head (`94 mm` length, `9.5 mm` max width, `7.6 mm` max thickness, `9.8 mm` socket OD, `18.6 g`) on a `9.5 mm × 71 cm` ash shaft (`56.1 g` total arrow) was shot from a **`72 lb` at `27 in` (`321 N` at `0.69 m`)** Pacific yew longbow (`1.9 m`), delivering **`37 J`** kinetic energy—representative of the low end of _Mary Rose_ bows (`>100 lb` median, up to `160 lb / 712 N+`, `12–13 mm` shafts) and slightly above a `60 lb (267 N)` 13th-century Waterford replica (`8–10 mm` 13th-century sockets consistent with `~60–100 lb / 270–445 N` bows)[^jones-2022-bodkin-and-bow-energy][^jones-2022-historical-bow-context].
- **Material & Backing Domain Bounds:** Prior testing cited by the authors found `15 mm` of compressed woven linen under mail prevented `>10 mm` penetration from a `65 lb (289 N)` bow, and selected pure woven linen because it outperformed leather, woven cotton, and woollen felt on thickness (while linen + cotton wadding led weight-for-weight)[^jones-2022-linen-padding-baseline]. Reproduction mail used **modern mild steel** rather than medieval slag-bearing iron; citing Williams (2003), `1–2%` slag reduces fracture toughness by up to **`25%`**, making the modern mild steel reproduction no less resistant than historical iron mail[^jones-2022-slag-toughness-caveat].

### 7.2 Historical vs. Reproduction Ring Geometry & Dynamic Failure Modes

### Table 8: 14th-Century Royal Armouries Mail vs. Reproduction 4-in-1 Mail Dimensions

| Specimen / Source                               | Ring Type | Internal Diameter (`mm`) | Wire Width (`mm`) | Wire Thickness (`mm`) | Areal Density (`kg/m²`) | Citation                                     |
| :---------------------------------------------- | :-------- | :----------------------- | :---------------- | :-------------------- | :---------------------- | :------------------------------------------- |
| **14th-c. Lombard Crinet (`RA 2021, 1`)**       | Riveted   | `6`                      | `2`               | `0.5–1`               | `6` (estimated)         | [^jones-2022-historical-vs-repro-dimensions] |
| **14th-c. Lombard Crinet (`RA 2021, 1`)**       | Solid     | `6`                      | `2`               | `0.5–1`               | `6` (estimated)         | [^jones-2022-historical-vs-repro-dimensions] |
| **4 Other 14th-c. RA Items (`RA 2021, 2–5`)**   | —         | `7.2–8.7`                | —                 | `0.8–1.4`             | —                       | [^jones-2022-historical-vs-repro-dimensions] |
| **Reproduction 4-in-1 Mail (Mild Steel, 2022)** | Riveted   | `8.1`                    | `1.8`             | `0.8`                 | `7.95` (stretched)      | [^jones-2022-historical-vs-repro-dimensions] |
| **Reproduction 4-in-1 Mail (Mild Steel, 2022)** | Solid     | `8.0`                    | `2.1`             | `0.9`                 | `7.95` (stretched)      | [^jones-2022-historical-vs-repro-dimensions] |

- **Millimeter-Scale Heterogeneity & Solid vs. Riveted Failure:** Individual shots exhibited wide penetration variance depending on whether the M8 bodkin first centered a riveted ring, a solid ring, two overlapping rings, or the flat wire body[^jones-2022-dynamic-ring-failure]. Centered **solid rings** were usually not broken (though **1 breakage** occurred) but suffered **severe distortion**, permitting deeper tip travel than intact rings; centered **riveted rings** usually failed by **rivet failure with ring opening**, though some instances broke the more slender riveted wire while leaving the rivet intact[^jones-2022-dynamic-ring-failure].
- **Broadhead Negation Threshold:** Mail paired with **`≥3` layers of linen** (`~1.32 kg/m²` textile) was sufficient to negate broad-bladed sharp-edged arrowheads that would inflict severe cutting wounds on unarmoured targets[^jones-2022-broadhead-negation].

### 7.3 Penetration Depth vs. Linen Padding & Beeswax Lubrication (`37 J` M8 Bodkin at `9 m`)

### Table 9: Shot Counts (`n = 10`/Condition) Reaching Penetration Depths & Mean Depths Beyond Final Linen Layer (Table 3)

| Linen Layers (`0.44 kg/m²` each) | Beeswax Coat | `≥10 mm` | `≥20 mm` | `≥30 mm` | `≥40 mm` | `≥50 mm` | `≥60 mm` | `≥70 mm` | Mean All (`mm`) | Mean Riveted (`mm`) | `NR` (Centered Riveted) | Two-Tailed `t`-Test `p` (`tR`) | Citation                          |
| :------------------------------- | :----------- | :------- | :------- | :------- | :------- | :------- | :------- | :------- | :-------------- | :------------------ | :---------------------- | :----------------------------- | :-------------------------------- |
| **3**                            | No           | `10`     | `10`     | `9`      | `5`      | `4`      | `2`      | `0`      | `45.2`          | `62.2`              | `4`                     | `N.A.`                         | [^jones-2022-table-3-penetration] |
| **5**                            | No           | `10`     | `10`     | `6`      | `3`      | `1`      | `0`      | `0`      | `35.8`          | `39.8`              | `8`                     | `0.0427` (vs. 5+Wax)           | [^jones-2022-table-3-penetration] |
| **5**                            | Yes          | `10`     | `10`     | `9`      | `5`      | `3`      | `3`      | `2`      | `44.8`          | `62.5`              | `4`                     | `0.0427` (vs. 5 No Wax)        | [^jones-2022-table-3-penetration] |
| **8**                            | No           | `10`     | `10`     | `1`      | `0`      | `0`      | `0`      | `0`      | `24.8`          | `25.5`              | `4`                     | `0.0052` (vs. 8+Wax)           | [^jones-2022-table-3-penetration] |
| **8**                            | Yes          | `10`     | `10`     | `9`      | `5`      | `4`      | `3`      | `0`      | `45.0`          | `53.3`              | `6`                     | `0.0052` (vs. 8 No Wax)        | [^jones-2022-table-3-penetration] |
| **24 (`19 mm`)**                 | Yes          | `2`      | `0`      | `0`      | `0`      | `0`      | `0`      | `0`      | `5.6`           | `5.75`              | `4`                     | `N.A.`                         | [^jones-2022-table-3-penetration] |

- **Wax Lubrication Effect:** Dipping/wiping the M8 bodkin with beeswax significantly increased riveted-ring penetration at the 95% confidence level—raising mean depth across all shots from **`35.8 → 44.8 mm`** (5 layers) and **`24.8 → 45.0 mm`** (8 layers), and across riveted-centered shots (`tR`) from **`39.8 → 62.5 mm`** (`p = 0.0427`, 5 layers) and **`25.5 → 53.3 mm`** (`p = 0.0052`, 8 layers; >`20 mm` mean increase overall)[^jones-2022-wax-effect-significance].
- **Complete-Protection vs. Load Ceiling:** Even **24 linen layers (`19 mm`)** under mail allowed waxed bodkins to pierce the final layer on `8/10` shots, with `2/10` shots reaching **`12 mm`**—narrowly failing the `≤9 mm` UK police stab-resistant benchmark while pushing horse armour mass to `56 kg` (`178 kg` total load, `+28 kg` over the `150 kg` all-day limit) and imposing severe equine heat stress[^jones-2022-24-layer-threshold-and-load]. Within a realistic all-day cavalry padding range (`3–8` layers), almost all shots exceeded `20 mm`, at least half exceeded `40 mm` (under waxed or 3-layer conditions), and some exceeded `60 mm` (where even a `12.5 mm` caudal neck wound could puncture the carotid artery)[^jones-2022-cavalry-wound-implication].

---

## 8. Remaining Empirical Gaps (Mail & Padding Impact Regime)

- **High-Energy (`>37 J`) & Non-Arrow Weapon Modalities:** Vaulted tests end at a `37 J` (`72 lb`) longbow M8 bodkin shot at `9 m`, leaving zero vaulted dynamic impact data for higher-energy _Mary Rose_-class warbows (`>100 lb` median to `160 lb / 712 N+`, exceeding the `37 J` test bow), crossbow quarrels/bolts, spears/lances, rondel daggers, or sword cuts and thrusts against riveted+solid mail over padded gambeson[^jones-2022-bodkin-and-bow-energy][^jones-2022-historical-bow-context][^warner-2015-apparatus-and-sample-size].
- **Wrought-Iron vs. Mild-Steel Dynamic Equivalence:** Both vaulted sources tested modern mild steel (`1018` / galvanized or Indian reproduction rings); although Williams (2003) is cited for up to `25%` fracture-toughness loss in `1–2%` slag-bearing bloomery iron, no direct dynamic impact dataset in the vault compares historical slag-bearing wrought iron or case-hardened/quenched steel rings head-to-head against mild steel[^jones-2022-slag-toughness-caveat][^warner-2015-mild-steel-properties].
- **Behind-Mail Blunt Trauma & Oblique Impact Angles:** Jones & Herbert-Davies (2022) measured penetration depth into a polyurethane foam target boss rather than soft-tissue/rib blunt impulse beneath unperforated mail+padding, and tested perpendicular `9 m` shots without varying oblique angle of incidence[^jones-2022-shot-protocol].
