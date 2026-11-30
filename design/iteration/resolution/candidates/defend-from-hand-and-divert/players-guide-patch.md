# Player's Guide Patch: Defend from Hand + Divert

Patch for `design/rules/players-guide.md`, updating combat defense tactics (`### 3. The "Shields Down" Dilemma & Defensive Buffers`, `### 4. Defensive Readiness`) and replacing `### The Strategy of General Actions` for **Defend from Hand + Divert**.

---

## Replaces `### 3. The "Shields Down" Dilemma & Defensive Buffers` & `### 4. Defensive Readiness`

### 3. The "Shields Down" Dilemma & Hidden-Hand Bluffing

Every card in your hand is live defensive readiness: you can expend any card from hand at 100% of its value in an attacker's [[Color]] for `0` [[Impact]]. Because remaining hands are hidden, **your visible hand size is a constant tactical deterrent**:

- **The Empty-Hand Tell:** If you dump your entire hand into an attack and leave 0 cards behind, opponents with higher `Divert:` numbers can **Commit with impunity**, knowing you cannot soak their blow without diverting your own strike.
- **Holding a Reserve:** Keeping 1–2 cards back in hand forces earlier-deciding opponents to respect the bluff—they do not know whether you hold matching Color values or a `Riposte` card ready to absorb their strike and trade cleanly.
- **Why Higher `Divert:` Numbers Win Tempo:** Because the Resolve Step progresses from low `Divert:` to high (`45 → 82 → Hit`), the fighter with the **higher** `Divert:` number decides _second_:
  - If your hand is weak or off-Color, you can safely **Divert** after seeing your opponent commit.
  - If your hand can soak their blow, you can **Commit** and punish their overextension.
- **Armor & Refusing to Divert:** Unarmored characters face a brutal `1 / 2 / 3 / 4` [[Threshold Table]] where leaking even 2–3 flips causes serious trauma. Heavily armored or stalwart characters with stretched threshold tables can deliberately **refuse to divert**, soaking 2–3 flips on their harness to force ugly trades that lightly armored foes cannot afford.

### 4. Dedicated `Defend` & Counter-Attack Cards

Even though any card in hand can block raw Strength, dedicated [[Defend]] cards (`Parry`, `Riposte`, `Evade`, `Shield Wall`) remain high-leverage tools: they supply printed Strength modifiers, let you defend with an alternate Color (overcoming Color mismatch), or convert a successful defense into immediate counter-pressure.

---

## Replaces `### The Strategy of General Actions`

Outside Crisis Time, every [[General Action]] works like a two-stage bet: **your lifted hand is your baseline pass/fail check, and deck flips are your optional push-your-luck engine.**

### 1. Selective Commitment: Betting Stamina Against Risk

When the GM names a challenge's [[Color]], [[Strength]], and [[Threshold Table]], you choose how many cards ($0$ to your current [[Vigilance]]) to lift **blind** before looking at them:

- **Small Checks (`DC 5–10`):** Lift 1–2 cards rather than flushing your whole Vigilance pool. Every card you lift contributes its full Color value at `0` [[Impact]], and any uncommitted cards stay undisturbed on the table.
- **Hard Checks (`DC 14+`):** Lift 3–4 cards to maximize your `0` [[Impact]] window—or lift a **Readied Card** (tutored during 1 minute of quiet focus) plus its `Cost` in face-down cards to bring a signature skill card and its printed modifier to bear.
- **Casual Attempts (`0` Cards):** Skipping Vigilance and flipping blind only makes sense when your [[Threshold Table]] has a `None` cushion from gear/preparation, or when you are willing to trade a `Minor` setback to save deck stamina.

### 2. Pass, Bail Out, or Push Through

Once you inspect your lifted hand:

1. **Clean Pass:** If your hand meets or exceeds the target [[Strength]], you succeed cleanly with `0` [[Impact]]—only stamina spent.
2. **Bail Out (Pre-Flip Abort):** If your hand comes up painfully short (e.g., clogged with [[Fatigue]] or off-Color cards), you can **abort before flipping** for `0` [[Impact]]. You lose the lifted cards and narrative time, avoiding a disastrous spiral. When you have time and no immediate pressure, bailing out and trying again acts as a fatigue-paid "Take 20."
3. **Push Through (Per-Flip Abort):** If you decide to flip from your deck to close the gap, you retain a default right to **abort after any flip** whenever the fiction lets you break off—stopping early to eat a `Minor` or `Moderate` complication rather than pushing into `Severe` or `Catastrophic`.

### 3. Negotiating Robustness Through the Fiction

The unmitigated baseline (`1 / 2 / 3 / 4`) is intentionally sharp. Before committing cards, describe how your character makes the attempt **robust**—using belay ropes, proper tools, backup plans, or cautious pacing—to earn a stretched [[Threshold Table]] (such as `1–2 / 3–4 / 5–6 / 7+`) or a severity cap from the GM. Good preparation does not always make a hard task effortless, but it keeps a bad flip from turning into disaster.
