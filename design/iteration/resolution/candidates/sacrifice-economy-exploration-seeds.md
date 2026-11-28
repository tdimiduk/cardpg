# Exploration Seeds: Sacrifice-Economy & Consequence-Offer Variations

> **Purpose:** Preserve promising mechanical variations and fallback designs for "what do you sacrifice?" resolution systems—supporting and contrasting with [threat-ladder-and-voluntary-outs/README.md](threat-ladder-and-voluntary-outs/README.md) (and the optional [table-card-buffer-module.md](table-card-buffer-module.md)).

---

## 1. Alternative Impact-Paydown Mechanisms

### Seed A: Variable-Paydown Sacrifice Cards

- **Core Idea:** Keep integer debt paydown (paying $I$ down to `0`), but instead of fixed single-number absorption, each drawn sacrifice card absorbs a **range** of Impact with escalating riders.
  - _Example:_ **Yield Ground** — Absorb `1–3` Impact (if `3`, also become _Cornered_). **Interpose Shield Rim** — Absorb `1–4` Impact (if `≥ 3`, shield becomes _Splintered_).
- **What It Solves:** Eliminates the "Big Hit vs. Small Hit" inversion where a flat `-1` card is useless against a `7`-Impact blow and a flat `-5` card is massive overkill against a `2`-Impact jab.
- **Open Risks:** More text per consequence card; could drift toward the text-heavy failure mode of [discarded-ideas.md §1.1](file:///home/tdimiduk/cardpg/cardpg/design/iteration/resolution/discarded-ideas.md#11-cards-printed-with-all-severity-levels-pip-escalation) if every card tries to cram 3+ distinct tiers onto one layout.

### Seed B: Tiered-Absorption Sacrifice Decks (Integer Debt Paydown)

- **Core Idea:** Organize sacrifice decks by known absorption bands—e.g., **Mild Deck** (`1–2` Impact), **Medium Deck** (`3–4` Impact), **Severe Deck** (`5+` Impact). When paying down $I_{\text{rem}}$, the defender (or rules) draws the 2–3 card offer from the band(s) appropriate to the debt size, buying down $I_{\text{rem}}$ with one or more cards.
- **What It Solves:** Lets a defender consciously split a big blow across a known severity band (or gamble on drawing from Medium vs. Mild + Buffer) without praying that a mixed deck happens to deal a high-absorption card.
- **Open Questions:**
  - Can the defender pick **multiple** cards from the offer to sum up to $I_{\text{rem}}$ (realistic "nick + lost footing + chipped shield", but risks condition clutter), or only **one** (cleaner table, requires overflow rules)?
  - What happens to unpaid remainder if the drawn cards fall `1` short of $I_{\text{rem}}$? (Could spill into Buffer, force a blind draw, or trigger Severity Escalation.)

---

## 2. Alternative Ways to Build the Sacrifice Menu

### Seed C: Split Offer (Situational/Tactical Deck + Threat Deck)

- **Core Idea:** Whenever an offer is drawn, pull a fixed mix—e.g., **1 card** from a small **Situational / Tactical** deck (posture, space, tempo, composure, time) + **1–2 cards** from the **Threat / Domain** deck (cuts, blunt trauma, social fallout, lost supplies).
- **What It Solves:** Guarantees you almost always have a "give up position/tempo" option alongside a "take the direct hit" option, while still preventing the player from spamming the exact same positional sacrifice every round. Much lighter physically than full tag-filtering.
- **Open Risks:** Less surgically tailored than tag filtering; generic situational cards may occasionally clash with niche scene fiction.

### Seed D: Defender Loadout-Seeded "Outs"

- **Core Idea:** The threat sets the nasty default consequences, while the defender's own equipped gear, stance, or scene preparation contributes a small personal pool of sacrificeable "outs" (e.g., carrying a wooden round shield puts _Splintered Rim_ into your pool; bringing political leverage puts _Burn a Favor_ into your pool).
- **What It Solves:** Directly models active equipment/shield sacrifice from [armor-protection-and-combat-dynamics.md](../../../research/synthesis/armor-protection-and-combat-dynamics.md) and makes non-combat preparation feel deeply tangible.
- **Open Risks:** If the personal pool is too small and static, players may converge on repetitive "standard openings."

### Seed E: Stage 2 Flip-Tagged Availability (Zero Extra Decks)

- **Core Idea:** Which 1–2 sacrifice domains are open in a given exchange is dictated by the **actual cards flipped during Stage 2** (e.g., flipping `Red` unlocks Force/Equipment sacrifices, `Yellow` unlocks Footing/Space, `Blue` unlocks Tempo/Composure—or card types/tags unlock specific outs).
- **What It Solves:** Creates organic ebb-and-flow using signals already on the table at the end of Stage 2, with zero extra sacrifice decks to author or shuffle.
- **Open Risks:** Harder to align with attacker/weapon modality (e.g., why does _my_ deck flip decide whether a poleaxe threatens my armor vs. my footing?); may feel too abstract.

### Seed F: Consumable Domain "Out" Slots (Reference Contrast)

- **Core Idea:** Instead of drawing offers, each scene provides a small fixed set of one-use sacrifice slots (e.g., _Footing_, _Space_, _Gear_ in combat; _Time_, _Face_, _Leverage_ in social). Sacrificing an open slot flips/fills it (imposing its passive penalty) until recovered—preventing repeat spam of the same sacrifice.
- **Why Kept as Contrast Only:** Tentatively deprioritized in favor of drawn offers because fixed slots add core-rule weight and risk repetitive "solved openings" across fights, though worth remembering if drawn offers prove too slow or deck-heavy.
