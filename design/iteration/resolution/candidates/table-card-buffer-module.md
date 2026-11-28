# Candidate Seed: `[[Table Card]]` Domain Buffers

> **Status:** Orthogonal Exploration Seed (Optional **rules module** or **character option**)
>
> **Related Documents:**
>
> - [open-design-space.md](../open-design-space.md) — Pipeline stages and core tensions
> - [threat-ladder-and-voluntary-outs/README.md](threat-ladder-and-voluntary-outs/README.md) — Stage 3 candidate where Buffers can smooth ladder breakpoints
> - [resilience-and-tag-escalation/README.md](resilience-and-tag-escalation/README.md) — Stage 3 candidate where Buffers can pad `Resilience` thresholds
> - [consequence-progression-design-space.md](../consequence-progression-design-space.md) — Empirical framing of active compensation buffers above Type II cliffs

---

## 1. What Is a Domain Buffer?

A **Domain Buffer** is a modular **`[[Table Card]]`** representing a character's active, recoverable cushion in a specific fictional domain—such as **Guard / Poise** (melee), **Composure** (social), or **Footing** (athletics/traversal).

Mechanically, each Buffer `[[Table Card]]` sits in play on the character's tableau and prints three things:

1. **Domain & Trigger:** What kind of incoming threat it can absorb (e.g., melee strikes, social pressure, balance hazards).
2. **Capacity:** A small, finite pool (e.g., `2–4` pips/slots, or a small stack of parked cards) that the defender can spend to reduce Stage 2 `Impact` ($I$)—typically `-1` Impact per unit spent—before Stage 3 converts remaining Impact into lasting consequences.
3. **Recovery `Action:`** (and/or between-scene reset): How the character clears spent capacity to restore the Buffer.

---

## 2. Purpose & Design Space

In caRdPG, Stage 2 produces numeric `Impact` ($I$) and Stage 3 converts that Impact into concrete consequences. **Domain Buffers** fill an orthogonal design space right at the Stage 2 → Stage 3 seam:

- **Active Compensation vs. Lasting Harm:** Models the difference between absorbing shock through trained posture, breath, or composure versus suffering an actual injury, broken piece of gear, or lasting social fallout (mirroring the active compensation buffers above Type II cliffs in [consequence-progression-design-space.md](../consequence-progression-design-space.md)).
- **Domain Separation Without "Unified Doom":** Because each Buffer is a distinct `[[Table Card]]` tied to a domain (_Guard_ vs. _Composure_ vs. _Footing_), taking a punch doesn't drain your diplomatic poise, and losing an argument doesn't break your sword guard.
- **Zero Core-Rules Presence (10x Rule of Core Complexity):** Because the trigger, capacity, and recovery `Action:` are printed directly on the `[[Table Card]]`, the core resolution rules do not need to mention Buffers at all.
- **Opt-In Complexity vs. Tactical Depth:** Because it needs no core-rules footprint and operates purely on numeric `Impact` ($I$), this mechanic can be deployed at whatever granularity fits a table or character:
  - **As an Optional Rules Module:** Groups that enjoy finer tactical pacing and active recovery loops can give baseline Domain Buffer cards to all PCs.
  - **As a Character Option (Talents / Stances / Archetypes):** Specific builds (or "classes") can opt into the extra tracking for tactical depth—e.g., a trained duelist taking a _Guard_ stance card, a courtier holding _Composure_, or a veteran mountaineer holding _Footing_—while players who prefer simpler turns simply don't take Buffer cards.
  - **As Temporary Scene Prep:** Characters who prepare ahead of an encounter can earn a one-scene Buffer `[[Table Card]]` (e.g., _Entrenched Position_, _Rehearsed Alibi_).
- **Out-of-Combat Cycling & _Presumption of Competence_:** If Buffers clear easily between scenes, they let competent characters absorb routine friction during exploration or social play without accumulating permanent trauma, while still creating real resource pressure when multiple hazards hit in the same scene.

---

## 3. Known Structural Risks & Mitigations

Even as an optional module or character option, any Buffer `[[Table Card]]` implementation must solve three structural risks:

1. **Status-Card Parking Exploit:** One way to track Buffer wear physically is to "park" flipped Stage 2 cards onto the Buffer `[[Table Card]]` until cleared. However, if defenders can park _chosen_ flipped cards out of their cycling deck, they are strongly incentivized to park `Injury` (`0/0/0`) and `Fatigue` (`1/1/1`) cards and never clear them—thinning deck clutter for free and circumventing `Injury`'s forced-expend rule.
   - _Clean Mitigations:_
     - **(a) Simple Pips / Tokens (No Card-Parking):** Track Buffer wear with tokens/pips on the `[[Table Card]]`, keeping the cycling deck completely untouched.
     - **(b) Non-Status Cards Only:** If using card-parking, only standard deck cards may be parked under a Buffer (`Fatigue`/`Injury` always go to expended).
     - **(c) Blind Parking:** Tuck face-down from the top of the deck or from shuffled flips, removing card-selection cherry-picking.
2. **Recovery Tightrope:** Tuning the recovery `Action:` walks a narrow line between **recovery-stasis loops** (if clearing is too expensive, players spend every turn resetting) and **small attacks vanishing harmlessly** (if clearing is too cheap, especially when stacked with passive armor).
3. **Redundancy vs. Core Mitigation:** If the host Stage 3 engine already gives defenders ample softening tools (e.g., 2–3 live Voluntary Outs per hit, or generous `Resilience` soak), a Buffer card must offer a distinct tactical niche (such as `-1` breakpoint smoothing or domain-specific recovery) rather than pure extra sponginess.

---

## 4. Open Design Questions

1. **Tracking Mechanism:** Is pip/token capacity on the `[[Table Card]]` strictly cleaner than card-parking, or does card-parking (with a non-Status or blind-tuck guardrail) create desirable deck-cycling tension?
2. **Timing Window:** Should a Buffer card be spendable **Reveal-First** (after seeing the Stage 3 offer/threat, maximizing tactical value as a breakpoint smoother) or **Pre-Reveal** (as a risk-management bet), or should the timing simply inherit from the host resolution engine?
3. **Primary Deployment Scope:** Should Domain Buffers be designed primarily as **character-build options** (distinctive stances/talents for defensive specialists), a **table-wide optional module**, or **temporary scene prep**?
