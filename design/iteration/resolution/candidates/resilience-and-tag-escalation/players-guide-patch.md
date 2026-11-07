# Player's Guide Patch: The Strategy of Consequences

Patch and companion guide for `design/rules/players-guide.md`, integrating the **Resilience & Tag Escalation Engine**.

---

## 1. The Dynamic of "I Cut, You Choose"

The consequence system transforms action resolution from passive damage calculation into an active psychological duel between attacker and defender. In every combat exchange, players experience both sides of this dynamic:

- **As the Attacker ("I Cut")**: You spend the Impact your attack generated to draw candidate consequence cards, exploit active vulnerabilities on the target, and curate cards equal to the defender's Resilience tailored to punish your opponent.
- **As the Defender ("You Choose")**: You assess the presented cards equal to your Resilience and decide which cost to absorb, weighing immediate tactical survival against long-term attrition and deadly condition cascades.

---

## 2. Attacker Strategy: Curating Consequences ("I Cut")

### Step 2: Consequence Draws & Active Condition Rules ("Place to Draw")

Each card flipped by the defender gives the attacking side **1 Impact = 1 candidate card drawn**. Drawn cards fill each severity up to the defender's [[Resilience]] (baseline 2, modified by armor or traits) from Severity 1 upward:

- The first cards up to Resilience draw from Severity 1.
- An attack only reaches higher severities natively if that _individual attack's Impact_ exceeds Resilience: once Severity 1 has cards equal to Resilience, the next cards up to Resilience draw from Severity 2.
- Once Severity 2 is full, the next cards up to Resilience draw from Severity 3.
- Once Severity 3 is full, each additional point of Impact draws 1 card from the Severity 4 deck.
- _Severity is determined strictly per attack, never by combining Impact across attacks._

While drawing cards, attackers check active conditions on the defender for rules that modify consequence draws (such as `[[Vulnerable]]: [Tags]` or `redraw:`). Stacking [[Vulnerable]] conditions on a target gives you the option to draw additional higher-severity consequences—which both escalates severity and adds to your total drawn cards to help crack heavy armor. _(Table shortcut: If your attack's Impact plus the maximum possible bonus draws from active conditions and combined attacks is still less than the defender's Resilience, you can skip drawing cards since the blow will glance off in Step 3)._

### Step 3: Curating Presented Cards ("I Cut")

Once consequence draws and active condition rules are resolved, if total drawn cards are fewer than the defender's Resilience, the blow glances off armor or guard with no effect. Otherwise, curate cards equal to the defender's Resilience from the drawn cards to present to the defender (returning any unchosen cards to their decks):

1. **The Higher-Severity Foundation:** Include your highest-severity cards (native and bonus draws) to occupy slots and force severe platform or structural trauma once cards equal to Resilience are saturated.
2. **Curating the Bottleneck Slot:** If higher severities do not yet fill all slots presented, the remaining slot(s) must be filled from lower severities. Because the defender will naturally pick the lowest-severity option to survive, **use your surplus lower-severity draws to present the sharpest tactical lock or a key `Vulnerable`-enabler into that bottleneck slot**.

_(When multiple allies attack the same target, you may coordinate to present separately or combine drawn cards before curating; see [Coordinated Party Assaults](#coordinated-party-assaults) below)._

### Intra-Severity Curation: The Tapering Funnel

The way you curate drawn cards changes dramatically across severities:

#### Severity 1: Filtering Out the Easy Outs

Within **Severity 1 (Tactical Impairments & Setbacks)**, cards feature an intentional **dynamic range**:

- **Softer / Clearable Band (Priority 1–3)**:
  - `Poor Footing`: Increases defensive Impact by +1; clearable mid-combat by tucking 2 cards from hand.
  - `Dust in Eyes`: Disables hand defense; clearable immediately via _Rub & Blink_ (costs 1 Pain card).
  - `Winded`: Attack declarations cost 1 Fatigue; clearable by spending Red 10.
  - `Rattled Nerves`: Start of round discards 1 card; clearable by spending Blue 15.
- **Sharp / Punishing Band (Priority 4–5)**:
  - `Off Balance`: Cannot Move or play Defend from hand; defenses suffer +1 Impact.
  - `Afraid`: Must expend 1 card from hand to attack or move closer.
  - `Rattled Guard`: Strips your armor's first Pierce threshold.
  - `Strained Offense`: Must expend 1 card from hand to declare an Attack Action.
  - `Bleeding Cut`: Heavy defenses expend extra cards from the draw deck.

When total drawn cards exceed Resilience (either from native higher-severity draws, combined drawn cards, or bonus cards drawn via vulnerability exploitation), lower-severity draws exceed the remaining open slots to present.

> **The Power of the Cut:** Having surplus lower-severity draws allows the attacking team to **curate away softer, clearable options** (like `Poor Footing` or `Winded`) and fill remaining bottleneck slots with the most punishing tactical locks (`Off Balance`, `Afraid`, `Rattled Guard`).

#### Severity 2: Platform Takedown vs. Biological Attrition

At Severity 2, there are no "soft outs." Your choice is operational:

- Do you offer **`Knocked Prone`** (doubling incoming Pierce and exposing broad vulnerabilities to set up an ally's killing strike)?
- Or do you offer **`Cracked Ribs`** or **`Mild Concussion`** (persistent stamina/hand taxes that weaken them for the rest of the fight)?

#### Severity 3: Orthogonal Pillar Collapse

At Severity 3, curate drawn cards specifically to dismantle the opponent's core archetype:

- Against heavy frontliners $\to$ force **`Broken Arm`** (cannot wield two-handed weapons) or **`Sundered Armor`** (strips Resilience).
- Against spellcasters or commanders $\to$ force **`Severe Concussion`** (caps hand size at 3).
- Against defensive tanks $\to$ force **`Arterial Hemorrhage`** (acute bleedout clock).

#### Severity 4: Terminal Climax & Rescue Clocks

At Severity 4, the character faces defeat or fatal trauma. However, choices still matter: curating between immediate coma (safe, stable incapacitation like `Unconscious [Traumatic Coma]`) and acute hemorrhagic shock (`Mortal Bleedout`, which starts a 3-round emergency clock allowing allies to intervene with in-combat hemostasis) presents the defender with an agonizing trade-off between immediate loss of agency and high-stakes survival.

#### Defensive Hand Strategy: Severity Suppression & Curation Denial

Playing **Defend** cards from hand is valuable even when an attack cannot be fully soaked:

- **Scenario**: You wear Padded Gambeson ($\text{Resilience} = 3$). An incoming strike threatens to generate **5 Impact**.
- **If you hoard your cards**: At 5 Impact, the attack fills Severity 1 (3 cards) and draws 2 cards from Severity 2. The attacker presents two Severity 2 traumas and one curated Severity 1 lock (e.g., `[Knocked Prone, Cracked Ribs, Off Balance]`).
- **If you play a Defend card**: Your hand defense reduces the attack from 5 Impact to **3 Impact**. The attack is contained entirely within Severity 1 (drawing 3 Severity 1 cards, e.g., `[Poor Footing, Winded, Off Balance]`). You completely prevent Severity 2 trauma from entering the presented cards and can select a clearable setback like `Poor Footing`.
- **The Takeaway:** Hand defense suppresses incoming severity levels and preserves accessible recovery options.

#### Using Printed Priority Numbers

Every consequence card features a printed **`Priority` rating (1 to 5)** representing its baseline disruption within that severity. If you are not sure, picking the higher (attacker) or lower (defender) priority is a decent default.

- **Context Trumps Generic Priority:** While printed Priority numbers provide a quick baseline threat ranking, situational context matters more. A card penalizing movement may be trivial against a stationary archer but devastating to an agile skirmisher. Target your opponent's specific posture and tactical role.

### Hunting Tag Synergies: Building the Consequence Pyramid

Against heavily armored foes ($\text{Resilience}=4$ or $\text{Resilience}=5$), you don't need to generate 12–15 Impact in a single blow. Instead, you can dismantle them by combining `Pierce` weapons/maneuvers with a **Consequence Pyramid**:

1. **Establish the Base (Severity 1 Vulnerabilities):** Early hits land Severity 1 conditions (`Poor Footing`, `Winded`, `Dust in Eyes`, `Rattled Guard`), each exposing 2–4 `Vulnerable` tags (`positioning`, `limbs`, `torso`, `head`, `armor`).
2. **Exploit Vulnerabilities to Squeeze the Presented Cards:** On subsequent hits, whenever you draw a Severity 1 card matching an active Severity 1 condition's `Vulnerable` tags, place it on that condition to draw **+1 Severity 2 card** (returning all placed cards before curation). That bonus card squeezes out soft Severity 1 options and builds toward saturating all presented slots with Severity 2 trauma.
3. **Climb to Severity 3 & Finish:** Once a Severity 2 condition (like `Knocked Prone` or `Cracked Ribs`) is in play, matching Severity 2 draws can be placed on it to draw **Severity 3 structural trauma** (`Sundered Armor`, `Broken Arm`, `Severe Concussion`), and from an active Severity 3 condition into the **Severity 4 Climax Deck** (inflicting fatal trauma, emergency bleedout clocks, or incapacitation).

### Coordinated Party Assaults

When multiple attackers strike the same target in the same round during Crisis Time, each attack is faced individually, but attackers may coordinate how their drawn cards are presented:

1. **Draw Per Attack:** Each attacker determines [[Impact]] and draws cards strictly based on their individual attack's Impact against the target's [[Resilience]]. [[Severity]] is determined per attack, never by combining Impact: an individual attack must fill Severity 1 on its own to draw higher-severity cards.
2. **Present Separately or Combine:** Attackers targeting the same defender choose whether to present their cards separately or combine their drawn cards:
   - **Present Separately (Piling On Conditions):** Each attack with drawn cards equal to or exceeding the defender's Resilience may present its own set of cards equal to Resilience, forcing the defender to choose and suffer 1 consequence from each presentation. Furthermore, because vulnerability exploitation is limited to **at most once per condition per presentation** (with placed cards returned before curation), each separate presentation can independently exploit the target's start-of-round active conditions without competing over them.
   - **Combine Drawn Cards (Cracking Heavy Armor):** Against high-Resilience targets ($\text{Resilience}=4\text{–}5$), probing hits from skirmishers ($I < \text{Resilience}$) cannot penetrate armor on their own. However, multiple attackers may combine their drawn Severity 1 cards into a single shared set before curating down to the defender's Resilience. This allows multiple sub-threshold attacks to draw and combine Severity 1 cards to reach Resilience, or combines surplus cards for sharper curation. Crucially, **combining drawn cards never increases the Severity of the cards drawn**. Two Severity 1 attacks combined provide surplus Severity 1 cards to curate the sharpest locks—they never generate a Severity 2 card. Only a single attack whose individual Impact exceeds Resilience draws from higher severity decks natively.
3. **Curate and Suffer:** For each presentation, the attacking side curates cards equal to the defender's Resilience, and the defender chooses and suffers 1 consequence. All suffered consequences enter play simultaneously at the end of the round.

---

## 3. Quick-Reference: The Decision Checklist

```mermaid
flowchart TD
    subgraph Attacker Decision ["Attacker ('I Cut')"]
        A1["1. Attack Resolves -> Count Impact (I)"] --> A2["2. Draw Cards (1 Impact = 1 Card) & Check Active Conditions (Place Matching Severity K <= S Card -> Draw +1 Severity K+1 Card)"]
        A2 --> A3["3. Return Placed Cards & Curate Resilience Cards (Glances Off if < Resilience): Include Highest Severities, Squeeze Bottlenecks"]
    end

    subgraph Defender Decision ["Defender ('You Choose')"]
        D1["Inspect Presented Cards (Count = Resilience)"] --> D2["Weigh Immediate Passives, Vulnerable Tags Exposed, and Recovery Options"]
        D2 --> D3["Select 1 Consequence (Enters Play at Round End)"]
    end
```

_(When multiple attackers target the same defender, see [Coordinated Party Assaults](#coordinated-party-assaults) for rules on presenting separately or combining drawn cards)._
