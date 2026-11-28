# Candidate Seed: `[[Table Card]]` Domain Buffers (Orthogonal Module / Character Option)

> **Status:** Orthogonal Exploration Seed (Not a standalone Stage 3 engine—designed to slot onto almost any Impact-based resolution mechanic as an optional **rules module** or **character option**, requiring zero core-rules presence)
>
> **Related Documents:**
>
> - [open-design-space.md](../open-design-space.md) — Pipeline stages and core tensions
> - [threat-ladder-and-voluntary-outs.md](threat-ladder-and-voluntary-outs.md) — Where this idea originally grew before being split out as an orthogonal layer
> - [resilience-and-tag-escalation/README.md](resilience-and-tag-escalation/README.md) — Alternative Stage 3 candidate where Buffers could also slot in cleanly
> - [consequence-progression-design-space.md](../consequence-progression-design-space.md) — Empirical framing of active compensation buffers above Type II cliffs

---

## 1. Core Pitch

Rather than baking a buffer track into the core resolution rules, **Domain Buffers** can live entirely on modular **`[[Table Card]]`s** (e.g., _Guard / Poise_, _Composure_, _Footing_, _Momentum_). Each Buffer card prints its own Impact-absorption trigger, capacity, and recovery `Action:`.

Because it needs **no core-rules presence** (aligned with the **10x Rule of Core Complexity**), this mechanism is cleanly separable from whichever Stage 3 resolution engine we adopt:

- **As an Optional Rules Module:** Groups that want finer tactical pacing and active recovery loops can deal standard domain Buffer cards to PCs at the start of a scene or campaign.
- **As a Character Option (Talents / Stances / Archetypes):** Even in a lean core game with no universal buffers, specific builds can opt into the extra tracking for tactical depth—e.g., a trained duelist taking a _Guard_ stance card, a courtier holding _Composure_, or a veteran mountaineer holding _Footing_. Players who want simpler turns simply skip buffer-based options.

This turns Buffer management into a clean, opt-in **complexity vs. tactical depth** trade-off rather than mandatory bookkeeping for every table and every character.

---

## 2. How It Slots Into Any Resolution Engine

Whenever Stage 2 produces raw numeric `Impact` ($I$) heading into Stage 3, a character with an active Buffer `[[Table Card]]` matching the threat's domain can spend capacity on that card to reduce $I$ (typically `-1` per pip/slot) before Stage 3 resolves:

- **With [Threat Ladder & Voluntary Outs](threat-ladder-and-voluntary-outs.md):** Provides smooth **`-1` breakpoint padding** when drawn Voluntary Outs leave the defender 1 point short of stepping down a Threat Ladder rung, and acts as an escape hatch against an ugly drawn Sacrifice Menu (under **Reveal-First** timing).
- **With [Resilience & Tag Escalation](resilience-and-tag-escalation/README.md):** Lets a defender shave 1–2 points off $I$ to drop below a `Resilience` threshold or avoid an extra severity draw, trading future action economy (to clear the Buffer) for immediate trauma avoidance.
- **With Non-Combat / Exploration Resolution:** Cleanly separates domains (_Composure_ vs. _Guard_, avoiding Unified Doom) and supports out-of-combat deck cycling / _Presumption of Competence_ when Buffer cards clear easily between scenes.

---

## 3. Known Structural Risks to Solve Before Adopting

Even as an optional module or character option, any Buffer `[[Table Card]]` needs to avoid three structural traps:

1. **Status-Card Parking Exploit:** If a Buffer works by parking _chosen_ flipped Stage 2 cards out of the cycling deck, defenders are strongly incentivized to park `Injury` (`0/0/0`) and `Fatigue` (`1/1/1`) cards and never clear them—thinning deck clutter for free and circumventing `Injury`'s forced-expend rule.
   - _Cleaner Implementations:_
     - **(a) Non-Status cards only** may be parked under a Buffer (`Fatigue`/`Injury` always go to expended).
     - **(b) Blind parking** (tuck face-down from the top of the deck or from shuffled flips, removing card-selection cherry-picking).
     - **(c) Drop card-parking entirely** and track Buffer capacity with simple pips/tokens/slots on the `[[Table Card]]`.
2. **Recovery Tightrope:** Tuning the recovery `Action:` walks a narrow line between **recovery-stasis loops** (if clearing is too expensive, players spend every turn resetting) and **small attacks vanishing harmlessly** (if clearing is too cheap, especially when stacked with passive armor).
3. **Redundancy vs. Core Mitigation:** If the host Stage 3 engine already gives defenders ample softening tools (e.g., 2–3 live Voluntary Outs per hit, or generous `Resilience` soak), a Buffer card must offer a distinct tactical niche (such as `-1` breakpoint smoothing or domain-specific recovery) rather than pure extra sponginess.

---

## 4. Open Design Questions

1. **Tracking Mechanism:** Is pip/token capacity on the `[[Table Card]]` strictly cleaner than card-parking, or does card-parking (with the non-Status or blind-tuck guardrail) create desirable deck-cycling tension?
2. **Timing Window:** Should a Buffer card be spendable **Reveal-First** (after seeing the Stage 3 offer/threat, maximizing tactical value as a breakpoint smoother) or **Pre-Reveal** (as a risk-management bet), or should the timing simply inherit from the host resolution engine?
3. **Deployment Scope:** Does this shine brightest as a **character-build option** (distinctive stances/talents for defensive specialists), a **table-wide optional module**, or **temporary scene prep** (e.g., an _Entrenched_ or _Prepared Position_ Table Card earned before an encounter)?
