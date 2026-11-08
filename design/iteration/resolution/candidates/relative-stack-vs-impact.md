---
title: "Candidate Seed: Relative Size of Attacker's Stack vs. Defender's Impact"
doc_type: "iteration"
track: "ludology"
origin: "AI drafted"
epistemic_status:
  confidence: "speculative"
  vetted_by_human: false
---

# Candidate Seed: Relative Size of Attacker's Stack vs. Defender's Impact

## 1. Core Intuition

Every attack in _caRdPG_ (both PC and monster) is declared by playing a stack of cards from hand: a Base Action card plus $N$ Booster cards, giving the attack an explicit **Stack Size** (or Card Cost) in addition to its numerical `Strength` and `Color`. When the defender resolves the attack, they flip cards from their deck until they meet `Strength`, producing `Impact` ($I$, the number of cards flipped).

What if the conversion from `Impact -> Consequences` looks not just at raw `Impact` in isolation, but at the **relative size of the defender's `Impact` compared to the attacker's committed Stack Size** (the "exchange ratio" or "effort differential")?

---

## 2. Why This Tradeoff Space Is Interesting

Looking at relative card expenditure between attacker and defender naturally pushes back against two chronic tensions in the resolution space:

1. **Dampening "Save Up 5+ Cards for a One-Hit KO" (Alpha-Strike Dominance):**
   - If an attacker banks cards over multiple rounds to throw a massive 5-card attack (`Cost 5`), and the defender flips 4 or 5 cards (`Impact 4–5`) to meet its `Strength`, raw `Impact` looks large—but in card-economy terms, the defender merely matched the attacker's card investment $1:1$.
   - If severity or consequence leverage scales with _how much the defender's flips exceeded (or fell short of) the attacker's committed stack_, a 5-card attack that only forces 4–5 flips doesn't automatically act like a nuclear bomb, whereas a 5-card attack that catches a depleted or vulnerable defender and forces 8 flips represents a decisive blowout.
2. **Keeping "Little" Attacks (`Cost 0–2`) Tactically Meaningful:**
   - Conversely, if an attacker throws an efficient 1-card jab (`Cost 1`, 0 boosters) and forces the defender to flip 2 or 3 cards (`Impact 2–3`), the attacker achieved high leverage relative to their commitment ($\text{Impact} > \text{Stack Size}$), even though raw `Impact` is small.

---

## 3. Open Design Questions to Explore

1. **General Actions & Environmental Hazards (No Attacker Hand Stack):**
   - Characters and monsters always make attacks with cards following the same rules, so combat attacks always have a physical card stack.
   - However, **General Actions** (e.g., leaping a chasm at `18 Yellow`, negotiating with a seneschal, picking a lock) and **environmental hazards** are set as a `Color + Strength` by the GM without playing an action stack from hand.
   - _Question:_ If the core resolution mechanic cares about attacker stack size, would General Actions require the GM to specify a second number (`Size` / `Weight` alongside `Strength` + `Color`), or is there a clean default (e.g., an implicit baseline size for tasks, or framing task `Size` as the inherent scale/danger of the obstacle)? Or should we consider framing tasks as a number of draws from a relevant "numbers deck" (which would add some complexity, but would give them a `Size` and would also give us another interesting lever for making "scaling difficulty").
2. **Interaction with Reactive `Defend` Cards:**
   - When a defender plays a reactive `Defend` stack from hand to reduce incoming `Strength` before flipping, does that count as part of the card-count comparison, or does playing from hand remain purely a way to keep deck flips (`Impact`) low relative to the attacker's stack?
3. **Direction of the Comparison (Difference vs. Ratio vs. Threshold):**
   - How would `Attacker Stack Size` ($A$) and `Defender Impact` ($I$) actually interact?
     - **Net Overmatch ($I - A$):** How many _more_ cards did the defender have to flip than the attacker committed?
     - **Attacker Stack as Baseline / Cap, Impact as Penetration:** Does the size of the attack set the ceiling (or floor) of what can happen, while `Impact` determines whether it gets through armor/defense?
     - **Armor Interaction:** Where does a knight's harness fit in—does armor shift the comparison threshold, absorb a flat number of flips, or cap how much overmatch can translate into severe consequences?
