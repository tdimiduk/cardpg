# Core Rules Patch: Action Resolution Engine

Patch for `design/rules/core-rules.md` (replaces Step 3 of `## 2. Facing a Challenge`, and updates `### Defend Actions`, `### General Actions`, and `### Keywords and Timing`), integrating **Resilience & Tag Escalation**.

---

## Action Resolution

When an attack or obstacle targets you, resolve in four steps:

1. **Determine Impact:** Meet incoming [[Strength]] with [[Defend]] cards from hand and/or deck flips into a **flipped stack**. The count of cards in your flipped stack is the attack's [[Impact]].
2. **Draw Consequences:** Draw 1 [[Consequence]] card per point of Impact. Fill each [[Severity]] up to the defender's [[Resilience]] (baseline 2, modified by armor or traits) before drawing from the next, starting at Severity 1.
   - _Active Conditions:_ Check the defender's active conditions for `[[Vulnerable]]` tags or other rules that modify consequence draws (such as redrawing duplicates; see [Keywords and Timing](#keywords-and-timing)).
3. **Curate:** If you have fewer than **2** drawn cards, the blow glances off with no effect (return any drawn cards to their decks). Otherwise, the attacker chooses **2 cards** from the drawn cards to offer to the defender, returning any unchosen cards to their decks.
4. **Suffer:** The defender chooses and suffers **1 consequence** from the offered cards. _(If multiple attacks resolve against a defender in the same round, all suffered consequences enter play simultaneously at the end of the round)._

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
4. **Resolve Consequences:** Resolve your Impact against your domain [[Resilience]] (baseline 2) using the appropriate domain consequence deck. If you have fewer than 2 drawn cards, you succeed cleanly with zero complications.
5. **Flush:** If you picked up your Vigilance pool, discard remaining hand cards and flush back to your chosen Vigilance level.

---

### Keywords and Timing

Add

- **`Vulnerable: [Tags]`:** Lists compromised tags on an active condition. During Step 2 of Action Resolution, each active condition may exploit at most 1 drawn card of matching or lower [[Severity]] that shares a tag with its `[[Vulnerable]]` list: place that drawn card onto the condition to draw 1 additional card from the next higher Severity deck. Placed cards return to the drawn cards before Step 3 curation.
