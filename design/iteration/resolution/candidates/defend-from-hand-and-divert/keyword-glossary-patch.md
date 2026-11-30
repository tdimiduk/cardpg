# Keyword Glossary Patch: Defend from Hand + Divert

Patch for `design/rules/keyword-glossary.md`, updating action resolution terminology (removing `### Defense` and `### Resilience`, updating `### Impact`, `### Consequence`, and `### Severity`, adding `### Threshold Table`) and updating/adding `### Defend`, `### Divert`, `### Abort`, and `### Relentless`.

---

## Updates to `## Action Resolution`

_(Remove `### Defense` and `### Resilience`)_

### Impact

The number of cards you had to flip from your deck to finish meeting a challenge's [[Strength]] (`1 flipped card = 1 Impact`). Cards expended from hand (or lifted from [[Vigilance]] in a [[General Action]]) reduce remaining [[Strength]] at `0` [[Impact]]. By default, you suffer a [[Consequence]] of [[Severity]] equal to your [[Impact]]; if a mitigation card, creature trait, or task modifier applies, you instead look up your remaining [[Impact]] on its [[Threshold Table]].

### Threshold Table

An optional ladder supplied by worn armor, domain defenses, creatures, or well-prepared [[General Actions]] that maps unabsorbed [[Impact]] to a discrete [[Severity]] tier (`Minor`, `Moderate`, `Severe`, `Catastrophic`), replacing the unmitigated default (`Severity = Impact`: **`1` Minor · `2` Moderate · `3` Severe · `4+` Catastrophic**). Threshold tables may also carry modality qualifiers such as `-X Impact vs. [Cut]`.

### Consequence

_Aliases: Consequences_

Cards or setbacks suffered when a resolution ends with [[Impact]] (or reaches a consequence rung on an applicable [[Threshold Table]]). In combat and lethal hazards, consequences represent tactical disruption or physical trauma; in non-lethal [[General Actions]], they represent collateral costs, lost time, damaged tools, or hard task failure.

### Severity

_Aliases: Minor, Moderate, Severe, Catastrophic_

The four-tier escalation scale for [[Consequences]]: **Minor** (fleeting friction or light setback), **Moderate** (meaningful impairment or persistent complication), **Severe** (major structural trauma or crisis-grade setback), and **Catastrophic** (actionable incapacitation/rescue clock in lethal threats, or hard task failure / blown opportunity on non-lethal [[General Actions]]).

---

## Updates & Additions to `## Action Types & Card Keywords`

### Defend

_Aliases: Defends, Defend from Hand_

Meeting incoming [[Strength]] using cards from hand at `0` [[Impact]] before flipping from the deck. Any card in hand can be expended at 100% of its value in the incoming [[Color]]; dedicated `Defend` Action Cards played as an [[Action Stack]] provide printed modifiers, cross-Color defense, or counter-effects (such as `Riposte`).

### Divert

_Aliases: Divert: [N], Divert-to-Defend_

A 2-digit number from `1` to `99` (`Divert: 45`, `Divert: 82`) printed on Crisis Action cards indicating how far into the action you can still redirect it into defense. During the Resolve Step, any actor who played a card with a `Divert:` option may cancel their action and divert the cards from that [[Action Stack]] to defend instead (diverted cards do not return to hand; any unused diverted cards are discarded in Cleanup). If a decision depends on another actor's decision, the one with the lower `Divert:` number decides first—higher is nimbler and decides later (ties resolve with simultaneous blind commitment). Cards without a `Divert:` footer cannot be diverted and commit automatically.

### Abort

In [[General Actions]], the default right to bail out of a task after inspecting your lifted hand (`0` [[Impact]]) or after any deck flip (taking accumulated [[Impact]] so far) whenever the fiction allows breaking off.

### Relentless

A trait (commonly on mindless or heavy monsters) indicating that an actor does not expend cards from hand to defend—absorbing incoming flips directly on a forgiving [[Threshold Table]] so it can keep pressing offense without being stun-locked.
