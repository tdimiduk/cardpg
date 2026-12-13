# Deferred Work & Rollout Checklist: Defend-from-Hand + Divert

Tracks remaining downstream documentation, schema, card data, and mechanical polish items after applying **Defend from Hand + Divert** to [`design/rules/core.md`](../../../../rules/core.md) and [`design/rules/keyword-glossary.md`](../../../../rules/keyword-glossary.md).

---

## 1. Companion Rules & Guides Sync

- [ ] [`design/rules/players-guide.md`](../../../../rules/players-guide.md) — Apply remaining Crisis Time `Divert` & hidden-hand bluffing updates from [`players-guide-patch.md`](players-guide-patch.md).
- [ ] [`design/rules/gamemaster-guide.md`](../../../../rules/gamemaster-guide.md) — Apply remaining `Relentless` brute / `Divert` NPC tactics from [`gamemaster-guide-patch.md`](gamemaster-guide-patch.md).
- [ ] [`design/rules/reading-the-cards.md`](../../../../rules/reading-the-cards.md) — Optional example polish from [`reading-the-cards-patch.md`](reading-the-cards-patch.md) and align `Action Stack` → `Stack` wording.
- [ ] [`design/rules/modules/`](../../../../rules/modules/) — Audit remaining modules (`narrative-actions.md`, `clocks-and-fronts.md`, `snap-check.md`, `vigilance/`) for any lingering `Action Stack`, `Impact`, `Defense`, or `General Action` references.
- [ ] [`design/rules/keyword-glossary.md`](../../../../rules/keyword-glossary.md) — Decide whether to add `Relentless` ([`keyword-glossary-patch.md`](keyword-glossary-patch.md)) and whether to retire legacy aliases (`Defense`, `Active Defense`, `Reaction`, `Action Stack`) once card data is migrated.

---

## 2. Card Schemas, Engine DSL & Card Data Migration

- [ ] **Armor & Equipment `defense:` → `Severity Table`:**
  - Replace the outdated `defense` / `resilience` `DefenseProfile` schema on `ItemCard` and `NatureCard` with Severity Tables in [`design/authoring/card-schemas-and-syntax.md`](../../../../authoring/card-schemas-and-syntax.md), [`core/src/Core/Card.hs`](../../../../../core/src/Core/Card.hs), and [`data/cards/items/`](../../../../../data/cards/items/) / [`data/cards/pc/`](../../../../../data/cards/pc/) / [`data/cards/monsters/`](../../../../../data/cards/monsters/).
- [ ] **Card Keyword & `Approach:` Authoring:**
  - Decide whether `Approach:` should be a first-class parsed rule variant in [`core/src/Core/Rules.hs`](../../../../../core/src/Core/Rules.hs) and [`core/src/Core/Language.hs`](../../../../../core/src/Core/Language.hs).
  - Author initial `Approach:` cards for Adventuring Time Challenges and audit existing `Defend:` cards for `0`-flip / cross-Color wording.
- [ ] **Regenerate Glossary & Run Card Tests:**
  - Regenerate `core/src/Core/Glossary/Generated.hs` from `design/rules/keyword-glossary.md` and run `cabal test core` (including `GlossaryTest` and `ReadmeExamplesTest`).

---

## 3. Open Mechanical Polish Questions

- [ ] **`Divert` Incoming-Threat Precondition:**
  - Currently `core.md` requires facing an incoming threat to `[[Divert]]`. Diverting without an incoming challenge normally just wastes cards (since diverted cards can only be used to face challenges this round), but the precondition also blocks aborting an attack solely to avoid a defender's counter-`Defend` (such as `Riposte`) after simultaneous reveal. Revisit in playtesting whether the precondition pulls its weight or can be dropped.
- [ ] **Group Challenges & Helping Scaling:**
  - Settle how allies contribute to Adventuring [[Challenges]] across different fictional setups (pooled draws, single-card assist, shared flips on labor, or spotter stretching the [[Severity Table]]).
