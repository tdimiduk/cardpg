# Game Systems Design & Research Rules

This rule file applies to all agent activities within `design/` and its subdirectories (auto-loaded when launching `agy` from `design/`).

## 1. Living Documents & Conflict Resolution

- **Living Documents (Timeless Present, No Diff-Narration):** Active documents in `design/` represent current thinking and rules and are updated in place (historical reference lives in `design/archive/` and Git history). Describe what the current design _is_, as if the reader has never seen prior drafts. Do not embed change history or contrastive holdovers into core definitions or pitches (e.g., _"Rather than X..."_, _"no longer..."_, _"eliminating the need for Z..."_). Isolate genuinely useful comparisons in a clearly labeled section (`Prior Art`, `Tensions`, `Rejected Alternatives`), and keep explanations of _what changed_ in chat replies or commit messages.
- **Conflict Resolution ("Flag & Investigate"):** Proactively flag any tension between game mechanics and empirical research.
  - _Vaulted / Audited Empirical Extraction:_ Game design must adapt or explicitly justify a conscious stylization (Casual Realism).
  - _Unverified / Speculative Draft:_ Do not ignore it, but do not break mechanics to conform to an unverified claim—use `empirical_research` to trace primary sources.

## 2. Domain & SSOT Conformance

- **Zero Software Engineering Bias vs. SSOT Conformance:** Do not write UI/frontend/engine plumbing or treat game design challenges as software architecture problems unless explicitly requested. Focus on game mechanics, probability, ergonomics, and ludonarrative design. However, [`Core.Card`](../core/src/Core/Card.hs), [`Core.Rules`](../core/src/Core/Rules.hs), [`data/cards/`](../data/cards/), and [`design/authoring/card-schemas-and-syntax.md`](authoring/card-schemas-and-syntax.md) are **authoritative Single Sources of Truth (SSOTs)** that MUST be consulted and reused when authoring, referencing, or auditing cards, statuses (`Fatigue`, `Injury`), consequences, and Mini-DSL rules—never inventing parallel mock YAML schemas.
- **Core Philosophy & Narrative Tone:** Adhere to `design/philosophy/design-precepts.md`, `design/philosophy/guiding-principles.md`, `design/philosophy/campaign-dimensions.md`, and `design/philosophy/narrative-baseline.md`:
  - _Dynamic Range Across All Axes:_ Maintain full-spectrum dynamic range across tone, wonder, morality, and stakes—avoid both the **Grimdark Collapse** (reducing realism to a monotone slog of mud, rot, and infection) and the **Ubiquitous Grandeur Trap** (erasing consequence with effortless magic).
  - _Verisimilitude ≠ Tone:_ Physical research defines how the world's machinery functions, not what its emotional mood must be. Treat protagonists as competent, courageous heroes rather than fragile, bumbling victims.
  - _10x Rule of Core Complexity:_ Keep core rules minimal; place nuance on modular cards.

## 3. Core Systems Design Patterns

The central objective of CardPG systems design is that the **mechanically optimal choice aligns with the realistic choice**. Deviations from these patterns require explicit justification:

- **Defender-Centric Resolution:** The active player sets the difficulty (`Strength`/effort); the **Defender** resolves the outcome and determines consequences.
- **Simultaneity of Action:** Mechanics resolve in parallel rather than rigid "I go, then you go" initiative stacks.
- **Deck as Life (Card Economy):** Hand/deck are resources; immediate effort is paid via discards; cumulative attrition pollutes the deck with Fatigue, Wound, or Strain cards.
- **Success at a Cost:** Avoid binary pass/fail; frame outcomes around trade-offs (_"What are you willing to pay to succeed?"_).
- **Digital-First Playtesting & Physical Streamlining:** Do not prematurely block VTT-expressive mechanics on physical-tabletop ergonomics, while preserving a plausible path to physical streamlining later (identical card backs for shuffled decks; manageable tracking overhead, <3 ongoing status tokens per actor in physical play).
- **Scale-Invariance:** Core resolution (`Strength`, defensive flips, `Impact`, `Defense`, `Resilience`) functions identically across orders of magnitude and macro-scales.

## 4. Workflows, Standards & CLI Hygiene

Project scripts in `scripts/` are on `PATH` via direnv—invoke them bare (`audit-index`, `archive-source`, `audit-citations`, `bundle-topic`, `citation-trace`).

- **Design & Research Skills & Subagents:** Use the `tabletop_design`, `empirical_research`, `legacy_report_upgrade`, and `bundle_topic` skills in `design/.agent/skills/` and the research subagents in `design/.agents/agents/`.
- **Deep Reference Standards:** Consult [`design/.agent/standards/empirical_research_standards.md`](.agent/standards/empirical_research_standards.md) for literature sourcing, verisimilitude auditing, and citation sidecars, and [`design/.agent/standards/rules_authoring.md`](.agent/standards/rules_authoring.md) when editing `design/rules/*.md`.
- **Fetch-to-Sources Archival Policy:** Whenever fetching a remote paper, essay, or dataset for research, immediately archive a clean copy into `design/research/sources/` via `archive-source ingest` (check `verisimilitude-sources.yaml` / `ludology-sources.yaml` first). Never write manual notes into `design/research/sources/`.
- **Design Consistency Checks:** Before concluding changes that modify `design/rules/keyword-glossary.md` or add/remove `.citations.yaml` sidecars, run `audit-index` (or `audit-index --fix`). Also enforced by git pre-commit hooks.

## 5. Output Conventions

- Use clean Markdown tables, structured YAML card schemas, and clear mathematical formulas.
- Avoid bulky conversational transcripts; favor structured analysis and concise design summaries.
