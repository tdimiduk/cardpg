# Resilience & Tag Escalation: Evaluation

This document tracks the advantages, disadvantages, invariants, and open design questions for the Resilience & Tag Escalation proposal suite.

---

# Disadvantages & Known Risks

## 1. More Complex Consequence Resolution Procedure

- Replaces simple division ($\lfloor I / D \rfloor$) and a row grid with a multi-step drafting market (Impact tally $\to$ threshold check $\to$ candidate draw $\to$ vulnerability exploitation $\to$ curate Resilience $\to$ suffer 1).
- Introduces two major player decision points per exchange (attacker curation and defender consequence selection) plus intermediate tag-matching steps, which may add friction and slow down Crisis Time resolution.

## 2. Heavy Card Draws & Deck-Handling Overhead

- Drawing 1 card per point of Impact plus tag promotions pulls a large volume of cards from the consequence decks in heavy exchanges or combined attacks.
- Even with sub-threshold hits ($I < \text{Resilience}$) cleanly skipping draws, a penetrating hit against $\text{Resilience}=4\text{–}5$ pulls 4–8 cards at a time, resulting in frequent deck depletion, card reading, and reshuffling.

## 3. Additional Consequence Deck (Severity 4)

- Adds a 4th severity level (`Severity 4: Taken Out / Climax Clock`), requiring 1 additional physical deck per domain/harm type on the table.

## 4. GM Cognitive Load & Priority Adjudication

- When running monsters attacking players, the GM must actively curate candidate cards ("I Cut"), or rely on printed `Priority (1–5)` ratings to sort cards mechanically, which risks turning a narrative choice into procedural math.

## 5. Minion Handling

- While `Resilience 1` makes minions drop on terminal severities and eliminates drafting curation, it remains slightly fiddlier than legacy `Resilience 0` when tracking intermediate hits.

---

# Advantages

## 1. Solves Unified Doom / Harm Bleed

- Decouples harm progression from an abstract global track.
- Non-lethal consequences (social embarrassment, minor fatigue, or fleeting footing setbacks) no longer advance a character toward lethal physical trauma.

## 2. Incremental Impact Matters

- Once an attack meets the threshold ($I \ge \text{Resilience}$), every individual additional point of Impact draws an extra candidate card, giving the attacker direct curation leverage (squeezing out softer outcomes, hunting key vulnerability tags, or climbing severity levels).

## 3. High Defender Agency ("You Choose")

- Defenders actively decide which consequence to absorb, giving them tactical agency on every penetrating hit even when caught with an empty hand or without reactive Defend cards.

## 4. Stat Consolidation (One Stat Instead of Two)

- Collapses two separate character/armor stats (`Defense` and `Resilience`) into a single intuitive parameter: **Resilience**.
- Resilience simultaneously governs the initial penetration threshold ($I < \text{Resilience}$ does not penetrate) and the per-severity capacity required to escalate into higher severities.

## 5. Emergent Multi-Attacker & Swarm Tactics

- Attackers naturally choose between presenting cards separately (inflicting multiple simultaneous Severity 1 conditions on lightly armored targets) or combining drawn candidate cards into a single shared set to crack heavy armor ($\text{Resilience} = 4\text{–}5$) without escalating card severity.

---

# Stays About the Same

## Initial "Cracking the Shell"

- Getting past armor/poise to deliver an initial consequence remains roughly comparable to canon `Defense` (e.g., Full Harness shifts from `Defense 4` to `Resilience 5`).
- However, once initial conditions land on the table, follow-up hits penetrate much faster due to tag vulnerability escalations.
