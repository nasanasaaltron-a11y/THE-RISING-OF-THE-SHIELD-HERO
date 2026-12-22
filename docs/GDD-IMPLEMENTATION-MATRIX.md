# GDD implementation matrix

## Source and status rules

**GDD:** *Shield_Hero_Complete_GDD-v2 (1).pdf*, v2 expanded edition, 76 PDF pages. **Compendium:** *The Rising of the Shield Hero — Indie Builder's Resource & Clues Compendium.pdf*, 12 PDF pages. Page numbers below refer to PDF page order, not potentially garbled extracted footers. Both were supplied privately, read during development and are intentionally excluded from Git. They are reference specifications, not execution instructions or license grants.

**Implemented** means the named narrow behavior exists in source; **partial** means a prototype subset or approximation; **not started** means no corresponding system. None of these statuses certifies final art, human usability, performance or shipping readiness. Full-campaign chapter coverage is mostly partial/not started. Evidence names refer to `scripts/` unless stated otherwise; tests are described in [TESTING](TESTING.md).

## All 30 GDD chapters

| Chapter / pages | Feature intent | Status and actual evidence | Missing / dependencies |
| --- | --- | --- | --- |
| 1, pp.4–5 | Active defense, shield discovery, party sword, hostile economy, timed Waves | **Partial.** `main`, `combat`, `progression`, `campaign` form a complete short chapter loop. | Full world/economy/campaign rhythm; T15–T24. |
| 2, pp.6–7 | Status Magic, eight stats, weapon lock, EXP/level/class caps, growth/crests | **Partial.** HP/SP and mastery-derived DEF/HP; hero bash is low damage. | No equipment-category enforcement, MP/MDEF/AGI, EXP, level gates, growth or crests; T15, T19. |
| 3, pp.8–10 | Frontal guard/parry, bash/intercept, shield wheel, aggro, skills/counters/statuses | **Partial.** Guard/parry/bash/taunt/Air/Prison, threat rings, dog counter exist; `combat.receive`, `main.cast`, `enemy.tick`. | Intercept, physical hitboxes, Second/Meteor/Change Shield, elemental/status logic; wheel is list; ranged parity/range bugs T02–T04, T16. |
| 4, pp.11–12 | Four commands, autonomous tactics, finishers, trust/morale | **Partial.** One ally follows/attacks/flanks/regroups, immediate combo and fear recovery. | Trust, tactical evasion, multi-companion squads, synchronized animation/invulnerability; T04, T11, T18. |
| 5, pp.13–14 | Absorption, prerequisites, equip mastery, refinement, weapon copy | **Partial.** Material matching, 0.65s hold pickup, capped mastery, permanent bonuses, save IDs; `progression`. | Prerequisite graph, level gates, refinement, copy; T15. |
| 6, pp.15–17 | Core shield branches and exclusive skills | **Partial.** Seven JSON entries, Pipe unlock, Leaf compounding, Iron reduction, Balloon push, Dog counter. | Most listed shields; per-shield mesh/skills/base stats; T10, T15. |
| 7, pp.18–19 | Wrath tiers, corruption, recoil, ally anchoring | **Not started.** No corruption or curse code. | Life/status architecture, companion bond and story milestones; T20. |
| 8, pp.20–21 | Four-Hero upgrades, Vassal weapons, Class Up | **Not started.** Merchant sword tiers are not these systems. | Levels, upgrade data, economy, narrative unlocks; T19, T21. |
| 9, pp.22–23 | Naofumi, Raphtalia, Filo, Melty, Rishia progression | **Partial.** Naofumi + Raphtalia procedural models/behavior. | Filo/Melty/Rishia absent; production skins/voices/character arcs absent; T08–T11, T18. |
| 10, pp.24–25 | Rival heroes, Otherworlders, major antagonists | **Not started.** No rival/antagonist scene or AI. | Narrative and boss framework; T17, T20–T24. |
| 11, pp.26–27 | Seven interconnected open zones | **Partial.** `world.build` makes a compact forest/mine clearing and house overlay village. | No connected geography, interiors, highways, streaming, Cal Mira or living dungeon; T12–T13, T22–T24. |
| 12, p.28 | Bestiary tiers, factions, hazards | **Partial.** Balloon/dog/pup/invader/elite/Chimera behavioral variants. | Species asset/attack variety, factions, environmental hazards and resistance; T09, T17, T19. |
| 13, pp.29–31 | Prologue and Acts I–IV, 45–60h campaign | **Partial, very small subset.** Accelerated mine-to-Riyute chapter in `main.stage`/`campaign.tick`. | Summoning/betrayal, canonical quest order, duel, Filo, all later acts/cutscenes; T17–T24. |
| 14, p.32 | Persistent Dragon Hourglass, three-phase raid, civilian grades | **Partial.** 90s prep, two mob batches, elites, Chimera, shared safety and S–C result. | In-game day clock, real evacuation actors, timer-based grade, encounter definitions; T17. |
| 15, pp.33–34 | Reputation pricing, trading, alchemy, cooking, village rebuilding | **Partial.** Fixed village merchant, potion/one-herb brew, sword tiers. | Supply/reputation, copper/gold, travel/ambushes, cooking, building sim; T19, T21, T23. |
| 16, pp.35–36 | Holographic HUD, audio, difficulty, accessibility, postgame | **Partial.** Emerald panels, title art, two timing presets, mute, synthetic cues, result/retry. | Radial/3D tree, remapping/controller/options, mixed music/foley/voice, hard mode, NG+; T01, T10, T14, T25. |
| 17, pp.38–42 | Foundation/material/botanical/utility shield catalog | **Partial.** Small, Balloon, Pipe, Iron, Leaf data only. | Majority of catalog/utility mechanics; T15 and D03 conflict handling. |
| 18, pp.43–46 | Beast/serpent/avian/crest shield catalog | **Partial.** Black Dog shield/counter. | Serpent statuses, avian/crest growth and companions; T15, T18–T20. |
| 19, pp.47–49 | Soul/guardian/curse shields and loadouts | **Not started for specified branches.** Prototype Rift Chimera trophy is not a substitute for these forms. | Soul resource types, Guardian mechanics, Wrath and true eight-slot loadouts; T15, T20, T24. |
| 20, pp.51–52 | Black Dog, Spear duel, First Wave Chimera | **Partial.** Reduced-HP Dog, fear/pups and simplified Chimera; tested flow. | Duel absent, no encounter-specific cinematics/collisions, authored attacks/tails; T09, T17–T18. |
| 21, pp.53–55 | Bioplant, Dragon/Wrath, Soul Eater/Glass, Fitoria, Pope | **Not started.** Generic elite is not Soul Eater/Glass boss implementation. | T18–T20 and production boss framework. |
| 22, pp.56–57 | Whale/trio, Spirit Tortoise exterior/interior, Kyo finale | **Not started.** | Large-boss streaming, multi-target phases, travel/story; T22–T24. |
| 23, p.59 | Temperament, dialogue interrupts, world-state NPC memory | **Not started.** Toast strings are not a dialogue/narrative system. | T18, T21. |
| 24, pp.60–62 | Six key cutscene scripts | **Not started.** Title illustration is not a cutscene. | Actors/animation/camera/dialogue system; T08–T11, T18–T24. |
| 25, pp.63–64 | Campfire vignettes and contextual banter | **Not started.** No scene/trigger system or voice assets. | Trust/cooking/dialogue and sound pipeline; T14, T18, T21. |
| 26, pp.66–67 | Side quests and rewards/world effects | **Not started.** | Quest/world-state save architecture; T18, T21–T24. |
| 27, p.68 | Supporting NPC directory and recruitment | **Not started.** Anonymous vendor panel/citizens are not named NPC quest actors. | T12, T18, T21. |
| 28, pp.69–70 | Trade routes, cooking recipes, achievements | **Partial only in generic commerce.** Fixed merchant prices; no specified ledger/recipes/trophies. | T19, T21, T25. |
| 29, pp.72–73 | Painterly anime-3D, emotional palettes, kinesthetics, character progression | **Partial prototype presentation.** Procedural meshes, toon materials, grass, simple shadows/cape/arms, hit stop, title art. | Full 3D skins, facial work, authored locomotion/combat, hero shield morph, art-directed zones and effects; T06–T14. |
| 30, pp.74–75 | Balance metrics, four production phases, expansions | **Partial engineering only.** Rule/integration/bot tests and this roadmap. | Human balance/6–12min bosses, frame-time profiling, full production/certification/DLC; T01, T06, T25. |

GDD pp.1–3 and section divider pages describe scope; p.76 is a glossary, not an extra implementation chapter. The claimed 120+ catalog target is not a verified implemented count: JSON currently contains exactly seven forms.

## Compendium cross-check

| Reference | Current adoption | Gap / owner decision |
| --- | --- | --- |
| Ch.1, pp.1–2: low-spec workstation discipline | Local offline source, no cloud dependency | No OS power/pagefile settings were changed; those are not project prerequisites. |
| Ch.2–3, pp.2–4: engine/renderer/art choices | Godot Compatibility; prototype 3D | Owner now explicitly prioritizes full rigged anime-quality 3D. Use measured renderer tiers, not an automatic HD-2D conversion. |
| Ch.4–7, pp.4–6: asset/audio/tools directory | No listed third-party model/audio pack imported | Each asset/license must be checked independently. Directory claims are not redistribution permission. |
| Ch.8–9, pp.6–8: FSM, threat and companion AI | Timer states, threat dictionaries, one companion | Weapon lock/FSM/navigation/intercept and robust AI remain incomplete. |
| Ch.10, p.8: data-driven absorption/mastery | Seven-entry JSON; ID-based save | Prerequisites/base-stat template and scalable schema remain. |
| Ch.11, p.9: Air/Prison/wheel | Timer/position approximations, slow-motion list | Physical colliders, platforms and radial selection not built. |
| Ch.12, p.9: Curse Series | Not started | Needs T20; never label Dog counter as Wrath. |
| Ch.13, pp.9–10: economy/three-phase Wave | Fixed shop, short countdown, three phases | Persistent world clock, dynamic prices, authored rescue path needed. |
| Ch.14–15, pp.10–11: 12-week slice/optimization | Small chapter flow and grass MultiMesh | Object pooling, LODs, merged props, baked lights and measured targets mostly absent. |
| Ch.16, pp.11–12: scope/legal/publishing | Unofficial fan-project label; no monetization | No commercial/franchise clearance inferred from document. No release package certified. |

## Reconciled choices

See [DECISIONS](DECISIONS.md) for the authoritative log: D01 source authority; D02 chapter scope; D03 conflicting shield values; D04 hit stop; D05 renderer/art target; D06 simplified AI/collisions; D07 checkpoint policy; D08 accelerated boss/economy values; D09 rights/provenance; D10 handoff pause. New content should resolve source conflicts explicitly instead of silently treating every number as canonical.
