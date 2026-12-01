# Core Rules

## 1. Your Deck is Your Character

Your character is defined by a 24-card deck that serves as your stamina, skill pool, and health. Every significant action expends cards. Whenever you must draw or flip from an empty deck (or voluntarily outside a resolution), perform a [[Fatigue Cycle]]: add 2 [[Fatigue]] cards (plus any [[Burden]] from heavy gear) to your expended pile, reshuffle it into a new deck, and draw or flip the required card.

### The Three Colors

The numbers in the upper left of each card represent its strength in the game's three core Colors:

- **Red (Square):** Force, Endurance, Presence, Passion, Dominion
- **Yellow (Circle):** Speed, Precision, Perception, Cunning, Finesse
- **Blue (Diamond):** Intellect, Planning, Discipline, Lore, Intrigue

_(See [Colors of Action](colors-of-action.md) for how skills and activities map to each color)._

### Anatomy of a Card

- **Color Strengths (Upper Left):** Values for Red, Yellow, and Blue.
- **Resource Cost (Upper Right):** The printed [[Cost]]—how many additional cards from hand are required to play this card as an [[Action Stack]].
- **Rules Text:** Action type, modifiers, or trigger keywords (such as [[Attack]], [[Defend]], [[Stance]], or [[Passive]]).

---

## 2. Facing a Challenge

The core of caRdPG is how you face a [[Challenge]]. Whether you are defending against an attack, scrambling up a slope, infiltrating a compound, or winning over an obstinate noble, you use the same core resolution rules.

Every [[Challenge]] has a [[Strength]] describing how difficult it is, and a [[Color]] telling you which color on your cards you use to meet it. When an enemy attacks you, they set the Strength and Color; when you attack them, you set it and they face the Challenge.

Whatever the challenge, facing it follows the same two steps:

1. **Meet the Strength:** Play cards that provide [[Strength]] in the challenge's [[Color]] at least equal to the challenge's [[Strength]].
   - **From your hand (Clean):** Play cards from your hand—or an applicable [[Action Stack]] (such as a [[Defend]] or skill card)—to add their value in the relevant [[Color]]. If your plays from hand meet the [[Strength]], you handle the challenge cleanly with no consequence.
   - **From your deck (Fracturing):** If your plays from hand do not meet the [[Strength]], flip cards from your deck one by one until your total meets or exceeds it. _(If your deck runs empty while flipping, perform a [[Fatigue Cycle]] and keep flipping.)_
2. **Suffer a Consequence:** If you had to flip any cards from your deck, look up the number of cards flipped on the **[[Severity Table]]** (default: `1` -> Minor, `2` -> Moderate, `3` -> Severe, `4+` -> Catastrophic). If a relevant mitigation card (such as armor) or the situation provides an alternate [[Severity Table]], use that table instead. Unless the table result is `None`, draw a [[Consequence]] card from the challenge- or harm-appropriate deck at that severity and suffer its effects (placing it on the table in front of you unless it specifies otherwise).

---

## 3. In Conflict: Crisis Time

Crisis Time resolves combat, chases, and tense, second-by-second struggles. Play proceeds in simultaneous rounds.

### Round Structure

1. **Plan Step:** Each player draws 2 cards from their deck. Secretly choose your play for the round:
   - **Play an Action:** Commit an Action card from hand (such as an [[Attack]] or [[Stance]]) along with additional cards from hand equal to its printed [[Cost]] to form an [[Action Stack]].
   - **Pass:** Take no action this round to conserve cards (allowing you to build a larger hand for big attacks, active defense, or opportunistic openings).
   - _Movement:_ Narrative positioning and maneuvering are integral parts of your declared action intent.
2. **Resolve Step:** All participants reveal their actions simultaneously, declaring targets and [[Color]]:
   - **Divert (Optional):** Any actor whose action has a [[Divert]] number may cancel it and redirect its cards into defense instead (see [Diverting an Action](#diverting-an-action)).
   - **Resolve Attacks & Defenses:** All committed actions resolve in parallel. Defenders face incoming attacks using cards from hand, diverted cards, and/or reactive [[Defend]] Action Stacks, flipping from their deck for any remainder. All suffered consequences take effect simultaneously at the end of the Resolve Step.
3. **Cleanup:** Discard all cards played, diverted, defended with, or flipped during the round to your expended pile, unless an active card specifies otherwise (such as persistent Stances).

### Attack Actions

To attack, play an Attack card from your hand into an [[Action Stack]] with additional cards from your hand equal to its printed [[Cost]]. The colored icon on the Attack card indicates the attack's [[Color]]. The attack's [[Strength]] equals the sum of that Color on all cards in the stack, plus the top card's printed modifier. The target must then face the attack (see [Facing a Challenge](#2-facing-a-challenge)).

_(To improvise maneuvers without a printed Action card, see the [Narrative Actions Module](modules/narrative-actions.md))._

### Diverting an Action

When simultaneous reveals show an incoming threat you cannot afford to trade with, you may **[[Divert]]** your committed [[Action Stack]] if its top card has a `Divert:` number in its footer (cards without a `Divert:` number cannot be diverted and commit automatically).

Diverting cancels your action and lets you spend the cards from that stack to defend against incoming attacks alongside cards from your hand. Diverted cards do not return to your hand; any left unused are still expended in Cleanup.

If two actors' decisions depend on each other, the one with the lower `Divert:` number decides first (higher numbers are nimbler and decide later). Resolve ties with simultaneous blind commitment.

### Transitions

- **Entering Crisis:** Pick up your [[Vigilance]] pool (both face-down cards and any readied card) as your starting hand for Round 1.
- **Exiting Crisis:** When tension breaks, all characters discard any cards remaining in hand to their expended pile.

---

## 4. In Exploration: Adventuring Time

Adventuring Time is used for travel, investigation, dungeon exploration, and downtime.

### Vigilance

You do not hold a hand during Adventuring Time. Instead, you maintain **[[Vigilance]]** as a pool of 0 to 4 cards on the table:

- **Face-Down Cards:** Dealt from the top of your deck and kept face down. Outside of crisis (and before a challenge or sudden hazard begins) you may deal additional cards to your Vigilance pool from your deck (up to 4). Unexpected traps and sudden hazards always use your current standing Vigilance.
- **Readied Card:** Up to 1 card in your Vigilance pool may be kept face up as a **readied card**. You may search your deck for this card by spending roughly one minute of quiet focus outside of crisis. This can be a high-value card for rapid reactions or a specific technique you plan to unleash.
- **Paying for Vigilance:** Maintaining combat alertness burns mental stamina. Roughly every in-game hour (or as time advances on the road or on watch), all characters pay for vigilance:
  1. Discard your Vigilance pool to your expended pile. _(To retain a readied card, discard 2 cards from the top of your deck to your expended pile instead)._
  2. Set a new Vigilance level (0 to 4), or leave your old one.
  3. Deal cards face down from your deck back to your chosen Vigilance level.

### General Challenges

Tasks with meaningful stakes outside combat (climbing a cliff, picking a lock, calming a beast) or sudden hazards are resolved as [[Challenges]]. Resolution assumes competence: meeting the Strength from your lifted hand succeeds cleanly, while flipping from your deck means pushing past your comfortable limit into risk and complications.

The GM or a card sets the [[Color]] and [[Strength]], and you [Face the Challenge](#2-facing-a-challenge):

1. **Pick Up Cards:** Choose how many cards from your [[Vigilance]] pool (`0` up to your current Vigilance) to lift into your hand _before_ looking at any face-down cards. You may freely choose whether to include a face-up [[Readied Card]]; uncommitted cards stay on the table.
2. **Resolve or Bail Out:** Face the obstacle using [Facing a Challenge](#2-facing-a-challenge). Outside of a crisis, when the situation allows safely abandoning the attempt, you may bail out after looking at your lifted hand (suffering no consequence, paying only the lifted cards and narrative time) or after any deck flip (checking the [[Severity Table]] for the cards flipped so far).
3. **Flush & Refill:** Expend _all_ cards you lifted (including any unplayed cards) and any cards you flipped, then deal face-down cards from your deck to refill your [[Vigilance]] pool back to its chosen level.

When warranted by situation, equipment, or preparation, the GM may allow you to use an alternate [[Severity Table]] in resolution.
