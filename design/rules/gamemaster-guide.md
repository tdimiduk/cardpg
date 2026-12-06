# Gamemaster's Guide

## Introduction: The GM's Role

Your role as Gamemaster (GM) is a blend of two crafts: the **Chronicler** and the **Artificer**. As the Chronicler, you present a consistent, believable world for the players to explore. As the Artificer, you interpret the game's rules and mechanics to bring that world to life.

This guide is built upon a few core philosophies that are essential to running the game effectively:

- **Fail Forward & Success at a Cost:** The story should never stall. An action doesn't simply pass or fail; it always moves the narrative forward, with the core tension coming from the _cost_ of success. Your primary role is to determine that cost.
- **Tension Through Informed Risk:** Danger should feel real and consequential, but character death is a telegraphed, dramatic outcome of a downward spiral, not a random event. Your job is to signal the escalating risk, giving players the agency to react.
- **Symmetrical Design:** All characters, whether controlled by players or the GM, operate under the same core rules. NPCs have decks, suffer fatigue, and face consequences just like the players do. This creates a fair and consistent world.

## Part 1: Adjudicating the Core Engine

This section details your side of the core rules, focusing on the key decisions you make to facilitate play.

### 1.1. Adjudicating Adventuring Challenges

Your most frequent and important task in [[Adventuring Time]] is adjudicating [[Challenges]]. When a player declares a goal with meaningful stakes, you set three parameters: [[Color]], [[Safe Limit]], and [[Strength]].

#### Setting `Color`, `Safe Limit`, and `Strength`

- **[[Color]]** is determined by the _nature_ of the approach. The [Colors of Action](colors-of-action.md) document provides detailed examples, guided by three principles:
  - **[[Red]]** (Force, Endurance, Presence, Passion, Dominion): Direct, overwhelming force. Smashing obstacles, enduring hardship, intimidating through presence, or making a passionate appeal.
  - **[[Yellow]]** (Speed, Precision, Perception, Cunning, Finesse): Speed, subtlety, and cleverness. Reflexes, deft maneuvering, fast-talking, lockpicking, or spotting hidden details under pressure.
  - **[[Blue]]** (Intellect, Planning, Discipline, Lore, Intrigue): Control, knowledge, and strategy. Deciphering clues, recalling lore, executing a multi-step scheme, or exercising self-control.
- **[[Safe Limit]]** measures **how much controlled effort the situation allows before the character is pushed into real risk** (blind deck flips):
  - **`0` (Blind Gamble):** No way to test the waters ahead of time (drinking an unknown draught, leaping blind in pitch darkness). Every card is a blind deck flip.
  - **`1`–`2` (Tight / Ballistic Opening):** A fleeting window or high-commitment maneuver (leaping a chasm, slipping past a sentry's glance, a quick word with a passing noble).
  - **`4` (Standard Default):** Typical deliberate obstacles (scaling a cliff pitch, picking a lock, persuading an envoy, tracking spoor).
  - **`6+` (Sustained Endeavor):** Methodical, long-form work where careful preparation absorbs most risk (multi-hour rituals, protracted negotiations, intricate surgery).
  - **`Unlimited` (Pure Labor):** Grueling or routine work with no consequence risk—only stamina and time. Pair an uncapped [[Safe Limit]] with a time rate (e.g., _"Clear the rubble: [[Red]] `24`, [[Safe Limit]] Unlimited, `10 minutes` per card drawn"_). The player draws one card at a time until meeting [[Strength]], converting effort directly into elapsed time and deck attrition without touching [[Consequences]].
- **[[Strength]]** scales in two dimensions—both the obstacle's raw difficulty and its [[Safe Limit]]. Use this baseline table for a typical starting character (assuming an average card value of ~`2.5`–`3` in a capable Color):

| [[Safe Limit]]          | Routine _(Usually Clean)_ | Challenging _(Clean or 1 Flip)_ | Difficult _(1–2 Flips)_  | Very Difficult _(2–3+ Flips)_ |
| :---------------------- | :------------------------ | :------------------------------ | :----------------------- | :---------------------------- |
| **`0` (Blind)**         | —                         | `3`–`4`                         | `5`–`7`                  | `8`–`12+`                     |
| **`1`–`2` (Tight)**     | `3`–`5`                   | `6`–`8`                         | `9`–`12`                 | `13`–`18+`                    |
| **`4` (Default)**       | `4`–`8`                   | `9`–`12`                        | `13`–`17`                | `18`–`24+`                    |
| **`6` (Sustained)**     | `8`–`14`                  | `15`–`18`                       | `19`–`24`                | `25`–`32+`                    |
| **`Unlimited` (Labor)** | `6`–`10` _(2–4 cards)_    | `12`–`18` _(4–6 cards)_         | `20`–`30` _(7–10 cards)_ | `35+` _(12+ cards)_           |

**GM Note:** If a task seems too broad (e.g., _"I storm the castle"_), either work with the player to identify an immediate first step or assign a prohibitively high [[Strength]] (e.g., `200+`) to signal campaign-scale difficulty.

#### Behind the Curtain: The Math of `Strength`

When improvising numbers on the fly, use this quick rule of thumb:

`Target Strength ≈ (Avg. Card Value) × (Safe Limit + Desired Flips)`

- **Avg. Card Value:** Roughly **`3`** for a character acting in a strong Color (`2` in a weak Color).
- **Safe Limit:** How many cards of controlled preparation the scene allows before overextension.
- **Desired Flips:** How many blind flips (base [[Severity]]) you expect the obstacle to force from an average hand (`0` for routine/achievable cleanly, `1`–`2` for risky, `3+` for perilous).

**Worked Examples:**

- _Leaping a narrow chasm (`Safe Limit 2`, risky = `1` flip):_ $3 \times (2 + 1) = \mathbf{9}$.
- _Picking a masterwork vault lock (`Safe Limit 4`, difficult = `2` flips):_ $3 \times (4 + 2) = \mathbf{18}$.
- _Hauling a mired wagon free (`Safe Limit Unlimited`, ~`6` cards of labor at `10 min/card`):_ $3 \times 6 = \mathbf{18}$ (`~1 hour` of work, zero Consequences).

#### Adjudicating Bailing Out, Time, and Retries

Drawing one card at a time into hand models **working within a margin of control**; crossing into deck flips models **overextension**. How bailing out and retrying work follows directly from what happens in the fiction while time passes—avoid arguing over whether a player's second try counts as a "different enough approach":

- **Static / Reversible Obstacles** _(unguarded locks, cliff faces, ancient ciphers)_: Characters may step back during hand draws (`0` [[Consequences]]) or pull back mid-flip (suffering the [[Consequence]] for flips taken so far), and may start a fresh attempt afterward. Each attempt—even an aborted one—consumes its **time block** (advancing torches, patrols, and the party's [[Vigilance]] clock) and **drawn cards** (cycling toward [[Fatigue]]). In unpressured scenes, this naturally models careful, methodical work bounded by fatigue and peak deck capability.
- **Live / Reactive Scenes** _(negotiations, sneaking past active guards, urgent triage)_: Backing off still moves the scene forward. Pausing mid-conversation or ducking back into cover ends that opening—the envoy grows impatient, the patrol shifts, or the opportunity closes.
- **Committed / Point-of-No-Return Tasks** _(chasm leaps, Sudden Hazards, irreversible triggers)_: Signal bail-out limits before the first card is drawn. A chasm leap may allow **balking before flips** (aborting your run-up during hand draws, with no bail-out once you leave the ledge and start flipping), whereas a **Sudden Hazard** or instant trigger allows **no bail-out at all**.

#### Dynamic Adjustment: Gauging a Wounded Character

The [[Strength]] formula provides a baseline for a fresh character. When adjudicating for a character who is already injured or fatigued, you must be aware of two factors: their degraded performance and the escalating stakes. A character with Status Cards clogging their deck or Condition Cards penalizing their actions is operating at a lower capacity. Be mindful that a challenge that is a mere "warning shot" for a fresh character might now be potentially lethal for a wounded one. Whether you choose to lower the [[Strength]] to reflect their struggle or "let it ride" to emphasize the harshness of the world is a key tonal choice for you to make as GM.

#### Advanced Adjudication: Group Actions & Coordinated Retreats

The General Action system is a powerful tool that scales beyond individual tasks. You can use it to resolve complex maneuvers undertaken by the entire party, turning a potentially chaotic situation into a single, dramatic resolution. The key is to identify which character is leading the effort and what [[Color]] their approach represents.

**Case Study: The Coordinated Retreat**

- **The Situation:** The party has been ambushed by foes in a tactically superior position (e.g., on a high ridge or behind fortified cover). They are pinned down and decide they need to pull back to a more defensible position in an orderly fashion, creating openings for each other as they move. This is not a panicked rout; it is a tactical maneuver.

- **Your Adjudication:**
  1.  **Identify the Leader and the Approach:** The party's veteran warrior takes command, directing the others on when to move and when to press the enemy. This is an act of battlefield analysis and coordination. You rule that this is a [[Blue]] action, representing the intellect and planning required to execute the maneuver. The warrior is the one who will perform the General Action on behalf of the group.
  2.  **Set the [[Strength]]:** You determine the base difficulty is **Challenging ([[Strength]] 25)**. However, the ambushers have a significant advantage and are actively attacking, so you increase the difficulty, setting the final [[Strength]] at **35**.
  3.  **Resolve the Action:** The warrior's player resolves the [[Blue]] 35 General Action as normal, flipping cards to meet the [[Strength]] and determining consequences based on their [[Defense]].

- **Interpreting the Outcome:** The consequences (or lack thereof) now apply to the entire group's retreat.
  - **Success (0 Consequences):** The warrior's plan is flawless. The party executes a perfect fighting withdrawal, with some members harrying the enemy and keeping them occupied while others fall back. They reach the new position safely.
  - **Success at a Cost (1-2 Consequences):** The retreat is successful, but costly. A consequence card might be `Exposed Position` (the new cover isn't as good as they thought), `Dropped Pack` (in the haste, someone loses vital gear), or a minor `Wound` for one character from a parting shot.
  - **Success with Severe Complications (3+ Consequences):** The plan goes badly wrong. The consequence might be a `Failure`, resulting in a disorganized rout where the party is separated. Or, a key character might suffer a severe `Injury` like a `Shattered Ankle`, turning the tactical retreat into a desperate rescue mission.

By framing the complex group maneuver as a single General Action, you maintain the game's narrative momentum while creating a tense, high-stakes moment that hinges on the designated leader's cool-headedness and planning. This approach can be applied to many group activities, such as "Sneak past the guards," "Sail through the storm," or "Coordinate a diversion."

#### Adjudicating Narrative Actions

Players can always perform a Narrative Action if they don't have a specific Action Card. While their Action Cards represent trained techniques for which they are prepared, a clever improvisation can be just as potent. Your role in setting the modifier is to reward creative play that engages with the world.

Use the printed modifiers on a player's Action Cards as your benchmark. When a player declares a Narrative Action and chooses the cards to pay for it, **consider what a printed Action Card of that same cost would provide**. Use that as your baseline for its effectiveness.

- **The Clever Improvisation:** This is the ideal to encourage. The player describes an action that cleverly uses specific details of the scene, their equipment, or an opponent's situation. (_"I'll kick the brazier over to fill the room with smoke, covering my escape\!"_). This should be rewarded with a modifier comparable to, or even greater than, a printed Action Card of a similar cost.
- **The Standard Improvisation:** This represents a straightforward, generic attempt that lacks specific tactical nuance. (_"I hit him with my sword." "I try to persuade the guard."_). This is less effective than a trained technique. It should receive a negative modifier, making it noticeably weaker than a typical printed Action Card of the same cost.
- **The Ill-Suited Improvisation:** This is an action that is narratively plausible but a poor choice for the situation. (_"The knight in full plate armor tries to silently swim across the moat."_). This should receive a significant negative modifier to reflect its inherent ineffectiveness.

**A Note on Repetition:** A clever improvisation is, by its nature, unexpected. If a player attempts the same `Narrative Action` repeatedly in an encounter, its effectiveness should diminish as opponents adapt. As the GM, you should reduce the action's [[Strength]] modifier on each subsequent use, reflecting this new narrative reality. This encourages tactical variety and makes the world feel more responsive.

### 1.2. Managing NPCs & Antagonists

The principle of **Symmetrical Design** is most critical during Crisis Time, where NPCs and monsters use the same rules as player characters to ensure a fair and engaging tactical challenge. Outside of direct conflict, your application of the rules for NPCs should be a flexible tool, not a burden.

You are not expected to track the card flow and resources of every NPC in the background. Instead, use their mechanics to serve the narrative. You might call for an NPC to resolve a [[General Action]] when they are "on-camera" and the outcome is uncertain, or when you want to inject a moment of chance to see what complications arise from their off-screen efforts.

To make the world feel dynamic and alive, consider having antagonists enter a scene already weakened. Perhaps they are nursing a Wound from a previous fight or have several Fatigue cards in their deck from a long pursuit. This signals that the world doesn't wait for the players to act.

#### Designing Mooks & Minions

You can create a wide variety of opponents by manipulating their core math, not by adding new rules. For fragile minions, [[Resilience]] is your most powerful tool.\*\*

- A character with [[Resilience]] 1\*\* will suffer a new severity level with every consequence, making them decline rapidly.
- A character with [[Resilience]] 0\*\* is taken out by the very first consequence they suffer. This is the perfect tool for creating minions who are threatening on offense but can be dispatched in a single, satisfying blow, minimizing your need to track them.

A common pitfall is setting [[Defense]] too low. Because [[Defense]] and [[Resilience]] have a multiplicative effect, a very low [[Defense]] can make an enemy trivially easy to defeat. A weak goblin with [[Defense]] 3** and [[Resilience]] 0** is an excellent template: they can still be a threat while they're active, but a single solid hit will remove them from the fight.

#### Managing NPC Decks

Managing a large number of NPC decks during Crisis Time is a known challenge. Detailed best practices and digital tools to assist with this are currently in development and will be added to this guide once they have been thoroughly playtested.

### 1.3. The Art of Consequences

Consequences are the heart of the game's "Success at a Cost" model. Your role is to frame the outcomes in a way that is both mechanically sound and narratively interesting.

#### Failure is a Consequence, Not a Default

Remember, a player attempting a General Action is assumed to succeed at their immediate goal. Outright failure should only occur when a player draws a Consequence Card that explicitly says so. This should be a rare and impactful event, reserved for high-severity outcomes.

#### Status vs. Condition Cards

While both card types represent harm, they operate on different time scales and serve distinct narrative purposes.

- **Status Cards (Wound, Fatigue) track campaign-level attrition.** These cards represent the slow accumulation of wear and tear. They are added to a character's deck, making them less efficient over the long haul. While they can have an impact in a fight, their primary role is to track the lingering costs of adventuring, making downtime and recovery meaningful.
- **Condition Cards (Armor Sundered, Bleeding Out) create urgent tactical imperatives.** These cards represent specific, critical complications that fundamentally alter the state of the crisis. Their accumulation is what forces a fight to its conclusion. They are not abstract penalties; they are new battlefield realities. A character with Armor Sundered is no longer a frontline combatant; they are a vulnerability. An ally who is Bleeding Out creates a new, desperate objective for the entire party that supersedes all others. These conditions impose harsh **constraints** on what a character can do and create **urgent new situations** that demand an immediate response, forcing the players to adapt to a rapidly deteriorating tactical landscape.

#### The Scale of Severity

While specific outcomes are determined by the Consequence Deck in use, each severity level has a clear narrative purpose. Remember that these effects are cumulative; a character suffering from a Severity 3 consequence is likely also dealing with the stacked penalties of multiple Severity 1 and 2 conditions.

- **Severity 1 (Acceptable Costs):** These are the expected hindrances of a fight. They are noticeable penalties that a character can and should expect to push through to achieve victory. They don't necessarily signal a need for a change in strategy, unless they are being handed out far too easily.
- **Severity 2 (The Turning Point):** These consequences impose significant constraints and should make a character feel vulnerable. A player taking a severity 2 consequence is on notice that they are at risk of being taken out if they take further attacks.
- **Severity 3 (Taken out)** The resolution of the conflict for that character.
  - **For Most Enemies:** Do not draw a card. The enemy is simply defeated. Depending on the your preferences and the scene and campaign tone either Invite the player who delivered the blow to describe the finish ("Do you kill him, knock him out, or force him to yield?") or narrate the foe's demise yourself. Remove the model from play immediately to keep the pace high.

  - **For PCs and Major Villains:** Draw a Severity 3 Consequence Card. This state effectively removes them from the conflict as a combatant, though they may retain limited agency to crawl or speak final words (e.g. `Unconsious`, `Trapped`, `Bleeding out`). They remain in the scene as a narrative focus, often turning into an objective that must be protected or stabilized.

## Part 2: Managing the Flow of Play

One of your most important roles as GM is to manage the game's pacing and narrative focus. The rules provide two distinct modes of play for this purpose: the free-flowing, narrative-driven [[Adventuring Time]] and the structured, moment-to-moment tension of [[Crisis Time]]. The art of GMing lies in knowing which to use and when to transition between them.

### 2.1. Running Adventuring Time

Adventuring Time is the default mode of play, covering exploration, travel, and social encounters. Characters are not acting under immediate pressure, so you resolve their actions with [[General Actions]] as needed.

#### Pacing: Paying for Vigilance

The core mechanics for exploration readiness—maintaining [[Vigilance]] (0 to 4 cards), keeping a [[Readied Card]], and paying for vigilance—are defined in [Vigilance](core-rules.md#vigilance).

As the GM, calling on the party to pay for vigilance is your primary pacing tool. It paces active travel, alertness, or strenuous exploration, converting narrative time, environmental friction, and sustained alertness directly into deck stamina attrition without requiring micro-tracking of rations or abstract stamina points.

- **The Exploration Clock & Time Accounting:**
  - Whether tracking time on a VTT game clock or using tabletop exploration turns, assign realistic time costs to exploratory tasks:
    - _Quick scan or standard corridor traversal:_ 5–10 minutes.
    - _Thorough room search or delicate lockpicking:_ 10–15 minutes.
    - _Extensive investigation or ritual preparation:_ 30–60 minutes.
  - When the cumulative active time reaches roughly **one hour**, characters pay for vigilance: all characters flush their Vigilance pool and choose their vigilance for the upcoming stretch. In civilized downtime or secure camp, if all characters are at ease (Vigilance 0), hours advance with zero card cost.

- **Adjudicating the Vigilance Dial:**
  - Players set their starting Vigilance level when setting out on an expedition (or whenever they pay for vigilance).
  - Players may raise their vigilance at any time outside crisis by dealing additional cards from their deck to their Vigilance pool (up to 4). These cards are committed stamina; they cannot be returned to the deck, and when paying for vigilance, the entire Vigilance pool flushes.
  - To lower vigilance (marching at ease to conserve stamina), players simply choose a smaller pool size (such as 0) when paying for vigilance. If the party finishes a fight or active delve stretch and immediately transitions into safe camp or downtime, call for paying for vigilance as they settle in so they flush the active stretch's pool and drop to `0` together on the shared party clock.

- **Arduous Terrain and Hazards:**
  - Obstacles, difficult terrain, or weather that slow the party down simply consume more in-game time (e.g., slogging through a flooded fen takes 2 hours instead of 1). Advancing the game clock burns torches, consumes daylight, and triggers paying for vigilance naturally.
  - For acute physical hazards that don't take hours (such as freezing river crossings, toxic spores, or rockfalls), test the party using [[General Actions]] or direct consequences rather than manipulating the clock.

### 2.2. Running Crisis Time

Crisis Time is for tense, high-stakes conflicts where every moment matters. It is structured into rounds to handle the chaos of combat, a frantic chase, or a critical negotiation.

#### Managing Simultaneous Resolution

The core of Crisis Time is that all actions are declared and resolved simultaneously. This is crucial for keeping the game fast-paced and ensuring every player is engaged in the action of every round. As the GM, your procedure should be:

1. **Plan Step:** Announce the start of the round. All players (and you, for your NPCs) draw two cards and secretly decide on their action for the round.
2. **Resolve Step:** Once everyone is ready, all actions are revealed at once. Go around the table, resolving each action's mechanics. Even though you resolve them sequentially for clarity, narrate the outcomes as if they all happened at the same time.

GM Tip: Parallel Resolution
With an experienced group, you can speed up the Resolve Step significantly. Announce all the NPC attacks and then hand the resolution of each attack to the targeted player. While they are flipping cards to defend themselves, you can resolve the outcomes of the players' attacks against your NPCs. Once all the mechanical results are in, you can pause, gather the outcomes, and narrate the entire chaotic round in one go, putting a "spotlight" on the most dramatic moments.

#### NPC Decision-Making

An NPC's hand of cards represents their available tactical options and current focus. Use the way they play these cards to express their intelligence and personality.

- **For simple or aggressive foes (like beasts or mooks):** Play their actions as soon as they can. If a goblin draws an Attack card and has enough cards in hand to play it, it will. This makes them predictable but relentless, and it's fast for you to run. Their nature is expressed through the limited, aggressive actions in their deck.
- **For cunning or disciplined foes (like a bandit captain or an elite guard):** Use more advanced tactics. A cunning foe might hold onto a powerful Attack card, waiting to draw the right cards to support it for a devastating blow. They might pass a turn to build up their hand, or hold back a key defensive card for a critical moment. This is where you can engage in the same hand-management puzzle as the players, making these NPCs feel like thinking, dangerous opponents.

### 2.3. The Flexible Resolution Scale: Your Pacing Tool

The choice between resolving a situation with a single General Action or entering full Crisis Time is your most powerful tool for controlling the game's pacing. This is a collaborative decision you should make with your players.

- **Use a General Action...** when the outcome is more important than the process. A scuffle with bar thugs could be a single Red General Action to "Intimidate them into backing down." The risk is consolidated into one roll, making it faster but potentially more swingy.
- **Enter Crisis Time...** when the moment-to-moment decisions are the heart of the drama. A duel with a sworn rival, a desperate defense against a monster, or a tense negotiation with a queen are all excellent candidates for Crisis Time. It's more resource-intensive but gives players greater control over the outcome.

#### Transitioning Between Modes

Moving between the two modes should be a clear and deliberate act.

- **To Crisis Time:** When a threat appears, the transition is determined by awareness.
  - **Mutual Awareness:** Both sides spot each other. Everyone picks up their Vigilance pool (including any readied card) and the first round of Crisis Time begins.
  - **Surprise:** One side catches the other completely unaware. As detailed in [Transitions](core-rules.md#transitions), surprised actors skip Round 1's **Plan Step**—drawing no cards and declaring no action, defending in Round 1 only with their starting hand from [[Vigilance]].
  - **Sudden Hazards vs. Surprised Crisis:** A standalone **Sudden Hazard** in [[Adventuring Time]] is the streamlined, single-beat equivalent of Round 1 of a surprised [[Crisis Time]] encounter—targets defend with [[Vigilance]] (and any [[Defend]] stacks), then expend and immediately replace only the lifted cards so a minor hazard does not flush their full pool. Whenever a hazard cascades into follow-up beats (a rockfall followed by a collapsing ledge) or pairs with an immediate ambush, enter [[Crisis Time]] with **Surprise** instead: targets defend Round 1 with their [[Vigilance]] pool, keep unspent cards for Round 2, and naturally rebuild poise at 2 cards per round. If a standalone Sudden Hazard unexpectedly escalates into [[Crisis Time]] mid-resolution, skip the Adventuring refill and carry any unpicked or unspent [[Vigilance]] cards directly into Round 2.
  - **Player-Initiated Crisis:** Any player can declare their intent to enter Crisis Time. This is the primary tool for modeling a character taking time to prepare, focus, or set up an ambush. This preparation comes at a significant cost; the player will draw cards and act as normal for as many rounds as they wish to prepare, but they must still pay the standard cost for ending a crisis (discarding their hand) when their preparation is complete.
- **Out of Crisis Time:** When the threat is gone or the tension breaks, the crisis ends. Crisis Time represents a state of heightened, second-by-second focus, and the cards in hand are the immediate tactical options relevant to that specific moment. Upon leaving the crisis, all characters expend any cards remaining in hand and deal face-down cards from their deck to refill their [[Vigilance]] pool to its prior level (or raise it higher, up to `4`). This reflects lingering post-combat adrenaline and keeps the party's shared hourly vigilance clock intact.

#### GM Note on Narrative Scale

The core engine of the game is designed to scale. The bulk of the mechanical difference between a lone adventurer and an entire army is the numbers on their cards. This gives you a powerful tool for zooming the narrative in and out. An "assault the fortress" task might have a [[Strength]] of 200, making it impossible for a single hero. However, for a player controlling a legion whose deck contains cards with values in the 40s and 50s, that same [[Strength]] of 200 becomes a reasonable, though risky, undertaking. This allows you to handle truly epic-scale events using the exact same mechanics you use for a simple bar fight.

## Part 3: Building a Campaign

This section provides the tools and frameworks for campaign and adventure construction. It moves from the moment-to-moment adjudication of the rules to the long-term art of creating a dynamic and engaging world for the players to explore.

### **3.1. The Curated Experience: Using Modules**

A core principle of the game is **Modular Design**. The rules you've read in Parts 1 and 2 represent the core engine—a simple, robust foundation for resolving actions. On top of this foundation, you can add optional modules to add depth and tailor the game's tone to your group's preferences. This is your primary tool for creating a **Curated Experience**.
Think of your campaign as having a set of dials you can tune:

- **Consequence Decks:** This is the most common and impactful module. The core rules will provide a handful of decks to get you started, likely including a general-purpose "Physical Harm" deck for combat and a "General Actions" deck for other challenges. From there, you can increase the specificity to better match your campaign's tone. You might use decks tailored to each [[Color]] (Red, [[Yellow]], Blue) to reflect the different risks of forceful vs. subtle actions, or get even more granular with decks for specific damage types (Piercing, Fire) or challenge types (Social, Wilderness). The decks you choose to include fundamentally change the game's stakes.
- **Advanced Rules Modules:** You can add more detailed subsystems for specific pillars of play.
  - A **Tactical Movement** module could introduce rules for zones, range bands, or a tactical grid to add more depth to positioning in combat.
  - A **Faction & Intrigue** module might add rules for managing alliances and long-term schemes.
  - An **Advanced Downtime** module could introduce mechanics for crafting, research, and building a stronghold.

As the GM, you should have a conversation with your players about the kind of game they want to play, and then select the modules that best support that vision.

### 3.2. Building Dynamic Threats: The Clocks and Fronts System

To make the world feel alive and create meaningful tradeoffs for the players, you need threats that advance and react to the players' actions—or inaction. The **Clocks and Fronts** system is a modular ruleset designed to create this external pressure, ensuring that time is a meaningful resource and that the players' choices have tangible consequences.
At its heart, the system uses **Clock Decks**—actual decks of cards—to represent the passage of time and the progression of threats.

- **Fronts** are your tool for organizing the major threats in your campaign, such as "The Iron Cult" or "The Wasting Plague." Each Front is represented by its own **Front Clock Deck**. This deck is filled with cards representing the grim portents and escalating actions the threat takes as it advances toward its ultimate goal.
- A **Global Clock Deck** models the wider world. During downtime, you'll draw from this deck to introduce flavor, random events, and—most importantly—triggers that instruct you to draw from a specific Front's Clock Deck, causing that threat to advance.

Players don't just react to Fronts; they can actively interfere with them. When players succeed in an action that hinders a Front, they add **Interference Cards** to that Front's Clock Deck. This dilutes the deck, pushing the impending doom further away and literally buying the world more time.  
This system turns the world from a static backdrop into a set of active, evolving challenges. For the complete rules on building and running this system, please refer to the **Game System: Clocks and Fronts** document.

### 3.3. Designing Challenges

This section provides a practical framework for designing the specific obstacles, encounters, and puzzles that make up your adventures. A well-designed challenge is one that engages the entire party and allows for creative problem-solving.

#### The Goal: Balanced Opportunity

Your primary goal when designing a series of challenges is to ensure that, across the course of a session or adventure arc, there are opportunities for all character archetypes to shine. You don't need to ensure every single obstacle has a clear Red, [[Yellow]], and Blue solution, but the adventure as a whole should feel balanced. This prevents any single character from dominating the spotlight or feeling useless.

#### The Toolkit: Challenge Cards & Your Guide

A structured challenge is best thought of as two distinct parts: the public information you present to the players, and the private information you keep for yourself. This allows you to provide clear starting points without stifling player creativity.

- **The Challenge Card:** This is the player-facing component. When players encounter the obstacle, you can present this information by reading it aloud or showing them a physical card. It should contain:
  1. **The Situation:** An evocative description of the obstacle.
  2. **Obvious Approaches:** One or two clearly defined Tasks that serve as a starting point. This prevents players from getting stuck and encourages them to think of even better solutions.
  3. **A Reference Number:** A small number in the corner (e.g., "Obstacle 2.5") that links to your private notes.
- **Your GM's Guide:** This is your private set of notes, keyed to the reference numbers on the Challenge Cards. Here, you'll keep:
  1. **Secret Knowledge:** Details about non-obvious solutions, especially those that reward investigation or specific character knowledge (often Blue-colored approaches).
  2. **Adjudication Notes:** Reminders to yourself on how to handle other creative solutions or specific consequences for failure.

This model is practical for table play and elegantly supports potential GM-less adventures in the future, where the "GM's Guide" simply becomes a "Story Booklet" that players are directed to.

#### Case Study: The Chasm

Let's revisit the chasm challenge using this framework. The players enter a chamber and you present them with the **Challenge Card**:
**(Challenge Card 3.1)**
_A wide, deep chasm splits the ancient hall. A single, crumbling stone bridge, slick with moss, spans the gap. It looks treacherous._

- **Leap the Chasm:** Task (Red 25)
- **Cross the Bridge:** Task ([[Yellow]] 22)

This gives the players two immediate, obvious options. Now, let's look at your private notes in your **GM's Guide**:
**(GM Guide \- 3.1)**

- **Secret:** A character who examines the bridge's architecture and succeeds on a **Task (Blue 18)** will notice the keystone is an illusion. A nearby statue has a hidden switch that activates a solid, magical bridge.
- **Adjudication:**
  - _Rope/Grapple:_ The far side has poor anchor points. Add the "Falling Rocks" consequence to the deck for this attempt.
  - _Climbing:_ The walls are sheer and slick. This is a Very Difficult Task ([[Strength]] 35+).

This structure gives you the best of both worlds: clear, actionable information for the players, and the hidden depth and adjudication support you need to run a dynamic and reactive encounter.

# Document Purpose

This is a GM-facing document.
Its purpose is to be the primary manual for the Gamemaster, providing the tools, procedures, and philosophy necessary to run the game effectively. It translates the high-level concepts from the Guiding Principles and Design Precepts into practical, actionable advice for adjudicating rules, managing the flow of play, and building a dynamic campaign.
