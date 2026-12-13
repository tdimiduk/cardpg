# Design Precepts

This is a designer-facing companion to [Guiding Principles](guiding-principles.md). Where the Guiding Principles explain the **why** of our design and [Core Rules](../rules/core.md) explain the **how**, this document captures the concrete **how-to**: the preferred patterns, architectural constraints, and techniques we use when authoring new mechanics and content.

## Core Engine Philosophy

These precepts define the fundamental user-facing experience of the game's resolution systems.

### Presumption of Competence & Consequence-Driven Failure

**Core Principle:** Resolution starts from a presumption of competence (see [Guiding Principles](guiding-principles.md#presumption-of-competence--consequence-driven-failure)). Trained characters are on a trajectory to succeed, and outright failure happens only when mounting [[Consequences]] or narrative fallout explicitly compromise the attempt (such as snapped lockpicks, structural collapse, or an alerted sentry).

**Design Nuance:** Presumption of competence must never feel like a flat mechanical tax or an inescapable conveyor belt of attrition. The game must provide clear pathways to mitigate costs through preparation, leverage, and positioning, and support player-governed aborts so players can break off an attempt before suffering catastrophic consequences.

Crucially, **do not reject a rule because it allows success without significant cost.** The intent of this precept is that the rules offer complications rather than saying "No", while still freely saying "Yes". If an action is sufficiently easy, routine, or efficiently executed that a character accomplishes it with minimal effort or a trivial card spend, it is completely acceptable to succeed cleanly without collateral complications. If an action resolves without meaningful friction, the GM can simply say "yes" and move the story forward. Complications belong in moments of genuine strain, high stakes, or active opposition.

### Design for Narrative Possibility, Not Game States

**Core Principle:** An action's viability should be determined by its narrative context and its cost, not by an abstract game state. If a player can describe how their character performs an action and is willing to pay the associated costs and risk the consequences, the rules should facilitate that action.

**Rationale:** This implements **Ludonarrative Harmony**. It prevents dissonant, "gamey" player behavior and ensures that the mechanically optimal choice aligns with what makes sense in the story.

### Frame Extreme States as High-Risk Tradeoffs

**Core Principle:** When the core math of the game produces an extreme, high-risk outcome, do not treat it as a bug to be "fixed" with a limiting rule. Instead, frame it as a deliberate, high-stakes tactical choice for the player.

**Rationale:** This applies **Player Agency** and **Meaningful Choices Emerge from Tradeoffs and Pacing**. It creates dramatic, memorable play by allowing players to push the system to its limits and face the natural, emergent consequences.

---

## Mechanical Implementation

These precepts define the architectural patterns of the core game engine.

### Differentiate Primarily Through Core Math

**Core Principle:** The most elegant design is one where the distinctiveness and power of a game element fall out as a natural consequence of its core numerical stats. New keywords and special rules should be reserved for truly unique tactical functions that the core math cannot adequately represent.

**Case Study: Translating "Immunity" into High-Cost Thresholds**
When our research describes a defense as "functionally immune", we model it with steep, finite mechanical thresholds (such as a forgiving [[Severity Table]] that absorbs many flips, or a very high [[Strength]] requirement) rather than a binary "Immune" keyword. This keeps the core mechanic consistent and leaves room for extraordinary or supernatural attacks to punch through.

### Mandate Simultaneous Action Resolution

**Core Principle:** During [[Crisis Time]], all player and enemy actions are declared simultaneously and resolved simultaneously. This is a non-negotiable core of the action system.

**Rationale:** This directly supports the Combat pillar's goal of being fast-paced and decisive by eliminating turn-by-turn downtime.

### Frame Disengagement as a Tactical Problem

**Core Principle:** Disengaging from an active opponent is a difficult tactical problem that must be solved, not a default action that can be taken without consequence.

**Rationale:** This implements **Casual Realism** and **Player Agency**. It rewards clever positioning and tactical maneuvers while still preserving desperate retreat options as a safety valve.

### Respect the 10x Rule of Core Complexity

**Core Principle:** Complexity in the core rulebook costs **10x** as much as complexity distributed on specific cards. The core engine procedures in [core.md](../rules/core.md) must remain minimal, tactile, and intuitive to teach in two minutes. Nuance, situational mechanics, weapon dynamics, and recovery arcs belong on self-contained cards ([[Consequence]] cards, [[Action]] cards, [[Stance]] and item cards) rather than extensive rulebook glossaries.

**Rationale:** This enforces **Mechanical Elegance** and **Modular Design**. It keeps the barrier to entry low while allowing individual cards to carry rich tactical depth and verisimilitude.

### Digital-First Playtesting & Low Cognitive Load

**Core Principle:** Resolution mechanics must be computationally lightweight and minimize player cognitive drag. Near-term playtesting occurs primarily in our custom VTT, meaning physical tabletop ergonomics is a "nice to have" rather than a hard blocker during active exploration. We do not prematurely reject mechanics merely because physical drafting or card filtering would be fiddly at a physical table. Instead, we build and validate the richest, most expressive resolution and escalation systems in the VTT first, while keeping a plausible path to physical streamlining later. Across both media, strictly avoid mechanics that reward players for tracking the exact remaining card composition of their 24-card deck (card-counting), calculating complex probability curves mid-turn, or converting multiple layers of fractional math and token currencies.

**Rationale:** This supports **Casual Realism** and **Fun**. It keeps player attention focused on dramatic tactical choices and narrative stakes rather than mental arithmetic and procedural bookkeeping.

### Ensure Scale Invariance of Core Mechanics

**Core Principle:** The core engine procedures (calculating action [[Strength]], meeting [[Challenge]] difficulty from hand and blind deck flips, determining [[Severity]] from flip counts, and mapping flips through a [[Severity Table]]) must remain mathematically sound, intuitive, and computationally lightweight whether card values are in single digits, double digits, or triple digits. Never introduce formulas, caps, or resolution steps that assume card values will always stay in a fixed numeric range.

**Rationale:** Scale invariance supports both character advancement (see [Progression & Scaling Philosophy](progression-and-scaling.md)) and macro-scale resolution (where decks represent collective entities like armies, provinces, or kingdoms). Because [[Severity]] is measured by the *count* of cards flipped rather than a subtracted numerical remainder, proportional scaling between challenge [[Strength]] and card values keeps resolution equally fast and tactile at any scale.

---

## Content & Experience Design

These precepts guide the design of player-facing content such as cards, consequences, and advancement systems.

### Apply the Three Core Colors as a Universal Framework

**Core Principle:** The three Core [[Colors]] are the primary framework for categorizing actions and ensuring all character archetypes have meaningful ways to contribute to any [[Challenge]] across all Pillars of Play.

**Rationale:** This ensures every character can meaningfully contribute to any scene, turning encounters into multi-faceted puzzles for the entire party.

### Model Harm as a Tangible, Multi-Stage Process

**Core Principle:** Harm and its resolution should be modeled as a tangible, multi-stage process that creates new tactical and narrative challenges, never as simple numerical attrition.

**Rationale:** This supports **Tension Through Informed Risk** and **Presumption of Competence** by using [[Status Cards]] to model accumulating wear and [[Consequence]] cards (placed as [[Table Cards]]) to represent concrete tactical problems. It also establishes that character death is the ultimate outcome of a telegraphed process, not a random fluke.

**Design Nuance:** While injuries are tactile and impactful, they are structurally designed to be mended. In the default game mode, injuries are temporary narrative hurdles that drive the plot of recovery, rather than permanent, disabling scars.

### Design Advancement and Archetypes for Tangibility

**Core Principle:** Character advancement pairs **numerical scaling of cards** (upgrading [[Color]] values and action modifiers) with tangible, exciting new tools (unique [[Stances]], tactical keywords, and specialized [[Action]] cards). Core character fantasies should be supported by specific, active mechanics rather than dry, unflavored stats alone, while numerical growth on cards remains a fundamental engine of progression.

**Rationale:** Upgrading card values allows characters to tackle higher-[[Strength]] challenges and weather heavier blows within the universal card economy, while distinct card identities keep higher-tier play mechanically rich rather than an abstract math treadmill.

### Treat Removing Cards from Cycling as an Active Cost

**Core Principle:** Taking cards out of a character's cycling deck into persistent zones (such as placing them into ongoing tableaus or attaching them to targets) actively shrinks the draw pile and accelerates [[Fatigue Cycles]]. Removing cards from circulation is an active endurance cost and systemic liability for that character.

**Rationale:** Card designs, items, and resolution mechanics should only remove cards from circulation when deliberately imposing an endurance cost or high-stakes trade-off, never as a superficial bookkeeping shorthand.

### Use "Cards as Fuel" for Basic Tactical Recoveries in Content

**Core Principle:** When designing recovery tasks or tactical maneuvers on [[Consequence]] cards or specific actions (such as getting up from prone or clearing an immediate hindrance), specify costs as expending generic cards from hand (for example, *"[[Expend]] a card from your hand to stand up"*).

**Rationale:** This gives players a viable tactical use for [[Fatigue]] or low-value cards in hand while maintaining **Ludonarrative Harmony** (an exhausted hero spends their remaining poise to struggle back to their feet). It embeds tactical flexibility directly into card content without cluttering the core rulebook with a rigid list of global basic action rules.

### Core vs. Modular Design (The Pillars of Play Metric)

**Core Principle:** A mechanic belongs in the **Core Rules** if its removal would fundamentally break or diminish one of the four established Pillars of Play (Combat, Exploration, Social, Downtime). A mechanic belongs in an **Optional Module** if it adds a self-contained layer of depth or flavor to a pillar that already functions without it (such as `Clocks & Fronts`, `Snap Checks`, or `Vigilance`).

**Rationale:** This maintains **Mechanical Elegance** and **Modular Design**, keeping the core engine minimal while allowing groups to curate their desired level of granularity.
