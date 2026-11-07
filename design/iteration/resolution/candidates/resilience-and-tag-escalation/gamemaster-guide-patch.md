# Gamemaster's Guide Patch: Running the Consequence Engine

Patch and companion guide for `design/rules/gamemaster-guide.md`, integrating the **Resilience & Tag Escalation Engine**.

---

## 1. The Gamemaster's Role in Consequence Drafting

Under the consequence engine, the GM exercises narrative direction and tactical adjudication through the tactile mechanics of card drafting:

1. **Curating for Antagonists ("I Cut")**: When monsters and NPCs attack player characters, the GM spends each attacker's generated Impact, builds a drawn hand of cards, exploits active vulnerabilities, and curates cards equal to the defender's [[Resilience]] to present to the player.
2. **Suffering for Bosses ("You Choose")**: When players strike an elite antagonist or boss, the GM evaluates the players' presented cards and chooses the consequence that makes the most narrative and tactical sense for the creature.
3. **Adjudicating General Actions**: In exploration and downtime challenges, the GM spends the player's flipped cards (Impact) to curate the collateral costs of success.

---

## 2. Antagonist Tactical Profiles: How Monsters "Cut"

Under Layered Draws, monster types naturally produce different threat profiles without requiring GM math:

### The Brute / Heavy Hitter (e.g., Ogre, Troll, Giant)

- **High Impact**: A single heavy blow generates 3–5 Impact.
- **Natural Penetration**: Against unarmored targets ($\text{Resilience} \le 2$), 4 Impact fills Severity 1 and Severity 2 completely, forcing guaranteed platform breaks (`Knocked Prone`) or trauma (`Cracked Ribs`). Against heavy armor ($\text{Resilience} \ge 4$), a single 4-Impact strike saturates Severity 1, penetrating the armor threshold and landing punishing tactical locks (`Rattled Guard`, `Off Balance`) to soften the knight up.

### The Swarm / Pack (e.g., Goblins, Dire Wolves, Giant Rats)

- **Low Impact, High Multiplicity**: Swarms generate 1–2 Impact across multiple simultaneous strikes. Because each individual minion generates $I \le \text{Resilience}$, each minion natively draws **Severity 1** cards during Step 2.
- **Present Separately vs. Combine Drawn Cards**:
  - **Against Lightly Armored / Unarmored Targets ($\text{Resilience} = 2\text{–}3$):** When multiple minions generate enough Severity 1 cards to present separately (e.g., four goblins each generating 2 Impact against an unarmored $\text{Resilience}=2$ skirmisher), the GM can present each attack separately to inflict **multiple Severity 1 consequences simultaneously** in a single round. Because all presentations resolve simultaneously at the end of the round, these newly inflicted conditions do not promote each other on the round they land, but they bury the hero in tactical friction and expose `Vulnerable` tags for lethal Round 2 escalations.
  - **Against Heavy Armor ($\text{Resilience} = 4\text{–}5$):** When individual goblin hits ($I = 1\text{–}2$) fail to meet the threshold ($I < \text{Resilience}$) on their own, the GM draws candidate cards from Severity 1 for each hit and **combines their drawn cards into a single shared set** (e.g., three goblins generating `1, 2, 2` Impact each draw Severity 1 cards, combining into 5 drawn Severity 1 cards). Because the combined cards reach $\text{Resilience}=5$, the GM curates 5 cards from those Severity 1 candidates to present and force 1 Severity 1 consequence—without escalating to Severity 2.
- **Deck Drain**: Beyond consequences, defending against multiple attacks forces continuous card flips, rapidly exhausting the defender's draw deck toward Fatigue Cycles.

### The Combined Assault (Boss + Minions)

When a boss and minions attack the same character in a round:

- The boss resolves their own draws (often reaching Severity 2 or Severity 3 natively on a heavy blow), while minions draw Severity 1 candidates from their probing strikes.
- The GM can **combine the minions' drawn cards into the boss's drawn cards** to add surplus Severity 1 candidates, trigger `Vulnerable` promotions on the defender's existing conditions, and curate the sharpest tactical locks into the bottleneck slots alongside the boss's heavy trauma—or keep cards equal to Resilience from the minions separate to force the player to suffer two consequences at once. Crucially, **combining drawn cards never escalates card severity**: the minions provide additional Severity 1 cards and curation leverage, but cannot push the boss's attack into higher severity decks (only an attack's own individual Impact can natively draw higher-severity cards).

---

## 3. Tabletop Ergonomics: Priority Numbers & Fast Adjudication

To keep multi-attacker combat and antagonist turns moving fast, use the printed Priority ratings to automate curation:

### Priority Numbers & Default Curation (VTT and Zero-Friction Play)

Every consequence card features a printed **`Priority` rating (1 to 5)** representing its aggregate tactical threat within its severity level.

When a GM is running combat without a strong tactical opinion, wants to keep the pace blistering, or is automating enemy turns via **Virtual Tabletop (VTT)** software, use the **Default Curation Algorithm**:

1. **Vulnerability Exploitation First ("Place to Draw")**: Check drawn cards against the defender's start-of-round active conditions (lowest severity first, so newly drawn higher-severity cards can chain into higher-severity conditions). For each active Severity $S$ condition, if an unplaced drawn card of Severity $K \le S$ matches one of its `Vulnerable` tags, place that card on the active condition and **draw +1 additional card from the Severity $K+1$ deck**.
2. **Return Placed Cards & Sort by Severity and Priority**: Return all placed cards to the drawn set, sort all drawn cards by **Severity descending**, then **Priority descending**, and select cards equal to the defender's Resilience. Surplus cards return to their respective decks.
3. **Drop the Lowest**: Return unselected cards to their respective decks.

#### Example at the Table:

A GM draws three Severity 1 candidate cards for a pack of wolves attacking a fighter:

- `Slightly Battered` (Priority 1)
- `Winded` (Priority 2)
- `Off Balance` (Priority 4)

If the fighter has $\text{Resilience} = 2$, the GM doesn't need to read the full text of all three cards. In two seconds, the GM checks for active tags (none match), keeps the highest priority cards (`Off Balance` [4] and `Winded` [2]), and tosses `Slightly Battered` [1] back into the deck.

---

### Symmetrical Minion Defenses ($\text{Resilience} = 1$)

Remember that minions have **Resilience: 1** printed on their Nature card:

- With $\text{Resilience} = 1$, each severity has capacity 1: 1 Impact draws Severity 1; 2 Impact reaches Severity 2; 3 Impact reaches Severity 3; 4 Impact draws from the Severity 4 deck.
- There is **no curation step** and no second slot. The minion takes the top-severity card drawn directly.
- If the card defeats the minion (or if the minion has a trait like _Fragile: Drops at Severity 2_), the minion is removed from play immediately. This keeps minion-cleaving fast, visceral, and satisfying.

---

## 4. General Actions: Adjudicating Non-Combat Consequences

Outside of Crisis Time, General Actions use the exact same consequence engine:

```mermaid
flowchart LR
    A["Player Declares Task"] --> B["GM Sets Color & Strength"]
    B --> C["Player Flips to Meet Strength -> Tallies Impact"]
    C --> D["GM Draws Cards via Layered Fill (1 Impact = 1 Card)"]
    D --> E["GM Curates Cards Equal to Resilience (Domain Resilience, Fallback 2)"]
    E --> F["Player Selects 1 Consequence from Presented Cards"]
```

### Domain Resilience & The Universal Fallback

- **Armor Does Not Protect Outside Its Domain:** Equipped physical armor (Full Harness, Gambeson) defines Resilience _strictly for physical trauma and physical attacks_. It does not expand Resilience when negotiating with a merchant, climbing a slippery cliff, or deciphering an ancient rune.
- **Domain Cards & Relevant Skills:** Table cards and traits define Resilience for their specific spheres (e.g., `Silver Tongue` or `Noble Bearing` grants Resilience 3 for social friction and composure defense).
- **The Universal Fallback ($\text{Resilience} = 2$):** For any task, domain, or hazard where a character does not have a more specific skill, tool, armor, or table card in play, their Resilience defaults to **2**.

### Thematic Consequence Decks for General Actions

In non-combat scenes, draw from domain-appropriate consequence decks rather than the combat trauma deck:

- **Exploration & Environmental**: `Lost Gear`, `Exhaustion`, `Torn Boots`, `Dehydration`, `Hypothermia`.
- **Social & Intrigue**: `Suspicion`, `Slighted Honor`, `Rumor Spread`, `Exposed Lie`, `Blackmail Marker`.
- **Arcane & Crafting**: `Mana Burn`, `Ruined Tool`, `Crystalline Resonance`, `Volatile Residue`.

### Sub-Threshold Flips, Clean Success, and Saying "Yes"

Under a baseline Resilience of 2, meeting a challenge's Strength with a **single card flip** produces **1 Impact**:

1. Because Impact is less than Resilience ($I = 1 < \text{Resilience} = 2$), the challenge fails to reach the consequence threshold.
2. **Zero cards are drawn.** The player succeeds cleanly with zero complications beyond the single card expended from their deck.

#### GM Adjudication Heuristic: When to Check vs. When to Say "Yes"

- **Single Flips Mean Clean Success:** Resolving a task with a single flip ($\text{Impact} = 1$) never draws consequence cards and succeeds cleanly.
- **Reserve Checks for Meaningful Friction:** Only call for General Action flips when the task carries real opposition, environmental friction, or genuine stakes where multiple flips ($\text{Impact} \ge 2$) threaten to reach the threshold and draw complications. If an action is simple enough to pass on a single card, consider saying "yes" without calling for a flip.
