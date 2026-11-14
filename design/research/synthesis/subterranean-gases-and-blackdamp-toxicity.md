---
title: "Subterranean Gases and Blackdamp Toxicity"
doc_type: "synthesis"
track: "verisimilitude"
origin: "AI synthesized"
epistemic_status:
  confidence: "high"
  audited_by: "Gemini 4 Hydrogen (Antigravity)"
  vetted_by_human: false
  vetting_notes: "Grounded in Haldane (1895/1896) mine toxicology experiments for blackdamp, firedamp, CO, lamp extinction (17.1–17.6% O2), and acute hypoxic syncope (40–50 s at <1–2% O2), paired with MSHA (2008) Module 2 mine rescue gas limits (O2, CO2, CH4, CO, H2S) and OSHA (2026) H2S ppm dose-response, olfactory paralysis (>=100 ppm), NIOSH REL/IDLH, and knockdown timelines."
related_files:
  - "design/research/synthesis/consequences-exploration.md"
vault_sources:
  - "design/research/sources/verisimilitude/haldane-1895-investigation-mine-air-blackdamp"
  - "design/research/sources/verisimilitude/msha-2008-mine-rescue-team-training-3027"
  - "design/research/sources/verisimilitude/osha-hydrogen-sulfide-hazards"
---

# Subterranean Gases and Blackdamp Toxicity

This synthesis provides physical, chemical, and physiological benchmarks for atmospheric hazards in unventilated subterranean structures, mines, and confined underground spaces.

---

## 1. Taxonomy and Physical Behavior of Subterranean "Damps"

| Hazard Gas / Mixture               | Composition & Origin                                                                                                                                                                                                          | Buoyancy & Stratification                                                                                                                                                                                                                                                                                                                                                                                                                          | Key Thresholds & Toxicity                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      | Citation                                                                                                                                                                                                                        |
| :--------------------------------- | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Blackdamp (Chokedamp / Stythe)** | ~87% nitrogen ($N_2$) + ~13% carbon dioxide ($CO_2$), residual gas from slow oxidation[^haldane-1895-investigation-mine-air-blackdamp-blackdamp-composition][^haldane-1895-investigation-mine-air-blackdamp-blackdamp-origin] | ~4.5% denser than air (cooled after-damp SG ~1.037 vs. air 1.000); settles in floor layers unless >9 °C warmer than intake air or mixed with firedamp[^haldane-1895-investigation-mine-air-blackdamp-blackdamp-specific-gravity][^haldane-1895-investigation-mine-air-blackdamp-afterdamp-blackdamp-floor-layer]                                                                                                                                   | ~15% blackdamp extinguishes lamps; ~50% required for formidable human symptoms; $CO_2$ triggers warning panting before severe $O_2$ deficit[^haldane-1895-investigation-mine-air-blackdamp-firedamp-blackdamp-thresholds][^haldane-1895-investigation-mine-air-blackdamp-blackdamp-panting-warning]                                                                                                                                                                                                                                                                                                                                                                                                            | [^haldane-1895-investigation-mine-air-blackdamp-blackdamp-composition][^haldane-1895-investigation-mine-air-blackdamp-blackdamp-specific-gravity][^haldane-1895-investigation-mine-air-blackdamp-firedamp-blackdamp-thresholds] |
| **Firedamp**                       | Methane / marsh gas ($CH_4$)[^haldane-1895-investigation-mine-air-blackdamp-firedamp-composition]; non-toxic asphyxiant via $O_2$ displacement[^msha-2008-mine-rescue-team-training-3027-ch4-asphyxiation]                    | SG `0.5545` (air = `1.0`)[^msha-2008-mine-rescue-team-training-3027-ch4-sg]; ~80% density difference vs. air; rises to roof/ceiling vaults with sharp boundary layers, even carrying admixed blackdamp upward[^haldane-1895-investigation-mine-air-blackdamp-blackdamp-specific-gravity][^haldane-1895-investigation-mine-air-blackdamp-stratification-fiery-vs-nonfiery][^haldane-1895-investigation-mine-air-blackdamp-mixed-blackdamp-buoyancy] | Explosive **5%–15%** with $\ge 12.1\%\ O_2$ (peak **9.5%–10%**)[^msha-2008-mine-rescue-team-training-3027-ch4-explosive-range][^msha-2008-mine-rescue-team-training-3027-ch4-most-explosive]; Haldane noted flame extinction at ~5% and non-inflammability above 11.1–13%[^haldane-1895-investigation-mine-air-blackdamp-firedamp-explosive-limits][^haldane-1895-investigation-mine-air-blackdamp-firedamp-blackdamp-thresholds]                                                                                                                                                                                                                                                                              | [^haldane-1895-investigation-mine-air-blackdamp-firedamp-composition][^msha-2008-mine-rescue-team-training-3027-ch4-sg][^msha-2008-mine-rescue-team-training-3027-ch4-explosive-range]                                          |
| **Stinkdamp ($H_2S$)**             | Trace sulphuretted hydrogen ($H_2S$) mixed with firedamp or stagnant sulfur sources[^haldane-1895-investigation-mine-air-blackdamp-sulphuretted-hydrogen]                                                                     | SG `1.1906` (heavier than air); collects in low areas and dissolves in water[^msha-2008-mine-rescue-team-training-3027-h2s-sg]                                                                                                                                                                                                                                                                                                                     | Rotten-egg odor at **0.01–1.5 ppm**; NIOSH REL ceiling **10 ppm**; NIOSH IDLH & olfactory paralysis **100–150 ppm** (loss of smell in 2–15 min); collapse in **5 min** at **500–700 ppm**; **1–2 breath knockdown** & death at **700–1000 ppm**; near-instant death **1000–2000+ ppm**; explosive **4.3%–45.5%** (peak **14.2%**)[^osha-hydrogen-sulfide-hazards-odor-threshold][^osha-hydrogen-sulfide-hazards-rel-ceiling][^osha-hydrogen-sulfide-hazards-idlh][^osha-hydrogen-sulfide-hazards-olfactory-fatigue-100][^osha-hydrogen-sulfide-hazards-knockdown-700-1000][^msha-2008-mine-rescue-team-training-3027-h2s-explosive-range]                                                                      | [^haldane-1895-investigation-mine-air-blackdamp-sulphuretted-hydrogen][^msha-2008-mine-rescue-team-training-3027-h2s-sg][^osha-hydrogen-sulfide-hazards-knockdown-700-1000]                                                     |
| **After-damp & "Gobstink" ($CO$)** | Carbon monoxide ($CO$) in explosion after-damp, smoke, and spontaneously heated coal[^haldane-1895-investigation-mine-air-blackdamp-gobstink-co]                                                                              | SG `0.9672` (slightly lighter than air)[^msha-2008-mine-rescue-team-training-3027-co-sg]; remains hazardous even where $O_2$ supports lamps (<16% after-damp / ~0.5% $CO$ allows lamps to burn)[^haldane-1895-investigation-mine-air-blackdamp-afterdamp-lamp-extinction]                                                                                                                                                                          | **200–300×** $O_2$ Hb affinity[^msha-2008-mine-rescue-team-training-3027-co-hemoglobin] (~250× in Haldane[^haldane-1895-investigation-mine-air-blackdamp-co-affinity-saturation]); 8-hr TLV **50 ppm**; **500 ppm (0.05%)** fatal within **3 h**[^msha-2008-mine-rescue-team-training-3027-co-tlv][^msha-2008-mine-rescue-team-training-3027-co-500ppm-3hr]; **1500–2000 ppm** extremely dangerous[^msha-2008-mine-rescue-team-training-3027-co-1500-2000ppm]; 0.1% CO (~50% Hb) causes leg collapse, 0.2% unconsciousness, 0.3% certain death[^haldane-1895-investigation-mine-air-blackdamp-co-affinity-saturation]; explosive **12.5%–74.2%**[^msha-2008-mine-rescue-team-training-3027-co-explosive-range] | [^haldane-1895-investigation-mine-air-blackdamp-gobstink-co][^msha-2008-mine-rescue-team-training-3027-co-tlv][^msha-2008-mine-rescue-team-training-3027-co-500ppm-3hr]                                                         |

---

## 2. Flame Extinction vs. Human Survival Margins

Historical colliery experiments by Haldane (1895) established that open flames extinguish at higher oxygen concentrations than those required to incapacitate a resting human:

- **Safe Flame Margin ($\ge 18\%\ O_2$):** Candles and lamps burn fairly well down to ~18% $O_2$, above any symptoms of oxygen deficiency[^haldane-1895-investigation-mine-air-blackdamp-lamp-burn-threshold-o2].
- **Flame Extinction ($17.1\%\text{–}17.6\%\ O_2$):** Upright tallow candles extinguish at **$17.6\%\ O_2$**, and horizontal spread-wick candles extinguish at **$17.1\%\ O_2$**[^haldane-1895-investigation-mine-air-blackdamp-lamp-extinction-o2]. This corresponds to ~15% blackdamp or ~5% firedamp[^haldane-1895-investigation-mine-air-blackdamp-firedamp-blackdamp-thresholds] (a Clowes hydrogen test flame persists down to ~10% $O_2$ or 52% blackdamp)[^haldane-1895-investigation-mine-air-blackdamp-clowes-hydrogen-extinction]. Extinction is driven by oxygen dilution rather than $CO_2$ quenching: a candle still burns in 75% $CO_2$ + 25% $O_2$[^haldane-1895-investigation-mine-air-blackdamp-co2-n2-extinction].
- **Human Tolerance Margin vs. Flame Extinction:** Air rendered just extinctive to a candle by nitrogen or blackdamp (~15–16% blackdamp) is harmless to a resting human; up to four times that blackdamp concentration (~50% blackdamp) is required to provoke formidable symptoms[^haldane-1895-investigation-mine-air-blackdamp-blackdamp-lamp-vs-human][^haldane-1895-investigation-mine-air-blackdamp-firedamp-blackdamp-thresholds]. However, any **sudden physical exertion** in air unable to support a light can trigger temporary loss of consciousness[^haldane-1895-investigation-mine-air-blackdamp-o2-exertion-syncope], and **carbon monoxide** remains lethal even when lamps still burn[^haldane-1895-investigation-mine-air-blackdamp-afterdamp-lamp-extinction].
- **Gradual $O_2$ Depletion Cascade:** Deeper breathing begins at **12% $O_2$**; faster, deeper breathing and bluish lips at **10% $O_2$**; leaden facial color with mild distress at **8% $O_2$**; and marked panting, clouding of senses, loss of limb power, and eventual death at **5–6% $O_2$**[^haldane-1895-investigation-mine-air-blackdamp-o2-gradual-symptoms].
- **$CO_2$ Hypercapnic Warning Cascade:** Increasing $CO_2$ deepens breathing at **3–4%**, causes distinct panting and frontal headache at **6%**, very distressing panting at **7–8%**, extreme respiratory distress at **10–11%**, anesthetic benumbing/unconsciousness above **11–15%**, and rapid death at **50%**[^haldane-1895-investigation-mine-air-blackdamp-co2-physiological-thresholds]. In blackdamp mixtures, rising $CO_2$ provokes unmistakable panting well before hypoxic collapse[^haldane-1895-investigation-mine-air-blackdamp-blackdamp-panting-warning].

---

## 3. Stratification & Acute Hypoxic Syncope Kinetics

- **Floor vs. Roof Stratification:** In non-fiery unventilated workings, dense blackdamp settles along the floor while fresher air remains near the roof; in fiery mines, buoyant firedamp (even mixed with blackdamp) rises to the ceiling while cleaner air stays low[^haldane-1895-investigation-mine-air-blackdamp-stratification-fiery-vs-nonfiery][^haldane-1895-investigation-mine-air-blackdamp-mixed-blackdamp-buoyancy].
- **Acute Hypoxic Syncope (<1–2% $O_2$):** Inhaling air containing less than 1–2% $O_2$ (an undiluted blackdamp, nitrogen, or firedamp pocket) causes **loss of consciousness within ~40–50 seconds** with no prior warning symptom—faster than drowning or strangulation because oxygen already in the lungs is rapidly washed out—followed quickly by convulsions and respiratory arrest[^haldane-1895-investigation-mine-air-blackdamp-acute-hypoxic-syncope].
- **Post-Exposure Cardiac Window & CO Paradox:** The heart continues beating for **2–8 minutes** (in animal trials; likely longer in humans) after respiratory arrest, allowing artificial respiration to restore breathing though consciousness may remain absent for hours[^haldane-1895-investigation-mine-air-blackdamp-hypoxic-cardiac-survival]. In explosion after-damp (~1–1.5% $CO$), unconsciousness occurs in **~8–12 min** and death in **~40–60 min**[^haldane-1895-investigation-mine-air-blackdamp-co-afterdamp-track-timeline], and entering cool intake air (~5.6 °C / 10 °F cooler) can precipitate immediate post-exposure syncope[^haldane-1895-investigation-mine-air-blackdamp-co-cool-air-syncope].

---

## 4. Modern Occupational & Confined-Space Thresholds (MSHA / NIOSH / OSHA)

### A. Oxygen Deficiency, Carbon Dioxide, Methane, and Carbon Monoxide Operational Limits

| Gas / Parameter                         | Concentration / Threshold                                                                                | Physiological Effect or Operational Limit                                           | Source      | Citation                                                                                                                                                                                                                                                                                      |
| :-------------------------------------- | :------------------------------------------------------------------------------------------------------- | :---------------------------------------------------------------------------------- | :---------- | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Normal Dry Sea-Level Air**            | **21% $O_2$**, 78% $N_2$, ~0.03% $CO_2$, ~1% Ar/trace                                                    | Ambient baseline prior to confined-space depletion or contamination                 | MSHA (2008) | [^msha-2008-mine-rescue-team-training-3027-normal-air-o2][^msha-2008-mine-rescue-team-training-3027-co2-normal]                                                                                                                                                                               |
| **$O_2$ Deficiency — Compensatory**     | **~17% $O_2$**                                                                                           | Faster and deeper compensatory breathing begins                                     | MSHA (2008) | [^msha-2008-mine-rescue-team-training-3027-o2-17pct]                                                                                                                                                                                                                                          |
| **$O_2$ Deficiency — Cerebral Hypoxia** | **15% $O_2$**                                                                                            | Dizziness and headaches                                                             | MSHA (2008) | [^msha-2008-mine-rescue-team-training-3027-o2-15pct]                                                                                                                                                                                                                                          |
| **$O_2$ Deficiency — Syncope**          | **9% $O_2$**                                                                                             | Exposed individual may lose consciousness                                           | MSHA (2008) | [^msha-2008-mine-rescue-team-training-3027-o2-9pct]                                                                                                                                                                                                                                           |
| **$O_2$ Deficiency — Fatal**            | **$\le 6\%\ O_2$**                                                                                       | Almost always fatal                                                                 | MSHA (2008) | [^msha-2008-mine-rescue-team-training-3027-o2-6pct]                                                                                                                                                                                                                                           |
| **$CO_2$ 8-Hour TLV / Properties**      | **5,000 ppm (0.500%)**; SG `1.5291`; non-flammable                                                       | Average 8-hr daily limit; dense gas settles near floors and low points in still air | MSHA (2008) | [^msha-2008-mine-rescue-team-training-3027-co2-tlv][^msha-2008-mine-rescue-team-training-3027-co2-sg][^msha-2008-mine-rescue-team-training-3027-co2-flammability]                                                                                                                             |
| **$CO_2$ Hypercapnia Tiers**            | **$\ge 2\%$** deeper/faster breathing; **5%** +300% respiration; **10%** violent panting / fatal         | Steep respiratory stimulation well before suffocation                               | MSHA (2008) | [^msha-2008-mine-rescue-team-training-3027-co2-2pct][^msha-2008-mine-rescue-team-training-3027-co2-5pct][^msha-2008-mine-rescue-team-training-3027-co2-10pct]                                                                                                                                 |
| **$CH_4$ Explosion Window**             | **5%–15% $CH_4$** ($\ge 12.1\%\ O_2$; peak **9.5%–10%**)                                                 | Buoyant (SG `0.5545`) flammable gas requiring at least 12.1% $O_2$ for explosion    | MSHA (2008) | [^msha-2008-mine-rescue-team-training-3027-ch4-sg][^msha-2008-mine-rescue-team-training-3027-ch4-explosive-range][^msha-2008-mine-rescue-team-training-3027-ch4-most-explosive]                                                                                                               |
| **$CO$ Exposure & Lethality**           | TLV **50 ppm**; **500 ppm** fatal in 3 h; **1500–2000 ppm** extremely dangerous; LEL–UEL **12.5%–74.2%** | Cumulative blood poisoning (200–300× Hb affinity vs. $O_2$)                         | MSHA (2008) | [^msha-2008-mine-rescue-team-training-3027-co-tlv][^msha-2008-mine-rescue-team-training-3027-co-hemoglobin][^msha-2008-mine-rescue-team-training-3027-co-500ppm-3hr][^msha-2008-mine-rescue-team-training-3027-co-1500-2000ppm][^msha-2008-mine-rescue-team-training-3027-co-explosive-range] |

### B. Hydrogen Sulfide ($H_2S$) Dose-Response & Olfactory Failure Cascade

Hydrogen sulfide is dangerous both for its ultra-rapid cellular toxicity and because **olfactory fatigue/paralysis eliminates its rotten-egg warning odor at the exact threshold deemed Immediately Dangerous to Life or Health (100 ppm)**[^osha-hydrogen-sulfide-hazards-idlh][^osha-hydrogen-sulfide-hazards-olfactory-fatigue-100][^msha-2008-mine-rescue-team-training-3027-h2s-odor-fatigue]:

| $H_2S$ Concentration               | Sensory & Clinical Effects                                                                                                                                                                                  | Time Window                                       | Citation                                                                                                                                                |
| :--------------------------------- | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :------------------------------------------------ | :------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **0.00011–0.00033 ppm**            | Ambient typical background concentration                                                                                                                                                                    | Baseline                                          | [^osha-hydrogen-sulfide-hazards-background]                                                                                                             |
| **0.01–1.5 ppm**                   | Rotten-egg odor first noticeable; more offensive at **3–5 ppm**                                                                                                                                             | Immediate sensory cue                             | [^osha-hydrogen-sulfide-hazards-odor-threshold][^osha-hydrogen-sulfide-hazards-odor-offensive]                                                          |
| **2–5 ppm**                        | Nausea, tearing of eyes, headaches, loss of sleep; bronchial constriction in some asthma patients                                                                                                           | Prolonged exposure                                | [^osha-hydrogen-sulfide-hazards-subacute-2-5]                                                                                                           |
| **10 ppm**                         | **NIOSH REL (10-min ceiling)**                                                                                                                                                                              | 10-min occupational limit                         | [^osha-hydrogen-sulfide-hazards-rel-ceiling]                                                                                                            |
| **20 ppm**                         | Possible fatigue, appetite loss, headache, irritability, poor memory, dizziness                                                                                                                             | Exposure-dependent                                | [^osha-hydrogen-sulfide-hazards-neuro-20]                                                                                                               |
| **>30 ppm**                        | Odor shifts to sweet or sickeningly sweet                                                                                                                                                                   | Sensory warning distortion                        | [^osha-hydrogen-sulfide-hazards-odor-sweet]                                                                                                             |
| **50–100 ppm**                     | Slight conjunctivitis ("gas eye") and respiratory irritation; digestive upset and appetite loss                                                                                                             | 1 hour                                            | [^osha-hydrogen-sulfide-hazards-gas-eye-50-100][^msha-2008-mine-rescue-team-training-3027-h2s-50-100ppm]                                                |
| **100–150 ppm**                    | **NIOSH IDLH (100 ppm)**; **olfactory fatigue/paralysis (loss of smell)**; coughing/eye irritation (2–15 min), altered breathing/drowsiness (15–30 min), throat irritation (1 h), possible death after 48 h | 2–15 min for loss of smell; hours–48 h escalation | [^osha-hydrogen-sulfide-hazards-idlh][^osha-hydrogen-sulfide-hazards-olfactory-fatigue-100][^osha-hydrogen-sulfide-hazards-olfactory-paralysis-100-150] |
| **200–300 ppm** (200–700 ppm MSHA) | Marked conjunctivitis and airway irritation at 1 h; pulmonary edema, bronchitis, or pneumonia                                                                                                               | 1 h to prolonged                                  | [^osha-hydrogen-sulfide-hazards-pulmonary-edema-200-300][^msha-2008-mine-rescue-team-training-3027-h2s-200-700ppm]                                      |
| **500–700 ppm**                    | Staggering and collapse (**5 min**); serious eye damage (**30 min**); death (**30–60 min**)                                                                                                                 | 5–60 min                                          | [^osha-hydrogen-sulfide-hazards-toxicity-500-700]                                                                                                       |
| **700–1000 ppm**                   | Rapid unconsciousness (**"knockdown"** / immediate collapse within **1–2 breaths**), respiratory arrest, death within minutes                                                                               | 1–2 breaths (~seconds to minutes)                 | [^osha-hydrogen-sulfide-hazards-knockdown-700-1000][^msha-2008-mine-rescue-team-training-3027-h2s-700-1000ppm]                                          |
| **1000–2000+ ppm**                 | Nearly instant / immediate death                                                                                                                                                                            | Immediate                                         | [^osha-hydrogen-sulfide-hazards-instant-death-1000-2000][^msha-2008-mine-rescue-team-training-3027-h2s-1000-2000ppm]                                    |

---

## Primary Evidence Anchors

[^haldane-1895-investigation-mine-air-blackdamp-blackdamp-composition]:
    source: haldane-1895-investigation-mine-air-blackdamp
    locator: "p. 16, Section '3. Black-Damp' ([extracted.txt#L1420-L1421](../sources/verisimilitude/haldane-1895-investigation-mine-air-blackdamp/extracted.txt#L1420-L1421))"
    quote: "As already mentioned, black-damp is not a pure gas, but a mixture containing about 87 per cent, of nitrogen and 13 per cent, of carbon dioxide."
    status: unverified

[^haldane-1895-investigation-mine-air-blackdamp-blackdamp-origin]:
    source: haldane-1895-investigation-mine-air-blackdamp
    locator: "p. 9, footnote \* ([extracted.txt#L864-L866](../sources/verisimilitude/haldane-1895-investigation-mine-air-blackdamp/extracted.txt#L864-L866))"
    quote: "black-damp is not carbonic acid, but a mixture of about 87 per cent, of nitrogen and 13 per cent, of carbonic acid. This mixture seems to be, as a rule, nothing but the residual gas left in the slow oxidation of coal by air."
    status: unverified

[^haldane-1895-investigation-mine-air-blackdamp-blackdamp-specific-gravity]:
    source: haldane-1895-investigation-mine-air-blackdamp
    locator: "p. 12 ([extracted.txt#L1114-L1117](../sources/verisimilitude/haldane-1895-investigation-mine-air-blackdamp/extracted.txt#L1114-L1117))"
    quote: "Under favourable conditions this line will be far sharper than that between a layer of pure air and black- damp, since the difference in specific gravity (about 80 per cent.) between pure fire-damp and air is far greater than that between air and pure black- damp (about 4\*5 per cent.)."
    status: unverified

[^haldane-1895-investigation-mine-air-blackdamp-afterdamp-blackdamp-floor-layer]:
    source: haldane-1895-investigation-mine-air-blackdamp
    locator: "p. 9, 'The Composition of After-damp' ([extracted.txt#L775-L781](../sources/verisimilitude/haldane-1895-investigation-mine-air-blackdamp/extracted.txt#L775-L781))"
    quote: "The undiluted after-damp from an explosion with excess of air would have a specific gravity of 1\*037. This is not much higher than that of air (l'OOO) so long as this after-damp remained more than about 9° C. or 16° F. warmer than the (pure) air in the intake roads, and correspondingly more saturated with aqueous vapour, which is lighter than air, it would tend to keep along the roof. The cooled after-damp, on the other hand, would lie along the floor, forming a layer similar to that usually observed in the case of black-damp, which has about the same specific gravity."
    status: unverified

[^haldane-1895-investigation-mine-air-blackdamp-firedamp-composition]:
    source: haldane-1895-investigation-mine-air-blackdamp
    locator: "p. 8, 'The Composition of After-damp' ([extracted.txt#L668-L670](../sources/verisimilitude/haldane-1895-investigation-mine-air-blackdamp/extracted.txt#L668-L670))"
    quote: "The fire-damp, or explosive gas, met with under ordinary circumstances in the coal mines of this country, appears to be nearly always simply methane or marsh gas (CH 4 )."
    status: unverified

[^haldane-1895-investigation-mine-air-blackdamp-firedamp-explosive-limits]:
    source: haldane-1895-investigation-mine-air-blackdamp
    locator: "p. 12 ([extracted.txt#L1137-L1141](../sources/verisimilitude/haldane-1895-investigation-mine-air-blackdamp/extracted.txt#L1137-L1141))"
    quote: "As the result of a recent investigation, Professor Clowes finds that mixtures containing more than 11 to 13 per cent, of methane will not explode. In experiments with natural fire-damp,\* I have myself found that an ordinary spark would not inflame a mixture containing ll'l per cent, of fire-damp in air, although with 1O0 per cent, a violent explosion occurred."
    status: unverified

[^haldane-1895-investigation-mine-air-blackdamp-stratification-fiery-vs-nonfiery]:
    source: haldane-1895-investigation-mine-air-blackdamp
    locator: "p. 28, 'The Distribution of After-damp and other Gases in a Mine after an Explosion' ([extracted.txt#L2385-L2388](../sources/verisimilitude/haldane-1895-investigation-mine-air-blackdamp/extracted.txt#L2385-L2388))"
    quote: "If the mine is a fiery one, the best air will probably be at the lowest places, since the fire-damp, with admixed black-damp, will rise. If the mine is not a fiery one, only black-damp will be formed, and the freshest air will be at the highest places."
    status: unverified

[^haldane-1895-investigation-mine-air-blackdamp-mixed-blackdamp-buoyancy]:
    source: haldane-1895-investigation-mine-air-blackdamp
    locator: "p. 11, Sample No. 4 ([extracted.txt#L1036-L1042](../sources/verisimilitude/haldane-1895-investigation-mine-air-blackdamp/extracted.txt#L1036-L1042))"
    quote: "When tested with an ordinary lamp at the entrance to the road, this gas extinguished the flame without previously showing any noticeable cap. The gas had thus the distinguishing property of black-damp, but was lighter than air, the lamp being extinguished when it was raised towards the roof. The sample was collected (by the light of an electric lamp) at a point along the road, where even a Clowes hydrogen lamp was extinguished. Previously to extinction the hydrogen flame showed a very long (3 per cent.) cap."
    status: unverified

[^haldane-1895-investigation-mine-air-blackdamp-sulphuretted-hydrogen]:
    source: haldane-1895-investigation-mine-air-blackdamp
    locator: "p. 16, Section '4. Fire-Damp' ([extracted.txt#L1460-L1466](../sources/verisimilitude/haldane-1895-investigation-mine-air-blackdamp/extracted.txt#L1460-L1466))"
    quote: "It occasionally happens that fire-damp is mixed with traces of snlphuretted hydrogen. This is easily recognised by the smell of rotten eggs. Sulphuretted hydrogen is excessively poisonous as little ; as 01 per cent, will cause rapid loss of consciousness and death. Smarting of the eyes and catching of the breath are signs of imminent danger from this gas."
    status: unverified

[^haldane-1895-investigation-mine-air-blackdamp-gobstink-co]:
    source: haldane-1895-investigation-mine-air-blackdamp
    locator: "p. 16, Section '5. Carbon Monoxide' ([extracted.txt#L1470-L1471](../sources/verisimilitude/haldane-1895-investigation-mine-air-blackdamp/extracted.txt#L1470-L1471))"
    quote: "This gas is present in after-damp, smoke, and \" gobstink\" (i.e., the mixture of gases given off from coal which has spontaneously heated)."
    status: unverified

[^haldane-1895-investigation-mine-air-blackdamp-lamp-extinction-o2]:
    source: haldane-1895-investigation-mine-air-blackdamp
    locator: "p. 16, Section '2. Nitrogen (Deficiency of Oxygen)' ([extracted.txt#L1414-L1417](../sources/verisimilitude/haldane-1895-investigation-mine-air-blackdamp/extracted.txt#L1414-L1417))"
    quote: "Candles or safety lamps are extinguished when the percentage of oxygen falls to from 17-6 per cent, to 171 per cent.\* An upright tallow dip goes out at about 17 '6 per cent, of oxygen, but by holding it horizontally and spreading out the wick it may be made to burn until the percentage is reduced to 17'1 per cent."
    status: unverified

[^haldane-1895-investigation-mine-air-blackdamp-lamp-burn-threshold-o2]:
    source: haldane-1895-investigation-mine-air-blackdamp
    locator: "p. 8, 'Symptoms produced in Rescuers by After-damp' ([extracted.txt#L646-L648](../sources/verisimilitude/haldane-1895-investigation-mine-air-blackdamp/extracted.txt#L646-L648))"
    quote: "from the fact that the lamps still burned fairly well, there must have been at least 18 per cent, of oxygen in the air, and with that percentage there could be no symptoms due to deficiency of oxygen."
    status: unverified

[^haldane-1895-investigation-mine-air-blackdamp-clowes-hydrogen-extinction]:
    source: haldane-1895-investigation-mine-air-blackdamp
    locator: "p. 16, Section '3. Black-Damp' ([extracted.txt#L1441-L1443](../sources/verisimilitude/haldane-1895-investigation-mine-air-blackdamp/extracted.txt#L1441-L1443))"
    quote: "The flame of a Clowes hydrogen lamp, when adjusted for testing for fire-damp, is extinguished in air containing about 10 per cent, of oxygen or 52 per cent, of black-damp. If fire-damp be present extinction occurs earlier."
    status: unverified

[^haldane-1895-investigation-mine-air-blackdamp-co2-n2-extinction]:
    source: haldane-1895-investigation-mine-air-blackdamp
    locator: "p. 15, Section '1. Carbon Dioxide' ([extracted.txt#L1353-L1357](../sources/verisimilitude/haldane-1895-investigation-mine-air-blackdamp/extracted.txt#L1353-L1357))"
    quote: "According to Professor Clowesf an atmosphere containing about 15 per cent, of carbon dioxide extinguishes lights. Air diluted with 17 per cent, of nitrogen has the same effect (see below). I have myself found that a light (candle) will burn in a mixture containing 75 per cent, of carbon dioxide if 25 per cent, of oxygen be present at the same time."
    status: unverified

[^haldane-1895-investigation-mine-air-blackdamp-blackdamp-lamp-vs-human]:
    source: haldane-1895-investigation-mine-air-blackdamp
    locator: "p. 16, Section '3. Black-Damp' ([extracted.txt#L1435-L1439](../sources/verisimilitude/haldane-1895-investigation-mine-air-blackdamp/extracted.txt#L1435-L1439))"
    quote: "It follows from what has been said above that an atmosphere which has been rendered just extinctive to lamps from admixture with nitrogen or black-damp is harmless to men. In case of urgent necessity a man may penetrate without harm into an atmosphere containing four times as much black-damp as would extinguish a lamp."
    status: unverified

[^haldane-1895-investigation-mine-air-blackdamp-firedamp-blackdamp-thresholds]:
    source: haldane-1895-investigation-mine-air-blackdamp
    locator: "p. 31, 'Suggestions as to the Saving of Life after Colliery Explosions and Fires' ([extracted.txt#L2790-L2792](../sources/verisimilitude/haldane-1895-investigation-mine-air-blackdamp/extracted.txt#L2790-L2792))"
    quote: "About 5 per cent, of fire-damp, or 15 per cent of black-damp, will extinguish a lamp (see p. 21), but about 50 per cent, of either of these gases would be required to cause any formidable symptoms in a man."
    status: unverified

[^haldane-1895-investigation-mine-air-blackdamp-afterdamp-lamp-extinction]:
    source: haldane-1895-investigation-mine-air-blackdamp
    locator: "p. 19, Section '5. Carbon Monoxide' ([extracted.txt#L1688-L1692](../sources/verisimilitude/haldane-1895-investigation-mine-air-blackdamp/extracted.txt#L1688-L1692))"
    quote: "As shown above (p. 16), when more than 16 per cent, of after-damp, or about 05 per cent, of carbon monoxide is present, a lamp will be extinguished. Hence the indications of a lamp will, at least, prevent a man from going into an atmosphere which is very rapidly poisonous from carbon monoxide."
    status: unverified

[^haldane-1895-investigation-mine-air-blackdamp-o2-gradual-symptoms]:
    source: haldane-1895-investigation-mine-air-blackdamp
    locator: "p. 15, Section '2. Nitrogen (Deficiency of Oxygen)' ([extracted.txt#L1368-L1375](../sources/verisimilitude/haldane-1895-investigation-mine-air-blackdamp/extracted.txt#L1368-L1375))"
    quote: "If the reduction is gradual, and the symptoms be carefully watched, it will be noticed that at about 12 per cent, of oxygen (i.e., with a reduction of 9 per cent.) the respirations become just perceptibly deeper. At 10 per cent, the respirations are distinctly deeper and more frequent, and the lips become slightly bluish. At 8 per cent, the face begins to assume a leaden colour, though the distress is still not great. With 5 or 6 per cent, there is marked panting, and this is accompanied by clouding of the senses and loss of power over the limbs, which would probably end sooner or later in death."
    status: unverified

[^haldane-1895-investigation-mine-air-blackdamp-o2-exertion-syncope]:
    source: haldane-1895-investigation-mine-air-blackdamp
    locator: "p. 15, Section '2. Nitrogen (Deficiency of Oxygen)' ([extracted.txt#L1375-L1380](../sources/verisimilitude/haldane-1895-investigation-mine-air-blackdamp/extracted.txt#L1375-L1380))"
    quote: "It is probable that any sudden exertion made in air markedly deficient in oxygen may lead to temporary loss of consciousness, so that sudden efforts should be avoided in all cases where, through accident or necessity, a man is in an atmosphere which will not support a light, and in such a position that he might fall into worse air or otherwise injure himself."
    status: unverified

[^haldane-1895-investigation-mine-air-blackdamp-co2-physiological-thresholds]:
    source: haldane-1895-investigation-mine-air-blackdamp
    locator: "p. 15, Section '1. Carbon Dioxide' ([extracted.txt#L1335-L1350](../sources/verisimilitude/haldane-1895-investigation-mine-air-blackdamp/extracted.txt#L1335-L1350))"
    quote: "Air mixed with 50 per cent, of carbon dioxide causes rapid death, while air mixed with an equal proportion of nitrogen has very little effect. ... In breathing air containing increasing proportions of carbon dioxide, the first distinct effects are felt with about 3 or 4 per cent. The respirations become somewhat deeper, but nothing further is experienced. ... The respirations increase with the percentage, both in frequency and depth, until with about 6 per cent, there is distinct panting. At the same time slight frontal headache may be felt, which often increases for a short time when fresh air is again breathed. At 7 or 8 per cent, the panting is very distressing, especially at first, and with 10 or 11 per cent, the respiratory distress is extreme. With a somewhat higher percentage an anesthetic action seems to occur, so that consciousness is benumbed or entirely lost, although life may not be endangered, at least for many hours, judging from experiments on animals."
    status: unverified

[^haldane-1895-investigation-mine-air-blackdamp-blackdamp-panting-warning]:
    source: haldane-1895-investigation-mine-air-blackdamp
    locator: "p. 16, Section '3. Black-Damp' ([extracted.txt#L1424-L1433](../sources/verisimilitude/haldane-1895-investigation-mine-air-blackdamp/extracted.txt#L1424-L1433))"
    quote: "On the other hand, a simple calculation will show that before any real danger can occur the carbonic acid will, by causing severe panting, have given distinct warning of the impending danger.f ... panting begins long before there is serious danger, while panting from deficiency of oxygen hardly occurs until danger is imminent."
    status: unverified

[^haldane-1895-investigation-mine-air-blackdamp-acute-hypoxic-syncope]:
    source: haldane-1895-investigation-mine-air-blackdamp
    locator: "p. 15, Section '2. Nitrogen (Deficiency of Oxygen)' ([extracted.txt#L1380-L1386](../sources/verisimilitude/haldane-1895-investigation-mine-air-blackdamp/extracted.txt#L1380-L1386))"
    quote: "When air containing less than 1 or 2 per cent, of oxygen is breathed, loss of consciousness, without any distinct previous warning symptom, occurs within about 40 or 50 seconds. Loss of consciousness in air deprived of oxygen is more rapid than in drowning or strangling, since in the former case not only is the supply of fresh oxygen cut off, but the oxygen previously in the lungs in rapidly washed out. Loss of consciousness is quickly succeeded by convulsions, which are followed by cessation of the respirations."
    status: unverified

[^haldane-1895-investigation-mine-air-blackdamp-hypoxic-cardiac-survival]:
    source: haldane-1895-investigation-mine-air-blackdamp
    locator: "p. 15–16, Section '2. Nitrogen (Deficiency of Oxygen)' ([extracted.txt#L1386-L1413](../sources/verisimilitude/haldane-1895-investigation-mine-air-blackdamp/extracted.txt#L1386-L1413))"
    quote: "The heart still continues to beat, in the case of cats and dogs, for from two to eight minutes in man this period is probably longer ... seems to be a general rule that the larger an animal is the longer it will resist asphyxiation. ... So long as the heart is beating, however feebly, animation may be restored by artificial respiration. This may require to be continued for a considerable period, as the after effects of deprivation of oxygen are very serious, and the respiratory centre may not recover for some time. After the breathing has been re-established consciousness may not return for many hours, and very careful treatment may be required to avert death at a later stage."
    status: unverified

[^haldane-1895-investigation-mine-air-blackdamp-co-affinity-saturation]:
    source: haldane-1895-investigation-mine-air-blackdamp
    locator: "p. 17, Section '5. Carbon Monoxide' ([extracted.txt#L1513-L1529](../sources/verisimilitude/haldane-1895-investigation-mine-air-blackdamp/extracted.txt#L1513-L1529))"
    quote: "The affinity of carbon monoxide for haemoglobin is about 250 times as great as that of oxygen. In other words, the haemoglobin of blood brought into contact with air containing about 0\*1 per cent, of carbon monoxide will finally become about equally saturated with carbon monoxide and oxygen. ... When the blood of the living body has become about 50 per cent, saturated with carbon monoxide there is loss of power over the legs. ... With less than Ol per cent, of the gas in the air the blood does not become more than 50 per cent, saturated, so that even a prolonged exposure does not cause complete helplessness. With 0-2 per cent, the blood will become about 67 per cent, saturated, and complete helplessness, with loss of consciousness, would doubtless occur. ... 0-30 per cent, would certainly cause death in time."
    status: unverified

[^haldane-1895-investigation-mine-air-blackdamp-co-symptom-thresholds]:
    source: haldane-1895-investigation-mine-air-blackdamp
    locator: "p. 18, Section '5. Carbon Monoxide' ([extracted.txt#L1570-L1577](../sources/verisimilitude/haldane-1895-investigation-mine-air-blackdamp/extracted.txt#L1570-L1577))"
    quote: "The first and most important signs of the accumulation of carbon monoxide in the blood are dizziness, weakness in the legs, dimness of sight, and palpitation following any extra exertion, such as lifting a heavy weight, ascending a steep incline, or running. These symptoms become quite distinct when the blood is about 25 to 30 per cent, saturated. As the saturation increases, the symptoms become more and more marked, until finally, at about 50 per cent, saturation, the limbs are so weak that any effort to walk causes them to give way entirely."
    status: unverified

[^haldane-1895-investigation-mine-air-blackdamp-co-clearance-recovery]:
    source: haldane-1895-investigation-mine-air-blackdamp
    locator: "p. 18, Section '5. Carbon Monoxide' ([extracted.txt#L1591-L1607](../sources/verisimilitude/haldane-1895-investigation-mine-air-blackdamp/extracted.txt#L1591-L1607))"
    quote: "A man who has been only partially disabled by carbon monoxide, or who has only been helpless or unconscious for a short time, will usually recover completely within a few hours. Recovery is accompanied by very severe headache, and often by nausea and vomiting. ... From experiments on myself I calculated that about six hours are required for the carbon monoxide to disappear entirely from the blood in severe cases of poisoning. ... It seems probable that after an hour or two in fresh air so much of the carbon monoxide will have left the blood that the normal oxygen supply to the tissues will be re-established."
    status: unverified

[^haldane-1895-investigation-mine-air-blackdamp-co-afterdamp-track-timeline]:
    source: haldane-1895-investigation-mine-air-blackdamp
    locator: "p. 24, 'I.—After-damp' ([extracted.txt#L2116-L2135](../sources/verisimilitude/haldane-1895-investigation-mine-air-blackdamp/extracted.txt#L2116-L2135))"
    quote: "It seems probable, to judge from all the available data, that the mixture of gases left along the track of the explosion contained on an average about 1 to 1^ per cent, of carbon monoxide, 50 to 70 per cent, of air. 4 to 6 per cent, of carbonic acid, and the rest chiefly nitrogen. ... To judge from the experiments on mice, described above, and from the fact that the respiratory exchange of a mouse is about 20 times as rapid as that of a man (see p. 20), the interval would amount to about 40 minutes or an hour. This, then, would be the interval available for rescue. Loss of consciousness would occur much earlier, probably within 8 to 12 minutes, according to an estimate based on the data given on p. 17."
    status: unverified

[^haldane-1895-investigation-mine-air-blackdamp-co-cool-air-syncope]:
    source: haldane-1895-investigation-mine-air-blackdamp
    locator: "p. 19, Section '5. Carbon Monoxide' ([extracted.txt#L1647-L1656](../sources/verisimilitude/haldane-1895-investigation-mine-air-blackdamp/extracted.txt#L1647-L1656))"
    quote: "The first effect of cool fresh air seems, for some reason or other, to be somewhat dangerous. After the Albion Pit explosion it was noticed that some of the rescued men seemed to lose consciousness on being brought to the fresh air (see p. 37). Mr. Clirystle, Manager at the Oldfield Colliery, North Staffordshire, informs me that in dealing with a gobfire he observed that men who were affected by the gas from the heated coal immediately got worse, or even lost consciousness, if they went into an intake air-way to rest. ... He himself lay unconscious for a long time in the air- way, the temperature of which was about 10° Fah. lower than that of the level on which the men were working."
    status: unverified

[^msha-2008-mine-rescue-team-training-3027-normal-air-o2]:
    source: msha-2008-mine-rescue-team-training-3027
    locator: "Module 2, p. 2-12, Normal Air ([extracted.txt#L1077-L1079](../sources/verisimilitude/msha-2008-mine-rescue-team-training-3027/extracted.txt#L1077-L1079))"
    quote: "Clean, dry air at sea level is made up of 78 percent nitrogen and 21 percent oxygen. The remaining one percent is made up of argon, carbon dioxide, and small traces of other gases."
    status: unverified

[^msha-2008-mine-rescue-team-training-3027-o2-17pct]:
    source: msha-2008-mine-rescue-team-training-3027
    locator: "Module 2, p. 2-14, Oxygen (O2) ([extracted.txt#L1169-L1170](../sources/verisimilitude/msha-2008-mine-rescue-team-training-3027/extracted.txt#L1169-L1170))"
    quote: "When the oxygen content of air drops to about 17 percent, you’ll begin to breathe faster and deeper because your body is trying to compensate for the lack of oxygen."
    status: unverified

[^msha-2008-mine-rescue-team-training-3027-o2-15pct]:
    source: msha-2008-mine-rescue-team-training-3027
    locator: "Module 2, p. 2-14, Oxygen (O2) ([extracted.txt#L1170-L1171](../sources/verisimilitude/msha-2008-mine-rescue-team-training-3027/extracted.txt#L1170-L1171))"
    quote: "A 15 percent concentration will cause dizziness and headaches."
    status: unverified

[^msha-2008-mine-rescue-team-training-3027-o2-9pct]:
    source: msha-2008-mine-rescue-team-training-3027
    locator: "Module 2, p. 2-14, Oxygen (O2) ([extracted.txt#L1171-L1172](../sources/verisimilitude/msha-2008-mine-rescue-team-training-3027/extracted.txt#L1171-L1172))"
    quote: "If the oxygen content of the air you’re breathing drops as low as 9 percent, you may lose consciousness."
    status: unverified

[^msha-2008-mine-rescue-team-training-3027-o2-6pct]:
    source: msha-2008-mine-rescue-team-training-3027
    locator: "Module 2, p. 2-14, Oxygen (O2) ([extracted.txt#L1172-L1173](../sources/verisimilitude/msha-2008-mine-rescue-team-training-3027/extracted.txt#L1172-L1173))"
    quote: "A 6 per- ... cent concentration or less is almost always fatal."
    status: unverified

[^msha-2008-mine-rescue-team-training-3027-co2-sg]:
    source: msha-2008-mine-rescue-team-training-3027
    locator: "Module 2, p. 2-15, Carbon Dioxide (CO2) ([extracted.txt#L1236](../sources/verisimilitude/msha-2008-mine-rescue-team-training-3027/extracted.txt#L1236))"
    quote: "Specific Gravity. 1.5291"
    status: unverified

[^msha-2008-mine-rescue-team-training-3027-co2-flammability]:
    source: msha-2008-mine-rescue-team-training-3027
    locator: "Module 2, p. 2-15, Carbon Dioxide (CO2) ([extracted.txt#L1238](../sources/verisimilitude/msha-2008-mine-rescue-team-training-3027/extracted.txt#L1238))"
    quote: "Explosive Range and Flammability. Carbon dioxide will neither burn nor explode."
    status: unverified

[^msha-2008-mine-rescue-team-training-3027-co2-normal]:
    source: msha-2008-mine-rescue-team-training-3027
    locator: "Module 2, p. 2-15, Carbon Dioxide (CO2) ([extracted.txt#L1240](../sources/verisimilitude/msha-2008-mine-rescue-team-training-3027/extracted.txt#L1240))"
    quote: "Normal air contains about 0.03 percent carbon dioxide."
    status: unverified

[^msha-2008-mine-rescue-team-training-3027-co2-tlv]:
    source: msha-2008-mine-rescue-team-training-3027
    locator: "Module 2, p. 2-9, Health Hazards ([extracted.txt#L977](../sources/verisimilitude/msha-2008-mine-rescue-team-training-3027/extracted.txt#L977))"
    quote: "The TLV for carbon dioxide (CO2) is higher—5,000 PPM (.500 percent)."
    status: unverified

[^msha-2008-mine-rescue-team-training-3027-co2-2pct]:
    source: msha-2008-mine-rescue-team-training-3027
    locator: "Module 2, p. 2-15, Carbon Dioxide (CO2) ([extracted.txt#L1241-L1242](../sources/verisimilitude/msha-2008-mine-rescue-team-training-3027/extracted.txt#L1241-L1242))"
    quote: "When present in high concentrations (2 percent or higher), carbon dioxide causes you to breathe deeper and faster."
    status: unverified

[^msha-2008-mine-rescue-team-training-3027-co2-5pct]:
    source: msha-2008-mine-rescue-team-training-3027
    locator: "Module 2, p. 2-15, Carbon Dioxide (CO2) ([extracted.txt#L1242-L1243](../sources/verisimilitude/msha-2008-mine-rescue-team-training-3027/extracted.txt#L1242-L1243))"
    quote: "Breathing air containing 5 percent carbon dioxide increases respiration 300 percent, causing difficult breathing."
    status: unverified

[^msha-2008-mine-rescue-team-training-3027-co2-10pct]:
    source: msha-2008-mine-rescue-team-training-3027
    locator: "Module 2, p. 2-15, Carbon Dioxide (CO2) ([extracted.txt#L1243-L1244](../sources/verisimilitude/msha-2008-mine-rescue-team-training-3027/extracted.txt#L1243-L1244))"
    quote: "Breathing air containing 10 percent carbon dioxide causes violent panting and can lead to death."
    status: unverified

[^msha-2008-mine-rescue-team-training-3027-ch4-sg]:
    source: msha-2008-mine-rescue-team-training-3027
    locator: "Module 2, p. 2-22, Methane (CH4) ([extracted.txt#L1567](../sources/verisimilitude/msha-2008-mine-rescue-team-training-3027/extracted.txt#L1567))"
    quote: "Specific Gravity. 0.5545"
    status: unverified

[^msha-2008-mine-rescue-team-training-3027-ch4-explosive-range]:
    source: msha-2008-mine-rescue-team-training-3027
    locator: "Module 2, p. 2-22, Methane (CH4) ([extracted.txt#L1569-L1570](../sources/verisimilitude/msha-2008-mine-rescue-team-training-3027/extracted.txt#L1569-L1570))"
    quote: "Methane is flammable. Its explosive range is 5 to 15 percent when there is at least 12.1 percent oxygen."
    status: unverified

[^msha-2008-mine-rescue-team-training-3027-ch4-most-explosive]:
    source: msha-2008-mine-rescue-team-training-3027
    locator: "Module 2, p. 2-22, Methane (CH4) ([extracted.txt#L1570-L1571](../sources/verisimilitude/msha-2008-mine-rescue-team-training-3027/extracted.txt#L1570-L1571))"
    quote: "Methane is most explosive, however, in the 9.5 to 10 percent range."
    status: unverified

[^msha-2008-mine-rescue-team-training-3027-ch4-asphyxiation]:
    source: msha-2008-mine-rescue-team-training-3027
    locator: "Module 2, p. 2-22, Methane (CH4) ([extracted.txt#L1576-L1577](../sources/verisimilitude/msha-2008-mine-rescue-team-training-3027/extracted.txt#L1576-L1577))"
    quote: "Methane is not toxic. In high concentrations, however, it can cause asphyxiation by lowering the oxygen content of normal air."
    status: unverified

[^msha-2008-mine-rescue-team-training-3027-h2s-sg]:
    source: msha-2008-mine-rescue-team-training-3027
    locator: "Module 2, p. 2-19, Hydrogen Sulfide (H2S) ([extracted.txt#L1449](../sources/verisimilitude/msha-2008-mine-rescue-team-training-3027/extracted.txt#L1449))"
    quote: "Specific Gravity. 1.1906"
    status: unverified

[^msha-2008-mine-rescue-team-training-3027-h2s-explosive-range]:
    source: msha-2008-mine-rescue-team-training-3027
    locator: "Module 2, p. 2-19, Hydrogen Sulfide (H2S) ([extracted.txt#L1451-L1453](../sources/verisimilitude/msha-2008-mine-rescue-team-training-3027/extracted.txt#L1451-L1453))"
    quote: "Hydrogen sulfide is flammable and explosive in concentrations from 4.3 to 45.5 percent in normal air. It is most explosive at 14.2 percent."
    status: unverified

[^msha-2008-mine-rescue-team-training-3027-h2s-50-100ppm]:
    source: msha-2008-mine-rescue-team-training-3027
    locator: "Module 2, pp. 2-19 to 2-20, Hydrogen Sulfide (H2S) ([extracted.txt#L1455-L1460](../sources/verisimilitude/msha-2008-mine-rescue-team-training-3027/extracted.txt#L1455-L1460))"
    quote: "In low concentrations of .005 to .010 percent (50 to 100 ppm), hydrogen sulfide causes ... inflammation of the eyes and respiratory tract."
    status: unverified

[^msha-2008-mine-rescue-team-training-3027-h2s-200-700ppm]:
    source: msha-2008-mine-rescue-team-training-3027
    locator: "Module 2, p. 2-20, Hydrogen Sulfide (H2S) ([extracted.txt#L1460-L1461](../sources/verisimilitude/msha-2008-mine-rescue-team-training-3027/extracted.txt#L1460-L1461))"
    quote: "Slightly higher concentrations of .02 to .07 percent (200 to 700 ppm) can lead to bronchitis or pneumonia."
    status: unverified

[^msha-2008-mine-rescue-team-training-3027-h2s-700-1000ppm]:
    source: msha-2008-mine-rescue-team-training-3027
    locator: "Module 2, p. 2-20, Hydrogen Sulfide (H2S) ([extracted.txt#L1461-L1463](../sources/verisimilitude/msha-2008-mine-rescue-team-training-3027/extracted.txt#L1461-L1463))"
    quote: "Higher concentrations of .07 to .10 percent (700 to 1000ppm) can cause rapid unconsciousness, cessation of respiration, and death."
    status: unverified

[^msha-2008-mine-rescue-team-training-3027-h2s-1000-2000ppm]:
    source: msha-2008-mine-rescue-team-training-3027
    locator: "Module 2, p. 2-20, Hydrogen Sulfide (H2S) ([extracted.txt#L1463-L1464](../sources/verisimilitude/msha-2008-mine-rescue-team-training-3027/extracted.txt#L1463-L1464))"
    quote: "And .10 to .20 percent 1000 to 2000ppm) or more can cause immediate death."
    status: unverified

[^msha-2008-mine-rescue-team-training-3027-h2s-odor-fatigue]:
    source: msha-2008-mine-rescue-team-training-3027
    locator: "Module 2, p. 2-20, Hydrogen Sulfide (H2S) ([extracted.txt#L1489-L1491](../sources/verisimilitude/msha-2008-mine-rescue-team-training-3027/extracted.txt#L1489-L1491))"
    quote: "You may recognize H2S by its distinctive “rotten egg” odor. However, continued exposure to the gas will dull your sense of smell, so this may not always be a reliable detection method."
    status: unverified

[^msha-2008-mine-rescue-team-training-3027-co-tlv]:
    source: msha-2008-mine-rescue-team-training-3027
    locator: "Module 2, p. 2-9, Health Hazards ([extracted.txt#L974-L975](../sources/verisimilitude/msha-2008-mine-rescue-team-training-3027/extracted.txt#L974-L975))"
    quote: "For example, the TLV for carbon monoxide (CO) is relatively low—50 PPM (or .005 percent)."
    status: unverified

[^msha-2008-mine-rescue-team-training-3027-co-sg]:
    source: msha-2008-mine-rescue-team-training-3027
    locator: "Module 2, p. 2-16, Carbon Monoxide (CO) ([extracted.txt#L1281](../sources/verisimilitude/msha-2008-mine-rescue-team-training-3027/extracted.txt#L1281))"
    quote: "Specific Gravity. 0.9672"
    status: unverified

[^msha-2008-mine-rescue-team-training-3027-co-explosive-range]:
    source: msha-2008-mine-rescue-team-training-3027
    locator: "Module 2, p. 2-16, Carbon Monoxide (CO) ([extracted.txt#L1283-L1284](../sources/verisimilitude/msha-2008-mine-rescue-team-training-3027/extracted.txt#L1283-L1284))"
    quote: "Carbon monoxide is explosive and flammable. Its explosive range in normal air is 12.5 to 74.2 percent."
    status: unverified

[^msha-2008-mine-rescue-team-training-3027-co-hemoglobin]:
    source: msha-2008-mine-rescue-team-training-3027
    locator: "Module 2, p. 2-16, Carbon Monoxide (CO) ([extracted.txt#L1292-L1294](../sources/verisimilitude/msha-2008-mine-rescue-team-training-3027/extracted.txt#L1292-L1294))"
    quote: "It doesn’t take much CO to interfere with your blood’s oxygen-carrying capacity because the gas combines with hemoglobin 200 to 300 times more readily than oxygen."
    status: unverified

[^msha-2008-mine-rescue-team-training-3027-co-500ppm-3hr]:
    source: msha-2008-mine-rescue-team-training-3027
    locator: "Module 2, p. 2-16, Carbon Monoxide (CO) ([extracted.txt#L1297-L1299](../sources/verisimilitude/msha-2008-mine-rescue-team-training-3027/extracted.txt#L1297-L1299))"
    quote: "Carbon monoxide poisoning is cumulative over time. As you continue to be exposed to it, the poisoning effects build up accordingly. As little as 500 PPM (0.05 percent) can kill you in three hours."
    status: unverified

[^msha-2008-mine-rescue-team-training-3027-co-1500-2000ppm]:
    source: msha-2008-mine-rescue-team-training-3027
    locator: "Module 2, p. 2-16, Carbon Monoxide (CO) ([extracted.txt#L1287-L1288](../sources/verisimilitude/msha-2008-mine-rescue-team-training-3027/extracted.txt#L1287-L1288))"
    quote: "Exposure to as little as .15 to .20 percent (1500 to 2000 ppm) CO is extremely dangerous."
    status: unverified

[^osha-hydrogen-sulfide-hazards-rel-ceiling]:
    source: osha-hydrogen-sulfide-hazards
    locator: "Hydrogen Sulfide > Hazards > Health Hazards > Worker Exposure Limits ([extracted.md#L12](../sources/verisimilitude/osha-hydrogen-sulfide-hazards/extracted.md#L12))"
    quote: "NIOSH REL (10-min. ceiling): 10 ppm"
    status: unverified

[^osha-hydrogen-sulfide-hazards-idlh]:
    source: osha-hydrogen-sulfide-hazards
    locator: "Hydrogen Sulfide > Hazards > Health Hazards > Worker Exposure Limits ([extracted.md#L15](../sources/verisimilitude/osha-hydrogen-sulfide-hazards/extracted.md#L15))"
    quote: "NIOSH IDLH: 100 ppm"
    status: unverified

[^osha-hydrogen-sulfide-hazards-background]:
    source: osha-hydrogen-sulfide-hazards
    locator: "Hydrogen Sulfide > Hazards > Health Hazards > Concentration(ppm) / Symptoms/Effects ([extracted.md#L23-L24](../sources/verisimilitude/osha-hydrogen-sulfide-hazards/extracted.md#L23-L24))"
    quote: "0.00011-0.00033 ... Typical background concentrations"
    status: unverified

[^osha-hydrogen-sulfide-hazards-odor-threshold]:
    source: osha-hydrogen-sulfide-hazards
    locator: "Hydrogen Sulfide > Hazards > Health Hazards > Concentration(ppm) / Symptoms/Effects ([extracted.md#L26-L27](../sources/verisimilitude/osha-hydrogen-sulfide-hazards/extracted.md#L26-L27))"
    quote: "0.01-1.5 ... Odor threshold (when rotten egg smell is first noticeable to some)."
    status: unverified

[^osha-hydrogen-sulfide-hazards-odor-offensive]:
    source: osha-hydrogen-sulfide-hazards
    locator: "Hydrogen Sulfide > Hazards > Health Hazards > Concentration(ppm) / Symptoms/Effects ([extracted.md#L27](../sources/verisimilitude/osha-hydrogen-sulfide-hazards/extracted.md#L27))"
    quote: "Odor becomes more offensive at 3-5 ppm."
    status: unverified

[^osha-hydrogen-sulfide-hazards-odor-sweet]:
    source: osha-hydrogen-sulfide-hazards
    locator: "Hydrogen Sulfide > Hazards > Health Hazards > Concentration(ppm) / Symptoms/Effects ([extracted.md#L27](../sources/verisimilitude/osha-hydrogen-sulfide-hazards/extracted.md#L27))"
    quote: "Above 30 ppm, odor described as sweet or sickeningly sweet."
    status: unverified

[^osha-hydrogen-sulfide-hazards-subacute-2-5]:
    source: osha-hydrogen-sulfide-hazards
    locator: "Hydrogen Sulfide > Hazards > Health Hazards > Concentration(ppm) / Symptoms/Effects ([extracted.md#L29-L30](../sources/verisimilitude/osha-hydrogen-sulfide-hazards/extracted.md#L29-L30))"
    quote: "2-5 ... Prolonged exposure may cause nausea, tearing of the eyes, headaches or loss of sleep. Airway problems (bronchial constriction) in some asthma patients."
    status: unverified

[^osha-hydrogen-sulfide-hazards-neuro-20]:
    source: osha-hydrogen-sulfide-hazards
    locator: "Hydrogen Sulfide > Hazards > Health Hazards > Concentration(ppm) / Symptoms/Effects ([extracted.md#L32-L33](../sources/verisimilitude/osha-hydrogen-sulfide-hazards/extracted.md#L32-L33))"
    quote: "20 ... Possible fatigue, loss of appetite, headache, irritability, poor memory, dizziness."
    status: unverified

[^osha-hydrogen-sulfide-hazards-gas-eye-50-100]:
    source: osha-hydrogen-sulfide-hazards
    locator: "Hydrogen Sulfide > Hazards > Health Hazards > Concentration(ppm) / Symptoms/Effects ([extracted.md#L35-L36](../sources/verisimilitude/osha-hydrogen-sulfide-hazards/extracted.md#L35-L36))"
    quote: '50-100 ... Slight conjunctivitis ("gas eye") and respiratory tract irritation after 1 hour. May cause digestive upset and loss of appetite.'
    status: unverified

[^osha-hydrogen-sulfide-hazards-olfactory-fatigue-100]:
    source: osha-hydrogen-sulfide-hazards
    locator: "Hydrogen Sulfide > Hazards > Health Hazards > Concentration(ppm) / Symptoms/Effects ([extracted.md#L15-L39](../sources/verisimilitude/osha-hydrogen-sulfide-hazards/extracted.md#L15-L39))"
    quote: "100 ... Coughing, eye irritation, loss of smell after 2-15 minutes (olfactory fatigue). Altered breathing, drowsiness after 15-30 minutes. Throat irritation after 1 hour. Gradual increase in severity of symptoms over several hours. Death may occur after 48 hours."
    status: unverified

[^osha-hydrogen-sulfide-hazards-olfactory-paralysis-100-150]:
    source: osha-hydrogen-sulfide-hazards
    locator: "Hydrogen Sulfide > Hazards > Health Hazards > Concentration(ppm) / Symptoms/Effects ([extracted.md#L41-L42](../sources/verisimilitude/osha-hydrogen-sulfide-hazards/extracted.md#L41-L42))"
    quote: "100-150 ... Loss of smell (olfactory fatigue or paralysis)."
    status: unverified

[^osha-hydrogen-sulfide-hazards-pulmonary-edema-200-300]:
    source: osha-hydrogen-sulfide-hazards
    locator: "Hydrogen Sulfide > Hazards > Health Hazards > Concentration(ppm) / Symptoms/Effects ([extracted.md#L44-L45](../sources/verisimilitude/osha-hydrogen-sulfide-hazards/extracted.md#L44-L45))"
    quote: "200-300 ... Marked conjunctivitis and respiratory tract irritation after 1 hour. Pulmonary edema may occur from prolonged exposure."
    status: unverified

[^osha-hydrogen-sulfide-hazards-toxicity-500-700]:
    source: osha-hydrogen-sulfide-hazards
    locator: "Hydrogen Sulfide > Hazards > Health Hazards > Concentration(ppm) / Symptoms/Effects ([extracted.md#L47-L48](../sources/verisimilitude/osha-hydrogen-sulfide-hazards/extracted.md#L47-L48))"
    quote: "500-700 ... Staggering, collapse in 5 minutes. Serious damage to the eyes in 30 minutes. Death after 30-60 minutes."
    status: unverified

[^osha-hydrogen-sulfide-hazards-knockdown-700-1000]:
    source: osha-hydrogen-sulfide-hazards
    locator: "Hydrogen Sulfide > Hazards > Health Hazards > Concentration(ppm) / Symptoms/Effects ([extracted.md#L50-L51](../sources/verisimilitude/osha-hydrogen-sulfide-hazards/extracted.md#L50-L51))"
    quote: '700-1000 ... Rapid unconsciousness, "knockdown" or immediate collapse within 1 to 2 breaths, breathing stops, death within minutes.'
    status: unverified

[^osha-hydrogen-sulfide-hazards-instant-death-1000-2000]:
    source: osha-hydrogen-sulfide-hazards
    locator: "Hydrogen Sulfide > Hazards > Health Hazards > Concentration(ppm) / Symptoms/Effects ([extracted.md#L53-L54](../sources/verisimilitude/osha-hydrogen-sulfide-hazards/extracted.md#L53-L54))"
    quote: "1000-2000 ... Nearly instant death"
    status: unverified
