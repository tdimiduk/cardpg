# Design Sketch: VTT Tactical Movement Module

## Purpose

Sketch a VTT-oriented continuous tactical movement module for **Crisis Time** (`MapModeGrid` / continuous canvas) where small combat footwork happens freely with any action, printed cards carry integrated movement maneuvers, and covering larger ground requires a dedicated **Move** action fueled by card spend.

Grounded in the ~2-second round calibration ([Crisis Round Duration and Phrase Cadence Brief](crisis-round-duration-and-phrase-cadence-brief.md)) and empirical locomotion/lunge kinematics ([Combat Spacing and Reach](../research/extractions/combat-spacing-and-reach.md), [Movement Interception and Kinematics](../research/extractions/movement-interception-and-kinematics.md)).

---

## 1. Physical Calibration (~2-Second Phrase)

In a ~2-second Crisis Round, human locomotion naturally stratifies into three regimes:

| Locomotion Regime               | Empirical Basis (~2 s Window)                                                         | Proposed Game Abstraction                                                   |
| :------------------------------ | :------------------------------------------------------------------------------------ | :-------------------------------------------------------------------------- |
| **Combat Footwork & Lunge**     | Step-and-lunge dynamic reach expansion is **0.8–1.0 m** beyond static reach           | **Free Step (~1 m)** (+ pivot) included with any declared Action or Pass    |
| **Committed Technique / Rush**  | Passing steps, traverses (_Passar fora de strada_), or short explosive bursts (2–4 m) | **Card-Granted Movement** printed directly on Attack / Action / Stance      |
| **Dedicated Jog / Full Sprint** | Tactical jog (`2.5–4.0 m/s` → **5–8 m**); sprint (`6.5–7.5 m/s` → **12–15 m** linear) | **Declared `Move` Action** with base distance + extra meters per card spent |

---

## 2. Three Tiers of Movement in the Plan Step

During the **Plan Step**, spatial intent is plotted alongside card commitment:

### A. Baseline Free Step (~1 m + Turn)

- Every participant may move up to **1 meter** (and adjust facing, if facing is enabled) for free as part of **any** declared Action Stack or **Pass**.
- _Purpose:_ Models natural measure adjustments, gathering steps, and lunges so engaged combatants do not burn actions on micro-positioning.

### B. Card-Integrated Movement

- Specific `Attack`, `Action`, or `Stance` cards include movement as part of their rules text:
  - _Offensive gap-closers:_ e.g., _"Move up to 3 m in a straight line and Attack..."_
  - _Defensive / Skirmish footwork:_ e.g., _"Sidestep up to 2 m..."_ or _"Withdraw 2 m after defending."_
- Keeps signature martial footwork on modular cards rather than bloating universal movement rules.

### C. Declared `Move` Action (Full-Round Locomotion)

- Instead of declaring an Attack/Action Stack or Passing, a participant declares a **`Move` Action** as their primary play for the round to reposition across the battlefield:
  - **Base Move (0 cards spent):** Moderate tactical reposition (e.g., **4 m** tactical jog with flexible turning).
  - **Sprint Boost (Card Spend):** Spend additional cards from hand during the Plan Step to extend distance.
    - _Candidate Scaling A (Flat per Card):_ `+2 m` or `+3 m` per card spent (simple, predictable VTT circle radius).
    - _Candidate Scaling B (Color-Summed):_ Base move + `{Yellow}` (agility/speed) or `{Red}` (explosive drive) sum of spent cards.
- **Natural Armor & Burden Coupling:** Because spending cards on `Move` drains hand/deck faster, a sprinting fighter in heavy armor triggers their [[Fatigue Cycle]] sooner—automatically adding `2 + Burden` [[Fatigue]] cards without needing separate armored speed-penalty tables (aligning with Askew et al. 2012 metabolic cost findings).

---

## 3. Key VTT & Simultaneous-Resolution Design Questions

### 1. Target-Relative vs. Ground-Point Movement (Solving Simultaneous Whiffs)

- If Attacker A plots a `1 m` step to `(x, y)` to strike Target B, and Target B simultaneously takes their `1 m` step backward, pure ground-coordinate plotting causes frustrating misses in simultaneous VTT play.
- **Candidate VTT UX:** Allow melee attackers to **anchor movement to a target** (_"Close up to my movement allowance toward Target B"_) rather than a static floor coordinate. If Target B stays within `Attacker Move + Weapon Reach` after both vectors resolve, the attack connects; if Target B spent a full `Move` action to sprint clear of that envelope, Target B cleanly outruns the swing.

### 2. High-Speed Turning & Facing (Optional Layer)

- Empirical kinematics ([Movement Interception and Kinematics](../research/extractions/movement-interception-and-kinematics.md)) show that at a tactical jog ($\le 3.5\text{ m/s}$), turning radius is tight ($r_{\min} \approx 1.0\text{–}1.6\text{ m}$), whereas at sprint speeds ($7.5\text{ m/s}$), centripetal friction locks runners into wide arcs ($r_{\min} \approx 5.7\text{ m}$).
- If VTT facing is included:
  - **1 m Free Step / Base Jog:** Free facing orientation at end of step.
  - **Card-Boosted Sprint:** Straight-line or narrow-cone commitment, locking final facing along the sprint vector and leaving flanks/back exposed.

### 3. Interception, Collision, and Disengaging

- Cross-reference [Movement, Area Control, and Reach Priority Brief](movement-area-control-and-reach-priority-brief.md):
  - **No Free Attacks of Opportunity:** Defenders must proactively declare an attack, `Intercept`, or braced stance in the Plan Step rather than getting free reactive swings when someone runs past.
  - **Disengaging from Close Measure:** Turning to sprint away (`Move` action) while an adjacent opponent declares a melee `Attack` risks catching their blow in the back unless covered by a `Shove`, `Beat`, or `Divert`-capable defensive maneuver (or surviving the parting attack during Resolve before separation completes).

### 4. `Divert` Interaction with `Move`

- Can a declared `Move` action be **Diverted** if an unexpected ranged attack or intercepting rusher threatens you on Reveal, or does sprinting commit your posture (no `Divert`, forcing defense purely from remaining unspent hand cards)? Making all-out sprinting non-divertible naturally models the vulnerability of running flat-out under fire.
