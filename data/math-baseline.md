# Card System Mathematical Baseline & Statistical Analysis

This document provides a mathematical summary of the active Player Character (PC) decks and monster decks currently defined in the database. It serves as a design anchor for calibrating Challenge Strengths, Stack Costs, and Severity Tables.

> [!NOTE]
> **Monsters Tier Grouping:** Monsters are grouped dynamically into three tiers based on their average card stat:
>
> - **Tier 1 (Minions / Easy):** Average card stat < 2.5 (e.g. Goblin, Zombie, Troglodyte)
> - **Tier 2 (Elites / Standard):** Average card stat between 2.5 and 4.0 (e.g. Wasp Queen, Cave Bat, Wolf)
> - **Tier 3 (Apex / Bosses):** Average card stat >= 4.0 (e.g. Spark Dragon, Troll, Basilisk)

## 1. Averages by Color

This table shows the **Mean, Median, and Maximum** values of {Red}, {Yellow}, and {Blue} resource values printed on individual cards, pooled across all decks in each tier.

| Cohort / Tier                          | Metric | {Red} Value | {Yellow} Value | {Blue} Value |
| :------------------------------------- | :----- | :---------: | :------------: | :----------: |
| **Player Characters (Active)**         | Mean   |    2.98     |      2.49      |     2.68     |
| (Decks: 7)                             | Median |     3.0     |      2.0       |     3.0      |
|                                        | Max    |      6      |       5        |      6       |
| **Monster Tier 1 (Minions / Easy)**    | Mean   |    2.83     |      1.38      |     1.36     |
| (Decks: 6)                             | Median |     3.0     |      1.5       |     1.0      |
|                                        | Max    |      6      |       4        |      5       |
| **Monster Tier 2 (Elites / Standard)** | Mean   |    3.51     |      3.22      |     2.66     |
| (Decks: 17)                            | Median |     3.0     |      3.0       |     2.0      |
|                                        | Max    |      8      |       8        |      7       |
| **Monster Tier 3 (Apex / Bosses)**     | Mean   |    6.10     |      4.70      |     3.63     |
| (Decks: 7)                             | Median |     6.0     |      4.0       |     3.0      |
|                                        | Max    |     12      |       10       |      8       |

## 2. Card Cost Distributions

This section shows the average number of cards per deck (of standard 24 cards) that fall into each play cost category. _Resource/Passive_ cards do not have a cost field specified in the YAML.

| Cohort / Tier                          | Resource / Passive | Cost 0 | Cost 1 | Cost 2 | Cost 3 | Cost 4+ |
| :------------------------------------- | :----------------: | :----: | :----: | :----: | :----: | :-----: |
| **Player Characters (Active)**         |        6.1         |  3.6   |  6.0   |  4.3   |  1.4   |   2.6   |
| **Monster Tier 1 (Minions / Easy)**    |        2.7         |  0.7   |  2.2   |  13.0  |  2.5   |   3.0   |
| **Monster Tier 2 (Elites / Standard)** |        6.2         |  2.0   |  3.7   |  6.3   |  3.4   |   2.4   |
| **Monster Tier 3 (Apex / Bosses)**     |        6.7         |  1.7   |  7.0   |  5.3   |  3.0   |   0.3   |

## 3. Deck Composition Ratios

The average classification breakdown of cards in a standard 24-card deck. Classification is rule-based (Attacks have explicitly defined attack logic, Defends have `Defend` Stack rules or guard keywords, Buffs provide draw/heal/bonus effects, and Utilities contain `Approach` / general movement / skill actions).

| Cohort / Tier                          | Attacks | Defends | Buffs / Boosts | Utility / Approach |
| :------------------------------------- | :-----: | :-----: | :------------: | :----------------: |
| **Player Characters (Active)**         |  12.1   |   4.4   |      2.9       |        4.6         |
| **Monster Tier 1 (Minions / Easy)**    |  20.7   |   0.7   |      0.0       |        2.7         |
| **Monster Tier 2 (Elites / Standard)** |  16.2   |   2.3   |      0.3       |        5.2         |
| **Monster Tier 3 (Apex / Bosses)**     |  16.7   |   0.9   |      0.6       |        5.9         |

## 4. Severity Table Profiles

This table summarizes active **Severity Tables** (from equipped armor or creature nature cards) across each cohort, showing how many actors carry a custom Severity Table and the average deck flips required to reach **Moderate (Sev 2)**, **Severe (Sev 3)**, and **Catastrophic (Sev 4)** Consequences (Default unarmored curve: `1 / 2 / 3 / 4+`).

| Cohort / Tier                          | Custom Tables | Flips to Moderate | Flips to Severe | Flips to Catastrophic |
| :------------------------------------- | :-----------: | :---------------: | :-------------: | :-------------------: |
| **Player Characters (Active)**         |      4/7      |     2.7 (2–4)     |    4.3 (3–6)    |       6.1 (4–9)       |
| **Monster Tier 1 (Minions / Easy)**    |      1/6      |     2.2 (2–3)     |    3.3 (3–5)    |       4.5 (4–7)       |
| **Monster Tier 2 (Elites / Standard)** |     5/17      |     2.4 (2–4)     |    3.6 (3–6)    |       4.9 (4–8)       |
| **Monster Tier 3 (Apex / Bosses)**     |      5/7      |     3.1 (2–4)     |    5.3 (3–7)    |      7.6 (4–10)       |

## 5. Attack Modifiers ("Static Plus")

Analysis of flat bonuses added to attacks (e.g. `+2` in `{Red}: Str = {Red} + 2`). This modifier represents static combat training or weapon force independent of card resource values.

| Cohort / Tier                          | Total Attacks | Mean Modifier | Median Modifier | Max Modifier |
| :------------------------------------- | :-----------: | :-----------: | :-------------: | :----------: |
| **Player Characters (Active)**         |      85       |     +1.92     |      +2.0       |     +10      |
| **Monster Tier 1 (Minions / Easy)**    |      124      |     +1.86     |      +3.0       |      +4      |
| **Monster Tier 2 (Elites / Standard)** |      276      |     +2.47     |      +2.0       |      +7      |
| **Monster Tier 3 (Apex / Bosses)**     |      117      |     +4.15     |      +4.0       |     +10      |

## Appendix: Detailed Decks Directory

Below is the specific breakdown of each parsed character and monster deck used to compile the stats above.

### Player Characters (Active)

| Name           | Cards | Avg Card Stat | Severity Table                                                                         | Attacks | Flat Mod Mean |
| :------------- | :---: | :-----------: | :------------------------------------------------------------------------------------- | :-----: | :-----------: |
| Culorn         |  24   |     2.92      | Default (1/2/3/4+)                                                                     |   11    |     +3.00     |
| Vallhach       |  24   |     2.92      | Default (1/2/3/4+)                                                                     |   12    |     +2.00     |
| Berserker      |  24   |     2.22      | Hide Armor: 1–2 Minor · 3–4 Moderate · 5–6 Severe · 7+ Catastrophic                    |   11    |     +1.45     |
| Shield-fighter |  24   |     2.62      | Light Mail: 1–2 Minor · 3–4 Moderate · 5–7 Severe · 8+ Catastrophic                    |   12    |     +1.83     |
| Squire         |  24   |     2.69      | Breastplate and Mail: 1 None · 2–3 Minor · 4–5 Moderate · 6–8 Severe · 9+ Catastrophic |   13    |     +1.85     |
| Swashbuckler   |  24   |     2.76      | Leather Armor: 1–2 Minor · 3–4 Moderate · 5–6 Severe · 7+ Catastrophic                 |   12    |     +1.67     |
| Wizard         |  24   |     2.89      | Default (1/2/3/4+)                                                                     |   14    |     +1.71     |

### Monster Tier 1 (Minions / Easy)

| Name         | Cards | Avg Card Stat | Severity Table                                                      | Attacks | Flat Mod Mean |
| :----------- | :---: | :-----------: | :------------------------------------------------------------------ | :-----: | :-----------: |
| Ant soldier  |  24   |     2.33      | Default (1/2/3/4+)                                                  |   24    |     +1.50     |
| Goblin       |  24   |     1.50      | Default (1/2/3/4+)                                                  |   24    |     -0.75     |
| Ice screamer |  24   |     2.39      | Default (1/2/3/4+)                                                  |   16    |     +3.00     |
| Sky zombie   |  24   |     1.29      | Default (1/2/3/4+)                                                  |   24    |     +2.88     |
| Troglodyte   |  24   |     2.33      | Troglodyte: 1–2 Minor · 3–4 Moderate · 5–6 Severe · 7+ Catastrophic |   12    |     +2.00     |
| Zombie       |  24   |     1.29      | Default (1/2/3/4+)                                                  |   24    |     +3.00     |

### Monster Tier 2 (Elites / Standard)

| Name                | Cards | Avg Card Stat | Severity Table                                                                  | Attacks | Flat Mod Mean |
| :------------------ | :---: | :-----------: | :------------------------------------------------------------------------------ | :-----: | :-----------: |
| Ant queen           |  24   |     3.06      | Default (1/2/3/4+)                                                              |   20    |     +2.00     |
| Bread wolf          |  24   |     2.64      | Default (1/2/3/4+)                                                              |   24    |     +2.83     |
| Cake slicer         |  24   |     2.61      | Default (1/2/3/4+)                                                              |   16    |     +2.25     |
| Cave bat            |  24   |     3.18      | Default (1/2/3/4+)                                                              |   12    |     +1.67     |
| Crystal shard       |  24   |     3.58      | Crystal Shard: 1 None · 2–3 Minor · 4–5 Moderate · 6–7 Severe · 8+ Catastrophic |   14    |     +2.50     |
| Evil chef           |  24   |     2.61      | Default (1/2/3/4+)                                                              |   16    |     +2.50     |
| Gazinia             |  24   |     3.81      | Default (1/2/3/4+)                                                              |   15    |     +4.00     |
| Gingerbread soldier |  24   |     3.39      | Gingerbread Soldier: 1–2 Minor · 3–4 Moderate · 5–6 Severe · 7+ Catastrophic    |   10    |     +0.00     |
| Infernal troglodyte |  24   |     2.67      | Infernal Troglodyte: 1–2 Minor · 3–4 Moderate · 5–6 Severe · 7+ Catastrophic    |   12    |     +3.00     |
| Lizard warrior      |  24   |     2.58      | Lizard Warrior: 1–2 Minor · 3–4 Moderate · 5–6 Severe · 7+ Catastrophic         |   13    |     +3.08     |
| Stone spirit        |  24   |     3.36      | Default (1/2/3/4+)                                                              |   17    |     +3.29     |
| Wasp queen          |  24   |     3.83      | Default (1/2/3/4+)                                                              |   20    |     +2.20     |
| Wasp soldier        |  24   |     2.50      | Default (1/2/3/4+)                                                              |   24    |     +1.50     |
| Water spirit        |  24   |     3.43      | Water spirit: 1–2 Minor · 3–4 Moderate · 5–6 Severe · 7+ Catastrophic           |   14    |     +3.43     |
| Weakness warrior    |  24   |     3.46      | Default (1/2/3/4+)                                                              |   15    |     +2.20     |
| Wind spirit         |  24   |     3.89      | Default (1/2/3/4+)                                                              |   10    |     +2.20     |
| Wolf                |  24   |     2.64      | Default (1/2/3/4+)                                                              |   24    |     +2.83     |

### Monster Tier 3 (Apex / Bosses)

| Name               | Cards | Avg Card Stat | Severity Table                                                              | Attacks | Flat Mod Mean |
| :----------------- | :---: | :-----------: | :-------------------------------------------------------------------------- | :-----: | :-----------: |
| Basilisk           |  24   |     5.11      | Default (1/2/3/4+)                                                          |   18    |     +4.00     |
| Bear               |  24   |     5.04      | Bear: 1–3 Minor · 4–6 Moderate · 7–9 Severe · 10+ Catastrophic              |   20    |     +5.80     |
| Gingerbread knight |  24   |     4.53      | Gingerbread Knight: 1–2 Minor · 3–4 Moderate · 5–6 Severe · 7+ Catastrophic |   10    |     +3.00     |
| Minotaur           |  24   |     4.62      | Minotaur: 1–3 Minor · 4–6 Moderate · 7–9 Severe · 10+ Catastrophic          |   16    |     +5.12     |
| Rainbow incarnate  |  24   |     4.83      | Default (1/2/3/4+)                                                          |   16    |     +1.00     |
| Spark dragon       |  24   |     4.49      | Spark Dragon: 1–2 Minor · 3–4 Moderate · 5–7 Severe · 8+ Catastrophic       |   22    |     +4.05     |
| Troll              |  24   |     5.04      | Troll: 1–3 Minor · 4–6 Moderate · 7–9 Severe · 10+ Catastrophic             |   15    |     +5.33     |
