#!/usr/bin/env python3
import re
import shutil
import statistics
import subprocess
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

import yaml

PROJECT_ROOT = Path(__file__).resolve().parents[3]
DATA_DIR = PROJECT_ROOT / "data" / "cards"
OUTPUT_FILE = PROJECT_ROOT / "data" / "math-baseline.md"

# Known legacy characters to exclude entirely
LEGACY_PCS = {"marina", "stary"}

SEVERITY_LABELS = {
    0: "None",
    1: "Minor",
    2: "Moderate",
    3: "Severe",
    4: "Catastrophic",
}

DEFAULT_SEVERITY_BANDS = [
    {"min_flips": 1, "max_flips": 1, "severity": 1},
    {"min_flips": 2, "max_flips": 2, "severity": 2},
    {"min_flips": 3, "max_flips": 3, "severity": 3},
    {"min_flips": 4, "severity": 4},
]


def load_yaml(path: Path) -> Any:
    with open(path, "r", encoding="utf-8") as f:
        try:
            return yaml.safe_load(f) or {}
        except Exception as e:
            print(f"Error parsing YAML {path}: {e}")
            return {}


def load_master_catalog() -> Dict[str, Dict[str, Any]]:
    catalog: Dict[str, Dict[str, Any]] = {}
    master_dir = DATA_DIR / "master"
    for path in sorted(master_dir.rglob("*.yaml")):
        entries = load_yaml(path)
        if isinstance(entries, list):
            for entry in entries:
                if isinstance(entry, dict) and "id" in entry:
                    catalog[entry["id"]] = entry
    return catalog


def resolve_deck_entry(
    entry: Dict[str, Any], catalog: Dict[str, Dict[str, Any]]
) -> Dict[str, Any]:
    if "card" not in entry:
        return entry
    card_id = entry["card"]
    master = catalog.get(card_id)
    if not master:
        return {"name": card_id, "stats": {"red": 0, "yellow": 0, "blue": 0}}

    resolved = dict(master)
    base_stats = dict(master.get("stats", {"red": 0, "yellow": 0, "blue": 0}))

    milestone_key = entry.get("milestone")
    milestones = master.get("milestones") or {}
    if milestone_key and milestone_key in milestones:
        ms = milestones[milestone_key]
        if ms.get("stats"):
            for k, v in ms["stats"].items():
                if v is not None:
                    base_stats[k] = v
        for field in ("cost", "attack", "rules"):
            if ms.get(field) is not None:
                resolved[field] = ms[field]

    if entry.get("stats"):
        for k, v in entry["stats"].items():
            if v is not None:
                base_stats[k] = v

    if entry.get("upgrades"):
        for k, v in entry["upgrades"].items():
            if v is not None:
                base_stats[k] = base_stats.get(k, 0) + v

    resolved["stats"] = base_stats
    return resolved


def parse_attack_modifier(attack_str: Any) -> int:
    if not isinstance(attack_str, str):
        return 0
    first_line = attack_str.split("\n")[0].strip()
    match = re.search(
        r"Str\s*=\s*(?:\{[a-zA-Z]+\}|\|[a-zA-Z]+\|)\s*([+-])\s*(\d+)",
        first_line,
        re.IGNORECASE,
    )
    if match:
        sign = match.group(1)
        val = int(match.group(2))
        return val if sign == "+" else -val
    return 0


def classify_card(card: Dict[str, Any]) -> str:
    if card.get("attack"):
        return "Attack"

    name = str(card.get("name", "")).lower()
    rules = card.get("rules", [])
    if isinstance(rules, str):
        rules = [rules]
    rules_lower = [str(r).lower() for r in rules if r]

    # Defend stacks & defensive reactions
    def_keywords = ["defend", "defense", "parry", "guard", "shield", "fend", "block"]
    if any(r.startswith("defend") for r in rules_lower) or any(
        k in name for k in def_keywords
    ) or any(any(k in r for k in def_keywords) for r in rules_lower):
        return "Defend"

    # Buffs / Boosts
    buff_keywords = [
        "inspire",
        "draw",
        "recover",
        "heal",
        "gain",
        "add",
        "bonus",
        "strength +",
        "resource for",
        "+ when",
    ]
    if any(k in name for k in buff_keywords) or any(
        any(k in r for k in buff_keywords) for r in rules_lower
    ):
        return "Buff"

    # Utility / Approach / Skills
    return "Utility"


def get_avg_card_stat(deck: List[Dict[str, Any]]) -> float:
    if not deck:
        return 0.0
    total = 0
    for card in deck:
        stats = card.get("stats", {})
        total += stats.get("red", 0)
        total += stats.get("yellow", 0)
        total += stats.get("blue", 0)
    return total / (len(deck) * 3)


def format_severity_table(tbl: Optional[Dict[str, Any]]) -> str:
    if not tbl or not tbl.get("bands"):
        return "Default (1/2/3/4+)"
    parts = []
    for b in tbl["bands"]:
        lo = b["min_flips"]
        hi = b.get("max_flips")
        sev = b["severity"]
        label = SEVERITY_LABELS.get(sev, f"Sev {sev}")
        if hi is None:
            rng = f"{lo}+"
        elif hi == lo:
            rng = f"{lo}"
        else:
            rng = f"{lo}–{hi}"
        parts.append(f"{rng} {label}")
    return " · ".join(parts)


def flips_for_severity(tbl: Optional[Dict[str, Any]], target_sev: int) -> int:
    bands = tbl["bands"] if (tbl and tbl.get("bands")) else DEFAULT_SEVERITY_BANDS
    for b in bands:
        if b["severity"] >= target_sev:
            return b["min_flips"]
    return target_sev


def extract_best_severity_table(
    items: List[Dict[str, Any]], nature: List[Dict[str, Any]]
) -> Tuple[Optional[str], Optional[Dict[str, Any]]]:
    candidates: List[Tuple[str, Dict[str, Any]]] = []
    for item in items:
        if isinstance(item, dict) and item.get("severity_table"):
            candidates.append((item.get("name", "Armor"), item["severity_table"]))
    for n in nature:
        if isinstance(n, dict) and n.get("severity_table"):
            candidates.append((n.get("name", "Nature"), n["severity_table"]))
    if not candidates:
        return None, None
    # Pick the most forgiving table (highest flips needed to reach Catastrophic / Severe)
    return max(
        candidates,
        key=lambda pair: (
            flips_for_severity(pair[1], 4),
            flips_for_severity(pair[1], 3),
            flips_for_severity(pair[1], 2),
        ),
    )


def analyze_actor(
    data: Dict[str, Any], path: Path, catalog: Dict[str, Dict[str, Any]]
) -> Dict[str, Any]:
    raw_deck = data.get("deck", []) or []
    deck = [resolve_deck_entry(entry, catalog) for entry in raw_deck]
    items = data.get("items", []) or []
    nature = data.get("nature", []) or []

    # 1. Card stats
    reds = [card.get("stats", {}).get("red", 0) for card in deck]
    yellows = [card.get("stats", {}).get("yellow", 0) for card in deck]
    blues = [card.get("stats", {}).get("blue", 0) for card in deck]

    # 2. Cost distribution
    cost_counts = {
        "resource": 0,
        "0": 0,
        "1": 0,
        "2": 0,
        "3": 0,
        "4+": 0,
    }
    for card in deck:
        cost = card.get("cost")
        if cost is None:
            cost_counts["resource"] += 1
        else:
            try:
                c_val = int(cost)
                if c_val == 0:
                    cost_counts["0"] += 1
                elif c_val == 1:
                    cost_counts["1"] += 1
                elif c_val == 2:
                    cost_counts["2"] += 1
                elif c_val == 3:
                    cost_counts["3"] += 1
                else:
                    cost_counts["4+"] += 1
            except ValueError:
                cost_counts["resource"] += 1

    # 3. Card type composition
    composition = {"Attack": 0, "Defend": 0, "Buff": 0, "Utility": 0}
    for card in deck:
        c_type = classify_card(card)
        composition[c_type] += 1

    # 4. Severity Table profile
    sev_source, sev_table = extract_best_severity_table(items, nature)

    # 5. Attack modifiers
    modifiers = []
    for card in deck:
        if card.get("attack"):
            modifiers.append(parse_attack_modifier(card["attack"]))

    return {
        "name": data.get("name", path.stem),
        "reds": reds,
        "yellows": yellows,
        "blues": blues,
        "cost_counts": cost_counts,
        "composition": composition,
        "sev_source": sev_source,
        "sev_table": sev_table,
        "sev_label": format_severity_table(sev_table),
        "flips_mod": flips_for_severity(sev_table, 2),
        "flips_sev": flips_for_severity(sev_table, 3),
        "flips_cat": flips_for_severity(sev_table, 4),
        "modifiers": modifiers,
        "card_count": len(deck),
        "avg_card_stat": get_avg_card_stat(deck),
    }


def main():
    print("Starting Card Data Analysis...")
    catalog = load_master_catalog()
    print(f"Loaded {len(catalog)} master cards from catalog.")

    # Load PCs
    pc_dir = DATA_DIR / "pc"
    pc_files = [
        f
        for f in pc_dir.glob("*.yaml")
        if not f.name.endswith(".reformatted") and f.stem not in LEGACY_PCS
    ]
    pcs = [analyze_actor(load_yaml(f), f, catalog) for f in pc_files]

    # Load Monsters
    monster_dir = DATA_DIR / "monsters"
    monster_files = [
        f for f in monster_dir.glob("*.yaml") if not f.name.endswith(".reformatted")
    ]
    monsters = [analyze_actor(load_yaml(f), f, catalog) for f in monster_files]

    # Classify monsters into tiers based on average card stat
    tier1_monsters = []  # AvgStat < 2.5
    tier2_monsters = []  # 2.5 <= AvgStat < 4.0
    tier3_monsters = []  # AvgStat >= 4.0

    for m in monsters:
        if m["avg_card_stat"] < 2.5:
            tier1_monsters.append(m)
        elif m["avg_card_stat"] < 4.0:
            tier2_monsters.append(m)
        else:
            tier3_monsters.append(m)

    groups = {
        "Player Characters (Active)": pcs,
        "Monster Tier 1 (Minions / Easy)": tier1_monsters,
        "Monster Tier 2 (Elites / Standard)": tier2_monsters,
        "Monster Tier 3 (Apex / Bosses)": tier3_monsters,
    }

    markdown = []
    markdown.append("# Card System Mathematical Baseline & Statistical Analysis\n")
    markdown.append(
        "This document provides a mathematical summary of the active Player Character (PC) decks and monster decks currently defined in the database. It serves as a design anchor for calibrating Challenge Strengths, Stack Costs, and Severity Tables.\n"
    )
    markdown.append("> [!NOTE]")
    markdown.append(
        "> **Monsters Tier Grouping:** Monsters are grouped dynamically into three tiers based on their average card stat:"
    )
    markdown.append(
        "> * **Tier 1 (Minions / Easy):** Average card stat < 2.5 (e.g. Goblin, Zombie, Troglodyte)"
    )
    markdown.append(
        "> * **Tier 2 (Elites / Standard):** Average card stat between 2.5 and 4.0 (e.g. Wasp Queen, Cave Bat, Wolf)"
    )
    markdown.append(
        "> * **Tier 3 (Apex / Bosses):** Average card stat >= 4.0 (e.g. Spark Dragon, Troll, Basilisk)\n"
    )

    # Section 1: Averages by Color
    markdown.append("## 1. Averages by Color\n")
    markdown.append(
        "This table shows the **Mean, Median, and Maximum** values of {Red}, {Yellow}, and {Blue} resource values printed on individual cards, pooled across all decks in each tier.\n"
    )
    markdown.append(
        "| Cohort / Tier | Metric | {Red} Value | {Yellow} Value | {Blue} Value |"
    )
    markdown.append("| :--- | :--- | :---: | :---: | :---: |")

    for name, actors in groups.items():
        if not actors:
            continue
        all_r = [val for a in actors for val in a["reds"]]
        all_y = [val for a in actors for val in a["yellows"]]
        all_b = [val for a in actors for val in a["blues"]]

        mean_r, med_r, max_r = (
            statistics.mean(all_r),
            statistics.median(all_r),
            max(all_r),
        )
        mean_y, med_y, max_y = (
            statistics.mean(all_y),
            statistics.median(all_y),
            max(all_y),
        )
        mean_b, med_b, max_b = (
            statistics.mean(all_b),
            statistics.median(all_b),
            max(all_b),
        )

        markdown.append(
            f"| **{name}** | Mean | {mean_r:.2f} | {mean_y:.2f} | {mean_b:.2f} |"
        )
        markdown.append(
            f"| (Decks: {len(actors)}) | Median | {med_r:.1f} | {med_y:.1f} | {med_b:.1f} |"
        )
        markdown.append(f"| | Max | {max_r} | {max_y} | {max_b} |")

    markdown.append("\n")

    # Section 2: Card Cost Distributions
    markdown.append("## 2. Card Cost Distributions\n")
    markdown.append(
        "This section shows the average number of cards per deck (of standard 24 cards) that fall into each play cost category. *Resource/Passive* cards do not have a cost field specified in the YAML.\n"
    )
    markdown.append(
        "| Cohort / Tier | Resource / Passive | Cost 0 | Cost 1 | Cost 2 | Cost 3 | Cost 4+ |"
    )
    markdown.append("| :--- | :---: | :---: | :---: | :---: | :---: | :---: |")

    for name, actors in groups.items():
        if not actors:
            continue
        avg_res = statistics.mean([a["cost_counts"]["resource"] for a in actors])
        avg_0 = statistics.mean([a["cost_counts"]["0"] for a in actors])
        avg_1 = statistics.mean([a["cost_counts"]["1"] for a in actors])
        avg_2 = statistics.mean([a["cost_counts"]["2"] for a in actors])
        avg_3 = statistics.mean([a["cost_counts"]["3"] for a in actors])
        avg_4plus = statistics.mean([a["cost_counts"]["4+"] for a in actors])

        markdown.append(
            f"| **{name}** | {avg_res:.1f} | {avg_0:.1f} | {avg_1:.1f} | {avg_2:.1f} | {avg_3:.1f} | {avg_4plus:.1f} |"
        )

    markdown.append("\n")

    # Section 3: Deck Composition
    markdown.append("## 3. Deck Composition Ratios\n")
    markdown.append(
        "The average classification breakdown of cards in a standard 24-card deck. Classification is rule-based (Attacks have explicitly defined attack logic, Defends have `Defend` Stack rules or guard keywords, Buffs provide draw/heal/bonus effects, and Utilities contain `Approach` / general movement / skill actions).\n"
    )
    markdown.append(
        "| Cohort / Tier | Attacks | Defends | Buffs / Boosts | Utility / Approach |"
    )
    markdown.append("| :--- | :---: | :---: | :---: | :---: |")

    for name, actors in groups.items():
        if not actors:
            continue
        avg_atk = statistics.mean([a["composition"]["Attack"] for a in actors])
        avg_def = statistics.mean([a["composition"]["Defend"] for a in actors])
        avg_buf = statistics.mean([a["composition"]["Buff"] for a in actors])
        avg_utl = statistics.mean([a["composition"]["Utility"] for a in actors])

        markdown.append(
            f"| **{name}** | {avg_atk:.1f} | {avg_def:.1f} | {avg_buf:.1f} | {avg_utl:.1f} |"
        )

    markdown.append("\n")

    # Section 4: Severity Table Profiles
    markdown.append("## 4. Severity Table Profiles\n")
    markdown.append(
        "This table summarizes active **Severity Tables** (from equipped armor or creature nature cards) across each cohort, showing how many actors carry a custom Severity Table and the average deck flips required to reach **Moderate (Sev 2)**, **Severe (Sev 3)**, and **Catastrophic (Sev 4)** Consequences (Default unarmored curve: `1 / 2 / 3 / 4+`).\n"
    )
    markdown.append(
        "| Cohort / Tier | Custom Tables | Flips to Moderate | Flips to Severe | Flips to Catastrophic |"
    )
    markdown.append("| :--- | :---: | :---: | :---: | :---: |")

    for name, actors in groups.items():
        if not actors:
            continue
        custom_count = sum(1 for a in actors if a["sev_table"] is not None)
        f_mod = [a["flips_mod"] for a in actors]
        f_sev = [a["flips_sev"] for a in actors]
        f_cat = [a["flips_cat"] for a in actors]

        markdown.append(
            f"| **{name}** | {custom_count}/{len(actors)} | "
            f"{statistics.mean(f_mod):.1f} ({min(f_mod)}–{max(f_mod)}) | "
            f"{statistics.mean(f_sev):.1f} ({min(f_sev)}–{max(f_sev)}) | "
            f"{statistics.mean(f_cat):.1f} ({min(f_cat)}–{max(f_cat)}) |"
        )

    markdown.append("\n")

    # Section 5: Attack Power Modifiers
    markdown.append('## 5. Attack Modifiers ("Static Plus")\n')
    markdown.append(
        "Analysis of flat bonuses added to attacks (e.g. `+2` in `{Red}: Str = {Red} + 2`). This modifier represents static combat training or weapon force independent of card resource values.\n"
    )
    markdown.append(
        "| Cohort / Tier | Total Attacks | Mean Modifier | Median Modifier | Max Modifier |"
    )
    markdown.append("| :--- | :---: | :---: | :---: | :---: |")

    for name, actors in groups.items():
        if not actors:
            continue
        all_mods = [mod for a in actors for mod in a["modifiers"]]
        if not all_mods:
            markdown.append(f"| **{name}** | 0 | 0.00 | 0.0 | 0 |")
            continue

        mean_m = statistics.mean(all_mods)
        med_m = statistics.median(all_mods)
        max_m = max(all_mods)

        markdown.append(
            f"| **{name}** | {len(all_mods)} | {mean_m:+.2f} | {med_m:+.1f} | {max_m:+} |"
        )

    markdown.append("\n")

    # Detailed breakdown per actor
    markdown.append("## Appendix: Detailed Decks Directory\n")
    markdown.append(
        "Below is the specific breakdown of each parsed character and monster deck used to compile the stats above.\n"
    )

    for g_name, actors in groups.items():
        markdown.append(f"### {g_name}\n")
        markdown.append(
            "| Name | Cards | Avg Card Stat | Severity Table | Attacks | Flat Mod Mean |"
        )
        markdown.append("| :--- | :---: | :---: | :--- | :---: | :---: |")
        for a in sorted(actors, key=lambda x: x["name"]):
            avg_m = statistics.mean(a["modifiers"]) if a["modifiers"] else 0.0
            sev_txt = (
                f"{a['sev_source']}: {a['sev_label']}"
                if a["sev_source"]
                else a["sev_label"]
            )
            markdown.append(
                f"| {a['name'].capitalize()} | {a['card_count']} | {a['avg_card_stat']:.2f} | {sev_txt} | {len(a['modifiers'])} | {avg_m:+.2f} |"
            )
        markdown.append("\n")

    # Save to file
    OUTPUT_FILE.parent.mkdir(parents=True, exist_ok=True)
    with open(OUTPUT_FILE, "w", encoding="utf-8") as f:
        f.write("\n".join(markdown))

    # Format with oxfmt if available
    oxfmt = shutil.which("oxfmt")
    if oxfmt:
        subprocess.run([oxfmt, "--write", str(OUTPUT_FILE)], check=False)
    else:
        pre_commit = shutil.which("pre-commit")
        if pre_commit:
            subprocess.run(
                [pre_commit, "run", "oxfmt", "--files", str(OUTPUT_FILE)], check=False
            )

    print(f"Baseline statistics generated successfully at: {OUTPUT_FILE}")


if __name__ == "__main__":
    main()
