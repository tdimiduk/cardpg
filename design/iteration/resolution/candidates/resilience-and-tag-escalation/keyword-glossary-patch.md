# Keyword Glossary Patch: Resilience & Tag Escalation

Patch for `design/rules/keyword-glossary.md`, updating action resolution terminology (removing `### Defense` and updating `### Impact`, `### Resilience`, `### Consequence`, and `### Severity`) and adding `### Vulnerable`.

---

## Updates to `## Action Resolution`

_(Remove `### Defense`)_

### Impact

The number of cards in your **flipped stack** when facing a challenge. In Action Resolution, each point of [[Impact]] draws 1 [[Consequence]] card (`1 Impact = 1 card drawn`), filling each [[Severity]] up to your [[Resilience]] starting at Severity 1.

### Resilience

The per-severity consequence capacity for an entity within a given domain. During Step 2 of Action Resolution (`Draw Consequences`), each [[Severity]] holds up to `Resilience` cards before drawing from the next Severity deck. A character's resiliance is 2 unless a card says otherwise.

### Consequence

_Aliases: Consequences_

Cards suffered from physical trauma, strain, or environmental friction. Consequences are table cards which impose penalties on you representing the effects of the attack, situation or mishap.

### Severity

The escalation level of [[Consequences]] and consequence decks, starting at Severity 1 (minor friction and clearable setbacks) and ascending through higher severities of trauma up to incapacitation.

---

## Additions to `## Action Types & Card Keywords`

### Vulnerable

_Aliases: Vulnerable: [Tags]_

An evergreen keyword on an active condition card listing 2 to 4 compromised leaf tags (e.g. `positioning`, `limbs`, `torso`, `head`, `bleeding`, `exertion`, `fear`).

During Step 2 of Action Resolution, if the drawn cards contain an unplaced card of [[Severity]] $K \le S$ (where $S$ is this condition's Severity) matching one of its listed tags, the attacker may place that card onto the condition to draw **+1 additional card from the Severity $K+1$ deck** (at most once per active condition per attack). All placed cards return to the drawn cards before curation in Step 3.
