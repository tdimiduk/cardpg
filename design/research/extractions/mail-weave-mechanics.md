---
title: "Mail Weave Mechanics"
doc_type: "extraction"
track: "verisimilitude"
origin: "AI synthesized"
epistemic_status:
  confidence: "high"
  vetted_by_human: false
  vetting_notes: "Extracted from Antonia J. N. Warner (2015), 'Relative Tensile Strengths of Chainmail Weaves' (vaulted under misattributed slug stone-2012-chainmail-tensile-strengths). Covers quasi-static (0.05 mm/s) uniaxial tensile tests and 2-ring SolidWorks FEA on unbacked modern 1018/galvanized mild steel rings across closure methods, weaves, diameters, gauges, split orientations, and split widths, with explicit missing-page and domain boundaries."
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
