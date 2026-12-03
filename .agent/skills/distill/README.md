# Authoring Notes: `/distill` (`SKILL.md`)

> Author-facing rationale for future maintainers editing [`.agent/skills/distill/SKILL.md`](file:///home/tdimiduk/cardpg/cardpg/.agent/skills/distill/SKILL.md). This file is not loaded as part of the `/distill` runtime prompt.

## Design Philosophy & Model Constraints

- **Optimize for Long Context & Weaker Models:** `/distill` frequently runs at the end of long conversations, sometimes on lighter models. Keep `SKILL.md` short, imperative, and free of complex branching exceptions.
- **The Two-Skill Heuristic (`/distill` vs. `/rehydrate`):**
  - **Benefits from existing context → `/distill`:** deciding what finished vs. remains, forwarding new contracts/symbols into upcoming `### Thread N+1`, spinning narrowed sub-topics into sibling queues without losing open questions, and recording concrete `[Candidate Guideline]` episodes.
  - **Benefits from fresh eyes → `/rehydrate`:** judging whether a `[Candidate Guideline]` warrants a permanent rule/comment (avoiding recency bias) and executing new tasks.
  - **Never cross the canonical line in `/distill`:** Keep the Scope Rule absolute—never edit code, `design/`, or `design/.agent/standards/` during `/distill`. Even if only `**[Candidate Guideline]**` items remain in a queue, save them cleanly so a fresh `/rehydrate` thread evaluates them and retires the file.

## Why Specific Rules Exist (Empirical Lessons)

An audit of 473 sessions and 73 `scratch/distill/` commits showed four recurring failure modes that shaped the current rules:

1. **Blocking `ask_question` Retirement (`Step 3`):** Passive plain-text _"ask whether to retire"_ prompts went unanswered at thread close, leaving finished zombie queues sitting on disk indefinitely. Use a blocking `ask_question` when zero items remain.
2. **Isolated `--only` Commits (`Step 4`):** `git add <file> && git commit` without pathspecs silently swept pre-staged/dirty changes from parallel sessions into multi-file commits. Always inspect `git -C scratch/distill status --short` first, use `-C scratch/distill`, and commit with `--only <filename>.md`.
3. **Partial-Thread, Topic-Narrowing & Anchor Checks (`Step 1`):** Deleting an entire `### Thread N` after partial execution, or narrowing a `distill-*.md` topic without spinning out unrelated open `[Question]` items, silently dropped unexecuted work. Verify every newly recorded anchor path exists on disk.
4. **No `Working-Tree State` Prose & No Parallel Shared Hubs (`Step 2` / `Profile B`):** Recording transient git status (`"pending commit"`) inside `plan-*.md` goes stale within seconds across manual commits. Likewise, having concurrent parallel sessions update one shared `plan-*.md` causes index/lock contention—keep `plan-*.md` edits serialized in the coordinator thread.

## Cross-Skill Coupling

- Keep [`design/.agent/skills/legacy_report_upgrade/SKILL.md`](file:///home/tdimiduk/cardpg/cardpg/design/.agent/skills/legacy_report_upgrade/SKILL.md) aligned with `distill/SKILL.md`: it must never instruct agents to mark `- [x]` progress notes mid-plan, and its scratch git commands must always use `-C scratch/distill` + `--only`.
