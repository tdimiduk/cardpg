---
title: "Candidate Seed: Single-Deck Consequence Filtering vs. Multi-Tier Decks"
doc_type: "iteration"
track: "ludology"
origin: "AI drafted"
epistemic_status:
  confidence: "speculative"
  vetted_by_human: false
---

# Candidate Seed: Single-Deck Consequence Filtering vs. Multi-Tier Decks

## 1. The Asset & Ergonomic Tension

To support **telegraphed danger** (no sudden one-shot deaths from fresh, clear escalation from fleeting setbacks to crisis states), consequences need distinct **severity levels**.

However, physically separating consequences into **4 severity decks per domain** (e.g., Tier 1–4 for Physical, Mental, Social, Arcane/Environmental) creates:

- **Heavy authoring and asset burden:** Maintaining 4 balanced sub-decks for every domain.
- **Organizational & table-state overhead:** Managing and drawing from many separate mini-decks during resolution.

**Core Question:** Could mild, moderate, and severe consequences live in the **same deck** (one deck per domain), using **filtering or selection rules** during `Impact -> Consequences` to govern which severities can actually take effect?

---

## 2. What Filtering Would Have to Solve

If a single domain deck mixes mild (`Severity 1`) through critical (`Severity 4`) cards, drawing raw cards from that deck introduces severe variance spikes:

- **Lucky Draw on a Massive Hit:** Drawing 4 cards on a huge blow and hitting four `Severity 1` cards.
- **Deadly Spike on a Minor Hit:** Drawing 2 cards on a minor blow and hitting two `Severity 3–4` cards when the character shouldn't be in lethal danger yet.

For a single-deck (or fewer-deck) architecture to work, the filtering / selection mechanic must:

1. **Bound Variance Without Heavy Procedure:** Prevent lethal spikes on minor hits and trivial fizzles on massive hits, without requiring players to "draw until you find X" in a slow loop.
2. **Remain Simple at the Table:** Filtering rules cannot become more burdensome than simply reaching for a separate Tier 1 vs. Tier 2 pile.
3. **Justify Combining the Decks:** As noted in initial exploration, putting the full variety of mild-to-severe cards into one deck doesn't necessarily reduce the _total number of unique cards_ that need to be authored—it only removes the physical deck-separation layer. Combining them is only a net win if the single-deck draw/filter mechanic itself creates better gameplay or cleaner table flow.

---

## 3. Potential Directions to Pressure-Test

1. **Two-Split Compromise (In-Combat vs. Out-of-Combat / Fleeting vs. Lasting):**
   - Instead of 4 decks per domain or 1 giant deck per domain, what if there are **2 decks per domain** mapped to recovery horizon: **Tactical Setbacks** (cleared by in-crisis `Action:` recovery) vs. **Trauma / Crisis** (requiring out-of-combat `Task:` care or rescue)?
2. **Threshold / Gate Filtering on Mixed Draws:**
   - Every consequence card has a printed threshold (or Severity `1–4`). When drawing $N$ cards from a mixed deck, cards whose Severity exceeds the attack's unmitigated penetration (or current vulnerability level) are legally **ineligible** (either ignored, treated as a basic `Fatigue`/stun, or the defender can always pick the lowest-severity card drawn).
   - _Risk to check:_ What happens when _all_ drawn cards exceed the allowed severity (or all are too low)?
3. **Dual-Use / Split-Severity Cards:**
   - Instead of mixing separate mild and severe cards in one deck and hoping to draw the right tier, what if each card in a single domain deck has a **Mild (Top)** effect and a **Severe (Bottom / Rotated)** effect on the same physical card, and the `Impact -> Consequences` calculation simply dictates which half of the card enters play?
