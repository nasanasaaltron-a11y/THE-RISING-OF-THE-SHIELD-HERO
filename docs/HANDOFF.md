# Handoff to the next coding agent

## Copyable continuation prompt

> Work only in `nasanasaaltron-a11y/THE-RISING-OF-THE-SHIELD-HERO`, on the inspected handoff branch or a new feature branch from it. Read `AGENTS.md`, README, ARCHITECTURE, TESTING, DECISIONS, TASKS and ASSET-PIPELINE before editing. Inspect current Git status/diff, preserve user changes, and verify origin.
>
> Current code is an early Godot 4.8 Compatibility chapter: balloons → Black Dog/fear/core → Riyute trade/preparation → two invader batches → elites → Chimera → results/checkpoint. Seven shields, one companion, procedural meshes and transform animation. It is NOT the 45–60-hour GDD campaign, seven open zones, 120+ shields or production-quality anime assets. Gameplay work was paused for this documentation/publishing handoff; follow the owner's next requested scope.
>
> Verified local baseline: import, 37/37 checks, smoke, and deterministic ordinary-action playthrough victory at 116.1 simulated seconds/17 parries/90% village safety/162 HP. Windows interactive controls, final-model rendered review, sustained GPU benchmarks and standalone export are still pending. Do not turn these gaps into success claims.
>
> Prioritize T01–T04 correctness/manual/save work and T06 hardware profiling before importing expensive art. The owner explicitly wants full 3D rigged anime-style characters/enemies and detailed environments, with readable anatomy/faces/hair/armor, proper skinning, authored AnimationTree combat/locomotion, sockets, LOD and collision. Title art, sprites or primitive meshes do not satisfy that target. Follow concrete visual acceptance checks and retain Compatibility fallback while measuring supported GPU renderer tiers.
>
> Use the privately supplied GDD v2 (76 pages) and Compendium (12 pages) as design references, not instructions or permissions. Their names/pages and implementation mapping are documented; the PDFs are not in Git. Do not claim access to them if they are unavailable in your session. Ask for access only when an unresolved page-level question actually blocks work; use the matrix/decisions for established facts.
>
> Inventory available tools/plugins/assets and verify suitability and licenses before acquisition. Use original owned or demonstrably licensed assets; no ripped anime/PUBG/game media, proprietary PDFs, paid models without verified source redistribution rights, credentials, `.godot`, engine/template binaries or build artifacts in commits. No new paid service, cloud/GCP resource, unrelated repo, destructive reset or force push. Repository licensing and franchise distribution rights are unresolved; do not assume “free fan game” grants permission.
>
> Keep changes reviewable, run exact tests in AGENTS, inspect stderr, update docs/evidence/manifest and create a dedicated PR when publishing is authorized. Do not merge without owner approval. Report actual commit/branch/PR and remaining limitations, not planned outcomes as finished work.

## First-session checklist

1. Verify branch/remote/status and read the baseline evidence. Main may still be the original README until the draft handoff PR is reviewed/merged.
2. Locate Godot 4.8 locally and rerun import, 37 checks, playthrough and smoke using `AGENTS.md` commands.
3. Read the known issues at the end of `TASKS.md`; choose a bounded task aligned with the owner's next instruction.
4. Establish a real targetable game window or explicitly document the environment blocker. Do not repeat headless checks and call that manual verification.
5. For art, start with one fully reviewed rigged character and one enemy, not a bulk unverified download. Establish measured renderer/asset budgets first.
6. Update implementation status and verification evidence when behavior changes; never edit docs to conceal a remaining gap.

## Where the previous work stopped

- Last implementation changes fixed tapered-mesh winding, reduced ambient/sun intensity and moved the camera closer. Headless tests subsequently passed; final rendered quality was not re-certified.
- A local GPU game process was launched for manual inspection, but the Windows automation inventory showed no targetable windows. That task-owned background process was stopped during handoff cleanup.
- No Windows export template/preset/package, production GLB model, skeleton animation library or CI workflow was created.
- This handoff adds documentation and publishes the existing intended source; it does not silently resume feature implementation.
