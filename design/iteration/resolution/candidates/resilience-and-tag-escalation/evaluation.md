# Resilience & Tag Escalation: Evaluation

This document tracks the advantages, disadvantages, structural trade-offs, coherence gaps, and candidate simplifications for the **Resilience & Tag Escalation** proposal suite following the shift from a `Resilience`-wide offer to a universal **2-card offer**.

---

# Disadvantages, Structural Tensions & Known Risks

## 1. The Dual Armor Gap Under a Fixed 2-Card Offer (`Resilience` vs. Minor Hits & `Vulnerable:` Promotions)

Decoupling the **2-card offer size** in Step 3 from **Resilience** ($R$, per-severity draw capacity in Step 2) resolves Inverted Defender Choice Width (aligning with the 2–3 option human cognitive bandwidth in [option-generation-and-bailout-bandwidth.md](../../../../research/synthesis/option-generation-and-bailout-bandwidth.md)) and removes multi-attacker combining rules. However, because `Resilience` previously governed _both_ the glance threshold _and_ how many promoted cards were required to fill an all-higher-severity offer, decoupling it opens **two coupled armor gaps**:

### 1a. The `Vulnerable:` Escalation Shortcut (and Multi-Step Chaining)

- **Resilience No Longer Gates Tag Escalation:** Previously, forcing a higher severity via `Vulnerable:` promotions against Full Plate ($R = 5$) required filling **5** higher-severity slots. With a fixed 2-card offer, an attacker only ever needs **2 promoted cards** regardless of $R$. Once a defender has **2 active Severity 1 conditions**, an unmitigated `Impact 2` poke draws 2 Severity 1 cards, promotes both via `Vulnerable:` into 2 Severity 2 cards, and forces `[Sev 2, Sev 2]` identically against Unarmored ($R = 2$) and Full Plate ($R = 5$).
- **Higher Resilience Supplies _More_ Tag-Matching Fuel at Moderate Impact:** At `Impact 4` against a defender with 2 active Severity 1 conditions, Full Plate ($R = 5$) draws **4 Severity 1 cards**, making it almost guaranteed that at least 2 cards match active `Vulnerable:` tags and promote to `[Sev 2, Sev 2]`—yielding the exact same forced Severity 2 outcome as Unarmored ($R = 2$).
- **Same-Attack Multi-Step Chaining Spikes:** Because current Step 2 rules evaluate conditions lowest-severity-first and allow newly drawn $K+1$ cards to chain immediately into higher-severity active conditions, a defender carrying 2 conditions per tier can be escalated from `Severity 1` all the way to `Severity 4 (Taken Out)` by a single `Impact 2` hit—even in Full Plate.

### 1b. The Low-Impact Floor & Swarm Collapse (Pitfall 13 & Tension #6)

- **Zero Armor Differentiation on `Impact 2` (and Partial Collapse at `Impact 3–4`):** Under a fixed 2-card offer with no armor floor rule, `Resilience` produces **zero difference** whenever $I \le \min(R_1, R_2)$. Against `Impact 2`—a routine Cost 0–1 attack—Unarmored ($R = 2$), Padded Gambeson ($R = 3$), Maille ($R = 4$), and Full Plate ($R = 5$) all draw 2 Severity 1 cards and suffer the exact same 1-of-2 Severity 1 outcome (including physical tissue cards like `Bleeding Cut` through steel plate unless filtered). Likewise, Gambeson, Maille, and Full Plate behave identically on `Impact 3`. This violates [Pitfall 13 (The 2 / 8 / 12 Benchmark)](../../pitfalls.md#pitfall-13-flat-soak--top-end-collapse-the-2--8--12-curve-failure) and [Open Design Space Tension #6](../../open-design-space.md#b-attack-economy--armor-behavior), where heavy harness should shrug off routine minor blows.
- **Independent Swarm Saturation:** Because every `Impact 2` strike now clears the 2-card offer bar on its own, four weak attackers generating `Impact 2` each against a knight in Full Plate inflict **4 separate Severity 1 conditions on Round 1**, immediately priming Round 2 for `Vulnerable:` escalation.

### Modular Design Space on Armor Cards

Rather than complicating the core rules, both gaps can be addressed concisely on heavy armor cards (`Maille Hauberk`, `Full Harness`) while preserving scale invariance (`Impact` is a flip count, not raw Strength):

1. **Scale-Invariant Impact Floor:** E.g., War Armor: _"Reduce physical Impact by 1"_; Full Harness: _"Reduce physical Impact by 2"_ (or _"by 1"_). Subtracting 1–2 flipped cards lets heavy harness genuinely shrug off `Impact 1–2` blows and swarms, shrinks high-Impact draw volume, and gives `Pierce` weapons and `Positioning`/grapple maneuvers (which bypass physical armor reduction) a crisp, intuitive mechanical hook.
2. **Anatomical Tag Shielding (Escalation Protection):** E.g., Maille ignores `Vulnerable:` promotions via `[bleeding]`/`[limbs]`; Full Harness ignores `[torso, limbs, bleeding]` promotions unless bypassed by `Pierce` or an armor-breach condition—keeping plate realistically vulnerable to `[positioning]` (tripping/grappling), `[exertion]`, `[head]`, and `[fear]`.

---

## 2. General Action & Consequence Action `Strength` Calibration Desync

Removing `Defense` (which previously divided flipped cards by 2–3 before counting consequences) reduces the `Impact` ceiling of a baseline `Resilience 2` character by **2–3x** on non-combat tasks:

- Under `Resilience 2` (`1 Flip = 1 Impact`) and the baseline starter card average of `3` (per [gamemaster-guide.md](../../../../rules/gamemaster-guide.md)), **`Impact 8` (`Strength ~24`) already forces Severity 4 (Taken Out / Catastrophe)**.
- Yet the proposal suite still inherits the old `Defense × Resilience` difficulty numbers:
  - [README.md](README.md) cites `Yellow 25 to leap a chasm` (~8–9 flips = forced Severity 4 on a starter PC).
  - [guide-to-writing-consequences.md](guide-to-writing-consequences.md) and [consequences.yaml](consequences.yaml) calibrate out-of-combat `task:` checks at `Strength 20–35` (Sev 2), `45–60` (Sev 3), and `80–100+` (Sev 4)—making routine Severity 2 field first aid (`Check {Blue} 30–35`) flip 10–12 cards and inflict Severity 4 complications on the healer.
  - [consequences.yaml](consequences.yaml) sets in-combat `action:` spends at `Spend {Red} 20` to `Spend {Red} 35` (requiring 7–12 cards from hand for a starting character).
  - [gamemaster-guide-patch.md](gamemaster-guide-patch.md) does not yet patch the legacy `Target Strength = Avg Card × Defense × Resilience × Desired Severity` formula or the 3-tier `The Scale of Severity` section in `gamemaster-guide.md`.
- **Fixed Action Spends vs. Scale Invariance:** Even after rescaling, mixing scale-invariant card-count costs (`expend 1 card from hand`, `place 2 cards on top of this`) with fixed numerical spends (`Spend {Yellow} 20`) creates progression drift for peer-relative tactical states (`Off Balance`, `Afraid`, `Knocked Prone`), which feel prohibitively expensive for starter decks and trivial for veteran or macro-scale decks.

---

## 3. "Place to Draw, Return to Curate" Vestige, `redraw:` Collisions & `Impact 1` Leakage

Returning placed cards to the drawn hand before Step 3 curation was originally necessary when Offer Size equaled `Resilience` (to inflate total card count up to 5 cards against Full Plate). Under a fixed **2-card offer**, returning placed cards introduces avoidable friction and edge-case bugs:

- **Duplicate Binary Condition (`redraw:`) Ambiguity:** If an attacker draws a duplicate binary state (e.g., `Poor Footing` while `Poor Footing` or `Off Balance` is active), places it onto the active condition to draw a Severity 2 card, and then **returns** the duplicate `Poor Footing` to their hand, it is ambiguous whether `redraw:` fires before placement, after return (double-dipping for both a promotion _and_ a fresh Severity 1 redraw), or not at all (potentially forcing the attacker on an `Impact 1` hit to offer `[Sev 2, Dead Duplicate Sev 1]`).
- **`Impact 1` Glance Leakage:** Because returning placed cards increases total drawn cards by `+1`, an `Impact 1` hit against _any_ character with an active condition can no longer automatically glance off—forcing attackers (and GMs on General Actions!) to draw 1 card and scan `Vulnerable:` tags even on 1-flip checks.
- **Unnecessary Card Boilerplate:** Twelve of twenty-one prototype cards in [consequences.yaml](consequences.yaml) repeat a 20-word `redraw:` sentence in their bottom bar to patch duplicate draws.

Switching `Vulnerable:` to **In-Place Upgrade (Replace)**—returning/consuming the matched Severity $K$ card when drawing the higher-severity card—eliminates the `redraw:` collision, restores the universal "`Impact 1` always glances off with 0 draws" invariant, removes the "scoop placed cards back" step, and lets a single `Unique` tag (or 1-line rule) replace all 12 `redraw:` paragraphs.

---

## 4. Runtime Resolution Ceremony, Chaining Order & Decision Count

Progressive disclosure in [core-rules-patch.md](core-rules-patch.md) compresses the written rule into 4 steps (`Determine Impact` $\to$ `Draw Consequences` $\to$ `Curate` $\to$ `Suffer`), but runtime execution of a penetrating hit still involves substantial ceremony:

1. Count flipped cards (`Impact`). _(Skip drawing only if $I = 1$ and no `Vulnerable:` tag can trigger—or unconditionally if using In-Place Upgrade)._
2. Draw $I$ cards across layered Severity sub-stacks (and if using [multi-deck-integration.md](multi-deck-integration.md) with hybrid multi-tag weapons, make a pre-draw decision on how to split draws across damage decks).
3. Scan start-of-round active conditions **lowest severity first**, place matching Severity $K \le S$ cards, draw $+1$ Severity $K+1$ cards (choosing damage decks again if multi-tag), and chain upward into higher-severity conditions.
4. Resolve `redraw:` clauses on duplicate binary conditions.
5. Scoop placed cards back into hand; curate down to **2 cards** ("I Cut"), returning surplus cards to their decks.
6. Defender reads **2 offered cards** and selects 1 to suffer ("You Choose").

Even with a capped 2-card offer, having two back-to-back decision steps per hit (up to four if splitting multi-tag weapon draws) plus an ordered chaining pass creates noticeable Crisis Time friction compared to a flat, single-pass Step 2.

---

## 5. High-Impact Dead Draws, 4-Severity Deck Footprint & Sub-Stack Cycling

- **Dead Lower-Severity Draws on High-Impact Hits:** Under literal `1 Impact = 1 Card Drawn`, an `Impact 12` strike against a fresh knight in Full Plate ($R = 5$) draws **5 Severity 1 cards + 5 Severity 2 cards + 2 Severity 3 cards**, only for the attacker to immediately throw away all 10 lower-severity cards and offer the 2 Severity 3 cards. _(Mitigation: a **Fast-Draw Shortcut**—only draw from lower severities if the top severity has fewer than 2 cards or the defender has active `Vulnerable:` conditions capable of promoting lower draws into the top severity—cuts 50–80% of high-Impact physical draw volume with zero rules change.)_
- **Severity 4 Deck Bloat Across Multi-Deck Ecosystem:** Treating `Severity 4: Taken Out / Climax` as a full drawable card sub-stack across every damage/domain deck (`Slashing`, `Crushing`, `Piercing`, `Burning`, `Social`, `Exploration`, etc.) expands table and authoring footprint by +33% for a terminal tier triggered at most once per combatant (and [README.md](README.md) already wavers on whether Severity 4 uses per-domain decks). A single shared Crisis Exit menu (3–4 universal defeat states or a fixed dilemma) would avoid multiplying Severity 4 stacks across domains.
- **High Severity 1 Churn & Order Memorization:** Returning unchosen Severity 1 cards to the bottom of a 12–16 card sub-stack without shuffling lets attackers cycle through the entire sub-stack every 3–4 hits, making upcoming cards predictable unless reshuffled frequently.

---

## 6. Per-Attack Vulnerability Exploitation Under Multiple Attackers

Because each attack resolves independently and `Vulnerable:` exploitation is limited to _"at most 1 drawn card per active condition per attack"_, multiple attackers striking an already-compromised defender in the same round can _each_ exploit the exact same start-of-round active conditions:

- **Where This Works Well:** Two allies capitalizing on a `Knocked Prone` foe on Round 2 (after Round 1's simultaneous end-of-round entry prevented instant Round 1 chain-kills) is tactically intuitive teamwork.
- **Where It Breaks Down:** Combined with the lack of an armor floor (Section 1b), a pack of weak `Impact 2` minions attacking a knight who has 2 Severity 1 conditions can _each_ independently exploit those conditions to inflict multiple Severity 2 traumas in a single round. Solving the armor floor and escalation damping largely contains this failure mode.

---

## 7. Unspecified Card-Level `Offer Size` Interactions (`Offer 3` Glitch)

[core-rules-patch.md](core-rules-patch.md) hardcodes both the glance threshold (`< 2 drawn cards`) and the offer count (`2 cards`), while [README.md](README.md) and [equipment.yaml](equipment.yaml) describe card-level overrides for **Minions** (`Offer 1`) and **elite/evasive traits** (`Offer 3`):

- If a card-level `Offer 3` trait also raises the glance threshold to `< 3 drawn cards`, then an **unarmored elusive rogue (`Resilience 2`, `Offer 3`) shrugs off `Impact 2` strikes better than a knight in Full Plate (`Resilience 5`, `Offer 2`)**, and survives `Impact 8` (needing `Impact 9` to put 3 cards into Severity 4).
- If instead the glance threshold stays fixed at `2` (except `1` for Minions) and `Offer 3` means _"offer up to 3 cards"_, then `Offer 3` does nothing at `Impact 2` and only activates at `Impact 3+`. Either way, the core rules wording must explicitly specify how card-level offer overrides interact with the glance threshold—or drop `Offer 3` if it does not pull enough weight.

---

## 8. GM Cognitive Load, Printed `priority:` Overhead & Minion Condition Tracking

- **Printed `priority: 1–5` Friction vs. Value:** With curation capped at a 2-card offer, routine `Impact 2` hits require zero sorting and `Impact 3` hits require dropping just 1 card of 3. Above Severity 1, prototype cards cluster tightly at `priority: 4–5` (offering almost no discrimination), while printing `priority:` on card faces adds visual noise, authoring burden across domains, and a temptation to auto-pick by number rather than tactical context. Demoting `priority:` to optional hidden VTT AI metadata (or cutting it) reduces clutter.
- **Intermediate Hits on `Resilience 1` Minions:** Giving minions `Resilience: 1` and a `1-card offer` cleanly eliminates Step 3 curation and scales one-shot thresholds naturally (`Impact 3–4`). However, `Impact 1–2` glances against minions without a _"Fragile: Drops at Severity 2"_ clause still place persistent Severity 1–2 condition cards onto individual mooks on the table.

---

## 9. Cross-Document Coherence Debt (Items Currently Out of Sync)

Several concrete artifacts across the proposal directory need alignment before promotion:

- **Stale Formula:** [guide-to-writing-consequences.md](guide-to-writing-consequences.md) (line 24) still prints $\text{Impact Required} = \text{Resilience} \times \text{Severity}$ instead of $R \times (S - 1) + 2$.
- **Self-Contradictory Summary Claim:** [README.md](README.md) (line 169) states the system _"Removes two abstract character sheet stats (`Defense` and `Resilience`)"_ before immediately describing `Resilience`.
- **Undefined `Pierce` Keyword & Phantom Cards:** [players-guide-patch.md](players-guide-patch.md), [gamemaster-guide-patch.md](gamemaster-guide-patch.md), [README.md](README.md), [guide-to-writing-consequences.md](guide-to-writing-consequences.md), and [equipment.yaml](equipment.yaml) reference `Pierce` (including `Knocked Prone` doubling Pierce and `Rattled Guard` stripping a Pierce threshold) and cards absent from [consequences.yaml](consequences.yaml) (`Rattled Guard`, `Sundered Armor`, `Sucking Chest Wound`, `Ringing Ears`, `Stiff Neck`, `Gut Wound`). `Pierce` is never defined in [core-rules-patch.md](core-rules-patch.md) or [keyword-glossary-patch.md](keyword-glossary-patch.md).
- **Broken Tag Wiring & Card Bugs in [consequences.yaml](consequences.yaml):**
  - `Strained Offense`, `Hamstrung`, and `Broken Arm` use `arms`/`legs` in `tags:` instead of canonical `limbs`, breaking tag matches against `Poor Footing`, `Off Balance`, `Knocked Prone`, and `Hamstrung`'s own `vulnerable: [limbs]`.
  - `Slightly Battered` has zero leaf tags (so it can never trigger any `vulnerable:` rule) and an inverted passive (_"defenses against you"_ instead of _"your defenses"_).
  - `Dazed`, `Mild Concussion`, `Terrified`, and `Severe Concussion` mix `cognitive` with canonical `mental`; `Dazed`'s notes (_"Can enter play in parallel alongside Mild Concussion"_) directly contradict its `redraw:` rule and `Mild Concussion`'s `supersedes: [Dazed]`.
  - `README.md` lists `armor` as a core tag, but it is absent from both the canonical leaf-tag list in `guide-to-writing-consequences.md` and `consequences.yaml`.
  - Typo in [keyword-glossary-patch.md](keyword-glossary-patch.md) (`resiliance`).

---

# Candidate Simplifications (High-Leverage Complexity Cuts)

Before patching armor cards and updating the prototype YAML, the following simplifications directly target the friction points above:

1. **Replace-in-Place Instead of "Place to Draw, Return to Curate":** Consuming the matched Severity $K$ card to draw the promoted card removes the `redraw:` collision, restores the unconditional "`Impact 1` glances off with 0 draws" rule, cuts physical card choreography, and bounds curation hand size to `Impact`.
2. **Single-Pass Promotion (No Same-Attack Chaining):** Limit each drawn card to at most one `Vulnerable:` promotion per attack (making Step 2 order-independent and eliminating `Impact 2` $\to$ `Severity 4` chain spikes). Compare two clean targets:
   - **`K + 1` (No-Chain):** Very conservative; `Impact 2` can never reach Severity 3+ regardless of active conditions (requires native higher-Severity draws or high Impact to finish armored foes).
   - **`S + 1` (No-Chain, Promote to 1 Step Above Exploited Condition):** Single flat pass, never skips tiers (reaching Sev 4 still requires an active Sev 3 condition or raw Impact), and lets a follow-up strike against `Knocked Prone` (Sev 2) immediately threaten Severity 3 without needing multi-step chaining.
3. **`Unique` Tag Replacing Per-Card `redraw:` Boilerplate:** Pair Replace-in-Place with a single `Unique` tag (or 1-line rule) to strip 12 verbose `redraw:` sentences from card bottom bars, leaving the bottom bar dedicated purely to `Vulnerable: [Tags]`.
4. **Fast-Draw Shortcut in Core/Player Guidance:** Explicitly note that attackers may skip drawing lower-severity decks whenever the top severity already holds $\ge 2$ cards and no active `Vulnerable:` condition can promote lower draws into that top severity.
5. **Shared Crisis Exit Menu Instead of Per-Domain Severity 4 Decks:** Keep Severities 1–3 as domain/damage decks and consolidate Severity 4 into a compact shared defeat menu (or fixed attacker/defender exit dilemma), trimming 25% of sub-deck footprint.
6. **Demote `priority: 1–5` to Hidden VTT Metadata (or Drop):** Keep physical card faces clean and focused on tactical fiction rather than numeric threat rankings.
7. **Defer Multi-Deck Hybrid Draw-Splitting:** Treat damage-type sub-deck splitting ([multi-deck-integration.md](multi-deck-integration.md)) strictly as an optional module rather than baseline core complexity during initial VTT playtesting.

---

# Advantages

## 1. `1 Impact = 1 Card` + `Offer 2 Cards` as a Monotonic Analog State Computer

The core primitive (`1 Impact = 1 card drawn` filling each Severity up to `Resilience`, then offering **2 cards** to the defender) still solves several historically competing resolution goals with zero division math:

1. **Smooth Monotonic Gradient on Fresh Targets (Zero Wasted Impact):** Even before reaching the next Severity, every point of Impact smoothly tightens the offer. On `Resilience 4` (assuming uniform Severity 1 threat on $[0,1]$), expected suffered threat climbs cleanly across every single point of Impact: `Impact 1` glances ($0$) $\to$ `Impact 2` yields 2nd-max of 2 ($0.33$) $\to$ `Impact 3` yields 2nd-max of 3 ($0.50$) $\to$ `Impact 4` yields 2nd-max of 4 ($0.60$) $\to$ `Impact 5` draws 1 Severity 2 "bouncer" that squeezes the defender into the **single worst** of 4 Severity 1 cards ($0.80$, unless they prefer the Severity 2) $\to$ `Impact 6` forces Severity 2. _(Note: while monotonic for a fixed $R$, different armor tiers still require an Impact floor or escalation rule to differentiate at $I \le \min(R_1, R_2)$.)_
2. **Proportional Top-End Scaling ($R \times (S - 1) + 2$):** Native high-Impact thresholds scale cleanly with `Resilience`. An `Impact 8` strike incapacitates an unarmored target ($\text{Resilience} = 2$), while a fresh knight in Full Plate ($\text{Resilience} = 5$) survives `Impact 12` at Severity 3 (needing `Impact 17` for a native Severity 4 one-shot).
3. **Zero Multi-Attacker Combining Rules Needed:** Removing the $R$-card offer bar eliminates the `Appendix: Multiple Attackers` pooling subsystem entirely, allowing every attack to resolve independently with simultaneous end-of-round consequence entry. _(Requires an armor Impact floor so weak `Impact 2` swarms do not saturate heavy plate on Round 1.)_
4. **Cognitively Grounded Choice Width:** Grounded in empirical decision-making research ([option-generation-and-bailout-bandwidth.md](../../../../research/synthesis/option-generation-and-bailout-bandwidth.md)), a universal **2-card offer** eliminates the 5-card reading wall on heavy armor and gives combatants consistent baseline bailout bandwidth (1 of 2), while `Offer 1` cleanly handles Minions with zero curation overhead.

## 2. Solves Unified Doom & Preserves Bounded Asymmetric Bleed

- Decouples consequence progression from an abstract global wound row or shared HP track.
- Non-lethal consequences (social embarrassment, minor exhaustion, or fleeting footing slips) never pre-fill a global death track or make a character fewer sword-blows away from dying, while still allowing honest asymmetric bleed through shared deck stamina and domain-specific passive penalties.

## 3. High Tactical Agency on Both Sides of Every Exchange

- **Attacker Agency ("I Cut"):** Attackers make meaningful tactical choices when curating down to 2 cards—deciding whether to target an opponent's action economy, strip hand defense (`Off Balance`, `Dust in Eyes`), dismantle an archetype pillar (`Broken Arm` vs. `Severe Concussion`), or plant specific `Vulnerable:` tags to set up allies.
- **Defender Agency ("You Choose"):** Defenders retain fast, active agency (choosing 1 of 2 offered consequences) on every penetrating blow even when caught with an empty hand or no reactive `Defend` cards, weighing immediate tactical lockouts against long-term biological attrition.

## 4. Streamlined Core Vocabulary & Single-Job `Resilience`

- Collapses legacy `Defense` and `Resilience` into a single core stat (**Resilience**) that appears **only once** in the core resolution procedure (Step 2: filling each Severity up to `Resilience`), while Step 3 uses natural table verbs (_"draw cards"_, _"choose 2 cards to offer"_).
- Localizing `Vulnerable: [Tags]` into Step 2 (`Draw Consequences`) and a visually distinct bottom bar on condition cards keeps the core rulebook footprint compact while leaving modular runway on armor and condition cards.

---

# Stays About the Same

## 1. Pre-Impact Action & Defense Loop

- Action generation (`Action Stack` Color sum + modifier = `Strength`), reactive `Defend` cards from hand, Vigilance commitment on General Actions, and flipping cards into a **flipped stack** (`1 flipped card = 1 Impact`) remain completely unchanged.

## 2. Clean 1-Flip Success on General Actions

- Because offering consequences requires at least **2 drawn cards**, meeting a General Action's Strength with a single card flip (`Impact 1`) on an uncompromised character still results in a clean success with zero complications. _(Switching `Vulnerable:` to Replace-in-Place makes this guarantee unconditional even when carrying prior conditions.)_
