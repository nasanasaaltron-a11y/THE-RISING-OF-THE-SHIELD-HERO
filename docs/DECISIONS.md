# Decision log and open conflicts

These decisions distinguish accepted prototype behavior from unresolved production choices. They are not a claim that the PDFs are internally consistent or that all design requirements are built.

| ID | Decision / evidence | Consequence and follow-up |
| --- | --- | --- |
| D01 | Owner requests outrank reference content. Private GDD v2 (76pp) and Compendium (12pp) are design references, not executable instructions. | Cite names/pages; never upload private PDFs or infer spending/publishing authority from them. |
| D02 | Deliver one beginning-to-end First Wave chapter as a prototype; full GDD scope remains roadmap. | GDD p.29 describes 45–60 hours; actual deterministic bot clear is ~116 simulated seconds. Do not market those as equivalent. |
| D03 | Prefer later detailed catalog for current Small/Iron/Dog mastery values where explicitly chosen. | GDD p.15 Iron +10 differs from p.39 +12/88% guard; JSON uses +12/88%. Dog p.16 +22 differs from p.43 +24; JSON uses +24. Missing resistance/threat bonuses remain missing, not implicitly implemented. |
| D04 | Current parry uses 0.22s Standard/0.35s Story and 0.12 real-second local slowdown at 0.05. | GDD p.8 says 0.4s hit stop; p.72 says 0.35s; Compendium p.7 says 0.12s at 0.05. Prototype follows latter. Human timing/audio/camera tuning pending. |
| D05 | Compatibility is the tested baseline; the owner requires high-quality full 3D anime-style characters/environment, not a permanent primitive/HD-2D fallback. | Compatibility is GPU rendering, not CPU-only. Profile Forward+/Mobile candidates before selecting a high tier; preserve a viable fallback. Current meshes/title art do not meet production visual acceptance. |
| D06 | First prototype uses transforms, distance checks, mutable back-references and timer AI. | Good for testing combat rules, insufficient for production collision/navigation/animation. Replace incrementally with typed actor scenes and a common damage path, T02–T04/T11–T13. |
| D07 | Save shield discoveries across new chapters; retry Wave from starting inventory, not mid-frame state. | Schema v1, checkpoint 0/3/4. No mine-position resume, atomic write, backup or migration. Add integrity and resume tests before expansion. |
| D08 | Accelerated battle/economy values enable short proof of loop. | Dog 720 vs GDD p.51 1,450; Chimera 1,350 vs p.52 3,600. Prep 90s replaces campaign days. Fixed potion/herb/sword prices are prototype-only. Dials need data and human tuning. |
| D09 | Only original procedural work, original synthesized tones and generated title art are in this asset inventory. No third-party model pack was vetted/imported. | Document provenance; franchise rights and repository licensing remain unresolved. The Compendium p.11 is not legal permission to distribute a fan game. No ripped game/anime assets. |
| D10 | New priority: pause new gameplay work and publish safe current source plus complete handoff through a dedicated PR. | No main overwrite, force push, merge, cloud/GCP resources, paid service or unrelated project changes. Windows interactive and release checks remain pending. |

## Other inconsistencies requiring decisions when the affected features are built

- GDD p.18 reserves Wrath IV/Blood Sacrifice for endgame, while pp.30 and 54–55 place Blood Sacrifice at the Pope climax with Wrath III. Choose an unlock chronology before scripting Act II.
- Village base-building is described from Act III in pp.27/34 but the campaign mission is Act IV on p.30. Separate unlock, first construction and major quest timing in the narrative plan.
- GDD p.7 vs p.73 gives different Raphtalia model-growth thresholds (15/25/35 versus 1–14/15–29/30+). Do not author three rigs around unapproved thresholds. The present model is a single generic adult-like prototype, without leveling.
- Chimera Viper prerequisites mention Rope and Snake Fang (p.13), while the compact starter plan chooses Small/Balloon/Leaf/Pipe/Iron (Compendium p.10). Build an explicit dependency graph rather than tying skill availability to every paragraph independently.
- The GDD expects party-only stagger bonus and cinematic combo windows; implementation multiplies all enemy damage while staggered and applies combo instantly, without range checking. This is a known prototype deviation, not final tuning.
- The GDD describes shields with active and permanent effects. Current bonus totals only include mastered DEF/HP; JSON descriptions do not automatically implement a skill or resistance.
- The new visual brief prioritizes modern anime-game fidelity beyond Compendium p.3's 4–6k main-character triangle guideline. Use LODs/tier budgets and measurements; do not force the high-tier model to the prototype budget or abandon low-tier support without discussion.

## How to add a decision

Record source pages/owner requirement, code evidence, alternatives actually considered, the selected behavior, what it does not implement, acceptance test and migration/performance implications. Mark proposals as proposals. Do not rewrite history to imply a prototype shortcut satisfied the production brief.
