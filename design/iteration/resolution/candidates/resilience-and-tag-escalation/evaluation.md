# Resilience & Tag Escalation: Evaluation

This document tracks the advantages, disadvantages, tightly coupled trade-offs, and open design questions for the **Resilience & Tag Escalation** proposal suite.

---

# Disadvantages, Structural Tensions & Known Risks

## 1. Overloading `Resilience`: Inverted Defender Choice Width & High-Armor Saturation

Collapsing `Defense` and `Pool Size` into a single **Resilience** parameter means one number simultaneously governs three things: (a) the penetration threshold in Step 3 ($\text{Drawn Cards} \ge \text{Resilience}$), (b) per-severity draw capacity ($1 \dots \text{Resilience}$ cards per Severity), and (c) presentation width ($\text{Resilience}$ cards presented in Step 3, from which the defender chooses 1 in Step 4). While having the defender choose the lowest-severity presented card is **intentional**—allowing surplus draws and higher-severity cards to squeeze softer options out of the "bottleneck slot(s)" so extra Impact always matters—coupling presentation width directly to `Resilience` creates two real trade-offs:

- **Inverted Defender Choice Width ("Rolling with the Blow"):** Because presentation width equals Resilience, an agile unarmored combatant ($\text{Resilience} = 2$) only chooses between **2** presented consequences when hit, whereas a knight in Full Harness ($\text{Resilience} = 5$) chooses the least punishing option out of **5** presented consequences. Narratively and tactically, this gives heavy armor both the highest soak threshold _and_ the widest post-penetration choice flexibility, whereas an unencumbered skirmisher might be expected to have at least as much freedom to dictate how they roll with a blow. _(See [inverted-choice-width-seed.md](../inverted-choice-width-seed.md) for candidate explorations that flip or decouple presentation width from armor soak)._
- **High-Armor Vertical Saturation Threshold ($\text{Resilience} = 4\text{–}5$):** Heavy armor is intentionally very strong, and checking the `Resilience` threshold in Step 3 (after Step 2 `Vulnerable:` promotions) ensures that active vulnerabilities help sub-threshold attacks reach `Resilience` cards and crack the shell. However, once the shell is cracked, forcing a $\text{Resilience} = 4\text{–}5$ target to actually _suffer_ a Severity 2+ consequence requires filling **all 4 or 5 presented slots** with Severity $\ge 2$ cards. Because each active condition can be exploited at most once per presentation ($+1$ card at Severity $K+1$), an attack of base $I \le \text{Resilience}$ requires 4–5 simultaneous active conditions on the defender to saturate the presentation with Severity 2—a key tuning boundary to watch in playtesting so heavy armor does not become overly immune to vertical tag escalation without massive single-hit spikes.

## 2. Runtime Resolution Ceremony vs. Written Rulebook Brevity

Progressive disclosure in [core-rules-patch.md](core-rules-patch.md) compresses the written rule into 4 steps (`Determine Impact` $\to$ `Draw Consequences` $\to$ `Curate` $\to$ `Suffer`) by delegating `Vulnerable: [Tags]` to `Keywords and Timing` and multi-attacker coordination to an Appendix. However, the **runtime execution** of a penetrating exchange still traverses up to six sequential table operations:

1. Count flipped cards (`Impact`). _(If $I$ plus possible `Vulnerable:` bonus draws and combined attacks cannot reach `Resilience`, skip drawing)._
2. Draw $I$ cards across layered Severity sub-stacks (and distribute across weapon damage-type decks if using multi-tag weapons).
3. Scan the bottom bar of each start-of-round active condition on the defender (lowest severity first), physically place matching Severity $K \le S$ drawn cards onto them, and draw $+1$ card from Severity $K+1$ (chaining upward if applicable).
4. Check `redraw:` clauses on any duplicate non-stackable binary conditions.
5. Scoop placed cards back into the drawn hand; if total drawn cards reach `Resilience`, curate down to `Resilience` cards to present ("I Cut"), returning unchosen cards to their decks.
6. Defender reads the `Resilience` presented cards and selects 1 to suffer ("You Choose").

Having **two back-to-back reading and decision steps** per penetrating hit (attacker curation followed by defender evaluation) creates more pacing friction during Crisis Time than single-decision resolution loops.

## 3. Returned Duplicate Binary Conditions (`redraw:` vs. "Place to Draw, Return to Curate")

Unifying vulnerability exploitation into _"place matching Severity $K \le S$ card onto condition $\to$ draw $+1$ Severity $K+1$ card $\to$ return placed cards before curation"_ removes the old Escalate/Widen branch, but introduces a subtle interaction with non-stackable binary states:

- In the earlier replacement model, placing a duplicate binary condition (e.g., drawing `Poor Footing` when `Poor Footing` is already active) onto the active condition consumed the duplicate card.
- Because placed cards now **return to the drawn set before Step 3 curation**, that duplicate `Poor Footing` re-enters the attacker's curation hand after being used to draw a Severity 2 card—leaving ambiguity around whether `redraw:` triggers before placement, after return (yielding both a promotion _and_ a fresh Severity 1 redraw), or only when the card was not used for promotion.

## 4. Multi-Attacker Middle-Ground Edge Cases

The multi-attacker rules in `Appendix: Multiple Attackers` aim for a middle ground between two undesirable extremes: _"resolve only 1 consequence per round total"_ (which makes swarms non-threatening against unarmored targets) and _"every attack resolves completely independently"_ (which makes swarms bounce off `Resilience 4–5` forever). Threading that needle via **Present Separately or Combine** leaves several edge cases:

- **Per-Presentation Vulnerability Double-Dipping:** Because `Vulnerable:` exploitation is limited to _"at most 1 drawn card per active condition **per presentation**"_ (and placed cards are returned before curation), two attackers who each reach `Resilience` and **present separately** can _each_ exploit the exact same start-of-round active conditions on the defender in the same round—multiplying bonus higher-severity draws across presentations without competing for openings.
- **Mixed-Severity Combining & Post-Combine Promotions:** [core-rules-patch.md](core-rules-patch.md) states that attackers _"combine their drawn Severity 1 cards"_ and that _"combining drawn cards never increases the Severity of the cards drawn,"_ whereas [gamemaster-guide-patch.md](gamemaster-guide-patch.md) describes combining minion Severity 1 draws into a boss's higher-severity hand _and_ using combined draws to trigger `Vulnerable:` promotions on the defender's existing conditions (which draws higher-severity cards). While the core invariant is that _Impact integers are never summed across attacks prior to Step 2_, the exact rules boundary for combining mixed-severity hands and exploiting `Vulnerable:` tags on combined hands remains slightly fuzzy.

## 5. Heavy Card Draw Volume, 4-Severity Deck Footprint & Sub-Stack Cycling

- **4th Severity Level Across Multi-Deck Ecosystem:** Adding `Severity 4: Taken Out / Climax` means every active damage/domain deck (`Slashing`, `Crushing`, `Piercing`, `Burning`, `Positioning`, etc.) requires 4 severity sub-stacks on the table (or in the VTT).
- **High Severity 1 Churn & Order Memorization:** Because every penetrating attack draws its first `Resilience` cards from Severity 1 ($2\text{–}5$ Severity 1 cards pulled per hit), Severity 1 sub-stacks experience heavy churn. Returning unchosen cards to the bottom of a 12–16 card Severity 1 sub-stack without shuffling means attackers cycle through the entire sub-stack every 3–4 hits, making upcoming cards predictable unless decks are frequently reshuffled.

## 6. GM Cognitive Load & Minion Condition Tracking

- **GM Dual-Side Curation:** Even with printed `Priority (1–5)` numbers and the Default Curation Algorithm, the GM must manage tag-matching and card sorting when monsters attack PCs, and must read and choose among `Resilience` ($2\text{–}5$) presented cards whenever PCs hit an elite or boss antagonist.
- **Intermediate Hits on `Resilience 1` Minions:** Giving minions `Resilience: 1` cleanly eliminates Step 3 curation (1 card drawn per Severity, 1 card presented = auto-suffered) and scales one-shot thresholds naturally ($I = 3\text{–}4$ drops a minion immediately). However, glances of $I = 1\text{–}2$ against a minion without a _"Fragile: Drops at Severity 2"_ clause still place active Severity 1–2 condition cards onto individual minions on the table.

## 7. Scale-Invariant Resolution vs. Fixed Numbers on Consequence Cards

- While the core resolution procedure (`1 flipped card = 1 Impact` vs. `Resilience`) is strictly scale-invariant across progression tiers, the prototype cards in [consequences.yaml](consequences.yaml) mix scale-invariant card-count passives (`+1 Impact`, `expend 1 card from hand`, `place 2 cards on top of this`) with **fixed numerical attribute spends** for in-combat actions (`Spend {Red} 10`, `Spend {Yellow} 20`, `Spend {Red} 35`).
- For world-absolute biological trauma (`Cracked Ribs`, `Bleeding Cut`), fixed difficulty benchmarks reward progression and medical gear; for peer-relative tactical states (`Off Balance`, `Afraid`), fixed action spends risk being too expensive for starter decks (`1–3` stats) and trivial for veteran or macro-scale decks.

---

# Advantages

## 1. `1 Impact = 1 Card` as a Multi-Duty Analog State Computer

The core primitive (`1 Impact = 1 card drawn`, filling each Severity up to `Resilience`) solves five traditionally conflicting resolution problems with a single mechanism and zero division math:

1. **Clean Soak Threshold with Vulnerability Assist:** Attacks that fail to reach `Resilience` drawn cards by Step 3 (even after `Vulnerable:` bonus draws) bounce off without subtraction or remainder bookkeeping, while compromised targets with active `Vulnerable:` tags allow sub-Resilience hits ($I < \text{Resilience}$) to draw bonus cards and crack the shell.
2. **Multiplicative Top-End Scaling (The 2 / 8 / 12 Curve):** Severity thresholds scale proportionally ($\text{Resilience}, 2\times\text{Resilience}, 3\times\text{Resilience}, 4\times\text{Resilience}$). An `Impact 8` strike cleanly incapacitates an unarmored target ($\text{Resilience} = 2$, reaching two Severity 4 cards) or minion ($\text{Resilience} = 1$), while a fresh knight in Full Plate ($\text{Resilience} = 5$) survives `Impact 12` (reaching only Severity 2–3).
3. **Continuous Intra-Severity Leverage ("Squeezing the Bottleneck"):** Even though the defender naturally chooses the lowest-severity card presented, every single additional card drawn (from extra Impact or `Vulnerable:` promotions) lets the attacker replace soft, clearable Severity 1 outs (`Poor Footing`, `Winded`) in the bottleneck slot with punishing tactical locks (`Off Balance`, `Afraid`, `Rattled Guard`) or specific tag setups.
4. **Safe Multi-Attacker Combining:** Multiple weak attackers can combine their drawn Severity 1 cards to reach a heavy target's `Resilience` threshold and force 1 Severity 1 consequence without their combined hits summing into an instant Severity 4 execution.
5. **Bidirectional Variance Dampening:** Defender selection ("You Choose" 1 of `Resilience`) buffers early RNG spikes from the consequence deck, while attacker curation ("I Cut" down to `Resilience`) prevents late-combat tag starvation.

## 2. Solves Unified Doom & Preserves Bounded Asymmetric Bleed

- Decouples consequence progression from an abstract global wound row or shared HP track.
- Non-lethal consequences (social embarrassment, minor exhaustion, or fleeting footing slips) never pre-fill a global death track or make a character fewer sword-blows away from dying, while still allowing honest asymmetric bleed through shared deck stamina and domain-specific passive penalties.

## 3. High Tactical Agency on Both Sides of Every Exchange

- **Attacker Agency ("I Cut"):** Attackers make meaningful tactical choices when curating cards—deciding whether to target an opponent's action economy, strip their hand defense (`Off Balance`, `Dust in Eyes`), attack their archetype pillar (`Broken Arm` vs. `Severe Concussion`), or plant specific `Vulnerable:` tags (`torso`, `limbs`, `positioning`) to set up allies.
- **Defender Agency ("You Choose"):** Defenders retain active agency on every penetrating blow even when caught with an empty hand or no reactive `Defend` cards, weighing immediate tactical lockouts against long-term biological attrition.

## 4. Streamlined Vocabulary & Stat Consolidation

- Collapses `Defense` and `Resilience` into a single intuitive stat (**Resilience**) and eliminates invented container jargon (`Consequence Pool`, `Candidate Pool`, `Spread`, `Tier`) in favor of natural table verbs (_"draw cards"_, _"choose cards equal to the defender's Resilience to present"_).
- Localizing `Vulnerable: [Tags]` and `redraw:` into Step 2 (`Draw Consequences`) and a visually distinct bottom bar on condition cards keeps the core rulebook footprint compact while leaving open design runway for future card-level draw modifiers.

## 5. Emergent Swarm vs. Heavy Armor Dynamics

- Attackers naturally adapt to the defender's armor profile without special swarm subsystems: against unarmored targets ($\text{Resilience} = 2$), multiple attackers present separately to pile on multiple simultaneous Severity 1 conditions; against heavy plate ($\text{Resilience} = 5$), attackers combine their drawn Severity 1 cards to crack the shell and land an initial opening.

---

# Stays About the Same

## 1. Pre-Impact Action & Defense Loop

- Action generation (`Action Stack` Color sum + modifier = `Strength`), reactive `Defend` cards from hand, Vigilance commitment on General Actions, and flipping cards into a **flipped stack** (`1 flipped card = 1 Impact`) remain completely unchanged.

## 2. Initial "Cracking the Shell" Benchmarks

- The Impact required to land an initial consequence against a fresh unarmored or armored target remains closely aligned with canon `Defense` thresholds (e.g., Unarmored `Resilience 2`, Light Armor `Resilience 3`, War Armor `Resilience 4`, Full Harness `Resilience 5`), while shifting subsequent escalation from a flat geometric grid onto contextual `Vulnerable:` tags.
