# Gamemaster's Guide Patch: Running the Consequence Engine

Patch and companion guide for `design/rules/gamemaster-guide.md`, integrating the **Resilience & Tag Escalation Engine**.

---

## 1. The Gamemaster's Role in Consequence Drafting

Under the consequence engine, the GM exercises narrative direction and tactical adjudication through the tactile mechanics of card drafting:

1. **Curating for Antagonists ("I Cut")**: When monsters and NPCs attack player characters, the GM spends each attacker's generated Impact, builds a drawn hand of cards, exploits active vulnerabilities, and curates **2 cards** (unless modified by a card rule) to offer to the player.
2. **Suffering for Bosses ("You Choose")**: When players strike an elite antagonist or boss, the GM evaluates the players' **2 offered cards** and chooses the consequence that makes the most narrative and tactical sense for the creature.
3. **Adjudicating General Actions**: In exploration and downtime challenges, the GM spends the player's flipped cards (Impact) to curate 2 cards representing the collateral costs of success.

---

## 2. Antagonist Tactical Profiles: How Monsters "Cut"

Under Layered Draws (`Resilience` per Severity) and a universal **2-card offer**, monster types naturally produce different threat profiles without requiring GM math or multi-attacker combining rules:

### The Brute / Heavy Hitter (e.g., Ogre, Troll, Giant)

- **High Impact**: A single heavy blow generates 3–5 Impact.
- **Natural Penetration**: Against unarmored targets ($\text{Resilience} = 2$), 4 Impact fills Severity 1 (2 cards) and draws 2 Severity 2 cards—allowing the GM to offer `[Sev 2, Sev 2]` and force guaranteed platform breaks (`Knocked Prone`) or trauma (`Cracked Ribs`). Against heavy armor ($\text{Resilience} \ge 4$), a 4-Impact strike stays within Severity 1 (drawing 4 Severity 1 cards), letting the GM curate the 2 sharpest tactical locks (`Rattled Guard`, `Off Balance`) to soften the knight up.

### The Swarm / Pack (e.g., Goblins, Dire Wolves, Giant Rats)

- **Low Impact, High Multiplicity**: Swarms generate 1–2 Impact across multiple simultaneous strikes. Because each individual minion generates $I \le \text{Resilience}$, each minion natively draws **Severity 1** cards during Step 2.
- **Independent Resolution (Zero Combining Overhead)**:
  - **1-Flip Glances ($I = 1$) vs. Solid Hits ($I \ge 2$):** An unboosted 1-Impact glance against a fresh character draws only 1 card ($< 2$ needed to offer) and bounces off. Any minion generating `Impact 2+` draws 2 Severity 1 cards and offers them immediately—and once a defender has an active condition on the table, even an `Impact 1` poke that matches a `Vulnerable:` tag draws a bonus card to reach 2 cards (`[Sev 1, Sev 2]`) and forces the defender to take the Severity 1 card!
  - **Simultaneous End-of-Round Entry:** Because all consequences suffered during the round enter play simultaneously at the end of the round, multiple minion hits in Round 1 do not chain-promote each other on the turn they land, giving the defender a window to react before Round 2.
- **Deck Drain**: Beyond consequences, defending against multiple attacks forces continuous card flips, rapidly exhausting the defender's draw deck toward Fatigue Cycles.

### The Combined Assault (Boss + Minions)

When a boss and minions attack the same character in a round:

- Each attacker resolves their own attack normally. Minions landing `Impact 2` strikes inflict Severity 1 friction (`Poor Footing`, `Off Balance`, `Dust in Eyes`) that enters play at the end of the round, setting up `Vulnerable` tags for the boss's heavy blows on the following round (while both the boss and minions can independently exploit any active conditions that were already on the defender at the start of the round).

---

## 3. Tabletop Ergonomics: Priority Numbers & Fast Adjudication

To keep multi-attacker combat and antagonist turns moving fast, use the printed Priority ratings to automate curation:

### Priority Numbers & Default Curation (VTT and Zero-Friction Play)

Every consequence card features a printed **`Priority` rating (1 to 5)** representing its aggregate tactical threat within its severity level.

When a GM is running combat without a strong tactical opinion, wants to keep the pace blistering, or is automating enemy turns via **Virtual Tabletop (VTT)** software, use the **Default Curation Algorithm**:

1. **Vulnerability Exploitation First ("Place to Draw")**: Check drawn cards against the defender's start-of-round active conditions (lowest severity first, so newly drawn higher-severity cards can chain into higher-severity conditions). For each active Severity $S$ condition, if an unplaced drawn card of Severity $K \le S$ matches one of its `Vulnerable` tags, place that card on the active condition and **draw +1 additional card from the Severity $K+1$ deck**.
2. **Return Placed Cards & Sort by Severity and Priority**: Return all placed cards to the drawn set, sort all drawn cards by **Severity descending**, then **Priority descending**, and select the top **2 cards** to offer (unless modified by a card rule).
3. **Drop the Rest**: Return unselected cards to their respective decks.

#### Example at the Table:

A GM draws three Severity 1 candidate cards for a wolf attacking a fighter:

- `Slightly Battered` (Priority 1)
- `Winded` (Priority 2)
- `Off Balance` (Priority 4)

The GM doesn't need to read the full text of all three cards. In two seconds, the GM checks for active tags (none match), offers the 2 highest-priority cards (`Off Balance` [4] and `Winded` [2]), and tosses `Slightly Battered` [1] back into the deck.

---

### Symmetrical Minion Defenses ($\text{Resilience} = 1$, Offer = 1)

Remember that minions have **Resilience: 1** and a **1-card offer** printed on their Nature card:

- With $\text{Resilience} = 1$, each severity has capacity 1: 1 Impact draws Severity 1; 2 Impact reaches Severity 2; 3 Impact reaches Severity 3; 4 Impact draws from the Severity 4 deck.
- Because only **1 card is offered** to a minion, there is **no defender choice** and no second slot. The minion suffers the top-severity card directly.
- If the card defeats the minion (or if the minion has a trait like _Fragile: Drops at Severity 2_), the minion is removed from play immediately. This keeps minion-cleaving fast, visceral, and satisfying.

---

## 4. General Actions: Adjudicating Non-Combat Consequences

Outside of Crisis Time, General Actions use the exact same consequence engine:

```mermaid
flowchart LR
    A["Player Declares Task"] --> B["GM Sets Color & Strength"]
    B --> C["Player Flips to Meet Strength -> Tallies Impact"]
    C --> D["GM Draws Cards via Layered Fill (Resilience per Severity)"]
    D --> E["If >= 2 Cards Drawn, GM Curates 2 Cards to Offer"]
    E --> F["Player Selects 1 Consequence from the 2 Offered"]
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

When an uncompromised character meets a challenge's Strength with a **single card flip**, it produces **1 Impact**:

1. Because only 1 card is drawn ($< 2$ needed to offer in Step 3), the challenge fails to reach the consequence threshold.
2. **The complication glances off.** The player succeeds cleanly with zero complications beyond the single card expended from their deck.

#### GM Adjudication Heuristic: When to Check vs. When to Say "Yes"

- **Single Flips Mean Clean Success:** Resolving a task with a single flip ($\text{Impact} = 1$) without active vulnerabilities never inflicts a consequence and succeeds cleanly.
- **Reserve Checks for Meaningful Friction:** Only call for General Action flips when the task carries real opposition, environmental friction, or genuine stakes where multiple flips ($\text{Impact} \ge 2$) threaten to reach the 2-card offer threshold and draw complications. If an action is simple enough to pass on a single card, consider saying "yes" without calling for a flip.
