# Progression & Scaling Philosophy

This document establishes the design philosophy for character advancement in _caRdPG_: how a competent starting character grows into a seasoned veteran and eventually a master—without degenerating into hit-point bloat or erasing the physical stakes that give the game its weight.

It pairs with [Campaign Dimensions](campaign-dimensions.md) (specifically **Dimension 1: Scale & Power Level**) and draws its empirical floor from [Skill Progression, Expertise Scaling, and Realistic Advancement Ceilings](../research/synthesis/skill-progression-and-expertise-scaling.md). Concrete numeric tables and card-authoring guidance live separately from this document; everything here is expressed in **scale-invariant ratios** so the underlying philosophy holds regardless of the starting integer scale.

---

## 1. The Empirical Floor: Three Grounded Tiers

Real-world human expertise scales **sharply asymmetrically** across domains. Raw biological ceilings move modestly—explosive movement speed (`~1.15×`), sustainable aerobic threshold (`~1.36×`), and biological trauma tolerance (`~1.0×`)—while **precision consistency, perceptual anticipation, stress buffering, and work economy** separate tiers dramatically.

To anchor progression in reality before layering heroic stylization on top, _caRdPG_ benchmarks its grounded baseline across three tiers:

- **Tier 1 (Trained Young Adult / Starting Character):** Competent, fit, and basically trained, with wide execution variance and full vulnerability to combat stress and fatigue.
- **Tier 2 (Grizzled Veteran):** Battle-tested or professionally conditioned; has eliminated most unforced errors, reads threats early, and holds composure under pressure.
- **Tier 3 (World-Elite / Master):** Peak human execution; tightly consistent, highly economical with stamina, and armed with deep tactical repertoire—yet still mortal when caught clean or badly outnumbered.

---

## 2. Two Engines of Character Growth

In _caRdPG_, character advancement operates through two distinct mechanical channels that mirror the empirical split between general physical capacity and specialized expertise:

1. **Raw Card Numbers (Deck Value Distribution):** The numeric Color values printed across a character's 24-card deck govern **general baseline competence**—how effectively a character operates outside their specialized maneuvers, their general defensive resilience, and their baseline stamina throughput.
2. **Specialized Technique & Table Cards:** Newly acquired or upgraded `Attack`, `Defend`, `Approach`, `Action`, and `Passive` cards carry the **high-leverage, domain-specific gains** of mastery: perceptual anticipation, feints and counters, tactical stress resistance, and specialized fatigue economy.

Separating these two channels prevents raw numbers from having to do all the work of progression. A master does not become unstoppable merely because every card prints an enormous number; they become formidable because slightly stronger, far more reliable fundamentals support a sharper toolkit of techniques.

---

## 3. Why Deck Average Value Compounds

In _caRdPG_'s core resolution engine, raising a deck's average Color value by a factor of $k$ does not act like a simple linear damage bonus. Because every actor draws at the same base rate and resolves Challenges by meeting `Strength` from hand or blind flips, a $k\times$ increase in deck average simultaneously multiplies **four** aspects of play:

1. **Offensive Output:** Each card committed to an Attack generates $k\times$ more `Strength`.
2. **Active Defense:** Each card spent from hand blocks $k\times$ more incoming `Strength`.
3. **Stamina Economy:** Fewer cards are needed to clear fixed obstacles or parry equal threats, delaying `Fatigue Cycles`.
4. **"Shields-Down" Durability:** Even when caught completely empty-handed, flipping blindly off the top of the deck absorbs $k\times$ more `Strength` per flip—effectively turning deck average into passive armor or hit points.

Because raw deck values compound across offense, defense, and survivability—and then **stack on top of** upgraded technique cards—a modest multiplier on raw card numbers produces a much larger shift in actual combat dominance.

### The Fatigue Self-Balancing Effect

Default [[card:Fatigue]] cards carry flat `1/1/1` values. As a character's deck average rises, two forces partially offset one another:

- **Slower Accumulation:** Higher card values let an experienced character clear routine tasks and weaker threats with fewer cards, cycling their deck more slowly.
- **Sharper Per-Card Penalty:** Once `1/1/1` Fatigue cards *do* enter a higher-average deck, each drawn Fatigue card represents a deeper relative drop below the deck's mean.

This interaction keeps exhaustion meaningful even for high-tier characters operating at peak intensity, while leaving clear design space for endurance-focused cards or Table Cards that specifically blunt or manage Fatigue.

---

## 4. The Grounded Baseline (`~1.5×` Primary Color)

In the **strictly grounded / realistic baseline**, raw card numbers stay tightly bounded so that mortal fragility, tactical positioning, and technique choice remain central from Tier 1 through Tier 3.

### Primary-Anchored Scaling & Color Variance

- **Primary Color Ceiling (`~1.5×`):** From Tier 1 to Tier 3, a character's best Color scales to roughly **`1.5×`** its starting average.
- **Modest Off-Color Scaling (`~1.2×–1.35×`):** Secondary and weaker Colors advance more gently (for example, `~1.35×` secondary and `~1.2×` weak, placing overall deck average around `~1.35×–1.4×`).

Keeping Color divergence modest is deliberate: it preserves meaningful specialization (a master duelist shines in their primary lane) without opening so wide a gulf that off-Color threats become devastatingly lopsided against advanced characters.

### Floor-Raising (Variance Compression) Over Ceiling-Raising

A defining empirical feature of real mastery is **error compression**: novices are not just lower on average, they are wildly inconsistent, whereas elites cluster tightly near their ceiling without unforced whiffs.

In _caRdPG_, grounded numeric advancement achieves much of its `~1.5×` increase by **raising the floor**—replacing the deck's lowest values with solid mid-to-high values—rather than spiking single-card maxima into superhuman territory. This produces characters who feel unmistakably steadier and more capable on every draw while preserving a bounded upper limit on any single flip.

### Resulting Table Dynamics

At a `~1.5×` primary-Color raw baseline combined with floor compression and upgraded technique cards:

- **1v1 Dominance With an Upset Floor:** A Tier 3 master reliably dominates a Tier 1 novice across a sustained exchange through steady card economy, consistency, and sharper techniques—yet a Tier 1 still poses genuine danger on a clean opening or timing upset. Peer Tier 2 vs. Tier 3 bouts remain highly competitive, reflecting the persistent upset floor of real lethal combat.
- **Authentic Shields-Down Lethality:** Because blind deck flips scale by only `~1.5×`, an unarmored master caught empty-handed by a solid lethal strike still suffers serious Consequences rather than shrugging it off through passive stat bloat.
- **Grounded 1vN Boundaries:** A Tier 3 combatant can handle **1v2** decisively with good play and survive or deter **1v3** through positioning, morale disruption, and defensive techniques, while **1v4+** in open ground remains gravely dangerous regardless of tier.

---

## 5. Pacing & Granularity Considerations

- **Campaign Runway Without Inflation:** A 24-card deck across three Colors contains **72 individual numeric values**. Even a modest `~1.5×` ceiling represents dozens of discrete `+1` pip upgrades alongside card swaps and new techniques—providing ample room for long campaigns without needing large numeric multipliers or mandatory per-session stat bumps.
- **Front-Loaded vs. Smooth Curves (Open Consideration):** Empirical survival and athletic data show the steepest real-world jump occurring early (Tier 1 $\to$ Tier 2, as novices learn threat cues, stress control, and basic positioning), with late-stage growth (Tier 2 $\to$ Tier 3) shifting toward consistency, fatigue economy, and specialized technique refinement. Front-loading raw numeric growth is a natural philosophical fit for grounded play, though exact pacing curves should be validated through playtesting rather than locked prematurely.

---

## 6. Scaling Clusters & Grounded Heroism (Flagship Default)

The `~1.5×` strictly grounded baseline serves as the **empirical floor** for mortal, simulationist play. Moving upward along **Dimension 1: Scale & Power Level** in [Campaign Dimensions](campaign-dimensions.md), raw primary-Color scaling clusters into four distinct bands—each crossing a concrete mechanical threshold in 1vN parity, shields-down lethality, world-obstacle relevance, and Fatigue behavior:

| Cluster | Primary-Color Ceiling | Genre Touchstones | 1vN & Combat Feel | Shields-Down vs. Tier 1 Strike | Engine Behavior |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **1. Strictly Grounded** _(Mortal Realism)_ | **`~1.5×`** | _A Song of Ice and Fire_, _Seven Samurai_, _The Black Company_, _Mythras_ | **1v2** winnable; **1v3** tense with terrain & techniques; **1v4+** lethal. | **Severe (~3 flips)** — unguarded hits stay deadly. | Native core rules; mortal obstacles stay relevant all campaign. |
| **2. Grounded Heroism** _(Flagship Default)_ | **`~2.0×–2.5×`** | _The Lord of the Rings_, _The Wheel of Time_ (Blademasters), _The Witcher_, _The Deed of Paksenarrion_, _Conan_, _Indiana Jones_ | **1v2–3** comfortable; **1v4–5** a dramatic heroic stand; **1v6+** or apex beasts overwhelm. | **Moderate (~2 flips)** — heroic reflexes blunt stray mook blows; peer foes and big windups stay lethal. | Native core rules; `1/1/1` Fatigue still bites naturally; one extended `Strength` ladder spans the whole campaign. |
| **3. Legendary / High Heroic** _(Chivalric / Wuxia / High Fantasy)_ | **`~3.5×–5.0×`** | _Knights of the Round Table_, _D&D / Pathfinder (Mid–High)_, _Wuxia_, late _Baldur's Gate_ | **1v6–10** ordinary guards; only rival champions, monsters, or massed fire threaten. | **Minor (~1 flip)** — ordinary mooks bounce off poise even flat-footed. | **Breakpoint:** Ordinary foes group into **Squad decks**; mortal obstacles become trivial; Fatigue needs mitigation or scaling. |
| **4. Mythic / Exalted** _(Scale-Jumping)_ | **`~10×+`** _(up to `50×–100×`)_ | _Exalted_, _Iliad_ (_aristeia_), _Godbound_, _Xianxia_ / _Shonen_ | Individuals operate on the **macro-entity scale** against companies, castles, and ancient dragons. | **1 flip** (trivial; ordinary mortals cannot engage individually). | **Full scale-jump:** Exploits fractal scale-invariance with Army/Company/Colossus decks. |

### Why `~2.0×–2.5×` Is the Flagship Default

**Cluster 2 (`~2.0×–2.5×` primary Color)** is _caRdPG_'s sweet spot for **Grounded Heroism**:

- **Unmistakable Campaign Growth:** Doubling a primary Color over a full career feels tangibly heroic across every draw without detaching characters from physical reality.
- **Native Engine Fit:** Single-actor Crisis Time stays tight without requiring squad abstraction for ordinary foes, `1/1/1` [[card:Fatigue]] cards remain a meaningful equalizer without needing special-case scaling, and a single static GM `Strength` ladder serves both starting and endgame characters.
- **Heroic Stands With Real Limits:** Endgame heroes can hold off 3–5 ordinary foes in a climactic stand yet still bleed, tire, and fall when overwhelmed, outpositioned, or confronted by peer champions and apex beasts.

### Mortal Floor + Spiky Peaks

Higher-power tropes do not require pushing a character's raw deck average into Cluster 3 or 4. Many fantasy settings keep a character's **general defensive and physical floor** in Cluster 1 or 2 (`~1.5×–2.5×`) while letting **specific technique, magic, or relic cards** spike far higher:

- A channeler or archmage can unleash cataclysmic spells through specialized high-output cards while remaining mortal (`~1.5×`) if caught unwarded by an arrow or knife.
- Legendary weapons, enchanted armor, or high-Cost stances can temporarily punch into legendary or mythic `Strength` bands without inflating the character's passive everyday numbers.

### Calibrating Challenge Ladders Across Tiers

Because the flagship default spans up to `~2.0×–2.5×`, the GM's baseline `Strength` ladder should cover the full **Grounded Heroism** range—including upper tiers representing legendary or extraordinary feats. Strictly grounded (`~1.5×`) campaigns use the exact same ladder simply by slicing off the top rows—or treating those upper tiers as objectives that cannot be brute-forced in a single draw and must instead be broken down into multiple tasks, careful preparation, and situational alignment.
