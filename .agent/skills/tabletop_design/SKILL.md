---
name: tabletop_design
description: Tabletop rules engineering, mechanics refactoring, systems verification, and realistic consequence design.
---

# Tabletop Design & Systems Verification (`/tabletop_design`)

This skill unifies all game design, systems modeling, rules auditing, and consequence authoring for CardPG.

---

## 1. Context & Standards

Before executing, load the core standards and design precepts:

- `view_file <workspace_root>/.agent/standards/standards.md`
- `view_file <workspace_root>/.agent/standards/systems_design_standards.md`
- `design/philosophy/design-precepts.md`
- Check `design/index.yaml` for matching domain context.
- **Authoritative Code/Data SSOTs:** When authoring, referencing, or auditing cards, statuses (`Fatigue`, `Injury`), consequences, or Mini-DSL rules, consult [`Core.Card`](file:///home/tdimiduk/cardpg/cardpg/core/src/Core/Card.hs), [`Core.Rules`](file:///home/tdimiduk/cardpg/cardpg/core/src/Core/Rules.hs), [`data/cards/`](file:///home/tdimiduk/cardpg/cardpg/data/cards/), and [`design/authoring/card-schemas-and-syntax.md`](file:///home/tdimiduk/cardpg/cardpg/design/authoring/card-schemas-and-syntax.md). Never invent parallel mock YAML schemas.

### Core Design Patterns

- **Defender-Centric Resolution:** Active targets resolve outcomes and determine consequences.
- **Simultaneity of Action:** Multi-party resolution in parallel in Crisis Time without rigid initiative stacks.
- **Deck as Life:** Resource costs paid via hand discards; cumulative wear/trauma paid via Fatigue, Wound, or Strain cards in deck.
- **Success at a Cost:** Avoid binary pass/fail outcomes; focus on trade-offs and partial successes.
- **Digital-First & Physical Streamlining:** Playtesting occurs primarily in the custom VTT. Physical tabletop ergonomics is a "nice to have" rather than a hard blocker during active exploration. Build rich mechanics in the VTT first with clear paths to physical streamlining later. Shuffled decks require identical card backs. Avoid analysis paralysis.
- **10x Rule of Core Complexity:** Keep core rules minimal; place expressive nuance on modular cards.
- **Scale-Invariance:** Core resolution procedures function identically from single to triple digits.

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

### Epistemic & Index Synchronization Rule (All Modes)

- **Human Vetting Reset:** Whenever substantial edits are made to any document under `design/`, reset `vetted_by_human: false` in its YAML frontmatter and summarize changes in `vetting_notes`. Never set `vetted_by_human: true`.
- **Index Sync:** If execution creates, renames, archives, or deletes files under `design/`, run `cabal run tools-hs:exe:audit-index -- --fix` (or `./scripts/audit-index --fix`) to synchronize `index.yaml` registries and epistemic frontmatter.

---

## 4. Consequence Authoring & Calibration Protocol

When working in `consequences` mode:

### Calibration Scales

Refer to `design/research/consequences/consequence-database.md` for the central taxonomy (Primary Categories + Anatomy/Status Sub-Tags) and to each `consequences-<domain>.md` file for domain-specific calibration guides.

#### Onset Impact (1–100) — Severity when it occurs:

- **1–10 (Minor):** Mild distraction, minor stance shift, temporary disorientation (e.g., Stumbled, Winded, Dust in Eyes).
- **11–30 (Moderate):** Partial impairment of a limb or sensory organ, noticeable pain, minor bleeding (e.g., Sprained Wrist, Shallow Laceration, Ringing Ears).
- **31–60 (Severe):** Full impairment/loss of use of a limb/eye, simple bone fracture, heavy blood loss, concussion (e.g., Broken Arm, Deep Puncture Wound, Severe Concussion).
- **61–90 (Critical):** Life-threatening trauma, internal organ damage, severe shock, unconsciousness (e.g., Ruptured Spleen, Sucking Chest Wound, Compound Leg Fracture).
- **91–100 (Fatal):** Instant death or permanent total incapacitation (e.g., Decapitation, Crushed Windpipe).

#### Terminal Impact (1–100 or `-`) — Peak escalation if left untreated:

- **`-` (No Escalation):** Does not escalate over time; peak severity remains at Onset Impact.
- **1–10 (Minor):** Resolves or remains minor; no progressive threat.
- **11–30 (Moderate):** Escalates to moderate distraction, minor secondary issues, or slight localized wear.
- **31–60 (Severe):** Escalates to severe structural impairment, localized necrosis, or severe non-fatal systemic illness if neglected.
- **61–90 (Critical):** Progresses to critical status, severe shock, massive infection, or major asset loss.
- **91–100 (Fatal):** Guaranteed death or total asset destruction if untreated (e.g., systemic sepsis, peritonitis, complete supply washout).

#### Recovery Difficulty (1–100) — Care, time, and resources needed to clear:

- **1–10 (Trivial):** Resolves naturally in seconds/minutes with deep breaths or minor adjustments (e.g., Catching Breath, Blinking out Dust).
- **11–30 (Minor):** Resolves in hours to 1 week with basic field care, bandages, sleep, or simple tool repairs (e.g., Shallow Cut, Muscle Strain).
- **31–60 (Moderate):** Resolves in 1 week to 2 months; requires clinical attention (stitches, splints, casting), specialized craft tools, or veterinary care (e.g., Simple Fracture, Deep Stitched Wound).
- **61–90 (Major):** Resolves in 2 months to 1 year; requires surgical intervention, rare antidotes, or long-term convalescence (e.g., Shattered Joint, Gut Wound, Neurotoxin).
- **91–100 (Permanent):** Permanent, irreversible tissue loss, destruction of legendary assets, or requires major quest/miraculous intervention (e.g., Amputated Limb, Severe Brain Damage).

### 10-Column Output Format

```markdown
| Consequence Name     | Tags              | Likely Causes / Triggers                                    | Physiological / Factual Basis (Verisimilitude)                                                | Sensory / Narrative Description                                     | Onset Impact (1-100) | Terminal Impact (1-100) | Realistic Healing / Clearing Process                  | Recovery Difficulty (1-100) | Citations                                                                                               |
| :------------------- | :---------------- | :---------------------------------------------------------- | :-------------------------------------------------------------------------------------------- | :------------------------------------------------------------------ | :------------------: | :---------------------: | :---------------------------------------------------- | :-------------------------: | :------------------------------------------------------------------------------------------------------ |
| **Stance Disrupted** | Physical, Balance | Quick footing adjustments, parrying heavy blow off-balance. | Loss of balance recovery requires active stabilization of core muscles to regain equilibrium. | Sudden shift of weight, arms flailing to recover center of gravity. |          5           |            -            | Catching balance, centering center of mass (seconds). |              3              | [dynamics-of-duel](file:///home/tdimiduk/cardpg/cardpg/design/research/extractions/dynamics-of-duel.md) |
```

### Consequence Registration & Audit Tooling

After adding or updating consequences:

1. **Tag & Schema Validation:** Run `cabal run audit-consequences` to:
   - Validate that all consequence rows conform to the 10-column schema.
   - Verify that all tags match the canonical tag taxonomy defined in `design/research/consequences/consequence-database.md`.
   - Recalculate and auto-inject the updated decade-density summary table back into the database hub file.
2. **Index Sync:** Run `cabal run tools-hs:exe:audit-index -- --fix` (or `./scripts/audit-index --fix`) if any new files were created.
