# CardPG AI Agent Directives

These directives govern AI behavior across the `cardpg` project.

## Core Standards & Workflows

1. **Standards:** Always adhere to [.agent/standards/standards.md](file:///.agent/standards/standards.md).
2. **Empirical Research:** For literature retrieval, quantitative synthesis, and verisimilitude auditing, follow [.agent/skills/empirical_research/SKILL.md](file:///.agent/skills/empirical_research/SKILL.md).
3. **Rules & Game Design:** For game systems design, rules refactoring, adversarial analysis, and consequence design, follow [.agent/skills/tabletop_design/SKILL.md](file:///.agent/skills/tabletop_design/SKILL.md).
4. **Epistemic Integrity:** Never flip `vetted_by_human` to `true`. Always reset `vetted_by_human: false` upon substantial edits to design documents.
5. **Single-Pass File Reads (`view_file`):** `view_file` returns up to 800 lines (46 KB) when `StartLine` and `EndLine` are omitted, and nearly every markdown/code file in this repository is under 800 lines. Omit `StartLine` and `EndLine` to read files in a single tool turn rather than guessing conservative line slices (e.g., `1–100`), unless targeting a specific known line-range anchor or a large generated/vault file (`>800` lines).
