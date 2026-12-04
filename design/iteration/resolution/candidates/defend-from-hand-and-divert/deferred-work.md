# Deferred Work & Rollout Checklist: Defend-from-Hand + Divert

Tracks downstream documentation, schema, card data, and mechanical polish items deferred while applying the `defend-from-hand-and-divert` updates to [`design/rules/core-rules.md`](../../../../rules/core-rules.md) and [`design/rules/keyword-glossary.md`](../../../../rules/keyword-glossary.md).

---

## 1. Companion Rules & Guides Sync

Apply the updated terminology (`[[Stack]]`, `[[Reaction]]`, `[[Approach]]`, unified `[[Challenge]]` resolution, `[[Severity Table]]`, dropping `Impact`) across the rest of `design/rules/`:

- [ ] [`design/rules/reading-the-cards.md`](../../../../rules/reading-the-cards.md) — Replace `Defend:` with `Reaction:`, document `Approach:`, update `Action Stack` → `Stack`, and update Task resolution (remove legacy `General Action` / `Defense` phrasing).
- [ ] [`design/rules/players-guide.md`](../../../../rules/players-guide.md) — Sync with `players-guide-patch.md` plus `Stack`, `Reaction`, `Approach`, and `Severity Table` wording.
- [ ] [`design/rules/gamemaster-guide.md`](../../../../rules/gamemaster-guide.md) — Sync with `gamemaster-guide-patch.md` plus `Severity Table` adjudication and `Size` baselines.
- [ ] [`design/rules/modules/`](../../../../rules/modules/) — Audit optional modules (`narrative-actions.md`, `selective-commitment.md`, `hyper-vigilance.md`, etc.) for deprecated `Action Stack`, `Impact`, `Defense`, and `General Action` references, and retire modules absorbed into core.
- [ ] [`design/rules/keyword-glossary.md`](../../../../rules/keyword-glossary.md) — Retire `Defend` / `Defends` / `Defense` / `Active Defense` aliases on `Reaction` (and `Action Stack` aliases on `Stack`) once downstream docs and card data no longer rely on them. Also add a `Size` glossary entry if it stays wikilinked in `core-rules.md`.

---

## 2. Card Schemas, Engine DSL & Card Data Migration

- [ ] **Armor & Equipment `defense:` → `Severity Table`:**
  - Replace the outdated `defense` / `resilience` `DefenseProfile` schema on `ItemCard` and `NatureCard` with Severity Tables in [`design/authoring/card-schemas-and-syntax.md`](../../../../authoring/card-schemas-and-syntax.md), [`core/src/Core/Card.hs`](../../../../../core/src/Core/Card.hs), and [`data/cards/items/`](../../../../../data/cards/items/) / [`data/cards/pc/`](../../../../../data/cards/pc/) / [`data/cards/monsters/`](../../../../../data/cards/monsters/).
- [ ] **Card Keyword Migration (`Defend:` → `Reaction:`, plus `Approach:`):**
  - Decide whether `Reaction:` and `Approach:` should be first-class parsed rule variants in [`core/src/Core/Rules.hs`](../../../../../core/src/Core/Rules.hs) and [`core/src/Core/Language.hs`](../../../../../core/src/Core/Language.hs).
  - Migrate legacy `Defend:` rules text in [`data/cards/master/`](../../../../../data/cards/master/) (`core.yaml`, `martial.yaml`, `arcane.yaml`, `monsters/*.yaml`) to `Reaction:`.
  - Author initial `Approach:` cards for Adventuring Time Deliberate Challenges.
- [ ] **Regenerate Glossary & Run Card Tests:**
  - Regenerate `core/src/Core/Glossary/Generated.hs` from `design/rules/keyword-glossary.md` and run `cabal test core` (including `GlossaryTest` and `ReadmeExamplesTest`).

---

## 3. Open Mechanical Polish Questions

- [ ] **Stack-per-Challenge Cap (`Reaction` / `Approach`):**
  - Decide whether a character may play **at most one** `[[Reaction]]` or `[[Approach]]` `[[Stack]]` per `[[Challenge]]` (leaning toward **one** for cleanliness and to prevent `Cost: 0` modifier stacking) or any number of stacks. Update `core-rules.md` §2 (_Commit from Hand_) once settled.
- [ ] **`Divert` Incoming-Threat Precondition:**
  - Currently `core-rules.md` requires facing an incoming threat to `[[Divert]]`. Diverting without an incoming challenge normally just wastes cards (since diverted cards can only be used to face challenges this round), but the precondition also blocks aborting an attack solely to avoid a defender's counter-`Reaction` (such as `Riposte`) after simultaneous reveal. Revisit in playtesting whether the precondition pulls its weight or can be dropped.
