# Universal Guide to Writing Consequence & Condition Cards

A comprehensive reference manual and style guide for designers and AI agents authoring Consequence and Condition Cards for **caRdPG**.

These rules apply universally across **all proposed resolution mechanics** and content modules. For a working reference set implementing these patterns across Severities 1–4, see [prototype-consequences.yaml](prototype-consequences.yaml).

---

## 1. Core Philosophy & Golden Rules

Consequence cards are the mechanical engine of caRdPG's **"Default to Success at a Cost"** and **"Telegraphed Downward Spiral"** design precepts. They model physical harm, psychological stress, equipment failure, and tactical disruption as a tangible, multi-stage process rather than abstract hit-point subtraction.

### The Golden Rules

1. **Grounded Realism & Verisimilitude**: All consequences must be grounded in clinical medicine, biomechanics, material science, or historical research (refer to `design/research/consequences/consequence-database.md`). Use evocative, diegetic in-world card names and place modern clinical terminology in `notes:`.
2. **Never Use the Word "Damage" for Characters/Decks**: caRdPG uses explicit card-engine terminology: **`Expend X from the top of your deck`** or **`Expend X from hand`**. "Damaged" is reserved strictly for item and equipment states.
3. **All Cards Have All Colors**: Every card in the 24-card deck has printed {Red}, {Yellow}, and {Blue} values. Never write "a card with {Blue} stats". Qualify either by **Declared Action Color** (e.g., _"All {Blue} actions..."_) or by **Value Threshold** (e.g., _"Whenever you draw a card whose printed {Blue} value is 3 or greater..."_).
4. **Continual Passives, Not One-Shot Triggers**: Consequences represent persistent conditions on the table. Never write "The next attack..." or "The next round...". Write continual states that apply until the card is actively cleared or mitigated.
5. **No Redundant Turn Wording**: A character takes **1 action per round** in Crisis Time. Never write _"and take no other action this round"_. Declaring an `action:` is already their action for that round.
6. **No Instant Death (Actionable Crisis Clocks)**: Reaching maximum severity triggers an actionable dying or exit condition (`Mortal Bleedout`, `Unconscious`, `Pinned & Captured`) that acts as an urgent rescue clock or tactical objective for allies.
7. **Natural Table Verbs Over Invented Container Nouns**: Describe card drawing, presentation, and selection with everyday table verbs (_"draw cards"_, _"offer 2 cards"_) rather than inventing capitalized container jargon (_"Consequence Pool"_, _"Spread"_, _"Slate"_).

---

## 2. Qualitative Content Architecture

The four severity tiers serve distinct qualitative roles at the table:

[TODO] This is overly combat focused. Generalize.

| Tier  | Label                                         | Qualitative Role & Content Shape                                                                                                                                                                                                |
| :---: | :-------------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **1** | **Minor** _(Tactical Impairments & Setbacks)_ | Intentional dynamic range from **clearable friction** (`Poor Footing`, `Winded`, `Dust in Eyes`) to **sharp tactical locks** (`Off Balance`, `Afraid`, `Bleeding Cut`).                                                         |
| **2** | **Moderate** _(Operational Divergence)_       | Zero soft outs. Splits cleanly across **active-recovery Platform collapse** (`Knocked Prone`), **unfixable Biological drag** (`Cracked Ribs`, `Mild Concussion`, `Hamstrung`), and **Suppressive trauma** (`Deep Laceration`).  |
| **3** | **Severe** _(Orthogonal Pillar Collapse)_     | Zero soft options and zero in-combat removal. Each card cripples a distinct character pillar (`Broken Arm` for martial loadouts, `Severe Concussion` for hand/caster capacity, `Arterial Hemorrhage` for sustained deck bleed). |
| **4** | **Catestrophic** _(Climax & Defeat)_          | Actionable exit states and **ally-shared crisis clocks** (`Unconscious`, `Mortal Bleedout`, `Mind Void`).                                                                                                                       |

### Shared Crisis Exit Menu (Tier 4 Footprint)

Keeping Tiers 1–3 as domain- and damage-specific decks while consolidating Tier 4 (`Out`) into a compact **shared Crisis Exit menu or deck** avoids multiplying Tier 4 stacks across every damage type (~25% smaller deck footprint) for a terminal tier triggered at most once per combatant.

### Non-Combat Domain Consequence Seeds

Non-combat scenes draw from domain-appropriate decks rather than combat trauma decks:

- **Exploration & Environmental:** `Lost Gear`, `Exhaustion`, `Torn Boots`, `Dehydration`, `Hypothermia`.
- **Social & Intrigue:** `Suspicion`, `Slighted Honor`, `Rumor Spread`, `Exposed Lie`, `Blackmail Marker`.
- **Arcane & Crafting:** `Mana Burn`, `Ruined Tool`, `Crystalline Resonance`, `Volatile Residue`.

Non-combat traits and loadouts can also grant **scene-long condition suppression** rather than permanent removal (e.g., `Silver Tongue`: `action: Deflect Faux Pas (Spend {Yellow} X) -> Suppress an active social condition until the end of the scene`).

---

## 3. The `action:` vs. `task:` Removal Duality

Every consequence card must strictly separate **desperate in-combat mitigation** from **calm out-of-combat clinical recovery**:

```
+-----------------------------------------------------------------------------------------+
| IN-COMBAT ACTIONS (action:)                                                             |
| - High friction, card suppression/covering, card taxes, or severe tradeoffs.           |
| - Tier 1: Quick balance resets, eye rubs, or breath catches (spend or tuck cards).      |
| - Tier 2: Platform recovery (struggle to feet) or temporary suppression (compression).  |
| - Tier 3: NO in-combat removal actions. Only desperate temporary suppressions.          |
| - Tier 4: Third-party ally emergency interventions only (e.g. pausing bleedout clock).  |
+-----------------------------------------------------------------------------------------+
| OUT-OF-COMBAT TASKS (task:)                                                             |
| - Calm, methodical, and reliable medical/crafting care during Adventuring/Downtime.     |
| - Calibrated against the GM Guide General Action Difficulty Benchmarks.                 |
| - Represents the unassisted baseline; specialized healer cards/spells provide bonuses.  |
+-----------------------------------------------------------------------------------------+
```

### 3.1. In-Combat Actions (`action:`)

In combat, clearing a condition is hurried and dangerous. Design actions around these patterns based on tier:

- **Tier 1 (Tactical Resets & Desperate Trade-Offs)**:
  - _Card Spends_: e.g., `action: Push Through (Spend {Red} X) -> Remove this.`
  - _Desperate Trade-Off Clears_: Clearing a condition immediately under fire injects a status penalty rather than spending raw stats (e.g., `Dust in Eyes`: `action: Rub & Blink (Place a Pain status card on top of your deck) -> Remove this.`).
  - _Lingering Tradeoffs (`when removed:`)_: Clearing a condition quickly under fire often leaves lingering wear.
    - _Example_: `action: Force Through Spasm (Spend {Red} X) -> Remove this.`
    - `when removed (via Action): Place 1 Fatigue card on top of your deck.`
- **Tier 2 (Platform Recovery & Tactile Suppression)**:
  - _Multi-Turn Platform Leverage_:
    - _Example_: `action: Struggle to Feet (Place a card from your hand on top of this. When cards on top of this exceed your Burden, expend them and remove this).`
  - _Tactile Card Suppression ("Covering" the Card)_:
    The player physically places cards from hand on top of the consequence card to cover its passive text and suppress it.
    - _Example_: `action: Hold Direct Compression (Place 1 card from your hand on top of this to cover and suppress its passive. If you declare an Attack or Sprint, expend that card and resume the passive).`
  - _Explicit `setback:` Interruption Clause_: Multi-turn tucking and card-covering suppressions use a standardized `setback:` clause so jarring hits disrupt progress and expend committed cards:
    - _Example_: `setback: "If you suffer a positioning or physical consequence while cards are on top of this, jarring impact breaks your compress: expend those cards and resume the passive immediately."`
  - _Note on Biological Trauma_: Pure bodily trauma at Tier 2 (`Cracked Ribs`, `Mild Concussion`, `Hamstrung`) has **no in-combat removal action**. It must be endured until downtime.
- **Tier 3 (Zero In-Combat Removal Actions)**:
  - Severe structural trauma (`Broken Arm`, `Sundered Armor`, `Severe Concussion`) **cannot be removed or cured during combat**.
  - Only crisis-delay suppression exists for life-threatening conditions (e.g., `Hold Direct Pressure` on `Arterial Hemorrhage` requiring 2 cards held, paired with a `setback:` clause).
- **Tier 4 (Ally Emergency Intervention Only)**:
  - If a Tier 4 condition features an action (such as `Ally Emergency Hemostasis` on `Mortal Bleedout`), it can **only be performed by an adjacent ally**, not the incapacitated defender.

### 3.2. Out-of-Combat Tasks (`task:`)

Out of combat, treatment is performed with care. Difficulty must align with `design/rules/gamemaster-guide.md` (and canonical scaling once finalized in [consequence-scaling-and-recovery.md](consequence-scaling-and-recovery.md)):

- **Tier 1 (Default: Time & Resources, No Check Required)**:
  - Transient physical or postural friction (`Poor Footing`, `Winded`, `Dust in Eyes`) clears with undisturbed time (`Time 1 min`) or simple supplies (`Requires Clean Water`) without a check. Reserve checks for actual tissue care (`Bleeding Cut`, `Strained Offense`).
  - **The "Paced vs. Pushed" Dual-Task Pattern:** For conditions where a character can naturally recover with calm composure or push through under immediate pressure (especially fear, cognitive shock, or disorientation), print **two explicit `task:` lines** directly on the card:
    ```yaml
    - task: Center Yourself (Time 5 min) -> Remove this.
    - task: Shake Off Panic (Check {Blue} 15; Time 1 min) -> Remove this.
    ```
    Printing both choices directly on the card gives the table immediate operational decisions without needing a universal "rushing a task" rule in the core rulebook (10x Rule).
- **Tier 2 (Challenging to Difficult | Hours to Days)**: Rib wraps, dark room rest for mild concussions, tendon suturing.
- **Tier 3 (Very Difficult to Severe | Days to Weeks)**: Orthopedic bone setting, master forge reconstruction, deep arterial cavity packing.
- **Tier 4 (Legendary / Emergency Resuscitation | Weeks to Months)**: Acute trauma resuscitation, planar mind-mending.

### 3.3. Step-Down / Downgrade Recovery Pattern

For severe trauma and acute panic (Tiers 2–4), mundane field stabilization or emergency rallies **step the condition down to a lower-severity condition** rather than erasing it completely:

- `Terrified` (Tier 2) → in-combat `Desperate Rally` downgrades to `Afraid` (Tier 1).
- `Severe Concussion` (Tier 3) → clinical convalescence replaces with `Mild Concussion` (Tier 2).
- `Mortal Bleedout` (Tier 4) → emergency arterial clamp stabilizes and replaces with `Arterial Hemorrhage` (Tier 3).
- `Unconscious` (Tier 4) → intensive resuscitation awakens with `Severe Concussion` (Tier 3).

---

## 4. Harm Archetypes, Stackability & Tag Taxonomy

### 4.1. Four Harm Archetypes & Stackability (`unique` / `supersedes:`)

Consequence cards fall into four structural archetypes that govern whether duplicates stack in parallel or supersede weaker states on a binary track:

TODO: Revaluate. Some of this assumes specific "choosing a consequnce" which we may not adopt. There is still good content here, but give it a skeptical eye if things look unnecessary, confusing, or unbalanced.

1. **Discrete Anatomical & Structural Point-Failures** (`Cracked Ribs`, `Hamstrung`, `Broken Arm`, `Strained Offense`): Stack in parallel (e.g., separate limbs or multiple bruised ribs).
2. **Cumulative Hemodynamic Loss** (`Bleeding Cut`, `Deep Laceration`, `Arterial Hemorrhage`): Separate cuts coexist in parallel rather than morphing into one another.
3. **Platform & Posture States** (`Poor Footing` → `Off Balance` → `Knocked Prone`): Non-stackable binary track. Mark `unique: true` and list weaker states under `supersedes:` so a stricter posture automatically discards the weaker one.
4. **Progressive Neurotrauma & Acute Panic** (`Dazed` → `Mild Concussion` → `Severe Concussion`; `Rattled Nerves` → `Afraid` → `Terrified`): Non-stackable binary tracks using `unique: true` and `supersedes:`.

### 4.2. Canonical Domain Root vs. Leaf-Tag Split

Keep **domain root tags** distinct from **anatomical/functional leaf tags** so filtering, armor qualifiers, and healing interactions stay consistent across decks:

- **Domain Root Tags:** `physical`, `combat`, `injury`, `arcane`, `social`, `exploration`, `fire`, `fatal`.
- **Canonical Anatomical/Functional Leaf Tags:** `positioning`, `exertion`, `head`, `torso`, `limbs`, `bleeding`, `sensory`, `fear`, `mental`. _(Use canonical `limbs` rather than `arms`/`legs`, and `mental` rather than `cognitive`.)_

### 4.3. Card-Face Glanceability

Keep physical card faces focused on tactical fiction and active table state:

- Isolate any resolution-specific or attacker-facing triggers into a visually distinct bottom bar so defenders can scan passives and recovery actions at a glance.

---

## 5. Proper Use of `Requires:` vs. `Cost:`

Always maintain the semantic distinction between persistent equipment and consumed resources:

- **`Requires:`** — Used for durable tools, fixtures, kits, workshops, or environments that are _not_ consumed:
  - `Requires Clean Water`, `Requires Repair Tools`, `Requires Splint`, `Requires Surgical Kit`, `Requires Forge & Anvil`, `Requires Darkened Infirmary`.
- **`Cost:`** — Reserved strictly for consumable resources that are _expended/destroyed_ during the check:
  - `Cost Bandage`, `Cost Herbal Purge`, `Cost Burn Salve & Wraps`, `Cost Raw Steel & Rivets`, `Cost Airtight Chest Seal`.

---

## 6. Review Checklist for New Consequence Cards

Before committing any consequence card to `data/cards/consequences/` or an iteration proposal, verify:

- [ ] Is the severity accurately calibrated across the 4-tier qualitative architecture?
- [ ] Is the card name diegetic (modern clinical terms placed in `notes:`)?
- [ ] Are all passives written as continual states (no "the next...")?
- [ ] Is the word "damage" completely avoided for characters/decks? (Used "expend from deck/hand" instead?)
- [ ] Are color requirements qualified by declared action color or numerical threshold (`{Blue} >= 3`)?
- [ ] If Tier 2 or 3 bodily trauma, is an in-combat removal `action:` appropriately omitted (or limited strictly to temporary tactile suppression with a `setback:` clause)?
- [ ] If a binary posture/fear/concussion state, is `unique: true` set and are weaker states listed in `supersedes:`?
- [ ] Do `tags:` use canonical domain roots and anatomical/functional leaf tags (`limbs`, `mental`, etc.)?
- [ ] Does the out-of-combat `task:` specify realistic canonical time (`min`, `hours`, `days`), `Requires:` (tools/facilities), and `Cost:` (consumables)—or omit checks for trivial Tier 1 resets / use Paced vs. Pushed dual tasks where appropriate?
- [ ] For Tier 3–4 trauma, does mundane stabilization step down to a lower-tier condition rather than erasing it outright?
- [ ] Does the `notes:` field articulate the physiological/biomechanical basis?
