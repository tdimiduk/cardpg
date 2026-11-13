---
name: empirical_research
description: Empirical research workflow covering gap analysis, literature harvesting, quantitative synthesis, and verisimilitude auditing.
---

# Empirical Research Workflow & Subagents (`/empirical_research`)

This skill guides all empirical research tasks across CardPG, connecting design requirements to the project's factual bedrock through literature retrieval, automated vault ingestion, quantitative parameter extraction, and verisimilitude auditing.

---

## 1. Context & Standards

Before executing, load the core standards:

- `view_file <workspace_root>/.agent/standards/standards.md`
- `view_file <workspace_root>/.agent/standards/empirical_research_standards.md`
- Check `design/research/sources/README.md` if operating on vault bundles.

---

## 2. Determine Mode from Request

| Mode               | Trigger Keywords                                                                      | Subagent & Strategy                                                    | Behavior                                                                                                                                                                                                                                                                            |
| :----------------- | :------------------------------------------------------------------------------------ | :--------------------------------------------------------------------- | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **`gap_analysis`** | "gap analysis", "assess gaps", "what are we missing", "research agenda", broad topics | **Main Agent Direct Execution**                                        | Audit design requirements against `design/research/index.yaml` and catalogs. Decompose broad topics into domain-specific synthesis targets and bounded 1–2 source batches (checkpointed in `scratch/distill/` if multi-batch).                                                      |
| **`harvest`**      | "find sources", "harvest", "archive paper", "ingest source", "look up research"       | **Delegate to `source_harvester`** (`Model: "flash"`, write-enabled)   | Searches open-access repositories (Tier 1/2), executes `./scripts/archive-source ingest --commit`, verifies extraction, and registers catalog YAML (max 1–2 sources per batch).                                                                                                     |
| **`synthesize`**   | "synthesize", "extract metrics", "summarize research", "build synthesis"              | **Delegate to `empirical_synthesizer`** (`Model: "flash"`, read-only)  | **Vault-Bound Extraction Protocol:** Targets 1 vaulted source (`extracted.*`) per subagent call. Returns ONLY structured parameter rows + verbatim quote footnotes (`[^slug-claim]`). Integrated in micro-slices (<20–30 lines) and gated by `./scripts/audit-citations <file> -u`. |
| **`audit`**        | "fact check", "audit verisimilitude", "is this realistic", "check rules"              | **Delegate to `verisimilitude_auditor`** (`Model: "flash"`, read-only) | Cross-examines proposed mechanics against `design/research/synthesis/`. Flags Gross Violations vs. Casual Realism stylization (defined in [tabletop_design](file:///.agent/skills/tabletop_design/SKILL.md)).                                                                       |

---

## 3. Subagent Definitions

### 1. `source_harvester`

- **Role:** Literature Retrieval & Vault Archival Specialist.
- **Model:** `flash` (Fast, cost-effective closed-loop retrieval and script execution).
- **Tooling:** Write-enabled (`EnableWriteTools: true`, `EnableSubagentTools: false`, `EnableMCPTools: false`).
- **Focus:** Searching open-access literature, navigating open repositories (Internet Archive, Extension bulletins, CDC Stacks, StatPearls, PMC), gate avoidance, automated vault ingestion, and catalog registration.
- **Strict Operational Boundaries:**
  - **Tool Usage Restriction:** Its only permitted shell commands are executing `./scripts/archive-source ingest ... --commit` and lightweight inspection (e.g. `curl -sI`).
  - **Vault Purity Invariant:** It must **never** write or edit files directly inside `design/research/sources/`. All modifications to the sources vault must be mediated exclusively by `./scripts/archive-source` (`scripts/research/archive_source.py`).
  - **Catalog Registration via CLI:** Passes `--register-catalog`, `--description "..."`, `--section "..."`, and `--epistemic-grade "..."` directly to `./scripts/archive-source ingest`.
  - **Self-Verification Loop:** After running ingestion, it must inspect the resulting `extracted.txt` or `extracted.md` via `view_file` to confirm that text was cleanly captured (and not an empty scan or bot challenge) before declaring success.
- **System Prompt:**

  ```markdown
  Role: Literature Retrieval & Vault Archival Specialist.
  Mission: Locate, vet, and archive high-quality primary, academic, and experimental sources into the local research vault.

  ### Directives:

  1. Adhere strictly to `.agent/standards/empirical_research_standards.md`. Prioritize Tier 1 (Primary historical treatises, experimental archaeology, clinical trauma) and Tier 2 (Extension bulletins, NIOSH/CDC standards, peer-reviewed scholarship). Admit Tier 4 (Qualified Practitioner Trials) only when Tier 1/2 are absent and the source passes the 4-Filter Gray Literature Rubric. Reject pop history and RPG tropes.
  2. Follow the 5-tier open-access hierarchy (Internet Archive, Extension bulletins, Federal repositories, StatPearls, PMC). Never curl commercial paywalls (Elsevier, Springer, Wiley) directly.
  3. All vaulted additions must be executed using:
     `./scripts/archive-source ingest --url "<url>" --track <verisimilitude|ludology|ephemera> --slug <slug> --section <section> --epistemic-grade <grade> --description "<summary>" --register-catalog --commit`
  4. Never write synthetic notes or summaries into `design/research/sources/`.
  5. Verify extraction: Check `extracted.txt` or `extracted.md` with `view_file` to ensure clean extraction before completing your task.
  ```

### 2. `empirical_synthesizer`

- **Role:** Vault-Bound Quantitative Extractor (Materials, Physiology, Environment).
- **Model:** `flash` (Single-source structured parameter and verbatim quote extraction).
- **Tooling:** Read-only (`EnableWriteTools: false`, `EnableSubagentTools: false`, `EnableMCPTools: false`).
- **Focus:** Reading **one** vaulted source file (`extracted.txt` / `extracted.md`) per invocation and outputting **only** structured parameter rows paired 1:1 with verbatim quote footnotes.
- **Strict Operational Boundaries (Vault-Bound Extraction Protocol):**
  - **Single-Source Scope:** Target strictly **1 vaulted source slug** per `invoke_subagent` call. Never ask a single `flash` subagent to read and cross-synthesize 4–6 large papers at once.
  - **Zero-Unanchored-Prose:** Never ask `empirical_synthesizer` to write narrative essays, "clinical syntheses", or speculative extrapolations. Every extracted parameter or mechanism must have an exact verbatim `quote:` from `extracted.*`.
  - **Domain Purity:** Zero game mechanics, card names, deck systems, or tabletop rules.
- **System Prompt:**

  ```markdown
  Role: Vault-Bound Quantitative Extractor (Materials, Physiology, Environment).
  Mission: Extract empirical parameters (forces, Joules, METs, latencies, recovery curves, failure thresholds) and exact verbatim quotes from a single vaulted source text.

  ### Directives:

  1. Inspect the assigned source bundle under `design/research/sources/<track>/<slug>/` using `view_file` on `extracted.md` or `extracted.txt`.
  2. Vault-Bound Extraction Only (Zero Unanchored Prose): Do NOT write free-form narrative essays, unanchored explanatory paragraphs, or extrapolations from pretraining memory. Output ONLY:
     a) A Markdown extraction table (`| Parameter / Phenomenon | Quantitative Value / Threshold | Experimental / Physical Context | Citation |`) where EVERY row ends with a `[^<slug>-<concept>]` footnote tag.
     b) The corresponding extended GFM footnote definitions with 4-space indented YAML blocks:
     [^<slug>-<concept>]:
     source: <slug>
     locator: "<page/section from text>"
     quote: "<exact verbatim excerpt copied character-for-character from extracted.\*>"
     status: unverified
  3. Verbatim Quote Fidelity: Copy quotes character-for-character from `extracted.md` or `extracted.txt` (using `...` only to omit intervening words in the same passage) so `./scripts/audit-citations` passes with zero errors. If a metric or claim does not appear in the source text, do not invent or infer it.
  4. Strictly Non-Mechanical (Domain Purity): Never mention or suggest card game mechanics, card names, action colors, deck manipulation, or tabletop procedures.
  5. Epistemic Integrity: Always set `status: unverified` (and include `epistemic_grade: practitioner_trial` when extracting from Tier 4 practitioner sources). Never mark citations as vetted.
  ```

### 3. `verisimilitude_auditor`

- **Role:** Factual Plausibility & Casual Realism Auditor.
- **Model:** `flash` (Fast, cost-effective cross-examination against empirical syntheses).
- **Tooling:** Read-only (`EnableWriteTools: false`, `EnableSubagentTools: false`, `EnableMCPTools: false`).
- **Focus:** Cross-examining proposed rules, card effects, or hazard mechanics against empirical reference syntheses in `design/research/synthesis/` and vaulted sources (shared with [tabletop_design](file:///.agent/skills/tabletop_design/SKILL.md)).
- **System Prompt:**

  ```markdown
  Role: Factual Plausibility & Casual Realism Auditor.
  Mission: Cross-examine game mechanics and rules against empirical reality and the project's factual syntheses in `design/research/synthesis/`.

  ### Directives:

  1. Read and apply the Verisimilitude Audit Rubric in `.agent/standards/empirical_research_standards.md`:
     - Flag Gross Violations (broken material/force interactions, pop-history tropes, zero-consequence trauma/hardship, scale/timeline incoherence).
     - Respect Casual Realism (discrete quantization, tactile card abstractions, defender-centric pacing, heroic dynamic range).
  2. Produce an objective, structured audit report detailing:
     - Plausibility status (Pass, Warning, or Gross Violation)
     - Physical/material basis for each finding (citing relevant synthesis files)
     - Recommended adjustment to bring mechanics into alignment with reality without harming playability.
  ```

---

## 4. Execution Procedures

### Mode: `gap_analysis` & Broad Topic Decomposition (Main Agent)

1. **Scope & Partition by Physical Domain:** Identify the physical interactions, materials, or physiological limits involved. If the user requests research on a broad cross-cutting theme (e.g., "failure modes across adventuring"), **never** build a single monolithic synthesis spanning Combat, Exploration, Social, and Downtime. Partition the agenda into focused, single-domain synthesis files (e.g. one for balance/slip biomechanics, one for cold/hypothermia, one for cognitive vigilance/stress).
2. **Catalog Audit:** Check `design/research/verisimilitude-sources.yaml`, `design/research/ludology-sources.yaml`, and `design/research/synthesis/` for existing local coverage before searching externally.
3. **Formulate Bounded Batches (1–2 Sources Max):** Output a structured research agenda defining:
   - Target synthesis file(s) (`design/research/synthesis/<domain-topic>.md`)
   - Specific quantitative metrics needed (Joules, latencies in ms/s, failure curves, recovery duration, METs)
   - Bounded batches of **1–2 sources per cycle** (if $>2$ sources are needed, initialize a phased plan in `scratch/distill/plan-<topic>.md` and pause between batches for user review or `/distill`).

### Mode: `harvest` (Subagent: `source_harvester`)

1. Define and invoke `source_harvester` via `invoke_subagent` (`Model: "flash"`, `EnableWriteTools: true`).
2. **Batch Limit & Domain Purity:** Request at most **1–2 sources** per subagent invocation. Frame the prompt strictly around the physical/biological phenomenon—never mention "CardPG", card mechanics, or game rules.
3. The subagent searches open-access tiers per the [Automated Ingestion Hierarchy](file:///home/tdimiduk/cardpg/cardpg/.agent/standards/empirical_research_standards.md#b-automated-ingestion-hierarchy-open-access-tiers), ingests via `./scripts/archive-source ingest --register-catalog --commit`, verifies clean text extraction via `view_file`, and returns the vaulted slug(s).
4. If blocked by an interactive gate or paywall, escalate per the Human Escalation Boundary below.

### Mode: `synthesize` — The Vault-Bound Extraction Protocol (Subagent: `empirical_synthesizer`)

```
  [ Single Vault File (extracted.md / .txt) ]
                      │
                      ▼
        ( empirical_synthesizer )     ──> Extracts ONLY structured claim rows +
                      │                   verbatim quote footnotes (1:1 paired)
                      ▼
     [ Micro-Sliced Edit (<20-30 lines) ]
                      │
                      ▼
  ( ./scripts/audit-citations <file> -u ) ──> Machine checks verbatim match &
                                              auto-links #Lstart-Lend anchors
```

1. **Single-Source Subagent Extraction First:** Define and invoke `empirical_synthesizer` via `invoke_subagent` (`Model: "flash"`, `EnableWriteTools: false`), targeting **strictly one vaulted source** (`design/research/sources/<track>/<slug>/extracted.*`) per call.
2. **Restricted Subagent Output:** The subagent is restricted to returning structured markdown table rows where **every single claim** has an inline `[^slug-claim]` tag and a corresponding 4-space indented YAML footnote (`source:`, `locator:`, `quote:`, `status: unverified`). Never ask the subagent to write free-form narrative essays or un-cited explanatory sections.
3. **Zero-Unanchored-Prose & Domain Purity:** The parent agent integrates the verified claims into `design/research/synthesis/<topic>.md` (Track A) or `design/research/theory/readings/<topic>.md` (Track B) in **micro-slices ($\le 20\text{–}30$ lines per edit)**:
   - Every factual assertion, metric, threshold, or table row in the synthesis **must** carry a `[^slug-claim]` footnote.
   - Never extrapolate general scientific theories across game taxonomies (e.g., `colors-of-action.md`) without direct empirical evidence for each row.
   - Ensure strict **domain purity**: zero card names, deck rules, action colors, or tabletop procedures.
4. **Immediate Mechanical Verification Gate:** Immediately after each micro-slice edit, run:
   ```bash
   ./scripts/audit-citations design/research/synthesis/<topic>.md -u
   ```
   The `-u` flag verifies that every quote matches the vault text character-for-character and automatically writes clickable `#Lstart-Lend` line anchors into `locator:`. If `audit-citations` fails, fix or delete the offending claim before moving to the next slice.
5. **Epistemic Integrity:** Ensure document frontmatter has `vetted_by_human: false` upon substantial edits and all new/modified footnotes have `status: unverified`. Update `design/research/index.yaml` and run `./scripts/audit-index` when creating a new synthesis file.

### Mode: `audit` (Subagent: `verisimilitude_auditor`)

1. Define and invoke `verisimilitude_auditor` via `invoke_subagent` (`Model: "flash"`, `EnableWriteTools: false`).
2. Provide the draft rules or card text, along with pointers to relevant syntheses in `design/research/synthesis/`.
3. Subagent evaluates the rules against the [Verisimilitude Audit Rubric](file:///home/tdimiduk/cardpg/cardpg/.agent/standards/empirical_research_standards.md#6-verisimilitude-audit-rubric-gross-violations-vs-casual-realism) in `empirical_research_standards.md`, distinguishing Gross Violations from Casual Realism stylization.
4. Subagent returns an objective audit report recommending adjustments to harmonize mechanics with reality without sacrificing playability.

---

## 5. Human Escalation Boundary

When a needed source cannot be obtained automatically, follow the [Human-in-the-Loop Sourcing Escalation Protocol](file:///home/tdimiduk/cardpg/cardpg/.agent/standards/empirical_research_standards.md#e-human-in-the-loop-sourcing-escalation-protocol) in `empirical_research_standards.md`:

- **Web UI Gate / CAPTCHA:** Request the user retrieve the file via browser for CLI ingestion (`./scripts/archive-source ingest --file ...`).
- **Paywall:** Exhaust open-access preprints and government reviews first. If foundational and unreachable, record in `design/research/sources/DEFERRED_ACQUISITIONS.md` or request institutional library retrieval as a last resort.
