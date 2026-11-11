---
description: Empirical research workflow covering gap analysis, literature harvesting, quantitative synthesis, and verisimilitude auditing
---

# Empirical Research Workflow

This workflow guides all empirical research tasks across CardPG, connecting design requirements to the project's factual bedrock.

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
| **`harvest`**      | "find sources", "harvest", "archive paper", "ingest source", "look up research"       | **Delegate to `source_harvester`** (`enable_write_tools: true`)        | Searches open-access repositories (Tier 1/2), executes `archive_source.py ingest --commit`, verifies extraction, and registers catalog YAML (max 1–2 sources per batch).                                                                                                            |
| **`synthesize`**   | "synthesize", "extract metrics", "summarize research", "build synthesis"              | **Delegate to `empirical_synthesizer`** (`enable_write_tools: false`)  | **Vault-Bound Extraction Protocol:** Targets 1 vaulted source (`extracted.*`) per subagent call. Returns ONLY structured parameter rows + verbatim quote footnotes (`[^slug-claim]`). Integrated in micro-slices (<20–30 lines) and gated by `./scripts/audit-citations <file> -u`. |
| **`audit`**        | "fact check", "audit verisimilitude", "is this realistic", "check rules"              | **Delegate to `verisimilitude_auditor`** (`enable_write_tools: false`) | Cross-examines proposed mechanics against `design/research/synthesis/`. Flags Gross Violations vs. Casual Realism stylization.                                                                                                                                                      |

---

## 3. Execution Procedures

### Mode: `gap_analysis` & Broad Topic Decomposition (Main Agent)

1. **Scope & Partition by Physical Domain:** Identify the physical interactions, materials, or physiological limits involved. If the user requests research on a broad cross-cutting theme (e.g., "failure modes across adventuring"), **never** build a single monolithic synthesis spanning Combat, Exploration, Social, and Downtime. Partition the agenda into focused, single-domain synthesis files (e.g. one for balance/slip biomechanics, one for cold/hypothermia, one for cognitive vigilance/stress).
2. **Catalog Audit:** Check `design/research/verisimilitude-sources.yaml`, `design/research/ludology-sources.yaml`, and `design/research/synthesis/` for existing local coverage before searching externally.
3. **Formulate Bounded Batches (1–2 Sources Max):** Output a structured research agenda defining:
   - Target synthesis file(s) (`design/research/synthesis/<domain-topic>.md`)
   - Specific quantitative metrics needed (Joules, latencies in ms/s, failure curves, recovery duration, METs)
   - Bounded batches of **1–2 sources per cycle** (if $>2$ sources are needed, initialize a phased plan in `scratch/distill/plan-<topic>.md` and pause between batches for user review or `/distill`).

### Mode: `harvest` (Subagent: `source_harvester`)

1. Define and invoke `source_harvester` via `invoke_subagent` (`Model: "flash"`, `enable_write_tools: true`) following [.agent/skills/empirical_research_subagents/SKILL.md](file:///home/tdimiduk/cardpg/cardpg/.agent/skills/empirical_research_subagents/SKILL.md).
2. **Batch Limit & Domain Purity:** Request at most **1–2 sources** per subagent invocation. Frame the prompt strictly around the physical/biological phenomenon—never mention "CardPG", card mechanics, or game rules.
3. The subagent searches open-access tiers per the [Automated Ingestion Hierarchy](file:///home/tdimiduk/cardpg/cardpg/.agent/standards/empirical_research_standards.md#b-automated-ingestion-hierarchy-open-access-tiers), ingests via `archive_source.py ingest --register-catalog --commit`, verifies clean text extraction via `view_file`, and returns the vaulted slug(s).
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

1. **Single-Source Subagent Extraction First:** Define and invoke `empirical_synthesizer` via `invoke_subagent` (`Model: "flash"`, `enable_write_tools: false`) following [.agent/skills/empirical_research_subagents/SKILL.md](file:///home/tdimiduk/cardpg/cardpg/.agent/skills/empirical_research_subagents/SKILL.md), targeting **strictly one vaulted source** (`design/research/sources/<track>/<slug>/extracted.*`) per call.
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

1. Define and invoke `verisimilitude_auditor` via `invoke_subagent` (`Model: "flash"`, `enable_write_tools: false`) following [.agent/skills/tabletop_rules_subagents/SKILL.md](file:///home/tdimiduk/cardpg/cardpg/.agent/skills/tabletop_rules_subagents/SKILL.md).
2. Provide the draft rules or card text, along with pointers to relevant syntheses in `design/research/synthesis/`.
3. Subagent evaluates the rules against the [Verisimilitude Audit Rubric](file:///home/tdimiduk/cardpg/cardpg/.agent/standards/empirical_research_standards.md#6-verisimilitude-audit-rubric-gross-violations-vs-casual-realism) in `empirical_research_standards.md`, distinguishing Gross Violations from Casual Realism stylization.
4. Subagent returns an objective audit report recommending adjustments to harmonize mechanics with reality without sacrificing playability.

---

## 4. Human Escalation Boundary

When a needed source cannot be obtained automatically, follow the [Human-in-the-Loop Sourcing Escalation Protocol](file:///home/tdimiduk/cardpg/cardpg/.agent/standards/empirical_research_standards.md#e-human-in-the-loop-sourcing-escalation-protocol) in `empirical_research_standards.md`:

- **Web UI Gate / CAPTCHA:** Request the user retrieve the file via browser for CLI ingestion (`archive_source.py ingest --file ...`).
- **Paywall:** Exhaust open-access preprints and government reviews first. If foundational and unreachable, record in `design/research/sources/DEFERRED_ACQUISITIONS.md` or request institutional library retrieval as a last resort.
