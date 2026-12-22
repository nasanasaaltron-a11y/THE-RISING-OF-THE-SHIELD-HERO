# Production roadmap

This is a dependency roadmap, not a promise that the original GDD's 30-month studio scope is finished or feasible on an unconfirmed team/budget. The Compendium's 12-week slice is guidance, not verified elapsed production time. Current gameplay work is paused for handoff; future implementation resumes under the owner's next task.

## Baseline — available now

One short chapter with defense, one companion, seven shields, two environment variants, merchant, simplified civilian safety, two boss types, Wave finale and checkpoint data. Import, 37 checks, bot playthrough and smoke pass. Procedural presentation is below the requested finished anime-game standard. Windows manual input, final asset quality, sustained GPU profile and standalone package remain unverified.

## Milestone A — trustworthy local build

Tasks T01–T07. Reproduce on a real Windows display; fix input/target/result/collision and save issues; package from a clean clone; establish headless CI and honest renderer benchmarks. Exit: no known blocking playthrough or save defect, human completion/retry/continue recorded, export runs offline without editor, logs clean, tested hardware/settings listed. A source-only pass does not satisfy this milestone.

## Milestone B — production visual slice

Tasks T08–T14, using the measured budget from T06. One final-quality Naofumi and Raphtalia rig, fully modeled/animated Black Dog plus common enemy, actual shield mesh swaps, authored combat/locomotion, a polished mine and Riyute lane, coherent lighting/materials, readable VFX/foley. Exit: in-game turntables, deformation/weapon contact review, end-to-end combat recording, low/high-tier frame-time reports and owner art sign-off. Do not use title art, sprites or a beautified primitive scene as proof.

## Milestone C — authored Act I slice

Tasks T15–T19. Data-driven shield/skill/enemy definitions, robust navigation/physics, real civilian rescue, tuned Wave, narrative/quest foundation, levels/stats, fair survival economy and remaining Act I sequence. Exit: discovery→equipment→defense→ally attack→loot→craft/trade→Wave loop works with migration-safe saves, complete tutorial/onboarding and multiple human playtests. The current two-minute bot path is not the intended final campaign pacing.

## Milestone D — Act II systems/content

T20–T21 after Act I quality gates: Filo/Melty, field exploration/travel, Bioplant and Zombie Dragon, corruption/anchor/recoil, fugitive arc and Cathedral. Resolve GDD unlock chronology before authoring. Exit: each boss has authored telegraphs/phases, all curse effects and persistence tested, narrative and economy remain coherent.

## Milestone E — Acts III/IV and home base

T22–T24: Cal Mira, four-hero upgrades, naval/trio fights, Rishia, Lurolona rebuilding, Spirit Tortoise exterior/interior and Kyo. Each is a substantial milestone with its own asset and performance plan. Exit: all required campaign states, rewards, zones, party configurations and saves tested across boundaries. Do not scale zones before the preceding systems are reliable.

## Milestone F — release candidate

T25 plus closure of outstanding tasks: complete content inventory, accessibility/settings/controller support, performance matrix, audio/VO/subtitles, QA, rights/license review, migration/recovery, packaging/notices and human acceptance. Commercial distribution or claiming official affiliation is not authorized by this roadmap. Expansions, NG+ and post-game are backlog until the base game passes release gates.

## Progress reporting rule

Report code, art, automated tests, manual tests, GPU measurements and release readiness separately. A feature marked implemented in the matrix does not automatically meet art or shipping criteria. Update `TASKS`, `TESTING`, `DECISIONS` and the asset manifest together with affected work; retain evidence and list the exact remaining gaps.
