# Core Rules Patch: Action Resolution Engine

Patch for `design/rules/core-rules.md` (replaces Step 3 of `## 2. Facing a Challenge`, updates `### Defend Actions`, `### General Actions`, and `### Keywords and Timing`, and adds `## Appendix: Multiple Attackers`), integrating **Resilience & Tag Escalation**.

---

## Action Resolution

When an attack or obstacle targets you, resolve in four steps:

1. **Determine Impact:** Meet incoming [[Strength]] with [[Defend]] cards from hand and/or deck flips into a **flipped stack**. The count of cards in your flipped stack is the attack's [[Impact]].
2. **Draw Consequences:** Draw 1 [[Consequence]] card per point of Impact. Fill each [[Severity]] up to the defender's [[Resilience]] (baseline 2, modified by armor or traits) before drawing from the next, starting at Severity 1. If total Impact is less than Resilience ($I < \text{Resilience}$), the blow glances off armor or guard with no effect (0 cards drawn).
   - _Vulnerability Escalation:_ If the defender has active conditions with `[[Vulnerable]]` tags on their tableau, the attacker may exploit them to draw higher-severity cards (see [Keywords and Timing](#keywords-and-timing)).
3. **Curate:** The attacker chooses cards equal to the defender's Resilience from the drawn cards to present to the defender, returning any unchosen cards to their decks.
4. **Suffer:** The defender chooses and suffers **1 consequence** from the cards presented.

_(When multiple attackers target the same defender in a single round, see [Appendix: Multiple Attackers](#appendix-multiple-attackers))._

---

### Defend Actions

When targeted by an attack during Crisis Time, you face the strike by meeting its [[Strength]]:

1. **Defend from Hand (Optional):** Play an applicable [[Defend]] [[Action Stack]] from hand (paying printed [[Cost]]). The card's rules text modifies the defense or adds Strength.
2. **Flip from Deck:** If Strength is not yet met, flip cards from your deck one by one into a **flipped stack** until cumulative [[Color]] value meets or exceeds the attack's Strength.
3. **Count Impact:** The number of cards in your flipped stack is the attack's [[Impact]].
4. **Resolve Consequences:** Resolve the attack's Impact against your [[Resilience]] using the 4-step Action Resolution above.

---

### General Actions

Outside Crisis Time, tasks with meaningful stakes resolve as [[General Actions]]:

1. The GM declares the challenge's [[Color]] and [[Strength]].
2. **Commit Vigilance (Optional):** You may resolve using deck flips alone or pick up your [[Vigilance]] pool to play a relevant [[Action Stack]] or substitute high-value cards from hand into the flipped stack.
3. **Meet Strength & Count Impact:** Flip cards from your deck to meet the Strength. The count of cards flipped is your [[Impact]].
4. **Resolve Consequences:** If your Impact reaches your domain [[Resilience]] (baseline 2), the GM draws from the appropriate domain consequence deck and presents cards equal to your Resilience; you choose and suffer 1 consequence. If your Impact is below your Resilience, you succeed cleanly with zero complications.
5. **Flush:** If you picked up your Vigilance pool, discard remaining hand cards and flush back to your chosen Vigilance level.

---

### Keywords and Timing

Add

- **`Vulnerable: [Tags]`:** Lists compromised tags on an active condition. During Step 2 of Action Resolution, each active condition may exploit at most 1 drawn card of matching or lower [[Severity]] that shares a tag with its `[[Vulnerable]]` list: place that drawn card onto the condition to draw 1 additional card from the next higher Severity deck. Placed cards return to the drawn cards before Step 3 curation.

---

## Appendix: Multiple Attackers

When multiple attackers strike the same target in the same round during Crisis Time, each attack is faced individually, but attackers may coordinate how their drawn cards are presented:

1. **Draw Per Attack:** Each attacker determines [[Impact]] and draws cards strictly based on their individual attack's Impact. [[Severity]] is determined per attack, never by combining Impact: an individual attack must fill Severity 1 on its own to draw higher-severity cards.
2. **Present Separately or Combine:** Attackers targeting the same defender choose whether to present their cards separately or combine their drawn cards:
   - **Present Separately:** Each attack with drawn cards equal to or exceeding the defender's [[Resilience]] may present its own set of cards equal to Resilience, forcing the defender to choose and suffer 1 consequence from each presentation.
   - **Combine Drawn Cards:** Multiple attackers may combine their drawn Severity 1 cards into a single shared set before curating down to the defender's Resilience. This allows multiple sub-threshold attacks ($I < \text{Resilience}$) to draw and combine Severity 1 cards to reach Resilience, or combines surplus cards for sharper curation. Combining drawn cards **never increases the Severity** of the cards drawn.
3. **Curate and Suffer:** For each presentation, the attacking side curates cards equal to the defender's Resilience, and the defender chooses and suffers 1 consequence. All suffered consequences enter play simultaneously at the end of the round.
