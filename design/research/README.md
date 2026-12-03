# Research Directory

This directory houses the analytical and empirical foundation of **caRdPG**. Its purpose is to provide evidence-based grounding for game mechanics, separating _what is real_ and _how game systems function_ from _how we iterate on specific rules_ (which belongs in `/iteration`).

---

## The Two Research Tracks

Research in caRdPG operates across two distinct epistemological tracks:

### Track A: Verisimilitude Research (Physical Reality & Factual Bedrock)

The evidence-based foundation for our "Casual Realism" guiding principle. Governed by [design/.agent/standards/empirical_research_standards.md](../.agent/standards/empirical_research_standards.md) and investigated by specialized subagents (`source_harvester`, `empirical_synthesizer`).

Research in `design/research/` separates raw empirical findings from cross-cutting design syntheses in a **3-layer architecture** (`sources/` $\to$ `extractions/` $\to$ `synthesis/`), so neither layer fights the epistemological rules of the other:

- **[verisimilitude-sources.yaml](verisimilitude-sources.yaml)** & **[sources/](sources/)**: Master bibliography and local vault of vetted historical treatises, archaeological data, and scientific/medical publications (`extracted.md` / `extracted.txt`).
- **[extractions/](extractions/)**: Flat directory of narrow, single-phenomenon empirical reference files paired 1:1 with machine-audited `.citations.yaml` sidecars. Strictly domain-pure (zero game concepts or rules). **Answers:** _"What is empirically true in physical/historical reality?"_
- **[synthesis/](synthesis/)**: Flat directory of cross-cutting, game-concept-organized analytical syntheses paired with `.citations.yaml` sidecars referencing `extractions/` and Track B readings (`[^id]` tags for empirical claims; original design-mapping prose remains un-footnoted). Bridges `extractions/` and Track B readings to Casual Realism design goals. **Answers:** _"How does empirical reality map to Casual Realism design goals and tabletop game concepts?"_ **Portability Test:** A synthesis document should be something a designer could pick up with minimal friction if writing a _different_ game in the same genre with completely different rules—mapping from reality to Casual Realism goals without getting anchored or bogged down in CardPG's current rules.
- **[consequences/](consequences/)**: Rules-independent trauma, failure, and hardship consequence databases (`consequence-database.md` hub and `consequences-*.md` domain registries) calibrated against empirical extractions.

#### The Boundary Check

| Layer                       | Question Answered                                                                             | Epistemological Scope                                                                                                                   |
| :-------------------------- | :-------------------------------------------------------------------------------------------- | :-------------------------------------------------------------------------------------------------------------------------------------- |
| **`research/extractions/`** | _"What is empirically true in physical/historical reality?"_                                  | Narrow, single-phenomenon facts backed 1:1 by verbatim quotes from `sources/`. Zero game rules or tabletop concepts.                    |
| **`research/synthesis/`**   | _"How does empirical reality map to Casual Realism design goals and tabletop game concepts?"_ | Cross-cutting, genre-portable design syntheses linking `extractions/` and Track B readings without anchoring to CardPG's current rules. |
| **`iteration/` & `rules/`** | _"How do we implement this in CardPG's specific card economy, schemas, and rules right now?"_ | Concrete CardPG mechanics, card schemas, Mini-DSL, and rules modules.                                                                   |

### Track B: Ludology & Game Design Theory (Systems & Secondary Sources)

The structural analysis of how tabletop mechanics generate player dynamics, tension, and agency.

- **[ludology-sources.yaml](ludology-sources.yaml)**: Curated catalog of secondary game design theory, analytical essays, system post-mortems, and ludological frameworks.
- **[theory/readings/](theory/readings/)**: Analytical literature notes on substantive game design essays, post-mortems, and critical analyses (e.g., `exploration-is-logistics.md`, `calibrating-your-expectations.md`). Analyzes how external systems work and how caRdPG adapts their insights to its card economy.
- **[inspiration-sources.yaml](inspiration-sources.yaml)**: Curated library of creative media touchstones (books, games, films) establishing a common aesthetic and thematic vocabulary.

---

## Document Revision Rules

- **Living Extractions (`extractions/`) & Syntheses (`synthesis/`):** **Update in place.** Never spawn `-v2.md` files or delete living databases, as rules, syntheses, and modules link to them directly. Git permanently preserves prior revisions.
- **Machine-Audited Citations:** Ground empirical claims in `extractions/` and `synthesis/` via `[^id]` tags backed by paired `<topic>.citations.yaml` sidecars verified with `./scripts/audit-citations`. Keep agent-drafted citations as `status: unverified`.

---

## Contribution & Research Guidelines

- **Style:** Objective, analytical, and concise. Prioritize structured tables, timelines, and clear metrics over conversational exposition.
- **Quantification Standard:** When researching physical exertion, prioritize quantifiable metrics of energy expenditure. **Metabolic Equivalent of Task (METs)** is our system-agnostic standard for comparing action costs.
- **External Archival Mandate:** Whenever an agent or researcher fetches an external paper, report, or essay, archive a clean local copy into `design/research/sources/` (`verisimilitude/`, `ludology/`, or `ephemera/`), commit it to the nested repository, and link it in the appropriate catalog via `local_archive`.
- **Literature Sourcing & Human Escalation Protocol:** Follow the verified 5-tier open-access hierarchy (Internet Archive, Extension Bulletins, CDC Stacks/Federal guides, StatPearls, PMC) detailed in [design/.agent/standards/empirical_research_standards.md](../.agent/standards/empirical_research_standards.md#4-literature-sourcing-ingestion-hierarchy--human-escalation) and [sources/README.md](sources/README.md). If a critical source is trapped behind an interactive gate/CAPTCHA, agents are explicitly empowered to request human web UI retrieval. If behind a paywall with no open-access equivalent, request human institutional library retrieval as a last resort.
- **Constraint:** **Do not propose specific CardPG game mechanics here.** This directory establishes empirical facts (`extractions/`) and genre-portable Casual Realism design syntheses and theoretical frameworks (`synthesis/`, `theory/readings/`). CardPG-specific mechanic design and rule brainstorming belong in `design/iteration/` and `design/rules/`.
