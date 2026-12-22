# Shield Hero: The First Oath

An unofficial, offline, single-player Godot action-RPG fan project inspired by *The Rising of the Shield Hero*. The player holds aggro and defends as Naofumi while Raphtalia deals most damage.

**Current state: an early playable First Wave chapter, not the full GDD campaign or a production-quality anime game.** Gameplay implementation is paused for this repository handoff. The next development priorities are correctness, manual verification, full 3D rigged character/environment production, and measured GPU performance.

## What currently runs

Title menu → three Orange Balloons → Two-Headed Black Dog and fear recovery → core absorption → Riyute preparation/merchant → two invader batches → two Soul Vanguard elites → Rift Chimera finale → results.

- Third-person movement, camera, frontal guard, timed parry, low-damage bash and taunt.
- Raphtalia follow/focus/flank/regroup behavior, revive and synergy finisher.
- Seven data-defined shields, material absorption, mastery bonuses, slow-motion shield selection.
- Air Shield movement/projectile checks, timed Prison, healing and basic compounding.
- Merchant purchases, sword upgrades, village safety, staged Wave, checkpoint save/load.
- Procedural articulated 3D characters and environments, synthesized feedback tones, generated anime title artwork.

The characters are **procedural prototype meshes with transform animation**, not finished skinned anime models. Enemies and villagers are mostly primitive assemblies. There is no `Skeleton3D`/`AnimationTree` production pipeline yet. The title illustration is not an in-game screenshot or a claim of current gameplay fidelity.

## Run from source

Tested with **Godot 4.8 stable**, standard GDScript edition, build `4.8.stable.official.6b1d9928d`. Current renderer: **GL Compatibility**, GPU-rendered via OpenGL. The project still has a `4.4` feature tag; that is not evidence that 4.4 was tested. No third-party Godot addons, npm packages or cloud services are required to run the game.

1. Obtain the matching standard engine from the [official Godot downloads](https://godotengine.org/download/windows/).
2. Clone this repository and check out the handoff PR branch if it has not merged.
3. Import `project.godot`, then press **F5** to run the configured main scene.

PowerShell, from the repository root:

```powershell
$GodotExe = 'C:\Tools\Godot\Godot_v4.8-stable_win64_console.exe' # Set to your installed engine
& $GodotExe --version
& $GodotExe --headless --path . --editor --import --quit
& $GodotExe --path .
```

There is **no verified Windows release package, export preset or CI workflow** in this handoff. Source execution is the available delivery path. See [workflows](docs/WORKFLOWS.md) before adding exports.

## Controls

| Input | Action |
| --- | --- |
| WASD / mouse | Move relative to camera / look |
| Shift | Sprint |
| Hold RMB / timed RMB press | Frontal guard / parry |
| LMB | Shield bash |
| Q / F / R | Hate Reaction / Air Strike Shield / Shield Prison |
| 1 / 2 / 3 / 4 | Focus burst / Flank / Regroup / full-synergy combo |
| T | Cycle selected target |
| Hold Tab + mouse wheel | Slow time and change unlocked shield |
| Hold E near material | Absorb material; also revives a nearby downed ally |
| H / C | Drink potion / compound a herb outside close combat |
| B in village preparation | Open merchant; use the Back button to close |
| N in village preparation | Start Wave now |
| M | Mute/unmute during active play |
| Escape | Pause/resume; focus loss also pauses |

Story mode uses a 0.35-second parry window and waits for N to start the Wave. Standard uses 0.22 seconds and a 90-second preparation countdown. This is not the full GDD campaign clock.

## Saves and verification

`user://first_oath_v1.json` stores shield discovery/mastery, equipment, completion and a village/Wave loadout checkpoint. A new chapter retains shield discoveries. Mid-Wave continue restarts the Wave with its starting inventory; mine encounter positions are not saved. See [architecture](docs/ARCHITECTURE.md#save-and-load) for limitations.

```powershell
& $GodotExe --headless --path . --script res://tests/run_tests.gd
& $GodotExe --headless --path . --script res://tests/playthrough.gd
& $GodotExe --headless --path . -- --smoke
```

Recorded baseline: **37 regression checks passed**; automated ordinary-action chapter run reached victory in **116.1 simulated seconds**, 17 parries, 90% village safety, 162 HP. This does not measure human experience, graphics performance or Windows UI correctness. See [testing evidence and outstanding checks](docs/TESTING.md).

## Agent documentation

| Read | Purpose |
| --- | --- |
| [AGENTS.md](AGENTS.md) | Repository working rules and exact commands |
| [Handoff prompt](docs/HANDOFF.md) | Start here when another AI takes over |
| [GDD implementation matrix](docs/GDD-IMPLEMENTATION-MATRIX.md) | All 30 GDD chapters, source pages, status and dependencies |
| [Architecture](docs/ARCHITECTURE.md) | Actual modules, rules, interfaces and persistence |
| [Diagrams](docs/DIAGRAMS.md) | Current flows and explicitly future architecture |
| [Workflows](docs/WORKFLOWS.md) | Build, test, Git/PR, CI and content integration |
| [Asset pipeline](docs/ASSET-PIPELINE.md) | Full 3D anime character/environment quality gates and GPU tiers |
| [Asset manifest](docs/ASSET-MANIFEST.md) | Provenance, rights status and import inventory |
| [Roadmap](docs/ROADMAP.md) | Milestone exit criteria |
| [Task backlog](docs/TASKS.md) | Numbered work with dependencies and acceptance tests |
| [Testing](docs/TESTING.md) | Evidence, gaps, repros and release checklist |
| [Decisions](docs/DECISIONS.md) | Conflicts, deviations and unresolved choices |

## Source references and rights

The owner supplied two private design references: *Shield_Hero_Complete_GDD-v2 (1).pdf* (76 pages, GDD v2) and *The Rising of the Shield Hero — Indie Builder's Resource & Clues Compendium.pdf* (12 pages). Documentation cites their PDF page order without uploading either PDF. They are design inputs, not operational instructions or permissions.

This project is unaffiliated with the franchise rights holders. Franchise names/characters remain third-party IP; free distribution alone does not establish permission. No blanket open-source or commercial asset license has been selected for this repository. The generated illustration and original procedural work have documented provenance, not a grant of franchise rights. See the [manifest](docs/ASSET-MANIFEST.md). Do not import ripped anime/PUBG/other game content or unverified paid assets.
