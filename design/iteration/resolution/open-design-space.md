# Core Resolution Mechanics: Open Design Space

## Document Purpose & AI Collaboration Rules

This document defines the open design space, pipeline stages, and competing tensions for **Resolution Mechanics** in _caRdPG_. It is intentionally kept **free of specific candidate proposals** so that new exploration sessions are not anchored on existing solutions.

> [!IMPORTANT]
> **How AI Assistants Should Use This Document:**
>
> - **Never draft full multi-step rulebook procedures unprompted.** Attempting to invent a complete resolution system in one pass produces high-noise patchwork with hidden fatal flaws.
> - **Test Beyond Combat:** When evaluating a seed or mechanic, always check it against at least one non-combat scenario (e.g., a single-check hazard, a multi-step exploration/crafting sequence, or a social negotiation) alongside combat.

---

## 1. The _caRdPG_ Paradigm & Substrate

_caRdPG_ differs fundamentally from mainstream d20 and dice-pool RPGs (see [paradigm-shifts.md](../../methodology/paradigm-shifts.md) for full context):

- **The 24-Card Universal Deck:** Each character has a 24-card deck representing stamina, focus, and training. Every card has numerical stats for all three Colors: `Red` (Force), `Yellow` (Finesse), and `Blue` (Discipline). There are no hit point bars, spell slots, or separate stamina pools; every action and defense spends cards from hand or deck.
- **Success at a Cost (Not Binary Pass/Fail):** Actions do not roll "to hit" and "skill checks" are not pass/fail. Instead, characters face a challenge (which may be set by another character attacking them). They then resolve the action (or attack against them) and determine what, if any, consequences they face.
- **Simultaneous Rounds & Passing Cadence:** In Crisis Time, all participants plan and resolve actions simultaneously in 2–3 second rounds. Because players draw only 2 cards per round, choosing to **Pass** (rarely less than 1 in 3 rounds, can be much higher if saving up for big cards) to bank cards for actions or hold reactive `Defend` cards is a core tactical decision.
- **Universal Across Domains & Scales:** The same core math resolves swordfights, courtroom debates, treacherous climbs, and macro-scale clashes (armies, factions).
- **What Consequence Cards Already Do:** Concrete harm and complications are modeled via on-table `Consequence` / `Condition` cards. Less specific "wear and tear" is modeled with `Status` cards that pollute a character's deck (like `Fatigue` or `Injury`). Every on-table Consequence carries a continual `passive:` penalty (taxing offense, hand size, deck quality, or defense) and a concrete recovery `Task:` (out-of-combat) and sometimes `Action:` (in-crisis).

---

## 2. Stages of Resolution & Degrees of Freedom

Resolution flows through four conceptual stages. Most of our exploration focuses on **Stage 3** and **Stage 4**, while keeping track of all signals available from **Stage 1** and **Stage 2**:

```mermaid
flowchart LR
    S1["1. Initial Challenge <br>(Color + Strength, Stack Size, Intent)"] --> S2["2. Impact Generation <br>(Reactive/Passive Modifiers + Deck Flips = Impact)"]
    S2 --> S3["3. Impact -> Consequences <br>(Primary Exploration Space)"]
    S3 --> S4["4. Consequence Severity <br>(Deck & Tier Structure)"]
```

### Stage 1: Initial Challenge (Mostly Settled)

- **How it works:** An initiating actor (playing a Base Action stack) or the GM (setting a task, hazard, or opposition) establishes a **`Color` + `Strength`**. This can also include `[tag]`s for the kind of action or domain (`[cut]`, `[climb]`, `[maneuver]`, `[social]`, `[stealth]`, ...).
- **Assessment:** Clean and foundational; changing this would be a major divergence. Only modify Stage 1 if an idea is transformatively good.
- **Signals available from Stage 1:**
  - `Color`, `Strength`, and action/domain tags (exact usage TBD, ideally shared across attacks and tasks/hazards).
  - For character and NPC actions: the **committed Stack Size** (number of cards played from hand).
  - Narrative **stated intent** (what the actor is actually trying to do to the target or environment).

### Stage 2: Impact Generation (Settled Scale-Invariant Core)

- **How it works:**
  1. _(Optional)_ Play a reactive stack from hand (e.g., a `Defend` card in combat, or a relevant skill/tool/Vigilance play) to contribute `Strength` or shift how the challenge resolves (e.g., resolving with a different `Color`).
  2. _(Open touchpoint)_ Apply any passive modifiers from on-table assets—such as armor, tools, or persistent skill/expertise cards (e.g., diplomatic, athletic, or crafting)—that modify the challenge or contribute `Strength`.
  3. The resolving character flips cards from the top of their deck until their cumulative `Strength` (from reactive/passive contributions plus the flipped cards' values in the active `Color`) meets or exceeds the challenge's `Strength`.
  4. The number of flipped cards is the **`Impact` ($I$)**.
- **Assessment:** This is the cleanest scale-invariant resolution mechanic we have found (whether `Strength` is 8 against 2–3 value cards or 80 against 20–30 value cards, the flip count scales proportionally).
- **Signals available at the end of Stage 2:**
  - The integer **`Impact` ($I$)**.
  - The **physical flipped stack of $I$ cards** sitting face-up on the table (with their printed `Red`, `Yellow`, and `Blue` numbers, card types, and any flipped `Fatigue`/status cards).

### Stage 3: `Impact -> Consequences` (The Core Open Space)

- **How it works:** Converting the result of Stage 2 (plus on-table assets like armor, skills, other gear, and current table state) into concrete on-table Consequences or states.
- **Input signals:** Everything from Stage 2 and the cards on the resolving character's tableau—especially any previous consequences they have suffered and any persistent skill, expertise, or gear cards relevant to the challenge.
- **Core Ludological Role:** This stage governs how challenge intensity and repetition translate into fallout and momentum. It must serve both **single-check resolutions** (producing proportionate, immediately legible complications from a one-off hazard or task) and **multi-step / multi-exchange sequences** (translating repeated pressure in a negotiation, multi-pitch climb, crafting project, or fight into tactical leverage, eroded footing, and decisive outcomes).

### Stage 4: Consequence Severity & Deck Structure (Open Question)

- **The tension:** We need distinct severity levels of consequences to manage **telegraphed danger** (escalating from minor setbacks to serious trauma and crisis states rather than sudden death).
- **Open trade-off:** Having ~4 separate severity decks per domain creates a heavy authoring and physical-deck burden. Mixing mild and severe consequences in a single deck per domain could remove that separation layer if paired with clean filtering rules—provided it doesn't introduce wild variance spikes or burdensome filtering ceremony.

---

## 3. The Core Tensions in `Impact -> Consequences`

Any mechanism for converting `Impact` into consequences lives in a web of competing goals. The core engine must satisfy the **universal tensions** across all domains first, and then hold up under the **high-intensity conflict & combat stress tests**.

### 3.1. Universal Resolution Tensions (All Domains)

1. **Flexible Granularity (Single-Check & Multi-Step Breakdown):** Resolution must feel natural and legible both for a one-off check (scaling a wall, bluffing a guard) and for multi-step sequences, including when players judge a single high-`Strength` challenge too risky and deliberately break it into smaller incremental steps toward their goal.
2. **Telegraphed Danger & No Sudden Collapse:** It should be very hard to take out or catastrophically ruin a fresh PC in a single resolution (it should basically never happen unless the players knowingly do something that is clearly incredibly risky or badly blunder into something **way** over their heads). Escalating severity must also make sense for non-lethal stakes (blown cover, losing the room, lost in a storm), not just physical trauma.
3. **Decisive Scenes Without Condition Bloat:** Extended conflicts and challenges must drive toward a conclusion without dragging out until a character has accumulated 20 conditions. However, characters need enough headroom to pick up some consequences from adventuring (hiking, stealth, social complications) and then take a few consequences in a subsequent crisis without automatically collapsing.
4. **No Crushing Early Attrition:** The opening exchanges of a scene or skirmish (generally) shouldn't immediately cripple a character's ability to play before the situation even gets going.
5. **Every Point of Impact Matters:** Each point of `Impact` generated should ideally be worth something (rather than vanishing as wasted division remainder), at least probabilistically.
6. **Expertise & Protection Shrug Off Routine Pressure (Skill & Gear Analogues):** On-table assets (physical armor in combat, or persistent skill/expertise and tool cards in non-combat domains) should be able to shift how matching challenges resolve: letting a skilled or well-protected character largely absorb routine pressure (spending deck flips as effort without suffering real on-table consequences) and making it harder to escalate to serious fallout. _(The exact framing for non-combat skill table cards is an open part of this space.)_
7. **No "Unified Doom":** Suffering a bruised ego or social embarrassment in court must not directly deplete your "consequence absorption" toward getting knocked unconscious by a club in an alleyway.
8. **Appropriate Cross-Domain Coupling:** Conversely, domains should not be hermetically sealed: if you twist your ankle hiking, it _should_ hurt you in combat; if you are caught sneaking into a manor at night, it _should_ make negotiating with the seneschal tomorrow morning harder.
9. **Meaningful Resolving-Actor Agency:** We want more interactivity for the character facing the challenge in how consequences land ("rolling with the blow", pivoting a blundered argument, choosing trade-offs, or counter-offering) than a purely passive lookup or random draw.

### 3.2. High-Intensity Conflict & Combat Stress Tests

In addition to feeling natural across exploration, stealth, and social play, the universal engine must survive the sharpest mathematical edge cases of combat and head-to-head conflicts:

10. **Clean Minion Dispatch:** Alongside anti-one-shot protection for fresh PCs, the rules should cleanly allow dispatching a fragile "minion" in one solid blow without bespoke monster-only rules.
11. **Heavy Harness vs. Little Attacks (`Cost 0–2`):**
    - **Heavy Harness Shrugs Off Minor Blows:** It is ok (and probably desired) that a fresh knight in heavy harness is at little risk from routine sword blows (spending deck flips as physical effort, but rarely suffering real on-table consequences). Heavy harness should also make it harder to get to serious consequences (you can't simply run someone covered in a sheet of steel through with a sword).
    - **Little Attacks (`Cost 0–2`) Are Not Useless:** Despite armor protection, small/efficient attacks (`Cost 0–2`) must have a real tactical purpose and not just be a trap option.
12. **Concentrated vs. Distributed Card Economy (Burst vs. Control & Certainty):**
    - **One-Hit Takedowns on High Investment Are Legitimate:** It is not inherently a balance failure if saving up 8–9 cards to score 12 Impact can take an enemy out in a single blow. In _caRdPG_'s card economy (drawing only 2 cards per round), banking 8–9 cards requires passing or doing very little for 4+ rounds, forfeits tempo, and wagers an entire encounter's worth of resources on a single action that could be parried, dodged, or blunted by a reactive defense.
    - **The True Pathology (Sub-Additive Futility):** The real breakdown occurs when spending those same 9 cards across three separate 3-card attacks is _mostly just worse_: both substantially less likely to take the enemy out (e.g., because armor soak or condition thresholds reset between hits) _and_ devoid of meaningful intermediate value.
    - **The Desired Equilibrium (Efficiency vs. Control & Variance):** Taking an enemy out in **1 blow with 9 cards** vs. in **4 blows with 12 cards** is a healthy, desirable dynamic if and only if the distributed approach compensates for its higher aggregate card cost. At least one of these should be true:
      - **Interim Control & Threat Reduction:** The smaller blows hindered the enemy along the way: forcing defensive card expenditures, imposing tactical conditions or injuries that hurt the enemy's ability to counterattack, or disrupting their planned actions, thereby protecting the attacker during the intervening rounds.
      - **Reliability & Variance Reduction:** The incremental path offers steady, predictable progress that feels compelling compared to betting on a single action. In particular this is likely to include less susceptibility to a particularly effective `Defend` card.
13. **Forward-Looking Initiator Agency:** We don't necessarily need (or even want) heavy attacker/initiator micro-decisions inside the `Impact -> Consequences` step itself, though giving the initiating actor a clear way to think about _how they are driving a scene or fight forward_ across the resolution process is valuable.

---

## 4. Reference Catalogs (For Later Stress-Testing)

When an idea or seed matures enough to test as a full candidate, cross-check it against:

- **[consequence-progression-design-space.md](consequence-progression-design-space.md)** — Consequence progression drivers, non-linear severity cliffs, warning windows, and rescuer inheritance from `crisis-progression-and-warning-signs.md`.
- **[candidates/README.md](candidates/README.md)** — Active candidate proposals and standalone exploration seeds.
- **[constraints.md](constraints.md)** — Detailed specification of settled engine invariants.
- **[pitfalls.md](pitfalls.md)** — Catalog of recurring failure modes and the proposal audit checklist.
- **[discarded-ideas.md](discarded-ideas.md)** & **[history.md](history.md)** — Prior mechanics and playtested generations that were retired and why.
