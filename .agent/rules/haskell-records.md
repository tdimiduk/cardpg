---
trigger: glob
globs: "**/*.hs, **/*.cabal"
description: "Haskell record construction, schema evolution, OverloadedRecordDot, and DuplicateRecordFields rules."
---

# Haskell Record Construction & Schema Evolution

When editing Haskell data models (`core/`, `client/`, `server/`, `tools-hs/`), protect against schema drift, silent field transposition, and fragile builds:

- **Always use named record construction or smart constructors:** For any data type with $\ge 3$ fields or multiple optional/primitive fields (such as `CoreCard`, `ItemCard`, `NatureCard`, `TalentCard`, `ConsequenceCard`, `MasterCard`), use named record syntax (`ItemCard { name = ..., ... }`) or smart helper constructors (`emptyItemCard`, `emptyCoreCard`).
- **Never use positional construction for Card records:** Positional construction (e.g. `ItemCard a b c d e f g h i j k l`) bypasses GHC's missing-field protections, easily transposes adjacent `Maybe` fields of identical type (e.g., `defense`, `resilience`, `burden`), and breaks unnecessarily whenever fields are added or reordered.
- **Record access & updates (`[GHC-99339]`):** Use `OverloadedRecordDot` (`r.field`) for reads and `OverloadedLabels` (`r & #field .~ val` via `Data.Generics.Labels ()`) for updates instead of `r { field = val }`, which fails with `[GHC-99339] Ambiguous record update` on shared field names.
- **Chained dot selectors (`[GHC-39999]`):** Prefer inline chained dots (`c.content.stats`, `[getStat col c.content.stats | c <- cards]`, or `(.content.stats)`) for one-off accesses, or extract a top-level helper with an explicit type signature if the lookup is reused. Avoid unannotated local `let`/`where` functions that chain 2+ dot selectors on an untyped parameter (`let f c = ... c.a.b`), as `let`-generalization fails to infer the intermediate `HasField` type.
- **Sum type constructor field divergence (`[GHC-91827]`):** GHC's `DuplicateRecordFields` does not permit multiple constructors of the _same_ sum type to share a field name with divergent types (e.g. `LogDefense.challengeId :: ChallengeId` vs. `LogConsequence.challengeId :: Maybe ChallengeId`). When constructor schemas diverge in field types, use dedicated payload record types for the constructors or distinct field names rather than placing divergent fields directly on sum type constructors.
