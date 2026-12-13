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

Your most frequent and important task in [[Adventuring Time]] is adjudicating [[Challenges]]. When a player declares a goal or faces a hazard with meaningful stakes, you set two core parameters: [[Color]] and [[Strength]].

#### Setting `Color` and `Strength`

- **[[Color]]** is determined by the _nature_ of the approach. The [Colors of Action](colors-of-action.md) document provides detailed examples, guided by three principles:
  - **[[Red]]** (Force, Endurance, Presence, Passion, Dominion): Direct, overwhelming force. Smashing obstacles, enduring hardship or toxins, intimidating through presence, or making a passionate appeal.
  - **[[Yellow]]** (Speed, Precision, Perception, Cunning, Finesse): Speed, subtlety, and cleverness. Reflexes, deft maneuvering, fast-talking, lockpicking, or spotting hidden details under pressure.
  - **[[Blue]]** (Intellect, Planning, Discipline, Lore, Intrigue): Control, knowledge, and strategy. Deciphering clues, recalling lore, executing a multi-step scheme, or exercising self-control.
- **[[Strength]]** sets the obstacle's difficulty on a single world-scale ladder spanning the full **Grounded Heroism** default (from starting characters averaging `~2.5`–`3` in a capable Color up through endgame heroes averaging `~6`–`7.5`). Use the **same scale for sudden hazards**:

| Difficulty         | [[Strength]] | What It Takes                                                            |
| :----------------- | :----------- | :----------------------------------------------------------------------- |
| **Routine**        | **`6`**      | Clean for any competent character (`2`–`3` cards starting).              |
| **Challenging**    | **`10`**     | Solid effort for a starter (`3`–`4` cards); routine for a veteran.       |
| **Difficult**      | **`15`**     | Risky push for a starter (`1`–`2` flips); clean for a master.            |
| **Very Difficult** | **`20`**     | High-stakes push for a starter (`2`–`3` flips); clean for a heroic master. |
| **Extreme**        | **`30`**     | Peak mortal feat; demands mastery, strong setup, or heroic skill.        |
| **Legendary**      | **`40`**     | Climactic heroic feat; mortals must break it down or stack preparation.  |
| **Mythic**         | **`55`**     | Upper edge of heroic capability; requires peak skill and favorable setup. |

  _Benchmarks & Modifiers:_ Treat each [[Strength]] value as the typical midpoint benchmark for that tier; nudge it up or down by roughly one card's worth (`±2`–`5`) for favorable tools, preparation, terrain, or worsening conditions. In **Strictly Grounded** campaigns (where masters peak around avg `~4.5`), slice off **Legendary** and **Mythic** as single-attempt targets—or use them to signal objectives that must be broken down into multiple tasks, careful preparation, and situational alignment.

- **Labor Tasks (No Consequences):** For grueling or routine work with no consequence risk—only stamina and elapsed time—specify **"no [[Consequences]]"** and a time rate per card spent (e.g., _"Clear the rubble: [[Red]] `15`, no [[Consequences]], `10 minutes` per card spent"_). The character still draws up to `4` cards (and may play an [[Approach]]) and then flips additional cards consequence-free until meeting [[Strength]], converting every card spent into elapsed time and deck spend fatigue. To calibrate [[Strength]], pick a benchmark from the ladder above or multiply `~3` by the expected cards for an ordinary worker (e.g., `~15` for an hour of steady work, `~40` for a grueling multi-hour haul); higher-tier characters simply finish the same job in fewer cards and less time.

**GM Note:** If a task seems too broad (e.g., _"I storm the castle"_), either work with the player to identify an immediate first step or assign a prohibitively high [[Strength]] (e.g., `200+`) to signal macro-entity / campaign-scale difficulty.

#### Situational Severity Tables

By default, every flipped card raises [[Consequence]] [[Severity]] one-for-one (`1` Minor · `2` Moderate · `3` Severe · `4+` Catastrophic). When a challenge's situation, equipment, or player preparation clearly cushions the fallout—or caps how badly things can go—you may declare an alternate [[Severity Table]] before cards are drawn:

| Curve Preset           | [[Severity Table]]                                              | Typical Narrative Context                                                    |
| :--------------------- | :-------------------------------------------------------------- | :--------------------------------------------------------------------------- |
| **Exposed / Lethal**   | `1` Minor · `2` Moderate · `3` Severe · `4+` Catastrophic       | Free-soloing a sheer cliff, disarming a hair-trigger trap, hostile ambush.   |
| **Mitigated / Robust** | `1–2` Minor · `3–4` Moderate · `5–6` Severe · `7+` Catastrophic | Belayed climb, standard lockpicking, guarded negotiation with a fallback.    |
| **Safe / Low-Stakes**  | `1` None · `2–3` Minor · `4–5` Moderate · `6+` Severe           | Unhurried research, routine craftwork, low-stakes persuasion (often capped). |

Reward players who describe concrete precautions (_"I'm tied off on a belay rope"_, _"I have a fallback cover story"_) by stretching the [[Severity Table]] or capping maximum [[Severity]] rather than making difficult tasks effortless.

#### Behind the Curtain: The Math of `Strength`

When improvising numbers relative to a specific character's tier, use this quick rule of thumb (where `Deck Avg` is roughly **`3`** for a starting character's strong Color, **`~4.5`** for a Grounded Master, and **`~6`–`7.5`** for a Heroic Master):

- **Adventuring Challenges (including sudden hazards):** `Target Strength ≈ (Deck Avg) × (4 + Desired Flips)`
- **Labor Tasks (No Consequences):** `Target Strength ≈ (Deck Avg) × Expected Cards`

**Worked Examples _(Starting Character, `Deck Avg ≈ 3`)_:**

- _Leaping a treacherous chasm (`1` flip, no bail-out after card `2`):_ $3 \times (4 + 1) = \mathbf{15}$ (**Difficult**).
- _Picking a masterwork vault lock (`2`–`3` flips):_ $3 \times (4 + 2.5) \approx \mathbf{20}$ (**Very Difficult**).
- _Resisting a potent venom (`2` flips, no bail-out):_ $3 \times (4 + 2) = \mathbf{18}$ (**Very Difficult**, nudged `-2`).
- _Hauling a mired wagon free (labor, ~`5` cards at `10 min/card`, no Consequences):_ $3 \times 5 = \mathbf{15}$ (**Steady**, `~50 min` of work).

#### Adjudicating Bailing Out, Time, and Retries

Drawing one card at a time into hand models **working under control**; crossing into deck flips models **overextension**. How bailing out and retrying work follows directly from what happens in the fiction while time passes—avoid arguing over whether a player's second try counts as a "different enough approach":

- **Static / Reversible Obstacles** _(unguarded locks, cliff faces, ancient ciphers)_: Characters may step back during hand draws (`0` [[Consequences]]) or pull back mid-flip (suffering the [[Consequence]] for flips taken so far), and may start a fresh attempt afterward. Each attempt—even an aborted one—consumes its **time block** (advancing torches, patrols, and the in-game clock) and **drawn cards** (cycling toward [[Fatigue]]). In unpressured scenes, this naturally models careful, methodical work bounded by fatigue and peak deck capability.
- **Live / Reactive Scenes** _(negotiations, sneaking past active guards, urgent triage)_: Backing off still moves the scene forward. Pausing mid-conversation or ducking back into cover ends that opening—the envoy grows impatient, the patrol shifts, or the opportunity closes.
- **Committed / Point-of-No-Return Tasks** _(chasm leaps, fleeting openings, poison, sudden hazards)_: Signal bail-out limits before the first card is drawn. A ballistic maneuver like a chasm leap or hasty bluff may allow **balking only during the first `1`–`2` cards** (aborting your run-up before committing, with no bail-out once you draw past that cutoff), whereas **poison, sudden hazards, and instant triggers** allow **no bail-out at all**.

#### Dynamic Adjustment: Gauging a Wounded Character

The [[Strength]] formula provides a baseline for a fresh character. When adjudicating for a character who is already injured or fatigued, you must be aware of two factors: their degraded performance and the escalating stakes. A character with Status Cards clogging their deck or Condition Cards penalizing their actions is operating at a lower capacity. Be mindful that a challenge that is a mere "warning shot" for a fresh character might now be potentially lethal for a wounded one. Whether you choose to lower the [[Strength]] to reflect their struggle or "let it ride" to emphasize the harshness of the world is a key tonal choice for you to make as GM.

#### Advanced Adjudication: Group Challenges & Coordinated Retreats

Adventuring [[Challenges]] scale beyond individual tasks. You can use a single [[Challenge]] to resolve complex maneuvers undertaken by the entire party, turning a potentially chaotic situation into one dramatic resolution. The key is to identify which character is leading the effort and what [[Color]] their approach represents.

**Case Study: The Coordinated Retreat**

- **The Situation:** The party has been ambushed by foes in a tactically superior position (e.g., on a high ridge or behind fortified cover). They are pinned down and decide they need to pull back to a more defensible position in an orderly fashion, creating openings for each other as they move. This is not a panicked rout; it is a tactical maneuver.

- **Your Adjudication:**
  1.  **Identify the Leader and the Approach:** The party's veteran warrior takes command, directing the others on when to move and when to press the enemy. This is an act of battlefield analysis and coordination. You rule that this is a [[Blue]] [[Challenge]], representing the intellect and planning required to execute the maneuver. The warrior resolves the [[Challenge]] on behalf of the group.
  2.  **Set the [[Strength]]:** You determine the base difficulty is **Challenging ([[Strength]] `10`)**. However, the ambushers have a significant advantage and are actively firing on them, so you raise the final [[Strength]] to **Very Difficult (`20`)**.
  3.  **Resolve the Challenge:** The warrior's player resolves the [[Blue]] `20` Adventuring [[Challenge]] as normal.
- **Interpreting the Outcome:** The [[Consequence]] (or lack thereof) now applies to the entire group's retreat.
  - **Clean Success (`0` Flips):** The warrior's plan is flawless. The party executes a clean fighting withdrawal, with some members harrying the enemy while others fall back. They reach the new position safely.
  - **Minor or Moderate Setback (`Severity 1`–`2`):** The retreat succeeds, but at a cost—such as `Exposed Position` (the new cover is thinner than hoped), `Dropped Pack` (someone loses vital gear in the haste), or a minor wound from a parting shot.
  - **Severe or Catastrophic Complication (`Severity 3`–`4+`):** The withdrawal goes badly wrong—a disorganized rout that separates the party, or a key character suffering a severe injury like a shattered ankle that turns the retreat into a desperate rescue.

By framing the complex group maneuver as a single [[Challenge]], you maintain the game's narrative momentum while creating a tense, high-stakes moment that hinges on the designated leader's cool-headedness and planning. This approach applies to many group activities, such as "Sneak past the guards," "Sail through the storm," or "Coordinate a diversion."

> [!NOTE]
> **`[OPEN QUESTION]` Group Challenges & Helping Scaling:** Pending playtesting, GMs may adjudicate cooperative Adventuring [[Challenges]] according to the fiction—for example: (a) all participants draw cards and pool values against a scaled-up target [[Strength]], (b) helpers contribute `1` drawn card each to a leader's attempt while only the leader flips, (c) everyone flips on shared labor tasks, or (d) a spotter/assistant stretches the leader's [[Severity Table]] rather than adding raw [[Strength]].

#### Adjudicating Narrative Actions

Players can always perform a Narrative Action if they don't have a specific Action Card. While their Action Cards represent trained techniques for which they are prepared, a clever improvisation can be just as potent. Your role in setting the modifier is to reward creative play that engages with the world.

Use the printed modifiers on a player's Action Cards as your benchmark. When a player declares a Narrative Action and chooses the cards to pay for it, **consider what a printed Action Card of that same cost would provide**. Use that as your baseline for its effectiveness.

- **The Clever Improvisation:** This is the ideal to encourage. The player describes an action that cleverly uses specific details of the scene, their equipment, or an opponent's situation. (_"I'll kick the brazier over to fill the room with smoke, covering my escape\!"_). This should be rewarded with a modifier comparable to, or even greater than, a printed Action Card of a similar cost.
- **The Standard Improvisation:** This represents a straightforward, generic attempt that lacks specific tactical nuance. (_"I hit him with my sword." "I try to persuade the guard."_). This is less effective than a trained technique. It should receive a negative modifier, making it noticeably weaker than a typical printed Action Card of the same cost.
- **The Ill-Suited Improvisation:** This is an action that is narratively plausible but a poor choice for the situation. (_"The knight in full plate armor tries to silently swim across the moat."_). This should receive a significant negative modifier to reflect its inherent ineffectiveness.

**A Note on Repetition:** A clever improvisation is, by its nature, unexpected. If a player attempts the same `Narrative Action` repeatedly in an encounter, its effectiveness should diminish as opponents adapt. As the GM, you should reduce the action's [[Strength]] modifier on each subsequent use, reflecting this new narrative reality. This encourages tactical variety and makes the world feel more responsive.

### 1.2. Managing NPCs & Antagonists

The principle of **Symmetrical Design** is most critical during Crisis Time, where NPCs and monsters use the same rules as player characters to ensure a fair and engaging tactical challenge. Outside of direct conflict, your application of the rules for NPCs should be a flexible tool, not a burden.

You are not expected to track the card flow and resources of every NPC in the background. Instead, use their mechanics to serve the narrative. You might call for an NPC to resolve a [[Challenge]] when they are "on-camera" and the outcome is uncertain, or when you want to inject a moment of chance to see what complications arise from their off-screen efforts.

To make the world feel dynamic and alive, consider having antagonists enter a scene already weakened. Perhaps they are nursing a Wound from a previous fight or have several Fatigue cards in their deck from a long pursuit. This signals that the world doesn't wait for the players to act.

#### Designing Mooks & Minions

You can create a wide variety of opponents by adjusting their decks, armor, and [[Severity]] thresholds rather than adding new rules:

- **Fragile Minions:** Treat weak mooks (such as goblins or untrained thugs) as taken out by **any [[Consequence]]** ([[Severity 1]]+) or by a single [[Severity 2]]+ hit. They can still pose a real threat on offense when they commit cards to an [[Attack]], but a single solid blow removes them from the fight without requiring you to track lingering conditions.
- **Brutes & Mindless Monsters (e.g., Troll, Golem, Undead):** Pair a forgiving [[Severity Table]] (e.g., `1–3` Minor · `4–6` Moderate · `7–9` Severe · `10+` Catastrophic) with a creature [[Table Card]] rule that prevents defending from hand and/or non-divertable [[Attacks]]. These foes soak flips and keep swinging, preventing monster stun-lock and forcing PCs to respect incoming heavy trades.
- **Armored or Tough Foes:** Give stalwart opponents armor or a forgiving [[Severity Table]] (shifting flip counts to lower [[Severity]]) so they can absorb glancing blows, deliberately refuse to [[Divert]], and stay in the fight across multiple exchanges.
- **Skilled Duelists & Elites:** Pair standard or armored [[Severity Tables]] with visible hand reserves, engaging PCs directly in the hidden-hand commit-or-[[Divert]] mind game.

#### Managing NPC Decks

Managing a large number of NPC decks during Crisis Time is a known challenge. Detailed best practices and digital tools to assist with this are currently in development and will be added to this guide once they have been thoroughly playtested.

### 1.3. The Art of Consequences

Consequences are the heart of the game's "Success at a Cost" model. Your role is to frame the outcomes in a way that is both mechanically sound and narratively interesting.

#### Failure is a Consequence, Not a Default

Remember, a player facing an Adventuring [[Challenge]] is assumed to succeed at their immediate goal unless they bail out. Outright failure should only occur when a player draws a [[Consequence]] card that explicitly says so.

#### Status vs. Condition Cards

While both card types represent harm, they operate on different time scales and serve distinct narrative purposes.

- **Status Cards (Wound, Fatigue) track campaign-level attrition.** These cards represent the slow accumulation of wear and tear. They are added to a character's deck, making them less efficient over the long haul. While they can have an impact in a fight, their primary role is to track the lingering costs of adventuring, making downtime and recovery meaningful.
- **Condition Cards (Armor Sundered, Bleeding Out) create urgent tactical imperatives.** These cards represent specific, critical complications that fundamentally alter the state of the crisis. Their accumulation is what forces a fight to its conclusion. They are not abstract penalties; they are new battlefield realities. A character with Armor Sundered is no longer a frontline combatant; they are a vulnerability. An ally who is Bleeding Out creates a new, desperate objective for the entire party that supersedes all others. These conditions impose harsh **constraints** on what a character can do and create **urgent new situations** that demand an immediate response, forcing the players to adapt to a rapidly deteriorating tactical landscape.

#### The Scale of Severity

While specific outcomes are determined by the Consequence Deck in use, each [[Severity]] tier has a clear narrative purpose:

- **[[Severity 1]] (Minor):** Fleeting friction or a light setback. These are the expected costs of a hard fight or risky task—noticeable hindrances that a character can push through.
- **[[Severity 2]] (Moderate):** Meaningful impairment or a persistent complication. These consequences impose real constraints and put a character on notice that pressing further carries serious danger.
- **[[Severity 3]] (Severe):** Major structural trauma or a crisis-grade setback. A character suffering a Severity 3 consequence is badly compromised and must adapt or disengage before the situation turns fatal.
- **[[Severity 4]]+ (Catastrophic):** Actionable incapacitation or a rescue clock in lethal threats, or hard task failure with complications / a blown opportunity on non-lethal [[Challenges]].
  - **For Most Enemies:** Do not draw a card. The enemy is simply defeated. Depending on your table's tone, either invite the player who delivered the blow to describe the finish ("Do you kill him, knock him out, or force him to yield?") or narrate the foe's defeat yourself. Remove them from play immediately to keep the pace high.
  - **For PCs and Major Villains:** Draw a `Severity 4+` [[Consequence]] card. This effectively removes them from the conflict as an active combatant, though they may retain limited agency to crawl or speak final words (e.g., `Unconscious`, `Trapped`, `Bleeding Out`). They remain in the scene as a narrative focus, often turning into an objective that must be protected or stabilized.

## Part 2: Managing the Flow of Play

One of your most important roles as GM is to manage the game's pacing and narrative focus. The rules provide two distinct modes of play for this purpose: the free-flowing, narrative-driven [[Adventuring Time]] and the structured, moment-to-moment tension of [[Crisis Time]]. The art of GMing lies in knowing which to use and when to transition between them.

### 2.1. Running Adventuring Time

Adventuring Time is the default mode of play, covering exploration, travel, and social encounters. Characters are not acting under immediate round-by-round pressure, so you resolve obstacles and tasks as Adventuring [[Challenges]] as needed.

#### Pacing: Tracking Time

In [[Adventuring Time]], elapsed in-game time is your primary pacing tool. Tracking realistic durations keeps torches, daylight, patrol schedules, spell durations, and campaign clocks grounded in the fiction—and serves as the shared clock for optional modules such as [Vigilance](modules/vigilance/vigilance.md).

- **The Exploration Clock & Time Accounting:**
  - Whether tracking time on a VTT game clock or using tabletop exploration turns, assign realistic time costs to exploratory tasks (or read printed durations on travel and clock cards):
    - _Quick scan or standard corridor traversal:_ `5`–`10 minutes`.
    - _Thorough room search or delicate lockpicking:_ `10`–`15 minutes`.
    - _Extensive investigation or ritual preparation:_ `30`–`60 minutes`.
- **Arduous Terrain and Hazards:**
  - Obstacles, difficult terrain, or weather that slow the party down simply consume more in-game time (e.g., slogging through a flooded fen takes `2 hours` instead of `1`), burning torches, consuming daylight, and advancing active timers naturally.
  - For acute physical hazards that don't take hours (such as freezing river crossings, toxic spores, or rockfalls), test the party using Adventuring [[Challenges]] (or sudden hazards) rather than manipulating the clock.

### 2.2. Running Crisis Time

Crisis Time is for tense, high-stakes conflicts where every moment matters. It is structured into rounds to handle the chaos of combat, a frantic chase, or a critical negotiation.

#### Managing Simultaneous Resolution

The core of [[Crisis Time]] is that all actions are declared and resolved simultaneously. This keeps the game fast-paced and ensures every player is engaged every round. As the GM, your procedure should be:

1. **[[Plan Step]]:** Announce the start of the round. All players (and you, for your NPCs) draw `2` cards and secretly commit an [[Action]] [[Stack]] face down (choosing any target) or pass.
2. **[[Resolve Step]]:** Once everyone is ready, reveal all committed [[Stacks]] and targets at once.
   - **Simultaneous [[Divert]]:** Threatened actors—both PCs and NPCs—simultaneously decide whether to [[Divert]] their committed [[Stack]] into defense.
   - **Resolve in Parallel:** Resolve all remaining actions and incoming [[Challenges]]. Targets allocate hand and diverted cards across incoming threats before flipping from their deck, and all suffered [[Consequences]] take effect simultaneously at the end of the step. Even when you walk through outcomes one by one for clarity, narrate them as happening together.
3. **[[Cleanup Step]]:** Everyone [[expends]] all cards played, diverted, or flipped during the round and trims their hand to their [[Hand Limit]] (default `6`).

> [!TIP]
> **Parallel Resolution:** With an experienced group, you can speed up the [[Resolve Step]] significantly. Once reveals and any simultaneous [[Divert]] choices are locked in, announce the final [[Color]] and [[Strength]] of each NPC [[Attack]] and let targeted players allocate cards from hand and flip from their decks while you resolve remaining player [[Attacks]] against your NPCs. Once all mechanical results are in, gather the outcomes and narrate the chaotic round in one go, spotlighting the most dramatic moments.

#### NPC Decision-Making

An NPC's hand of cards represents their available tactical options and current focus. Use how they commit cards, hold reserves, and [[Divert]] to express their intelligence and personality:

- **Mindless or Aggressive Foes (beasts, mooks, brutes):** Play [[Actions]] as soon as they can—if a goblin draws an [[Attack]] card and can pay its [[Cost]], it swings. Favor non-divertable [[Attacks]] (or simply refuse to [[Divert]]), relying on numbers or forgiving [[Severity Tables]] to pressure PCs into burning their hands defensively. This makes them predictable, relentless, and fast to run.
- **Cunning or Disciplined Foes (bandit captains, elite guards, duelists):** Play the full hand-management and [[Divert]] mind game. Hold `1`–`2` cards in hand as a visible deterrent—forcing PCs to respect that the foe can absorb a blow from hand rather than diverting—pass a round to set up a decisive [[Stack]], or hold back a key [[Defend]] card for a critical reversal.

### 2.3. The Flexible Resolution Scale: Your Pacing Tool

The choice between resolving a situation with a single Adventuring [[Challenge]] or entering full [[Crisis Time]] is your most powerful tool for controlling the game's pacing. This is a collaborative decision you should make with your players.

- **Use an Adventuring [[Challenge]]...** when the outcome is more important than the process. A scuffle with bar thugs could be a single [[Red]] [[Challenge]] to "Intimidate them into backing down." The risk is consolidated into one resolution, making it faster but potentially more swingy.
- **Enter Crisis Time...** when the moment-to-moment decisions are the heart of the drama. A duel with a sworn rival, a desperate defense against a monster, or a tense negotiation with a queen are all excellent candidates for Crisis Time. It's more resource-intensive but gives players greater control over the outcome.

#### Transitioning Between Modes

Moving between [[Adventuring Time]] and [[Crisis Time]] is a deliberate pacing call (see [Transitions](core.md#transitions) for the core procedure).

- **Entering Crisis Time:** Call for [[Crisis Time]] when second-by-second decisions matter. Reserve **Surprise** for genuine ambushes where an actor has no chance to react before the first blow lands, not merely when one side spots the other a moment sooner.
- **Sudden Hazards vs. Surprised Crisis:** Use a standalone sudden hazard in [[Adventuring Time]] for single-beat dangers (a lone snare, falling timber) so targets only expend the cards they draw. Enter [[Crisis Time]] with **Surprise** instead whenever a hazard cascades into follow-up beats (a rockfall followed by a collapsing ledge) or pairs with an ambush. If a sudden hazard unexpectedly escalates into [[Crisis Time]] mid-resolution, let the target draw any remaining cards up to `4` and carry unused cards directly into Round 2.
- **Player-Initiated Crisis:** Any player may declare their intent to enter [[Crisis Time]] early to prepare, focus, or set up an ambush—drawing cards and acting across preparation rounds as normal, while accepting the standard cost of expending their hand if the moment passes and the crisis ends.
- **Exiting Crisis Time:** End [[Crisis Time]] once immediate tension breaks and round-by-round positioning no longer matters. Characters expend any remaining cards in hand, while the in-game clock continues undisturbed.
- **Narrative Movement & Sprinting:** A [[Crisis Time]] round spans roughly `2`–`3` seconds. Free stepping covers a pace or two alongside an action; if a character uses their round's focus to cover larger ground, cross obstacles, or disengage from close quarters at a run or sprint, call for `1` or `2` cards [[expended]] from hand based on the distance and terrain.

#### GM Note on Narrative Scale

The core engine of the game is designed to scale. The bulk of the mechanical difference between a lone adventurer and an entire army is the numbers on their cards. This gives you a powerful tool for zooming the narrative in and out. An "assault the fortress" task might have a [[Strength]] of 200, making it impossible for a single hero. However, for a player controlling a legion whose deck contains cards with values in the 40s and 50s, that same [[Strength]] of 200 becomes a reasonable, though risky, undertaking. This allows you to handle truly epic-scale events using the exact same mechanics you use for a simple bar fight.

## Part 3: Building a Campaign

This section provides the tools and frameworks for campaign and adventure construction. It moves from the moment-to-moment adjudication of the rules to the long-term art of creating a dynamic and engaging world for the players to explore.

### **3.1. The Curated Experience: Using Modules**

A core principle of the game is **Modular Design**. The rules you've read in Parts 1 and 2 represent the core engine—a simple, robust foundation for resolving actions. On top of this foundation, you can add optional modules to add depth and tailor the game's tone to your group's preferences. This is your primary tool for creating a **Curated Experience**.
Think of your campaign as having a set of dials you can tune:

- **Consequence Decks:** This is the most common and impactful module. The core rules will provide a handful of decks to get you started, likely including a general-purpose "Physical Harm" deck for combat and an "Adventuring Challenges" deck for other obstacles. From there, you can increase the specificity to better match your campaign's tone. You might use decks tailored to each [[Color]] ([[Red]], [[Yellow]], [[Blue]]) to reflect the different risks of forceful vs. subtle actions, or get even more granular with decks for specific damage types (Piercing, Fire) or challenge types (Social, Wilderness). The decks you choose to include fundamentally change the game's stakes.
- **Advanced Rules Modules:** You can add more detailed subsystems for specific pillars of play. Related modules may be organized into a **module bundle**, where optional extensions list their **prerequisites** (for example, the [Vigilance](modules/vigilance/vigilance.md) bundle includes [Hyper-Vigilance](modules/vigilance/hyper-vigilance.md) and [Readied Card](modules/vigilance/readied-card.md), both of which require **Vigilance**).
  - A **Vigilance** module adds standing alertness (`0` to `4`) and hourly stamina attrition in [[Adventuring Time]].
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

- **Leap the Chasm:** [[Task]] ([[Red]] `15`, no bail-out after card `2`)
- **Cross the Bridge:** [[Task]] ([[Yellow]] `13`)

This gives the players two immediate, obvious options. Now, let's look at your private notes in your **GM's Guide**:
**(GM Guide - 3.1)**

- **Secret:** A character who examines the bridge's architecture and succeeds on a **[[Task]] ([[Blue]] `11`)** will notice the keystone is an illusion. A nearby statue has a hidden switch that activates a solid, magical bridge.
- **Adjudication:**
  - _Rope/Grapple:_ The far side has poor anchor points. Add the "Falling Rocks" consequence to the deck for this attempt.
  - _Climbing:_ The walls are sheer and slick. This is a Very Difficult [[Task]] ([[Strength]] `18`–`20`).

This structure gives you the best of both worlds: clear, actionable information for the players, and the hidden depth and adjudication support you need to run a dynamic and reactive encounter.

# Document Purpose

This is a GM-facing document.
Its purpose is to be the primary manual for the Gamemaster, providing the tools, procedures, and philosophy necessary to run the game effectively. It translates the high-level concepts from the Guiding Principles and Design Precepts into practical, actionable advice for adjudicating rules, managing the flow of play, and building a dynamic campaign.
