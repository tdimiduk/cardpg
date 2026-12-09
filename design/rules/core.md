# Core Rules

In caRdPG, play moves between [[Adventuring Time]] (exploration, investigation, social scenes, and downtime) and [[Crisis Time]] (fast, simultaneous conflict). Incoming attacks, hazards, and difficult tasks all resolve through a single procedure: facing a [[Challenge]].

## 1. Your Character & Cards

Your character starts with a 24-card deck that serves as your skill pool, focus, and stamina reserve. During play, cards move between four zones:

- **Deck (Face Down):** Your remaining stamina reserve, including any [[Status Cards]] (such as [[Fatigue]] or wounds) added to it.
- **Hand:** Your immediate poise and tactical options.
- **Expended Pile (Face Up):** Your spent effort. To [[expend]] a card is to move it to your [[Expended Pile]] (from your hand, the table, or the top of your deck, as specified).
- **Table:** Persistent [[Table Cards]] in front of you—such as armor, equipment, suffered [[Consequences]], or creature nature cards.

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

To use a card's playable ability (such as an [[Attack]], [[Defend]], or [[Approach]]), play it as a [[Stack]] together with additional cards from hand equal to its printed [[Cost]]. Unless its text states otherwise, a [[Stack]] generates a [[Strength]] equal to the sum of the relevant [[Color]] across all cards in the [[Stack]] plus any printed modifier. Cards used to pay another card's [[Cost]] or played directly when facing a [[Challenge]] contribute only their value in the relevant [[Color]] (unless their rules text specifies otherwise).

### Fatigue Cycle

Whenever you must draw, flip, or [[expend]] from an empty deck, perform a [[Fatigue Cycle]]: add `2` [[Fatigue]] cards (`1` in all [[Colors]]) to your [[Expended Pile]], reshuffle it into a new deck, and continue drawing, flipping, or [[expending]].

---

## 2. Facing a Challenge

Every [[Challenge]] has a [[Strength]] (how difficult or forceful it is) and a [[Color]] (which Color on your cards applies), set by an opposing actor's action, a card, or the GM.

Facing any [[Challenge]] follows two steps:

1. **Meet the Strength:** Reach a total in the challenge's [[Color]] at least equal to its [[Strength]].
   - **Play from Hand:** Play any number of cards from your hand for their value in that [[Color]] (no [[Cost]] required) and/or play up to one applicable [[Stack]] (a [[Defend]] stack against an [[Attack]] or sudden hazard, or an [[Approach]] stack on other Adventuring [[Challenges]]). If your total from hand meets or exceeds the [[Strength]], you succeed cleanly with no [[Consequence]] beyond the cards you played.
   - **Flip from Deck:** If your total from hand falls short, flip cards from the top of your deck one by one—adding each card's value in that [[Color]] until your combined total meets or exceeds the [[Strength]]. _(If your deck runs empty while flipping, perform a [[Fatigue Cycle]] and keep flipping.)_ Once you meet the [[Strength]], you achieve your goal (or weather the threat) unless a drawn [[Consequence]] specifies otherwise.
2. **Suffer a Consequence:**
   - **Determine Severity:** Count the cards flipped from your deck. By default, your [[Consequence]]'s [[Severity]] equals the number of cards flipped (`1` Minor, `2` Moderate, `3` Severe, `4+` Catastrophic), unless a card modifies or replaces it. If [[Severity]] is reduced to `0` or less, you suffer no [[Consequence]].
   - **Draw Consequence:** Draw a [[Consequence]] card of that severity from the appropriate consequence deck and apply its effects (placing it on the table in front of you unless it specifies otherwise).

> **Example:** Facing a `Red 7` Challenge, you play a card from hand with `Red 4` (`3` short). You flip from your deck: `Red 2` (total `6`), then `Red 3` (total `9` — met!). Because you flipped `2` cards, you succeed at the task and draw a Severity `2` (Moderate) [[Consequence]].

---

## 3. In Exploration: Adventuring Time

Outside of [[Crisis Time]], you do not hold a standing hand.

### Adventuring Challenges

Obstacles and hazards with meaningful stakes—deliberate tasks, exposure, or sudden hazards—are resolved by [Facing a Challenge](#2-facing-a-challenge). Once you know the Challenge's [[Color]] and [[Strength]]:

1. **Form Your Hand:** Draw cards from your deck one at a time, stopping whenever you choose, up to `4` cards. If caught off-guard by a sudden hazard, your draw is capped at your [[Vigilance]] (`0` to `4`) instead.
2. **Face the Challenge:** Resolve the challenge using your hand ([Section 2](#2-facing-a-challenge)).
3. **Expend:** [[Expend]] your entire hand (including unused cards) and any flipped cards.

_Bailing Out:_ Unless the situation or a card specifies a point of no return, you may abandon an attempt while drawing your hand (taking no [[Consequence]], though drawn cards are [[expended]] and time is spent) or after any deck flip (suffering a [[Consequence]] for the cards flipped so far).

### Tasks

Abilities marked [[Task]] initiate an Adventuring Time activity (such as resting to clear [[Fatigue]] or treating an injury) from any [[Table Card]] or any card in your deck or [[Expended Pile]]. Spend the listed time and meet any requirements, resolving it as an Adventuring [[Challenge]] if it specifies a [[Color]] and [[Strength]]. _(See [Reading the Cards](reading-the-cards.md).)_

### Vigilance

You maintain a [[Vigilance]] level from `0` (at ease) to `4` (high alert). Vigilance sets your draw cap for sudden hazards and your starting hand when entering [[Crisis Time]]. _(Sleeping requires [[Vigilance]] `0`.)_

- **Adjusting:** Outside a challenge or crisis, you may raise your [[Vigilance]] at any time. You lower [[Vigilance]] during [[Upkeep]] (or to `0` when going to sleep).
- **Upkeep:** When an [[Upkeep]] is called (by the GM or a travel or clock card), [[expend]] cards from the top of your deck equal to your current [[Vigilance]] (plus any other active [[Upkeep]] costs), then set your [[Vigilance]] (`0` to `4`) for the upcoming stretch.

---

## 4. In Conflict: Crisis Time

Crisis Time resolves combat, chases, and tense, second-by-second struggles in simultaneous rounds.

### Transitions

- **Entering Crisis:** Crisis Time begins when opposing sides actively engage or contest an immediate threat. Draw cards up to your [[Vigilance]] before Round 1.
  - _Surprise:_ An actor caught completely unaware skips Round 1's [[Plan Step]]—drawing no cards and declaring no action, defending in Round 1 only with their starting hand from [[Vigilance]].
- **Exiting Crisis:** When immediate tension breaks, [[expend]] all cards remaining in hand.

### Round Structure

1. **Plan Step:** Each participant draws `2` cards from their deck, then secretly chooses their play for the round:
   - **Declare an Action:** Play an [[Action]] card from hand face down as a [[Stack]] (or commit cards from hand face down for an [[Action]] on a [[Table Card]]), secretly choosing any required target.
   - **Pass:** Declare no action, conserving your hand to face incoming challenges or for future rounds.
2. **Resolve Step:** All participants simultaneously reveal their committed [[Stacks]] and targets.
   - **Divert (Optional):** Threatened actors simultaneously choose whether to [[Divert]] their committed [[Stack]] into defense (see [Diverting an Action](#diverting-an-action)).
   - **Resolve Actions & Challenges:** All remaining actions resolve in parallel. Each [[Attack]] creates a [[Challenge]] for its target in the Attack's [[Color]] and [[Strength]]; non-attack [[Actions]] resolve their rules text. Targets [Face Incoming Challenges](#2-facing-a-challenge), allocating hand and diverted cards across all incoming threats (with up to one [[Defend]] stack per threat) before flipping from their deck for any of them. All suffered [[Consequences]] take effect simultaneously at the end of the [[Resolve Step]].
3. **Cleanup Step:** [[Expend]] all cards played, diverted, or flipped during the round to your [[Expended Pile]]. If you have more cards in hand than your [[Hand Limit]] (default `6`), [[expend]] cards from your hand down to your [[Hand Limit]].

_Positioning & Movement:_ By default, positioning is resolved narratively (theater of the mind). You may move a short distance (a step or two) alongside any action or pass; covering larger ground, crossing obstacles, or disengaging from close quarters takes your round's focus instead of declaring an [[Action]].

### Diverting an Action

When you face an incoming threat after simultaneous reveals, you may [[Divert]] your committed [[Stack]] (unless its rules text says otherwise). All actors who wish to [[Divert]] decide simultaneously.

Diverting cancels your action and lets you play the cards from that stack to face incoming challenges this round alongside your hand. Diverted cards do not return to your hand; any left unused are [[expended]] in the [[Cleanup Step]].
