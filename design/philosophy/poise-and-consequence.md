# Poise, Commitment, and Consequence

caRdPG models action, defense, and endurance through a single physical metaphor: a character's 24-card deck and how its cards move between their **deck**, **hand**, **table**, and **expended pile**. Every mechanical zone corresponds directly to a real aspect of physical capability, tactical control, stamina, and harm.

---

## 1. The Four Layers of Effort and Harm

### The Hand: Active Poise and Control

In [[Crisis Time]], the cards in your hand represent your immediate **poise**: balance, guard structure, spacing, and split-second tactical attention.

When you meet an incoming [[Challenge]] by spending cards from your hand (or playing an applicable [[Defend]] stack), you handle the threat within your controlled envelope. You suffer no [[Consequence]], because you did not absorb the blow with your body. Instead, you deflected, slipped, or countered it by spending positional leverage and tempo.

### The Deck and Flips: Stamina Reserve and Scrambling

Your face-down deck is your underlying **stamina reserve**. Your card draws each turn represent your body and mind burning through that reserve to center and focus yourself and prepare to take decisive action.

When a challenge's [[Strength]] exceeds what you meet from your hand, you must flip cards blindly from the top of your deck until the total is met. Flipping from the deck represents getting out of your comfortable control: scrambling off-balance, straining beyond safe leverage, or absorbing force you failed to ward off cleanly. Because you are no longer in control of the exchange, you cannot pick and choose which reserves you draw upon, and every card you are forced to flip escalates the **[[Severity]]** of the resulting [[Consequence]].

### Deck Statuses: Low-Grade Attrition

Repeated exertion triggers [[Fatigue]] cycles, injecting [[card:Fatigue]] (`1/1/1`) into your deck, accelerated by heavy equipment with [[Burden]]. Other minor lingering tolls, such as [[card:Injury]] (`0/0/0`), similarly dilute your deck.

Status cards degrade performance across both halves of the engine without extra tracking rules:

- **In Hand (Cognitive & Tactical Drag):** Drawing status cards narrows your tactical options and weakens the raw Color numbers available to power attacks or hold poise. Keeping a zero-value [[card:Injury]] in hand nurses the injury at the cost of your tactical bandwidth (occupying a [[Hand Limit]] slot), while expending it puts it back into your deck where it threatens future blind flips.
- **In the Deck (Physical Vulnerability):** Flipping `1`-value [[card:Fatigue]] or `0`-value [[card:Injury]] cards while scrambling contributes little or nothing toward meeting the incoming [[Strength]], forcing additional flips and driving [[Consequence]] [[Severity]] sharply upward when exhausted. _(Because [[card:Fatigue]] carries `1` in every Color, even a completely exhausted character eventually meets any target Strength, though at a devastating flip count.)_

### Table Consequences: Concrete Immediate Problems

When deck flips produce a [[Consequence]] of [[Severity]] 1 or higher, that card lands on the table as a concrete physical or situational predicament rather than deducting from an abstract hit-point pool:

- **Minor Setbacks (Low Severity):** Fleeting disruptions (lost footing, winded breath, tangled guard) that penalize or constrain you immediately, and can often be cleared mid-crisis by spending an action and effort.
- **Serious Trauma (High Severity):** Structural injuries (deep lacerations, concussion, fractured bone) that cannot be shrugged off in the middle of a fight and initiate a multi-stage recovery arc during downtime.

---

## 2. Commitment, Adaptability, and Tempo in Crisis

Real combat and high-pressure crises happen in overlapping beats rather than sequential turns. Simultaneous planning paired with active hand defense creates three interlocking tactical dynamics:

### Informed Commitment vs. Going "Shields Down"

Because both offense and defense draw from your hand, every round poses a real commitment choice: how many cards do you invest into an [[Action Stack]], and how many do you hold back as defensive poise?

- **Measured Pressure:** Throwing a compact `Cost 1` attack while holding cards in hand applies pressure without abandoning your guard.
- **All-Out Commitment ("Shields Down"):** Pouring your entire hand into a high-cost finisher unleashes decisive [[Strength]], yet leaves you with zero cards in hand, an unmistakable opening that invites lethal counterattacks if the target survives or accepts your blow to land one of their own.

### `Divert` as Mid-Motion Adaptability

Not every committed motion carries the same point of no return. A balanced sword cut or probing thrust retains structure in flight, allowing a trained fighter to abort the strike and redirect that energy into a parry when a worse threat materializes. A full-body lunge, wild haymaker, or monstrous slam commits completely from the instant it launches.

Simultaneous **`Divert`** models this directly at the table without turn-order bookkeeping:

- **Adaptable Maneuvers (Default):** After simultaneous reveals in the [[Resolve Step]], threatened actors choose simultaneously whether to [[Divert]] their committed [[Stack]] into defense. Because unplayed hand cards remain hidden, holding cards in hand backs up the option to divert with real bluffing leverage.
- **Fully Committed Maneuvers (Non-Divertable):** Heavy finishers, reckless charges, and monstrous windups carry rules text forbidding [[Divert]], locking in on reveal to trade adaptability for raw power.

Diverted cards can be played normally toward defending that round and are [[expended]] during the [[Cleanup Step]] whether used or not: you preserved your skin by abandoning your offensive initiative.

### Why Active Defense Moves Fights Forward

Attackers have a structural card economy advantage:

1. **Color Choice:** The attacker acts in their strongest Color, forcing the defender to match that Color with whatever mix they hold.
2. **Technique Modifiers:** Dedicated [[Attack]] cards add printed bonuses on top of stacked card totals.
3. **Integer Overshoot:** The defender has to meet or exceed the value with the cards they have and may overshoot rather than getting full value out of every card.

As a result, passive turtling on the round-by-round card draw steadily loses ground, and nimble low-cost probing attacks naturally punish opponents who merely pass to hoard cards.

### The Hand Limit (`6` Baseline, `8` Active Spike): The Realism of Poise & Tempo

In [[Crisis Time]], every actor trims down to their **[[Hand Limit]]** (default `6`) during Cleanup, allowing an active peak of up to **`8` cards** during the Plan and Resolve Steps (`6` retained + `2` drawn). This ceiling reflects how human readiness, attention, and combat tempo actually behave, while honoring the broader role of the hand as both physical poise and fleeting tactical opportunity:

- **Active Poise Has a Ceiling; Waiting Refines Openings:** Real combatants cannot stockpile ever-larger reserves of offensive power and defensive guard simply by standing still. Active cognitive bandwidth under pressure caps at roughly `2–3` serially evaluated options ([option-generation-and-decision-bandwidth.md](../research/extractions/option-generation-and-decision-bandwidth.md)), predictive motor timing breaks down past `~1.8 s` ([action-duration-and-perceptual-present.md](../research/extractions/action-duration-and-perceptual-present.md)), and holding elevated guards or heavy draw tension drains isometric stamina continuously ([shield-ballistics-and-structural-defeat.md](../research/extractions/shield-ballistics-and-structural-defeat.md)). In real duels, circling in outer measure (*Zufechten*) does not charge up super-normal power. It probes timing and distance to find a cleaner opening while expending stamina ([dynamics-of-duel.md](../research/extractions/dynamics-of-duel.md)). Passing at the `6`-card [[Hand Limit]] models this directly: drawing `2` cards and expending your weakest `2` sculpts a sharper opening while still paying the full `2`-card/round stamina cost from your deck.
- **Peak Readiness on Contact, Non-Equilibrium Spike on Round 2:** Entering [[Crisis Time]] with a `4`-card starting hand plus Round 1's `2`-card draw puts a ready character at **`6` cards immediately**. You fight at full poise from the opening beat, matching real combat where peak phosphagen readiness is available immediately rather than after ten seconds of stalling. Pausing to read the engagement or shifting into a non-equilibrium posture lets you spike to **`8` cards** during Plan and Resolve: enough to execute a standard `Cost 3` maneuver (`4` cards) while keeping a `4`-card defensive buffer, or to commit to a `Cost 5–6` haymaker while preserving genuine "shields down" vulnerability.
- **Release Valves for True Multi-Round Buildup:** Actions that genuinely take multiple rounds to prepare (drawing a heavy warbow, channeling catastrophic magic, or monstrous windups) exceed the standing hand through explicit table cards (such as [[Stances]] that raise [[Hand Limit]] or multi-round channeling and tucking mechanics). Putting extreme buildup on the table keeps it visible, telegraphed, and interruptible rather than hidden inside an unbounded hand.

### Design Watch Item: Uncontested Approach and Movement

Even with a `6`-card [[Hand Limit]], starting [[Crisis Time]] rounds before opposing sides can threaten one another still lets characters draw up to cap and sculpt an ideal hand for free (paying only deck attrition). The core rules guard against this at the transition boundary by beginning [[Crisis Time]] only when opposing sides actively engage or contest an immediate threat. Future movement and positioning modules must preserve this invariant: closing under ranged fire, sprinting across open ground, or retreating to buy time should carry real tempo or card-expenditure trade-offs rather than acting as free hand-sculpting turns.

---

## 3. Steep Baseline Vulnerability & Expressive Table Profiles

Characters have active poise in hand and [[Divert]] to protect themselves, yet **unmitigated deck flips are immediately dangerous**: against an unarmored human baseline, even a single flip inflicts a minor consequence, escalating rapidly to severe and fight-ending trauma across three to four flips. Heavy attacks that overflow a defender's hand close fights decisively.

Against that sharp baseline, **[[Table Cards]]** (equipment, stances, and creature profiles) create dramatically different tactical identities while running on the exact same core rules:

- **Heavy Armor:** Shifts the [[Severity Table]] upward (for example, ignoring a single flip and stretching higher severities across many flips) and mitigates specific damage types like cuts. A fighter in full harness can intentionally refuse to divert, soak minor flips on their armor to preserve hand tempo, and trade blows brutally, balanced organically by **`Burden`** (accelerating [[Fatigue]] cycles under sustained pressure) and vulnerability to posture attacks (`Trip`, `Grapple`) that expose gaps in the armor.
- **Fragile Minions:** Run standard actor rules with harsh [[Severity Tables]] that take them out on 1–2 flips and non-divertable attacks, keeping skirmishes fast and decisive.
- **Relentless Brutes & Defense-Averse Archetypes:** Pair a forgiving [[Severity Table]] with traits like **`Relentless`** (cannot spend hand cards to defend; attacks cannot be diverted). For monsters, this prevents stun-locking under player pressure and eliminates multi-hand defensive bookkeeping for the GM. For stalwart or berserker player archetypes, and younger or casual players who want to swing big without agonizing over saving defense cards, forgiving armor or toughness curves let every drawn card fuel exciting actions while taking real, readable wear over time.

---

## 4. Effort and Readiness Outside Crisis

Outside second-by-second conflict, characters do not walk through the world maintaining continuous split-second combat poise. In [[Adventuring Time]], you do not hold a standing hand:

- **Deliberate Effort & Adventuring Challenges:** When you face a meaningful obstacle or hazard (picking a lock, scaling a cliff, persuading an envoy, resisting poison, or dodging a sudden trap), you draw a temporary hand of up to `4` cards from your deck one at a time (`0` if caught asleep or helpless), stopping whenever you choose. Once the challenge resolves, all drawn and flipped cards are [[expended]]. Unless a situation sets a point of no return, you retain the right to bail out while drawing or after any deck flip, preserving player agency over how much stamina to invest versus save for later.
- **Entering Crisis & Surprise:** When conflict erupts, alert actors draw `4` cards before Round 1 (`0` if asleep or helpless). True surprise skips Round 1's [[Plan Step]] altogether so an ambushed character defends solely with their starting hand, while a sleeping character scrambles blindly from the deck.
- **Standing Readiness (`Vigilance`, Optional Module):** Tables that want granular exploration pacing can add the optional [Vigilance](../rules/modules/vigilance/vigilance.md) module (and [Readied Card](../rules/modules/vigilance/readied-card.md)). Setting a [[Vigilance]] dial (`0–4`) trades hourly deck attrition during [[Upkeep]] for a higher draw cap against sudden hazards and a larger starting hand when entering [[Crisis Time]].
