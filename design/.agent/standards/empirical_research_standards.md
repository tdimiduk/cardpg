# Empirical Research Standards

This document defines the quantitative research standards for establishing the "Factual Bedrock" of CardPG. All research reports, prompt definitions, source vault bundles, and verisimilitude database entries must adhere to these guidelines to ensure that gameplay mechanics are grounded in objective reality.

---

## 1. Core Objective & Scope

The central directive of CardPG research is **Tangible Materiality**. Research must focus on the observable cause-and-effect relationship of physical stress, biomechanics, material properties, and environmental forces on the human body, objects, and ecosystems.

### Comprehensive Domain Scope

Research is not limited to combat trauma. It establishes the factual grounding across all game subsystems:

- **Biomechanical & Trauma:** Impact forces, hemorrhage and hypoxia timelines, metabolic costs (METs), fatigue onset, wound pathology, cold-water immersion kinetics.
- **Material Science & Craft Engineering:** Metallurgy, tensile limits, friction, wear patterns, traditional craft manuals (wheelwrighting, ropemaking, leather/harness making, masonry, mining).
- **Environmental & Industrial Physics/Chemistry:** Subterranean atmospheres (blackdamp, firedamp), acoustics and transmission, corrosion, electrical hazards, thermal exposure, toxicity.
- **Agriculture, Pathology & Veterinary Science:** Food preservation/water activity, grain/feed spoilage, pack animal pathology, biological vectors.
- **Cognitive & Neurological Stress:** Sensory disorientation (vestibular illusions), sustained vigilance degradation, acute panic physiology, acoustic trauma/tinnitus, social stress/trust dynamics.
- **Ludological Grounding (Track B):** Structural game design theory, resource logistics, post-mortems, and player dynamics.

### Strict Domain Separation: Factual Bedrock vs. Synthesis vs. Rules Engineering

Research documents belong strictly to Track A (Verisimilitude / Factual Bedrock & Cross-Cutting Syntheses) or Track B (Ludological Foundations). They separate empirical reality from game-design mapping and CardPG-specific rules:

- **Empirical Extractions (`design/research/extractions/<topic>.md`):** Establish what is empirically true in physical, biological, historical, and material reality—forces, energetic costs (METs), biological timelines, tissue recovery curves, material failure thresholds, cognitive degradation benchmarks, and functional constraints on human performance.
  - **Strict Domain Purity (Zero Game Concepts):** Extractions must **never** mention, design, suggest, or prescribe tabletop concepts, Casual Realism design goals, card mechanics, card names, deck manipulation, dice rules, token systems, or procedural phases (e.g., naming game phases like "The Breather", creating card types like "Brain Fog cards", or proposing hand discard costs).
- **Research Syntheses (`design/research/synthesis/<topic>.md`):** Answer _"How does empirical reality map to Casual Realism design goals and tabletop game concepts?"_ Cross-cutting analyses that bridge `extractions/` and Track B (`theory/readings/`) to genre-level design problems without anchoring on CardPG's current rules.
  - **Portability Test:** A synthesis document should be something a designer could pick up with minimal friction if writing a _different_ game in the same genre with completely different rules—mapping from reality to Casual Realism goals without getting anchored or bogged down in CardPG's current card economy, schemas, or procedural phases.
- **Prompt-Level Isolation:** Domain purity starts at prompt framing. When invoking research subagents (`source_harvester`, `empirical_synthesizer`) or running search queries, never mention "CardPG", card game design, or tabletop mechanics—frame requests purely around physical, material, or biological phenomena (e.g., "Investigate the kinematics and biomechanics of movement interception..."). Introducing game concepts primes LLM attention toward gamified tropes and corrupts the factual baseline.
- **Where CardPG rules translation happens:** Translating empirical findings and genre syntheses into concrete CardPG card mechanics, schemas, Mini-DSL, and procedures belongs exclusively to Rules Engineering (`design/rules/` and `design/iteration/`), mediated by the Systems Design workflow and evaluated via the Rules Verification Triangle.

---

## 2. Evidentiary Quality Hierarchy

All literature and data must be vetted against this strict hierarchy to prevent gamified tropes and pop-history from corrupting the design baseline:

### Tier 1: Grounded Empirical & Direct Observation (Highest Authority)

- **Primary Craft Manuals & Historical Treatises:** Authentic period technical texts detailing direct workshop or field techniques (e.g., Sturt's _Wheelwright's Shop_, Chapman's _Ropemaking_, Pollock & Maitland's legal history, historical fechtbücher for martial technique and tempo).
- **Experimental Archaeology, Ballistics & Metallurgy:** Rigorous empirical testing on historical replicas and materials under controlled scientific conditions (e.g., Alan Williams' _The Knight and the Blast Furnace_, modern armoring impact trials).
- **Clinical Medicine, Emergency Pathology & Physiology:** Peer-reviewed medical literature, clinical reference modules, and experimental human trials (e.g., StatPearls, Haldane's mine toxicology, modern sports physiology, hypothermia immersion protocols).

### Tier 2: Technical Secondary & Government Literature (High Authority)

- **University Agricultural & Veterinary Extension Bulletins:** Land-grant university research (Purdue, UMN, NDSU, TAMU, Penn State, Iowa State) providing verified data on toxicology, grain rot, animal illness, and soil/weather degradation.
- **Government Standards & Occupational Health Monographs:** NIOSH monographs, CDC Stacks, OSHA standards, FDA technical inspection guides, FAA flight physiology bulletins.
- **Peer-Reviewed Historical & Ludological Scholarship:** Academic papers in history, archaeology, or formal game design analysis (e.g., _Journal of Medieval History_, MDA framework papers).

### Tier 3: Contextual Secondary Literature (Use with Caution)

- **General Non-Fiction & Modern Overviews:** High-level history books or engineering overviews. Any concrete mechanical claim taken from Tier 3 must be traced back to its Tier 1 or Tier 2 citations.

### Tier 4: Qualified Practitioner Observations & Gray Literature (Conditional Authority)

When formal academic literature (Tier 1/2) is sparse or absent (e.g., historical martial arts grip speeds, traditional woodworking/blacksmithing tolerances, warbow loose rates), documented practitioner trials may be admitted into the vault (`design/research/sources/ephemera/` or `verisimilitude/`) with `epistemic_grade: practitioner_trial` or `experimental_archaeology`.

To qualify, the source must pass the **4-Filter Gray Literature Rubric**:

1. **Primary Observation vs. Hearsay:** Must document an actual physical trial or measurement (e.g., high-speed camera footage, calibrated load cells, chronographs, timed shooting sets). Unsourced opinions, forum assertions, or narrative essays summarizing folklore are rejected.
2. **Apparatus Authenticity:** Equipment and technique must adhere to historical and material reality (e.g., a 100+ lb warbow drawn to proper draw length, an authentic 3–4 lb longsword, accurately articulated plate harness). Modern recreational sporting toys, fantasy stage props, or games with artificial non-combat rules fail this test.
3. **Commercial / SEO Neutrality:** Must be motivated by historical inquiry, craft practice, or martial training—not commercial advertising (e.g., axe-throwing birthday venues, clickbait affiliate lists, SEO marketing blogs).
4. **Methodological Transparency:** The practitioner must state or show conditions, repetitions, and limitations (e.g., _"We timed 10 reps across 3 trained fencers at 60 fps; average was 0.4 s"_ vs. _"It feels like under a second"_).

**Synthesis and Citation Requirements for Tier 4:**

- **Table Labeling:** Reference rows derived from Tier 4 must be tagged as `[Practitioner Observation]` or given a qualified confidence score.
- **Prose Humility:** State the empirical boundary and sample size (e.g., _"Based on high-speed video analysis of 3 HEMA practitioners performing grip changes (0.3–0.5 s); formal kinematic laboratory studies are currently absent."_).
- **Footnote YAML:** Include `epistemic_grade: practitioner_trial` alongside `status: unverified`.
- **Open Research Gap:** Flag the parameter as a candidate for future academic replication.

### Disqualified Literature (Strictly Rejected)

- **Tabletop RPG Tropes & Gamified Conventions:** "Studded leather armor," 10 lb swords, instantaneous recovery, hit point bloat, or treating rapiers as flimsy fencing foils.
- **Pop-History Internet Summaries, SEO Marketing & Unsourced Wikis:** Unverified blog posts, commercial marketing articles (e.g., escape rooms, commercial throwing bars), YouTube video essays with no primary physical tests, Reddit/Quora forum hearsay, and Wikipedia articles that synthesize unvetted folklore.
- **Abstract Narrative Trivia:** Purely chronological timelines, dynastic genealogies, symbolic heraldry, or mythological folklore that do not explain what happens to a physical body, object, or system under stress.
- **Zero-Evidence Fallback:** If a claim only exists in disqualified sources and lacks Tier 1–4 backing, **never invent fake numerical precision**. Convert the claim into a qualitative operational constraint or explicitly log it as an open research gap.

---

## 3. Literature Sourcing, Vault Archival & Ingestion Protocol

When seeking empirical grounding, agents follow a local-first retrieval hierarchy and archive discovered sources into the project vault:

### A. Local-First Invariant

Before querying external search engines or downloading remote files, agents must always inspect existing local assets:

1. Check `design/research/verisimilitude-sources.yaml` and `design/research/ludology-sources.yaml`.
2. Inspect derived text files in `design/research/sources/<track>/<slug>/extracted.*` using `read_file`.
3. If an archived source covers the question, cite it directly.

### B. Automated Ingestion Hierarchy (Open-Access Tiers)

When acquiring new literature, prioritize automated access through open repositories. When literature is available in dual format, prefer HTML (via `trafilatura`) because its layout extracts more cleanly; use PDF only if it is the sole available full-text format:

1. **Internet Archive (`archive.org`):** Direct PDF downloads for public-domain historical manuals, early craft treatises, and legal history.
2. **University Agricultural & Veterinary Extension Bulletins:** Open-access PDFs via `curl` or HTML via `trafilatura -u`.
3. **Federal Repositories (CDC Stacks, FDA, USDA, NIOSH, FAA):** Direct PDF downloads of government monographs and technical inspection guides.
4. **NCBI Bookshelf (StatPearls & NLM Books):** Full-text clinical modules extracted via `trafilatura -u "https://www.ncbi.nlm.nih.gov/books/NBK<ID>/"`.
5. **PubMed Central (PMC):** Open-access peer-reviewed studies extracted via `trafilatura -u "https://pmc.ncbi.nlm.nih.gov/articles/PMC<ID>/"`. _(Never curl binary PDFs from PMC directly via CLI due to HTML splash challenges)._

### C. Gate Avoidance & Anti-Patterns

- **Never curl commercial academic publishers directly:** Elsevier (ScienceDirect), SpringerLink, Wiley, MDPI, and Taylor & Francis actively block automated CLI user-agents (`curl`, `urllib`, `requests`) with HTTP 403 or Cloudflare/Akamai bot challenges.
- **Do not burn tokens looping on blocked requests:** If a direct fetch fails with a 403 or CAPTCHA, switch immediately to an open-access equivalent or invoke the human escalation protocol.

### D. Vault Purity Standard

- The `design/research/sources/` directory is an independent git repository strictly reserved for **direct, authentic scrapes and deterministic extractions** (`metadata.yaml`, `source.<ext>`, `extracted.<ext>`).
- **Zero AI Commentary in Sources:** Never place AI-authored notes, summaries, or interpretations inside `sources/`.
- All additions to the vault must be performed via `./scripts/archive-source ingest` (implemented in `scripts/research/archive_source.py`; see `design/research/sources/README.md` for full CLI options and automated catalog registration).

### E. Human-in-the-Loop Sourcing Escalation Protocol

1. **Web UI Access (Gate / CAPTCHA Bypass):**
   - If a specific, high-value document is public or open-access but guarded by an interactive web gate (Cloudflare, CAPTCHA, or complex download form), **the agent asks the human to download the file via desktop browser**.
   - The human retrieves the file and ingests it via `./scripts/archive-source ingest --file <path> --slug <slug> --commit`.
2. **Institutional Library Access (Paywall Retrieval — Last Resort):**
   - The human has institutional library access that can penetrate academic paywalls.
   - _Constraint:_ This is strictly a **last resort**. Agents must first exhaust open-access preprints, PMC reviews, government reports, and extension literature. If deferred, log the item in `design/research/sources/DEFERRED_ACQUISITIONS.md`.

---

## 4. Standard Research Artifact Formats

1. **Source Vault Bundle (`design/research/sources/<track>/<slug>/`):** Authentic capture and deterministic text extraction (`metadata.yaml`, `source.<ext>`, `extracted.<ext>`).
2. **Source Database Entry (`verisimilitude-sources.yaml` / `ludology-sources.yaml`):** Structured catalog entry with bibliographic metadata, `local_archive` pointer, `epistemic_grade`, and vetting summary.
3. **Empirical Extraction (`design/research/extractions/<topic>.md`):** Flat directory (no domain subdirectories or `_overview.md` files) updated in place with a paired `<topic>.citations.yaml` sidecar. Captures narrow, single-phenomenon collections of empirical metrics, physical thresholds, biological failure modes, clinical timelines, and functional capabilities backed 1:1 by verbatim quotes from `sources/`. Strictly domain-pure—must contain **zero** game concepts, card mechanics, deck rules, or tabletop procedures.
4. **Living Research Synthesis (`design/research/synthesis/<topic>.md`):** Flat directory (no domain subdirectories) updated in place with a paired `<topic>.citations.yaml` sidecar. Cross-cutting, game-concept-organized analytical syntheses that anchor empirical claims from `extractions/*.md` and Track B `theory/readings/*.md` via `[^id]` footnotes backed by `<topic>.citations.yaml` and map empirical reality to Casual Realism design goals. Original design-mapping commentary remains exempt from Zero-Unanchored-Prose so syntheses have room for cross-cutting analysis. Must pass the **Portability Test**: useful to a designer writing a _different_ game in the same genre with completely different rules, without getting anchored or bogged down in CardPG's current rules or card schemas.
5. **Consequence Databases (`design/research/consequences/*.md`):** Rules-independent trauma, failure, and hardship consequence tables (`consequence-database.md` hub and `consequences-*.md` domain registries) calibrated against empirical extractions (`extractions/*.md`).
6. **Legacy Research Report Archive (`design/research/reports/<slug>/`):** Immutable historical archive of external Gemini Deep Research runs (`prompt.md`, `meta.yaml`, `report.md`). Agents must never author new report folders in this directory; all new research produces empirical extractions in `extractions/` and/or living syntheses in `synthesis/` (Track A) or literature notes in `theory/readings/` (Track B).
7. **Literature Note (`design/research/theory/readings/*.md`):** Analytical notes deconstructing external game design essays and adapting their insights to CardPG.

---

## 5. Research Gap Assessment Protocol

Before designing a new rule, subsystem, or module, agents assess whether the system has adequate factual bedrock:

1. **Inventory Operational Assumptions:** What physical interactions, materials, environmental stresses, or physiological limits does this mechanic touch?
2. **Cross-Reference Existing Vault:** Scan `design/research/extractions/`, `design/research/synthesis/`, and `verisimilitude-sources.yaml`. Does an existing extraction, synthesis, or vaulted source supply empirical numbers?
3. **Isolate Factual Gaps:** Formulate precise, quantitative research questions:
   - What are the physical thresholds? (e.g., at what temperature does hypothermia impair dexterity?)
   - What are the timescales? (e.g., how long does it take for a draft horse to recover from muscle strain?)
   - What are the energetic/material costs? (e.g., how many METs does ascending a 45-degree talus slope consume?)
4. **Trigger Sourcing:** If gaps exist, harvest the missing source per `design/.agent/skills/empirical_research/SKILL.md` or consult the user before finalizing mechanical values.

---

## 6. Verisimilitude Audit Rubric: Gross Violations vs. Casual Realism

When auditing game mechanics, cards, or rules modules, agents must distinguish between unacceptable factual falsehoods and intentional, playability-focused abstractions:

### Gross Violations (Must Be Flagged & Corrected)

1. **Broken Material & Force Interactions:** Mechanics that contradict the physical behavior of materials, impulse, and injury mechanics, or produce perversely inverted incentives (e.g., an unaugmented sword edge delivering blunt crushing trauma through rigid plate, daggers piercing solid breastplates, or encumbrance rules where heavier loads paradoxically increase speed or stability).
2. **Gamified / Pop-History Tropes:** Mechanics perpetuating Hollywood or RPG myths in place of historical technology and metallurgy (e.g., studded leather armor, 10 lb greatswords, swords cleanly slicing iron maille, or treating torches as lasting 1 hour in stagnant, oxygen-depleted blackdamp).
3. **Zero-Consequence Trauma & Hardship:** High-energy kinetic trauma or extreme metabolic strain being absorbed with zero functional degradation or physical debt (e.g., shrugging off a 30-foot fall onto stone in one round because hit points remain, sustained heavy labor while severely dehydrated, or forced marching 14 hours in freezing sleet with no hypothermia or stamina penalty).
4. **Scale, Timeline & State Incoherence:** Long-term physical processes occurring instantaneously, or dynamic physical struggles collapsed into instant binary states (e.g., heavy armor causing instantaneous drowning upon entering water with zero window for breath-holding, treading, or shedding kit; healing a fractured femur in 8 hours of sleep; or forging an axe in 20 minutes without fuel or thermal cycling).
5. **Pop-Tactical Heart-Rate Fallacy (The Siddle Trap):** Treating heart rate cutoffs (e.g., 115/145/175 bpm) as deterministic switches for motor/cognitive failure. High heart rate from intense physical exertion (160–190+ bpm) does not equal cognitive collapse from acute fear or panic.
6. **Sensorimotor vs. Transduction Kinetic Conflation:** Conflating microscopic receptor or ion-channel gating (<5 ms) with human response latency. Maintain physiological scale boundaries: receptor gating (<5 ms), spinal reflexes (15–30 ms), and voluntary sensorimotor reactions (100–150+ ms simple, 250–400+ ms choice).

### Casual Realism / Conscious Stylization (Accepted & Encouraged)

1. **Discrete Quantization:** Abstracting continuous real-world spectrums into discrete tabletop buckets (e.g., grouping weapon reach into Close / Melee / Reach bands; grouping temperatures into Temperate / Cold / Extreme Cold).
2. **Tactile Tabletop Compression:** Modeling complex biochemical or metabolic systems with intuitive physical card mechanics (e.g., paying physical exertion via card discards or taking Fatigue cards into the deck rather than tracking individual kilocalories).
3. **Defender-Centric Pacing:** Abstracting multi-second duel exchanges into crisp simultaneous card plays to preserve tabletop tension and agency.
4. **Heroic Dynamic Range:** Allowing protagonists to endure and overcome severe physical hardship at the upper limits of real human athletic and mental endurance, without reducing the game to a monotone grimdark death spiral.

---

## 7. Structured Claim Citations & Machine-Audited Verbatim Quotes

To guarantee verisimilitude and keep `.md` files compact, readable, and auditable, empirical extractions in `design/research/extractions/<topic>.md` and cross-cutting design syntheses in `design/research/synthesis/<topic>.md` anchor empirical claims and quantitative parameters in `.md` prose/tables using `[^slug-claim]` markers backed by a **paired `<topic>.citations.yaml` sidecar** (inline 4-space indented GFM footnote blocks remain supported for `theory/readings/` and legacy documents). In `synthesis/`, only empirical facts/thresholds pulled from `extractions/*.md` or `theory/readings/*.md` require `[^id]` citations; original Casual Realism and tabletop design analysis remains un-footnoted.

### A. Sidecar & Footnote Syntax

Citations are placed inline in `<topic>.md` via standard GFM footnote markers (e.g., `[^poppel-2009-temporal-integration]`) and defined in `<topic>.citations.yaml` as top-level YAML mappings:

```yaml
poppel-2009-temporal-integration:
  source: poppel-2009-presemantically-defined-temporal-windows
  locator: "p. 1887"
  quote: "The other mechanism refers to pre-semantic integration in the temporal range of approximately 2–3 s. ... universal process of temporal integration underlying the mental machinery."
  status: unverified
```

For documents citing another repository document (such as a design spec or consequence table using a citation sidecar to quote an extraction), `source:` may reference a repo-relative `.md`, `.txt`, or `.yaml` path instead of a vault slug:

```yaml
combat-parry-cadence:
  source: design/research/extractions/combat-timelines-and-tempos.md
  locator: "Section 2"
  quote: "Exact verbatim excerpt copied from the cited repository document."
  status: unverified
```

_(Where inline GFM footnotes are used instead of a sidecar, define `[^id]:` at the bottom of the `.md` file with 4-space indented YAML fields.)_

### B. Required Fields

- **`source`:** Exact kebab-case directory slug under `design/research/sources/<track>/<slug>`, **or** an internal repository file path (containing `/` or ending in `.md`, `.txt`, or `.yaml`, resolved against `<repoRoot>`, `<repoRoot>/design`, or the citing file's directory; paths escaping the repository root are rejected).
- **`locator`:** Physical publication page number (e.g., `"p. 1887"`, `"pp. 1082–1083"`), section heading, or paragraph. Automated `-u` runs append clickable `#Lstart-Lend` anchors.
- **`quote`:** Exact verbatim excerpt from the source's vaulted text (`extracted.md`, `extracted.txt`, or cited repo file). Ellipses (`...`, `…`, or `[...]`) may be used to omit intervening text across sentences or paragraphs. In `.citations.yaml`, use standard YAML escaping (never markdown `\*` escapes inside double-quoted YAML strings).
- **`status`:** Epistemic verification state (`unverified` or `[vetted: <user> YYYY-MM-DD]`).

### C. Epistemic Integrity Invariant

1. **Agents Only Draft `unverified`:** AI agents must **never** draft citations marked as human-vetted (`status: confirmed`, `status: [vetted: ...]`). All agent-generated citations must strictly specify `status: unverified`.
2. **Human Vetting Gate:** Only human reviewers may verify citations against source files and promote `status` to `[vetted: <user> YYYY-MM-DD]`.
3. **Reset Invariant:** If an AI agent modifies a claim, alters referenced numbers, or updates a citation entry, it must reset `status: unverified`.
4. **No Inline Badges:** Verification status lives exclusively within the citation entry (`.citations.yaml` or footnote definition block) to minimize maintenance overhead in prose.

### D. Automated Machine Verification

All quotes are mechanically verified against primary vault text (or cited repo files) via the citation auditor:

```bash
./scripts/audit-citations
# Or target a single file and auto-populate #Lstart-Lend line anchors:
./scripts/audit-citations design/research/extractions/<topic>.md -u
```

`audit-citations` recursively scans `design/research/extractions/`, `design/research/synthesis/`, and `design/research/consequences/` (plus `design/research/theory/readings/` under `--all`), normalizes typographic differences (curly quotes, dashes, whitespace, line wraps), verifies that every segment in a quote appears in proper sequence within the source text, writes `#Lstart-Lend` anchors into `<topic>.citations.yaml` (or inline blocks) under `-u`, and enforces strict 1:1 referential integrity (every `[^id]` in `.md` must resolve to `.citations.yaml` or an inline definition, and every key in `.citations.yaml` must be referenced in `.md`). `./scripts/audit-index` also checks that no orphan `.citations.yaml` sidecar lacks a `.md` partner.

### E. The Vault-Bound Extraction Protocol (Zero-Unanchored-Prose)

Because `audit-citations` only checks claims that have a `[^slug-claim]` footnote, un-footnoted prose or table rows can silently bypass verification. To prevent LLM hallucination and interpolation during empirical extraction, the **Vault-Bound Extraction Protocol** strictly governs `design/research/extractions/<topic>.md`:

1. **Zero Unanchored Claims:** Every quantitative parameter, latency, threshold, biomechanical cascade, or empirical claim in an extraction document (`design/research/extractions/<topic>.md`)—and **every row** in a reference table—must carry at least one structured `[^slug-claim]` footnote. Never write free-form explanatory prose from model pretraining memory. If a number or claim cannot be backed by an exact verbatim quote in the local vault, **do not write it**.
2. **Strict Single-Phenomenon Scope & Zero Game Concepts:** Extractions document only what is empirically measured in the vaulted sources—never include tabletop terminology, Casual Realism framing, or game-concept mappings, and never extrapolate a general scientific model across a matrix of game actions (such as `colors-of-action.md` or fantasy/arcane categories). Cross-cutting, genre-portable mappings belong in `design/research/synthesis/<topic>.md`.
3. **Single-Source Subagent Extraction First:** Dispatch `empirical_synthesizer` targeting **strictly one vaulted source bundle** (`extracted.md` or `extracted.txt`) per invocation to keep raw source text out of the main context and return only structured table rows paired 1:1 with verbatim `quote:` and `locator:` footnotes.
4. **Micro-Slicing & Immediate Verification Gate:** Integrate verified claims into `design/research/extractions/<topic>.md` in small micro-slices ($\le 20\text{–}30$ lines at a time) rather than full-document rewrites. Run `./scripts/audit-citations design/research/extractions/<topic>.md -u` immediately after each edit. If any quote fails verification, fix or reject the claim before proceeding.
5. **Topic Granularity (One Physical Phenomenon per Extraction):** Keep extraction documents in the flat `design/research/extractions/` directory tightly scoped to a specific physical or physiological phenomenon (e.g., postural perturbation and balance recovery, cold-water immersion, load carriage) rather than monolithic multi-pillar compendia. Cross-cutting syntheses combining multiple extractions belong in `design/research/synthesis/<topic>.md`.

### F. Contextual & Epistemic Fidelity (Beyond Mechanical Matching)

`./scripts/audit-citations` verifies only character-for-character string presence—not whether a claim is epistemically faithful to its source. Both extractions (`extractions/`) and syntheses (`synthesis/`) must guard against three failure modes that pass verbatim matching:

1. **Quote-Mining & Context Stripping:** A verbatim quote must not be used to support a broader or opposite claim than the surrounding passage warrants.
   - Preserve governing conditions, experimental bounds, negations, and attribution (e.g., distinguish what the paper _measured_ from prior work it _cited_ or critiqued in its introduction).
   - Never use ellipses (`...`) to elide qualifiers, exceptions, sample limitations, or negations that alter the meaning of the excerpt.
2. **Primary-Paper Regime Over-Extrapolation:** Even when a primary source itself borrows a threshold or model from a different physical regime (e.g., applying a blunt-lethality standard to low-momentum arrows on rigid steel, or porting rifle-velocity coupling behavior to melee speeds), do not present the borrowed figure as direct empirical measurement. Explicitly flag the regime boundary in the `Experimental / Physical Context` column or prose.
3. **Epistemic-Register Conflation:** Do not present qualitatively different evidentiary registers—such as historical treatise aphorisms/heuristics, Tier 4 practitioner trials, theoretical models, and instrumented laboratory measurements—as commensurable numbers in the same table or bullet without explicitly labeling each register.

**Fresh-Context Verification (`citation_auditor`):** Because checking surrounding source context across multiple vaulted files pollutes the writing thread and risks confirmation bias, dispatch the read-only `citation_auditor` subagent (`design/.agents/agents/citation_auditor.md`) after `./scripts/audit-citations <file> -u` populates `#Lstart-Lend` anchors. It inspects the surrounding passage in each cited source (`extracted.*` or extraction file) and flags context stripping, regime over-extrapolation, or register conflation before claims are treated as settled.
