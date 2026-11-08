---
title: "Post-Mortem: Relative Stack Size vs. Defender Impact"
doc_type: "iteration"
track: "ludology"
status: "retired"
origin: "AI drafted"
epistemic_status:
  confidence: "high"
  vetted_by_human: false
---

# Post-Mortem: Relative Stack Size vs. Defender Impact

## Status: Retired / Cautionary Note

> **Core Post-Mortem Finding:**
> Attempting to govern consequence severity by comparing the defender's flipped `Impact` ($I$) against the attacker's committed `Stack Size` ($A$) collapses under both mathematical analysis and martial verisimilitude:
>
> 1. **The Category Error (Attacker Effort vs. Defender Vulnerability):** Consequence severity is fundamentally governed by the defender's physical exposure and defensive failure, not the attacker's energy expenditure. Tying severity to $A$ asserts that only high-cost, exhausting swings can inflict serious injury.
> 2. **The Compromised-Opponent Finisher Paradox:** In martial reality, the coup de grâce against a prone, unhelmed, or exhausted foe is almost always an economical, rapid strike (e.g., a dagger through a visor slit). Gating lethal severity behind large stacks ($A \ge 3$) forbids a Cost 0 jab from finishing a helpless opponent, creating intolerable ludonarrative friction.
> 3. **The "Stack Quality" Paradox (Cards-as-Fuel Toxicity):** If severity scales with $I - A$, committing an average card (value 1–2 in that Color) only forces $\sim 0.7$ flips from the defender's deck on average, which actively **decreases** net overmatch ($I - A$). Low-to-average cards become toxic liabilities rather than useful fuel, destroying the "Cards as Fuel" engine invariant.
> 4. **General Action & Hazard Asymmetry ([Pitfall 12](../../pitfalls.md#pitfall-12-combat-centric-hyper-specialization-the-two-game-trap)):** Hazards and non-combat tasks have no hand stack ($A$). Resolving them requires either arbitrary GM dials, a separate hazard flip deck, or breaking scale-invariant parity with combat.
> 5. **Multiplier Inversion (Ratio Thresholds):** Requiring $I \ge 2A$ means a 1-card jab only needs $I \ge 2$, while a 5-card heavy attack needs $I \ge 10$, perversely making heavy attacks far worse at penetrating defenses than jabs.

---

## Original Proposal Seed (Archived)

### 1. Core Intuition

Every attack in _caRdPG_ (both PC and monster) is declared by playing a stack of cards from hand: a Base Action card plus $N$ resource cards, giving the attack an explicit **Stack Size** (or Card Cost) in addition to its numerical `Strength` and `Color`. When the defender resolves the attack, they flip cards from their deck until they meet `Strength`, producing `Impact` ($I$, the number of cards flipped).

What if the conversion from `Impact -> Consequences` looks not just at raw `Impact` in isolation, but at the **relative size of the defender's `Impact` compared to the attacker's committed Stack Size** (the "exchange ratio" or "effort differential")?

---

### 2. Why This Tradeoff Space Looked Interesting

Looking at relative card expenditure between attacker and defender naturally pushes back against two chronic tensions in the resolution space:

1. **Dampening "Save Up 5+ Cards for a One-Hit KO" (Alpha-Strike Dominance):**
   - If an attacker banks cards over multiple rounds to throw a massive 5-card attack (`Cost 5`), and the defender flips 4 or 5 cards (`Impact 4–5`) to meet its `Strength`, raw `Impact` looks large—but in card-economy terms, the defender merely matched the attacker's card investment $1:1$.
   - If severity or consequence leverage scales with _how much the defender's flips exceeded (or fell short of) the attacker's committed stack_, a 5-card attack that only forces 4–5 flips doesn't automatically act like a nuclear bomb, whereas a 5-card attack that catches a depleted or vulnerable defender and forces 8 flips represents a decisive blowout.
2. **Keeping "Little" Attacks (`Cost 0–2`) Tactically Meaningful:**
   - Conversely, if an attacker throws an efficient 1-card jab (`Cost 1`, 0 resources) and forces the defender to flip 2 or 3 cards (`Impact 2–3`), the attacker achieved high leverage relative to their commitment ($\text{Impact} > \text{Stack Size}$), even though raw `Impact` is small.

---

### 3. Exploratory Mechanics Considered

1. **Net Overmatch ($I - A$):** Consequence severity level is the impact of the defense minus the stack size of the attack that generated it.
   - A larger stack theoretically generates excess impact, but every extra card spent shifts the subtracted number up by one.
   - Devalues passing/planning for big attacks and makes card stat quality paramount (cards with low numbers become counterproductive to play).
2. **Declared Defense Effort Menu:** Linking declared defense effort to stack size brackets (e.g. Casual $\to A/2$, Normal $\to A$, Desperate $\to 2A$).
   - Inherits card-counting and analysis-paralysis pitfalls from [declared-defense-effort.md](declared-defense-effort.md).
3. **Attacker Stack Size as Severity Ceiling (Cap):** Capping consequence severity by $A$ while $I$ determines penetration.
   - Creates an artificial "serious vs. non-serious attack" rules layer and fails the compromised-opponent finisher test.
4. **Qualitative Exchange Bands ($I \ge 2A$):**
   - Inverts mathematical scaling: large stacks need impossible flip counts ($I \ge 10$) while small jabs trigger breakthroughs effortlessly ($I \ge 2$).

---

### 4. Recorded Pitfalls & Resolution

- **Architectural Takeaway:** Anti-one-shot protection and finisher dynamics belong on the **Defender State and Tag Escalation** layer (armor soak + uncompromised state protecting fresh combatants; vulnerability tags allowing any penetrating hit, even a Cost 0 jab, to deliver a coup de grâce), never on the attacker's card count.
- **Status:** Formally retired to prevent recurrence.
