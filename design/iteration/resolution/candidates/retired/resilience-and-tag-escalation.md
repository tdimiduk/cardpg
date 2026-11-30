# Post-Mortem: Resilience & Tag Escalation Engine

## Status: Retired

This document records the evaluation and retirement of the **Resilience & Tag Escalation Engine** (formerly a full proposal suite in `candidates/resilience-and-tag-escalation/`).

---

## 1. The Pitch

Replace flat divisor `Defense` + global `Resilience` wound rows with a single `Resilience` ($R$) stat and layered post-Impact draws (`1 Impact = 1 Card Drawn`, filling each Severity sub-stack up to $R$ from Severity 1 upward), paired with:

- **Localized `Vulnerable: [Tags]` Promotion:** Active conditions expose 2–4 anatomical/functional leaf tags; matching drawn cards place onto active conditions to draw `+1` card at Severity $K+1$.
- **Universal 2-Card Offer ("I Cut, You Choose"):** After drawing and promotions, if at least 2 cards were drawn, the attacker curates 2 cards to offer and the defender chooses 1 to suffer (`Offer 1` for Minions).

The engine aimed to eliminate Unified Doom, preserve bounded asymmetric bleed, provide monotonic Impact scaling with zero division math, and grant high tactical agency to both sides within the 2–3 option cognitive bandwidth ceiling.

---

## 2. Fatal Friction & Why It Was Retired

Decoupling the universal **2-card offer** from `Resilience` ($R$) fixed the 5-card reading wall on heavy armor and removed multi-attacker combining rules, but exposed compounding structural flaws:

1. **The Dual Armor Gap (`Impact 2` Collapse & `Vulnerable:` Shortcut):**
   - **Zero Low-Impact Differentiation ([Pitfall 13](../../pitfalls.md#pitfall-13-flat-soak--top-end-collapse-the-2--8--12-curve-failure)):** Whenever $I \le \min(R_1, R_2)$, `Resilience` produced zero difference. Against a routine `Impact 2` hit, Unarmored ($R=2$) and Full Plate ($R=5$) both drew 2 Severity 1 cards and suffered the exact same 1-of-2 Severity 1 outcome. Four `Impact 2` minions inflicted 4 separate Severity 1 conditions on a knight in Round 1.
   - **`Vulnerable:` Bypasses High `Resilience`:** Because forcing a higher severity only required filling **2 offered slots** regardless of $R$, once a defender held 2 active Severity 1 conditions, an `Impact 2` hit promoted both into `[Sev 2, Sev 2]` identically against Unarmored and Full Plate. Worse, higher `Resilience` drew _more_ Severity 1 cards at moderate Impact (e.g., 4 cards at `Impact 4`), supplying _more_ tag-matching fuel to promote against itself. Same-attack chaining even allowed an `Impact 2` hit to chain from Severity 1 to Severity 4 (`Out`).
   - Patching both gaps required layering scale-invariant Impact floors _and_ anatomical tag-shielding rules onto every heavy armor card, eroding the simplicity of a single `Resilience` stat.
2. **High Runtime Resolution Ceremony:**
   - Resolving a penetrating hit required up to 6 sequential micro-steps per attack: count Impact → draw layered cards across sub-stacks (and split across hybrid damage decks) → scan start-of-round conditions lowest-severity-first for `Vulnerable:` placements and chain upward → resolve duplicate binary `redraw:` clauses → scoop placed cards back into hand and curate down to 2 ("I Cut") → defender reads 2 cards and picks 1 ("You Choose").
   - Two back-to-back decision steps per hit plus ordered chaining created heavy Crisis Time drag compared to flat Stage 3 resolution.
3. **High-Impact Dead Draws & Card-Face Clutter:**
   - Under `1 Impact = 1 Card Drawn`, an `Impact 12` blow against Full Plate ($R=5$) drew 5 Severity 1 + 5 Severity 2 + 2 Severity 3 cards—only to discard all 10 lower-severity cards immediately.
   - Keeping binary conditions from turning into dead draws required 20-word `redraw:` boilerplate on 12 of 21 cards, while fast GM curation leaned on printed `priority: 1–5` ratings that added card-face clutter and flattened out above Severity 1.
4. **General Action Calibration Desync:**
   - Removing `Defense` lowered the `Impact` ceiling of a baseline $R=2$ character by 2–3x (`Impact 8` already forced Severity 4), clashing with legacy `Check` and `Spend` numbers across the ruleset.

---

## 3. What Was Preserved & Promoted

While the `Resilience`-fill + `Vulnerable:` drafting engine was retired, its resolution-agnostic assets and authoring standards were decoupled and promoted:

- **24-Card Prototype Consequence Deck:** Decoupled from `vulnerable:`, `priority:`, and `redraw:` into [prototype-consequences.yaml](../../prototype-consequences.yaml).
- **Portable Authoring Patterns:** Promoted into [consequence-authoring.md](../../consequence-authoring.md) (4-tier qualitative content architecture, Shared Crisis Exit Menu for Tier 4, Paced vs. Pushed dual tasks, `setback:` interruption clauses, Step-Down recovery, Four Harm Archetypes with `unique`/`supersedes:`, canonical root vs. leaf-tag split, Natural Table Verbs, and card-face glanceability).
- **Multi-Deck Ecosystem & Cognitive Bandwidth:** Already captured in [consequence-ecosystem.md](../../../../architecture/consequence-ecosystem.md) and [option-generation-and-bailout-bandwidth.md](../../../../research/synthesis/option-generation-and-bailout-bandwidth.md).
