---
name: empirical_research
description: Empirical research workflow covering gap analysis, literature harvesting, quantitative synthesis, and verisimilitude auditing.
---

# Empirical Research Workflow (`/empirical_research`)

This skill guides empirical research across CardPG: gap analysis, literature retrieval and vault ingestion, quantitative parameter extraction, and verisimilitude auditing.

---

## 1. Load Standards

Before executing, read [`empirical_research_standards.md`](../../standards/empirical_research_standards.md) (and [`sources/README.md`](../../../research/sources/README.md) when using advanced vault CLI flags).

---

## 2. Determine Mode from Request

| Mode               | Trigger Keywords                                                                            | Strategy                                                                                                                                                                 |
| :----------------- | :------------------------------------------------------------------------------------------ | :----------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **`gap_analysis`** | "gap analysis", "assess gaps", "what are we missing", "research agenda", broad topics       | Direct execution. Audit existing extractions, syntheses, and catalogs; decompose into single-phenomenon targets and bounded 1–2 source batches.                          |
| **`harvest`**      | "find sources", "harvest", "archive paper", "ingest source", "look up research"             | Delegate 1–2 sources per batch to `source_harvester` with strictly non-game physical framing.                                                                            |
| **`synthesize`**   | "synthesize", "extract metrics", "summarize research", "build synthesis"                    | Extract 1 vaulted source per `empirical_synthesizer` call, integrate in micro-slices gated by `audit-citations -u`, and verify epistemic context via `citation_auditor`. |
| **`audit`**        | "fact check", "audit verisimilitude", "is this realistic", "check rules", "audit citations" | Direct execution for rules verisimilitude audits against `extractions/` and `synthesis/`; delegate source-context citation audits to `citation_auditor`.                 |

---

## 3. Execution Procedures

### Mode: `gap_analysis` & Broad Topic Decomposition

1. **Partition by Single Physical Phenomenon:** Never build a monolithic file spanning Combat, Exploration, Social, and Downtime. Partition empirical bedrock into single-phenomenon files in `design/research/extractions/<topic>.md` (flat directory) and, when mapping multiple phenomena to Casual Realism goals, a cross-cutting file in `design/research/synthesis/<topic>.md`.
2. **Audit Local Coverage:** Check `verisimilitude-sources.yaml`, `ludology-sources.yaml`, `extractions/`, and `synthesis/` before searching externally.
3. **Formulate Bounded Batches (1–2 Sources Max):** Output a research agenda specifying target extraction/synthesis files, needed quantitative metrics (Joules, latencies in ms/s, failure curves, recovery duration, METs), and batches of **1–2 sources per cycle** (if $>2$ sources are needed, initialize a phased plan via `/distill` Profile B and pause between batches).

### Mode: `harvest` (`source_harvester`)

1. Invoke `source_harvester` for at most **1–2 sources** per call, framing the prompt strictly around the physical/biological phenomenon (zero mention of CardPG, cards, or game rules).
2. `source_harvester` searches open-access tiers (`empirical_research_standards.md` §3B), ingests via `archive-source ingest --register-catalog --commit`, verifies clean text in `extracted.*`, and returns the vaulted slug(s).
3. If blocked by a CAPTCHA/web gate or paywall, escalate per `empirical_research_standards.md` §3E (human browser download for CLI ingestion, or `DEFERRED_ACQUISITIONS.md` / library retrieval as last resort).

### Mode: `synthesize` (`empirical_synthesizer` → `citation_auditor`)

1. **Single-Source Extraction:** Invoke `empirical_synthesizer` targeting **strictly one vaulted source** (`design/research/sources/<track>/<slug>/extracted.*`) per call to return structured Markdown table rows paired 1:1 with `status: unverified` YAML sidecar entries (or inline footnotes for `theory/readings/`).
2. **Micro-Sliced Integration ($\le 20\text{–}30$ lines per edit):** Integrate verified claims into `design/research/extractions/<topic>.md` + `<topic>.citations.yaml` (Track A) or `design/research/theory/readings/<topic>.md` (Track B) following the Vault-Bound Extraction Protocol (`empirical_research_standards.md` §7E):
   - Check the vaulted bundle's `metadata.yaml` (and `extracted.*` header) to confirm exact author(s) and publication year before citing, as `<slug>` directory names and subagent summaries can differ from the resolved paper.
   - Never extrapolate general scientific theories across game taxonomies (e.g., `colors-of-action.md`), and keep `extractions/` strictly free of game concepts.
3. **Immediate Mechanical Verification Gate:** After every micro-slice edit, run `audit-citations <target.md> -u` (using a CWD-accurate path, e.g. `research/extractions/<topic>.md` from `design/`). Fix or delete any failing claim before proceeding.
4. **Cross-Cutting Synthesis (`design/research/synthesis/<topic>.md`):** When mapping extractions/readings to Casual Realism and genre-portable tabletop concepts (`empirical_research_standards.md` §1 & §4), anchor empirical claims via `[^id]` entries in `<topic>.citations.yaml` (`source: design/research/extractions/<topic>.md`), leave original design-mapping commentary un-footnoted, and verify with `audit-citations <target.md> -u`.
5. **Fresh-Context Epistemic Audit (`citation_auditor`):** After `-u` populates `#Lstart-Lend` anchors (and `audit-index` confirms sidecar pairing), run `citation_auditor` on new or substantially edited extractions/syntheses:
   - **Plan Bounded Buckets:** Run `citation-trace <target.md> --plan [--max-bucket 4] [--exclude-vetted] [--exclude-gaps]` to group citations by shared `source:` (2–4 citations per call; avoid 1-citation calls that repeat startup reads or 5+ heterogeneous-source calls).
   - **Ship Pointer Manifests:** For each bucket, run `citation-trace <target.md> <id1> [<id2> ...] [--pad 40]` and paste its compact manifest into the `citation_auditor` prompt so the read-only auditor verifies 1-hop/2-hop primary windows in 1–2 parallel `read_file` turns without reading full sidecars.

### Mode: `audit`

1. Evaluate draft rules or cards against `design/research/extractions/`, `design/research/synthesis/`, and the Verisimilitude Audit Rubric (`empirical_research_standards.md` §6), distinguishing Gross Violations from Casual Realism stylization.
2. Output a structured audit report detailing plausibility status (`Pass`, `Warning`, or `Gross Violation`), empirical basis citing extraction/synthesis files, and playability-preserving adjustments.
