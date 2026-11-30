# Gamemaster's Guide Patch: Defend from Hand + Divert

Patch for `design/rules/gamemaster-guide.md`, updating General Action difficulty calibration, threshold-table negotiation, NPC/monster archetypes, and Crisis Time `Divert:` resolution for **Defend from Hand + Divert**.

- **Updates / Replaces:** `#### Setting Strength & Color` (difficulty table), `#### Behind the Curtain: The Math of Strength`, `#### Advanced Adjudication: Group Actions & Coordinated Retreats` (note), `#### Designing Mooks & Minions`, `#### Managing Simultaneous Resolution`, and `#### NPC Decision-Making`.

---

## Replaces Difficulty Table & `#### Behind the Curtain: The Math of Strength` (under `### 1.1. Adjudicating Actions`)

### Calibrating General Action `Strength`

Because a character can lift up to 4 cards from [[Vigilance]] at `0` [[Impact]], **4 cards represent the baseline "expectation of success" window** for a trained character (typically `~10–14` [[Strength]] in a starting character's solid Color, averaging ~3 per card). Complications enter when a task overflows that window into deck flips.

| [[Strength]] | Difficulty         | Expected Flow (Starting Character, Avg ~3/Card)                                                                     |
| :----------- | :----------------- | :------------------------------------------------------------------------------------------------------------------ |
| **5–10**     | **Routine**        | Cleared cleanly with 2–3 lifted cards (`0` [[Impact]]); consider saying "yes" unless stamina attrition matters.     |
| **12–16**    | **Challenging**    | Sits at the edge of a 4-card lift; succeeds cleanly on a strong hand or spills into 1–2 flips (`Minor`/`Moderate`). |
| **18–22**    | **Difficult**      | Routinely overflows a 4-card lift by 2–3 flips unless the character brings a skill card, tools, or preparation.     |
| **25–35**    | **Very Difficult** | Demands a specialist's high-Color deck, a Readied Action Stack, preparation, or accepting severe fallout.           |
| **40+**      | **Legendary**      | Requires group effort, major leverage, or higher-tier decks.                                                        |

#### Behind the Curtain: The Math of `Strength`

$$\text{Target Strength} \approx (\text{Avg. Card Value}) \times \big(4 + \text{Desired Overflow Flips}\big)$$

- **Baseline Window (`4` cards):** Models clean competence paid in stamina.
- **Desired Overflow Flips:** Each flip past the lifted hand adds `1` [[Impact]] on the task's [[Threshold Table]].
- **Off-Color Tasks:** Because off-Color cards average much lower (often `1–2`), the same `Strength` naturally overflows much harder for an untrained character—protecting archetype niches without extra penalty rules.

### Setting & Negotiating the Task's Threshold Table

The unmitigated default curve is **`1` Minor · `2` Moderate · `3` Severe · `4+` Catastrophic**. For non-combat tasks, more forgiving curves come from **situation, equipment, skills, and ad-hoc negotiation**—rewarding players who describe robust, careful approaches (_"I'm tied off on a belay rope—can I get `1–2 / 3–4 / 5–6 / 7+`?"_ or _"It's an untrapped wooden chest, can we cap fallout at Minor?"_):

| Curve Preset           | Threshold Table                                                 | Typical Narrative Context                                                    |
| :--------------------- | :-------------------------------------------------------------- | :--------------------------------------------------------------------------- |
| **Exposed / Lethal**   | `1` Minor · `2` Moderate · `3` Severe · `4+` Catastrophic       | Free-soloing a sheer cliff, disarming a hair-trigger trap, hostile ambush.   |
| **Mitigated / Robust** | `1–2` Minor · `3–4` Moderate · `5–6` Severe · `7+` Catastrophic | Belayed climb, standard lockpicking, guarded negotiation with a fallback.    |
| **Safe / Low-Stakes**  | `1` None · `2–3` Minor · `4–5` Moderate · `6+` Severe           | Unhurried research, routine craftwork, low-stakes persuasion (often capped). |

- **Non-Lethal `Catastrophic` Semantics:** On non-lethal tasks, reaching `Catastrophic` means **the attempt is blown / hard failure / kicked out of the scene**, never physical incapacitation.
- **Breaking Off & Retries ("Take 20"):** If a player inspects their lifted hand and breaks off the attempt at `0` [[Impact]], they still expend those cards and advance narrative time or shift the situation. When there is genuinely no time pressure, retrying until they draw a strong hand functions as an organic "Take 20" paid in real Fatigue Cycles.

---

## Note on `#### Advanced Adjudication: Group Actions & Coordinated Retreats`

> [!NOTE]
> **`[OPEN QUESTION]` Group Actions & Helping Scaling:** Pending playtesting, GMs may adjudicate cooperative General Actions according to the fiction—for example: (a) all participants lift from [[Vigilance]] and pool values against a scaled-up target [[Strength]], (b) helpers contribute 1 lifted card each to a leader's attempt while only the leader flips, (c) everyone flips on shared labor tasks, or (d) a spotter/assistant stretches the leader's [[Threshold Table]] rather than adding raw [[Strength]].

---

## Replaces `#### Designing Mooks & Minions` (under `### 1.2. Managing NPCs & Antagonists`)

Use [[Threshold Table]] curves and traits—not special-case combat rules—to differentiate enemy roles:

- **Fragile Minions (e.g., Goblin):** Compressed table such as **`1` Minor · `2+` Catastrophic**. Minions rarely hold defensive reserves; a single penetrating blow that leaks 2 flips removes them cleanly.
- **Brutes & Mindless Monsters (e.g., Troll, Golem, Undead):** Pair a **forgiving [[Threshold Table]]** (e.g., `1–3` Minor · `4–6` Moderate · `7–9` Severe · `10+` Catastrophic) with **`Relentless`** (cannot defend from hand) and/or non-divertable attacks (no `Divert:` footer). These foes soak flips and keep swinging, preventing monster stun-lock and forcing PCs to respect incoming heavy trades.
- **Skilled Duelists & Elites:** Standard or armored threshold tables paired with high `Divert:` numbers and visible hand reserves, engaging PCs directly in the hidden-hand Commit-or-Divert bluffing game.

---

## Updates `#### Managing Simultaneous Resolution` & `#### NPC Decision-Making` (under `### 2.2. Running Crisis Time`)

### Running the `Divert:` Order Cleanly

After simultaneous reveal in the Resolve Step, keep multi-actor resolution crisp:

1. **Skip Unthreatened Actors:** Anyone not targeted by an incoming threat commits automatically—do not call their `Divert:` number.
2. **Resolve Disconnected Pairs in Parallel:** Separate 1v1 or localized skirmishes can walk up their own `Divert:` numbers simultaneously.
3. **Walk Low → High:** Call the lowest remaining `Divert:` number among threatened actors (`45 → 70 → 82 → Hit`). Each actor decides immediately to **Commit** or **Divert** into defense.
4. **Rare Ties (Mexican Standoffs):** When two threatened actors share the exact same `Divert:` number, have both secretly choose Commit or Divert (e.g., hidden token or VTT click) and reveal simultaneously.

### NPC Decision-Making with Active Defense & Divert

- **Mindless / Aggressive Foes:** Play attacks without `Divert:` footers (or refuse to divert) and rely on forgiving threshold tables or numbers to pressure PCs into burning their hands defensively.
- **Cunning / Disciplined Foes:** Keep 1–2 cards in hand as a visible threat. With a higher `Divert:` number than a PC, a cunning foe can wait for the PC to commit first—diverting safely when holding off-Color cards, or committing to punish an empty-handed PC with impunity.
