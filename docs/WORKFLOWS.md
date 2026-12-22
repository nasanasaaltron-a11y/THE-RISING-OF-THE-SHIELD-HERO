# Development and publishing workflows

## 1. Clone and orient

```powershell
git clone https://github.com/nasanasaaltron-a11y/THE-RISING-OF-THE-SHIELD-HERO.git
Set-Location THE-RISING-OF-THE-SHIELD-HERO
git fetch origin
git status --short
git branch -a
```

Check out the handoff branch from its PR if main still contains only the initial README. Read `AGENTS.md` and `docs/HANDOFF.md`. Confirm origin before any push. Do not overwrite local changes when switching branches.

## 2. Import and run the existing source

Use standard Godot **4.8 stable**. No Blender, npm, backend or paid service is required for this current source. Set the executable path to the installed engine, not a path copied from another workstation.

```powershell
$GodotExe = 'C:\Tools\Godot\Godot_v4.8-stable_win64_console.exe'
& $GodotExe --version
& $GodotExe --headless --path . --editor --import --quit
& $GodotExe --path .
```

Alternatively import `project.godot` in the editor and use F5. Main scene is `scenes/main.tscn`. See [Godot command-line documentation](https://docs.godotengine.org/en/stable/tutorials/editor/command_line_tutorial.html) for platform-specific invocation. A Linux command substitutes the installed `godot` executable for PowerShell's `& $GodotExe`.

## 3. Verification gate

```powershell
& $GodotExe --headless --path . --script res://tests/run_tests.gd
& $GodotExe --headless --path . --script res://tests/playthrough.gd
& $GodotExe --headless --path . -- --smoke
git diff --check
```

Check each exit code and logs independently. Godot can emit script errors with a zero process status in some invocation paths. Require no unexpected `SCRIPT ERROR`, `ERROR`, `FAIL` or orphan/leak warning, plus expected completion output. Keep logs outside tracked source. Tests intentionally disable campaign writes in integration/bot runs; regression roundtrip uses `user://regression-test-only.json` and removes only that test file. Do not delete a real user's saves to obtain a clean run; use an isolated OS/test profile or a test-specific save override.

For rendering, UI and controls follow the manual checklist in [TESTING](TESTING.md). `-- --capture` currently runs the opening and writes a PNG **one directory above the project** after about one second, then quits. It is a developer helper, not a benchmark/export test; do not run headless for its screenshot. Do not commit its output as production quality evidence.

## 4. Export/release workflow — not configured yet

There is currently no `export_presets.cfg`, binary, release ZIP, installer or signed build. The editor running a source project is not a certified standalone export. To implement T05:

1. Obtain matching 4.8 export templates from the official source; keep them outside Git.
2. Create and review a Windows Desktop x86_64 preset in Godot. Configure only intended resources, exclude tests/docs/art-source if appropriate, and leave signing secrets outside tracked settings.
3. Store the non-secret preset, create ignored `builds/`, and then use the following **only after that preset exists**:

```powershell
New-Item -ItemType Directory -Path builds -Force | Out-Null
& $GodotExe --headless --path . --export-release 'Windows Desktop' 'builds/FirstOath.exe'
```

4. Test the exported game in a fresh folder without the editor/cache, offline, using actual keyboard/mouse. Verify included title texture, JSON definitions, saves/retries, audio and all stages. Check crash logs, missing import dependencies and renderer compatibility.
5. Include applicable engine/third-party notices and asset rights records. Record build hash, commit, engine, test result and known limitations. A download must not be called a complete 45–60-hour game.
6. Publishing a release or installer is a separate owner-approved step. Do not upload engines/templates, private documents or restricted asset source.

## 5. Branch, commit and review

Use a dedicated descriptive branch, for example `codex/first-wave-agent-handoff`, based on the inspected existing branch. Do not force-push or unexpectedly replace main. Before staging, inspect untracked files as well as `git diff` (which alone does not show untracked implementation).

```powershell
git status --short
git diff
git add README.md AGENTS.md docs
# Add intended source paths explicitly after reviewing them.
git diff --cached --stat
git diff --cached --name-only
git diff --cached --check
```

Scan staged content for credentials, private paths/documents, unknown binaries, engine/build/cache files, unlicensed assets and unrelated work. Commit only intended safe files. Use the existing configured author identity; do not invent another person's identity. Push the feature branch, create a draft PR against the inspected default branch, and verify both remote SHA and PR head. Never claim published based only on a successful local commit. Do not merge automatically.

PR description should state current behavior, prototype limits, actual tests, asset provenance and what still needs manual review. Keep GitHub messages within the owner's authorization; no unrelated email/chat messages.

## 6. CI proposal — not installed

T07 should add an isolated headless job that pins an approved engine version, imports from a clean clone, runs both scripts and startup smoke, scans logs and attaches reports. Use least-privilege repository read access and no cloud credentials. Cache only reproducible import data keyed by engine/OS/import configuration. Do not cache user saves or credentials. Pin third-party actions to reviewed versions/commits and retain their attribution/licenses.

A separate self-hosted or approved GPU job/manual lane must cover rendered input, target-device profiling and exported binary checks. Headless Linux success is not Windows GPU support. A PR with no Actions workflow must not display a fabricated green CI claim.

## 7. Asset integration

Follow [ASSET-PIPELINE](ASSET-PIPELINE.md): inventory → license/provenance gate → style approval → model/UV/materials → skin/rig → clip library → GLB import → inherited actor scene → attach-point/AnimationTree adapter → hitbox synchronization → LOD/collision/profile → regression and rendered acceptance → manifest update → review.

Keep gameplay and presentation authority distinct. A guard pose must correspond to the true frontal cone; a clip should not award damage twice. Re-import must preserve gameplay nodes and stable references. Test each asset with the same renderer profiles before importing dozens of variants. No blanket download of the resource-directory links in the PDFs.

## 8. Documentation and diagrams

Keep links relative in repo Markdown. Fenced Mermaid diagrams live in `docs/DIAGRAMS.md`; label future architecture. Validate them locally with Mermaid CLI (`mmdc`) in a temporary tooling directory, not as a runtime project dependency. For example, extract each fenced block into `.mmd`, then run:

```powershell
mmdc -i diagram.mmd -o diagram.svg
```

Do not commit npm/Chromium/tool caches or generated diagram files unless deliberately requested. Record parser/render versions and actual outcomes in TESTING. If renderer setup is unavailable, report that gap instead of claiming diagrams were rendered.
