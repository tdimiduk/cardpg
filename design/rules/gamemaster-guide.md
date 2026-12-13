# Gamemaster's Guide

## Core Principles

- **Fail Forward & Success at a Cost:** The story should never stall. An action doesn't simply pass or fail; it moves the narrative forward, with the tension coming from the _cost_ of success. Your primary role is to frame that cost.
- **Tension Through Informed Risk:** Danger should feel real and consequential, but character death is a telegraphed, dramatic outcome of a downward spiral, not a random event. Signal escalating risk so players have the agency to react.
- **Symmetrical Design:** All characters—PCs and NPCs alike—operate under the same core rules. NPCs have decks, suffer [[Fatigue]], and face [[Consequences]] just like the players do.

---

## Part 1: Adjudicating the Core Engine

### 1.1. Adjudicating Adventuring Challenges

When a player declares a goal or faces a hazard with meaningful stakes in [[Adventuring Time]], set two core parameters: [[Color]] and [[Strength]].

#### Setting [[Color]] and [[Strength]]

- **[[Color]]** is determined by the nature of the character's approach—forceful ([[Red]]), fast or subtle ([[Yellow]]), or planned and disciplined ([[Blue]]). See [Colors of Action](colors-of-action.md) for detailed examples.
- **[[Strength]]** sets the obstacle's difficulty on a single world-scale ladder spanning the full Grounded Heroism default (from starting characters averaging `~2.5`–`3` in a capable [[Color]] up through endgame heroes averaging `~6`–`7.5`). Use the same scale for sudden hazards:

| Difficulty         | [[Strength]] | What It Takes                                                            |
| :----------------- | :----------- | :----------------------------------------------------------------------- |
| **Routine**        | **`6`**      | Clean for any competent character (`2`–`3` cards starting).              |
| **Challenging**    | **`10`**     | Solid effort for a starter (`3`–`4` cards); routine for a veteran.       |
| **Difficult**      | **`15`**     | Risky push for a starter (`1`–`2` flips); clean for a master.            |
| **Very Difficult** | **`20`**     | High-stakes push for a starter (`2`–`3` flips); clean for a heroic master. |
| **Extreme**        | **`30`**     | Peak mortal feat; demands mastery, strong setup, or heroic skill.        |
| **Legendary**      | **`40`**     | Climactic heroic feat; mortals must break it down or stack preparation.  |
| **Mythic**         | **`55`**     | Upper edge of heroic capability; requires peak skill and favorable setup. |

  _Benchmarks & Modifiers:_ Treat each [[Strength]] value as the typical midpoint benchmark for that tier; nudge it up or down by roughly one card's worth (`±2`–`5`) for favorable tools, preparation, terrain, or worsening conditions. In **Strictly Grounded** campaigns (where masters peak around avg `~4.5`), slice off **Legendary** and **Mythic** as single-attempt targets—or use them to signal objectives that must be broken down into multiple steps, careful preparation, and situational alignment.

- **Labor Tasks (No Consequences):** For grueling or routine work with no consequence risk—only deck spend and elapsed time—specify "no [[Consequences]]" and a time rate per card spent (e.g., _"Clear the rubble: [[Red]] `15`, no [[Consequences]], `10 minutes` per card spent"_). The character still draws up to `4` cards (and may play an [[Approach]]) and then flips additional cards consequence-free until meeting [[Strength]], converting every card spent into elapsed time and deck attrition. To calibrate [[Strength]], pick a benchmark from the ladder above or multiply `~3` by the expected cards for an ordinary worker (e.g., `~15` for an hour of steady work, `~40` for a grueling multi-hour haul); higher-tier characters simply finish the same job in fewer cards and less time.

**GM Note:** If a task seems too broad (e.g., _"I storm the castle"_), either work with the player to identify an immediate first step or assign a prohibitively high [[Strength]] (e.g., `200+`) to signal macro-scale difficulty.

#### Situational Severity Tables

By default, every flipped card raises [[Consequence]] [[Severity]] one-for-one (`1` Minor · `2` Moderate · `3` Severe · `4+` Catastrophic). When a challenge's situation, equipment, or player preparation clearly cushions the fallout—or caps how badly things can go—declare an alternate [[Severity Table]] before cards are drawn:

| Curve Preset           | [[Severity Table]]                                              | Typical Narrative Context                                                    |
| :--------------------- | :-------------------------------------------------------------- | :--------------------------------------------------------------------------- |
| **Exposed / Lethal**   | `1` Minor · `2` Moderate · `3` Severe · `4+` Catastrophic       | Free-soloing a sheer cliff, disarming a hair-trigger trap, hostile ambush.   |
| **Mitigated / Robust** | `1–2` Minor · `3–4` Moderate · `5–6` Severe · `7+` Catastrophic | Belayed climb, standard lockpicking, guarded negotiation with a fallback.    |
| **Safe / Low-Stakes**  | `1` None · `2–3` Minor · `4–5` Moderate · `6+` Severe           | Unhurried research, routine craftwork, low-stakes persuasion (often capped). |

Reward players who describe concrete precautions (_"I'm tied off on a belay rope"_, _"I have a fallback cover story"_) by stretching the [[Severity Table]] or capping maximum [[Severity]] rather than making difficult tasks effortless.

#### Behind the Curtain: The Math of [[Strength]]

When improvising numbers relative to a specific character's tier, use this quick rule of thumb (where `Deck Avg` is roughly **`3`** for a starting character's strong [[Color]], **`~4.5`** for a Grounded Master, and **`~6`–`7.5`** for a Heroic Master):

- **Adventuring Challenges (including sudden hazards):** `Target Strength ≈ (Deck Avg) × (4 + Desired Flips)`
- **Labor Tasks (No Consequences):** `Target Strength ≈ (Deck Avg) × Expected Cards`

**Worked Examples _(Starting Character, `Deck Avg ≈ 3`)_:**

- _Leaping a treacherous chasm (`1` flip, no bail-out after card `2`):_ `3 × (4 + 1) = 15` (**Difficult**).
- _Picking a masterwork vault lock (`2`–`3` flips):_ `3 × (4 + 2.5) ≈ 20` (**Very Difficult**).
- _Resisting a potent venom (`2` flips, no bail-out):_ `3 × (4 + 2) = 18` (**Very Difficult**, nudged `-2`).
- _Hauling a mired wagon free (labor, ~`5` cards at `10 min/card`, no Consequences):_ `3 × 5 = 15` (`~50 min` of work).

#### Adjudicating Bailing Out, Time, and Retries

Drawing one card at a time into hand models **working under control**; crossing into deck flips models **overextension**. How bailing out and retrying work follows directly from what happens in the fiction while time passes—avoid arguing over whether a player's second try counts as a "different enough approach":

- **Static / Reversible Obstacles** _(unguarded locks, cliff faces, ancient ciphers)_: Characters may step back during hand draws (`0` [[Consequences]]) or pull back mid-flip (suffering the [[Consequence]] for flips taken so far), and may start a fresh attempt afterward. Each attempt—even an aborted one—consumes its **time block** (advancing torches, patrols, and the in-game clock) and **drawn cards** (cycling toward [[Fatigue]]). In unpressured scenes, this naturally models careful, methodical work bounded by fatigue and peak deck capability.
- **Live / Reactive Scenes** _(negotiations, sneaking past active guards, urgent triage)_: Backing off still moves the scene forward. Pausing mid-conversation or ducking back into cover ends that opening—the envoy grows impatient, the patrol shifts, or the opportunity closes.
- **Committed / Point-of-No-Return Tasks** _(chasm leaps, fleeting openings, poison, sudden hazards)_: Signal bail-out limits before the first card is drawn. A ballistic maneuver like a chasm leap or hasty bluff may allow **balking only during the first `1`–`2` cards** (aborting your run-up before committing, with no bail-out once you draw past that cutoff), whereas **poison, sudden hazards, and instant triggers** allow **no bail-out at all**.

#### Dynamic Adjustment: Gauging a Wounded Character

The [[Strength]] formula provides a baseline for a fresh character. A character with [[Status Cards]] clogging their deck or persistent [[Consequences]] on the table is operating at lower capacity, so a challenge that is a mere "warning shot" for a fresh character can be lethal for a wounded one. Whether you lower the [[Strength]] or let the world's difficulty stand is a deliberate tonal choice.

#### Group Challenges & Coordinated Retreats

You can resolve a complex party-wide maneuver as a single [[Challenge]] led by one character whose approach sets the [[Color]].

**Case Study: The Coordinated Retreat**

- **The Situation:** The party is ambushed from high ground and pinned down. They decide to execute an orderly fighting withdrawal to better cover.
- **Adjudication:**
  1. **Leader & [[Color]]:** The veteran warrior directs the withdrawal—a [[Blue]] [[Challenge]] (tactical coordination).
  2. **[[Strength]]:** Base **Challenging (`10`)**, raised to **Very Difficult (`20`)** because the ambushers hold high ground and active fire.
  3. **Resolution:** The warrior resolves the [[Blue]] `20` Adventuring [[Challenge]] on behalf of the group.
- **Interpreting the Outcome:**
  - **Clean Success (`0` Flips):** Clean fighting withdrawal to the new position.
  - **[[Severity 1]]–[[Severity 2]]:** The retreat succeeds at a cost—thinner cover, dropped gear, or a minor wound from a parting shot.
  - **[[Severity 3]]–[[Severity 4]]+:** A disorganized rout separating the party, or a key ally suffering a severe injury that turns the retreat into a rescue.

> [!NOTE]
> **`[OPEN QUESTION]` Group Challenges & Helping Scaling:** Pending playtesting, GMs may adjudicate cooperative Adventuring [[Challenges]] according to the fiction—for example: (a) all participants draw cards and pool values against a scaled-up target [[Strength]], (b) helpers contribute `1` drawn card each to a leader's attempt while only the leader flips, (c) everyone flips on shared labor tasks, or (d) a spotter/assistant stretches the leader's [[Severity Table]] rather than adding raw [[Strength]].

---

### 1.2. Managing NPCs & Antagonists

**Symmetrical Design** matters most during [[Crisis Time]], where NPCs and monsters use the same rules as PCs. Outside direct conflict, apply NPC mechanics only when an NPC is "on-camera" and the outcome is genuinely uncertain. Having antagonists enter a scene already carrying an [[card:Injury]] or extra [[card:Fatigue]] from prior events is a quick way to make the world feel alive.

#### Designing Mooks & Minions

Create distinct opponent archetypes by adjusting decks, armor, and [[Severity]] thresholds rather than inventing new rules:

- **Fragile Minions:** Treat weak mooks (goblins, untrained thugs) as taken out by **any [[Consequence]]** ([[Severity 1]]+) or a single [[Severity 2]]+ hit. They still threaten PCs when they commit cards to an [[Attack]], but a solid blow removes them without tracking lingering conditions.
- **Brutes & Mindless Monsters (e.g., Troll, Golem, Undead):** Pair a forgiving [[Severity Table]] (e.g., `1–3` Minor · `4–6` Moderate · `7–9` Severe · `10+` Catastrophic) with a creature [[Table Card]] rule that prevents defending from hand and/or non-divertable [[Attacks]]. These foes soak flips and keep swinging, preventing monster stun-lock and forcing PCs to respect heavy trades.
- **Armored or Tough Foes:** Give stalwart opponents armor or a forgiving [[Severity Table]] so they can absorb glancing blows, deliberately refuse to [[Divert]], and stay in the fight across multiple exchanges.
- **Skilled Duelists & Elites:** Pair standard or armored [[Severity Tables]] with visible hand reserves, engaging PCs directly in the hidden-hand commit-or-[[Divert]] mind game.

---

### 1.3. The Art of Consequences

#### Failure is a Consequence, Not a Default

A character facing an Adventuring [[Challenge]] succeeds at their immediate goal unless they bail out. Outright failure occurs only when a drawn [[Consequence]] card explicitly says so.

#### Status Cards vs. Table Consequences

Harm operates on two timescales:

- **[[Status Cards]] ([[card:Fatigue]], [[card:Injury]]) track campaign-level attrition.** Added to a character's deck, they dilute draws and degrade performance over the long haul, making rest and downtime meaningful.
- **Persistent [[Consequences]] ([[Table Cards]] such as _Armor Sundered_ or _Bleeding Out_) create urgent tactical imperatives.** Placed face up on the table, they impose immediate constraints and new battlefield objectives that drive a crisis toward resolution—turning a frontline fighter into a vulnerability or creating an urgent rescue clock for the party.

#### The Scale of Severity

- **[[Severity 1]] (Minor):** Fleeting friction or a light setback—noticeable hindrances a character can push through.
- **[[Severity 2]] (Moderate):** Meaningful impairment or a persistent complication putting the character on notice that pressing further carries serious danger.
- **[[Severity 3]] (Severe):** Major structural trauma or a crisis-grade setback; the character is badly compromised and must adapt or disengage.
- **[[Severity 4]]+ (Catastrophic):** Actionable incapacitation or a rescue clock in lethal threats, or hard task failure / a blown opportunity on non-lethal [[Challenges]].
  - **For Most Enemies:** Do not draw a card. The enemy is defeated; either invite the player to describe the finish or narrate it yourself and remove them from play immediately.
  - **For PCs and Major Villains:** Draw a [[Severity 4]]+ [[Consequence]] card. They are removed as an active combatant (e.g., _Unconscious_, _Trapped_, _Bleeding Out_) and become a narrative focus to protect or stabilize.

---

## Part 2: Managing the Flow of Play

### 2.1. Running Adventuring Time

[[Adventuring Time]] is the default mode of play for exploration, travel, and social scenes. Elapsed in-game time is your primary pacing tool—keeping torches, daylight, patrol schedules, spell durations, and campaign clocks grounded in the fiction, and serving as the shared clock for optional modules such as [Vigilance](modules/vigilance/vigilance.md).

- **The Exploration Clock & Time Accounting:** Assign realistic time costs to exploratory tasks (or read printed durations on travel and clock cards):
  - _Quick scan or standard corridor traversal:_ `5`–`10 minutes`.
  - _Thorough room search or delicate lockpicking:_ `10`–`15 minutes`.
  - _Extensive investigation or ritual preparation:_ `30`–`60 minutes`.
- **Arduous Terrain and Hazards:** Difficult terrain or harsh weather simply consumes more in-game time (e.g., slogging through a flooded fen takes `2 hours` instead of `1`), advancing torches, daylight, and active timers naturally. For acute physical hazards (freezing river crossings, toxic spores, rockfalls), use Adventuring [[Challenges]] (or sudden hazards).

---

### 2.2. Running Crisis Time

#### Facilitating Simultaneous Resolution

Because every participant acts in parallel during [[Crisis Time]], keep table momentum high: prompt everyone to commit face down together in the [[Plan Step]], reveal all [[Stacks]] and targets at once, resolve simultaneous [[Divert]] decisions, and narrate outcomes as happening together even when you walk through mechanical resolution one threat at a time.

> [!TIP]
> **Parallel Resolution:** With an experienced group, speed up the [[Resolve Step]] by announcing the final [[Color]] and [[Strength]] of each NPC [[Attack]] as soon as reveals and [[Divert]] choices lock in. Targeted players allocate hand cards and flip from their decks while you resolve player [[Attacks]] against your NPCs. Once all results are in, narrate the chaotic round in one go, spotlighting the most dramatic moments.

#### NPC Decision-Making

Use how NPCs commit cards, hold reserves, and [[Divert]] to express their intelligence and personality:

- **Mindless or Aggressive Foes (beasts, mooks, brutes):** Play [[Actions]] as soon as they can—if a goblin draws an [[Attack]] card and can pay its [[Cost]], it swings. Favor non-divertable [[Attacks]] (or refuse to [[Divert]]), relying on numbers or forgiving [[Severity Tables]] to pressure PCs into burning their hands defensively.
- **Cunning or Disciplined Foes (bandit captains, elite guards, duelists):** Play the full hand-management and [[Divert]] mind game. Hold `1`–`2` cards in hand as a visible deterrent, pass a round to rebuild a decisive [[Stack]], or hold back a key [[Defend]] card for a critical reversal.

---

### 2.3. The Flexible Resolution Scale

Choosing between a single Adventuring [[Challenge]] and full [[Crisis Time]] is your main pacing lever:

- **Use an Adventuring [[Challenge]]** when the outcome matters more than the beat-by-beat process (e.g., a single [[Red]] [[Challenge]] to intimidate bar thugs). Faster, but risk is consolidated into one resolution.
- **Enter [[Crisis Time]]** when moment-to-moment decisions are the heart of the drama (a duel, a monster fight, a high-stakes parley). More resource-intensive, giving players fine-grained tactical control.

#### Transitioning Between Modes

See [Transitions](core.md#transitions) for the core procedure:

- **Entering Crisis Time:** Reserve **Surprise** for genuine ambushes where an actor has no chance to react before the first blow lands, not merely when one side spots the other a moment sooner.
- **Sudden Hazards vs. Surprised Crisis:** Use a standalone sudden hazard in [[Adventuring Time]] for single-beat dangers (a lone snare, falling timber). Enter [[Crisis Time]] with **Surprise** when a hazard cascades into follow-up beats (a rockfall followed by a collapsing ledge) or pairs with an ambush. If a sudden hazard unexpectedly escalates into [[Crisis Time]] mid-resolution, treat that hazard as Round 1's ambush beat: let the target draw any remaining cards up to `4` and carry unused cards directly into Round 2.
- **Player-Initiated Crisis:** Any player may enter [[Crisis Time]] early to prepare or set up an ambush—drawing cards and acting across preparation rounds as normal, accepting the standard cost of expending their hand if the moment passes and the crisis ends.
- **Exiting Crisis Time:** End [[Crisis Time]] once immediate tension breaks and round-by-round positioning no longer matters. Characters expend remaining hand cards while the in-game clock continues undisturbed.
- **Narrative Movement & Sprinting:** A [[Crisis Time]] round spans roughly `2`–`3` seconds. Free stepping covers a pace or two alongside any action or pass; covering larger ground, crossing obstacles, or disengaging from close quarters uses your round's focus instead of declaring an [[Action]] (no extra card cost). Reserve expending `1`–`2` cards from hand only for extreme all-out sprints or desperate dashes where the character explicitly drops their guard for extra speed.

#### Narrative Scale

The core engine is scale-invariant: the main mechanical difference between a lone adventurer and an army is the numbers on their cards. An "assault the fortress" objective at [[Strength]] `200` is impossible for a lone hero, but a reasonable—if risky—undertaking for a player commanding a legion whose cards carry values in the `40`s and `50`s.

---

## Part 3: Building a Campaign

### 3.1. The Curated Experience: Using Modules

On top of the core engine, you can add optional modules to tune depth and campaign tone:

- **Consequence Decks:** Swapping or specializing Consequence Decks is the fastest way to change a campaign's stakes—from general physical and adventuring decks to decks tailored by [[Color]], damage type (Piercing, Fire), or domain (Social, Wilderness).
- **Optional Rules Modules:** Adopt only the subsystems your table wants. Related modules can be organized into a bundle where extensions declare prerequisites:
  - **[Vigilance](modules/vigilance/vigilance.md):** Adds standing alertness (`0` to `4`) and hourly stamina attrition in [[Adventuring Time]], with optional extensions for [Hyper-Vigilance](modules/vigilance/hyper-vigilance.md) and [Readied Card](modules/vigilance/readied-card.md).
  - **[Snap Check](modules/snap-check.md):** Lightweight binary check for fleeting awareness and spotting ambushes without risking [[Consequences]].
  - **[Narrative Actions](modules/narrative-actions.md):** Rules for improvised, freeform actions during [[Crisis Time]] without a printed [[Action]] card.
  - **[Clocks and Fronts](modules/clocks-and-fronts.md):** Deck-driven campaign threats and long-term player projects during [[Downtime]].

---

### 3.2. Building Dynamic Threats: Clocks and Fronts

The [Clocks and Fronts](modules/clocks-and-fronts.md) module uses **Clock Decks** to track threats that advance independently of the players' attention:

- **Fronts** organize major campaign threats (e.g., _The Iron Cult_, _The Wasting Plague_), each backed by a **Front Clock Deck** of escalating portents leading to an Impending Doom.
- A **Global Clock Deck** models the wider world during [[Downtime]], mixing flavor events, opportunities, and triggers that advance specific Fronts.
- Players can actively push back by adding **Interference Cards** to a Front's Clock Deck, diluting it and buying time.

---

### 3.3. Designing Challenges

Across a session or adventure arc, aim for balanced opportunities across [[Red]], [[Yellow]], and [[Blue]] approaches so every character archetype has room to shine.

#### Challenge Cards & Private GM Notes

Split structured obstacles into two parts:

- **The Challenge Card (Player-Facing):** An evocative description of the obstacle, `1`–`2` obvious Adventuring [[Challenges]] as starting points, and a reference number (e.g., `Obstacle 3.1`).
- **Your GM Notes (Private):** Keyed to the reference number, holding secret solutions (especially [[Blue]] investigative or lore pay-offs) and adjudication notes for creative approaches.

#### Case Study: The Chasm

**(Challenge Card 3.1)**
_A wide, deep chasm splits the ancient hall. A single, crumbling stone bridge, slick with moss, spans the gap._

- **Leap the Chasm:** Adventuring [[Challenge]] ([[Red]] `15`, no bail-out after card `2`)
- **Cross the Bridge:** Adventuring [[Challenge]] ([[Yellow]] `13`)

**(GM Notes — 3.1)**

- **Secret:** Examining the bridge's architecture (Adventuring [[Challenge]], [[Blue]] `11`) reveals the keystone is an illusion; a nearby statue holds a hidden switch that activates a solid magical bridge.
- **Adjudication:**
  - _Rope/Grapple:_ Poor anchor points on the far side—add a _Falling Rocks_ consequence to the consequence deck for this attempt.
  - _Climbing:_ Sheer, slick walls—Very Difficult Adventuring [[Challenge]] ([[Red]] or [[Yellow]] `18`–`20`).
