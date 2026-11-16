# Resilience & Tag Escalation: Evaluation

This document tracks the advantages, disadvantages, tightly coupled trade-offs, and open design questions for the **Resilience & Tag Escalation** proposal suite.

---

# Disadvantages, Structural Tensions & Known Risks

## 1. Tuning Heavy-Armor Escalation Protection on Cards (`Resilience` vs. `Vulnerable:` Promotions)

Decoupling the **2-card offer size** in Step 3 from **Resilience** ($R$, per-severity draw capacity in Step 2) resolves both Inverted Defender Choice Width (aligning with the 2–3 option human cognitive bandwidth in [option-generation-and-bailout-bandwidth.md](../../../research/synthesis/option-generation-and-bailout-bandwidth.md)) and the 1v1 "hard shell" stall against heavy armor (since an `Impact 2+` strike now offers 2 Severity 1 posture/stamina setbacks against plate without needing `Impact 5` just to interact).

However, because **`Vulnerable:` promotions jump directly from Severity $K$ to Severity $K+1$** without filling the remaining $R$ slots of Severity $K$, and an attacker only needs **2 cards of Severity $K+1$** to fill a 2-card offer (`[Sev 2, Sev 2]`):

- **The Unmitigated Tag-Escalation Shortcut:** Against a fresh target (0 active conditions), `Resilience 5` strongly protects against single-hit spikes (requiring `Impact 7` to force Severity 2 and `Impact 12` to force Severity 3, vs. `Impact 4` and `Impact 6` against Unarmored `Resilience 2`). Yet once a defender has **2 active Severity 1 conditions**, an unmitigated `Impact 2` poke draws 2 Severity 1 cards, promotes both via `Vulnerable:` into 2 Severity 2 cards, and offers `[Sev 2, Sev 2]`. Without card-level rules on heavy armor, a chain of `Impact 2` pokes would escalate `Resilience 5` plate from Severity 1 to Severity 4 in the exact same number of hits as an unarmored target, and swarms of `Impact 2` attackers could land multiple Severity 1 conditions per round.
- **The Design Space on Armor Cards:** Rather than adding exception math to the core rules, heavy armor cards (`Maille Hauberk`, `Full Harness`) can carry concise passive protections—such as ignoring `Vulnerable: [torso, limbs]` on active conditions (unless the attack has `Pierce` or compromises `armor`), ignoring the first `Vulnerable:` promotion per attack, or gating Severity 2+ offers on light hits. Exploring the cleanest, least wordy phrasing for this armor-card protection is an active design task.

## 2. Runtime Resolution Ceremony vs. Written Rulebook Brevity

Progressive disclosure in [core-rules-patch.md](core-rules-patch.md) compresses the written rule into 4 steps (`Determine Impact` $\to$ `Draw Consequences` $\to$ `Curate` $\to$ `Suffer`) by delegating `Vulnerable: [Tags]` to `Keywords and Timing` and dropping multi-attacker combining rules. However, the **runtime execution** of a penetrating exchange still traverses up to six sequential table operations:

1. Count flipped cards (`Impact`). _(If $I = 1$ and no active `Vulnerable:` condition can be exploited to reach 2 cards, skip drawing)._
2. Draw $I$ cards across layered Severity sub-stacks (and distribute across weapon damage-type decks if using multi-tag weapons).
3. Scan the bottom bar of each start-of-round active condition on the defender (lowest severity first), physically place matching Severity $K \le S$ drawn cards onto them, and draw $+1$ card from Severity $K+1$ (chaining upward if applicable).
4. Check `redraw:` clauses on any duplicate non-stackable binary conditions.
5. Scoop placed cards back into the drawn hand; if total drawn cards are at least 2, curate down to **2 cards** to offer ("I Cut"), returning unchosen cards to their decks.
6. Defender reads the **2 offered cards** and selects 1 to suffer ("You Choose").

While capping the offer at **2 cards** (1 for Minions, 3 for specialized traits) eliminates the 5-card reading wall in Step 4, having **two back-to-back decision steps** per penetrating hit (attacker curation followed by defender evaluation) still creates more pacing friction during Crisis Time than single-decision resolution loops.

## 3. Returned Duplicate Binary Conditions (`redraw:` vs. "Place to Draw, Return to Curate")

Unifying vulnerability exploitation into _"place matching Severity $K \le S$ card onto condition $\to$ draw $+1$ Severity $K+1$ card $\to$ return placed cards before curation"_ removes the old Escalate/Widen branch, but introduces a subtle interaction with non-stackable binary states:

- In the earlier replacement model, placing a duplicate binary condition (e.g., drawing `Poor Footing` when `Poor Footing` is already active) onto the active condition consumed the duplicate card.
- Because placed cards now **return to the drawn set before Step 3 curation**, that duplicate `Poor Footing` re-enters the attacker's curation hand after being used to draw a Severity 2 card—leaving ambiguity around whether `redraw:` triggers before placement, after return (yielding both a promotion _and_ a fresh Severity 1 redraw), or only when the card was not used for promotion.

## 4. Per-Attack Vulnerability Exploitation Under Multiple Attackers

Because each attack resolves independently and `Vulnerable:` exploitation is limited to _"at most 1 drawn card per active condition per attack"_ (with placed cards returned before curation), two attackers who strike the same compromised defender in the same round can _each_ exploit the exact same start-of-round active conditions—multiplying bonus higher-severity draws across attacks without competing for openings.

## 5. Heavy Card Draw Volume, 4-Severity Deck Footprint & Sub-Stack Cycling

- **4th Severity Level Across Multi-Deck Ecosystem:** Adding `Severity 4: Taken Out / Climax` means every active damage/domain deck (`Slashing`, `Crushing`, `Piercing`, `Burning`, `Positioning`, etc.) requires 4 severity sub-stacks on the table (or in the VTT).
- **High Severity 1 Churn & Order Memorization:** Because every penetrating attack draws its first `Resilience` cards from Severity 1 ($2\text{–}5$ Severity 1 cards pulled per hit), Severity 1 sub-stacks experience heavy churn. Returning unchosen cards to the bottom of a 12–16 card Severity 1 sub-stack without shuffling means attackers cycle through the entire sub-stack every 3–4 hits, making upcoming cards predictable unless decks are frequently reshuffled.

## 6. GM Cognitive Load & Minion Condition Tracking

- **GM Dual-Side Curation:** Even with printed `Priority (1–5)` numbers, the Default Curation Algorithm, and the universal 2-card offer cap, the GM must manage tag-matching and card sorting when monsters attack PCs, and must read and choose between 2 offered cards whenever PCs hit an elite or boss antagonist.
- **Intermediate Hits on `Resilience 1` Minions:** Giving minions `Resilience: 1` and a `1-card offer` cleanly eliminates Step 3 curation (1 card drawn per Severity, 1 card offered = auto-suffered) and scales one-shot thresholds naturally ($I = 3\text{–}4$ drops a minion immediately). However, glances of $I = 1\text{–}2$ against a minion without a _"Fragile: Drops at Severity 2"_ clause still place active Severity 1–2 condition cards onto individual minions on the table.

## 7. Scale-Invariant Resolution vs. Fixed Numbers on Consequence Cards

- While the core resolution procedure (`1 flipped card = 1 Impact` vs. `Resilience`) is strictly scale-invariant across progression tiers, the prototype cards in [consequences.yaml](consequences.yaml) mix scale-invariant card-count passives (`+1 Impact`, `expend 1 card from hand`, `place 2 cards on top of this`) with **fixed numerical attribute spends** for in-combat actions (`Spend {Red} 10`, `Spend {Yellow} 20`, `Spend {Red} 35`).
- For world-absolute biological trauma (`Cracked Ribs`, `Bleeding Cut`), fixed difficulty benchmarks reward progression and medical gear; for peer-relative tactical states (`Off Balance`, `Afraid`), fixed action spends risk being too expensive for starter decks (`1–3` stats) and trivial for veteran or macro-scale decks.

---

# Advantages

## 1. `1 Impact = 1 Card` + `Offer 2 Cards` as a Multi-Duty Analog State Computer

The core primitive (`1 Impact = 1 card drawn` filling each Severity up to `Resilience`, then offering **2 cards** to the defender) solves five traditionally conflicting resolution problems with zero division math:

1. **Clean Glance Threshold with Vulnerability Assist:** Unboosted 1-flip glances ($I = 1$) fail to reach 2 drawn cards and bounce off without subtraction or remainder bookkeeping, while compromised targets with an active `Vulnerable:` tag allow even an $I = 1$ poke to draw a bonus card, reach 2 cards (`[Sev 1, Sev 2]`), and force the Severity 1 consequence.
2. **Proportional Top-End Scaling ($R \times (S-1) + 2$):** Native Severity thresholds scale with `Resilience`. An `Impact 8` strike cleanly incapacitates an unarmored target ($\text{Resilience} = 2$, reaching two Severity 4 cards), while a fresh knight in Full Plate ($\text{Resilience} = 5$) survives `Impact 12` (reaching two Severity 3 cards, needing `Impact 17` for a native Severity 4 one-shot).
3. **Continuous Intra-Severity Leverage ("Squeezing the 2-Card Offer"):** Even though the defender naturally chooses the lower-severity card offered, every single additional card drawn (from extra Impact up to $R$ or `Vulnerable:` promotions) lets the attacker replace soft, clearable Severity 1 outs (`Poor Footing`, `Winded`) in the 2-card offer with punishing tactical locks (`Off Balance`, `Afraid`, `Rattled Guard`) or specific tag setups.
4. **Zero Multi-Attacker Combining Rules Needed:** Because any attack generating $I \ge 2$ reaches the 2-card offer threshold on its own (even against `Resilience 4–5` armor, where it inflicts Severity 1 posture/stamina friction without penetrating for Severity 2 trauma), the core rules no longer need an `Appendix: Multiple Attackers` or card-pooling subsystem.
5. **Cognitively Grounded Choice Width:** Grounded in empirical decision-making research ([option-generation-and-bailout-bandwidth.md](../../../research/synthesis/option-generation-and-bailout-bandwidth.md)), a universal **2-card offer** eliminates the 5-card reading wall on heavy armor, gives unarmored and armored combatants consistent baseline bailout bandwidth (1 of 2), and leaves `1` (Minions) and `3` (veteran/elusive traits) as clean card-level hooks.

## 2. Solves Unified Doom & Preserves Bounded Asymmetric Bleed

- Decouples consequence progression from an abstract global wound row or shared HP track.
- Non-lethal consequences (social embarrassment, minor exhaustion, or fleeting footing slips) never pre-fill a global death track or make a character fewer sword-blows away from dying, while still allowing honest asymmetric bleed through shared deck stamina and domain-specific passive penalties.

## 3. High Tactical Agency on Both Sides of Every Exchange

- **Attacker Agency ("I Cut"):** Attackers make meaningful tactical choices when curating down to 2 cards—deciding whether to target an opponent's action economy, strip their hand defense (`Off Balance`, `Dust in Eyes`), attack their archetype pillar (`Broken Arm` vs. `Severe Concussion`), or plant specific `Vulnerable:` tags (`torso`, `limbs`, `positioning`) to set up allies.
- **Defender Agency ("You Choose"):** Defenders retain fast, active agency (choosing 1 of 2 offered consequences) on every penetrating blow even when caught with an empty hand or no reactive `Defend` cards, weighing immediate tactical lockouts against long-term biological attrition.

## 4. Streamlined Vocabulary & Single-Job `Resilience`

- Collapses `Defense` and `Resilience` into a single intuitive stat (**Resilience**) that appears **only once** in the core resolution procedure (Step 2: filling each Severity up to `Resilience`), while Step 3 always offers **2 cards** using natural table verbs (_"draw cards"_, _"choose 2 cards to offer"_).
- Localizing `Vulnerable: [Tags]` and `redraw:` into Step 2 (`Draw Consequences`) and a visually distinct bottom bar on condition cards keeps the core rulebook footprint compact while leaving open design runway for modular armor and condition rules.

---

# Stays About the Same

## 1. Pre-Impact Action & Defense Loop

- Action generation (`Action Stack` Color sum + modifier = `Strength`), reactive `Defend` cards from hand, Vigilance commitment on General Actions, and flipping cards into a **flipped stack** (`1 flipped card = 1 Impact`) remain completely unchanged.

## 2. Clean 1-Flip Success on General Actions

- Because offering consequences requires at least **2 drawn cards**, meeting a General Action's Strength with a single card flip (`Impact 1`) on an uncompromised character still results in a clean success with zero complications.
