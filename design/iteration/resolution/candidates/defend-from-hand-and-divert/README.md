# Candidate Seed: Defend from Hand + Divert

> **Status:** Core Rules Applied — Companion Guides & Data Rollout In Progress _(Core mechanics merged into [`design/rules/core.md`](../../../../rules/core.md) and [`design/rules/keyword-glossary.md`](../../../../rules/keyword-glossary.md); `core-rules-patch.md` retired.)_
>
> **Related Documents:**
>
> - **Remaining Companion Patches:** [gamemaster-guide-patch.md](gamemaster-guide-patch.md) · [players-guide-patch.md](players-guide-patch.md) · [keyword-glossary-patch.md](keyword-glossary-patch.md) · [reading-the-cards-patch.md](reading-the-cards-patch.md)
> - **Rollout & Deferred Work:** [deferred-work.md](deferred-work.md) — Downstream companion rules, card-schema/`Severity Table` migration, and open polish questions
> - [motivation-and-rationale.md](motivation-and-rationale.md) — Background on the double-hit problem and why Divert requires general Defend-from-Hand
> - [evaluation-notes.md](evaluation-notes.md) — Historical bounded set-piece analyses
> - [history.md](../../history.md#12-legacy-mechanic-defend-from-hand-fractional-thresholds) — Post-mortem of the early _Defend from Hand (Fractional Thresholds)_ generation
> - [constraints.md](../../constraints.md) — Current settled invariants
> - [pitfalls.md](../../pitfalls.md) — Resolution failure-mode linter and audit checklist
> - [open-design-space.md](../../open-design-space.md) — Core resolution pipeline stages and tensions
> - [severity-threshold-tables](../severity-threshold-tables/README.md) — Orthogonal Stage 3 `Severity Table` candidate
> - [crisis-round-duration-and-phrase-cadence-brief.md](../../../crisis-round-duration-and-phrase-cadence-brief.md) — The ~2-second Crisis Round ("phrase of action")

---

## 1. Core Model (Applied in `rules/core.md`)

This proposal unifies resolution around **general Defend-from-Hand**, **simultaneous Divert-to-Defend**, and direct **deck-flip-to-`Severity` counting**:

- **Active Defense from Hand (`0` Flips):** Cards in hand represent active readiness and can be played freely at **100% of their Color value** to meet incoming `Strength` without flipping from the deck. Natural friction comes from **Color mismatch**, **integer-partition / overshoot loss**, and the absence of the attacker's printed Action modifier.
- **Deck-Flip Remainder (`Severity`):** Any remaining `Strength` not met from hand is met by flipping cards from the deck. By default, `Severity` equals the number of cards flipped (`1` Minor · `2` Moderate · `3` Severe · `4+` Catastrophic), unless the GM or a card (such as armor or a `Severity Table`) modifies or replaces it.
  - **Closes Turtling & Stun-Lock Loops:** On a 2-card/round draw, Color mismatch + the attacker's printed modifier routinely leaks 1–2 flips against a pressured defender; meanwhile, a big attack blows past a 2-card reserve into `Severe`/`Catastrophic`.
  - **Headroom for Armor:** Starting unarmored at `1/2/3/4+` gives armor room to push thresholds upward without bloated numbers, and lets heavily armored fighters deliberately _refuse to divert_ to force ugly trades.
- **Simultaneous Divert-to-Defend:** After simultaneous reveals in the Resolve Step, threatened actors simultaneously choose whether to `Divert` their committed `Stack` (unless its rules text says otherwise), redirecting those cards into defense alongside their hand. Diverted cards do not return to hand and any unused cards are expended in Cleanup.
- **Cross-Pillar Convergence:** Meeting `Strength` from hand before flipping unifies Crisis Time defense with Adventuring Challenges (where characters draw up to `4` cards one at a time, stopping or bailing out as the fiction allows). Optional standing alertness and tutoring live in [`rules/modules/vigilance/`](../../../../rules/modules/vigilance/).

---

## 2. Settled Design Assumptions

- **Asymmetric / Forgiving `Severity Tables` (Monsters & Accessibility):** Forgiving `Severity Tables` (and traits like `Relentless` / _"cannot defend from hand"_) let high-toughness or mindless foes soak flips and keep swinging without stun-lock, and give armored or stalwart PC archetypes a forgiving path that doesn't feel punitive.
- **Multi-Attacker Dogpiling:** Accepted as a grounded realism feature rather than patched out at the core rules level. Getting outnumbered without superior equipment, cards, allies, or multi-foe techniques _should_ result in getting swarmed down.
- **Situational `Severity Tables`:** Non-combat Challenges default to `1 / 2 / 3 / 4+`; more forgiving curves (or severity caps) come from cards, equipment, or GM adjudication when the situation and player preparation cushion the fallout.

---

## 3. Design Targets (Historical Failure Modes Solved)

| Failure Mode                                     | How This Model Addresses It                                                                                                                                                                     |
| :----------------------------------------------- | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **1. Empty-Hand Noob Trap**                      | Simultaneous 2-card round draws + **Divert-to-Defend** eliminate accidental 1v1 empty-hand traps; deck-flip remainder provides a floor (while unopposed hits unarmored remain sharp).          |
| **2. Feel-Bad Action Denial (Kid-Friendliness)** | Dedicated `Defend`/`Riposte` cards reward holding defensive cards for reversals; forgiving `Severity Tables` / armored archetypes give younger or defense-averse players a path to stay active. |
| **3. Monster Stun-Lock & Un-Closable Combats**   | Sharp `1/2/3/4+` unarmored grading + Color/partition leak mean turtling on 2 draws still bleeds injuries fast; monsters with forgiving `Severity Tables` can accept hits and keep attacking.   |
| **4. Underwhelming Big Attacks**                 | Overflow beyond the defender's hand reserve translates directly into extra flips on a steep `Severity` curve, making big attacks decisive finishers against turtling foes.                      |

---

## 4. Remaining Open Design Questions

1. **Power-Budget Balancing for Forgiving `Severity Table` Archetypes:**
   - How should forgiving `Severity Tables` (for monsters and armored/stalwart PCs) be priced so they neither double-dip into invulnerability nor feel punitive?
2. **Armor Scaling Curves & Stage 3 Integration:**
   - How far up does armor push the `1/2/3/4+` unarmored baseline (see [severity-threshold-tables](../severity-threshold-tables/README.md)), and how do armor-cracking maneuvers (`Pierce`, grapples, posture) prevent armored turtling?
3. **Core vs. Card Design Space:**
   - What belongs on cards (`Meisterhau` attacks that also ward, `Riposte` defenses, `Relentless` monster traits, multi-foe keep-at-bay techniques, non-divertable all-in attacks)?
4. **`[OPEN QUESTION]` Group Challenges & Helping Scaling:**
   - Determine how allies contribute to Adventuring Challenges across different fictional setups (pooled draws, single-card assist, shared flips on labor, or spotter stretching the `Severity Table`).
5. **`[OPEN QUESTION]` Keyword Flavor (`Divert` vs. `Cede`):**
   - `Divert` is the active keyword for day-1 mechanical clarity; `Cede` remains a live flavor alternative if playtesting prefers it.
