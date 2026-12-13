# Deferred Work: Defend-from-Hand + Divert

Remaining schema, engine, card-data, and playtesting items for **Defend from Hand + Divert**.

---

## 1. Card Schemas, Engine DSL & Card Data Migration

- [ ] **Armor & Equipment `defense:` → `Severity Table`:**
  - Update [`design/authoring/card-schemas-and-syntax.md`](../../../../authoring/card-schemas-and-syntax.md) to replace `defense` / `resilience` (`DefenseProfile`) with `severity_table` on `ItemCard` and `NatureCard` (already migrated in [`core/src/Core/Card.hs`](../../../../../core/src/Core/Card.hs)).
  - Assign `severity_table` entries across [`data/cards/items/`](../../../../../data/cards/items/), [`data/cards/pc/`](../../../../../data/cards/pc/), and [`data/cards/monsters/`](../../../../../data/cards/monsters/) using a small set of calibrated archetype curves (e.g., Minion/Fragile, Standard/default, Tough/Armored, Heavy/Massive) rather than a 1:1 translation of legacy `defense` values.
  - Decide whether armor `burden` (also stripped with `DefenseProfile`) returns as a field, tag, or `Passive:` rule.
  - **Legacy Baseline Reference (prior to `DefenseProfile` removal):**
    - All 30 monsters uniformly had `resilience: 2` (and all 7 PCs had `Hero` `defense: 2`, `resilience: 3`). The 19 monsters not listed below were all baseline `defense: 2`. 

    | Scope | File / Actor | Card / Item | Legacy `defense` | Legacy `burden` | Notes |
    | :---- | :----------- | :---------- | :--------------: | :-------------: | :---- |
    | **PC Armor** | `data/cards/pc/berserker.yaml` | Hide Armor | `3` | `1` | |
    | **PC Armor** | `data/cards/pc/shield-fighter.yaml` | Light Mail | `3` | `1` | |
    | **PC Armor** | `data/cards/pc/swashbuckler.yaml` | Leather Armor | `3` | `1` | |
    | **PC Armor** | `data/cards/pc/squire.yaml` | Breastplate and Mail | `5` | `2` | |
    | **Monster** | `data/cards/monsters/crystal_shard.yaml` | Crystal Shard | `4` | — | Highest legacy monster defense |
    | **Monster** | `data/cards/monsters/bear.yaml` | Bear | `3` | — | |
    | **Monster** | `data/cards/monsters/gingerbread_knight.yaml` | Gingerbread Knight | `3` | — | Deck also has 5× `tough-cookie` (Red 8) |
    | **Monster** | `data/cards/monsters/gingerbread_soldier.yaml` | Gingerbread Soldier | `3` | — | |
    | **Monster** | `data/cards/monsters/infernal_troglodyte.yaml` | Infernal Troglodyte | `3` | — | |
    | **Monster** | `data/cards/monsters/lizard_warrior.yaml` | Lizard Warrior | `3` | — | |
    | **Monster** | `data/cards/monsters/minotaur.yaml` | Minotaur | `3` | — | |
    | **Monster** | `data/cards/monsters/spark_dragon.yaml` | Spark Dragon | `3` | — | |
    | **Monster** | `data/cards/monsters/troglodyte.yaml` | Troglodyte | `3` | — | |
    | **Monster** | `data/cards/monsters/troll.yaml` | Troll | `3` | — | Deck also has `thick-hide`, `troll-healing`, passive recovery |
    | **Monster** | `data/cards/monsters/water_spirit.yaml` | Water spirit | `3` | — | |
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
