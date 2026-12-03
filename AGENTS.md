# CardPG AI Agent Directives

These directives govern AI behavior across the `cardpg` project.

## 1. General Workflow

- **Design Sessions:** If working on `design/` files from the repo root, read [design/AGENTS.md](design/AGENTS.md) first.
- **Single-Pass File Reads (`read_file`):** `read_file` returns up to 800 lines (46 KB) when `StartLine` and `EndLine` are omitted, and nearly every markdown/code file in this repository is under 800 lines. Omit `StartLine` and `EndLine` to read files in a single tool turn rather than guessing conservative line slices (e.g., `1–100`), unless targeting a specific known line-range anchor or a large generated/vault file (`>800` lines).
