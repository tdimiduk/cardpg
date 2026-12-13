# Deferred Work: Defend-from-Hand + Divert

Remaining schema, engine, card-data, and playtesting items for **Defend from Hand + Divert**.

---

## 1. Card Schemas, Engine DSL & Card Data Migration

- [ ] **Armor & Equipment `defense:` → `Severity Table`:**
  - Replace the `defense` / `resilience` `DefenseProfile` schema on `ItemCard` and `NatureCard` with Severity Tables in [`design/authoring/card-schemas-and-syntax.md`](../../../../authoring/card-schemas-and-syntax.md), [`core/src/Core/Card.hs`](../../../../../core/src/Core/Card.hs), and [`data/cards/items/`](../../../../../data/cards/items/) / [`data/cards/pc/`](../../../../../data/cards/pc/) / [`data/cards/monsters/`](../../../../../data/cards/monsters/).
- [ ] **Card Keyword & `Approach:` Authoring:**
  - Decide whether `Approach:` should be a first-class parsed rule variant in [`core/src/Core/Rules.hs`](../../../../../core/src/Core/Rules.hs) and [`core/src/Core/Language.hs`](../../../../../core/src/Core/Language.hs).
  - Author initial `Approach:` cards for Adventuring Time Challenges and audit existing `Defend:` cards for `0`-flip / cross-Color wording.
- [ ] **Retire Legacy Glossary Aliases & Run Card Tests:**
  - Once card data is migrated, decide whether to retire legacy aliases (`Defense`, `Active Defense`, `Reaction`, `Action Stack`) in [`design/rules/keyword-glossary.md`](../../../../rules/keyword-glossary.md), sync `core/src/Core/Glossary/Generated.hs` via `audit-index --fix`, and run `cabal test core` (including `GlossaryTest` and `ReadmeExamplesTest`).

---

## 2. Open Mechanical Polish Questions

- [ ] **`Divert` Incoming-Threat Precondition:**
  - `core.md` requires facing an incoming threat to `[[Divert]]`. Diverting without an incoming challenge normally just wastes cards (since diverted cards can only be used to face challenges this round), but the precondition also blocks aborting an attack solely to avoid a defender's counter-`Defend` (such as a riposte) after simultaneous reveal. Revisit in playtesting whether the precondition pulls its weight or can be dropped.
- [ ] **Group Challenges & Helping Scaling:**
  - Settle how allies contribute to Adventuring [[Challenges]] across different fictional setups (pooled draws, single-card assist, shared flips on labor, or spotter stretching the [[Severity Table]]).
