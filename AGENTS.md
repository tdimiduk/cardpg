# CardPG AI Agent Directives

These directives govern AI behavior across the `cardpg` project.

## 1. General Workflow

- **Design Sessions:** If working on `design/` files from the repo root, read [design/AGENTS.md](design/AGENTS.md) first.
- **Single-Pass File Reads (`read_file`):** `read_file` returns up to 800 lines (46 KB) when `StartLine` and `EndLine` are omitted, and nearly every markdown/code file in this repository is under 800 lines. Omit `StartLine` and `EndLine` to read files in a single tool turn rather than guessing conservative line slices (e.g., `1–100`), unless targeting a specific known line-range anchor or a large generated/vault file (`>800` lines).

## 2. Haskell & Compiler Hygiene

- **No Lazy Warning Suppressions:** All local packages build with `-Wall -Widentities -Werror -Wwarn=deprecations`. Do not silence compiler or HLint warnings by adding `{-# OPTIONS_GHC -Wno-... #-}` / `{- HLINT ignore ... -}` pragmas unless there is a documented, unavoidable reason (e.g. QuickCheck orphan instances in test files).
- **Prefer Exhaustive Matches Over Catch-Alls:** Never satisfy `-Wincomplete-patterns` on a domain sum type by adding a `_ ->` catch-all branch. Match all constructors explicitly so future additions to the type are caught at compile time.
- **Avoid Partial Functions & Escape Hatches:** Do not introduce `undefined`, `error`, `fromJust`, `head`/`tail`, `unsafePerformIO`, or silent `Left _ ->` error swallowing in library/application code. Run `scripts/audit-ai-patterns` periodically (or with `--diff HEAD~N`) to check for regressions.
