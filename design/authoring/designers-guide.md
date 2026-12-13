# Designer's Guide: Card Anatomy, Pacing, and Content Engineering

This document is the official technical reference for game designers, module writers, and content creators authoring cards, hazards, encounters, and adventure decks for **caRdPG**.

While [Core Rules](../rules/core.md) defines the foundational player-facing engine and the [Gamemaster's Guide](../rules/gamemaster-guide.md) provides advice for table adjudication, this guide provides the mechanical standards, schemas, mathematical budgets, and pacing conventions required to build balanced, tactile game content.

---

## 1. The Core Currency: Unified In-Game Time

In _caRdPG_, physical stamina and narrative progress are governed by a single unified resource: **in-game time**. Outside of [[Crisis Time]], time is tracked through pacing intervals (nominally 1 hour) where characters pay for vigilance.

### A. The 60-Minute Exploration Engine

The player deck (baseline 24 cards) acts as the party's expedition clock, driven by two orthogonal drains—**mental readiness (`Vigilance`)** and **caloric work (`Travel / Labor Checks`)**:

- **Mental Readiness (`Vigilance`):** At peak vigilance ([[Vigilance]] pool size 4), a character flushes 4 cards into their expended pile every hour. At ease (`Vigilance 0`), a character holds no cards ready for an ambush and flushes 0 cards per hour for vigilance.
- **Physical Travel & Labor:** Active movement on foot—including a standard **Measured March**—always requires a colored [[Strength]] check (typically `Red 10–12` per hour on normal trails, flipping ~4–6 cards/hr). Thus, `Vigilance 0` only results in 0 total cards spent when a character is **stationary or passively transported** (resting in camp, riding in a wagon).
- **The 2.5–4 Hour Cycle Window:** On the march (expending ~4–6 cards/hr from the `Red` travel check + 2–4 cards/hr from `Vigilance`), a 24-card deck cycles every **2.5 to 4 hours**, injecting $2 + \text{Burden}$ [[Fatigue]] cards into the deck—matching the empirical 2–3 hour glycogen depletion curve.

### B. "Passive Time" vs. "Travel & Labor" vs. "Acute Perils"

When authoring Location, Travel, and Hazard cards, distinguish between passive time passage, physical exertion, and sudden traumatic shocks:

| Category                             | Design Meaning                                                            | Card Implementation                                                                                                      | Why It Matters                                                                                                                                                                                                                                                                                                                                                                       |
| :----------------------------------- | :------------------------------------------------------------------------ | :----------------------------------------------------------------------------------------------------------------------- | :----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Passive Time & Waiting**           | Resting in camp, waiting out a storm, or riding in a wagon.               | **Consumes In-Game Time Only** (`time: "1 hour"`, no `Strength` check).                                                  | Advances the narrative clock. Torches burn, daylight wanes, and characters pay only for their chosen [[Vigilance]]. Characters at ease (`Vigilance 0`) expend 0 cards while stationary.                                                                                                                                                                                              |
| **Overland Travel & Physical Labor** | Standard trail marching, forcing jammed portcullises, clearing deadfalls. | **Adventuring Challenge / Travel Check** (`Red 10–16` or `Yellow 14` with `time: "30–60 min"` and `consequences: ["Fatigue"]`). | Success is default, but physical work always expends deck stamina. High-`Red` conditioning reduces cards flipped per mile; low-`Red` characters flip more cards (cycling faster). Internal `[Fatigue]` / `[Exertion]` consequences bypass combat armor [[Severity Tables]], resolving against the default `1/2/3/4+` curve or dedicated travel/conditioning traits. |
| **Hazard Attacks (Acute Perils)**    | Traps, cave-ins, ambushes, toxic gas, or sudden flash floods.             | **Hazard Attack** (`Yellow 12 [Reflex, Puncture]` or `Red 16 [BluntForce, Crush]`).                                      | An environmental attack against the character resolved using standard defense rules. The player meets incoming [[Strength]] using hand cards (`0` flips) and/or deck flips. Each flipped card escalates [[Severity]] (`1` Minor / `2` Moderate / `3` Severe / `4+` Catastrophic by default), modified by any domain-applicable [[Severity Table]] (such as armor protecting against external physical force). |

> [!IMPORTANT]
> **Avoid arbitrary flat card taxes, and never make physical travel card-free.** Do not write _"Swamp: Each player discards 2 cards from deck,"_ and do not write active foot-travel paces without a `Strength` check. Passive waiting is adjudicated through in-game time; active physical movement and labor are always adjudicated through colored `Strength` challenges.

### C. Standard Time Cost Benchmarks

When attaching time costs to cards, obstacles, and exploration tasks, use these standard increments:

- **5–10 Minutes:** Rapid sweep, traversing an unobstructed corridor, glancing at murals, quick barrier vault.
- **10–15 Minutes:** Thorough search of a single room/chamber, picking a standard lock, carefully disarming a mechanical trap.
- **30 Minutes:** Forcing open a collapsed portcullis, excavating rubble, deep research in a library stack, deciphering ancient script.
- **60 Minutes:** Ascending a steep mountain pass, enduring a punishing blizzard crossing, or an exhaustive search of a multi-room dungeon wing.

---

## 2. Card Anatomy & Content Schemas

All cards in _caRdPG_ are designed to be printed on standard playing-card sized stock and must follow consistent structural schemas.

### A. Action & Deck Cards (Player & NPC Decks)

Action cards represent active maneuvers, attacks, and tactical techniques played during [[Crisis Time]] or committed during Adventuring [[Challenges]]. They deserialize into [`CoreCard`](../../core/src/Core/Card.hs) and [`MasterCard`](../../core/src/Core/Card.hs) in the Haskell core engine.

> [!TIP]
> **Canonical Schema & Mini-DSL Guide:** See [Authoring Guide: Card Schemas and Mini-DSL Syntax](card-schemas-and-syntax.md) for full field definitions, milestone structures, and Mini-DSL parser grammar (`Attack`, `Defend`, `Approach`, `Action`, `Task`, `When`, `Passive:`). Reference card definitions live in [`data/cards/master/`](../../data/cards/master/).

```yaml
# Schema excerpt: Master Deck Card (see card-schemas-and-syntax.md for full specification)
id: "heavy-shield-bash"
name: "Heavy Shield Bash"
cost: 1 # Additional cards needed to play an action stack
stats:
  red: 3 # Force/Vigor value
  yellow: 1 # Speed/Agility value
  blue: 1 # Focus/Will value
attack: "{Red}: Str = {Red} + 2 [Bludgeon, Shield] -> Target suffers Staggered on Severe+ Severity."
tags:
  - "Martial"
  - "Shield"
  - "Melee"
flavor: "Drive the boss of the shield directly into their guard."
```

#### Authoring Rules for Action Cards:

1. **Keep it readable** Action text must fit within 2–3 lines of physical card text. Complexity belongs in tactical hand combinations, not wall-of-text card rules.
2. **Strict Keyword & Parser Conformance:** Use recognized Mini-DSL rules keywords (`Defend:`, `Approach:`, `Action:`, `Task:`, `When`, `Passive:`, `Ongoing`) parsed by [`Core.Rules`](../../core/src/Core/Rules.hs).
3. **Color Integrity:** Ensure the card's theme strictly adheres to [Colors of Action](../rules/colors-of-action.md) (Red = force/direct exertion, Yellow = agility/timing/precision, Blue = discipline/wit/perception).

#### Action Costs, Multi-Round Pacing, and Ludonarrative Archetypes

Because Crisis Time provides a draw of only 2 cards per round, a card's printed [[Cost]] dictates its operational tempo and tactical weight. Remember the "top card" is also part of the stack, so the actual number of cards consumed is one higher than the [[Cost]]:

- **Cost 0–1 (Fast / Light Attacks):** Very fast little attacks, snap strikes, light jabs, off-hand dagger thrusts, or quick tricks. Inexpensive and agile, these can be played easily alongside defense or held as instant responses to battlefield openings.
- **Cost 2 (Default / Baseline Attack):** The standard default cost across player and monster decks. Intentionally consumes 3 cards, so that combat naturally has some pauses and only specialized characters/monsters are attacking every round.
- **Cost 3–4 (Standard / Committed Attacks):** More substantial "standard attacks" and focused maneuvers. They commit most or all of an active turn's cards, representing solid physical or tactical effort.
- **Cost 5+ ("Big Attacks" / Extended Gambits):** Truly massive, high-commitment plays that require **passing for several turns** to save up enough cards (needing 6+ cards in hand).

When authoring "Big Attack" cards (`Cost 5+`), designers and AI agents must understand that requiring passing for several turns to save up cards is **card-native multi-round pacing**. It does not represent dead turns; it maps directly to distinct ludonarrative realities:

1. **Telegraphed Melee Windups (Red):**
   - _Fiction:_ Bracing footing, hoisting a two-handed maul, or winding up a massive greatsword strike.
2. **Arcane Channeling & Ritual Magic (Blue / Red):**
   - _Fiction:_ Chanting incantations, weaving complex mana threads, or aligning ritual foci across multiple rounds.
3. **Heavy Ranged Tension & Sighting (Yellow / Red):**
   - _Fiction:_ Drawing a 150-lb English war bow or spanning a heavy siege crossbow, holding breath, aligning sights, and releasing at maximum extension.
4. **Opportunistic Stalking & Manufactured Openings (Yellow / Blue):**
   - _Fiction:_ A rogue studying an opponent's rhythm, slipping into their blind spot, or waiting for an over-extension.
   - _Designing for Opportunists (The Dual-Toolkit Standard):_ Rogue decks must not consist solely of big finishers. They require a balanced mix of:
     - _Very Fast Attacks (Cost 0–1):_ Actually less important than you'd think for an "opportunist" A character who tends to keep some cards in hand will have the cards to take advantage of an opening with a "standard" attack.
     - _Standard Attacks (Cost 2–4):_ Solid, dependable combat maneuvers.
     - _Big Attacks (Cost 5+):_ Representing the rogue finding or manufacturing their own devastating opening through multiple rounds of intent observation and positioning.

#### The "Shields Down" Dilemma & Defensive Buffer Budgeting

Card authors must account for the defensive disparity between heavy and light characters when budgeting card costs:

- Heavily armored combatants can comfortably spend their entire hand on an attack because plate armor protects them if counterattacked.
- Lightly armored combatants (rogues, unarmored mages) facing incoming attacks with an empty hand are at higher risk if they take a big attack without an ability to mitigate with [[Defend]] cards from their hand.
- Therefore, lightly armored characters rarely attack at bare minimum hand size; for a Cost 5+ big attack, they typically pass an extra turn to build a **defensive buffer** (holding 7–8 cards total so they can keep back a reactive dodge or shield spell).
- _Authoring Guideline:_ When designing Cost 5+ cards for light classes, ensure the payoff is sufficiently decisive to warrant the compound risk of passing for several turns plus the defensive vulnerability of going "shields down."

---

### B. Location & Travel Cards (Adventuring Time)

Location cards represent physical rooms, corridors, or landmarks; Travel cards represent wilderness route segments. Complete specifications and examples are governed by the dedicated guide:

> [!TIP]
> **Canonical Schema & Examples:** See [Authoring Guide: Locations, Travel, and Clock Cards](locations-and-travel.md) for the full schema specifications, tag interactions, and reference card definitions in [`data/modules/crag_gallows/`](../../data/modules/crag_gallows/).

```yaml
# Schema excerpt: Location Node (see locations-and-travel.md for full specification)
id: "loc_submerged_sluice_gate"
name: "Submerged Sluice Gate"
card_type: "Location"
governing_clock: "site_activity_clock"
base_time: "15 min"
tags: ["Subterranean", "Flooded", "Chokepoint"]

exits:
  - to: "loc_flooded_vault"
    status: "blocked"
    passage: "Rusted iron sluice gate"

actions:
  - name: "Force the Winch"
    time: "10 min"
    color: "Red"
    strength: 14
    consequences: ["Fatigue", "MuscleStrain"]
    tags: ["Leverage", "Iron"]
    unblocks: "loc_flooded_vault"
    narrative: "Muscle the rusted gears free to hoist the sluice gate."

  - name: "Dive Beneath the Gate"
    time: "5 min"
    color: "Yellow"
    strength: 10
    consequences: ["ColdExposure", "PinchWound"]
    tags: ["Submerged", "TightSqueeze"]
    unblocks: "loc_flooded_vault"
    narrative: "Squeeze through silted gaps beneath the rusted teeth."
```

---

### C. Clock & Front Cards (Campaign & Dynamic Pressures)

Clock cards model escalating threats, wandering patrols, and environmental timers per [Clocks and Fronts](../rules/modules/clocks-and-fronts.md) and [locations-and-travel.md](locations-and-travel.md).

```yaml
# Schema excerpt: Clock Event (see locations-and-travel.md for full specification)
id: "clk_site_scent_of_blood"
name: "The Scent of Blood"
card_type: "ClockEvent"
clock_deck: "site_activity_clock"
urgency: "Immediate"
tags: ["Encounter", "Predator"]

narrative:
  summary: "The smell of iron and fresh blood draws scavengers from the lower shafts."
  sensory_cue: "Chittering echoes through the ventilation shafts."

effects:
  - target: "current_zone"
    text: "Shuffle 2 Goblin Tracker cards into the top 3 cards of the active location deck."
```

---

### D. Consequence Cards (Harm & Complications)

> [!TIP]
> **Canonical Authoring & Empirical Grounding:** See [Authoring Guide: Consequences and Status Conditions](consequences.md) for detailed clinical calibration, empirical recovery task benchmarks, and portability guidelines across resolution iterations.

Consequence cards represent the physical, mental, and logistical fallout of flipping cards from the deck to meet a [[Challenge]]. The game divides harm into two distinct mechanical forms:

1. **Status Cards (In Your Deck):** Represent systemic attrition (`Fatigue`, `Injury`). They enter the expended pile, cycle into your active deck during [[Fatigue Cycles]], and dilute draw density with poor stats and unplayable hands.
2. **Condition Cards (On the Table):** Represent acute tactical penalties or persistent ailments (`Wrenched Ankle`, `Lead-Heavy Legs`, `Ringing Skull`). They sit face up on the table, imposing persistent passive friction until cleared by recovery tasks.

#### 1. Status Card Schema (Deck Pollution)

Canonical status cards are defined in [`data/cards/status/core.yaml`](file:///home/tdimiduk/cardpg/cardpg/data/cards/status/core.yaml):

- **`Fatigue`:** Universal metabolic exhaustion (`1/1/1`), cleared via `'Task: Sleep (Time 4 Hours) → Remove this card.'` To reflect the human daily alimentary ceiling ($\approx 2.5\times\text{ BMR}$), a standard night's rest (8 hours sleep + daily ration) clears up to **4 `Fatigue` cards** (or up to **6 `Fatigue` cards** in a secure haven/camp with hot meals), meaning extreme forced marches under heavy `Burden` carry residual fatigue into the next day.
- **`Injury`:** Acute physical trauma (`0/0/0`), auto-expended if held in hand at round end, cleared via `'Task: Rest (Time 1 Day) → Remove this card.'`

When authoring custom status cards (such as severe regional blights, venom, or extreme exertion), use the canonical YAML schema:

```yaml
# Schema: Status Card (data/cards/status/)
name: "Trembling Limbs"
flavor: "Your arms shake under the weight of your weapon; every muscle burns like lead."
stats:
  red: 0 # Physical force compromised
  yellow: 0 # Agility compromised
  blue: 1 # Mental focus remains intact
rules:
  - "Task: Liniment & Rest (Check {Blue} 6; Time 8 hours) → Remove this card."
tags:
  - "Status"
  - "Fatigue"
  - "Physical"
```

#### 2. Condition Card Schema (Tabletop Conditions)

Condition cards are defined in [`data/cards/consequences/`](file:///home/tdimiduk/cardpg/cardpg/data/cards/consequences/). They declare a severity tier, passive friction, and concrete removal tasks:

```yaml
# Schema: Condition Card (data/cards/consequences/)
name: "Lead-Heavy Legs"
severity: 1
notes: "Delayed onset muscle soreness (DOMS) from eccentric strain during steep descents."
passive: "When you flip one or more cards during a physical check, increase the resulting Severity by 1."
rules:
  - "Task: Rest Day (Time 24 hours; Requires Haven) → Remove this"
tags:
  - "Exploration"
  - "Condition"
  - "Physical"
  - "Exertion"
```

---

## 3. Deck Mathematics & Attrition Budgets

When designing encounter suites or custom campaigns, adhere to these mathematical baselines:

### A. The Endurance & Vigilance Curve

Every player character operates on a 24-card starting deck. Hourly card expenditure combines **Vigilance drain** (mental alertness) with **Travel/Labor flips** (caloric work, averaging ~4 flips/hr on a `Red 10–12` trail march for a fit adventurer, or ~6 flips/hr for an unconditioned character):

$$\text{Deck Attrition Rate} = \frac{24}{\text{Vigilance Cards/Hr} + \text{March Flips/Hr}}$$

| Vigilance Stance             | Vigilance Pool Size | Clock Interval | Vigilance Cards / Hr | Stationary Cycle Time (0 March Flips) | Active March Cycle Time (+4 to 6 March Flips/Hr) |
| :--------------------------- | :-----------------: | :------------: | :------------------: | :-----------------------------------: | :----------------------------------------------: |
| **At Ease**                  |       0 cards       |     1 Hour     |       0 cards        |     $\infty$ (Camp / Wagon rest)      |         **4.0 – 6.0 Hours** (March only)         |
| **Low Alert**                |       1 card        |     1 Hour     |        1 card        |              24.0 Hours               |               **3.4 – 4.8 Hours**                |
| **Routine Vigilance**        |       2 cards       |     1 Hour     |       2 cards        |              12.0 Hours               |               **3.0 – 4.0 Hours**                |
| **Attentive Patrol**         |       3 cards       |     1 Hour     |       3 cards        |               8.0 Hours               |               **2.7 – 3.4 Hours**                |
| **Adventuring Focus**        |       4 cards       |     1 Hour     |       4 cards        |               6.0 Hours               |       **2.4 – 3.0 Hours** (Glycogen limit)       |
| **Redline (Module)**         |       5 cards       |   30 Minutes   |       10 cards       |              ~2.4 Hours               |               **1.5 – 1.7 Hours**                |
| **Hyper-Vigilance (Module)** |       6 cards       |   30 Minutes   |       12 cards       |               2.0 Hours               |               **1.3 – 1.5 Hours**                |

#### Readied Card Math:

Retaining a [[Readied Card]] costs **1 extra card off the top of the deck** on top of your [[Vigilance]] upkeep (see [Readied Card](../rules/modules/vigilance/readied-card.md)).

- At Adventuring Focus (`Vigilance 4` + 1 Readied Card, hourly): Burns $4 + 1 = 5\text{ vigilance cards/hour}$ (4.8 hours stationary; **~2.2–2.7 hours** on an active march).
- At Hyper-Vigilance (`Vigilance 6` + 1 Readied Card, 30-min): Burns $6 + 1 = 7\text{ cards / 30m}$ ($14\text{ vigilance cards/hour}$, cycling in **~1.7 hours** stationary).

---

### B. Fatigue Dilution Mathematics & The Friction Cascade

In _caRdPG_, fatigue does not subtract hit points; it **dilutes card density and escalates consequence [[Severity]]**. Each [[Fatigue Cycle]] adds $2 + \text{Burden}$ [[Fatigue]] cards (printed values `1/1/1`, no action abilities) into the player's deck.

The table below models progressive deck degradation for an unarmored character (Burden 0, starting deck 24 cards, average stat 3.0):

| Fatigue Cycles Completed | Fatigue Cards in Deck | Total Deck Size | Dead Card Ratio (% of Deck) | Avg Card Stat (Baseline 3.0) | Stat Drop (%) | Action Density (Draw Chance) | 2-Card Hand Compromised Prob |
| :----------------------: | :-------------------: | :-------------: | :-------------------------: | :--------------------------: | :-----------: | :--------------------------: | :--------------------------: |
|      **0 (Fresh)**       |           0           |       24        |            0.0%             |            3.000             |   Baseline    |            100.0%            |           **0.0%**           |
|       **1 Cycle**        |           2           |       26        |            7.7%             |            2.846             |   **-5.1%**   |            92.3%             | **15.1%** (~1 in 6.6 hands)  |
|       **2 Cycles**       |           4           |       28        |            14.3%            |            2.714             |   **-9.5%**   |            85.7%             | **27.5%** (~1 in 3.6 hands)  |
|       **3 Cycles**       |           6           |       30        |            20.0%            |            2.600             |  **-13.3%**   |            80.0%             | **36.6%** (~1 in 2.7 hands)  |
|       **4 Cycles**       |           8           |       32        |            25.0%            |            2.500             |  **-16.7%**   |            75.0%             | **44.4%** (~1 in 2.3 hands)  |

$$\text{Compromised Hand Probability} = 1 - \left( \frac{N_{\text{actions}}}{N_{\text{total}}} \times \frac{N_{\text{actions}} - 1}{N_{\text{total}} - 1} \right)$$

#### The Mechanical Ripple Effects of Dilution:

1. **The Hand Compromise:** At 2 cycles, more than 1 in every 4 Crisis hands contains a dead card, choking out tactical Action Stacks.
2. **Severity Escalation (The Consequence Trap):** When flipping to meet challenge Strength or absorb incoming strikes, flipping a `1/1/1` Fatigue card provides only 1 point of Strength, forcing extra flips. Because each additional flipped card climbs the [[Severity Table]], fatigue directly converts into harsher **physical wounds and trauma**.

---

### C. Armor Burden & Compounding Attrition

Armor adds [[Burden]] to each Fatigue Cycle ($2 + \text{Burden}$ Fatigue cards added per cycle). While armored characters pay the same hourly vigilance cost, their deck dilution accelerates drastically once cycling begins:

| Gear Level                | Active Burden | Fatigue Cards per Cycle | Deck Size after 1 Cycle | Deck Size after 2 Cycles | Dead Card Ratio after 2 Cycles |
| :------------------------ | :-----------: | :---------------------: | :---------------------: | :----------------------: | :----------------------------: |
| **Unarmored / Light**     |   Burden 0    |        +2 cards         |  26 cards (7.7% dead)   |  28 cards (14.3% dead)   |    14.3% (~1 in 3.6 hands)     |
| **Mail / Medium**         |   Burden 1    |        +3 cards         |  27 cards (11.1% dead)  |  30 cards (20.0% dead)   |    20.0% (~1 in 2.7 hands)     |
| **Plate Harness / Heavy** |   Burden 2    |        +4 cards         |  28 cards (14.3% dead)  |  32 cards (25.0% dead)   |  **25.0%** (~1 in 2.3 hands)   |
| **Maximum Load / Siege**  |   Burden 3    |        +5 cards         |  29 cards (17.2% dead)  |  34 cards (29.4% dead)   |  **29.4%** (~1 in 2.0 hands)   |

A knight in full plate (Burden 2) who endures 2 Fatigue Cycles suffers a deck that is **25% dead cards**, with a 44.4% chance of drawing dead cards into every 2-card hand. This mathematically reflects the 2.2x metabolic cost of plate harness (Askew et al., 2012) without requiring granular encumbrance math at the table.

---

### D. Standard Strength Budgets for Challenges

When assigning [[Strength]] values to obstacles, labor tasks, and environmental hazard attacks:

| Tier            | Typical Strength | Narrative Scale                                                                                 | Typical Flips (Unassisted) | Unarmored Severity (Default `1/2/3/4+`) |
| :-------------- | :--------------: | :---------------------------------------------------------------------------------------------- | :------------------------: | :-------------------------------------: |
| **Routine**     |    **6 – 8**     | Picking a simple lock, scaling a dry wall, intimidating a nervous guard.                        |           2 – 3            |         Moderate – Severe (`0` from hand) |
| **Challenging** |   **12 – 16**    | Forcing a jammed portcullis, leaping a chasm, holding ground against a torrent.                 |           4 – 6            |       Catastrophic (1–2 flips after hand) |
| **Formidable**  |   **20 – 26**    | Swimming through a freezing current, disarming an ancient runic engine, resisting venom.        |           7 – 9            |         Catastrophic (requires preparation) |
| **Extreme**     |     **30+**      | Surviving a collapsing cavern roof, withstanding dragon fear, lifting an iron portcullis alone. |            10+             |      Catastrophic (requires team/equipment) |

> [!NOTE]
> Cards played from hand meet [[Strength]] with **0 flips**. Any remaining [[Strength]] is met by flipping cards from the deck; by default, [[Severity]] equals the number of cards flipped (`1` Minor · `2` Moderate · `3` Severe · `4+` Catastrophic), unless modified by a domain-applicable [[Severity Table]] (such as armor or a conditioning trait) or GM adjudication.

---

## 4. Design Tenets for Card Authors

1. **Defender-Centric Action Drafting:**
   - Never write cards that say _"The GM flips cards to attack you."_ The challenge sets the static [[Strength]] and [[Color]]; the targeted player flips, spends, and decides how to mitigate consequences.
2. **Success at a Cost (for Obstacles):**
   - When authoring Adventuring [[Challenges]] and labor obstacles, success is default; meeting the challenge [[Strength]] extracts the realistic physical and stamina price (deck flips, [[Severity]], and elapsed time). Avoid binary pass/fail gates. For sudden, reactive perils (springing a trap, falling masonry, toxic bursts), author them as **Hazard Attacks** that test player defenses directly rather than using binary saving throws.
3. **Casual Realism:**
   - Ground all card text in cause-and-effect plausibility. Cross-reference injury timelines, armor weights, and physical exertion rates against the synthesis papers in `design/research/synthesis/`.
4. **Terminology & Prose Economy:**
   - **Avoid Redundant Parallel Synonyms:** When a game component or mechanic already has a canonical named identity (e.g., `Severity 1`), don't introduce a second parallel term (e.g., `"Tier 1"`) that means the exact same thing.
   - **Favor Natural Table Verbs Over Invented Container Nouns:** Describe physical card handling, presentation, and selection using everyday table verbs (e.g., _"draw cards"_, _"choose a Consequence matching the Severity"_) rather than inventing capitalized container nouns (_"Consequence Pool"_, _"Spread"_, _"Slate"_) that require their own glossary entries.
