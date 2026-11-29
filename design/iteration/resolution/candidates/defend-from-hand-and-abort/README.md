# Candidate Seed: Defend from Hand + Abort

> **Status:** Early Candidate Seed _(Reopens Stage 1/2 Declaration & Defense Invariants — `Impact` and Flip-from-Deck are on the table)_
>
> **Related Documents:**
>
> - [motivation-and-rationale.md](motivation-and-rationale.md) — Background on the double-hit problem and why Abort requires general Defend-from-Hand
> - [history.md](../../history.md#12-legacy-mechanic-defend-from-hand-fractional-thresholds) — Post-mortem of the early _Defend from Hand (Fractional Thresholds)_ generation
> - [constraints.md](../../constraints.md) — Current settled invariants (noting where this candidate reopens Stage 2)
> - [pitfalls.md](../../pitfalls.md) — Resolution failure-mode linter and audit checklist
> - [open-design-space.md](../../open-design-space.md) — Core resolution pipeline stages and tensions
> - [crisis-round-duration-and-phrase-cadence-brief.md](../../../crisis-round-duration-and-phrase-cadence-brief.md) — The ~2-second Crisis Round ("phrase of action")

---

## 1. Core Pitch

This candidate explores a unified Stage 1/2 declaration and defense engine built around two core capabilities:

- **General Defend-from-Hand:** Cards in hand represent active readiness and can be used freely to defend against incoming threats, creating direct tension between committing cards to offense vs. holding a defensive reserve.
- **Abort-to-Defend:** When simultaneous declarations reveal an incoming threat you cannot afford to trade with, you can abort your committed Action Stack and redirect those cards into defense—modeling real-time warding, bailing out of an exchange, and tempo play without abandoning simultaneous Plan-Step declarations.

---

## 2. Design Targets (Historical Failure Modes to Solve)

Early _caRdPG_ playtests ran a pure Defend-from-Hand engine using fractional thresholds ([history.md §1.2](../../history.md#12-legacy-mechanic-defend-from-hand-fractional-thresholds)). This candidate must solve all four failure modes from that generation:

| Failure Mode                                     | Design Target                                                                                                                                                                                         |
| :----------------------------------------------- | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **1. Empty-Hand Noob Trap**                      | Spending your hand to attack must not create instant-kill traps (**Abort-to-Defend** covers active attacks; optionally pair with a deck-flip floor so empty hands degrade gracefully).                |
| **2. Feel-Bad Action Denial (Kid-Friendliness)** | Defending from hand must feel like an empowering tactical choice—not a punitive tax that strips players (including younger players, ages 5–7) of ever playing the cool cards they were saving up.     |
| **3. Monster Stun-Lock & Un-Closable Combats**   | Spending a 2-card draw every round purely to defend must **not** stall fights indefinitely while the defender stops threatening back. Fights must maintain a decisive downward spiral.                |
| **4. Underwhelming Big Attacks**                 | Large Strength differentials or heavy committed strikes must produce proportionate pressure rather than being trivially downgraded to minor scratches (as happened under the old 50%/25% thresholds). |

---

## 3. Evaluation Filters

- **Symmetric vs. Asymmetric Combat:** Must model fencing/sparring dynamics (human vs. human with swords) while handling asymmetric foes cleanly—**Abort-to-Defend** works universally against a lunging wolf, grabbing zombie, or surging abomination, while mindless/relentless foes can simply refuse to abort to force ugly trades.
- **Non-Combat Crisis:** Must avoid combat-only overhead. Aborting a committed action (a courtroom accusation, vaulting a cart, grabbing loot in a collapsing ruin) to deal with an incoming threat should work seamlessly across all Crisis Time domains.

---

## 4. Open Design Questions & Exploration Tracks

1. **Hybrid Flip-from-Deck vs. Rebuilt Resolution (Is `Impact` Kept or Replaced?):**
   - _Track A (Hybrid with `Impact`):_ Keep flip-from-deck and `Impact` as the baseline, and allow pitching hand cards (or an aborted Action Stack) to reduce incoming Strength without adding `Impact` (or at a favorable rate vs. blind flips).
   - _Track B (Rebuilt Resolution without `Impact`):_ Replace `Impact` counting with a new hand-centric defense curve (avoiding the old 50%/25% fractional thresholds). Define how armor (`Defense` / passive soak) differentiates from active hand defense while staying scale-invariant.
2. **Abort Mechanics & Cost:**
   - When aborting an Action Stack, do you get 100% of its raw Color value as defense, or is there a tempo/efficiency cost (e.g., losing the top card's offensive modifier, or discarding the top card to defend with supporting cards)?
   - How do simultaneous aborts in a mutual attack resolve without creating a "chicken" stalemate?
3. **Solving Stun-Lock & Closing Fights:**
   - What prevents a pressured combatant from turtling forever on 2 cards/round? (e.g., Fatigue/attrition, chip escalation, offensive modifier leverage outpacing raw hand defense, or `Riposte` cards that turn defense into counter-offense).
4. **Kid-Friendliness & Teaching Overhead:**
   - Can the core loop pass the 30-second teach test and stay fun for younger players without needing parallel core resolution modules?
5. **Core vs. Card Design Space:**
   - Once the core hand-defense + abort loop is clean, what belongs on cards (`Meisterhau` attacks that also ward, `Riposte` defenses that deal Strength back, `Relentless` monster traits)?
