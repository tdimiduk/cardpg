# Combat Voluntary Outs: Impairment & Clearing-Effort Calibration

> **Status:** Exploratory Calibration (Pre-Impact Mapping)
>
> **Purpose:** Rate combat sacrifices on two independent `1–10` scales—**Impairment While Active** and **Clearing Effort / Time**—to establish relative heaviness, identify clean escalation ladders, and separate healthy tactical variance from exploit vectors before assigning concrete Impact absorption values.
>
> **Related Documents:**
>
> - [sacrifice-landscape.md](sacrifice-landscape.md) — Rules-free brainstorm of combat and non-combat sacrifices
> - [README.md](README.md) — Core Voluntary Outs candidate
> - [ready-loadout-outs.md](ready-loadout-outs.md) — Prototype active shields and Ready Loadout Outs
> - [consequences.yaml](../resilience-and-tag-escalation/consequences.yaml) — Reference templating for Action, Card-expend, and multi-round tucking/Burden recovery
> - [option-generation-and-bailout-bandwidth.md](../../../../research/synthesis/option-generation-and-bailout-bandwidth.md) — Empirical grounding for the 2–3 option ceiling and orthogonal concession channels
> - [armor-protection-and-combat-dynamics.md](../../../../research/synthesis/armor-protection-and-combat-dynamics.md) — Empirical grounding for shields, armor voids, and armored grappling/throws

---

## 1. Rating Scales (1–10)

### Impairment While Active (`1–10`, or `0` for purely logistical loss)

_How much does this hurt, restrict, or expose you while it remains in effect?_

|  Score   | Band                     | Meaning                                                                                                                                    |
| :------: | :----------------------- | :----------------------------------------------------------------------------------------------------------------------------------------- |
|  **0**   | **No Combat Friction**   | Purely logistical/strategic cost; does not impair fighting (and may even reduce Burden).                                                   |
| **1–2**  | **Slight Friction**      | Mildly awkward or minor lost ground; you can still fight nearly normally.                                                                  |
| **3–4**  | **Tactical Handicap**    | Clear restriction or opening (poor footing, defensive-only beat, narrowed focus, degraded gear, strained muscle).                          |
| **5–6**  | **Serious Compromise**   | Major vulnerability or loss of capability (cornered, tied in a clinch, blinded/helm askew, lost helm/gauntlet, dropped light in darkness). |
| **7–8**  | **Severe Vulnerability** | Acute danger or drastic impairment (prone under active opposition, shattered shield, unarmed with no backup, alerted reinforcements).      |
| **9–10** | **Fight-Defining**       | Removes you from the fight or forfeits the encounter outright (fleeing, yielding/captive).                                                 |

### Clearing Effort / Time (`1–10`)

_How much time, action economy, or out-of-combat recovery does it take to undo?_

|  Score   | Band                              | Meaning                                                                                                                                         |
| :------: | :-------------------------------- | :---------------------------------------------------------------------------------------------------------------------------------------------- |
| **1–2**  | **Quick Beat (~1–3 s)**           | Clears with a trivial reset or a single unpressured Action.                                                                                     |
| **3–4**  | **Committed Effort (~3–6 s)**     | Requires an Action _plus_ effort/cards, drawing a backup, or a deliberate maneuver.                                                             |
| **5–6**  | **Multi-Beat Struggle (~6–15 s)** | Takes multiple rounds or sustained leverage, vulnerable to interruption (standing up in armor, breaking a clinch, retrieving a dropped weapon). |
| **7–8**  | **Post-Fight / Scene-Long**       | Sticks for the rest of the fight; cleared with rest, field care, or camp repair afterward.                                                      |
| **9–10** | **Permanent / Strategic**         | Irreversible or campaign-level loss (shattered gear, escaped objective, alerted reinforcements, surrender).                                     |

---

## 2. Combat Sacrifice Calibration Table

> **Source Types:** `Situational` (available to almost any fighter in the moment), `Loadout` (requires specific carried/equipped gear), `Scene` (depends on allies, terrain, darkness, or objectives—unavailable as a dead draw if the stake is absent).

### A. Ground, Posture & Geometry (Spatial)

| Sacrifice                                                    | Source              | Impairment | Clearing | Notes & Situational Variance                                                                                                                                                     |
| :----------------------------------------------------------- | :------------------ | :--------: | :------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Yield Ground** _(step back / cede space)_                  | Situational         |     2      |    1     | Trivial single step back; escalates into _Cornered_ once room runs out.                                                                                                          |
| **Lose Footing / Off-Balance**                               | Situational         |     3      |    2     | Awkward stance, hard to plant for a clean strike or defense; clears with a quick reset beat.                                                                                     |
| **Momentary Flinch / Turn Away**                             | Situational         |     3      |    1     | Brief break in eye contact or posture; snaps back almost immediately.                                                                                                            |
| **Crowd In / Give Up Reach**                                 | Situational         |     3      |    3     | Crashing inside a long weapon's arc trades reach for cramped measure; takes deliberate footwork to disengage.                                                                    |
| **Driven Into Bad Terrain / Cornered**                       | Situational / Scene |     5      |    5     | Blocks further _Yield Ground_; escaping requires fighting out of the pocket or pushing past the foe.                                                                             |
| **Abandon High Ground / Bail from Saddle**                   | Scene / Loadout     |     5      |    6     | Giving up stairs, a parapet, cover, or a mount; hard to reclaim mid-fight.                                                                                                       |
| **Throw Yourself Prone** _(controlled fall / dive / sprawl)_ | Situational         |    7–8     |   5–6    | High vulnerability on the ground against standing armed foes. Scales sharply with `Burden`: dangerous unarmored (`7 / 4–5`), near-lethal kill-zone in heavy harness (`8 / 6–7`). |

### B. Tempo, Initiative & Control (Temporal / Tactical)

| Sacrifice                                                   | Source      | Impairment | Clearing | Notes & Situational Variance                                                                                                                                                        |
| :---------------------------------------------------------- | :---------- | :--------: | :------: | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Lose Tempo / Shell Up** _(cede initiative / lose rhythm)_ | Situational |     3      |   1–2    | Drop offensive threat or lose momentum for a beat; clears once you take a beat to re-establish guard. _(Can also cover aborting a held wind-up if multi-beat actions are in play.)_ |
| **Accept a Clinch / Weapon Bind**                           | Situational |     5      |    5     | Stops a heavy swing at the cost of a grinding close-quarters lock; takes sustained struggle to break. Bargain for armored grapplers, nightmare for light skirmishers.               |

### C. Weapons, Shields, Armor & Carried Load (Material)

| Sacrifice                                                             | Source                | Impairment |  Clearing  | Notes & Situational Variance                                                                                                                                                           |
| :-------------------------------------------------------------------- | :-------------------- | :--------: | :--------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Ditch Carried Load** _(drop pack / supplies)_                       | Loadout               |     0      |     8      | Zero combat impairment (may reduce `Burden`). Cost is purely logistical—only meaningful if the load is actually lost, scattered, or left behind in retreat.                            |
| **Weapon Knocked Wide / Tangled**                                     | Loadout               |     4      |     3      | Weapon is out of line or snagged on a shield/cloak; takes a committed beat to wrench free and re-ready.                                                                                |
| **Splinter / Dent Shield** _(bad rim catch)_                          | Loadout               |     3      |     7      | Shield stays usable in a degraded state (step-function wear); requires post-fight repair.                                                                                              |
| **Tear Armor Strap**                                                  | Loadout               |     3      |     7      | Shifting piece or minor localized gap for the rest of the fight; fixed after combat.                                                                                                   |
| **Improvised Parry** _(ruin scabbard / lantern / tool / notch blade)_ | Loadout               |     3      |     8      | Degrades or ruins a secondary item or weapon edge; requires post-fight replacement.                                                                                                    |
| **Dent / Jam Armor Plate**                                            | Loadout               |     4      |     8      | Heavy blunt impact restricts joint range of motion or degrades passive armor protection for the rest of the fight; requires smithing/repair.                                           |
| **Drop / Abandon Weapon**                                             | Loadout               | 4 _(or 7)_ | 3 _(or 6)_ | Highly loadout-dependent: with a sidearm/dagger or grappling parity, it's a beat to draw/transition (`4 / 3`). If it leaves you genuinely unarmed under pressure, it jumps to `7 / 6`. |
| **Jettison Shield**                                                   | Loadout               |     5      |     5      | Voluntarily ditching a hooked or encumbering shield to escape a bind; retrievable mid-fight with effort or after the fight (unlike _Shatter_).                                         |
| **Helm Knocked Askew / Compromised Vision**                           | Situational / Loadout |    5–6     |    2–3     | Twisted helm, slammed visor, or blood/mud in eyes—severe immediate blindness/tunnel vision, but clears quickly with a free hand.                                                       |
| **Lose Helm or Gauntlet**                                             | Loadout               |     6      |     7      | Exposes critical voids (skull/face or hands/half-swording grip) for the rest of the fight.                                                                                             |
| **Drop Light Source** _(in darkness)_                                 | Scene / Loadout       |    6–7     |    4–5     | Distinct from dropping a pack: plunges you (or the room) into darkness until recovered or relit.                                                                                       |
| **Shatter Shield** _(final sacrifice)_                                | Loadout               |     7      |     9      | Permanently destroys the shield, stripping both active deflection and its Ready Out for the rest of the fight and beyond.                                                              |

### D. Breath, Composure & Somatic Wear (Somatic)

| Sacrifice                                                      | Source      | Impairment | Clearing | Notes & Situational Variance                                                                                                                                                |
| :------------------------------------------------------------- | :---------- | :--------: | :------: | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Shallow Nick / Bruise**                                      | Situational |     2      |    7     | Stinging surface cut or painful bruise; minimal tactical friction now, lingers as minor wear after the fight.                                                               |
| **Rattled / Shaken** _(clench through shock / lose composure)_ | Situational |     4      |    3     | Momentary stun, ringing ears, or rattled nerve/tunnel vision; takes a committed beat to shake clear.                                                                        |
| **Burn Breath / Redline Effort** _(winded)_                    | Situational |     4      |    5     | Gasping and heavy-limbed; lingers across beats until you catch a breath (natural hook into Fatigue, scaled by `Burden`).                                                    |
| **Strained / Pulled Muscle** _(tweaked ankle / shoulder)_      | Situational |     4      |    7     | Persistent slow-burn somatic tax for the rest of the fight; clears with rest/recovery afterward.                                                                            |
| **Sacrifice Off-Hand / Dead Arm** _(Desperate Out)_            | Situational |     6      |    7     | Borderline Threshold Table injury—offering a forearm/shoulder to eat a crippling blow to save vitals. Reserved for rare emergency/desperate outs rather than routine menus. |

### E. Allies, Objectives & Surroundings (External / Stakes)

| Sacrifice                                                            | Source      | Impairment | Clearing | Notes & Situational Variance                                                                          |
| :------------------------------------------------------------------- | :---------- | :--------: | :------: | :---------------------------------------------------------------------------------------------------- |
| **Smash Cover / Make a Mess**                                        | Scene       |    3–4     |    8     | Destroys nearby cover or ruins the immediate environment for the rest of the fight.                   |
| **Break Formation / Give Way** _(expose ally / let foe slip past)_   | Scene       |     6      |    6     | Leaves a teammate taking heat or lets an enemy past your choke point; hard to re-form under pressure. |
| **Surrender an Objective** _(drop MacGuffin / lose gate or captive)_ | Scene       |     5      |    8     | Hands the enemy a major scene goal that is very hard to claw back.                                    |
| **Alert Reinforcements**                                             | Scene       |    7–8     |    9     | Permanent encounter-level escalation (noise, dropped alarm, fleeing scout).                           |
| **Break Off / Flee**                                                 | Situational |    8–9     |    8     | Exits the current fight entirely to avoid death or maiming, while remaining free.                     |
| **Yield / Surrender**                                                | Situational |     10     |    10    | Captivity, ransom, or total campaign-level capitulation.                                              |

---

## 3. Four Distinct Cost Shapes

Plotting Impairment against Clearing Effort reveals four genuinely different roles:

1. **Quick Resets** _(Imp `2–4`, Clear `1–3`)_
   - _Examples:_ Yield Ground, Off-Balance, Momentary Flinch, Lose Tempo / Shell Up, Weapon Knocked Wide, Rattled / Shaken, Helm Knocked Askew _(high spike Imp `5–6` / Clear `2–3`)_.
   - _Role:_ Bread-and-butter tempo trades—cost your next Action (or leave a sharp 1-beat opening) in exchange for small Impact absorption.
2. **Deep Tactical Holes** _(Imp `5–8`, Clear `5–6`)_
   - _Examples:_ Throw Yourself Prone, Cornered, Accept a Clinch, Abandon High Ground, Drop Weapon _(if unarmed)_, Jettison Shield, Drop Light Source, Burn Breath / Winded.
   - _Role:_ Heavy situational bailouts. You stay whole, but you buy a serious multi-beat problem that takes sustained, interruptible effort to climb out of.
3. **Slow-Burn / Gear-Wear Taxes** _(Imp `0–6`, Clear `7–8`)_
   - _Examples:_ Splinter Shield, Tear Armor Strap, Dent Armor Plate, Improvised Parry, Lose Helm/Gauntlet, Shallow Nick/Bruise, Strained Muscle, Ditch Carried Load.
   - _Role:_ Erode kit, body, or expedition supplies across the fight/journey rather than immediately incapacitating you.
4. **Encounter-Shifting / Desperate Outs** _(Imp `6–10`, Clear `6–10`)_
   - _Examples:_ Shatter Shield, Sacrifice Off-Hand, Break Formation, Surrender Objective, Alert Reinforcements, Break Off / Flee, Yield / Surrender.
   - _Role:_ High-stakes emergency valves that reshape or end the encounter.

---

## 4. Natural Escalation Ladders & Auto-Escalation

Several sacrifices form clean two-step funnels where the heavier condition strictly subsumes the lighter one:

- **Spatial Retreat:** `Yield Ground` → `Cornered / Bad Terrain`
- **Posture / Balance:** `Off-Balance` → `Throw Yourself Prone`
- **Weapon Control:** `Weapon Knocked Wide` → `Drop Weapon`
- **Measure / Engagement:** `Crowd In` → `Accept a Clinch`
- **Armor Integrity:** `Tear Armor Strap` → `Lose Helm or Gauntlet`

_(Step-function shield degradation—`Splinter Shield` → `Shatter Shield`—is sequential spend rather than delta-escalation: each step pays its full cost and absorbs its full value.)_

### Preserving Cognitive Bandwidth on Escalating Cards

Presenting _both_ tiers simultaneously as two separate choices on each Situational card silently expands a 2–4 card menu into 5–6+ options plus delta subtraction, exceeding the 2–3 option ceiling in [option-generation-and-bailout-bandwidth.md](../../../../research/synthesis/option-generation-and-bailout-bandwidth.md).

A cleaner pattern for escalating outs is **auto-escalating single-option cards**:

- Each card presents **one** active offer based on your current tableau state—e.g., _"Take `Off-Balance` (light). If already `Off-Balance`, escalate to `Prone` (delta) instead."_
- Once at the top rung (`Prone`), the card becomes a standard **tableau-blocked dead draw**.
- This preserves zero-clutter scanning while turning a 1-step dead draw into a controlled 2-step funnel (which simply needs to be budgeted for in overall fight pacing).

---

## 5. Situational Variance vs. Exploit Guardrails

Not every out needs identical value in every situation—variance is part of the tactical puzzle (_"how much do I care about this specific sacrifice right now?"_)—but it helps to separate **healthy variance** from **degenerate cheese**:

- **Healthy Tactical Variance (Lean Into):**
  - `Yield Ground` and `Crowd In` shifting value based on weapon reach and terrain.
  - `Throw Yourself Prone` and `Burn Breath / Winded` hurting much more at high `Burden`.
  - `Accept a Clinch` favoring armored grapplers over light skirmishers.
- **Exploit Vectors to Guard Against When Pricing Impact:**
  - **Post-Fight Pack Pickup (`Ditch Carried Load`):** Dropping a pack in a skirmish you win and picking it up 30 seconds later is a `[0/0]` free buff. Only grant meaningful Impact absorption if the load is actually ruined, scattered, or abandoned in retreat.
  - **Golf Bag of Backup Daggers & Junk Lanterns (`Drop Weapon`, `Improvised Parry`):** Gate gear-sacrifice outs behind the `1–2` Ready Loadout slot cap so throwaway items compete with shields/stances, and price `Drop Weapon` around the common case (with backup) unless it leaves the fighter genuinely unarmed.
  - **No-Stakes Scene Outs (`Break Formation`, `Surrender Objective`, `Alert Reinforcements`, `Drop Light Source`):** Must be dead draws (unavailable) whenever the fictional stake is not actively present in the scene.
