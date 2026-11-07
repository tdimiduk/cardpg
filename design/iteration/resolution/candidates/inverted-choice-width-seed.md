---
title: "Candidate Seed: Decoupling or Inverting Defender Choice Width"
doc_type: "iteration"
track: "ludology"
origin: "AI drafted"
epistemic_status:
  confidence: "medium"
  vetted_by_human: false
related_files:
  - "design/iteration/resolution/candidates/resilience-and-tag-escalation/README.md"
  - "design/iteration/resolution/candidates/resilience-and-tag-escalation/evaluation.md"
  - "design/iteration/resolution/candidates/retired/incremental-impact-mechanics.md"
---

# Candidate Seed: Decoupling or Inverting Defender Choice Width

## 1. The Problem Statement: Inverted Choice Width under Overloaded `Resilience`

In the **[Resilience & Tag Escalation Engine](resilience-and-tag-escalation/README.md)**, a single stat (`Resilience`, $R \in \{1 \dots 5\}$) performs three distinct jobs simultaneously:

1. **Soak Threshold & Severity Capacity ($R$):** How many cards must be accumulated before an attack penetrates at all ($\text{Drawn Cards} \ge R$), and how many cards fill each Severity level ($R$ cards per Severity).
2. **Presentation Width ($P = R$):** How many cards the attacker curates in Step 3 (`"I Cut"`), from which the defender chooses 1 to suffer in Step 4 (`"You Choose"`).

While setting $P = R$ is mathematically compact, it creates two structural side effects as armor increases from Unarmored ($R = 2$) to Full Plate ($R = 5$):

### Side Effect A: Inverted Post-Penetration Agency ("Rolling with the Blow")

When an attack _does_ breach defenses, the defender selects 1 consequence out of $P = R$ presented cards:

- An **Unarmored Duelist / Acrobat ($R = 2$)** chooses between only **2 presented cards**.
- A **Knight in Full Harness ($R = 5$)** chooses the least punishing option out of **5 presented cards**.

Narratively and tactically, this is inverted: an unencumbered fighter has high mobility to twist, yield ground, or take a glancing cut rather than a vital blow, whereas an encumbered fighter inside a rigid steel shell is well-protected against penetration ($R = 5$), but when a heavy strike or visor thrust _does_ breach the harness, they have _less_ freedom to dictate where and how the trauma lands.

### Side Effect B: Compound Escalation Wall Against Heavy Armor

Because the defender always picks the lowest-severity card among the $P$ presented cards, forcing a target to suffer a Severity $S$ consequence requires filling **all $P$ presented slots** with cards of Severity $\ge S$:

- **Native Impact Required for Severity $S$:** $R \times (S - 1) + P$. When $P = R$, this equals $R \times S$ (`Impact 10` for Severity 2 against $R = 5$).
- **`Vulnerable:` Promotions Required on a Threshold Hit ($I = R$):** To force Severity 2 on an attack that natively drew $R$ Severity 1 cards, the attacker must trigger **$P$ separate `Vulnerable:` promotions** in a single presentation. When $P = R = 5$, even an armored knight with 3 active conditions on the table cannot be forced into Severity 2 by a 5-Impact strike (`[3x Sev 2, 2x Sev 1]` still leaves 2 Severity 1 outs).

---

## 2. What Must Be Preserved (Invariants from Prior Post-Mortems)

Per [incremental-impact-mechanics.md](retired/incremental-impact-mechanics.md), any attempt to decouple or invert Presentation Width ($P$) from Resilience ($R$) **must not** break the core properties of the `1 Impact = 1 Card` analog state computer:

1. **Preserve `1 Impact = 1 Card Drawn` & Severity Capacity ($R$):** Do not use modulo remainder math ($I \pmod R$) or fixed 2-card draw caps, which cause sawtooth resets and interval collapse.
2. **Preserve the Step 3 Soak Threshold ($\text{Drawn Cards} \ge R$):** Heavy armor must still ignore uncoordinated minor hits ($\text{Drawn Cards} < R$) and survive `Impact 12` from fresh (the `2 / 8 / 12` curve).
3. **Preserve Continuous Incremental Impact:** Extra Impact beyond $R$ must always give the attacker sharper curation leverage over the bottleneck slot(s) or push into higher severities.
4. **Preserve Symmetrical Minion Handling ($R = 1, P = 1$):** Minions must still resolve with zero curation overhead (1 slot = immediate hit).

---

## 3. Three Candidate Seeds for Flipping or Decoupling Choice Width

### Seed A: `Burden` Compresses Presentation Width ($P = R - \text{Burden}$, or Inverse Mobility)

Instead of introducing a brand-new stat, leverage the existing **`Burden`** stat already printed on all heavy armor cards in `equipment.yaml`:

- **Step 2 (Draw Consequences):** Unchanged. Draw 1 card per Impact, filling each Severity up to **Resilience ($R$)** starting at Severity 1, and resolve `Vulnerable:` promotions ($+1$ card at Severity $K+1$).
- **Step 3 (Threshold & Curate):**
  - **Soak Check:** If total drawn cards are fewer than **Resilience ($R$)**, the blow glances off armor with no effect.
  - **Presentation Width ($P$):** Once drawn cards reach $R$, the number of cards the attacker presents is reduced by the defender's **Armor Burden** (e.g., $P = \max(2, R - \text{Burden})$, or an explicit `Agility / Poise` presentation width where Unarmored = $3$, Light Armor = $2\text{–}3$, Heavy Armor = $2$, Minion = $1$).

| Archetype / Gear            | Resilience ($R$) | Burden ($B$) | Presentation Width ($P$) | Impact to Penetrate (Sev 1) |            Native Impact to Force Sev 2 ($R + P$)             | `Vulnerable:` Promotions Needed for Sev 2 at $I = R$ |
| :-------------------------- | :--------------: | :----------: | :----------------------: | :-------------------------: | :-----------------------------------------------------------: | :--------------------------------------------------: |
| **Minion**                  |        1         |      0       |          **1**           |          $I \ge 1$          |                     $1 + 1 = \mathbf{2}$                      |                          1                           |
| **Unarmored + Agile Trait** |        3         |      0       |          **3**           |          $I \ge 3$          |                     $3 + 3 = \mathbf{6}$                      |            3 (High choice width: 1 of 3)             |
| **Unarmored Baseline**      |        2         |      0       |          **2**           |          $I \ge 2$          |                     $2 + 2 = \mathbf{4}$                      |             2 (Standard choice: 1 of 2)              |
| **Light Armor (Gambeson)**  |        3         |      1       |          **2**           |          $I \ge 3$          |                     $3 + 2 = \mathbf{5}$                      |                          2                           |
| **War Armor (Maille)**      |        4         |      2       |          **2**           |          $I \ge 4$          |           $4 + 2 = \mathbf{6}$ (Sev 3 at $8+2=10$)            |                          2                           |
| **Full Harness (Plate)**    |        5         |     2–3      |          **2**           |          $I \ge 5$          | $5 + 2 = \mathbf{7}$ (Sev 3 at $10+2=12$, Sev 4 at $15+2=17$) |                          2                           |

#### Why Seed A is Interesting:

- **Fixes Heavy Armor Tag-Escalation Paralysis:** A Knight in Full Plate ($R = 5, P = 2$) still shrugs off solo hits of $I \le 4$ completely, and each Severity deck still holds $R = 5$ cards (so a fresh knight survives `Impact 12` at Severity 2–3, needing `Impact 17` for a native Severity 4 one-shot). However, once an attacker _does_ reach the $R = 5$ threshold on a compromised knight, **only 2 `Vulnerable:` promotions** (rather than 5!) are needed to fill both presented slots (`[Sev 2, Sev 2]`) and force a Severity 2 consequence.
- **Massive Attacker Curation on Heavy Breach:** When an attack penetrates Full Plate at $I = 5$, the attacker draws 5 Severity 1 cards and curates down to $P = 2$ cards—meaning a blow heavy enough to crack plate gives the attacker sharp targeting leverage, while the encumbered knight only chooses between 2 options.
- **Drawback / Friction:** Requires either a subtraction ($R - \text{Burden}$) in Step 3 or printing two numbers on armor (`Resilience 5 / Choice 2`), sacrificing the "single number does everything" simplicity of pure `Resilience`.

---

### Seed B: "Attacker Presents, Defender Dodges/Vetoes" (Role-Flipped Curation)

What if the reason higher numbers currently favor the defender in Step 4 is the order of operations (`Attacker cuts down to R` $\to$ `Defender picks 1`)?

Consider flipping how `Resilience` and `Mobility / Grace` interact during curation:

1. **Step 2 (Draw Consequences):** Draw 1 card per Impact (filling each Severity up to `Resilience` $R$), plus `+1` card at Severity $K+1$ per exploited `Vulnerable:` condition. If total drawn cards $< R$, the blow glances off.
2. **Step 3 (Defender Evades / Rolls with the Blow):** An unencumbered or evasive defender may **discard/veto up to `Grace` cards** from the drawn pool (as long as at least $R$ cards remain, or vetoing from a fixed presentation).
3. **Step 4 (Attacker Strikes):** Wait—if the attacker makes the _final_ pick of 1 card, any single Severity 2 card in the pool becomes a guaranteed Severity 2 hit unless the defender had enough vetoes to eliminate every Severity 2 card!
   - _Look at that duality:_
     - Under **Attacker Cuts to $P$, Defender Picks 1** ($\min$ over $P$), the defender escapes to the lowest severity unless the attacker has **$\ge P$** high-severity cards.
     - Under **Defender Vetoes $V$ Cards, Attacker Picks 1** ($\max$ after $V$ removals), the attacker lands the highest severity card if they draw **$V + 1$** high-severity cards!
     - If **Veto Count ($V$)** is driven by **Unencumbered Mobility / Evasion** (e.g., Unarmored has $V = 2$ vetoes; Heavy Plate has $V = 1$ veto; Minion has $V = 0$ vetoes), while **Resilience ($R$)** governs the Soak Threshold ($I \ge R$) and per-severity capacity ($R$ cards per severity):
       - An **Unarmored Duelist ($R = 2, V = 2$)** is penetrated easily ($I \ge 2$), but can veto 2 cards before the attacker picks 1—meaning the attacker needs $V + 1 = 3$ high-severity cards (or surplus draws) to force their worst card through the duelist's evasive footwork!
       - A **Knight in Full Plate ($R = 5, V = 1$)** is very hard to penetrate ($I \ge 5$, and each Severity takes 5 Impact to fill natively), but once an attack penetrates their plate, the cumbersome knight only gets **$V = 1$ veto** before the attacker picks 1 card to inflict—meaning just **2** Severity 2 cards (from `Vulnerable:` promotions or $I = 7$) beat the knight's 1 veto and force a Severity 2 trauma!

#### Why Seed B ("Defender Vetoes $V$, Attacker Picks 1") is Worth Studying:

- **Natural Ludonarrative Mapping:**
  - **Armor (`Resilience` $R = 1\text{–}5$):** Governs **Soak Threshold** ($\text{Drawn Cards} \ge R$) and **Severity Capacity** ($R$ cards per Severity). Heavy armor stops blows from penetrating and absorbs massive kinetic energy before reaching higher severity decks.
  - **Mobility / Evasion (`Dodge / Veto` $V = 0\text{–}2$):** Governs **Post-Penetration Agency** (how many drawn consequence cards the defender can shed/veto before the attacker selects the 1 card that lands). Lightly armored fighters roll with blows ($V = 2$); heavily armored knights rely on their shell ($R = 5$) but have limited ability to twist away once a blow breaches the shell ($V = 1$).
- **Eliminates the "5-Card Reading Wall":** Instead of the attacker curating 5 cards out of 7 and then the defender reading 5 cards to pick 1, the defender simply vetoes $V$ ($1\text{–}2$) cards from the drawn set and the attacker picks the 1 card that lands!
- **Drawback / Friction:** Introduces a second parameter ($V$, or derives $V = 3 - \text{Burden}$) and shifts the final 1-card selection from Defender to Attacker (making Defender agency _preventative_ via vetoes rather than _selective_ via final pick).

---

### Seed C: Universal 2-Card Presentation ($P = 2$ Always for Non-Minions)

The simplest possible decoupling is to make **Presentation Width a universal constant ($P = 2$)** for all non-minion characters (Minions remain $R = 1, P = 1$), while **Resilience ($R = 2\text{–}5$)** continues to govern the **Step 3 Soak Threshold** ($\text{Drawn Cards} \ge R$) and **Per-Severity Draw Capacity** ($R$ cards per Severity):

1. **Step 2 (Draw Consequences):** Draw 1 card per Impact, filling each Severity up to `Resilience` ($R$) before drawing from the next, and resolve `Vulnerable:` promotions ($+1$ card at Severity $K+1$).
2. **Step 3 (Curate 2):** If total drawn cards are fewer than `Resilience` ($R$), the blow glances off with no effect. Otherwise, the attacker chooses **2 cards** from the drawn cards to present to the defender (or 1 card if the defender's Resilience is 1).
3. **Step 4 (Suffer 1):** The defender chooses and suffers **1 consequence** from the presented cards.

#### Why Seed C is the Cleanest Minimal Pivot if Heavy Armor Feels Too Stagnant:

- **Zero New Stats:** Still uses only a single stat (`Resilience`).
- **Fixes Both High-Armor Problems Instantly:**
  1. The defender always chooses between **2 presented options** regardless of armor (no 5-card reading wall, and heavy armor no longer gets 5x choice flexibility).
  2. Once an attack reaches a knight's `Resilience 5` threshold, the attacker only needs **2 cards of Severity $\ge 2$** (e.g., 2 exploited `Vulnerable:` conditions, or native `Impact 7`) to present `[Sev 2, Sev 2]` and force a Severity 2 trauma—while a fresh knight still requires `Impact 5` to penetrate, `Impact 7` for Severity 2, `Impact 12` for Severity 3, and `Impact 17` for Severity 4!
- **Trade-Off:** When an unboosted attack hits `Resilience 4–5` right on the threshold ($I = 4$ or $I = 5$), the attacker draws 4 or 5 Severity 1 cards and immediately curates down to the 2 sharpest Severity 1 cards (whereas under $P = R$, an exact-threshold hit of $I = R$ gave the attacker zero surplus curation until $I > R$).
