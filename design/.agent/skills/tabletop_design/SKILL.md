---
name: tabletop_design
description: >-
  Tabletop rules engineering, mechanics refactoring, systems verification, and realistic
  consequence design. Use when discussing, auditing, creating, refactoring, or writing
  game mechanics, rules modules, or consequence tables under design/.
---

# Tabletop Design & Systems Verification (`/tabletop_design`)

This skill unifies all game design, systems modeling, rules auditing, and consequence authoring for CardPG. Always-on design invariants (Living Documents, Core Design Patterns, Dynamic Range, SSOT conformance) live in [design/AGENTS.md](../../../AGENTS.md).

---

## 1. Context & References

Consult as needed for the task:

- **Core Philosophy:** [design/philosophy/design-precepts.md](../../../philosophy/design-precepts.md) (including the 10x Rule of Core Complexity)
- **Rules Authoring & Terminology:** [rules_authoring.md](../../../../.agent/standards/rules_authoring.md) when editing `design/rules/*.md` (audience boundaries, `[[Keyword]]` wikilink conventions, `cabal run tools-hs:exe:keyword-mod -- normalize-all`)
- **Authoritative Code/Data SSOTs:** [`Core.Card`](../../../../core/src/Core/Card.hs), [`Core.Rules`](../../../../core/src/Core/Rules.hs), [`data/cards/`](../../../../data/cards/), and [`design/authoring/card-schemas-and-syntax.md`](../../../authoring/card-schemas-and-syntax.md)

---

## 2. Determine Mode from Request

| Mode               | Trigger Keywords                                                                  | Behavior                                                                                                                                                                                                                                                                                           |
| :----------------- | :-------------------------------------------------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **`discuss`**      | "discuss", "explore", "what if"                                                   | Open-ended conversation. Do NOT propose file edits yet. Challenge assumptions. Ask clarifying questions. Only transition to concrete changes when user says "finalize" or "implement".                                                                                                             |
| **`audit`**        | "audit", "review", "check consistency"                                            | Cross-reference `design/rules/` against `design/philosophy/` and `design/research/`. Evaluate via the **Rules Verification Triangle** (Systems & Math, Ergonomics & Exploits, Physical Plausibility). Produce a Consistency Report.                                                                |
| **`create`**       | "new mechanic", "design", "model"                                                 | Consult `design/research/extractions/` and `design/research/synthesis/` for factual grounding and authoritative SSOT schemas. Apply Core Design Patterns. Provide 2 options with Design Notes if open-ended.                                                                                       |
| **`refactor`**     | "update", "refactor", "fix rule"                                                  | Locate the rule in `design/rules/`. Propose a targeted diff (Old → New) reconciling mechanics with design principles, SSOT schemas, or factual findings.                                                                                                                                           |
| **`write`**        | "write", "draft", "player-facing"                                                 | Draft player- or GM-facing prose. Identify tone from context. Enclose final draft in code blocks.                                                                                                                                                                                                  |
| **`consequences`** | "consequence", "injury", "trauma table", "brainstorm consequences", "add hazards" | Author high-volume, rules-independent consequence entries grounded in biomechanics/verisimilitude (avoiding card rules, deck math, or stats). Follow the 10-column schema and 1–100 calibration scales in `design/research/consequences/consequences-*.md` and run `cabal run audit-consequences`. |

If the user's intended mode is ambiguous, ask: _"What mode should I work in—discuss, audit, create, refactor, write, or consequences?"_

---

## 3. The Rules Verification Triangle & Epistemic Hygiene

Before finalizing any mechanics or rules module under `design/rules/` or `design/iteration/`, evaluate it through all three lenses:

1. **Systems & Math:** Probability curves, deck attrition rates, card economy balance, 10x Rule of Core Complexity, and SSOT schema conformance (`Core.Card`, `Core.Rules`, `data/cards/`, `design/authoring/card-schemas-and-syntax.md`).
2. **Ergonomics & Exploits:** Degenerate combos/loops (infinite draw/discard, stall tactics, action economy breaks), tracking/memory overhead, analysis-paralysis choke points, and VTT-first playability with plausible paths to physical streamlining.
3. **Physical Plausibility:** Cause-and-effect grounding against `design/research/extractions/` and `design/research/synthesis/` using the Verisimilitude Audit Rubric in `.agent/standards/empirical_research_standards.md` (flag Gross Violations; respect Casual Realism).

---

## 4. Consequence Authoring & Calibration Protocol

When working in `consequences` mode:

- **Calibration Scales & Tag Taxonomy:** Read [`design/research/consequences/consequence-database.md`](../../../research/consequences/consequence-database.md) for the canonical 1–100 Onset Impact, Terminal Impact (`1–100` or `-`), and Recovery Difficulty brackets plus Primary/Sub-Tag taxonomy, and check the target `design/research/consequences/consequences-<domain>.md` file for domain-specific calibration guides.
- **10-Column Output Format:**

```markdown
| Consequence Name     | Tags              | Likely Causes / Triggers                                    | Physiological / Factual Basis (Verisimilitude)                                                | Sensory / Narrative Description                                     | Onset Impact (1-100) | Terminal Impact (1-100) | Realistic Healing / Clearing Process                  | Recovery Difficulty (1-100) | Citations                                              |
| :------------------- | :---------------- | :---------------------------------------------------------- | :-------------------------------------------------------------------------------------------- | :------------------------------------------------------------------ | :------------------: | :---------------------: | :---------------------------------------------------- | :-------------------------: | :----------------------------------------------------- |
| **Stance Disrupted** | Physical, Balance | Quick footing adjustments, parrying heavy blow off-balance. | Loss of balance recovery requires active stabilization of core muscles to regain equilibrium. | Sudden shift of weight, arms flailing to recover center of gravity. |          5           |            -            | Catching balance, centering center of mass (seconds). |              3              | [dynamics-of-duel](../extractions/dynamics-of-duel.md) |
```

- **Validation:** After adding or updating consequences, run `cabal run audit-consequences` to validate the 10-column schema, check tags against `consequence-database.md`, and regenerate the decade-density summary table.
