# Reading the Cards

This guide explains how to interpret the rules text found on Action, Item, and Status cards.

## The Golden Rule

**Specific beats General.** If a card's text contradicts the Core Rules, the card takes precedence.

## Action Types

Cards use specific keywords to tell you **when** and **how** they can be used.

### 1. Crisis Actions (`Attack`, `Defend`, `Action`)

These are used during [[Crisis Time]] (combat or tense situations). When played from hand, they are played as an [[Action Stack]] with additional cards from hand equal to their printed [[Cost]].

- **`Attack {Color}: Strength = {Color} (+/- Mod)`**
  - _Example:_ `Attack {Red}: Strength = {Red} + 2`
  - **Usage:** Play this card during the Plan Step to declare an attack.
  - **Effect:** Generates [[Strength]] equal to the sum of that [[Color]] across all cards in the [[Action Stack]] plus the printed modifier.

- **`Defend: ...`**
  - _Example:_ `Defend {Red}: Strength = {Red} + 1`
  - **Usage:** Play this card from hand in response to an incoming attack in [[Crisis Time]] or a sudden hazard in [[Adventuring Time]].
  - **Effect:** Modifies your resolution as described by its rules text (for example, `Strength = {Color} + Mod` generates [[Strength]] equal to the sum of that [[Color]] across the [[Stack]] plus the modifier).

- **`Action: [Name] ... -> [Effect]`**
  - **Usage:** Declare this action during the Plan Step to perform a special maneuver or address a condition.
  - **Resolution:** If the action specifies a colored requirement (e.g. `Spend {Red} 10`), meet that [[Strength]] through your declared action or [[Action Stack]].
  - _Example:_ `Action: Push Through (Spend {Red} 10) -> Remove this card.`

### 2. Adventuring Abilities (`Approach`, `Task`)

These are used during [[Adventuring Time]] (exploration, investigation, social scenes, and downtime).

- **`Approach: ...`**
  - _Example:_ `Approach {Yellow}: Strength = {Yellow} + 2`
  - **Usage:** Play this card as a [[Stack]] from your challenge hand during an Adventuring [[Challenge]] (other than a sudden hazard).
  - **Effect:** Modifies how you tackle the obstacle (for example, boosting [[Strength]], shifting the applicable [[Color]], or softening [[Consequences]]).

- **`Task: [Name] ({Color} X, [Time]) -> [Effect]`**
  - **Usage:** Spend the specified `[Time]` performing the activity (from a card on the table, on a Status card, or in your deck).
  - **Resolution:** If the [[Task]] specifies a `{Color}` and [[Strength]] `X`, resolve it as an Adventuring [[Challenge]]—drawing up to `4` cards one at a time, then flipping from your deck if needed to meet `X`.
  - **Risk:** Each card flipped from your deck increases the [[Severity]] of the resulting [[Consequence]] (unless modified by a [[Severity Table]] or card text).
  - _Example:_ `Task: First Aid ({Blue} 9, 10 min) -> Remove this card.`

### 3. Passive & Triggered Rules

These rules are always active as long as the card is in play (on the table or in your hand, depending on the card type).

- **`Passive: ...`**
  - **Usage:** Always in effect. Usually provides a continuous modifier or [[Severity Table]].
  - _Example:_ `Passive: Reduce [[Severity]] by 1 against Physical attacks.`

- **`When [Trigger] -> [Effect]`**
  - **Usage:** Happens automatically immediately after the `[Trigger]` condition is met.
  - **Mandatory:** You cannot choose to ignore this effect unless another rule explicitly allows you to "Cancel" it.
  - _Example:_ `When removed -> Add 1 Wound to your expended pile.` (This happens no matter _how_ you removed the card).

## Reading Symbols

- **{Red} (Square):** Force, Endurance, Presence, Passion, Dominion.
- **{Yellow} (Circle):** Speed, Precision, Perception, Cunning, Finesse.
- **{Blue} (Diamond):** Intellect, Planning, Discipline, Lore, Intrigue.
