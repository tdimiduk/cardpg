---
title: "Core Resolution Mechanics: Open Design Space"
doc_type: iteration
track: ludology
origin: AI drafted
epistemic_status:
  confidence: high
  vetted_by_human: false
---

# Core Resolution Mechanics: Open Design Space

## Document Purpose & AI Collaboration Rules

This document defines the open design space, pipeline stages, and competing tensions for **Resolution Mechanics** in _caRdPG_. It is intentionally kept **free of specific candidate proposals** so that new exploration sessions are not anchored on existing solutions.

> [!IMPORTANT]
> **How AI Assistants Should Use This Document:**
>
> - **Never draft full multi-step rulebook procedures unprompted.** Attempting to invent a complete resolution system in one pass produces high-noise patchwork with hidden fatal flaws.
> - **When a Seed Document is Attached (`@candidates/...`):** Focus strictly on **pressure-testing and expanding that seed** against the pipeline stages and tensions below. Identify which tensions the seed naturally resolves, where the edge cases or friction points are, and 2–3 minimal options for bridging those gaps. Do not pitch unrelated mechanics.
> - **When Exploring Without a Seed:** Help analyze the trade-off space, identify hidden coupling between tensions, or—when asked for inspiration on a specific tension—provide **concise 1–2 sentence mechanical sparks / analogies** from board games, card games, or mechanism design so the human designer can quickly scan for useful directions.

---

## 1. The _caRdPG_ Paradigm & Substrate

_caRdPG_ differs fundamentally from mainstream d20 and dice-pool RPGs (see [paradigm-shifts.md](../../methodology/paradigm-shifts.md) for full context):

- **The 24-Card Universal Deck:** Each character has a 24-card deck representing stamina, focus, and training. Every card has numerical stats for all three Colors: `Red` (Force), `Yellow` (Finesse), and `Blue` (Discipline). There are no hit point bars, spell slots, or separate stamina pools; every action and defense spends cards from hand or deck.
- **Success at a Cost (Not Binary Pass/Fail):** Actions do not roll "to hit." The initiating actor sets a challenge, and the resolving actor succeeds or endures by paying the card cost—generating consequences when strained or overmatched.
- **Simultaneous Rounds & Passing Cadence:** In Crisis Time, all participants plan and resolve actions simultaneously in 2–3 second rounds. Because players draw only 2 cards per round, choosing to **Pass** (rarely less than 1 in 3 rounds, can be much higher if saving up for big cards) to bank cards for actions or hold reactive `Defend` cards is a core tactical decision.
- **Universal Across Domains & Scales:** The same core math resolves swordfights, courtroom debates, treacherous climbs, and macro-scale clashes (armies, factions).
- **What Consequence Cards Already Do:** Harm is modeled via `Status` cards (like `Fatigue`, which clutter the deck on reshuffle) and on-table `Consequence` / `Condition` cards. Every on-table Consequence carries a continual `passive:` penalty (taxing offense, hand size, deck quality, or defense) and a concrete recovery `Task:` (out-of-combat) and sometimes `Action:` (in-crisis) .

---

## 2. Stages of Resolution & Degrees of Freedom

Resolution flows through four conceptual stages. Most of our exploration focuses on **Stage 3** and **Stage 4**, while keeping track of all signals available from **Stage 1** and **Stage 2**:

```mermaid
flowchart LR
    S1["1. Initial Action\n(Color + Strength, Stack Size, Intent)"] --> S2["2. Impact Generation\n(Defend from Hand + Deck Flips = Impact)"]
    S2 --> S3["3. Impact -> Consequences\n(Primary Exploration Space)"]
    S3 --> S4["4. Consequence Severity\n(Deck & Tier Structure)"]
```

### Stage 1: Initial Action (Mostly Settled)

- **How it works:** The attacker (playing an Base Action stack) or the GM (setting a task or hazard) establishes a **`Color` + `Strength`**.
- **Assessment:** Clean and foundational; changing this would be a major divergence. Only modify Stage 1 if an idea is transformatively good.
- **Signals available from Stage 1:**
  - `Color` and `Strength`.
  - For character and monster attacks: the **committed Stack Size** (number of cards played from hand) and card tags.
  - Narrative **stated intent** (what the actor is actually trying to do to the target or environment).

### Stage 2: Impact Generation (Settled Scale-Invariant Core)

- **How it works:** After optionally playing a reactive `Defend` stack from hand (and applying passive `Defense` from gear), the resolving character flips cards from the top of their deck until the cumulative value in the challenge's `Color` meets or exceeds the remaining `Strength`. The number of flipped cards is the **`Impact` ($I$)**.
- **Assessment:** This is the cleanest scale-invariant resolution mechanic we have found (whether `Strength` is 8 against 2–3 value cards or 80 against 20–30 value cards, the flip count scales proportionally).
- **Signals available at the end of Stage 2:**
  - The integer **`Impact` ($I$)**.
  - The **physical flipped stack of $I$ cards** sitting face-up on the table (with their printed `Red`, `Yellow`, and `Blue` numbers, card types, and any flipped `Fatigue`/status cards).

### Stage 3: `Impact -> Consequences` (The Core Open Space)

- **How it works:** Converting the result of Stage 2 (plus equipment and current table state) into concrete on-table Consequences or states.
- **Input signals:** Everything from Stage 2, the table cards on the defender's tableau. The main one of interest here being any previous consequences the defender has suffered.
- **Core Ludological Role:** This stage governs how attack volume and intensity translate into fight momentum. It determines whether small/moderate Impact results create meaningful tactical control (hindering the defender's upcoming actions, stripping guard, or setting up follow-ups) or simply vanish, and how concentrated investments convert into decisive outcomes.

### Stage 4: Consequence Severity & Deck Structure (Open Question)

- **The tension:** We need distinct severity levels of consequences to manage **telegraphed danger** (escalating from minor setbacks to serious trauma and crisis states rather than sudden death).
- **Open trade-off:** Having ~4 separate severity decks per domain creates a heavy authoring and physical-deck burden. Mixing mild and severe consequences in a single deck per domain could remove that separation layer if paired with clean filtering rules—provided it doesn't introduce wild variance spikes or burdensome filtering ceremony.

---

## 3. The Core Tensions in `Impact -> Consequences`

Any mechanism for converting `Impact` into consequences lives in a web of competing goals. Use these tensions to evaluate what a design primitive gives us and what it trades away:

### A. Lethality, Pacing, and Buffer

1. **Anti-One-Shot Protection for PCs:** It should be very hard to take out a fresh PC in a single blow (it should basically never happen unless the players badly blunder into something **way** over their heads).
2. **Clean Minion Dispatch:** At the same time, the rules should cleanly allow dispatching a fragile "minion" in one solid blow without bespoke monster-only rules.
3. **Decisive Fights (Neither 1 Hit Nor 20 Conditions):** Combats must drive toward a conclusion without dragging out until a target has accumulated 20 conditions—yet characters need enough headroom to pick up some consequences from adventuring (hiking, stealth, social complications) and then take a few consequences in a fight without automatically getting knocked out.
4. **No Crushing Early Attrition:** The opening exchanges of a skirmish (generally) shouldn't immediately cripple a character's ability to play their hand/deck before the fight even gets going.

### B. Attack Economy & Armor Behavior

5. **Every Point of Impact Matters:** Each point of `Impact` an attacker forces should ideally be worth something (rather than vanishing as wasted division remainder).
6. **Heavy Harness Shrugs Off Minor Blows:** A knight in full harness should be able to mostly ignore routine blows—spending deck flips as physical effort, but suffering no real on-table consequences from minor hits. Heavy harness should also make it harder to get to serious consequences (you can't simply run someone covered in a sheet of steel through with a sword).
7. **Little Attacks (`Cost 0–2`) Are Not Useless:** Despite armor protection, small/efficient attacks (`Cost 0–2`) must have a real tactical purpose rather than bouncing off for zero value.
8. **Concentrated vs. Distributed Card Economy (Burst vs. Control & Certainty):**
   - **One-Hit Takedowns on High Investment Are Legitimate:** It is not inherently a balance failure if saving up 8–9 cards to score 12 Impact can take an enemy out in a single blow. In _caRdPG_'s card economy (drawing only 2 cards per round), banking 8–9 cards requires passing or doing very little for 4+ rounds, risks severe defensive collapse (leaving an empty draw deck if attacked), forfeits tempo, and wagers an entire encounter's worth of resources on a single action that could be parried, dodged, or blunted by a reactive defense.
   - **The True Pathology (Sub-Additive Futility):** The real breakdown occurs when spending those same 9 cards across three separate 3-card attacks is _strictly worse_: both substantially less likely to take the enemy out (e.g., because armor soak or condition thresholds reset between hits) _and_ devoid of meaningful intermediate value.
   - **The Desired Equilibrium (Efficiency vs. Control & Variance):** Taking an enemy out in **1 blow with 9 cards** vs. in **4 blows with 12 cards** is a healthy, desirable dynamic if and only if the distributed approach compensates for its higher aggregate card cost:
     - **Interim Control & Threat Reduction:** The smaller blows hindered the enemy along the way—forcing defensive card expenditures, imposing tactical conditions (`Off Balance`, stripped guard, loss of posture), or disrupting their planned actions, thereby protecting the attacker during the intervening rounds; and/or
     - **Reliability & Variance Reduction:** The incremental path offers steady, predictable progress that cannot be wiped out in one turn by an unlucky flip or a single high-strength reactive `Defend` stack.

### C. Cross-Domain Coupling Without "Unified Doom"

9. **Not Overly Combat-Focused:** The resolution loop must feel natural for exploration, stealth, and social challenges—not like a tactical wargame subsystem bolted onto non-combat scenes.
10. **No "Unified Doom":** Suffering a bruised ego or social embarrassment in court must not directly deplete your "consequence absorption" toward getting knocked unconscious by a club in an alleyway.
11. **Appropriate Cross-Domain Coupling:** Conversely, domains should not be hermetically sealed—if you twist your ankle hiking, it _should_ hurt you in combat; if you are caught sneaking into a manor at night, it _should_ make negotiating with the seneschal tomorrow morning harder.

### D. Agency Distribution

12. **Meaningful Defender Agency:** We want more defender interactivity in how consequences land ("rolling with the blow", choosing trade-offs, or counter-offering) than a purely passive lookup or random draw.
13. **Forward-Looking Attacker Agency:** We don't necessarily need heavy attacker micro-decisions inside the `Impact -> Consequences` step itself, though giving the attacker a clear way to think about _how they are driving a fight forward_ across the resolution process is valuable.

---

## 4. Reference Catalogs (For Later Stress-Testing)

When an idea or seed matures enough to test as a full candidate, cross-check it against:

- **[consequence-progression-design-space.md](consequence-progression-design-space.md)** — Consequence progression drivers, non-linear severity cliffs, warning windows, and rescuer inheritance from `crisis-progression-and-warning-signs.md`.
- **[candidates/README.md](candidates/README.md)** — Active candidate proposals and standalone exploration seeds.
- **[constraints.md](constraints.md)** — Detailed specification of settled engine invariants.
- **[pitfalls.md](pitfalls.md)** — Catalog of recurring failure modes and the proposal audit checklist.
- **[discarded-ideas.md](discarded-ideas.md)** & **[history.md](history.md)** — Prior mechanics and playtested generations that were retired and why.
