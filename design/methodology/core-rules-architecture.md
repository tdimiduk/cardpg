# Core Rules Architecture & Authoring Boundaries

`design/rules/core-rules.md` is intentionally kept as compact and focused as possible. Rather than explaining every tactical interaction, exception, or design justification in one document, caRdPG partitions rules across four distinct layers so the core engine stays fast to learn, symmetrical across all actors, and unambiguous at the table.

---

## 1. Scope of `core-rules.md` (The Minimal Universal Engine)

`core-rules.md` defines **only** the universal invariants required to run any actor in any scene:

1. **Character Zones & Card Anatomy:** The 24-card deck, hand, expended pile, persistent table area, [[Vigilance]] pool, the three [[Colors]], printed [[Cost]], and the [[Fatigue Cycle]].
2. **Card-Play Grammar:** The universal distinction between **Spending** cards from hand (contributing raw Color numbers or paying a `Cost`, ignoring rules text) and **Playing** a card for its keyworded rules text (forming an [[Action Stack]] by paying its printed `Cost`).
3. **Facing a Challenge:** The universal resolution process: committing from hand first (clean resolution at zero flips), flipping blindly from the deck for any remaining [[Strength]], and mapping flip count to [[Consequence]] [[Severity]].
4. **Time Modes & Transitions:**
   - **[[Crisis Time]]:** Simultaneous rounds (`Plan` → `Resolve` with `Divert` → `Cleanup`), entering/exiting crisis, and surprise.
   - **[[Adventuring Time]]:** Standing [[Vigilance]], sudden hazards, [[Safe Limit]]-capped deliberate challenges (including bailing out), and [[Task]]s.

If a rule is only needed for a specific archetype, item, monster profile, campaign structure, or tactical heuristic, it does **not** belong in `core-rules.md`.

---

## 2. The Four-Layer Partitioning Model

| Layer                      | Location                                                        | Responsibility                                                                                                 | Examples                                                                                                                                                                                                |
| :------------------------- | :-------------------------------------------------------------- | :------------------------------------------------------------------------------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **1. Core Engine**         | `design/rules/core-rules.md`                                    | Universal procedures and zones shared identically by all PCs, NPCs, creatures, and hazards.                    | Hand spending vs. Action Stacks, deck flips → Severity, Crisis round sequence, Vigilance & deliberate challenges.                                                                                       |
| **2. Modular Cards**       | `data/cards/` & `design/rules/reading-the-cards.md`             | Expressive mechanics, asymmetric profiles, and exceptions via **Specific Beats General**.                      | Armor Severity Tables & `Burden`, `Divert` ratings, `Defend` / `Riposte` maneuvers, `Relentless` creature traits, `Fatigue` & `Injury` status rules, `Consequence` recovery tasks.                      |
| **3. Rules Modules**       | `design/rules/modules/`                                         | Optional or situational procedures that plug into the core engine without adding baseline overhead.            | Improvised narrative actions without a printed card, group assistance scaling, campaign/realm-scale frameworks.                                                                                         |
| **4. Guides & Philosophy** | `players-guide.md`, `gamemaster-guide.md`, `design/philosophy/` | Emergent strategy, GM calibration advice, and the underlying design rationale ("why the rules work this way"). | Empty-Hand Tells, probing tempo, setting situational Severity Tables, [poise-and-consequence.md](../philosophy/poise-and-consequence.md), [guiding-principles.md](../philosophy/guiding-principles.md). |

---

## 3. Authoring Discipline for Core Rules Prose

When editing `core-rules.md` or companion rules files, apply five structural checks:

1. **Procedure Over Justification:** State _what players do_ in `core-rules.md`; place _why the mechanic is healthy_ in `design/philosophy/` and _how to play it well_ in `players-guide.md` or `gamemaster-guide.md`.
2. **Domain-Neutral Primitives First:** Define card spending, stacks, and challenge resolution in universal language before introducing combat-specific specializations (`Attack`, `Defend`, `Divert`). Facing a cliff, a noble, or a sword strike should read seamlessly from the same core steps without forcing non-combat tasks through combat labels.
3. **Define Before Referencing:** Introduce every zone and core state (`Table`, `Fatigue`, `Vigilance`) before later rules depend on it.
4. **Symmetry Through Table Cards, Not Core Exceptions:** Keep NPCs and monsters on the exact same actor loop in `core-rules.md`. Model fragile minions, unstoppable brutes, and armored knights through their table cards (custom Severity Tables, omitted `Divert` values, `Relentless` restrictions) rather than bifurcating PC and NPC resolution rules.
5. **Timeless Present & Active Vocabulary:** Write rules as a clean standalone text with no contrastive references to retired mechanics or legacy terminology (such as `Impact`, `Resilience` tracks, or fractional defense thresholds).
