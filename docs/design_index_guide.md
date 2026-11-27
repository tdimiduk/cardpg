# Design Index Maintenance Guide

This document outlines the step-by-step instructions to synchronize the systems design registry (`design/index.yaml`) and its sub-indexes with the physical files in your filesystem.

### Index Architecture

The design registry is split hierarchically:

1.  **[`design/index.yaml`](file:///home/tdimiduk/cardpg/design/index.yaml)**: The root index containing game system rules, guidelines, philosophies, VTT registries, and pointers to sub-indexes.
2.  **[`design/iteration/index.yaml`](file:///home/tdimiduk/cardpg/design/iteration/index.yaml)**: The sub-index for active design explorations, mechanical constraints, proposals, and ideation sketches.
3.  **[`design/research/index.yaml`](file:///home/tdimiduk/cardpg/design/research/index.yaml)**: The sub-index mapping empirical research reports, verisimilitude sources, and research syntheses.
4.  **[`design/archive/index.yaml`](file:///home/tdimiduk/cardpg/design/archive/index.yaml)**: The sub-index preserving archived playtest content, legacy spreadsheets, and superseded research.

The audit script recursively parses the root index and all declared sub-indexes.

---

---

### 1. Automated Sync (`--fix`)

The easiest way to synchronize unindexed markdown files is using the `--fix` flag:

```bash
cabal run tools-hs:exe:audit-index -- --fix
# or if built in your environment:
audit-index --fix
```

This command will:

1. Detect unindexed `.md` files in `design/`.
2. Automatically derive the document's title, purpose, and canonical tags from its path and markdown content.
3. Insert the entry into the appropriate sub-index (`research/index.yaml`, `iteration/index.yaml`, or `index.yaml`).
4. Sync aggregated tags, README tables of contents, and the keyword glossary.
5. Re-run the audit to verify that all constraints pass.

---

### 2. Manual Audit

To inspect the index without making automated changes:

```bash
cabal run tools-hs:exe:audit-index
# or:
audit-index
```

Options:

- `--fix`: Automatically registers unindexed markdown documents and syncs aggregated tags, README TOCs, and the keyword glossary.

Discrepancies are reported under:

- `[MISSING]`: Files registered in the index that do not exist on disk.
- `[UNTRACKED IN GIT]`: Files registered in the index that are not tracked by git.
- `[UNINDEXED]`: Files present in `design/` not yet registered in an index.
- `[ORPHAN SIDECARS]`: `.citations.yaml` files lacking a paired `.md` document.
- `[TAG ROLLUP ERRORS]`: Sub-index `aggregated_tags` out of date.
- `[TOC ERRORS]`: README tables of contents out of date.
- `[GLOSSARY ERROR]`: Keyword glossary out of sync with generated Haskell definitions.

---

### 3. Fixing Broken Paths (MISSING)

For each file reported as `[MISSING]`:

1. Verify if the file was moved or renamed.
   - **Action:** Update the corresponding `path` value in [`design/index.yaml`](file:///home/tdimiduk/cardpg/design/index.yaml) or the appropriate sub-index.
2. If the file was intentionally deleted:
   - **Action:** Move its entry to the `archive` section in the index, or remove it entirely.

---

### 4. Manual Index Registration (Optional Fine-Tuning)

If you prefer to manually craft an entry or place it in a specialized section:

1. Add the entry to [`design/index.yaml`](file:///home/tdimiduk/cardpg/design/index.yaml) or the relevant sub-index.
2. Fields:
   - `path`: Relative path from the `design/` root directory (or URL for remote resources).
   - `purpose`: One-sentence explanation of the document's design role.
   - `tags`: Category labels (e.g., `doc-type:research-synthesis`, `audience:designer-facing`).
   - `name` (optional): Only needed for external resources (e.g., Google Sheets) or special titles; local documents derive their titles directly from their `# H1` heading or file path.

---

### 5. Git Pre-Commit Hook

Index integrity is automatically enforced prior to every commit via `git-hooks.nix`.
When any file under `design/` is modified or staged:

- The pre-commit hook runs `audit-index` (built via Nix from `tools-hs`).
- Any unindexed files, missing files, or out-of-date TOCs will block the commit.
- You can also trigger this verification manually anytime alongside code formatting via:
  ```bash
  ./scripts/format
  ```
