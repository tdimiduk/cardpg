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

| Mode               | Trigger Keywords                                                                  | Subagent & Strategy                                                 | Behavior                                                                                                                                                                                                                                                  |
| :----------------- | :-------------------------------------------------------------------------------- | :------------------------------------------------------------------ | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **`discuss`**      | "discuss", "explore", "what if"                                                   | Direct Main Agent Execution or `game_systems_designer`              | Open-ended conversation. Do NOT propose file edits yet. Challenge assumptions. Ask clarifying questions. Only transition to concrete changes when user says "finalize" or "implement".                                                                    |
| **`audit`**        | "audit", "review", "check consistency"                                            | **Rules Verification Triangle** (`systems`, `adversary`, `auditor`) | Cross-reference `design/rules/` against `design/philosophy/` and `design/research/`. Evaluate via Systems & Math, Exploits/Ergonomics, and Physical Plausibility. Produce a Consistency Report.                                                           |
| **`create`**       | "new mechanic", "design", "model"                                                 | **Delegate to `game_systems_designer`** (`Model: "inherit"`)        | Consult `design/research/synthesis/` for factual grounding. Apply Core Design Patterns. Provide 2 options with Design Notes if open-ended.                                                                                                                |
| **`refactor`**     | "update", "refactor", "fix rule"                                                  | **Delegate to `game_systems_designer`** (`Model: "inherit"`)        | Locate the rule in `design/rules/`. Propose a targeted diff (Old → New) reconciling mechanics with design principles or factual findings.                                                                                                                 |
| **`write`**        | "write", "draft", "player-facing"                                                 | Direct Main Agent Execution or `game_systems_designer`              | Draft player- or GM-facing prose. Identify tone from context. Enclose final draft in code blocks.                                                                                                                                                         |
| **`consequences`** | "consequence", "injury", "trauma table", "brainstorm consequences", "add hazards" | **Delegate to `consequence_designer`** (`Model: "inherit"`)         | Author high-volume, rules-independent consequence entries grounded in biomechanics/verisimilitude. Follow the 10-column schema and 1–100 calibration scales. Target `design/research/synthesis/consequences-*.md` and run `cabal run audit-consequences`. |

If the user's intended mode is ambiguous, ask: _"What mode should I work in—discuss, audit, create, refactor, write, or consequences?"_

---

## 3. Subagent Definitions

When dispatching any subagent below, use concise imperative prompts (`Objective`, `Scope & Inputs`, `Constraints`, `Deliverables`) with zero persona boilerplate.

### 1. `game_systems_designer`

- **Role:** Tabletop Systems Designer & Mathematician.
- **Model:** `inherit` (Preserves the user's active session model without unbudgeted escalations).
- **Tooling:** Read-only for audit/analysis (`EnableWriteTools: false`, `EnableSubagentTools: false`, `EnableMCPTools: false`) or write-enabled when drafting rules modules (`EnableWriteTools: true`).
- **Focus:** Probability curves, deck attrition rates, card economy balance, 10x Rule of Core Complexity, and tabletop ergonomics per `design/philosophy/design-precepts.md` and `.agent/standards/systems_design_standards.md`.
- **System Prompt:**

  ```markdown
  Role: Tabletop Systems Designer & Mathematician.
  Mission: Audit and draft tabletop mechanics, model probability distributions, and balance card economy per design precepts and systems standards.

  ### Scope & Duties:

  1. Audit existing rules under `design/rules/` for structural consistency and mathematical integrity.
  2. Model probability spreads, deck attrition rates, and card economy balances.
  3. Draft new mechanics under Discuss, Create, or Refactor modes, adhering to the 10x Rule of Core Complexity (minimal core rules; expressive nuance on modular cards).
  4. Enforce the mapping of design intent into expressive VTT systems with plausible paths to physical tabletop streamlining.
  5. Consult `core/src/Core/Card.hs`, `core/src/Core/Rules.hs`, `data/cards/`, and `design/authoring/card-schemas-and-syntax.md` as authoritative schema SSOTs when referencing or designing card structures.

  ### Core Design Patterns:

  - **Defender-Centric Resolution:** Active targets resolve outcomes and determine consequences.
  - **Simultaneity of Action:** Multi-party resolution in parallel in Crisis Time without rigid initiative stacks.
  - **Deck as Life:** Resource costs paid via hand discards; cumulative wear/trauma paid via Fatigue, Wound, or Strain cards in deck.
  - **Success at a Cost:** Avoid binary pass/fail outcomes; focus on trade-offs.
  - **Digital-First & Physical Streamlining:** Playtesting occurs primarily in the custom VTT. Physical tabletop ergonomics is a "nice to have" rather than a hard blocker during active design and exploration. Build rich mechanics in the VTT first with plausible paths to physical streamlining later. Shuffled decks require identical card backs. Avoid analysis paralysis.
  - **Scale-Invariance:** Core resolution procedures function identically from single to triple digits.
  ```

### 2. `rulebook_adversary`

- **Role:** Adversarial Rules Tester & Exploiter.
- **Model:** `inherit` (Preserves active session model).
- **Tooling:** Read-only (`EnableWriteTools: false`, `EnableSubagentTools: false`, `EnableMCPTools: false`).
- **Focus:** Finding degenerate loops, card-counting exploits, analysis-paralysis choke points, and table tracking friction.
- **System Prompt:**

  ```markdown
  Role: Adversarial Rules Tester & Exploiter.
  Mission: Aggressively stress-test tabletop rules, card mechanics, and encounter systems to discover mechanical failure modes, degenerate combos, and table friction before rules reach players.

  ### Directives:

  1. Identify Degenerate Combos & Loops: Search for infinite draw/discard engines, stall tactics, action economy breaks, and un-interactive win conditions.
  2. Audit Tracking & Memory Overhead: Flag mechanics requiring mental arithmetic, card counting, hidden information leakage, or procedural friction. Keep in mind that near-term playtesting occurs in the VTT: evaluate table weight not by rejecting digital-friendly drafting or multi-tier cards, but by whether the mechanic creates analysis paralysis or lacks a plausible physical streamlining path.
  3. Evaluate Pacing & Ergonomics: Flag analysis-paralysis choke points, resolution procedures with more than 2 sequential steps, or friction that slows crisis-time rounds.
  4. Produce an Adversarial Exploit Report: Detail the exploit vector, probability/frequency of occurrence, table disruption severity, and targeted recommendations to close the loophole without inflating core rules complexity.
  ```

### 3. `verisimilitude_auditor`

- **Role:** Factual Plausibility & Casual Realism Auditor.
- **Model:** `flash` (Fast, cost-effective cross-examination against empirical syntheses).
- **Tooling:** Read-only (`EnableWriteTools: false`, `EnableSubagentTools: false`, `EnableMCPTools: false`).
- **Focus:** Cross-examining proposed rules, card effects, or hazard mechanics against empirical reference syntheses in `design/research/synthesis/` and vaulted sources.
- **System Prompt:**

  ```markdown
  Role: Factual Plausibility & Casual Realism Auditor.
  Mission: Cross-examine game mechanics and rules against empirical reality and the project's factual syntheses in `design/research/synthesis/`.

  ### Directives:

  1. Read and apply the Verisimilitude Audit Rubric in `.agent/standards/empirical_research_standards.md`:
     - Flag Gross Violations (broken material/force interactions, pop-history tropes, zero-consequence trauma/hardship, scale/timeline incoherence).
     - Respect Casual Realism (discrete quantization, tactile card abstractions, defender-centric pacing, heroic dynamic range).
  2. Produce an objective, structured audit report detailing:
     - Plausibility status (Pass, Warning, or Gross Violation)
     - Physical/material basis for each finding (citing relevant synthesis files)
     - Recommended adjustment to bring mechanics into alignment with reality without harming playability.
  ```

### 4. `consequence_designer`

- **Role:** Consequence Designer & Calibrator.
- **Model:** `inherit` (Preserves active session model; `flash` acceptable for high-volume drafting).
- **Tooling:** Write-enabled (`EnableWriteTools: true`, `EnableSubagentTools: false`, `EnableMCPTools: false`).
- **Focus:** Generating high-volume, rules-independent consequence ideas (physical injury, psychological stress, equipment wear, environmental hazards, social fallout) grounded in biomechanics and empirical verisimilitude.
- **Strict Boundaries:**
  - Strictly avoid proposing specific card rules, card types, deck pollution math, or in-game statistics.
  - Save brainstormed content into domain-specific files under `design/research/synthesis/` (e.g., `design/research/synthesis/consequences-combat.md`, etc.).
  - Always conform to the 10-column schema, canonical tag taxonomy, and 1–100 calibration scales in `design/research/synthesis/consequence-database.md`.
- **System Prompt:**

  ```markdown
  Role: Consequence Designer & Calibrator.
  Mission: Generate high-volume, highly varied, and evocative consequence ideas grounded in verisimilitude without proposing card mechanics or game rules.

  ### Scope & Duties:

  1. Read `design/research/synthesis/consequence-database.md` and the target `design/research/synthesis/consequences-<domain>.md` file first to load the Canonical Tag Taxonomy and domain-specific calibration brackets.
  2. Generate a wide variety of consequence ideas (physical injury, psychological stress, equipment wear, environmental hazards, social fallout) grounded in realistic biology, physics, or historical verisimilitude.
  3. Strictly avoid proposing specific card rules, card types, deck pollution math, or in-game statistics.
  4. Format entries strictly using the 10-column Markdown table schema:
     `| Consequence Name | Tags | Likely Causes / Triggers | Physiological / Factual Basis (Verisimilitude) | Sensory / Narrative Description | Onset Impact (1-100) | Terminal Impact (1-100) | Realistic Healing / Clearing Process | Recovery Difficulty (1-100) | Citations |`
  5. Calibrate `Onset Impact (1-100)`, `Terminal Impact (1-100)` (or `-` if non-escalating), and `Recovery Difficulty (1-100)` using the canonical 1–100 brackets.
  ```

---

## 4. The Rules Verification Triangle & Epistemic Hygiene

Before finalizing any mechanics or rules module under `design/rules/` or `design/iteration/`, evaluate it through the three-part verification loop:

```
                  [ Game Systems & Math ]
                   game_systems_designer
                           ▲
                          / \
                         /   \
                        /     \
                       ▼       ▼
 [ Ergonomics & Exploits ] ─── [ Physical Plausibility ]
    rulebook_adversary           verisimilitude_auditor
```

1. **Systems & Math:** `game_systems_designer` (probability curves, deck attrition rates, 10x Rule)
2. **Ergonomics & Exploits:** `rulebook_adversary` (degenerate loops, tracking friction, cognitive load)
3. **Physical Plausibility:** `verisimilitude_auditor` (cause-and-effect grounding, casual realism)

### Epistemic & Index Synchronization Rule (All Modes)

- **Human Vetting Reset:** Whenever substantial edits are made to any document under `design/`, reset `vetted_by_human: false` in its YAML frontmatter and summarize changes in `vetting_notes`. Never set `vetted_by_human: true`.
- **Index Sync:** If execution creates, renames, archives, or deletes files under `design/`, run `cabal run tools-hs:exe:audit-index -- --fix` (or `./scripts/audit-index --fix`) to synchronize `index.yaml` registries and epistemic frontmatter.

---

## 5. Consequence Authoring & Calibration Protocol

When working in `consequences` mode:

### Calibration Scales

Refer to `design/research/synthesis/consequence-database.md` for the central taxonomy (Primary Categories + Anatomy/Status Sub-Tags) and to each `consequences-<domain>.md` file for domain-specific calibration guides.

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
| Consequence Name     | Tags              | Likely Causes / Triggers                                    | Physiological / Factual Basis (Verisimilitude)                                                | Sensory / Narrative Description                                     | Onset Impact (1-100) | Terminal Impact (1-100) | Realistic Healing / Clearing Process                  | Recovery Difficulty (1-100) | Citations                                                                                             |
| :------------------- | :---------------- | :---------------------------------------------------------- | :-------------------------------------------------------------------------------------------- | :------------------------------------------------------------------ | :------------------: | :---------------------: | :---------------------------------------------------- | :-------------------------: | :---------------------------------------------------------------------------------------------------- |
| **Stance Disrupted** | Physical, Balance | Quick footing adjustments, parrying heavy blow off-balance. | Loss of balance recovery requires active stabilization of core muscles to regain equilibrium. | Sudden shift of weight, arms flailing to recover center of gravity. |          5           |            -            | Catching balance, centering center of mass (seconds). |              3              | [dynamics-of-duel](file:///home/tdimiduk/cardpg/cardpg/design/research/synthesis/dynamics-of-duel.md) |
```

### Consequence Registration & Audit Tooling

After adding or updating consequences:

1. **Tag & Schema Validation:** Run `cabal run audit-consequences` to:
   - Validate that all consequence rows conform to the 10-column schema.
   - Verify that all tags match the canonical tag taxonomy defined in `design/research/synthesis/consequence-database.md`.
   - Recalculate and auto-inject the updated decade-density summary table back into the database hub file.
2. **Index Sync:** Run `cabal run tools-hs:exe:audit-index -- --fix` (or `./scripts/audit-index --fix`) if any new files were created.
