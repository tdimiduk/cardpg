# Core Rules

In caRdPG, you play with a personal deck of cards instead of dice—it is your skills, your focus, and your stamina all at once. Play moves between [[Adventuring Time]] (exploration, investigation, and downtime) and [[Crisis Time]] (fast, simultaneous combat and conflict). In both modes, incoming attacks, hazards, and difficult tasks all resolve through a single core procedure: facing a [[Challenge]].

## 1. Your Character & Cards

Your character is defined by a 24-card deck that serves as your skill pool, active poise, and stamina reserve. During play, cards move between four zones:

- **Deck (Face Down):** Your remaining stamina reserve.
- **Hand:** Your immediate poise, focus, and tactical options.
- **Expended Pile (Face Up):** Your spent effort. To [[expend]] a card is to move it to your [[Expended Pile]] (from your hand, the table, or the top of your deck, as specified).
- **Table:** Persistent equipment, active [[Stances]], and suffered [[Consequences]].

### The Three Colors

The numbers in the upper left of each card are values for each of the three core [[Colors]]:

- **Red (Square):** Force, Endurance, Presence, Passion, Dominion
- **Yellow (Circle):** Speed, Precision, Perception, Cunning, Finesse
- **Blue (Diamond):** Intellect, Planning, Discipline, Lore, Intrigue

_(See [Colors of Action](colors-of-action.md) for how skills and activities map to each Color.)_

### Anatomy of a Card

- **Color Values (Upper Left):** Values for [[Red]], [[Yellow]], and [[Blue]].
- **Cost (Upper Right):** How many additional cards from hand are required to play this card as a [[Stack]].
- **Rules Text:** Keyworded abilities and modifiers. If a card's rules text contradicts these core rules, the card takes precedence. _(See [Reading the Cards](reading-the-cards.md) for card syntax.)_

To use a card's playable ability (such as an [[Attack]], [[Defend]], or [[Approach]]), play it as a [[Stack]] together with additional cards from hand equal to its printed [[Cost]]. Many Stacks generate a [[Strength]] or total equal to the sum of the relevant [[Color]] across all cards in the Stack plus any printed modifier. Cards used to pay another card's [[Cost]] or played directly when facing a [[Challenge]] contribute only their value in the relevant [[Color]] (unless their rules text specifies otherwise).

### Fatigue Cycle

Whenever you must draw, flip, or [[expend]] from an empty deck, perform a [[Fatigue Cycle]]: add `2` [[Fatigue]] cards (`1` in all [[Colors]]) plus additional [[Fatigue]] equal to your equipment's [[Burden]] to your [[Expended Pile]], reshuffle it into a new deck, and continue drawing, flipping, or [[expending]].

---

## 2. Facing a Challenge

Whether defending against an attack, scaling a cliff, infiltrating a compound, or winning over an obstinate noble, obstacles and threats are resolved as [[Challenges]].

Every [[Challenge]] has a [[Strength]] (how difficult or forceful it is) and a [[Color]] (which Color on your cards applies), set by an opposing actor's action, a card, or the GM.

Facing any [[Challenge]] follows two steps:

1. **Meet the Strength:** Reach a total in the challenge's [[Color]] at least equal to its [[Strength]].
   - **Play from Hand:** First, play any number of cards from your hand for their value in that [[Color]] (no [[Cost]] required) and/or play up to one applicable [[Stack]]. If your total from hand meets or exceeds the [[Strength]], you handle the challenge cleanly with no consequence beyond the cards you played.
   - **Flip from Deck:** If your total from hand falls short, flip cards from the top of your deck one by one—adding each card's value in that [[Color]] until your combined total meets or exceeds the [[Strength]]. _(If your deck runs empty while flipping, perform a [[Fatigue Cycle]] and keep flipping.)_
2. **Suffer a Consequence:**
   - **Determine Severity:** Count the cards flipped from your deck. By default, your [[Consequence]]'s [[Severity]] equals the number of cards flipped (`1` Minor, `2` Moderate, `3` Severe, `4+` Catastrophic), unless applicable mitigation (such as armor on the table) or the situation provides a [[Severity Table]] or modifier that changes it.
   - **Draw Consequence:** Draw a [[Consequence]] card of that severity from the appropriate consequence deck and apply its effects (placing it on the table in front of you unless it specifies otherwise).

Cards played or flipped for a [[Challenge]] are [[expended]] once the challenge—or the [[Crisis Time]] round—resolves.

> **Example:** Facing a `Red 7` Challenge, you play a card from hand with `Red 4` (`3` short). You flip from your deck: `Red 2` (total `6`), then `Red 3` (total `9` — met!). Because you flipped `2` cards, you draw a Severity `2` (Moderate) [[Consequence]].

---

## 3. In Exploration: Adventuring Time

Adventuring Time covers travel, exploration, investigation, social scenes, and downtime. Outside of [[Crisis Time]], you do not hold a standing hand.

### Adventuring Challenges

Outside of [[Crisis Time]], obstacles and hazards with meaningful stakes—whether deliberate tasks (climbing a slope, picking a lock, persuading an envoy), enduring toxins or exposure, or sudden hazards (unexpected traps, rockfalls, snap dangers)—are resolved by [Facing a Challenge](#2-facing-a-challenge):

1. **Form Your Hand:** Draw cards from your deck one at a time, stopping whenever you choose, up to `4` cards. If caught off-guard by a sudden hazard, your draw is capped at your [[Vigilance]] (`0` to `4`) instead. _(You may play a [[Defend]] stack against a sudden hazard, or an [[Approach]] stack on other challenges.)_
2. **Face the Challenge:** Resolve the challenge using your hand ([Section 2](#2-facing-a-challenge)).
3. **Expend:** [[Expend]] your entire hand (even unused cards) and any flipped cards.

_Bailing Out:_ When the situation allows safely abandoning an attempt, you may stop while drawing your hand (abandoning your goal with no [[Consequence]], though your drawn cards are [[expended]] and the time is spent) or after any deck flip (abandoning your goal and suffering a [[Consequence]] for the cards flipped so far), unless the situation or a card specifies a point of no return.

### Tasks

Abilities marked [[Task]] initiate an Adventuring Time activity (such as resting to clear [[Fatigue]], treating an injury, or performing a ritual). You may perform any [[Task]] on a card on the Table, on a [[Status Card]], or in your deck by spending the listed time and meeting any requirements. Resolve it as an Adventuring [[Challenge]] if the [[Task]] specifies a [[Color]] and [[Strength]].

### Vigilance

You maintain a [[Vigilance]] level from `0` (at ease) to `4` (high alert). Vigilance is how much of your `4`-card focus you keep ready when danger strikes without warning, setting your draw cap for sudden hazards and your starting hand when entering [[Crisis Time]]. _(Sleeping requires [[Vigilance]] `0`.)_

- **Adjusting:** Outside a challenge or crisis, you may raise your [[Vigilance]] at any time. You lower [[Vigilance]] during [[Upkeep]] (or to `0` when going to sleep).
- **Upkeep:** Maintaining alertness burns focus and stamina. Roughly every hour in [[Adventuring Time]], [[expend]] cards from the top of your deck equal to your current [[Vigilance]] (plus any other active [[Upkeep]] costs), then set your [[Vigilance]] (`0` to `4`) for the upcoming stretch.

_(For preparing a specific card in advance, see the [Readied Card Module](modules/readied-card.md).)_

---

## 4. In Conflict: Crisis Time

Crisis Time resolves combat, chases, and tense, second-by-second struggles in simultaneous rounds.

### Transitions

- **Entering Crisis:** Crisis Time begins when opposing sides actively engage or contest an immediate threat. Draw cards up to your [[Vigilance]] before Round 1.
  - _Surprise:_ An actor caught completely unaware skips Round 1's [[Plan Step]]—drawing no cards and declaring no action, defending in Round 1 only with their starting hand from [[Vigilance]].
- **Exiting Crisis:** When immediate tension breaks, [[expend]] all cards remaining in hand.

### Round Structure

1. **Plan Step:** Each participant draws `2` cards from their deck, then secretly chooses their play for the round:
   - **Declare an Action:** Play an [[Action]] card (such as an [[Attack]]) from hand face down as a [[Stack]], secretly choosing any required target.
   - **Pass:** Declare no action, conserving your hand to face incoming challenges or for future rounds.
2. **Resolve Step:** All participants simultaneously reveal their committed [[Stacks]] and targets.
   - **Divert (Optional):** Threatened actors may [[Divert]] eligible actions to focus on defense (see [Diverting an Action](#diverting-an-action)).
   - **Resolve Actions & Challenges:** All remaining actions resolve in parallel. Each [[Attack]] creates a [[Challenge]] for its target in the Attack's [[Color]] and [[Strength]]. Targets [Face Incoming Challenges](#2-facing-a-challenge) (allocating hand and diverted cards across multiple incoming threats as they choose). All suffered [[Consequences]] take effect simultaneously at the end of the [[Resolve Step]].
3. **Cleanup Step:** [[Expend]] all cards played, diverted, or flipped during the round to your [[Expended Pile]]. If you have more cards in hand than your [[Hand Limit]] (default `6`), [[expend]] cards from your hand down to your [[Hand Limit]].

_Positioning & Movement:_ By default, positioning is resolved narratively (theater of the mind). You may move a short distance (a step or two) for free alongside any action or pass to engage a nearby target. Covering larger ground, crossing obstacles, or disengaging from close quarters takes your round's focus (instead of declaring an [[Action]]) and costs `1` or `2` cards [[expended]] from hand if you must run or sprint to cover that distance in `2`–`3` seconds.

_(To improvise maneuvers without a printed Action card, see the [Narrative Actions Module](modules/narrative-actions.md).)_

### Diverting an Action

When you face an incoming threat after simultaneous reveals, you may [[Divert]] your committed [[Stack]] if its top card has a `Divert:` number in its footer.

Diverting cancels your action and lets you play the cards from that stack to face incoming challenges this round alongside your hand. Diverted cards do not return to your hand; any left unused are [[expended]] in the [[Cleanup Step]].

If actors' decisions depend on one another, resolve them in ascending `Divert:` order—lowest decides first, highest (nimbler) decides later. Resolve ties by simultaneous secret commitment.
