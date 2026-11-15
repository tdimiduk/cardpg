# Authoring Notes: `/rehydrate` (`SKILL.md`)

> Author-facing rationale for future maintainers editing [`.agent/skills/rehydrate/SKILL.md`](file:///home/tdimiduk/cardpg/cardpg/.agent/skills/rehydrate/SKILL.md). This file is not loaded as part of the `/rehydrate` runtime prompt.

## Design Philosophy & Role

- **Fresh-Eyes Entry Point:** `/rehydrate` exists so new threads start with lean context, resolve `**[Candidate Guideline]**` traps objectively outside the debugging episode that produced them, and execute the next open question, action, or `### Thread N`.
- **Hand-Off Contract with `/distill`:** Anything requiring judgment with existing thread context belongs in `/distill`; anything requiring fresh eyes belongs here. (See [`.agent/skills/distill/README.md`](file:///home/tdimiduk/cardpg/cardpg/.agent/skills/distill/README.md).)

## Why Specific Rules Exist (Empirical Lessons)

1. **Lazy Loading + Line Drift Rule (Why `check` Mode Was Removed):**
   - Turn-1 lazy loading reduced startup context reads from 24–54 steps down to 1 file read while working smoothly for fresh queues via symbol/type/`#Heading` lookup (**Line Drift Rule**).
   - `/rehydrate check` had **0 real-world uses** across 65 sessions, so `## Modes` was removed to keep the workflow minimal.
2. **Single-Anchor Pre-Read Before Turn-1 `[Candidate Guideline]` Gates:**
   - Strictly banning Turn-1 anchor reads before `ask_question` caused blind candidate-guideline interviews where the agent lacked context on the cited function or doc. Allowing a targeted read of **only** the single cited anchor resolves that friction while preserving lazy loading for everything else.
3. **Mid-Session No-Scratchpad Mutation Ban (With Clean Final Retirement):**
   - Mutating `scratch/distill/*.md` mid-session to mark `- [x]` or `[COMPLETED]` broke `/distill`'s forward-only pruning and left dirty trees on disk.
   - Keep `scratch/distill/` read-only during execution—**except** for direct `git -C scratch/distill rm` + `commit --only` when completing a Phased Plan's final `### Thread N`, or retiring a guideline-only queue right after resolving all guidelines via `ask_question`, avoiding a redundant `/distill` session.
