# Verification evidence and open gates

## Handoff baseline

Verification was rerun from the actual source tree during documentation handoff, using Windows PowerShell and **Godot 4.8 stable standard GDScript** (`4.8.stable.official.6b1d9928d`). Source at this stage has no external addons or model dependencies. These are local results, not GitHub Actions results.

| Check | Recorded result | What it establishes |
| --- | --- | --- |
| Engine `--version` | `4.8.stable.official.6b1d9928d` | Exact engine tested |
| Headless editor import | Exit 0; import completed | Resources/scripts import locally |
| `tests/run_tests.gd` | **37 checks, 0 failures**, exit 0 | Listed rule, data and integration assertions below |
| `tests/playthrough.gd` | **Victory**, 116.1 simulated seconds, 17 parries, village 90%, hero 162 HP, exit 0 | Deterministic ordinary-action driver reaches chapter end |
| `-- --smoke` | Exit 0, no startup script errors in captured output | Startup and approximately two seconds of headless scene execution |
| Earlier GPU launch | OpenGL 3.3 Compatibility on `AMD Radeon(TM) Graphics`; opening screenshot produced | The renderer initialized and an earlier scene was rendered; not benchmark or final art approval |
| Latest manual Windows UI | **Incomplete**; targetable window list was empty, work interrupted | No certified click/keyboard/menu/export result |
| Final-model rendered acceptance | **Pending** after mesh-winding/light/camera adjustments | Do not infer appearance from headless tests |
| Export/package | **Not performed / not configured** | No distributable binary claim |
| GPU performance matrix | **Pending** | No sustained 30/60 FPS claim |
| Mermaid diagrams | **6/6 rendered successfully** with Mermaid CLI 12.2.0 | Flowcharts, state and sequence diagrams parse and render locally |
| Markdown links/fences | **13 Markdown files, 26 relative links, zero errors** | Local link targets/anchor and fenced-block balance checks |

## Commands

Run from repository root using the engine path configured in `AGENTS.md`:

```powershell
& $GodotExe --headless --path . --editor --import --quit
& $GodotExe --headless --path . --script res://tests/run_tests.gd
& $GodotExe --headless --path . --script res://tests/playthrough.gd
& $GodotExe --headless --path . -- --smoke
```

Capture stdout/stderr, `$LASTEXITCODE`, engine build, commit and environment. Inspect logs even after zero exit. Avoid concurrent tests that touch the same save path; current regression test uses a dedicated temporary file while integration/bot disable checkpoint writes. Generated source import metadata should remain tracked; imported cache does not.

## What the 37 checks cover

- Fresh frontal parry; zero damage/+15 SP; late guard; 80% reduction; back attack bypass; SP break and recovery; no casting while stunned; Iron 88%; Story window.
- Unknown material handling; Pipe unlock; duplicate discovery protection; permanent mastery after switching; mastery cap/no repeated permanent bonus.
- Save write and equipment/checkpoint/inventory roundtrip; selected invalid save fields sanitized.
- Three-balloon entry; Air cost/barrier point test; Prison duration/cost; forced taunt target.
- Mine stage transition; fear cleared by three defended hits; boss threshold pups after stagger expires; core pickup gating even with previously unlocked shield.
- Village/civilian construction; paid sword upgrade and insufficient funds; Wave first spawn; village targeting/damage; two-batch progression; projectile creation; final boss spawn; victory/reward/completion.

Integration checks deliberately use direct enemy damage to reach transitions quickly. They are not a natural playthrough. An initial failure in the boss-add assertion was corrected by allowing the existing three-second stagger to expire before evaluating its phase threshold; no gameplay fix was hidden in that assertion change.

## What the automated playthrough does and does not prove

The bot disables automatic physics processing and advances the real main step at 1/60s. It supplies movement keys, camera facing, guard timing, taunt, focus, combo, healing, merchant choices, core interaction and revive when needed. It **does not inject enemy damage, hero HP or reward currency**. Campaign save writes are disabled. It is deterministic and effectively an expert timing policy; not a human usability test.

Observed simulated progression:

```text
Stage 0   0.0s    HP 180   parries 0   potions 3
Stage 1   9.7s    HP 164   parries 2   potions 3
Stage 2  36.1s    HP 148   parries 10  potions 3
Stage 3  37.4s    HP 180   parries 10  potions 3
Stage 4  37.4s    HP 180   parries 10  potions 12
Stage 5  62.8s    HP 164   parries 11  potions 12
Stage 6  79.3s    HP 141   parries 11  potions 11
Victory 116.1s   HP 162   parries 17  village 90%
```

Simulation time is not wall-clock execution time or playable campaign length. Bot success does not prove native mouse capture, Control focus routing, layout, audio, GPU performance, full collision robustness, all save resume paths or final asset quality.

## Required manual test pass

1. Fresh test profile: import, launch, inspect title texture and all text/buttons at 1280×720 and 1920×1080. Select each difficulty. Confirm Continue disabled without a village/Wave checkpoint.
2. Start, move/rotate, sprint, target-cycle, guard/bash/parry from front and rear. Click HUD areas and return to combat; confirm no stuck mouse or held actions. Escape, focus switch, resume, Tab hold/scroll/release.
3. Absorb all camp supplies and drops; equip each shield; verify actual effects and document missing visual swaps. Brew near/far from enemies; heal at low/full HP; revive companion; test all command states.
4. Trigger Dog fear, three defenses, stagger, threshold adds, death and core pickup. Ensure prior unlock cannot bypass this run's objective.
5. Enter village; buy/sell/upgrades/insufficient funds/max tier; close shop with button; inspect camera/building collisions and companion route. Standard countdown and Story manual N both work.
6. Defend villagers through all phases, intercept bolts, use Prison/barriers, finish boss and inspect grade/results. Fail hero and village separately; test simultaneous last-hit conditions.
7. Save/quit from village and during Wave, restart process and Continue. Confirm preserved starting Wave inventory and explicit reset of encounter state. Test victory→continue and new chapter retaining shields. Protect real saves.
8. Repeat in exported release folder without engine/editor/cache once T05 exists. Verify offline launch, write permissions, bundled JSON/texture/notice files and errors.

## Visual/performance and content gates

Use [ASSET-PIPELINE](ASSET-PIPELINE.md) for turntables, deformations, contact frames, readability, scene views and GPU route capture. Run 30/60/120-rendered-FPS timing comparisons with fixed simulation; profile actual target hardware. Do not present the generated title image as runtime quality evidence. Full campaign mechanics not in the implementation matrix cannot be marked tested.

## Documentation verification record

All six fenced Mermaid blocks were extracted and rendered to SVG with Mermaid CLI **12.2.0**, using installed Microsoft Edge as its headless browser. One sequence-message semicolon initially caused a parser error; the message was rewritten in plain language and rerendered successfully. Final result: six successful renders, no remaining syntax failure. Generated SVGs and npm/browser/tool caches remain outside Git.

A local Markdown check inspected 13 documentation files, found 26 relative links, verified their file/anchor targets, checked balanced fenced blocks and returned zero errors. Shield JSON also parsed with exactly seven unique IDs. These checks do not validate future architecture implementation or every external website. Git whitespace/staged-file review is performed separately before publication. Documentation tooling is not a runtime dependency.
