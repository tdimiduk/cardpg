---
title: "Candidate Resolution Mechanics Catalog"
doc_type: meta
track: ludology
origin: AI drafted
epistemic_status:
  confidence: high
  vetted_by_human: false
---

# Candidate Resolution Mechanics Catalog

This directory houses proposed candidate resolution mechanics, alternative architectures, and active mechanical exploration suites for **caRdPG**.

Before advancing any candidate to proposal status or testing it in play traces, evaluate it against the authoritative [constraints.md](../constraints.md) and audit it against [pitfalls.md](../pitfalls.md). Check if is mechanically equivalent to an idea that has already been evaluated and rejected [discarded-ideas.md](../discarded-ideas.md).

---

## 1. Active Candidate Catalog

| Candidate                                                                         |         Status          | Core Mechanism                                                                                                                                  | Key Strengths                                                                                                                               | Open Questions / Known Risks                                                                                                                        |
| :-------------------------------------------------------------------------------- | :---------------------: | :---------------------------------------------------------------------------------------------------------------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------ | :-------------------------------------------------------------------------------------------------------------------------------------------------- |
| **[Resilience & Tag Escalation Engine](resilience-and-tag-escalation/README.md)** | **Full Proposal Suite** | `Resilience`-width severity draws + universal **2-card offer** (_"I Cut, You Choose"_, 1 for Minions, 3 for elite traits) + `Vulnerable:` tags. | High defender agency (1 of 2), cognitively grounded bailout menu, zero multi-attacker combining rules, symmetrical minion design.           | Tuning modular escalation protection on heavy armor cards (`Maille`, `Full Harness`); high-Impact card draw volume.                                 |
| **[Resolution as Negotiation](resolution-as-negotiation.md)**                     | **Candidate Proposal**  | Combat Maneuvers with printed intent ("Yield or Resist") + Non-combat General Actions (The Bargain vs. The Strained Push).                      | Zero GM dialogue drag in combat; lets maneuvers bypass heavy armor soak via positional concessions; formalizes fail-forward in exploration. | Authoring footprint of maneuver cards and tuning monster intent variety.                                                                            |
| **[Single-Deck Severity Filtering](single-deck-severity-filtering.md)**           |   **Candidate Seed**    | Explores mixing mild and severe consequences in fewer decks per domain using filtering, gating, or dual-use cards instead of 4 tier decks.      | Reduces the number of separate consequence piles per domain on the table.                                                                   | Must prevent draw-variance spikes without slow "draw until X" loops; doesn't inherently reduce total authored card count unless cards are dual-use. |

---

_For discarded mechanics, retired candidate post-mortems, and historical engine analyses, see the master clearinghouse in [discarded-ideas.md](../discarded-ideas.md) and archived post-mortems in [retired/](retired/)._
