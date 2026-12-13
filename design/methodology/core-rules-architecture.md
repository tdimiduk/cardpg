# Core Rules Architecture & Authoring Boundaries

`design/rules/core.md` is intentionally kept as compact and focused as possible. Rather than explaining every tactical interaction, exception, or design justification in one document, caRdPG partitions rules across four distinct layers so the core engine stays fast to learn, symmetrical across all actors, and unambiguous at the table.

---

## 1. Scope of `core.md` (The Minimal Universal Engine)

`core.md` defines **only** the universal invariants required to run any actor in any scene:

1. **Character Zones & Card Anatomy:** The 24-card deck, hand, expended pile, persistent table area, the three [[Colors]], printed [[Cost]], and the [[Fatigue Cycle]].
2. **Card-Play Grammar:** The universal distinction between playing cards directly from hand for their raw [[Color]] values (or to pay another card's [[Cost]]) and playing a card for its keyworded rules text as a [[Stack]] (by paying its printed [[Cost]]).
3. **Facing a Challenge:** The universal resolution process: playing from hand first (clean resolution at zero flips), flipping blindly from the deck for any remaining [[Strength]], and mapping flip count to [[Consequence]] [[Severity]].
4. **Time Modes & Transitions:**
   - **[[Crisis Time]]:** Simultaneous rounds (`Plan` → `Resolve` with `Divert` → `Cleanup` to [[Hand Limit]]), entering/exiting crisis, and surprise.
   - **[[Adventuring Time]]:** Temporary challenge hands (draw up to `4` cards one at a time, with the right to bail out) and [[Task]]s.

If a rule is only needed for a specific archetype, item, monster profile, campaign structure, or tactical heuristic, it does **not** belong in `core.md`.

---

## 2. The Four-Layer Partitioning Model

| Layer                      | Location                                                        | Responsibility                                                                                                 | Examples                                                                                                                                                                                                |
| :------------------------- | :-------------------------------------------------------------- | :------------------------------------------------------------------------------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **1. Core Engine**         | `design/rules/core.md`                                          | Universal procedures and zones shared identically by all PCs, NPCs, creatures, and hazards.                    | Card plays & Stacks, hand-first challenges & deck flips → Severity, Crisis round sequence & Hand Limit, Adventuring Challenges & Tasks.                                                                 |
| **2. Modular Cards**       | `data/cards/` & `design/rules/reading-the-cards.md`             | Expressive mechanics, asymmetric profiles, and exceptions via **Specific Beats General**.                      | Armor Severity Tables & `Burden`, `Defend` / `Approach` / `Riposte` maneuvers, non-divertable finishers, `Relentless` creature traits, `Fatigue` & `Injury` status rules, `Consequence` recovery tasks. |
| **3. Rules Modules**       | `design/rules/modules/`                                         | Optional or situational procedures that plug into the core engine without adding baseline overhead.            | `Vigilance` & `Readied Cards`, `Narrative Actions`, `Snap Checks`, `Clocks & Fronts`.                                                                                                                   |
| **4. Guides & Philosophy** | `players-guide.md`, `gamemaster-guide.md`, `design/philosophy/` | Emergent strategy, GM calibration advice, and the underlying design rationale ("why the rules work this way"). | Empty-Hand Tells, probing tempo, setting situational Severity Tables, [poise-and-consequence.md](../philosophy/poise-and-consequence.md), [guiding-principles.md](../philosophy/guiding-principles.md). |

---

## 3. Authoring Discipline for Core Rules Prose

When editing `core.md` or companion rules files, apply five structural checks:

1. **Procedure Over Justification:** State _what players do_ in `core.md`; place _why the mechanic is healthy_ in `design/philosophy/` and _how to play it well_ in `players-guide.md` or `gamemaster-guide.md`.
2. **Domain-Neutral Primitives First:** Define card plays, stacks, and challenge resolution in universal language before introducing combat-specific specializations (`Attack`, `Defend`, `Divert`). Facing a cliff, a noble, or a sword strike should read seamlessly from the same core steps without forcing non-combat tasks through combat labels.
3. **Define Before Referencing:** Introduce every zone and core state (`Table`, `Expended Pile`, `Fatigue`, `Stack`) before later rules depend on it.
4. **Symmetry Through Table Cards, Not Core Exceptions:** Keep NPCs and monsters on the exact same actor loop in `core.md`. Model fragile minions, unstoppable brutes, and armored knights through their table cards (custom Severity Tables, non-divertable attacks, `Relentless` traits) rather than bifurcating PC and NPC resolution rules.
5. **Timeless Present & Active Vocabulary:** Write rules as a clean standalone text with no contrastive references to retired mechanics or legacy terminology (such as `Impact`, `Resilience` tracks, or fractional defense thresholds).
