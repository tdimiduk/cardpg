---
name: empirical_research
description: Empirical research workflow covering gap analysis, literature harvesting, quantitative synthesis, and verisimilitude auditing.
---

# Empirical Research Workflow (`/empirical_research`)

This skill guides all empirical research tasks across CardPG, connecting design requirements to the project's factual bedrock through literature retrieval, automated vault ingestion, quantitative parameter extraction, and verisimilitude auditing.

---

## 1. Context & Standards

Before executing, load the core standards:

- `view_file <workspace_root>/.agent/standards/standards.md`
- `view_file <workspace_root>/.agent/standards/empirical_research_standards.md`
- Check `design/research/sources/README.md` if operating on vault bundles.

---

## 2. Determine Mode from Request

| Mode               | Trigger Keywords                                                                            | Strategy                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            |
| :----------------- | :------------------------------------------------------------------------------------------ | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **`gap_analysis`** | "gap analysis", "assess gaps", "what are we missing", "research agenda", broad topics       | Direct execution. Audit design requirements against `design/research/extractions/`, `design/research/synthesis/`, and source catalogs. Decompose broad topics into single-phenomenon extraction targets (`extractions/<topic>.md`), cross-cutting synthesis targets (`synthesis/<topic>.md`), and bounded 1–2 source batches (checkpointed in `scratch/distill/` if multi-batch).                                                                                                                                                                                                                                                                                                                                                                                                                   |
| **`harvest`**      | "find sources", "harvest", "archive paper", "ingest source", "look up research"             | **Delegate to `source_harvester`** (`.agents/agents/source_harvester.md`, `Model: "inherit"`). Searches open-access repositories (Tier 1/2), runs `./scripts/archive-source ingest --register-catalog --commit`, and verifies `extracted.*` (max 1–2 sources per batch).                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            |
| **`synthesize`**   | "synthesize", "extract metrics", "summarize research", "build synthesis"                    | **Vault-Bound Extraction Protocol via `empirical_synthesizer`** (`.agents/agents/empirical_synthesizer.md`, `Model: "inherit"`). Processes strictly 1 vaulted source (`extracted.*`) per call, returning structured parameter rows + verbatim YAML citation entries (`<slug>-<claim>:`) integrated in micro-slices into `design/research/extractions/<topic>.md` + paired `<topic>.citations.yaml` (<20–30 lines) and gated by `./scripts/audit-citations <file> -u`. Cross-cutting game-concept mappings go in `design/research/synthesis/<topic>.md` + `<topic>.citations.yaml` (citing `design/research/extractions/*.md` via `[^id]` tags). Run `citation_auditor` (`.agents/agents/citation_auditor.md`) after `-u` to verify surrounding source context without polluting the writing thread. |
| **`audit`**        | "fact check", "audit verisimilitude", "is this realistic", "check rules", "audit citations" | Direct execution for rules verisimilitude audits against `design/research/extractions/` and `design/research/synthesis/` (flagging Gross Violations vs. Casual Realism stylization per [tabletop_design](file:///.agent/skills/tabletop_design/SKILL.md)). For contextual/epistemic citation audits of extractions or syntheses, delegate to `citation_auditor` (`.agents/agents/citation_auditor.md`).                                                                                                                                                                                                                                                                                                                                                                                             |

---

## 3. Execution Procedures

### Mode: `gap_analysis` & Broad Topic Decomposition

1. **Scope & Partition by Physical Phenomenon:** Identify the physical interactions, materials, or physiological limits involved. If the user requests research on a broad cross-cutting theme (e.g., "failure modes across adventuring"), **never** build a single monolithic file spanning Combat, Exploration, Social, and Downtime. Partition empirical bedrock into focused, single-phenomenon extraction files in `design/research/extractions/<topic>.md` (e.g., one for balance/slip biomechanics, one for cold/hypothermia, one for cognitive vigilance/stress), and—when mapping multiple phenomena to Casual Realism design goals—plan a cross-cutting synthesis in `design/research/synthesis/<topic>.md`.
2. **Catalog Audit:** Check `design/research/verisimilitude-sources.yaml`, `design/research/ludology-sources.yaml`, `design/research/extractions/`, and `design/research/synthesis/` for existing local coverage before searching externally.
3. **Formulate Bounded Batches (1–2 Sources Max):** Output a structured research agenda defining:
   - Target extraction file(s) (`design/research/extractions/<topic>.md`, flat directory) and, if cross-cutting design mapping is needed, target synthesis file (`design/research/synthesis/<topic>.md`, flat directory)
   - Specific quantitative metrics needed (Joules, latencies in ms/s, failure curves, recovery duration, METs)
   - Bounded batches of **1–2 sources per cycle** (if $>2$ sources are needed, initialize a phased plan in `scratch/distill/plan-<topic>.md` and pause between batches for user review or `/distill`).

### Mode: `harvest` (`source_harvester`)

1. Invoke `source_harvester` (`.agents/agents/source_harvester.md`, `Model: "inherit"`). _(If running in a session started before `.agents/agents/` was loaded, define it transiently via `define_subagent` with `EnableWriteTools: true`.)_
2. **Batch Limit & Domain Purity:** Request at most **1–2 sources** per invocation. Frame the prompt strictly around the physical/biological phenomenon—never mention "CardPG", card mechanics, or game rules.
3. The subagent searches open-access tiers per the [Automated Ingestion Hierarchy](file:///home/tdimiduk/cardpg/cardpg/.agent/standards/empirical_research_standards.md#b-automated-ingestion-hierarchy-open-access-tiers), ingests via `./scripts/archive-source ingest --register-catalog --commit`, verifies clean extraction in `extracted.*`, and returns the vaulted slug(s).
4. If blocked by an interactive gate or paywall, escalate per Section 4.

### Mode: `synthesize` — The Vault-Bound Extraction Protocol (`empirical_synthesizer`)

```
  [ Single Vault File (extracted.md / .txt) ]
                      │
                      ▼
        ( empirical_synthesizer )     ──> Extracts ONLY structured claim rows +
                      │                   verbatim YAML quote entries (1:1 paired)
                      ▼
  [ Micro-Sliced Edit (<20-30 lines) ]
  ( .md claims + .citations.yaml ledger )
                      │
                      ▼
  ( ./scripts/audit-citations <file> -u ) ──> Machine checks verbatim match,
                                              1:1 ref integrity, & auto-links
                                              #Lstart-Lend anchors in sidecar
```

1. **Single-Source Subagent Extraction First:** Invoke `empirical_synthesizer` (`.agents/agents/empirical_synthesizer.md`, `Model: "inherit"`) targeting **strictly one vaulted source** (`design/research/sources/<track>/<slug>/extracted.*`) per call. _(If not yet auto-discovered in the current session, define it transiently via `define_subagent` with `EnableWriteTools: false`.)_
2. **Restricted Subagent Output:** Request only structured Markdown table rows paired 1:1 with YAML citation entries (`<slug>-<concept>:` with `source:`, `locator:`, `quote:`, `status: unverified`) for `<topic>.citations.yaml` (or inline 4-space indented footnotes if editing `theory/readings/`). Never ask it to write free-form narrative essays or un-cited explanatory sections.
3. **Zero-Unanchored-Prose & Domain Purity (`extractions/`):** Integrate the verified claims into `design/research/extractions/<topic>.md` + `<topic>.citations.yaml` (Track A) or `design/research/theory/readings/<topic>.md` (Track B) in **micro-slices ($\le 20\text{–}30$ lines per edit)**:
   - Every factual assertion, metric, threshold, or table row in an extraction **must** carry a `[^slug-claim]` footnote tag whose key exists in `<topic>.citations.yaml` (and every key in `<topic>.citations.yaml` must be referenced in `<topic>.md`).
   - When citing another repository file in a sidecar, `source:` may point to the repo-relative `.md`/`.txt`/`.yaml` file path.
   - Verify author(s) and publication year against the vaulted bundle's `metadata.yaml` (and `extracted.*` header) before citing—plan-assigned `<slug>` directory names and subagent prose summaries can differ from the resolved paper.
   - Never extrapolate general scientific theories across game taxonomies (e.g., `colors-of-action.md`) without direct empirical evidence for each row.
   - Ensure strict **domain purity** in `extractions/`: zero game concepts, card names, deck rules, action colors, or tabletop procedures.
4. **Immediate Mechanical Verification Gate:** Immediately after each micro-slice edit, run:
   ```bash
   ./scripts/audit-citations design/research/extractions/<topic>.md -u
   ```
   The `-u` flag verifies character-for-character matching, enforces bidirectional `[^id]` integrity between `.md` and `.citations.yaml`, and writes clickable `#Lstart-Lend` line anchors into `locator:` inside `<topic>.citations.yaml`. If `audit-citations` fails, fix or delete the offending claim before proceeding.
5. **Cross-Cutting Synthesis (`design/research/synthesis/<topic>.md`):** When bridging empirical extractions and Track B readings to Casual Realism design goals and tabletop game concepts, author or update a flat file in `design/research/synthesis/<topic>.md` with a paired `<topic>.citations.yaml` sidecar. Anchor empirical claims/thresholds pulled from `design/research/extractions/<topic>.md` (or `theory/readings/<topic>.md`) via compact `[^id]` tags backed by `<topic>.citations.yaml` (`source: design/research/extractions/<topic>.md`) and verify with `./scripts/audit-citations design/research/synthesis/<topic>.md -u` (keeping original design-mapping analysis un-footnoted so syntheses have room to breathe). Verify the document passes the **Portability Test** (useful to a designer writing a _different_ game in the same genre with completely different rules, without getting bogged down in current CardPG rules).
6. **Citation & Epistemic Integrity:** Keep all new/modified citations as `status: unverified`. Run `./scripts/audit-index` to verify that all `*.citations.yaml` sidecars are paired with a `.md` document. After `-u` populates `#Lstart-Lend` anchors, invoke `citation_auditor` (`.agents/agents/citation_auditor.md`, `Model: "inherit"`) on new or substantially edited extractions/syntheses to verify surrounding source context, regime boundaries, and epistemic-register separation in a fresh context without polluting the writing thread:
   - **Plan Bounded Buckets (`--plan`):** Run `./scripts/citation-trace <target.md> --plan [--max-bucket 4] [--exclude-vetted] [--exclude-gaps]` to group sidecar citations by shared `source:` file (keeping co-cited keys together, capped at 2–4 citations per subagent). Avoid 1-citation calls (repeats startup reads and misses co-cited pairs) and 5–6+ heterogeneous-source calls (bloats context and bottlenecks primary-source checks).
   - **Generate & Ship Pointer Manifests:** For each planned bucket, run `./scripts/citation-trace <target.md> <id1> [<id2> ...] [--pad 40]` from the coordinator thread and paste its compact pointer manifest directly into the `citation_auditor` prompt (keeping the auditor strictly read-only). The manifest pre-resolves 1-hop (`extractions/*.md` → `sources/*/extracted.*`) and 2-hop (`synthesis/*.md` / `consequences/*.md` → `extractions/*.md` → `sources/*/extracted.*`) anchors plus deduplicated `±pad` primary read windows so the auditor can skip full-sidecar reads and verify primary passages in 1–2 parallel `read_file` turns.

### Mode: `audit`

1. Evaluate the draft rules or card text against relevant empirical bedrock in `design/research/extractions/`, design syntheses in `design/research/synthesis/`, and the [Verisimilitude Audit Rubric](file:///home/tdimiduk/cardpg/cardpg/.agent/standards/empirical_research_standards.md#6-verisimilitude-audit-rubric-gross-violations-vs-casual-realism).
2. Distinguish Gross Violations (broken material/force interactions, pop-history tropes, zero-consequence trauma/hardship, scale/timeline incoherence) from accepted Casual Realism stylization (discrete quantization, tactile card abstractions, defender-centric pacing, heroic dynamic range).
3. Produce an objective, structured audit report detailing plausibility status (`Pass`, `Warning`, or `Gross Violation`), physical/material basis citing extraction and synthesis files, and recommended adjustments that preserve playability.

---

## 4. Human Escalation Boundary

When a needed source cannot be obtained automatically, follow the [Human-in-the-Loop Sourcing Escalation Protocol](file:///home/tdimiduk/cardpg/cardpg/.agent/standards/empirical_research_standards.md#e-human-in-the-loop-sourcing-escalation-protocol) in `empirical_research_standards.md`:

- **Web UI Gate / CAPTCHA:** Request the user retrieve the file via browser for CLI ingestion (`./scripts/archive-source ingest --file ...`).
- **Paywall:** Exhaust open-access preprints and government reviews first. If foundational and unreachable, record in `design/research/sources/DEFERRED_ACQUISITIONS.md` or request institutional library retrieval as a last resort.
