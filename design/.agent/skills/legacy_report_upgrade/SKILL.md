---
name: legacy_report_upgrade
description: Protocol for auditing, harvesting sources in bounded batches, synthesizing, and retiring legacy research reports in design/research/reports/.
---

# Legacy Research Report Upgrade & Retirement Workflow

Use this workflow to migrate legacy Gemini Deep Research reports in `design/research/reports/<slug>/` into vaulted, machine-audited living extractions (and syntheses where cross-cutting), then retire superseded report directories to Git history.

---

## Core Principles

1. **Chunked Execution & Context Isolation:** Never migrate a report monolithically in one thread. Partition work into bounded batches of **1–2 (max 3) sources**, delegate harvesting and single-source extraction to subagents via [`empirical_research`](../empirical_research/SKILL.md) so raw `extracted.*` texts stay out of the main context, and checkpoint between batches via `/distill`.
2. **Standards Conformance:** Enforce [`empirical_research_standards.md`](../../standards/empirical_research_standards.md) across all upgraded claims—discarding pop-history/SEO/forum sources in favor of Tier 1/2 (or qualified Tier 4) literature, maintaining strict domain purity in `extractions/` and genre portability in `synthesis/`, and gating every micro-slice with `audit-citations -u`.
3. **Explicit Epistemic Delta Review:** Never silently drop or alter a parameter that rules may depend on. Document what held up, what shifted, what was discredited, and which active game mechanics are affected.
4. **Clean Working Tree Retirement:** Once durable findings are captured, verified, and backlinked, remove `design/research/reports/<slug>/` via `git rm -r` so retired reports live solely in Git history.

---

## Phase 0: Claim Triage, Batching & Phased Plan Setup

Inspect `design/research/reports/<slug>/report.md` and `prompt.md` before fetching literature:

1. **Catalog Claims & Triage Citations:** Inventory all quantitative values, timescales, and biomechanical claims in the report, and classify each cited source per `empirical_research_standards.md` §2:
   - **Vault Candidates (Tier 1/2):** Peer-reviewed studies, historical treatises, clinical/government monographs, Extension bulletins.
   - **Qualified Practitioner Trials (Tier 4):** Admit into `sources/ephemera/` or `verisimilitude/` (`--epistemic-grade practitioner_trial`) only when Tier 1/2 are absent and the source passes all 4 filters of the Gray Literature Rubric (`empirical_research_standards.md` §2).
   - **Disqualified / Unvetted Inferences:** Reject SEO blogs, Reddit/Quora threads, commercial venues, pop-history videos, and unsupported numerical estimates. Per the Zero-Evidence Fallback, never invent fake precision—convert unsupported claims into qualitative constraints or explicit research gaps.
2. **Audit Local Vault & Partition Batches:** Check `verisimilitude-sources.yaml` and `sources/` for existing local coverage, then group remaining acquisitions into **1–2 (max 3) source batches** by sub-phenomenon (e.g., Batch 1: release kinematics; Batch 2: draw latency; Batch 3: impact forces).
3. **Initialize Phased Plan (`/distill` Profile B):** Write and commit `<repoRoot>/scratch/distill/plan-<slug>-upgrade.md` following [`.agent/skills/distill/SKILL.md`](../../../../.agent/skills/distill/SKILL.md) Profile B (`git -C <repoRoot>/scratch/distill`), structuring `## 2. Execution Threads` into ordered `Batch 1..K` threads followed by a final `Epistemic Delta, Link Repointing & Retirement` thread.
4. **Align with User:** Present the triage summary and proposed batch plan before starting Batch 1.

---

## Phase 1: Bounded Batch Execution Loop (1–2 Sources per Cycle)

Execute strictly **one batch at a time** (never run multiple batches in parallel or pull forward later threads) using [`empirical_research`](../empirical_research/SKILL.md):

1. **Harvest (`harvest` mode):** Acquire the batch's 1–2 sources via `source_harvester` with strictly physical/non-game prompts.
2. **Extract & Verify (`synthesize` mode):** Run `empirical_synthesizer` (1 vaulted source per call), integrate claims in $\le 20\text{–}30$ line micro-slices into `design/research/extractions/<topic>.md` + `<topic>.citations.yaml` (`status: unverified`), run `audit-citations <target.md> -u` after each edit, and verify surrounding context via `citation_auditor`.

---

## Phase 2: Checkpoint, Delta Summary & Distillation Gate

After completing and verifying a batch, **stop tool execution** (do not start the next batch automatically):

1. **Present Batch Learnings & Delta Summary:**
   - **Empirical Learnings:** Key quantitative metrics, physiological limits, or failure thresholds established.
   - **Batch Delta:** Legacy claims **Confirmed**, **Corrected**, **Discredited**, or left as **Data Gaps**, plus any **Rules Implications** for active rules, cards, or math baselines.
2. **Update Phased Plan:** Prune the completed batch thread and fold any newly discovered slugs/constraints into remaining threads in `<repoRoot>/scratch/distill/plan-<slug>-upgrade.md` per `/distill` rules, committing via `git -C <repoRoot>/scratch/distill`.
3. **Offer Thread Handover Gate:** Ask whether to **(A) Distill & Start Fresh Thread** (recommended after $\ge 2$ batches: `/distill` → fresh session → `/rehydrate plan-<slug>-upgrade.md`) or **(B) Continue in Current Thread** for Batch $K+1$.

---

## Phase 3: Final Epistemic Delta, Link Repointing & Retirement

Execute only after all planned source batches are complete and verified:

1. **Compile Epistemic Delta Report:** Present the full claim-by-claim delta table (`Confirmed`, `Corrected`, `Discredited / Unsupported`, `Data Gap`) and highlight downstream impacts on `data/cards/`, `data/math-baseline.md`, or `design/rules/`:

   ```markdown
   | Action / Parameter       | Legacy Report Claim (Source) | Verified Empirical Reality (Vault Quote)         | Status             | Active Design Impact                           |
   | :----------------------- | :--------------------------- | :----------------------------------------------- | :----------------- | :--------------------------------------------- |
   | **Example: Axe Throw**   | 1.5–2.5 s (Grab Axxes blog)  | 0.8–1.2 s delivery (Smith 2018, p. 4)            | Corrected (Faster) | Reduces action cost in Melee Phase from 2 to 1 |
   | **Example: Knife Throw** | 0.29 s (Police Chief blog)   | Unsupported for combat draw; 1.0–1.4 s realistic | Discredited        | Closes 0-tempo interrupt loophole              |
   ```

2. **Repoint Backlinks:** Locate all active references (`git grep -n "reports/<slug>"`) across `extractions/`, `synthesis/`, `iteration/`, and `rules/`, updating inline links and `.citations.yaml` sidecars to point to the living extraction/synthesis.
3. **Verify & Retire Report:** Run `audit-index`, then delete the legacy directory from the working tree and commit:
   ```bash
   git rm -r <path-to-reports>/<slug>
   git commit -m "research: retire legacy report <slug> to git history, superseded by extractions/<topic>"
   ```
4. **Retire Distillation Plan:** Remove `plan-<slug>-upgrade.md` via `git -C <repoRoot>/scratch/distill rm plan-<slug>-upgrade.md && git -C <repoRoot>/scratch/distill commit --only plan-<slug>-upgrade.md -m "distill: retire completed plan for <slug>"`, and report the commit hash and upgraded assets.
