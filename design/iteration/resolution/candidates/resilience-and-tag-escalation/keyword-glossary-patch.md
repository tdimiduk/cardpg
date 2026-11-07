# Keyword Glossary Patch: Resilience & Tag Escalation

Patch for `design/rules/keyword-glossary.md`, updating action resolution terminology (removing `### Defense` and updating `### Impact`, `### Resilience`, `### Consequence`, and `### Severity`) and adding `### Vulnerable`.

---

## Updates to `## Action Resolution`

_(Remove `### Defense`)_

### Impact

The number of cards in your **flipped stack** when facing a challenge. In Action Resolution, each point of [[Impact]] draws 1 [[Consequence]] card (`1 Impact = 1 card drawn`), filling each [[Severity]] up to your [[Resilience]] starting at Severity 1.

### Resilience

The soak threshold, per-severity capacity, and presentation count for an entity within a given domain. During Action Resolution, each [[Severity]] holds up to `Resilience` cards before drawing from the next Severity deck. In Step 3 (Curate), if total drawn cards (including bonus draws from active conditions or combined attacks) are fewer than your Resilience, the blow glances off with no effect; otherwise, the attacker curates down to `Resilience` cards to present to the defender (from which the defender chooses and suffers 1). Defaults to **2** for unarmored characters, and **1** for minions.

### Consequence

_Aliases: Consequences_

Cards suffered from physical trauma, strain, or environmental friction when [[Impact]] meets or exceeds [[Resilience]].

### Severity

The escalation level of [[Consequences]] and consequence decks, starting at Severity 1 (minor friction and clearable setbacks) and ascending through higher severities of trauma up to incapacitation.

---

## Additions to `## Action Types & Card Keywords`

### Vulnerable

_Aliases: Vulnerable: [Tags]_

An evergreen keyword on an active condition card listing 2 to 4 compromised leaf tags (e.g. `positioning`, `limbs`, `torso`, `head`, `bleeding`, `exertion`, `fear`).

During Step 2 of Action Resolution, if the drawn cards contain an unplaced card of [[Severity]] $K \le S$ (where $S$ is this condition's Severity) matching one of its listed tags, the attacker may place that card onto the condition to draw **+1 additional card from the Severity $K+1$ deck** (at most once per active condition per presentation). All placed cards return to the drawn cards before curation in Step 3.
