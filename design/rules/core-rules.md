# Core Rules

## 1. Your Character & Cards

Your character is defined by a **24-card deck** that serves as your skill pool, active poise, and stamina reserve. During play, cards move between four zones:

- **Deck (Face Down):** Your remaining stamina reserve.
- **Hand:** Your immediate poise, focus, and tactical options.
- **Expended Pile (Face Up):** Cards spent, played, or flipped since your last reshuffle.
- **Table:** Persistent equipment, active [[Stance]]s, and suffered [[Consequence]]s.

**[[Fatigue Cycle]]:** Whenever you must draw or flip from an empty deck (or voluntarily outside a resolution), add 2 [[Fatigue]] cards (`1` in all Colors)—plus additional [[Fatigue]] equal to your equipment's [[Burden]]—to your expended pile, reshuffle it into a new deck, and continue drawing or flipping.

### The Three Colors

The numbers in the upper left of each card measure its strength in the three core [[Colors]]:

- **Red (Square):** Force, Endurance, Presence, Passion, Dominion
- **Yellow (Circle):** Speed, Precision, Perception, Cunning, Finesse
- **Blue (Diamond):** Intellect, Planning, Discipline, Lore, Intrigue

_(See [Colors of Action](colors-of-action.md) for how skills and activities map to each Color.)_

### Anatomy of a Card

- **Color Strengths (Upper Left):** Values for Red, Yellow, and Blue.
- **Resource Cost (Upper Right):** Printed [[Cost]]—how many additional cards from hand are required to **play** this card for its rules text.
- **Rules Text:** Keyworded abilities (such as [[Attack]], [[Action]], [[Reaction]], [[Task]], or [[Approach]]) and modifiers. If a card's rules text contradicts these core rules, the card takes precedence.

### Spending vs. Playing Cards

Cards in your hand are used in two ways:

- **Spend (For Numbers):** Spend a card from hand solely for its printed Color value (or to pay another card's [[Cost]]), ignoring its own [[Cost]] and rules text.
- **Play (For Rules Text):** To use a card's keyworded ability when applicable, form a **[[Stack]]** by playing that card together with additional cards from hand equal to its printed [[Cost]].

---

## 2. Facing a Challenge

Whether defending against an attack, scaling a cliff, infiltrating a compound, or winning over an obstinate noble, obstacles and threats are resolved as **[[Challenge]]s**.

Every [[Challenge]] has a **[[Strength]]** (how difficult or forceful it is) and a **[[Color]]** (which Color on your cards applies). When an actor attacks, their action sets the Strength and Color and the target faces the Challenge; otherwise, the GM or a card sets them.

Facing any [[Challenge]] follows two steps:

1. **Meet the Strength:** Generate [[Strength]] in the challenge's [[Color]] at least equal to the challenge's [[Strength]].
   - **Commit from Hand:** First, spend any number of cards from your hand for their value in that [[Color]], and/or play an applicable [[Stack]] (such as a [[Reaction]] against an incoming threat or an [[Approach]] during a Deliberate Challenge). If your total from hand meets or exceeds the [[Strength]], you handle the challenge cleanly with no consequence beyond the cards you spent.
   - **Flip from Deck:** If your total from hand falls short, flip cards from the top of your deck one by one—adding each card's value in that [[Color]] until your combined total meets or exceeds the [[Strength]]. _(If your deck runs empty while flipping, perform a [[Fatigue Cycle]] and keep flipping.)_
2. **Suffer a Consequence:**
   - **Determine Severity:** Count the cards flipped from your deck. By default, your [[Consequence]]'s **[[Severity]]** equals the number of cards flipped, unless applicable mitigation (such as armor on the table) or the situation provides a **[[Severity Table]]** or modifier that changes it.
   - **Draw Consequence:** Draw a [[Consequence]] card of that severity from the appropriate consequence deck and apply its effects (placing it on the table in front of you unless it specifies otherwise).

---

## 3. In Exploration: Adventuring Time

Adventuring Time covers travel, exploration, investigation, social scenes, and downtime. Outside of [[Crisis Time]], you do not hold a standing hand.

### Vigilance

You maintain **[[Vigilance]]** as a pool of `0` to `4` cards on the table representing standing alertness against sudden danger:

- **Face-Down Cards:** Dealt from the top of your deck without looking at them. Whenever you are unpressured (before a sudden hazard or crisis begins), you may deal additional face-down cards from your deck to raise your Vigilance up to `4`.
- **Readied Card:** Up to `1` card in your Vigilance pool may be kept face up as a **[[Readied Card]]**. By spending roughly one minute of quiet focus, you may search your deck for a card to place as your Readied Card.
- **Paying for Vigilance:** Maintaining alertness burns stamina. Roughly every hour all characters refresh Vigilance:
  1. Expend your Vigilance pool. _(To keep a Readied Card on the table, expend 2 cards from the top of your deck instead of expending that card.)_
  2. Set your Vigilance level (`0` to `4`) and deal face-down cards from your deck up to that total.

### Adventuring Challenges & Tasks

Non-crisis obstacles with meaningful stakes and sudden hazards are resolved by [Facing a Challenge](#2-facing-a-challenge). A challenge's **[[Size]]** sets the maximum number of cards you may draw into your temporary hand for the attempt (default `Size 4`; tight windows may be smaller, while sustained endeavors may allow a larger `Size`).

- **Deliberate Challenges** _(tasks you initiate with time to focus, such as climbing a slope, picking a lock, or persuading an envoy)_:
  1. **Draw Focus:** Leave your face-down [[Vigilance]] cards on the table. Choose up to [[Size]] cards (`0` to [[Size]]) for a temporary hand, optionally including your [[Readied Card]], and drawing the rest from your deck.
  2. **Resolve or Bail Out:** Look at your temporary hand and [Face the Challenge](#2-facing-a-challenge). Whenever the situation allows safely abandoning the attempt, you may bail out after viewing your hand (suffering no consequence, losing only the drawn cards and time) or after any deck flip (suffering a consequence for the cards flipped so far).
  3. **Expend:** Expend all cards from your temporary hand (whether spent or not) and any flipped cards. _(If you used your [[Readied Card]], deal 1 face-down card from your deck to restore your [[Vigilance]] pool.)_
- **Sudden Hazards** _(unexpected traps, rockfalls, or snap dangers with no time to prepare)_:
  - Instead of drawing from your deck, choose how many cards (`0` up to your current [[Vigilance]]) to lift from your Vigilance pool _before_ looking at any face-down cards. Resolve the challenge, expend all lifted and flipped cards, and deal face-down cards from your deck to refill your Vigilance pool to its current level.
- **Tasks:** Cards with a **[[Task]]** ability (such as resting to clear [[Fatigue]] or treating an injury) are performed during Adventuring Time by spending the listed time and resolving a Deliberate Challenge if the Task specifies a [[Color]] and [[Strength]].

---

## 4. In Conflict: Crisis Time

Crisis Time resolves combat, chases, and tense, second-by-second struggles in simultaneous rounds.

### Transitions

- **Entering Crisis:** Crisis Time begins when opposing sides actively engage or contest an immediate threat. Pick up your entire [[Vigilance]] pool (face-down cards and any [[Readied Card]]) as your starting hand before Round 1.
  - _Surprise:_ An actor caught completely unaware skips Round 1's **Plan Step**—drawing no cards and declaring no action, defending in Round 1 only with their starting hand from [[Vigilance]].
- **Exiting Crisis:** When immediate tension breaks, expend all cards remaining in hand, set a [[Vigilance]] level (`0` to `4`), and deal face-down cards from your deck to fill it.

### Round Structure

1. **Plan Step:** Each participant draws 2 cards from their deck, then secretly chooses their play for the round:
   - **Declare an Action:** Play an applicable card from hand (such as an [[Attack]] or [[Action]]) into a [[Stack]] with additional cards from hand equal to its printed [[Cost]], secretly choosing any required target.
   - **Pass:** Declare no action, conserving your hand to face incoming challenges or for future rounds.
2. **Resolve Step:** All participants simultaneously reveal their committed [[Stacks]] and targets. _(Remaining hand cards stay hidden, though hand count is public.)_
   - **Divert (Optional):** Threatened actors whose committed action has a `Divert:` number may cancel their action to defend instead, deciding in ascending `Divert:` order (see [Diverting an Action](#diverting-an-action)).
   - **Resolve Actions & Challenges:** All remaining committed actions resolve in parallel. Targets [Face Incoming Challenges](#2-facing-a-challenge) (allocating hand and diverted cards across multiple incoming threats as they choose). All suffered [[Consequences]] take effect simultaneously at the end of the Resolve Step.
3. **Cleanup:** Expend all cards played in actions, spent, diverted, or flipped during the round to your expended pile.

_Positioning & Movement:_ By default, positioning is resolved narratively (theater of the mind). You may move a short distance (a step or two) for free alongside any action or pass to engage a nearby target; covering larger ground, crossing obstacles, or disengaging from close quarters requires an [[Action]] and possibly spending 1 or 2 cards if you would have to run or sprint to cover that distance in 2–3 seconds.

### Attack Actions

Playing an [[Attack]] card forms a [[Stack]] whose [[Color]] is indicated by the Attack card's icon and whose [[Strength]] equals the sum of that Color across all cards in the stack plus any printed modifier. The target must [Face the Challenge](#2-facing-a-challenge).

_(To improvise maneuvers without a printed Action card, see the [Narrative Actions Module](modules/narrative-actions.md).)_

### Diverting an Action

When you face an incoming threat after simultaneous reveals, you may **[[Divert]]** your committed [[Stack]] if its top card has a `Divert:` number in its footer.

Diverting cancels your action and lets you spend or play the cards from that stack to face incoming challenges this round alongside your hand. Diverted cards do not return to your hand; any left unspent are expended in Cleanup.

If actors' decisions depend on one another, resolve them in ascending `Divert:` order—lowest decides first, highest (nimbler) decides later. Resolve ties by simultaneous secret commitment.
