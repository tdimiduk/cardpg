# Rules Authoring Standards

This document defines the scope, audience, and editorial boundaries for rulebooks and modules in the `design/rules/` directory.

---

## 1. Document Scope & Audience Boundaries

When authoring or editing rules documents, keep their explicit purpose and target audience distinct. Never allow scope creep across document types.

### `core.md` (Player-Facing Reference)

- **Purpose:** The single document that players need to read and understand to play the game.
- **Tone:** Crisp, authoritative, concise, and procedurally complete.
- **Constraints:**
  - **No GM-Only Advice:** Adjudication baselines, secret pacing tools, NPC handling, and difficulty tables belong in `gamemaster-guide.md`.
  - **No Tactical Essays:** Advice on hand-hoarding risk, archetype builds, and strategic theory belong in `players-guide.md`.
  - **No Narrative Fluff:** Evocative worldbuilding and "how the game should feel" belong in `design/introduction.md`.
  - **No Optional Subsystems:** Modular mechanics (grid movement, snap checks, rest mechanics, freeform narrative improvisation) belong in `design/rules/modules/`.

### `players-guide.md` (Player Deep Dive & Tactics)

- **Purpose:** Deep dive into strategic play, hand management, tactical archetypes, deck attrition analysis, and play advice.
- **Tone:** Instructional, analytical, and supportive.

### `gamemaster-guide.md` (GM Adjudication & Pacing)

- **Purpose:** Tools for setting difficulty, assigning Color and Strength, handling pacing transitions, adjudicating NPCs, and managing table drama.
- **Tone:** Facilitative, structured, and pedagogical.

### `modules/` (Modular Rule Plug-ins)

- **Purpose:** Self-contained, optional rules modules that tables can adopt or omit without breaking the core engine (e.g., `snap-check.md`, `narrative-actions.md`, `clocks-and-fronts.md`, `vigilance/`).
- **Module Bundles & Prerequisites:** Coupled modules that build on a shared optional base live together in a bundle subdirectory (e.g., `modules/vigilance/`). Dependent sub-modules must declare their prerequisites immediately beneath the title (e.g., `**Requires:** [Vigilance](vigilance.md)`).
- **Structure:** Each module must contain:
  1. A player-facing rules section.
  2. A GM adjudication section.
  3. Concrete examples of play.

---

## 2. Editorial & Formatting Rules

1. **Tabletop Physicality Over Pseudocode:**
   - Always describe procedures through physical card interactions on the table (grouping stacks, laying out rows, flipping cards).
   - Never write pseudo-code or programmer functions (e.g., `Math: round_up(...)`) in player-facing rules. Tabletop math must be tactile and friction-free.

2. **No Generative Preambles or Filler:**
   - Avoid conversational meta-commentary ("The first step is always...", "In other games you would have...", "The number is more than just a stat; it's a signal...").
   - State rules directly and actively.

3. **No Triple-Redundancy:**
   - Never follow a rule paragraph with a "Note to Players" and a "Note to Gamemasters" that simply repeat the same rule in different voices. State the rule once clearly.

4. **Terminology & Keywords:**
   - Use standardized game terminology (`Strength`, `Severity`, `Consequences`, `Fatigue`, `Burden`, `Crisis Time`, `Adventuring Time`, `Hand Limit`, `Divert`, `Colors`).
   - Distinct game terms must be tagged using double-bracket wikilinks (e.g., `[[Strength]]`, `[[Defense]]`, `[[Colors]]`). All valid terms and their aliases are defined in `design/rules/keyword-glossary.md`.
   - Plurals should be written inside the brackets (e.g. `[[Colors]]`, `[[Consequences]]`, `[[Action Stacks]]`, `[[Approaches]]`) rather than splitting words with trailing suffixes; the keyword tooling automatically resolves regular plurals of canonical keywords and aliases.
   - Do not use inline code backticks (`` `Term` ``) or bold tags (`**Term**`) for game keywords. Use `keyword-mod normalize-all` to audit and normalize.

5. **Card Links & DSL Syntax:**
   - Bare color symbols (`{Red}`, `{Yellow}`, `{Blue}`) and stat/difficulty tokens (`{Red: 2}`, `{Blue} 9`) render automatically as inline SVG icons, whereas `[[Red]]`, `[[Yellow]]`, and `[[Blue]]` render the color word with a glossary link.
     - Use **`[[Color]]`** in normal prose, spoken GM quotes, and single-mention narrative examples (e.g., _"Make a [[Yellow]] `12` Snap Check"_, *"a sudden [[Yellow]] `10` hazard"*) so text reads cleanly and retains glossary links.
     - Reserve **`{Color}`** for literal card DSL syntax (e.g., `` `Attack {Red}: Strength = {Red} + 2` ``), color legends paired with the word (`**{Red} Red:**`), and dense card-value / math walkthroughs where repeating the color word would clutter the example (e.g., `core.md`'s Challenge walkthrough or `both with {Red} 3`).
   - Inline code spans (`` `...` ``) that parse as CardPG attacks/rules or contain DSL tokens (`{Red}`, `{Blue} 9`, `[[Keyword]]`) render automatically with CardPG card formatting; plain code and syntax templates (e.g. `` `Attack {Color}: Strength = {Color} (+/- Mod)` ``) stay monospace. Append `{.literal}` (e.g. `` `Attack {Red}: Strength = {Red} + 2`{.literal} ``) to opt out and show raw syntax.
   - Reference real cards from `data/cards/` with `[[card:<Name>]]` (or `[[card:<Name>|display text]]`) for a hover card popover, or a fenced ```` ```card ```` block containing the card name/ID for an inline card embed. Always inspect the actual YAML definition in `data/cards/` rather than guessing card text or stats; missing card references fail static rules generation and tests.
