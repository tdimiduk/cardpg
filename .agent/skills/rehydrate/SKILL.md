---
name: rehydrate
description: Session rehydration runbook.
---

# Session Rehydration Workflow

Use this workflow at the start of a new thread to load context from `scratch/distill/` (`distill-<topic>.md` or `plan-<topic>.md`) without premature solutioneering or unnecessary context bloat.

---

## Execution Steps

### 1. Read the Target File

Read the specified `scratch/distill/distill-<topic>.md` or `scratch/distill/plan-<topic>.md` file (matching `<topic>` against either prefix if a bare name was given). If no topic or path was specified by the user, list `scratch/distill/` and read the most recently modified `*.md` file.

### 2. Handle Ground-Truth Anchors

- **Active Anchor Scope (By Profile):**
  - **Topic Queue (`distill-<topic>.md`):** Scope is `## 2. Authoritative File Anchors`.
  - **Phased Plan (`plan-<topic>.md`):** Scope is **only** `## 1. Architectural Decisions` plus the **first remaining `### Thread N`** (`**Scope:**` and inline links). Ignore file links in later threads (`### Thread N+1...`) so the session neither loads nor drift-audits files for future phases.
- **Lazy Loading (With Single-Anchor Guideline Exception):**
  - Assume the file is current on Turn 1: do **not** proactively read `## 2. Authoritative File Anchors` or `**Scope:**` files up front.
  - Treat active anchors as an on-demand lookup table. Once a specific question, action item, or execution thread is started, read the relevant anchored file(s) before proposing edits, apply the **Line Drift Rule**, and flag any unexpected discrepancy between disk state and the specification.
  - **Candidate Guideline Exception:** When a Turn-1 `**[Candidate Guideline]**` `ask_question` gate applies (Step 4), you may read **only the single anchored file/line-range cited by that guideline** first so `ask_question` options reflect actual disk state.
- **Line Drift Rule:** Whenever opening an anchored file, if it has been edited since the file was written, locate the target by its **Symbol, Type, or `#Heading` name** rather than trusting stale line numbers.

### 3. Hold Solutions, Actions & Scratchpad Edits

Do **not** immediately write code, edit design docs, or propose answers to Open Questions on Turn 1 unless the user's prompt explicitly commanded you to execute a specific action item or thread.

**Do Not Mutate `scratch/distill/` Mid-Session:** Never edit a loaded `distill-*.md` or `plan-*.md` file during execution to check off `- [x]`, add `[COMPLETED]`/`[Settled]` markers, or record transient git status. Queue updates, pruning, and contract propagation belong exclusively to `/distill` (except retiring a finished file via `git -C scratch/distill rm` after completing a Phased Plan's **final remaining `### Thread N`**, or resolving a guideline-only queue's remaining items).

### 4. Report Readiness & Evaluate Candidate Guidelines

Output a brief (3–5 bullet) confirmation:

- State the loaded file and active **[Constraint]** / **[Decision]** items (or architectural invariants + the next active `### Thread N` title and scope for a Phased Plan). Do **not** load **[Candidate Guideline]** items as active constraints.
- Ask the user which **Open Question**, **Candidate Guideline**, or **Next Session Action / Thread** to tackle first.

**Evaluating `[Candidate Guideline]` Items (Fresh-Context Gate):**

- Whenever the user selects a `**[Candidate Guideline]**` to evaluate—or immediately on Turn 1 if `**[Candidate Guideline]**` items are present on a Phased Plan before starting `### Thread N`, or are the **only** items remaining in a Topic Queue—inspect only its single cited anchor if needed and use `ask_question` to interview the user on how to resolve it:
  1. **Drop as one-off:** Needs no rule (already prevented by types/tests or unlikely to recur).
  2. **Localize (preferred when needed):** Add a brief Haddock or code comment directly on the relevant symbol/function rather than growing global agent rules.
  3. **Document in domain guide / standards:** Agree on narrow, non-dogmatic wording and explicit scope boundaries before editing `design/authoring/` or [`.agent/standards/standards.md`](file:///.agent/standards/standards.md).
