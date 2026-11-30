# Candidate Seed: Defend from Hand + Divert

> **Status:** Active Candidate Seed — Hybrid `Impact` Direction Selected _(Reopens Stage 1/2 Declaration & Defense Invariants; retains modern `Impact`)_
>
> **Related Documents:**
>
> - **Draft Rules Patches:** [core-rules-patch.md](core-rules-patch.md) · [gamemaster-guide-patch.md](gamemaster-guide-patch.md) · [players-guide-patch.md](players-guide-patch.md) · [keyword-glossary-patch.md](keyword-glossary-patch.md) · [reading-the-cards-patch.md](reading-the-cards-patch.md)
> - [motivation-and-rationale.md](motivation-and-rationale.md) — Background on the double-hit problem and why Divert requires general Defend-from-Hand
> - [history.md](../../history.md#12-legacy-mechanic-defend-from-hand-fractional-thresholds) — Post-mortem of the early _Defend from Hand (Fractional Thresholds)_ generation
> - [constraints.md](../../constraints.md) — Current settled invariants (noting where this candidate reopens Stage 2)
> - [pitfalls.md](../../pitfalls.md) — Resolution failure-mode linter and audit checklist
> - [open-design-space.md](../../open-design-space.md) — Core resolution pipeline stages and tensions
> - [severity-threshold-tables](../severity-threshold-tables/README.md) — Orthogonal Stage 3 `Impact`-to-Severity table candidate
> - [crisis-round-duration-and-phrase-cadence-brief.md](../../../crisis-round-duration-and-phrase-cadence-brief.md) — The ~2-second Crisis Round ("phrase of action")

---

## 1. Core Pitch & Working Model (Hybrid Hand Defense + `Impact`)

This candidate explores a unified Stage 1/2 declaration and defense engine built around **general Defend-from-Hand**, **Divert-to-Defend**, and modern **`Impact` counting** (leaving the legacy 50%/25% fractional thresholds permanently in the past):

- **Active Defense from Hand (0 `Impact`):** Cards in hand represent active readiness and can be pitched freely at **100% of their Color value** to reduce incoming Strength in the incoming Color without generating `Impact`. No artificial efficiency discount is needed: the defender naturally pays friction through **Color mismatch** (forced to match the attacker's chosen Color), **integer-partition / overshoot loss**, and the absence of the attacker's printed Action modifier.
- **Deck-Flip Remainder (`Impact`):** Any remaining incoming Strength not met from hand is met by flipping cards from the deck as in modern canon (1 flipped card = 1 `Impact`).
- **Harsh Unarmored `Impact` Curve (`1 / 2 / 3 / 4` Baseline):** Because everyone has an active-defense escape valve in hand, unopposed flips against an unarmored target are tuned sharply—starting at **`Impact 1 = Minor`, `2 = Moderate`, `3 = Severe`, `4+ = Catastrophic`**.
  - **Closes Turtling & Stun-Lock Loops:** On a 2-card/round draw, Color mismatch + the attacker's printed modifier routinely leaks 1–2 flips against a pressured defender, accumulating injuries steadily; meanwhile, a big attack blows past a 2-card hand reserve into `Severe`/`Catastrophic`.
  - **Headroom for Armor:** Starting unarmored at `1/2/3/4` gives armor plenty of room to push thresholds upward without absurd numbers, and reproduces historical armor tactics (heavily armored fighters can _refuse to divert_ and force ugly trades).
- **Divert-to-Defend:** When simultaneous declarations reveal an incoming threat you cannot afford to trade with, you can divert your committed Action Stack and redirect those cards into defense—solving the 1v1 Empty-Hand Noob Trap and curbing mutual double-hits without abandoning simultaneous Plan-Step declarations.
- **Cross-Pillar Convergence:** Pitching hand cards (or a committed Vigilance pool) at 0 `Impact` before flipping unifies Combat Defense with General Actions and non-combat Crisis resolution.

---

## 2. Settled Working Assumptions

- **Asymmetric / Forgiving `Impact` Profiles (Monsters & Kid-Friendliness):** Forgiving `Impact` tables (and optionally traits like `Relentless` / _"Cannot Defend from Hand"_) are explicitly allowed within the character/monster power budget.
  - _Monsters:_ High-toughness or mindless foes can intentionally ignore hand defense, soak flips on a forgiving table, and keep swinging—breaking monster stun-lock and creating distinct enemy archetypes.
  - _Defend-from-Hand-Averse / Younger Players:_ Armored or stalwart PC archetypes with forgiving `Impact` curves naturally shrug off routine flips without feeling constantly pressured to dump their fun attack cards into defense. (Exact power-budget balancing—e.g., `Burden`, lower offense/mobility, or explicit drawbacks—will be tuned if this proposal advances.)
- **Card-Level `Divert` Priority (`0–100` Commitment Window):** Divertability and decision order live on the action card itself as a lightweight `1–99` footer (e.g., `Divert: 45` for a heavy cleave, `Divert: 82` for a nimble cut) representing how far into the action you can still redirect it into defense before impact (`100`)—calibrated internally as roughly `100 - cs` (centiseconds before impact) without exposing literal clock units to the table.
  - _Forward Resolution (Low → High):_ After simultaneous reveal, threatened actors walk up the `Divert:` numbers toward impact (`0 → 45 → 82 → Hit`), each choosing whether to **Commit** or **Divert** when their point of no return arrives. Skipping unthreatened actors and resolving disconnected pairs in parallel keeps multi-actor sequential drag manageable.
  - _Why Higher Is Strictly Better (Hidden-Hand Bluffing):_ Because remaining hand cards are hidden, deciding _second_ (higher `Divert:` number) is strictly advantaged: a nimble fighter can safely divert when holding a weak hand, or punish an opponent's commit by trading when holding enough matching cards to soak the blow. Holding a visible hand reserve forces earlier-deciding opponents to respect the bluff, whereas burning down to 0 cards in hand lets opponents commit with impunity.
  - _Omitting `Divert:` = Non-Divertable (`0`):_ Cards without a `Divert:` footer sit naturally at `0` and auto-commit at the start of the Resolve Step—handling reckless/all-in maneuvers (e.g., a _flèche_ lunge) and mindless/relentless monster slams directly on the card without per-character divertability flags.
  - _Rare Ties = Mexican Standoffs:_ A 2-digit `1–99` scale paired with singleton decks keeps ties genuinely rare—avoiding repeated hidden-bid table friction while preserving simultaneous secret Commit/Divert standoffs as occasional high-drama moments.
  - _Non-Combat Crisis Actions (Deferred):_ Printing explicit `Divert:` numbers on general non-combat Crisis actions is deferred for now; using a simple core default or GM narrative call is sufficient until playtesting demands more.
- **Multi-Attacker Dogpiling:** Accepted as a grounded realism feature rather than patched out at the core rules level. Getting outnumbered without superior equipment, superior cards, allies, or multi-foe techniques _should_ result in getting swarmed down.
- **Non-Crisis Resolution (General Actions & Vigilance):**
  - _Mainlined Selective Commitment (`0 Impact` Effort Window):_ On a General Action, a player declares $k$ cards ($0 \le k \le \text{Vigilance}$), lifts them blind from their Vigilance pool (incorporating [selective-commitment.md](../../../../rules/modules/selective-commitment.md) into core), and spends them at 100% Color value for 0 `Impact`—plus any printed Action Card modifier. Quiet-focus Readied Card tutoring lets specialists reliably bring signature non-crisis skill cards to bear when unpressured. Unplayed lifted cards flush and the pool refills, turning $k$ into a clean stamina-vs.-risk bet without a mandatory 4-card stamina floor.
  - _Hand = Pass/Fail, Flips = Push-Your-Luck (Default Right to Abort):_ Inspecting the lifted hand acts as the baseline pass/fail check—meeting target Strength succeeds cleanly for pure stamina cost. If short, the actor may **bail out** before flipping (0 `Impact`, paying the lifted cards and narrative time—yielding an organic, fatigue-paid "Take 20" when unpressured) or **push through** by flipping from the deck, retaining a default right to abort after any flip (taking accumulated `Impact` so far) whenever the fiction allows breaking off. _(In combat, "aborting defense" simply concedes the attacker's intended blow.)_
  - _Situational & Negotiated Threshold Curves:_ General Actions default to the `1 / 2 / 3 / 4` unmitigated curve; more forgiving curves (e.g., `1–2 / 3–4 / 5–6 / 7+`, cushioned `None` rungs, or severity caps) come from situation, equipment, skills, and ad-hoc GM/player negotiation (_"I'm tied off on a belay rope—can I get `1–2/3–4/5–6/7+`?"_). On non-lethal tasks, the top rung (`Catastrophic`) represents hard task failure or a blown opportunity rather than physical incapacitation.
  - _Vigilance & Hyper-Vigilance Guardrails:_ Reactive hazards strictly use current standing Vigilance. If [hyper-vigilance.md](../../../../rules/modules/hyper-vigilance.md) is retained alongside this proposal, entering it requires an immediate upfront card expenditure (e.g., 1–3 cards discarded from deck on declaration) to prevent free pre-check spiking; otherwise it can be retired.

---

## 3. Design Targets (Historical Failure Modes to Solve)

Early _caRdPG_ playtests ran a pure Defend-from-Hand engine using fractional thresholds ([history.md §1.2](../../history.md#12-legacy-mechanic-defend-from-hand-fractional-thresholds)). This candidate addresses all four failure modes from that generation:

| Failure Mode                                     | How This Hybrid Addresses It                                                                                                                                                                            |
| :----------------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **1. Empty-Hand Noob Trap**                      | Simultaneous 2-card round draws + **Divert-to-Defend** eliminate accidental 1v1 empty-hand traps; deck-flip remainder provides a floor (though deliberately taking unopposed hits unarmored is brutal). |
| **2. Feel-Bad Action Denial (Kid-Friendliness)** | Dedicated `Defend`/`Riposte` cards reward holding defensive cards for reversals; forgiving `Impact` / armored archetypes give younger or defense-averse players a natural path to keep playing offense. |
| **3. Monster Stun-Lock & Un-Closable Combats**   | Harsh `1/2/3/4` unarmored grading + Color/partition leak mean turtling on 2 draws still bleeds injuries fast; monsters with forgiving `Impact` tables can choose to accept hits and keep attacking.     |
| **4. Underwhelming Big Attacks**                 | Overflow beyond the defender's hand reserve translates directly into extra flips on a steep `Impact` curve, making big attacks decisive finishers against turtling foes.                                |

## In particular, since kid's playtesting has mostly been "battle, then reset" and not tracking fatigue at a campaign level, I think we can basically just give a kid good armor and the Burden ends up a fairly minor drawback that doesn't feel bad.

## 4. Evaluation Filters

- **Symmetric vs. Asymmetric Combat:** Models fencing/sparring dynamics (human vs. human with swords) while handling asymmetric foes cleanly—**Divert-to-Defend** works universally against a lunging wolf, grabbing zombie, or surging abomination, while relentless/armored foes can refuse to divert to force ugly trades.
- **Non-Combat Crisis:** Avoids combat-only overhead. Pitching hand/Vigilance cards at 0 `Impact` and diverting a committed action (a courtroom accusation, vaulting a cart, grabbing loot in a collapsing ruin) to deal with an incoming threat works seamlessly across all Crisis Time domains.

---

## 5. Open Design Questions

1. **`[OPEN QUESTION]` Divert Tempo Cost:**
   - When diverting an Action Stack, do you get 100% of its raw Color value as defense, or is there a tempo/efficiency cost (e.g., discarding the top Action Card and defending only with the supporting Cost cards, or losing the printed modifier)?
2. **Power-Budget Balancing for Forgiving `Impact` Archetypes:**
   - How should forgiving `Impact` tables (for monsters and defense-averse PCs) be priced in the power budget so they neither double-dip into invulnerability (if combined with hand defense) nor feel punitive (e.g., avoiding feel-bad draw reductions)?
3. **Armor Scaling Curves & Stage 3 Integration:**
   - How far up does armor push the `1/2/3/4` unarmored baseline (e.g., via [Impact-to-Severity Threshold Tables](../severity-threshold-tables/README.md)), and how do armor-cracking maneuvers (`Pierce`, grapples, posture) prevent armored turtling?
4. **Core vs. Card Design Space:**
   - Once the core hand-defense + divert loop is clean, what belongs on cards (`Meisterhau` attacks that also ward, `Riposte` defenses that deal Strength back, `Relentless` monster traits, multi-foe keep-at-bay techniques)?
5. **`[OPEN QUESTION]` Vigilance Timing & Spend Mechanics:**
   - Streamline when Vigilance levels can change (e.g., restricted to hourly refreshes vs. proactive task draws) and tune Hyper-Vigilance's upfront entry cost (or retirement) to prevent Vigilance yo-yoing with minimal complexity and learning burden.
6. **`[OPEN QUESTION]` Group Actions & Helping Scaling:**
   - Determine how allies contribute to General Actions across different fictional setups—e.g., everyone lifting Vigilance with scaled target Strengths, helpers contributing a single card, leader-only vs. shared flips on labor tasks, or spotters stretching the threshold table.
7. **`[OPEN QUESTION]` Keyword Flavor (`Divert` vs. `Cede`) & General Action Stop Term:**
   - `Divert` is selected as the working Crisis Time keyword for day-1 mechanical clarity (directly communicating that committed cards are redirected into defense). **`Cede`** remains a live flavor alternative—evoking ceding the _Vor_ (initiative) in fencing and _"ceding the floor"_ in social Crisis—if `Divert` feels too clinical or boardgamey during playtesting.
   - General Actions currently still use `Abort` / `Bail Out` / `Break Off` for stopping a task early; evaluate a cleaner standalone term for General Actions separately.
