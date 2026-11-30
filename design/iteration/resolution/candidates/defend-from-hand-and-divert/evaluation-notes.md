# Evaluation Notes: Defend from Hand + Divert

Working log of bounded set-piece analyses and design takeaways for [Defend from Hand + Divert](README.md).

## Shared Test Baseline

- **Starting Hands:** 4 cards in hand for bounded set-piece combat tests (mirroring current table playtesting without Vigilance overhead).
- **Card Math Anchor:** Starting PC averages from [math-baseline.md](../../../../../data/math-baseline.md) (`~3.0` primary Color, `~2.0` off-Color, `+1` to `+3` flat attack modifiers; `Cost 1` = 2-card stack `~8–9` Strength, `Cost 2` = 3-card stack `~11–14` Strength).
- **Resolve Step Timing:** Full Action Stacks are revealed simultaneously (exact incoming `Strength`, `Color`, and `Divert:` number are public) before walking `Divert:` low → high (`0 → 100`, higher decides later). Remaining hand cards stay hidden (card count is visible).
- **Divert Spend:** Diverted stack cards contribute 100% raw Color value at `0 Impact`, combine freely with hand cards, and are expended in Cleanup whether used or not. Unthreatened actors auto-commit.
- **Unarmored Severity Baseline:** `1` Minor · `2` Moderate · `3` Severe · `4+` Catastrophic.

---

## Set Piece 1: 1v1 Unarmored Duel (Off-Color & Same-Color)

### Key Findings

1. **Attacker Advantage Drives Tempo (Not a Heavy Divert Penalty):**
   - Comparing `Pass` vs. `Divert` against a `Cost 1` attack (`{Red} 9`) at 4-card hands shows a **net Divert cost of `0` cards** in typical hands (both off-Color and same-Color).
   - The resulting 1–2 card hand lead for the attacker comes from **Attacker Advantage** (printed `+1/+2` modifier + choosing their strong Color), which usefully drives fights forward.
   - Diverting only costs `1–2` extra cards over Passing when the diverter over-commits a larger stack (`Cost 2` into a small poke) or locks poor off-Color cards into their diverted stack on a Color-skewed hand (`R4, R4, R1, R1`).
2. **Probing `Cost 1` Attacks Weakly Dominate `Pass` _(Watch Item)_:**
   - Because diverting a fast `Cost 1` attack costs `~0` extra cards over Passing at 4 cards, throwing a divertable `Cost 1` probe is almost always at least as safe as Passing (and punishes an opponent's `Pass`).
   - **Design Assessment:** Acceptable—and even desirable—from a HEMA/boffer realism lens (fighters constantly throw probing motions rather than standing passively), though worth keeping an eye on as `Divert` tempo costs and `Pass` niches are refined.
3. **3-Card Stack (`Cost 2`) Brutality Against Unarmored Targets:**
   - A 3-card `Power Attack` (`Cost 2`, `{Red} 14`, `Divert: 50`) leaks `6–7 {Red}` (`3–4` flips = `Severe`/`Catastrophic`) on Round 1 against an off-Color unarmored defender (`R7–8` across 4 cards) even if they Pass or Divert with their entire hand, unless they hold a dedicated cross-Color `Defend` card (`Parry`).
   - Against a same-Color unarmored defender (`R12` across 4 cards), it leaks only `2 {Red}` (`1` flip = `Minor`).
   - **Design Assessment:** Acceptable and grounded—entering melee combat unarmored without defensive skills/cards _should_ be brutally punished by a committed heavy strike.
4. **`Cost 3` (4-Card Stack) Constraint:**
   - On a 4-card hand, committing all 4 cards leaves `0` visible cards in hand (Empty-Hand Tell), making an unarmored `Cost 3` opener suicidal against any opponent holding a `Cost 1` threat; it naturally functions as a finisher against a depleted (2-card) opponent or from behind armor.

---

## Set Piece 2: Armored Knight (Full Harness) vs. Light Duelist

### Tested Full Harness Curve (Above `1 / 2 / 3 / 4+` Unarmored)

- **Primary (`[Blunt]` / `[Pierce]`):** `1` None · `2–3` Minor · `4–6` Moderate · `7–9` Severe · `10+` Catastrophic (`Burden 2`).
- **`vs. [Cut]`:** `-1 Impact` (voids `1–2` Impact) — or `-2 Impact` (voids `1–3`) — converting remaining harm to `[Blunt]`.
- **`while Prone / Grappled`:** Vulnerable to gap-thrusts (bypassing Full Harness back to unarmored `1 / 2 / 3 / 4+` if using a dagger/gap-seeking strike).

### Key Findings

1. **Armor Cleanly Inverts the `Divert:` Tempo Game (Mundane `[Cut]`):**
   - Against a cutting sword (`{Yellow} 8`), the Knight can safely **refuse to divert** at `Divert: 65`—soaking `4` flips with `0` hand cards for `Minor` `[Blunt]` bruising (or spending 1 card for `None`), keeping hand advantage even if the Duelist holds `Parry` and blocks `{Red} 9` cleanly.
2. **Raw Armor-Piercing / `[Blunt]` Alone Isn't Enough for an Unarmored Duelist:**
   - `[Blunt]` `Cost 1` chips real trauma (`Minor`/`Moderate`), and a `Cost 2` armor-piercing strike hits hard (`Moderate`/`Severe` if shifting severity), **but** an unarmored Duelist committing a `Cost 2` stack only has 1 card in hand and cannot safely trade into the Knight's `Cost 1` `{Red} 9`. Raw AP strikes need either light armor on the attacker, a `Parry`, or an opening.
3. **Anti-Hoarding Counterplay ([Pitfall 3](../../pitfalls.md#pitfall-3-the-hoard-for-the-alpha-strike-trap-lack-of-tactical-solutions-to-heavy-defense)) Works via Posture & Stamina:**
   - **Bespoke Maneuvers (`Trip` / `Grapple`):** Armor's damage table does not protect `[Balance]` rungs. If `Prone / Grappled` opens visor/gap-thrusts to unarmored lethality (rather than merely stripping a `-1` qualifier), the Knight _cannot_ ignore `Trip` and is pulled back into spending hand cards or diverting.
   - **Emergent `Burden 2` Deck Burn:** Soaking 4 flips/round on Full Harness while attacking (`6` cards/round) triggers a Fatigue Cycle (`+4 Fatigue` cards) every 3–4 rounds vs. every ~6 rounds (`+2 Fatigue`) for an unarmored defender—naturally modeling armored exhaustion without extra rules.
4. **`2 / 8 / 12` Scaling Benchmark ([Pitfall 13](../../pitfalls.md#pitfall-13-flat-soak--top-end-collapse-the-2--8--12-curve-failure)):**
   - Shrugs off `Impact 2` (`None` vs. `[Cut]`, `Minor` vs. `[Blunt]`) and survives `Impact 8` from fresh (`Severe`/`Moderate`) while minions/unarmored drop cleanly. Top-end `Catastrophic` sits at `10+` (`11+` vs. `[Cut]`), tunable to `11+`/`12+` if fresh plate should survive an empty-handed `Impact 11` boss blowout.

---

## Set Piece 3: 4v6 Skirmish `Divert:` Order Ergonomics (High-Level)

### Key Findings

1. **Targeting Graphs Stay Deadlock-Free:**
   - Walking `Divert:` low → high imposes a strict one-way order across chains, cycles, dogpiles, and AoEs, preserving causal timing without resolution loops.
2. **Clunkiness Scales Strongly with Encounter Composition:**
   - **Mixed Encounter (4 PCs vs. 4 Non-Divertable Minions/Brutes + 2 Elites):** Drops immediately to **~3–5 active decisions** (mostly decoupled pairs). Crisp at both physical and digital tables.
   - **All-Peer Skirmish (4 PCs vs. 6 Tactical Humans, all with `Divert:`):** Peaks at **~5–7 active decisions** on Round 1 (mini-initiative feel + heavy GM multi-hand poker load), collapsing to **2–4** by Rounds 2–3 as hands thin and foes pass/drop.
   - **Design Assessment:** Acceptable—a 10-combatant all-peer skirmish is already wargame-scale and reasonably expects VTT automation or co-GM support, while keeping mooks/brutes non-divertable (`Relentless` / no `Divert:` footer) cleanly avoids both resolution bloat and GM cognitive load in standard fights.
3. **Table-Discipline Watch Item ("Premature Divert Leak"):**
   - In chains like `Auto-Committed Foe → Fast PC (82) → Slow Elite (55)`, the fast PC must not announce their divert before `55` decides, or the Elite gets free future information. Handled automatically by VTT turn gating; worth a 1-line reminder in the GM Guide for physical tables.

---

## Set Piece 4: 1v2 Dogpile (Knight Unarmored vs. Full Harness)

### Key Findings

1. **Unarmored 1v2 Produces Clean Tactical Splitting (Not Just Instant RNG):**
   - Against 2 peer `Cost 1` attackers (`8 + 8 = 16` total), dumping all 4 cards into Hit 1 and eating Hit 2 raw produces `None + Severe/Catastrophic`, whereas **splitting** the 4-card hand across both blows stabilizes Round 1 into `Minor + Minor` (same-Color) or `Moderate + Moderate` (off-Color) before collapsing on Round 2 under the 2-card vs. 8-card hand deficit.
   - Against 2 fragile minions (`5–6` each, `2+` Catastrophic), an unarmored fighter can commit to kill Minion 1 on Round 1 and split their 2-card reserve (`Minor + Minor` or `Moderate + Moderate`), converting Round 2 into a winnable 1v1.
2. **Full Harness Reproduces Grounded Outnumbered Armor Dynamics:**
   - **vs. 2 Minions (`[Cut]`):** Shrugs off hits (`None`/`Minor`) at `0` hand spend and clears 1/round.
   - **vs. 2 Cutting Peers (`{Yellow} 8 [Cut]` each):** Refuses to divert, eats `Minor + Minor` `[Blunt]` bruising at `0` hand spend while crushing Peer 1 with `Power Attack`, paying a steep **`10–11` card/round deck burn** (`Burden 2` → Fatigue Cycle in 2–3 rounds).
   - **vs. 2 Coordinated Anti-Armor Peers (`Trip`/Grapple + `Mace`/Dagger):** Armor does not protect `[Balance]` rungs; double `Trip`/Grapple overwhelms a 4-card hand (`~8 {Yellow}` vs. `16`), dragging the Knight `Prone` to expose visor/armor gaps while `[Blunt]` chips `Moderate` trauma.
3. **Stage 2 Carries Surprising Survival Agency:**
   - Even in unarmored 1v2, splitting hand defense avoided Round 1 `Catastrophic`, strengthening the case that Stage 2 hand defense + Divert already provides a rich mitigation buffer without requiring an extra Stage 3 Voluntary Outs layer.

---

## Synthesis & Settled Evaluation Conclusions

1. **`Divert` Tempo Cost — Keep 100% Raw Color Value (No Global Tax):**
   - Attacker Advantage already produces the forward-driving 1–2 card tempo swing; diverting organically penalizes over-commitment and Color-skewed hands. Adding a blanket penalty (e.g., discarding the top Action Card) risks re-introducing feel-bad action denial and killing HEMA-style probing motions. Keep commitment risk per-card (`Divert:` numbers, omitting `Divert:`, or rare card-specific penalties).
2. **Stage 3 — Bare Threshold Table (No Voluntary Outs Layer):**
   - **Conceptual Equivalence:** In this engine, **your hand _is_ your poise, footing, positioning, and initiative**. Spending hand cards or diverting to fend off an attack _is_ giving up positional leverage and tempo to stay unharmed—achieving the same thematic function as Stage 3 Voluntary Outs in a far cleaner, abstracted tabletop loop without double-buffering or flowchart bloat.
   - Any rare emergency gear-sacrifice effects (e.g., splintering a shield) belong on specific item cards rather than a global Stage 3 subsystem.
3. **Forgiving `Impact` Tables & Anti-Double-Dip Balancing:**
   - **Heavy Armor** (`Burden 2`, posture/grapple vulnerability) naturally gives defense-averse or younger players a path to ignore hand defense and keep swinging.
   - **Unarmored Stalwart / Berserker PCs & Brute Monsters:** Pair forgiving `Impact` tables with **`Relentless`** (cannot defend from hand / non-divertable attacks—either permanent on a Nature/creature card or toggled via a `Berserker Rage` Stance). Prevents invulnerability double-dipping, eliminates monster stun-lock, cuts GM multi-hand load, and avoids punitive draw penalties.
4. **Armor Scaling Progression (Above `1 / 2 / 3 / 4+` Unarmored):**
   - **Unarmored (`Burden 0`):** `1` Min · `2` Mod · `3` Sev · `4+` Cat
   - **Gambeson (`Burden 0`):** `1–2` Min · `3` Mod · `4–5` Sev · `6+` Cat _(optional: `vs. [Cut] (2+): -1 Impact`)_
   - **Mail Hauberk (`Burden 1`):** `1–2` Min · `3–4` Mod · `5–6` Sev · `7+` Cat · `vs. [Cut]: -1 Impact` → `[Blunt]` _(voids `1` Cut)_
   - **Breastplate & Helm (`Burden 1–2`):** `1–2` Min · `3–5` Mod · `6–7` Sev · `8+` Cat · `vs. [Cut]/[Pierce] (3+): -1 Impact`
   - **Full Harness (`Burden 2`):** `1` None · `2–3` Min · `4–6` Mod · `7–9` Sev · `10+` Cat · `vs. [Cut]: -1` (or `-2`) → `[Blunt]`; `while Prone/Grappled:` gap-thrusts bypass armor.
5. **Minimal Playtest Slice (Next Verification Step When Ready):**
   - **2 Adapted PC Decks (4-card hands):** Red Knight (`Attack` `Divert: 65`, `Power Attack` `Divert: 50`, reckless no-`Divert:` charge, swappable Unarmored/Gambeson/Full Harness) and Yellow Duelist (`Quick Attack` `Divert: 82`, `Precise Strike` `Divert: 68`, `Trip` `[Balance]` `Divert: 78`, `Parry`, `Riposte`).
   - **2 Enemy Profiles:** Goblin Minion (`1` Min · `2+` Cat, non-divertable `Str 5–6`) and Relentless Brute (`Relentless`, no `Divert:`, `1–3 / 4–6 / 7–9 / 10+`, `Str 10–14`).
   - **3 Short Scenarios (~15 min each):** 1v1 Unarmored Duel, 1v1 Full Harness vs. Anti-Armor Duelist, and 2v4 Mixed Skirmish.
