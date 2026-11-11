---
title: "Candidate Proposal: Declared Intent & Structured Concessions"
doc_type: "iteration"
track: "ludology"
origin: "collaborative"
epistemic_status:
  confidence: "medium"
  vetted_by_human: false
  vetting_notes: "Refactored proposal to state-of-the-art candidate: dual-track negotiation via Crisis Time Combat Maneuvers ('Yield or Resist') and Adventuring Time Structured Stakes ('Measured Bargain' vs. 'Strained Push' with Narrative Concessions), detailing core concepts, expected play dynamics, and known concerns/investigation areas."
related_files:
  - "design/iteration/resolution/open-design-space.md"
  - "design/iteration/resolution/constraints.md"
  - "design/iteration/resolution/pitfalls.md"
  - "design/iteration/resolution/candidates/resilience-and-tag-escalation/README.md"
---

# Candidate Proposal: Declared Intent & Structured Concessions

## Executive Summary

This proposal explores formalizing **Resolution as Negotiation** in _caRdPG_ through a dual-track architecture:

1. **Crisis Time (Combat Skirmishes) — Maneuver Action Cards ("Yield or Resist"):** Actions aimed at tactical control (tripping, shoving, grappling, disarming) carry an explicit **`Intent: [Condition]`** line on the Action Card. When targeted, the defender faces an immediate binary choice:
   - **Yield:** Accept the printed condition directly onto their active tableau. The action resolves immediately with **0 card flips, 0 Impact, and 0 physical trauma**.
   - **Resist:** Refuse the condition and defend normally (play reactive `Defend` cards + flip deck to meet `Strength`). Flipped cards generate **Impact ($I$)**. If $I \ge \text{Resilience}$, the attacker curates consequences (inflicting physical trauma or compounding vulnerability tags). If $I < \text{Resilience}$, the maneuver is deflected completely.
2. **Adventuring Time (Exploration, Social, Travel) — Structured Stakes ("The Measured Bargain vs. The Strained Push"):** Non-combat tasks formalize "Success at a Cost" through upfront agreement before touching cards:
   - **The Measured Bargain:** For routine or controlled tasks without active opposition or urgent danger, the GM offers deterministic success at a stated cost in time (expedition clock ticks), safe stamina (a fixed Fatigue card), or tool wear. No random flips, no failure state.
   - **The Strained Push:** When facing urgent hazards or active opposition, the GM sets `Color + Strength` alongside an explicit **Hazard Stake**. Flipped cards generate Impact. If $I \ge \text{Resilience}$, the hazard triggers, but the player may offer a **Narrative Concession** (sacrificing an item, gear condition, position, or secondary objective) to absorb the complication and protect their physical deck.

---

## 1. Core Ideas: Dual-Track Structured Negotiation

### 1.1. Bounded Binary Choice in Crisis Time

In the rapid cadence of combat, open-ended conversational haggling risks stalling table momentum. This proposal grounds combat negotiation in **printed card text**:

- Standard damage attacks (**Trauma Strikes**) proceed directly to the standard defense engine without negotiation prompts.
- Control attacks (**Maneuver Actions**) present a printed tactical condition (`Knocked Prone`, `Disarmed`, `Grappled`, `Off-Balance`).
- The defender's agency is preserved through a clean, 2-second tactical decision: voluntarily concede positional control to keep their physical deck untouched, or fight the maneuver off and risk bodily harm if their guard breaks.

### 1.2. Structured Stakes in Adventuring Time

Outside combat, the model widens to handle exploration, stealth, social negotiation, and environmental hazards:

- **Saying "Yes" at a Known Price:** Competent adventurers should not fail routine tasks due to unlucky card flips. If the environment is stable, the resolution establishes a fair trade-off (time, fatigue, consumable supplies) and moves forward immediately.
- **Explicit Stakes Upfront:** When danger requires a test, the complication is telegraphed _before_ cards are drawn. Players always know what is on the line.
- **Narrative Concessions:** When high Impact threatens severe bodily trauma during exploration, players can proactively negotiate to sacrifice external assets (gear, treasure, social standing, secondary objectives) to absorb the blow.

### 1.3. Ludonarrative Rationale: Momentum, Position, and Physical Integrity

In real martial encounters, fighters routinely yield to incoming force to avoid catastrophic injury—dropping into a roll when thrown, giving up ground when shoved, or releasing a trapped weapon rather than having their wrist broken.

Mechanically, this provides a clean solution to a persistent design challenge: how small tactical maneuvers can remain viable against heavily armored targets ($\text{Resilience} = 4\text{–}5$) without artificially puncturing steel plate or inflating flat numbers.

---

## 2. Mechanics in Action: How We Think They Might Work Out

### 2.1. Crisis Time: Maneuver Execution Flow

```mermaid
flowchart TD
    A["Attacker plays Maneuver Card\n(Color + Strength, Printed Intent)"] --> B{"Defender Choice\n(Yield or Resist?)"}
    B -->|"Yield (Concede)"| C["Accept Intent Condition onto Tableau\n(0 Flips, 0 Impact, 0 Trauma)\nResolution Ends"]
    B -->|"Resist (Fight it Off)"| D["Defender meets Strength\n(Play Defend cards + Flip Deck = Impact)"]
    D --> E{"Impact vs. Resilience"}
    E -->|"Impact < Resilience"| F["Maneuver Deflected!\n(No conditions, 0 trauma, just flips spent)"]
    E -->|"Impact >= Resilience"| G["Attacker Curates Consequences\n(May inflict Intent Condition OR draw physical trauma)"]
```

#### Step-by-Step Adjudication:

1. **Declaration:** The attacker plays a Maneuver Action Card, declaring `Color`, `Strength`, and the printed `Intent: [Condition]`.
2. **Defender Choice:**
   - **Option A — Yield:** The defender takes the named condition card onto their active tableau. The action ends immediately. No cards are flipped, no Impact is calculated, and no consequence draws occur.
   - **Option B — Resist:** The defender resolves defense per standard rules, playing reactive `Defend` cards from hand and flipping cards from the deck until their total meets or exceeds the attack's `Strength`.
3. **Evaluating Resistance:**
   - **Sub-Threshold Success ($I < \text{Resilience}$):** The defender's guard and armor absorb the maneuver. The maneuver glances off completely; no conditions or trauma cards enter play (the defender only spends the flipped cards as stamina).
   - **Penetrating Impact ($I \ge \text{Resilience}$):** The attempt to resist is overwhelmed. The attacker curates consequences using the standard consequence engine. The attacker may inflict the original condition, draw physical trauma cards (`Cracked Ribs`, `Sprained Wrist`), or leverage existing tags to escalate consequence severity.

---

### 2.2. Card Taxonomy & Schema Examples

Under this model, combat actions divide into two functional categories:

1. **Trauma Strikes:** Focused on raw bodily harm (`Slash`, `Overhead Cleave`, `Precision Thrust`). Printed with standard modifiers and combat tags; resolved directly via standard defense and consequence curation.
2. **Maneuver Actions:** Focused on tactical control and positioning (`Low Sweep`, `Shield Bash`, `Disarming Flourish`, `Tackle`). Printed with an explicit `intent:` block.

#### Player Action Card Example: Low Sweep

```yaml
id: low_sweep
name: "Low Sweep"
type: action
domain: physical
cost: 1
color: yellow
base_modifier: +4
tags: [melee, unarmed, maneuver]
intent:
  condition: knocked_prone
  severity: 2
rules_text: |
  Target must choose to **Yield** (suffer `Knocked Prone` immediately; 0 flips)
  or **Resist** (meet Yellow Strength; unsoaked Impact draws from Physical Severity decks).
```

#### Monster Ability Example: Cave Troll Bear Hug

```yaml
id: troll_crushing_grab
name: "Crushing Bear Hug"
type: monster_action
cost: 2
color: red
base_modifier: +8
tags: [melee, natural, grapple]
intent:
  condition: pinned_and_crushed
  severity: 2
rules_text: |
  Target must choose to **Yield** (suffer `Pinned & Crushed` immediately; 0 flips)
  or **Resist** (meet Red Strength; Impact >= Resilience allows Troll to curate
  Severity 2-3 Blunt Trauma cards).
```

---

### 2.3. Tactical Decision Dynamics

The tactical dilemma creates distinct, context-sensitive choices across different combat profiles:

| Scenario                                                                 | If Defender Yields                                                                                           | If Defender Resists                                                                                                                      | Expected Tactical Dynamic                                                                                 |
| :----------------------------------------------------------------------- | :----------------------------------------------------------------------------------------------------------- | :--------------------------------------------------------------------------------------------------------------------------------------- | :-------------------------------------------------------------------------------------------------------- |
| **Fresh Knight in Full Plate ($R=5$) vs. Goblin Trip (Yellow 11)**       | Takes `Knocked Prone`. Prone in plate exposes vulnerable joints and costs actions to stand.                  | Flips Red/Yellow to meet 11 (typically 2–3 flips, $I=2\text{–}3$). Since $I < 5$, the trip **glances off completely** with 0 conditions. | **Resisting is dominant.** The armored knight easily shrugs off minor tripping attempts from small foes.  |
| **Fresh Knight in Full Plate ($R=5$) vs. Ogre Power Slam (Red 24)**      | Takes `Hurled Prone & Dazed`. Avoids burning 6+ cards or risking broken bones.                               | Flips to meet 24 ($I \ge 5$). Breaches Resilience, allowing the Ogre to curate Severity 2–3 trauma (`Crushed Ribs`, `Fracture`).         | **Genuine dilemma.** Does the knight accept positional compromise, or risk skeletal trauma?               |
| **Exhausted / Unarmored Skirmisher ($R=2$) vs. Spear Sweep (Yellow 14)** | Takes `Knocked Prone`. Deck has only 3 cards left; yielding prevents immediate deck exhaustion and collapse. | Flipping 3–4 cards triggers a Fatigue Cycle and Defensive Collapse, generating $I \ge 4$ (Severity 2 trauma).                            | **Yielding is a survival tool.** The skirmisher sacrifices position to avoid structural injury or defeat. |
| **Hero with Combo Hand vs. Minion Tackle**                               | Takes `Grappled`. Hand remains intact for next turn's offensive masterstroke.                                | Defending burns cards from deck, accelerating deck turnover.                                                                             | **Tempo valuation.** The player weighs board position against card economy and offensive momentum.        |

---

### 2.4. Symmetrical Minion Handling: Zero Table Drag

To uphold the **10x Rule** ([constraints.md §3.1](../constraints.md#31-the-10x-rule-of-core-complexity)), GMs running minions do not need to pause to evaluate defensive trade-offs:

- **Minion Baseline:** Minions have $\text{Resilience} = 1$ and no hand of cards.
- **The Minion Yield Heuristic:** Standard minions automatically yield to player maneuver attacks. When a player plays a sweep or shove against a goblin minion, the goblin is knocked prone or thrown back instantly with zero card flips and zero GM math. Martial crowd control feels fast, fluid, and cinematic.

---

### 2.5. Integration with the Consequence Pyramid & Tag Escalation

This mechanic is additive to the [Resilience & Tag Escalation Engine](resilience-and-tag-escalation/README.md):

- **Feeds the Consequence Pyramid:** Conditions yielded onto the tableau carry active tags (e.g. `Knocked Prone` provides `Vulnerable: Head, Joints`; `Off-Balance` provides `Vulnerable: Footwork`).
- **Escalation Setup:** A player who yields to avoid an immediate hit gives the opponent tactical leverage. Subsequent attacks targeting those vulnerability tags promote drawn consequences into higher severity tiers.

---

### 2.6. Adventuring Time: Structured General Actions Flow

```mermaid
flowchart TD
    A["Player Declares Non-Combat Goal & Approach"] --> B{"GM Assesses Context & Stakes"}
    B -->|"Routine / Controlled Environment"| C["The Measured Bargain\n(Deterministic Cost: Time, Fatigue, or Gear Wear)\nNo Flips Required"]
    B -->|"Urgent / Hazardous / Opposed"| D["The Strained Push\n(GM sets Color + Strength + Hazard Stake)"]
    D --> E["Player Optionally Commits Vigilance\nFlips to meet Strength -> Impact (I)"]
    E --> F{"Impact vs. Domain Resilience (R)"}
    F -->|"Impact < R"| G["Clean Heroic Success!\n(0 Complications, only deck cards spent)"]
    F -->|"Impact >= R"| H["Stakes Triggered:\nSuffer Hazard Condition OR Offer Concession"]
```

#### Path A: The Measured Bargain ("Saying Yes at a Known Cost")

When characters operate in controlled environments with adequate time, the GM establishes a clear, deterministic cost:

- _"Assembling makeshift barricades takes 2 hours (advancing the expedition clock by 2 ticks) and costs each participant 1 Fatigue card."_
- _"Picking the lock on an unguarded warehouse strongbox takes 15 minutes and 1 flip of steady focus."_
- _"Treating a companion's wound consumes 1 unit of clean bandages and 30 minutes of downtime."_

If the party accepts the terms, the action succeeds automatically. No dice, no flips, zero random failure states.

#### Path B: The Strained Push ("Facing the Challenge")

When the task is rushed, hazardous, or actively opposed:

1. **Declare Color + Strength:** The GM sets difficulty based on standard task benchmarks (e.g., Red 18 to force an iron gate; Yellow 16 to leap a chasm; Blue 15 to decipher a coded ledger under time pressure).
2. **Declare Hazard Stake Upfront:** The GM names the potential complication before cards are touched (e.g., `Stake: Sprained Ankle (Severity 1)` or `Stake: Aroused Suspicion (Severity 1 Social)`).
3. **Commit Vigilance (Optional):** The player may commit cards from their Vigilance pool or tap relevant gear.
4. **Meet Strength & Tally Impact:** The player flips cards to meet Strength; the number of flips equals **Impact ($I$)**.
5. **Evaluate Outcome:**
   - **Sub-Threshold Success ($I < \text{Resilience}$):** Clean success; the character vaults the gap or deciphers the code without complication.
   - **Hazard Triggered ($I \ge \text{Resilience}$):** The goal is achieved, but the strain takes a toll. The GM inflicts the declared hazard, or the player offers a Narrative Concession.

#### Narrative Concessions in Play

When an exploration check triggers a severe complication, the player may offer to sacrifice an asset, gear item, or secondary goal to downgrade or negate physical harm:

- _"I flipped 4 cards leaping the chasm ($I=4$). The GM declared a `Fractured Leg`. Can I concede the heavy chest of silver we're carrying—letting it slip into the abyss—so my hands are free to catch the ledge and take only a `Bruised Shoulder` (Severity 1) instead?"_
- _"I generated 3 Impact bluffing the Seneschal. Instead of taking `Exposed Traitor`, can I offer our heirloom signet ring as an ostentatious bribe to smooth things over?"_

---

## 3. Known Concerns & Areas Needing Investigation

While the proposal offers strong tactical and narrative advantages, several mechanical interactions, edge cases, and ergonomic questions require thorough investigation and playtesting.

### 3.1. The Heavy Armor "Auto-Resist" Bias on Low-Strength Maneuvers

- **The Issue:** Against low-Strength maneuvers (e.g., Strength 10–12), a knight in full plate ($\text{Resilience} = 5$) can predict with high confidence that they will meet Strength in 2–3 flips ($I = 2\text{–}3 < 5$). Because $I < \text{Resilience}$ results in complete deflection, the knight has virtually no incentive to yield unless their deck is nearly exhausted.
- **Questions for Investigation:**
  - Does this prevent light fighters or skirmishers from ever tripping or controlling heavily armored foes unless they stack massive Strength modifiers?
  - Should maneuvers test a distinct defensive parameter (such as `Poise` or `Mobility` rather than armor soak), or should armor `Burden` reduce effective resistance against positional maneuvers?
  - Or is it desirable that heavy plate makes a combatant naturally resilient against minor tripping attempts from small foes?

### 3.2. Condition Economy and Recovery Action Friction

- **The Issue:** Yielding grants immediate immunity to physical trauma in exchange for a tableau condition (`Knocked Prone`, `Pinned`, `Disarmed`, `Off-Balance`). The viability of yielding hinges entirely on the cost to clear those conditions.
- **Questions for Investigation:**
  - If standing up from `Prone` costs 1 action out of a 2-action round, yielding trades half of the defender's subsequent turn. Does this create stasis loops where an attacker repeatedly plays cheap maneuvers to force the defender to spend actions standing up?
  - What is the appropriate recovery economy? Should minor conditions clear automatically upon taking certain basic moves (e.g., spending movement to stand up), or should clearing conditions require dedicated `Action:` recovery cards?

### 3.3. Strike vs. Maneuver Boundary & Hybrid Actions

- **The Issue:** Many martial attacks combine physical trauma with positional disruption (e.g., a shield slam that bruises ribs _and_ pushes back, or a hamstring slash that bleeds _and_ slows).
- **Questions for Investigation:**
  - If an Action Card carries both trauma damage and an `Intent:` line, how does yielding function? Does yielding accept the condition while ignoring all trauma, or does yielding only apply to dedicated control maneuvers?
  - Does maintaining a strict partition between pure Strikes and pure Maneuvers keep resolution clean, or does it feel artificially restrictive during deck construction?

### 3.4. Improvised Stunts vs. Deck-Gated Maneuvers

- **The Issue:** If maneuvers require printed `Intent:` on specific Action Cards, characters who lack those cards in hand may feel unable to attempt basic physical tactics (tackling a fleeing enemy, kicking dirt, shoving a foe off a ledge).
- **Questions for Investigation:**
  - Should there be a universal "Basic Maneuver" action available to all characters (e.g., spend 1 Stamina to attempt a generic Shove/Trip at base Strength with printed Intent)?
  - How many distinct maneuver conditions can the core game support before condition bloat clutters the physical card pool and tableau tracking?

### 3.5. Narrative Concession Economy & GM Adjudication Equivalence

- **The Issue:** In Adventuring Time, Narrative Concessions rely on players proposing asset sacrifices to mitigate complications. Without objective equivalence guidelines, adjudication risks becoming inconsistent across different tables.
- **Questions for Investigation:**
  - Can concessions be systematized with clear exchange guidelines? For example:
    - Sacrificing an item of equivalent Tier absorbs 1 Severity of bodily harm.
    - Accepting tool wear/damage negates an environmental complication.
    - Adding a tick to an expedition clock trades physical injury for time lost.
  - How do we prevent wealthy or heavily equipped characters from trivializing hazards by treating cheap gear as disposable consequence buffers?

### 3.6. Monster Intent Telegraphing vs. Tension

- **The Issue:** If monster abilities clearly declare their printed intent upfront, players have complete information when deciding whether to yield or resist.
- **Questions for Investigation:**
  - Does upfront telegraphing create engaging tactical counterplay (giving players clear agency over whether to brace or give ground), or does it diminish dramatic tension and unpredictability in monster encounters?
  - How should multi-intent or escalating beast behaviors (e.g., a wolf that drags down on round 1 and tears throat on round 2) be represented cleanly on monster cards?

---

## 4. Next Steps & Playtest Agenda

To resolve these questions, subsequent design work should focus on:

1. **Card Schema Prototype (`data/cards/`):**
   - Add an optional `intent:` field to action schemas to test drafting and syntax:
     ```yaml
     intent:
       condition: string # e.g. knocked_prone, disarmed, pinned
       severity: integer # 1 or 2
     ```
2. **Combat Playtrace Evaluation:**
   - Run simulated combat playtraces comparing pure Strikes against Maneuvers across three matchup tiers:
     - Equal tier: Light duelist vs. Light duelist.
     - Heavy asymmetry: Light skirmisher vs. Armored knight.
     - Brute challenge: Party vs. Solo Ogre / Troll.
3. **Condition Recovery Tuning:**
   - Prototype and benchmark action costs for clearing `Knocked Prone`, `Disarmed`, and `Grappled` to ensure yielding does not lead to action-lockout loops.
4. **General Action Trial:**
   - Draft 3 concrete exploration scenarios (chasm jump, lock picking under patrol, social negotiation) using the Measured Bargain vs. Strained Push framework to evaluate concession boundaries.
