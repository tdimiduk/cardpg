---
name: bundle_topic
description: Select relevant design/rules/data files, generate a self-contained bundle for web/external discussion, and apply the return proposal back to the repository.
---

# Topic Context Bundler & Web Discussion Handoff (`/bundle_topic`)

This skill manages the round-trip between Antigravity (local codebase curation and edits) and an external web LLM session (high-level design debate, ludology exploration, and synthesis).

The generated bundle is intentionally lean background context—topic/framing is normally provided directly as the user's prompt in the web interface.

---

## Phase 1: Exporting Context for Web Discussion

### Step 1: Topic-Driven File Selection

Scan the relevant directories (`design/rules/`, `design/philosophy/`, `design/iteration/`, `design/research/synthesis/`, `design/research/extractions/`, and `data/cards/`) to locate documents related to the user's topic.

Select a focused set of files across four buckets as needed:

1. **Baseline Law**: `design/philosophy/guiding-principles.md`, `design/philosophy/design-precepts.md`, `data/math-baseline.md`, `.agent/standards/systems_design_standards.md`, and relevant files in `design/rules/`.
2. **Active Iteration**: The specific proposal, schema, or trace files in `design/iteration/` under discussion.
3. **Research & Empirical Bedrock**: Matching files in `design/research/synthesis/` and relevant single-phenomenon files in `design/research/extractions/`.
4. **Data / Engine Grounding**: 1–2 representative YAML files from `data/cards/` (or `core/src/Core/` Haskell types if AST/resolution constraints are involved).

_Guardrail_: Never include generated bloat (`client/static/*.json`, `export/glossary.json`, `Core/Glossary/Generated.hs`, or `.outdated` files) unless explicitly requested.

### Step 2: Run `scripts/bundle-topic`

Invoke the bundler CLI (paths under `design/` are automatically shortened in the output, while non-`design/` paths keep their full prefix; `--topic` and `--framing`/`--framing-file` are optional):

```bash
./scripts/bundle-topic \
  --output "export/bundle-<topic-slug>.md" \
  <file1> <file2> <file3> ...
```

### Step 3: Stop Immediately

Once `scripts/bundle-topic` prints its completion summary to stdout:

1. Report the output path, included file list, and token estimate to the user.
2. Remind the user they can attach `export/bundle-<topic-slug>.md` to their web LLM session alongside their prompt.
3. **Stop immediately**. Do NOT open, read back, or annotate the generated bundle in Antigravity.

---

## Phase 2: Ingesting the Return Proposal

When the user returns from the web session and pastes the proposal into `design/iteration/<topic>/proposal.md` (or asks you to ingest a proposal from a scratch file):

1. **Read the Proposal File**: Inspect the decisions, mechanical changes, and target files listed in the proposal.
2. **Apply Surgical Edits**:
   - Use edit tools to update canonical files under `design/rules/`, `data/cards/`, or `design/iteration/`.
   - Maintain documentation integrity and preserve unrelated existing text.
3. **Verification & Formatting**:
   - Run `./scripts/format`
   - Run `cabal test tools-hs-test` (and `cabal test core-test` if engine code was touched).
4. **Summarize**: Present the diffs and verification results cleanly to the user.
