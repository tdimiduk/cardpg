# Reading the Cards Patch: Defend from Hand + Divert

Patch for `design/rules/reading-the-cards.md`, updating `### 1. Crisis Actions`, `### 2. Narrative Tasks`, and `### 3. Passive & Triggered Rules` for **Defend from Hand + Divert** and **Threshold Tables**.

---

## Updates to `### 1. Crisis Actions (`Attack`, `Defend`, `Action`)`

Replace the `Attack` and `Defend` bullets and add `Divert:` footer documentation:

- **`Attack {Color}: Strength = {Color} (+/- Mod)`** _(Optional footer: `Divert: [N]`)_
  - _Example:_ `Attack {Red}: Strength = {Red} + 2` · `Divert: 55`
  - **Usage:** Play this card during the Plan Step to declare an attack.
  - **Effect:** Generates [[Strength]] equal to the sum of that [[Color]] across all cards in the [[Action Stack]] plus the printed modifier. During the Resolve Step, if targeted by an incoming threat, you may Commit or Divert when your `Divert:` number arrives (low → high; higher is nimbler and decides later). Omitting `Divert:` means the attack commits automatically.

- **`Defend: ...`**
  - _Example:_ `Defend {Red}: Strength = {Red} + 2` or `Defend {Yellow}: Defend any Color; Riposte {Yellow} 6 if 0 Impact`
  - **Usage:** Play this card from hand in response to an incoming attack (in addition to—or enhancing—expending arbitrary cards from hand at 100% matching Color value for `0` [[Impact]]).
  - **Effect:** Applies its printed modifier, alternate-Color defense, or reversal effect to your active defense at `0` [[Impact]].

---

## Replaces `### 2. Narrative Tasks (`Task`)`

These are used during [[Adventuring Time]] (exploration, downtime, or safe moments). They take minutes or hours to complete.

- **`Task: [Name] ({Color} X, [Time]) -> [Effect]`**
  - **Usage:** You spend the specified `[Time]` performing the activity.
  - **Resolution:** Resolve as a [[General Action]] with target `{Color} X`—selectively lifting $0$ to [[Vigilance]] cards at `0` [[Impact]], with the option to break off your attempt before flipping or push through with deck flips (and stop after any flip when the situation allows safely abandoning the attempt).
  - **Risk:** Flipped cards generate [[Impact]] resolved on the task's [[Threshold Table]] (default `1 / 2 / 3 / 4`, or stretched by gear, skills, and preparation).
  - _Example:_ `Task: First Aid ({Blue} 10, 10 min) -> Remove this card.`

---

## Updates to `### 3. Passive & Triggered Rules`

Replace the `Passive:` example with a Threshold Table / qualifier example:

- **`Passive: ...`**
  - **Usage:** Always in effect while in play. Usually supplies a [[Threshold Table]], modality qualifiers, or situational modifiers.
  - _Example:_ `Passive: Armor Table 1–2 Minor · 3–4 Moderate · 5–7 Severe · 8+ Catastrophic. vs. [Cut]/[Pierce] (3+ Impact): -1 Impact.`
