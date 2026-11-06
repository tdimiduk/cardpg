---
title: "Multi-Deck Integration & Resilience Resolution"
doc_type: "iteration"
track: "ludology"
origin: "Gemini 3.8 Flash (Antigravity)"
epistemic_status:
  confidence: "high"
  vetted_by_human: false
related_files:
  - "design/architecture/consequence-ecosystem.md"
  - "design/iteration/resolution/candidates/resilience-and-tag-escalation/core-rules-patch.md"
  - "design/iteration/resolution/candidates/resilience-and-tag-escalation/guide-to-writing-consequences.md"
---

# Multi-Deck Integration & Resilience Resolution

This document details how the **Resilience & Tag Escalation** resolution candidate integrates with the broader **[Multi-Deck Consequence Ecosystem](../../../architecture/consequence-ecosystem.md)**.

---

## 1. Resolution Flow

When an attack lands and generates Impact, the 4-step Action Resolution integrates with the active decks as follows:

```mermaid
flowchart TD
    A["Attack Lands & Generates Impact (I)"] --> B["Identify Attack Damage Tags (e.g. Cut, Blunt)"]
    B --> C["Step 2: Draw Candidates across Active Sub-Stacks & Check Active Conditions (Vulnerable:)"]
    C --> D["Step 3: Combine Drawn Cards if Multiple Attackers Coordinate"]
    D --> E["Step 3/4: Curate Resilience Cards ('I Cut') -> Defender Chooses 1 ('You Choose')"]
```

---

## 2. Step-by-Step Multi-Deck Mechanics

### Step 1: Determine Impact

The defender meets incoming `Strength` with Defend cards from hand and/or flips from the deck into a flipped stack. The number of cards in the flipped stack is the attack's **Impact ($I$)**.

### Step 2: Draw Candidates across Active Damage Decks & Check Active Conditions

The defender's **Resilience** is determined by their armor/poise (baseline 2).

- Candidates are drawn strictly based on the attack's damage tags (`[Cut]`, `[Blunt]`, `[Pierce]`, `[Burn]`, etc.).
- Drawing fills each severity up to the defender's Resilience from Severity 1 upward:
  - First Resilience Impact $\to$ Draw from **Severity 1** sub-stacks.
  - Next Resilience Impact $\to$ Draw from **Severity 2** sub-stacks.
  - Next Resilience Impact $\to$ Draw from **Severity 3** sub-stacks.
  - Beyond $3 \times \text{Resilience}$ Impact $\to$ Draw from **Severity 4** sub-stacks.

#### Single-Tag vs. Multi-Tag Weapons (Hybrid Candidate Draws)

- **Single-Tag Attack:** If the attack has only one tag (e.g., an arming sword strike declared as a pure `[Cut]`), all candidates are drawn from the `Slashing` sub-stacks.
- **Multi-Tag Attack:** If the weapon or spell features multiple tags (e.g., a Morningstar with `[Blunt, Pierce]`, or a Flaming Greatsword with `[Cut, Burn]`), the attacker distributes their candidate draws among the matching active decks as they see fit.
  - _Example:_ An attack with a Flaming Greatsword generates $I = 3$ against a defender with $\text{Resilience} = 2$. The attacker must draw two Severity 1 cards and one Severity 2 card. They may choose to draw **1 Severity 1 Slashing**, **1 Severity 1 Burning**, and **1 Severity 2 Burning** card into their drawn candidates.

#### Cross-Deck Tag Vulnerability Escalation

The Tag Vulnerability Web connects all consequence decks together through standardized anatomical and positional **Leaf Tags**:

`[positioning]`, `[exertion]`, `[head]`, `[torso]`, `[limbs]`, `[bleeding]`, `[sensory]`, `[fear]`, `[mental]`

- **The Rule:** If an active condition on the defender has an exposed tag in its `vulnerable:` list, any candidate card in the drawn cards of Severity $K \le S$ carrying that leaf tag in its `tags:` may be placed onto that condition to draw **+1 additional candidate from the Severity $K+1$ sub-stack of the attacker's weapon**.
- **Cross-Deck Synergy:** Vulnerability exploitation works seamlessly across different damage types:
  1. Round 1: A warhammer blow inflicts **Cracked Ribs** (Severity 2, from the `Crushing` deck), exposing `vulnerable: [torso, positioning, exertion]`.
  2. Round 2: An ally strikes with a spear (`[Pierce]`), generating $I=2$ ($\text{Resilience}=2$) and drawing two Severity 1 piercing candidates, one of which is **Chest Graze** (`tags: [torso, limbs]`).
  3. The attacker places the Severity 1 **Chest Graze** onto the active Severity 2 **Cracked Ribs** (matching `[torso]`) and draws **+1 candidate from the Severity 2 Piercing sub-stack** (`Punctured Intercostal`).
  4. _Ludonarrative Result:_ Blunt trauma structurally weakened the torso; subsequent piercing thrusts effortlessly penetrate deeper.

### Step 3: Combining Drawn Cards Across Attackers

When multiple attackers targeting the same defender choose to combine drawn cards:

- Each attacker draws their candidates from their own weapon's active damage deck(s).
- The drawn cards are physically combined together.
- _Result:_ A defender facing a goblin with a short sword (`[Cut]`) and a goblin with a club (`[Blunt]`) will see a curated set of cards containing both cutting lacerations and blunt contusions.

### Step 4: Curate ("I Cut") and Suffer ("You Choose")

The attacker returns placed candidates to the drawn cards, selects exactly cards equal to the defender's Resilience to present, and the defender chooses and suffers exactly 1 consequence.

---

## 3. Maneuver Staking & Guaranteed Candidates

When designing specialized martial maneuvers, grappling moves, or specific spells (e.g., _Leg Sweep_, _Disarm_, _Shield Slam_), designers must not bypass the defender's armor or Resilience.

Instead, maneuvers use the **Guaranteed Candidate** pattern:

```yaml
Leg Sweep:
  name: Leg Sweep
  cost: 1
  tags: [Positioning, Melee]
  rules: >
    Attack with Yellow. If this attack generates Severity 2 candidates,
    one guaranteed candidate is "Knocked Prone" (from the Positioning deck).
```

### How Guaranteed Candidates Resolve at the Table:

1. If the attack fails to achieve Severity 2 (e.g., $I < 2 \times \text{Resilience}$, only generating Severity 1 candidates), the defender resisted the takedown, suffering only minor Severity 1 footing slips or balance strains.
2. If the attack achieves Severity 2 ($I \ge 2 \times \text{Resilience}$), the attacker automatically places **Knocked Prone** into the drawn candidate cards rather than drawing a random Severity 2 card.
3. The attacker curates **Knocked Prone** into the cards presented to the defender.
4. _Result:_ The signature tactical maneuver lands reliably whenever defense is broken, while fully respecting the core resolution engine and armor soak.

---

## 4. Draw Volume Analysis & Sub-Deck Stress-Testing

### 4.1. The High-Volume Severity 1 Tension

In playtests and systemic evaluations, the consequence engine creates significant draw volume at Severity 1:

- Under $\text{Resilience}=2$, an attack generating $I=2$ draws 2 cards.
- A combined attack or an unarmored strike ($I=4$) draws 2 Severity 1 cards and 2 Severity 2 cards.
- In a 4 vs 4 skirmish round where 3 attacks penetrate, **6 to 8 candidate cards may be pulled in a single round**.

### 4.2. Ergonomic & Sub-Deck Requirements

To support this draw volume without running out of cards or feeling repetitive:

1. **Severity 1 Depth Requirement:** Each active damage deck must provide **12 to 16 distinct Severity 1 cards** (as specified in [consequence-ecosystem.md](../../../architecture/consequence-ecosystem.md)).
2. **Rapid Recycle:** Surplus candidates returned to the deck during Step 3 ("I Cut") return immediately to the bottom of their sub-stacks, ensuring the deck stays replenished during extended fights.
3. **Minion Threshold Optimization:** Minions or sub-threshold attacks that fail to meet Resilience generate **0 card draws** unless combined. This is critical: isolated weak hits ($I < \text{Resilience}$) do not touch the consequence decks, preventing unnecessary physical churn.

---

## 5. Summary Evaluation Scorecard

| Criterion                                 |      Score       | Assessment                                                                                                  |
| :---------------------------------------- | :--------------: | :---------------------------------------------------------------------------------------------------------- |
| **Verisimilitude (Rolemaster Benchmark)** | 🌟 **Exemplary** | Weapons inflict biomechanically authentic injuries from matching active decks without lookup tables.        |
| **Table Ergonomics**                      | ⚠️ **Watchlist** | You can pull out the decks you need for a scene.                                                            |
| **Hybrid Weapon Expressiveness**          | 🌟 **Exemplary** | Multi-tag weapons split draws across active decks, creating rich tactical dilemmas in card curation.        |
| **Maneuver Compatibility**                |  ✅ **Passed**   | Guaranteed Candidates allow signature martial maneuvers to function cleanly without bypassing defense math. |
| **Sub-Deck Draw Volume**                  | ⚠️ **Watchlist** | High Severity 1 draw volume requires 12–16 card sub-stack depth and diligent return of surplus cards.       |
