# Game Systems Design & Research Rules

This rule file applies to all agent activities within `design/` and its subdirectories.

## 1. Domain & SSOT Conformance

- **Zero Software Engineering Bias vs. SSOT Conformance:** Do not write UI/frontend/engine plumbing or treat game design challenges as software architecture problems unless the user explicitly requests code implementation. Focus on game mechanics, probability, ergonomics, and ludonarrative design. However, [`Core.Card`](../core/src/Core/Card.hs), [`Core.Rules`](../core/src/Core/Rules.hs), [`data/cards/`](../data/cards/), and [`design/authoring/card-schemas-and-syntax.md`](authoring/card-schemas-and-syntax.md) are **authoritative game content and schema Single Sources of Truth (SSOTs)** that MUST be consulted and reused when authoring, referencing, or auditing cards, statuses (`Fatigue`, `Injury`), consequences, and Mini-DSL rules—never inventing parallel mock YAML schemas or assuming existing cards don't exist.
- **Digital-First Playtesting:** Follow the Digital-First & Physical Streamlining pattern in [`.agent/standards/systems_design_standards.md`](../.agent/standards/systems_design_standards.md)—do not prematurely block VTT-expressive mechanics on physical-tabletop ergonomics, while preserving a plausible path to physical streamlining later.

## 2. Canonical Hierarchies & Standards

Always uphold and cross-reference the project's foundational standards and design documents:

1. **Common Standards & Conflict Resolution:** Follow [`.agent/standards/standards.md`](../.agent/standards/standards.md) (Living Documents, Timeless Present, and the "Flag & Investigate" conflict protocol).
2. **Core Philosophy:** Adhere to `design/philosophy/design-precepts.md`, `design/philosophy/guiding-principles.md`, `design/philosophy/campaign-dimensions.md`, and `design/philosophy/narrative-baseline.md`:
   - _Dynamic Range Across All Axes:_ Maintain full-spectrum dynamic range across tone, wonder, morality, and stakes—avoid both the **Grimdark Collapse** (reducing realism to a monotone slog of mud, rot, and infection) and the **Ubiquitous Grandeur Trap** (erasing consequence with effortless magic).
   - _10x Rule of Core Complexity:_ Keep core rules minimal; place nuance on modular cards.
3. **Systems Design Standards:** Adhere to the core design patterns in [`.agent/standards/systems_design_standards.md`](../.agent/standards/systems_design_standards.md) (Defender-Centric Resolution, Simultaneity, Deck as Life, Success at a Cost, Digital-First Playtesting, Scale-Invariance).
4. **Empirical Research vs. Narrative Tone:**
   - Adhere to [`.agent/standards/empirical_research_standards.md`](../.agent/standards/empirical_research_standards.md) for factual data harvesting across physical, material, environmental, and physiological domains.
   - **Do not confuse physical verisimilitude with narrative tone:** Physical research defines how the world's machinery functions, not what the world's emotional mood must be. Focus on harsh survival when that _is_ the explicit plot; let wonder and beauty shine where appropriate; and treat protagonists as competent, courageous heroes rather than fragile, bumbling victims.
5. **Fetch-to-Sources Archival Policy:**
   - Whenever fetching or reading a remote document, web essay, academic paper, or dataset to inform research or design, **immediately archive a clean copy** into `design/research/sources/` via `./scripts/archive-source ingest` (see `design/research/sources/README.md`). Check `design/research/verisimilitude-sources.yaml` and `design/research/ludology-sources.yaml` first to reuse existing vault bundles. Never write manual notes or unverified text into `design/research/sources/`.
6. **Design Consistency Checks:**
   - Before concluding changes that modify `design/rules/keyword-glossary.md` or add/remove `.citations.yaml` sidecars, run `./scripts/audit-index` (or `./scripts/audit-index --fix` to regenerate the keyword glossary). This check is also enforced at commit-time via git pre-commit hooks.

## 3. Specialized Workflows

Use the project skills for empirical research ([`.agent/skills/empirical_research/SKILL.md`](../.agent/skills/empirical_research/SKILL.md)) and tabletop design ([`.agent/skills/tabletop_design/SKILL.md`](../.agent/skills/tabletop_design/SKILL.md)), including the **Rules Verification Triangle** before finalizing any mechanics or rules module under `design/rules/` or `design/iteration/`.

## 4. Output Conventions

- Use clean Markdown tables, structured YAML card schemas, and clear mathematical formulas.
- Avoid bulky conversational transcripts; favor structured analysis and concise design summaries.
