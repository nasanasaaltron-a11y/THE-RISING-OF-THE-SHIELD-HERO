# Current architecture

This describes the code in this handoff. Proposed refactoring is labeled **future**. The project is a compact prototype with tightly coupled runtime construction, not a finished production framework.

## Files and ownership

| File | Type / entry point | Actual responsibility |
| --- | --- | --- |
| `project.godot` | Godot config | Main scene, 1280×720 design viewport, Compatibility renderer, 60 Hz physics |
| `scenes/main.tscn` | `Node3D` | Only authored gameplay scene; attaches `main.gd` |
| `scripts/main.gd` | `Node3D`, `_ready`, `_physics_process`, `_unhandled_input` | Builds world/actors/HUD; input; camera; hero movement; companion AI; direct combat callbacks; skills, pickups, audio and completion |
| `scripts/combat.gd` | `RefCounted` | Hero HP/SP, guard age, recovery, parry/block/hit resolution, synergy |
| `scripts/progression.gd` | `RefCounted` | Reads shield JSON; unlocks, mastery, bonuses, version-1 persistence |
| `scripts/campaign.gd` | `RefCounted`, `game` back-reference | Village replacement, economy, wave state, projectiles, safety/evacuation, checkpoint inventory |
| `scripts/enemy.gd` | `Node3D`, `tick`, `take_damage` | Threat selection, approach/windup/strike, stagger/prison, boss threshold adds, enemy visuals |
| `scripts/character.gd` | `Node3D`, `build`, `animate` | Procedural tapered meshes, eye/hair details, named transform pivots, sine locomotion, attack/cape movement |
| `scripts/world.gd` | `RefCounted`, static `build` | Mesh-built forest/mine, optional village houses, sky/sun/fog, grass MultiMesh, distant castle |
| `scripts/art.gd` | `RefCounted`, static helpers | Toon materials, meshes, rings, primitive humanoid/dog assemblies |
| `scripts/hud.gd` | `CanvasLayer`, `_process` | Polls state into controls, menu/title art, pause/result/shop panels |
| `data/shields.json` | Seven objects | Stable shield IDs and current stats/material matching |
| `tests/run_tests.gd` | `SceneTree` | 37 rule/progression/integration checks |
| `tests/playthrough.gd` | `SceneTree` | Deterministic simulated chapter using normal actions |

There are no autoloads, network calls, backend, account system, plugin/addon dependencies, imported GLB/VRM models, physics actor scenes or event bus.

## Runtime tree and time

`Main` owns scenery, hero/ally visual roots, camera, dynamic enemies, pickups, barriers, ring effects, audio and HUD. The rules/progression/campaign objects are references, not scene nodes. Village entry queues old scenery for deletion and constructs a replacement.

The main physics step runs at configured 60 Hz. It returns early when not running, paused, shopping or finished. Local `dt` is multiplied by 0.15 while the shield list is open and by 0.05 during a 0.12-real-second hit stop. This is **not** global `Engine.time_scale`; HUD process/timers can run separately. Movement, enemy/ally AI, cooldowns, projectiles and campaign time use this local step. Notice duration uses unscaled delta. Input release and focus-loss behavior require manual verification.

Hero/ally/enemy positions are `Node3D` transforms with hand-written checks. Hero bounds are x ±18, z −19..17. Village buildings use rectangular exclusions; Air Shield uses local-space x/z bounds. No gravity, `CharacterBody3D`, collision layers, navigation mesh, camera sweep or physical shield hitboxes exist. Environment decoration is generally non-colliding.

## Chapter stages

| `main.stage` | Entry and exit |
| --- | --- |
| 0 | New chapter spawns three balloons. Clearing all starts stage 1. |
| 1 | Black Dog; Raphtalia is afraid. Three consecutive defended hero hits clear fear. Main boss and pups must all die. |
| 2 | Wait for the current run's core pickup (`core_collected`), not merely a prior unlock. |
| 3 | Build village; restore party, add preparation rewards for fresh entry. Merchant and crafting. Standard countdown 90s; Story waits for N. |
| 4 | Wave phase 1: two batches of four invaders. |
| 5 | Phase 2: two projectile-firing elites. |
| 6 | Phase 3: 1,350-HP Chimera; below 50% spawns elite + invader. All surviving enemies must die. |
| 7 | Award 200 silver and Chimera shield; completion flag/results. |

Five stationary civilian representations are hidden one every 12 simulation seconds. Attacks use a shared village target and safety pool, not individual NPC pathfinding/HP. Village zero or hero zero fails. Final victory sets evacuation count to five. Grade uses safety and parries; clear time does not affect grade yet.

## Player defense and skill rules

`combat.State` defines MOVE/GUARD/PARRY/BASH/STUN/CAST. MOVE/GUARD/PARRY are derived by `tick`; bash and guard-break recovery temporarily override. CAST is declared but not used as an exclusive skill state. This is not a full FSM.

- Guard rising edge resets `guard_age` if not recovering. A frontal hit requires direction dot facing > 0.3; guard facing follows camera yaw.
- Parry window: Standard 0.22s, Story 0.35s. Parry costs no SP, restores 15 (cap 100), adds 25 synergy and deals no HP damage.
- A late guard needs 8 SP. Damage is `max(1, raw - mastered_defense * 0.15) * (1 - shield_reduction)`. Most shields reduce 80%, Iron 88%, Chimera 86%.
- Insufficient guard SP causes 0.8s stun/recovery and full post-defense damage. Unguarded/back hits apply damage without that stun.
- SP regenerates 2/s while guarding and 8/s otherwise, including combat. Max hero HP is 180 plus mastered HP bonus.
- Melee parry callback adds enemy threat +60, staggers 3s, awards 12 mastery and applies presentation feedback. Black Dog equipped adds `20 + mastered_defense * 0.5` counter damage before enemy stagger multiplication.
- Standard melee block awards 5 mastery and +20 threat. Balloon block pushes small enemies 2 units. Defeats award 10 mastery. Stagger multiplies **all** incoming enemy damage by 1.5, including counters; this exceeds a strict party-only reading of the GDD.

| Skill | Cost / cooldown | Actual effect |
| --- | --- | --- |
| Bash | 5 SP / 0.65s | 2 damage, +40 threat, at least 0.5s stagger within 3 units/frontal cone; 0.22s recovery |
| Hate Reaction | 10 SP / 12s | Within 15 units raises hero threat above ally +150, forces 12s, interrupts existing windup |
| Air Shield | 15 SP / 6s | Requires Pipe unlock; box 4 units ahead lasts 8s; movement and bolt point checks; not walkable physics geometry |
| Prison | 35 SP / 22s | Selected target `prison=8`; decorative six walls; no distance check, physical cage or Change Shield |
| Focus | no SP / 6s | Ally within 3 units, alive and unafraid; immediate 45 damage; command itself selects focus behavior |
| Combo | 100 synergy | Immediate stagger and 120 base ally damage; no range validation or cinematic invulnerability |
| Potion | one potion / 2s | Restore 35% hero max HP |

## Companion and enemy behavior

Raphtalia defaults to selected/nearest enemy, approaches an offset, attacks for `20 + 6*sword_level` every 0.85s when within 2.5. Flank chooses another nearest enemy when available; regroup follows the hero. Fear suppresses attacks. Downed ally lies sideways and E within 3 units immediately revives to 70 HP. No revive channel, trust simulation, autonomous evasion or NavigationAgent is implemented.

Enemy state consists of `winding`, `timer`, `forced`, `stagger`, `prison`, `phase_two`. While not winding, threat selects hero/ally; Wave enemies also prefer village when its threat exceeds both and evacuation is incomplete. Target is normally locked through windup. Taunt overrides/interrupts it. Approach stops at kind-specific range, windup rings/countdown indicate the hit, range is rechecked at impact, then cooldown runs. Stagger/prison cancel windup and defer threshold phase logic until immobilization ends.

Black Dog has 720 HP and spawns two 75-HP pups at 60%. Chimera has 1,350 HP, a larger range and a half-health reinforcement phase. These are accelerated prototype values. Elite bolts travel at 8 units/s with 4s lifetime, point-sampled hit checks and no swept collision. Bolt parries resolve hero rules but do not run the full melee stagger/threat/counter callback; unify this before scaling combat.

## Shields and economy

Definitions contain `id`, `name`, `material`, `reduction`, `bonus_def`, `bonus_hp`, `color`, `description`. Discovery matches a material string; duplicate absorption adds 5 mastery. Mastery caps at 100. `bonus(stat)` derives permanent values by summing mastered definitions; it does not repeatedly mutate base stats. Unknown definitions fall back to Small Shield. There is no prerequisite graph, required level, refinement system or full stat schema.

The Tab UI is a vertical list with scrolling, not the GDD's eight-sector radial wheel. Switching the definition does not swap the new hero's 3D shield mesh/material. Several JSON presentation fields are currently descriptive only.

Village merchant: potion 12 silver, herb 5, sell potion 8, sword tier 60 (max 3), pipe unlock 15, rest 15. A herb becomes a potion with Leaf unlocked and no enemy within 8 units; water is implicit. No dynamic supply/reputation, copper/gold conversion, travel, cooking or caravan. Costs and enemy stats are mostly hardcoded.

## Save and load

`progression.save_path` defaults to `user://first_oath_v1.json`. On Windows the default Godot location is under `%APPDATA%/Godot/app_userdata/Shield Hero - The First Oath/`. Tests use a separate temporary test filename for roundtrip checks. No saves belong in Git.

```json
{
  "version": 1,
  "unlocked": ["small", "pipe"],
  "mastery": {"small": 20, "pipe": 100},
  "equipped": "pipe",
  "completed": false,
  "checkpoint": 4,
  "inventory": {"coins": 80, "sword": 2, "herbs": 3, "potions": 6, "story": true}
}
```

Allowed checkpoints are 0 (no village continue), 3 (village), 4 (Wave start). `begin_wave()` snapshots inventory; mid-raid saves reuse it, preserving starting consumables on retry. After victory checkpoint is 3, so continue returns to village. Positions, HP/SP, active enemies, timers, civilian status, hero parry statistics, mute and camera are not persisted. Shield progress is retained by New Chapter; completed is not explicitly reset there.

Load rejects unknown schema versions and non-dictionary/non-array roots, filters shield IDs, clamps mastery and inventory, and restricts checkpoint values. Writes are direct, not atomic; no backup, migrations or recovery UX. Wave `restore()` sequencing and repeated saves still need broader tests: `begin_wave()` snapshots, while `save_checkpoint()` delegates actual serialization. Do not assume restart safety from the basic roundtrip alone.

## Interfaces and future separation

Current cross-module calls: `game.enemy_strike(enemy,target,damage)`, `game.enemy_defeated(enemy)`, `game.spawn_enemy(kind,pos)`, `game.barrier_blocks(pos)`, `game.message(text,duration)`, `campaign.position_for(target)`, `campaign.trade(action)`, `progression.absorb(material)`. Modules access mutable `game` properties directly. HUD polls in `_process`; there are no custom gameplay signals.

**Future:** create typed actor scenes with physics bodies, presentation adapters with skeleton/AnimationTree, a common DamageEvent/DefenseResult path, lifecycle signals, serializable encounter definitions and checkpoint service. Keep rule tests and current chapter runnable during each extraction. See [diagrams](DIAGRAMS.md) and [tasks](TASKS.md).
