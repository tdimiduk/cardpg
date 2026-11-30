# Core Rules Patch: Defend from Hand + Divert

Patch for `design/rules/core-rules.md` integrating **Defend from Hand + Divert** (paired with Impact-to-Severity Threshold Tables).

- **Updates:** `### Anatomy of a Card`, `## 2. Facing a Challenge`, `### Round Structure`, `### Defend Actions`, `### Vigilance` (note), and `### General Actions`.
- **Mainlines:** `design/rules/modules/selective-commitment.md` into `### General Actions`.

---

## Updates to `### Anatomy of a Card`

Replace the bullet list in `### Anatomy of a Card` with:

- **Color Strengths (Upper Left):** Values for Red, Yellow, and Blue.
- **Resource Cost (Upper Right):** The printed [[Cost]]—how many additional cards from hand are required to play this card as an [[Action Stack]].
- **Rules Text:** Action type, modifiers, or trigger keywords (such as [[Attack]], [[Defend]], [[Stance]], or [[Passive]]).
- **`Divert:` Footer (Optional):** A 2-digit number from `1` to `99` (e.g., `Divert: 45`, `Divert: 82`) indicating how far into the action you can still redirect it into defense during the Resolve Step (higher is nimbler and decides later). Cards without a `Divert:` footer cannot be diverted and commit automatically.

---

## Replaces `## 2. Facing a Challenge`

Whenever you face a challenge—whether it is an enemy attack, a crumbling ruin, or an iron door—resolution is **defender-centric**. The person facing the pressure is always the one who spends cards, flips from their deck, and absorbs the outcome:

- **Facing an Enemy Attack:** When an enemy strikes, they set the [[Strength]]; _you_ meet the blow, absorb the [[Impact]], and suffer any [[Consequences]]. (When _you_ attack an enemy, you set the Strength, and _they_ face it).
- **Weathering an Environmental Hazard:** When a crumbling ledge gives way or a trap springs, the environment presents a [[Strength]] that you must endure.
- **Tackling an Obstacle:** When you climb a wall, pick a lock, or sprint past guards, the task sets a [[Strength]] representing the physical or mental effort required to succeed.

Whatever the challenge, facing it follows the same four steps:

1. **Meet the Strength from Hand:** The threat or task presents a target [[Strength]] in a specific [[Color]]. You aim to meet the challenge's [[Strength]] with cards from your hand each contributing their value of the relevant color and/or play an applicable [[Action Stack]] (such as a [[Defend]] or skill card) and follow its instructions.
2. **Flip the Remainder (`Impact`):** If Strength is not yet met, flip cards from your deck one by one until the total meets or exceeds the remaining Strength. Your [[Impact]] is the number of cards you had to flip to finish meeting the strength.
3. **Suffer Consequences:** If your resolution ends with any impact, you take a consequence of severity equal to that number. If you have a relevant mitigation card (for example armor), it can give you a [[Threshold Table]] to look at instead to determine the consequence you take.
   - Severity interpretation: 1 -> Minor, 2 -> Moderate, 3 -> Severe, 4+ -> Catastrophic.
4. **The Fatigue Cycle:** When you must draw or flip a card and your deck is empty—or voluntarily outside a resolution—perform a Fatigue Cycle: add 2 [[Fatigue]] cards (plus your [[Burden]] from heavy gear) to your expended pile, reshuffle it into a new deck, and draw or flip the required card.

---

## Replaces `### Round Structure` (under `## 3. In Conflict: Crisis Time`)

1. **Plan Step:** Each player draws 2 cards from their deck. Secretly choose your play for the round:
   - **Play an Action:** Commit an Action card from hand (such as an Attack or Stance) along with additional cards from hand equal to its printed [[Cost]] to form an [[Action Stack]].
   - **Pass:** Take no action this round to conserve cards (allowing you to build a larger hand for big attacks, active defense, or opportunistic openings).
   - _Movement:_ Narrative positioning and maneuvering are integral parts of your declared action intent.
2. **Resolve Step:** All participants reveal their actions simultaneously, declaring targets and Colors:
   - **Divert Option:** Any actor who played a card with a [[Divert]] option may cancel their action and divert the cards from that [[Action Stack]] to defend instead. Diverted cards do not return to your hand. Any not used to defend are still expended in Cleanup. If your decision depends on another actor's decision, the one with the lower `Divert:` number decides first (resolve ties with simultaneous blind commitment).
   - **Resolve Attacks & Defenses:** All committed actions resolve in parallel. Defenders meet incoming Strength from hand (and/or cards from a diverted stack and any [[Defend]] stacks) and flip from deck for any remainder. All suffered consequences take effect simultaneously at the end of the Resolve Step.
3. **Cleanup:** Discard all cards played, diverted, defended with, or flipped during the round to your expended pile, unless an active card specifies otherwise (such as persistent Stances).

---

## Replaces `### Defend Actions` (under `## 3. In Conflict: Crisis Time`)

When targeted by an attack during Crisis Time, you face the strike by meeting its [[Strength]] in the declared [[Color]] (see [Facing a Challenge](#2-facing-a-challenge)):

1. **Active Defense from Hand:** Expend any cards from your hand—and/or cards from a diverted [[Action Stack]]—to contribute their value in the attack's [[Color]] at 0 [[Impact]]. You may also play an applicable [[Defend]] card as an [[Action Stack]] (paying its printed [[Cost]]) to apply its printed modifier, alternate-Color defense, or reversal text (e.g., `Riposte`).
2. **Flip from Deck (`Impact`):** If Strength is not yet met, flip cards from your deck one by one until the total meets or exceeds the attack's Strength.
3. **Suffer Consequences:** The number of cards you flipped is your [[Impact]]. Apply any applicable armor or trait qualifiers, and resolve the resulting consequence (using your [[Threshold Table]] if one applies).

---

## Updates to `### Vigilance` (under `## 4. In Exploration: Adventuring Time`)

- **Reactive Hazards:** Unexpected traps, ambushes, and sudden hazards strictly use your current standing [[Vigilance]] pool (0 to 4 cards).
- **Readied Card Tutoring:** Spending roughly one minute of quiet focus outside crisis to search your deck for 1 Readied Card lets specialists reliably bring signature non-crisis Action or skill cards to bear when unpressured.

---

## Replaces `### General Actions` (under `## 4. In Exploration: Adventuring Time`)

Tasks with meaningful stakes outside combat (climbing a cliff, picking a lock, calming a beast) are resolved as [[General Actions]]. Resolution starts from a **presumption of competence**: your lifted hand represents your baseline window of clean success, while deck flips represent pushing past your comfortable limit into risk and complications.

The GM declares the challenge's [[Color]], [[Strength]], and, if applicable, an alternate [[Threshold Table]] (when warranted by situation, equipment, skills, or player-pitched preparation):

1. **Decide your effort commitment:** Declare how many cards ($0$ to your current [[Vigilance]]) you are committing to the attempt and lift them into your hand _before_ inspecting face-down cards. Uncommitted cards (including an undisturbed Readied Card) remain on the table.
2. **Meet Strength from Hand:** Play an [[Action Stack]] if you want, and/or total the strength of your lifted cards in the relevant [[Color]].
   - **Clean Success:** If your lifted hand meets or exceeds the target [[Strength]], you succeed cleanly with `0` [[Impact]].
   - **Break Off Before Flipping:** If your lifted hand falls short, you can break off your attempt after looking at your cards if you don't like what you see. You suffer `0` [[Impact]], pay the lifted cards as expended stamina, and accept any narrative time or situational shift.
3. **Push Through (Deck Flips):** If you choose to press on, flip cards from your deck one by one until the total meets or exceeds the target [[Strength]].
   - When the situation allows safely abandoning your attempt, you may stop after any flip and resolve only the [[Impact]] accumulated so far.
4. **Suffer Consequences:** The number of cards you flipped is your [[Impact]]. Resolve the resulting consequence (using the task's [[Threshold Table]] if one applies); consequences will be appropriate complications based on the domain of what you were attempting.
5. **Flush & Refill:** Discard any unplayed cards from your lifted hand to your expended pile, then deal face-down cards from your deck to refill your [[Vigilance]] pool back to its chosen level.
