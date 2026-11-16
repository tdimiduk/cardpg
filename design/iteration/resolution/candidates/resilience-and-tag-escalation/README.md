# Resilience & Tag Escalation Resolution Engine

## Executive Summary & Design Overview

This directory contains the settled design proposal, play traces, equipment architecture, prototype consequence database, and authoring guidelines for replacing the legacy `Defense` and `Resilience` resolution mechanics with the **Resilience & Tag Escalation Engine**.

In this engine, resolution is reframed as an **"I Cut, You Choose" consequence drafting market**:

1. **Layered Draws (`Resilience` Governs Severity Escalation)**: $1\text{ Impact} = 1\text{ Card Drawn}$. Cards fill each severity up to the defender's [[Resilience]] from Severity 1 upward, procedurally building the drawn cards without integer partition math.
2. **Universal 2-Card Offer ("I Cut, You Choose")**: Decouples defender choice width from armor soak, matching the empirical 2-to-3 option human decision-bandwidth invariant ([option-generation-and-bailout-bandwidth.md](../../../research/synthesis/option-generation-and-bailout-bandwidth.md)). In Step 3 (Curate), if an attack has fewer than **2 drawn cards**, it glances off with no effect. Otherwise, the attacker chooses **2 cards** from the drawn cards to offer to the defender, who chooses and suffers **1 consequence**. _(Card rules can modify the offer count outside the core rules: e.g., **Minions** are offered **1 card**, while elite evasive traits can require **3 cards**)._
3. **Active Condition Rules (`Vulnerable:` and `Redraw:`)**: Escalation hooks are consolidated into Step 2 (Draw Consequences). The prototypical hook is an evergreen **`Vulnerable: [Tags]`** rule (`positioning`, `limbs`, `torso`, `head`, `armor`, `exertion`, `fear`). Matching an unplaced drawn card (Severity $K \le S$) to an active condition (Severity $S$) lets the attacker place that card onto the condition to **draw +1 additional card from Severity $K+1$**, then return all placed cards before Step 3 curation—building an escalating **Consequence Pyramid**.

---

## 1. Directory Manifest & Key Documents

| File                                                                     | Purpose & Contents                                                                                                                                                                          |
| :----------------------------------------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **[core-rules-patch.md](core-rules-patch.md)**                           | **The Core Rules Patch**: The normative replacement text for `design/rules/core-rules.md` (`## 2. Facing a Challenge`, `### Defend Actions`, and `### General Actions`).                    |
| **[keyword-glossary-patch.md](keyword-glossary-patch.md)**               | **Keyword Glossary Patch**: Updates `design/rules/keyword-glossary.md` with Resilience terminology and the evergreen `Vulnerable` keyword.                                                  |
| **[players-guide-patch.md](players-guide-patch.md)**                     | **Player's Guide Patch**: Tactical strategy for consequence curation ("I Cut") and intra-severity evaluation.                                                                               |
| **[gamemaster-guide-patch.md](gamemaster-guide-patch.md)**               | **Gamemaster's Guide Patch**: Antagonist curation tactics (brutes, swarms, combined assaults), minion handling, and General Actions calibration.                                            |
| **[guide-to-writing-consequences.md](guide-to-writing-consequences.md)** | **Authoring & Style Guide**: Standards for writing consequence cards (Continual Passives, Action vs. Task Duality, `Requires:` vs. `Cost:`, color qualifiers, ban on "damage" terminology). |
| **[consequences.yaml](consequences.yaml)**                               | **Prototype Card Database**: Prototype cards with in-combat actions, downtime tasks, tag vulnerabilities, and clinical/biomechanical notes.                                                 |
| **[equipment.yaml](equipment.yaml)**                                     | **Item & Armor Baseline**: Demonstrates how protective gear and domain traits establish Resilience and modular escalation protection.                                                       |

---

## 2. Core Resolution Loop Overview

> [!IMPORTANT]
> **Normative Rules Specification:** Read **[core-rules-patch.md](core-rules-patch.md)** for the exact rules text to be promoted into `design/rules/core-rules.md`. The sections below provide the visual summary, mathematical rationale, and design discussion for evaluating the proposal.

```mermaid
flowchart TD
    A["1. Determine Impact: Defender meets Strength; cards flipped = Impact (I)"] --> B["2. Draw Consequences: 1 Impact = 1 card filling each Severity up to Resilience; check active conditions (Vulnerable:)"]
    B --> C["3. Curate: If drawn cards < 2, blow glances off; otherwise attacker chooses 2 cards to offer ('I Cut')"]
    C --> D["4. Suffer Consequence: Defender selects 1 consequence from the 2 offered ('You Choose')"]
```

### Active Condition Rules (`Vulnerable:` and `Redraw:`) & Table Glanceability

Rather than embedding escalation logic into a separate procedural phase of the core rules, caRdPG localizes all resolution modifiers into **Step 2 (Draw Consequences)**.

#### 1. Glanceability on the Tableau

During Crisis Time, condition cards contain dense text describing in-combat actions, downtime clinical tasks, and continual passive penalties affecting the defender's turn.

Attacker-facing resolution rules (`Vulnerable: [Tags]` and `Redraw:`) sit in a **visually distinct bottom bar** on physical condition cards for table glanceability during Step 2, while maintaining flat top-level YAML keys (`vulnerable:`, `redraw:`):

- **Attacker focus:** When drawing cards in Step 2, the attacker scans _only_ the bottom bar on active table cards. If no active conditions list relevant tags or redraw rules, they skip it entirely.
- **Defender focus:** `passive:` defense modifiers (e.g., _Defenses suffer +1 Impact_) affect defense resolution and impact determination in Step 1.

#### 2. Open Design Runway (Beyond Tags)

While `Vulnerable: [Tags]` is the universal baseline used by physical injuries, keeping flat attacker-facing rules in Step 2 cleanly hosts future mechanics without altering the core rules.

---

## 3. Character Archetypes & Resilience Architecture

An entity's **Resilience** ($R$) defines the per-severity escalation capacity ($R$ cards per Severity in Step 2), while the **Offer Size** defaults to **2 cards** in Step 3 across all standard characters:

- **Armor defines Resilience against Physical Harm:** Physical armor (gambeson, maille, full plate) increases Resilience specifically against physical trauma and melee/ranged strikes, requiring higher Impact before attacks spill into Severity 2–4 structural trauma (and can carry modular rules that dampen tag escalation).
- **Domain Cards & Relevant Standing:** Table cards and traits define Resilience for non-physical spheres (e.g., a `Silver Tongue` card gives Resilience 3 for social debate and composure defense).
- **Universal Baseline Fallback ($\text{Resilience} = 2$):** For any challenge or situation where an entity does not have a specific armor, skill, or table card in play, their Resilience defaults to **2**.
- **Card-Level Offer Modifiers (`1` or `3`):** While the core rules always offer **2 cards**, **Minions** have a card rule setting their Resilience to **1** and their offer size to **1 card**, while experienced/elusive traits can increase the offer size to **3 cards**.

| Archetype / Armor                           | Resilience ($R$) | Offer Size | Native Impact for Sev 1 / 2 / 3 / 4 ($R \times (S-1) + \text{Offer}$) | Tactical Profile                                                                                                       |
| :------------------------------------------ | :--------------: | :--------: | :-------------------------------------------------------------------: | :--------------------------------------------------------------------------------------------------------------------- |
| **Minions / Mooks**                         |      **1**       |   **1**    |                           **1 / 2 / 3 / 4**                           | Zero drafting overhead; 1 slot means every point of Impact buys higher severity directly.                              |
| **Universal Baseline / Unarmored**          |      **2**       |   **2**    |                           **2 / 4 / 6 / 8**                           | Base heroic drafting choice (1 of 2); requires active hand defense against heavy blows.                                |
| **Light Armor (Gambeson / Boiled Leather)** |   **3 (Phys)**   |   **2**    |                          **2 / 5 / 8 / 11**                           | Reliable frontline baseline; absorbs extra Impact inside Severity 1 before spilling into Severity 2+.                  |
| **War Armor (Maille Hauberk / Brigandine)** |   **4 (Phys)**   |   **2**    |                          **2 / 6 / 10 / 14**                          | Heavy battlefield protection; contains moderate strikes (`Impact 2–4`) inside Severity 1; modular tag protection.      |
| **Full Plate Harness / Giant Monsters**     |   **5 (Phys)**   |   **2**    |                          **2 / 7 / 12 / 17**                          | Walking fortress; survives `Impact 12` from fresh (Sev 3); can carry armor rules that dampen `Vulnerable:` escalation. |

### Symmetrical Minion Design

Minions have `Resilience: 1` and a `1-card offer` printed on their Nature card. When PCs attack a minion and generate 2 Impact, the attacker simply draws 1 Severity 1 card and 1 Severity 2 card, and offers the 1 Severity 2 card directly. There is no second slot. Because minions have Resilience 1 and a 1-card offer, even moderate attacks inflict immediate, unavoidable consequences, and terminal hits drop them cleanly without GM drafting overhead.

---

## 4. The Severity Scale & Downward Spiral Mathematics

| Severity | Category                               | Description & Gameplay Effect                                                                                                                                                                    | Examples / Manifestation                                                                        |
| :------: | :------------------------------------- | :----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :---------------------------------------------------------------------------------------------- |
|  **1**   | **Tactical Impairments & Setbacks**    | Sparring band: clearable friction (Priority 1–3) to stiff action/movement locks (Priority 4–5). Real table presence; kindling for tag escalation.                                                | `Poor Footing`, `Dust in Eyes`, `Winded`, `Off Balance`, `Afraid`, `Bleeding Cut`               |
|  **2**   | **Moderate Trauma & Posture Collapse** | Major tactical disruption, stance loss, concussive fog, cracked ribs, or deep lacerations. Operational divergence (Platform vs Biological vs Suppressive).                                       | `Knocked Prone`, `Mild Concussion`, `Cracked Ribs`, `Deep Laceration`, `Terrified`, `Hamstrung` |
|  **3**   | **Severe Structural Trauma**           | Structural failure of bodily integrity, bone fractures, arterial bleeding, chest trauma, severe concussion. Orthogonal pillar collapse; zero soft options.                                       | `Broken Arm`, `Severe Concussion`, `Sucking Chest Wound`, `Arterial Hemorrhage`                 |
|  **4**   | **Taken Out / Incapacitated**          | Incapacitated, unconscious, dying, or completely removed from the conflict. Resolved as **actionable crisis clock / incapacitation** (never instant death; physical cards evaluated separately). | Narrative / Clock: `Unconscious`, `Pinned & Captured`, or `3-Round Mortal Bleedout Clock`       |

### Anti-Alpha Strike & Downward Spiral Mathematics

Because the defender chooses the lower-severity card when offered a mixed pair (`[Sev S, Sev S-1]`), forcing a fresh target to suffer Severity $S$ from raw Impact alone requires filling $S-1$ severities of width $R$ plus **2 cards** in Severity $S$ ($\text{Impact} = R \times (S - 1) + 2$):

- **To One-Shot an Unarmored Hero ($\text{Resilience}=2$, Severity 4)**: Attackers need $2 \times 3 + 2 = \mathbf{8\text{ Impact}}$. Fresh PCs with defensive cards in hand easily absorb or parry incoming Strength, preventing opening-turn defeats unless caught completely unprepared and undefended.
- **To One-Shot a Combatant in Light Armor ($\text{Resilience}=3$, Severity 4)**: Attackers need $3 \times 3 + 2 = \mathbf{11\text{ Impact}}$.
- **To One-Shot a Warrior in War Armor ($\text{Resilience}=4$, Severity 4)**: Attackers need $4 \times 3 + 2 = \mathbf{14\text{ Impact}}$.
- **To One-Shot a Knight in Full Plate ($\text{Resilience}=5$, Severity 4)**: Attackers need $5 \times 3 + 2 = \mathbf{17\text{ Impact}}$ (surviving `Impact 12` at Severity 3 from fresh).

Combatants rarely reach Severity 4 via a single massive direct blow. Instead, combat follows an accelerating, non-linear downward spiral driven by the **Consequence Pyramid** and **Tag Vulnerability Exploitation**:

- **Initial Foothold (Opening Exchanges)**: Any solid hit generating $I \ge 2$ offers 2 Severity 1 cards (`Poor Footing`, `Winded`, `Dust in Eyes`, `Off Balance`). Even against heavy armor, solid blows disrupt footing or stamina without immediately penetrating plate for structural injury.
- **Armor Absorption & Curation Width**: Against heavily armored combatants ($\text{Resilience}=4\text{–}5$), moderate-to-heavy strikes ($I = 3\text{–}5$) remain contained within Severity 1 natively (giving the attacker sharper Severity 1 curation down to 2 cards rather than spilling into Severity 2 trauma), whereas those same strikes against an unarmored target ($\text{Resilience}=2$) immediately overflow into Severity 2–3.
- **Building the Consequence Pyramid (Vertical Escalation)**: Each bonus Severity $K+1$ card drawn from exploiting an active `Vulnerable:` condition allows the attacker to fill the 2 offered slots with **Severity 2 platform/biological trauma** (`Knocked Prone`, `Cracked Ribs`, `Mild Concussion`) once openings are established—while heavy armor cards can carry modular rules to dampen cheap tag escalation on light hits.
- **Defensive Breakdown & Structural Trauma**: Once Severity 2 conditions are active on the table (often carrying broad `Vulnerable` lists like `Knocked Prone` compromising `positioning, limbs, torso, head`), matching Severity 2 draws are promoted directly into **Severity 3 structural trauma** (`Broken Arm`, `Sucking Chest Wound`, `Severe Concussion`).
- **Terminal Resolution**: Matching a Severity 3 draw against an active Severity 3 condition's `Vulnerable` tags draws a **Severity 4 (Taken Out)** candidate.

### The Tapering Funnel & Meaningful Escalation

Dynamic range within consequence decks does not repeat uniformly across severities; it **progressively narrows** as severity ascends:

1. **Severity 1 (The Sparring Band - Wide Dynamic Range):**
   - _Dynamic Range:_ Spans from clearable friction (Priority 1–3, e.g. `Poor Footing`, `Winded`) to stiff tactical locks (Priority 4–5, e.g. `Off Balance`, `Afraid`, `Strained Offense`).
   - _Opening Maneuvers:_ Severity 1 models early tactical sparring where combatants can react, steady themselves, or clear footing before severe structural harm occurs.
2. **Severity 2 (Operational Divergence - Platform vs. Biological):**
   - _Operational Divergence:_ Cards split between **Platform conditions** (`Knocked Prone`, severe immediate tactical vulnerability with in-combat recovery actions), **Biological trauma** (`Cracked Ribs`, `Mild Concussion`, persistent ongoing taxes that cannot be cured mid-combat), and **Suppressive trauma** (`Deep Laceration`, requiring direct card commitment). There are zero "soft outs."
3. **Severity 3 (Orthogonal Pillar Collapse - Zero Soft Options):**
   - Every Severity 3 card is an existential collapse of one foundational capability:
     - **Offense:** `Broken Arm` (drops weapons, blocks 2-handed weapons/shields, $+2$ Fatigue on Red).
     - **Respiration & Stamina:** `Sucking Chest Wound` (severe thoracic trauma, collapses tidal volume and caps hand size).
     - **Planning & Hand:** `Severe Concussion` (hand size hard-capped at 3, blocks Blue actions).
     - **Life Clock:** `Arterial Hemorrhage` (life-threatening vascular trauma and acute bleedout clock).
   - Drafting is a tragic triage: _"Which pillar of my character can I afford to lose to survive this round?"_
4. **Meaningful Escalation:** Every consequence tangibly alters the tactical situation, restricts options, or ratchets immediate danger rather than absorbing hits as passive padding.

---

## 5. General Actions Adaptation (Non-Crisis Resolution)

General Actions resolve using the exact same core engine and Vigilance mechanics from [core-rules.md](../../rules/core-rules.md):

1. The GM declares the challenge's **Color** and **Strength** (e.g. Blue 10 to pick a complex lock; Yellow 25 to leap a chasm).
2. **Commit Vigilance (Optional):** Per [core-rules.md](../../rules/core-rules.md), the player may resolve the task using deck flips alone, or pick up their **[[Vigilance]]** pool to either play an applicable reactive/mitigation Action Stack (e.g., a skill or tool modifier) or substitute high-value cards from hand directly into the flipped stack (counting as flips toward Impact, then flushing remaining hand cards afterward).
3. **Meet Strength & Count Impact:** The player flips cards (and/or inserts committed Vigilance cards) into their **flipped stack** to meet the Strength. The number of cards in the flipped stack equals the **Impact**.
4. The GM draws cards based on the player's domain Resilience (fallback 2, or modified by relevant skills/tools).
5. If at least **2 cards** are drawn, the GM offers 2 cards, and the player chooses and suffers 1 consequence.

### Sub-Threshold Flips and Clean Success ("Saying Yes")

When a player without active vulnerabilities meets the required Strength with a single card flip ($\text{Impact} = 1$), only 1 card is drawn ($< 2$ needed to offer):

- **The complication glances off.** The player succeeds cleanly with zero complications beyond the single card expended from their deck.
- Complications emerge when tasks demand genuine strain ($\text{Impact} \ge 2$) or when the character pushes forward while already compromised by active `Vulnerable:` conditions.

---

## 6. Multi-Attacker Combat & Simultaneous Resolution

Because Step 3 only requires **2 drawn cards** to offer consequences (rather than requiring $R = 4\text{–}5$ cards to penetrate heavy armor), multi-attacker combat resolves with **zero special card-combining rules**:

1. **Standard Per-Attack Resolution**:
   - The defender meets each incoming attack's `Strength` individually; the cards flipped for an attack equal that attack's **Impact ($I$)**.
   - Each attack independently converts its Impact into drawn cards (filling each Severity up to the defender's Resilience) and offers **2 cards** if at least 2 cards were drawn.
   - Any attack generating $I \ge 2$ (or $I = 1$ when exploiting an active `Vulnerable:` condition) reaches the 2-card offer threshold on its own, while an unboosted $I = 1$ glance bounces off.
2. **Simultaneous End-of-Round Entry ("Place to Draw, Return to Curate")**:
   - Each attack may exploit active conditions that were on the defender **at the start of the round** via printed `vulnerable:` tags in Step 2 (at most 1 placed card per active condition per attack) to draw $+1$ card from Severity $K+1$.
   - Because placed cards return to the drawn set before Step 3 curation, multiple attacks resolving in the same round never collide physically on the defender's tableau.
   - All consequences suffered during the round enter play simultaneously at the end of the round, preventing same-round chain-promotion kills while keeping resolution completely order-independent.
3. **Deck Attrition as Mob Danger**: Beyond condition drafting, defending against a swarm forces multiple flips in rapid succession, draining the defender's 24-card deck and accelerating Fatigue Cycles toward Defensive Collapse.

---

## 7. Evaluation Against Design Precepts

| Design Precept                   | Alignment in Proposed System                                                                                                                                                                         |
| :------------------------------- | :--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Default to Success at a Cost** | **Perfect alignment**. Tasks and attacks land; resolution determines the exact tactical cost chosen by the defender.                                                                                 |
| **Mechanical Elegance**          | **High**. Removes two abstract character sheet stats (`Defense` and `Resilience`). Uses `Resilience` solely for Severity capacity and a universal **2-card offer** for curation.                     |
| **Ludonarrative Harmony**        | **Contextual & Thematic**. Wounds compound contextually via tags rather than through an arbitrary global counter. Armored fighters absorb high-Impact blows; targeted tags cause realistic collapse. |
| **Player Agency**                | **Very High**. Both attacker (curating down to 2 cards and hunting tag synergies) and defender (choosing 1 of 2 manageable penalties) make crisp, high-stakes decisions every turn.                  |

### Architectural Strengths & Known Friction Points

#### Why `1 Impact = 1 Card` + `Offer 2 Cards` Pulls Multi-Duty Weight

Drawing 1 candidate card per point of Impact (filling each Severity up to `Resilience`) and offering **2 cards** functions as a **physical analog state computer**:

1. **Clean Glance Threshold:** Unboosted 1-flip glances ($I = 1$ with no exploited vulnerabilities) fail to reach 2 cards and bounce off without subtraction math.
2. **Proportional Top-End Scaling:** Native Severity thresholds scale with `Resilience` ($R \times (S-1) + 2$), allowing `Impact 8` to drop an unarmored target ($\text{Resilience}=2$) while a knight in plate ($\text{Resilience}=5$) survives `Impact 12` from fresh.
3. **Continuous Intra-Severity Leverage:** Surplus Impact ($I = 3 \dots R$) is never wasted remainder; every extra card gives the attacker sharper curation (`"I Cut"` down to 2 cards) and more opportunities to match active vulnerability tags.
4. **Zero Multi-Attacker Exception Rules:** Because any $I \ge 2$ attack offers 2 cards on its own, multi-attacker exchanges need no special card-combining appendix.
5. **Cognitively Grounded Choice Width:** Offering 2 cards matches human decision-bandwidth research ([option-generation-and-bailout-bandwidth.md](../../../research/synthesis/option-generation-and-bailout-bandwidth.md)), avoiding the 5-card reading wall on heavy armor while leaving `1` (Minions) and `3` (veteran traits) as clean card-level hooks.

#### Known Friction Points & Open Design Space

1. **Tuning Heavy-Armor Escalation Protection on Cards:** Because `Vulnerable:` promotions jump directly from Severity $K$ to Severity $K+1$ and only 2 promoted cards are needed to fill a 2-card offer, heavy armor cards (`Maille Hauberk`, `Full Harness`) provide a key design space for modular rules that dampen cheap tag escalation on light hits (e.g., shielding anatomical `Vulnerable` tags like `torso` and `limbs` or ignoring the first promotion per attack) without complicating the core rules.
2. **Resolution Ceremony & Step Count:** The core procedure in `core-rules.md` is 4 steps with two player decision points (`I Cut`, `You Choose`), though capping the offer at 2 cards keeps defender evaluation fast.
3. **High-Impact Card Draw Volume:** Heavy hits ($I=6\text{–}10$) require drawing, inspecting, curating down to 2, and returning several physical cards across severity decks.

---

## 8. Suggested Next Steps for Promotion

1. **Core Rules Integration**:
   - Promote [core-rules-patch.md](core-rules-patch.md) into `design/rules/core-rules.md` (updating `## 2. Facing a Challenge`, `### Defend Actions`, and `### General Actions`).
   - Apply [players-guide-patch.md](players-guide-patch.md) and [gamemaster-guide-patch.md](gamemaster-guide-patch.md) to `design/rules/players-guide.md` and `design/rules/gamemaster-guide.md`.
2. **Consequence & Equipment YAML Schema Upgrade**:
   - Update [consequences.yaml](consequences.yaml) and `data/cards/consequences/*.yaml` to use flat `vulnerable: [Tags]` and `priority:` ratings per [guide-to-writing-consequences.md](guide-to-writing-consequences.md).
   - Audit [equipment.yaml](equipment.yaml), `data/cards/pc/*.yaml`, and `data/cards/monsters/*.yaml` to align armor Resilience values with the new engine.
3. **Expanding Domain Consequence Decks**:
   - Author specialized domain consequence decks for _Exploration & Environmental Trauma_, _Social & Relational Fallout_, and _Arcane & Alchemical Backdrafts_.
