# Full 3D anime production pipeline

## Visual contract

The owner's target is a high-quality, fully rendered 3D anime action RPG: recognizable characters with believable anatomy, expressive faces, detailed hair/armor, authored animation and cohesive environments. Modern anime games may be used as fidelity/readability references, not as asset sources. Do not copy PUBG or other proprietary models, textures, animation files, sound, UI or extracted anime media.

**Current assets do not meet this target.** `character.gd` builds tapered/spherical parts and animates rigid transform pivots. `art.gd` constructs enemies/citizens from primitives. The forest and village are procedural scene blockouts with decorative detail. Title artwork is a generated 2D menu image; it is neither a 3D character asset nor gameplay footage. The next visual milestone requires real skinned meshes and animation, not a sprite replacement.

## Inventory and rights gate

Before acquisition, inventory installed DCC tools, Godot addons, connected plugins, existing project assets and available export formats. During this handoff Godot 4.8 was available locally; Blender was not found on PATH or in its usual Program Files folder. No imported model/animation pack or Godot addon exists in the repository. Connected service availability does not establish suitability, ownership or license.

For every candidate, record author/provider, exact source URL or internal origin, version, license text, purchase/ownership evidence where applicable, model/texture/animation redistribution permissions, attribution, modification limits and source-file rights in [ASSET-MANIFEST](ASSET-MANIFEST.md). Separate component rights: a model license may not cover its clothing, texture, mocap, voice or franchise likeness. Prefer owner-authored or demonstrably authorized original assets. Reject ripped game/anime content, unclear free downloads and paid assets without verified repository redistribution permission. Do not upload the private PDFs. Do not install paid services or provision cloud/GCP compute to produce assets.

## Proposed source layout

These directories are **future**, not currently populated:

```text
assets/characters/naofumi/{model,materials,textures,animations}/
assets/characters/raphtalia/{model,materials,textures,animations}/
assets/enemies/{balloon,black_dog,invader,soul_vanguard,chimera}/
assets/environments/{mine,riyute,shared}/
assets/vfx/{guard,parry,barrier,rift}/
assets/audio/{combat,ambience,music,ui}/
scenes/actors/{player,companion,enemies}/
scenes/worlds/{mine,riyute}/
art-source/                 # Only owned, appropriately licensed source; use LFS if agreed
```

Track redistributable `.glb`, textures, `.tscn`, materials, clips and source `.import` settings. Track `.gd.uid`. Never track `.godot/`, tools, export templates, local bake cache, private credentials or license-restricted source. Do not configure LFS for existing content without checking repository support and history impact.

## Character modeling and skinning

1. Approve front/side/back and face references at game camera distance. Define age/presentation and costume version intentionally; do not infer growth thresholds from conflicting GDD sections. Current phase does not require all age variants.
2. Author clean, full-volume anatomy, hands and readable facial planes. Naofumi needs dark layered hair, expressive green eyes, fur-collar cape, fitted armor and the gemmed shield. Raphtalia needs chestnut hair, expressive eyes, ears/tail, modest travel armor and a sword. Preserve distinct silhouettes from front, rear and 3/4 views.
3. Build intentional topology around shoulders, elbows, knees, hips, mouth/eyelids and hair roots. Use shaped hair clumps with controlled cards where needed, not many opaque cones or excessive overlapping transparent planes. Create inner surfaces/backfaces where the camera can see them.
4. Use meters, consistent origin at feet, applied transforms, neutral pose and a documented forward axis. Test import orientation against the current gameplay convention of **−Z forward, +Y up**. Imported Godot character-model conventions can differ; use a visual-root adapter instead of silently flipping gameplay directions.
5. Skin to a named `Skeleton3D`-compatible humanoid rig. Provide root, pelvis, spine, chest, neck/head, arms/hands and legs/feet; add economical hair/cape/ear/tail bones. Limit weights and bone counts according to measured target tiers. Audit weight normalization and unweighted vertices.
6. Add left-hand shield, right-hand sword, back/storage and effect attach points with stable names. Use `BoneAttachment3D` or an adapter that resolves the intended bones. Switching shields must swap a real asset while preserving grip and collision alignment.
7. Export GLB with mesh, skin and necessary clips. Re-import into a clean project clone; compare material slots, normals, tangents, bone transforms, animation duration and scale. Keep an inherited actor scene for integration so re-import does not erase gameplay nodes. See [Godot 3D import documentation](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/index.html).

### Character acceptance checks

- Capture neutral and lit 360-degree turntables, face close-up, in-game rear view and 3/4 combat view at 720p/1080p. Eyes, nose, mouth, hairline, costume and weapon silhouette must remain readable; no accidental transparent faces or inverted triangles.
- Scrub extremes of guard, slash, sprint and recovery. No major shoulder collapse, elbow inversion, floating grip, exposed holes or persistent cape/armor/body penetration. Check hand/shield intersections from all gameplay camera angles.
- Show separate meshes for at least Small, Iron and Black Dog shields; guard pose/contact must remain aligned for each size.
- Character shape remains distinguishable at LOD transitions. Require screenshots/video of **actual runtime models**, not concept art, before marking complete.
- Formal owner review of style and likeness is required for art sign-off; a passing unit test is not an art-quality approval.

## Animation integration

Author/import idle, directional walk/run/strafe, sprint, turn, guard enter/loop/exit, blocked impact, parry, bash, stagger/guard break, cast, dodge/intercept when implemented, hit/death/downed/revive, interaction and companion attack chain. Include anticipation, contact and recovery in every attack. Avoid idle bob being used as proof of locomotion animation.

Create `AnimationPlayer` clip libraries and an `AnimationTree` with locomotion BlendSpace, guard/upper-body overlays, one-shot actions and explicit interruptions. AnimationTree blends clips supplied by AnimationPlayer; it is not a replacement for authored clips. Reference: [Godot AnimationTree](https://docs.godotengine.org/en/stable/tutorials/animation/animation_tree.html).

Choose in-place or root-motion movement per action and document authority. Do not apply both root motion and controller displacement. Combat events should open hitboxes on authored contact frames while game rules own damage/eligibility. Fix simulation at 60 Hz; test attacks at rendered 30/60/120 FPS. Validate blends into/out of guard, hit stop and pause, and ensure the shield does not lag the defense cone. Footstep/cloth/SFX events should not duplicate under blends.

## Enemy production

Fully model and rig the Black Dog, its pups, invaders, elites and Chimera; do not leave them as capsules or renamed generic cubes. Black Dog must clearly read as two-headed, with independent head anticipation and bite/claw actions. Chimera requires readable anatomy, wing/tail silhouettes and phase escalation. Use simple physical colliders separate from render meshes, authored hurtboxes and attack volumes, and nav-compatible footprint/radius.

Acceptance: display anticipation/contact/recovery frame ranges; verify dodge/guard/parry timings from camera distance; demonstrate all boss phase transitions and add spawns, stagger cancellation, death and disabled-state recovery. Telegraphs must remain readable against foliage, smoke, darkness and color-vision variations. Test silhouette and target rings in grayscale as well as color. Avoid relying only on floating countdown text.

## Environment, lighting and materials

Build modular mine/forest/village sets with consistent scale, grounded foundations, varied roof silhouettes, functional doorways, trim/material families, decals and foliage. Create real navigation routes and collision for walls, houses, rocks and barricades. Separate decorative detail from encounter-critical geometry. Author camera-safe cover and test narrow paths with both hero and companion; scenery must not trap AI or obscure incoming attacks.

Use a coherent stylized lighting model: controlled cel/painterly ramps, readable face light, material-specific metal/cloth/skin roughness, restrained specular, alpha-scissored vegetation where suitable, and limited outline thickness that survives distance. Do not call an unlit oversaturated material a completed anime shader. Budget skin/hair/shield materials and share environment atlases without flattening character quality. Verify sRGB color maps versus linear normal/roughness/metalness data and mipmaps for 3D textures.

Author directional light, ambient sky, local emissives and baked/static lighting as appropriate to the chosen renderer. Evaluate color grading and fog against gameplay contrast. Shadows, transparency, outlines, foliage overdraw, particles and full-screen effects must be profiled separately. Keep simple readable alternatives for low tier; do not remove facial/anatomical quality to meet a draw-call target.

Environment acceptance: screenshots/video from spawn, mine gate, merchant, rescue lane and boss arena; no visible floating props, severe tiling, camera clipping, inaccessible path, unintentional pitch-black faces or large specular/shadow artifacts. Show combat in the actual environment, not just an empty beauty scene.

## GPU renderer and provisional tiers

Current `gl_compatibility` is GPU-based OpenGL. A prior rendered launch identified `AMD Radeon(TM) Graphics` with OpenGL 3.3. This is not a complete hardware profile or a benchmark. Forward+, Mobile and Compatibility have different feature/support constraints; renderer selection should follow [Godot's renderer overview](https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html) and measurements on actual devices.

The following are **starting budgets to evaluate, not achieved performance or universal Godot limits**:

| Tier | Candidate renderer / target | Initial content budget |
| --- | --- | --- |
| Low / older iGPU | Compatibility; 1280×720; target stable 30 FPS, optional measured 60 profile | Main visible LOD 8–15k triangles, common enemy 2–5k; 512–1k textures; one modest sun shadow; no costly screen-space stack |
| Mid / modern iGPU or entry discrete | Compare Mobile and Forward+; 1600×900–1920×1080; target 60 FPS | Main LOD 20–35k, enemies 5–12k; mostly 1–2k maps; controlled shadow casters and particles |
| High / capable discrete | Forward+ candidate; 1920×1080 and optional 1440p; target 60 FPS | Hero LOD0 40–60k, boss budget by screen coverage; selective 2k/4k maps; authored lighting/limited post stack |

Use at least LOD0/1/2 for characters and repeated props, impostors only for distant scenery if approved, and simple collision meshes. Full 3D characters remain full 3D at normal play distance. Streaming/memory budget must be measured; track compressed asset size, CPU RAM, VRAM, draw calls and visible triangles. Do not promise a device class without testing it.

### Profiling protocol

Record OS, CPU, GPU/device ID, driver, RAM/VRAM, engine commit, renderer/API, resolution, settings, scene revision and asset revision. Warm shaders and imports, then record a fixed 60-second route plus the densest 60-second Wave section. Repeat three times. Report median/P95/P99 frame time and CPU/GPU breakdown, not only average FPS. For 60 FPS target the total frame budget is 16.67 ms; 30 FPS is 33.33 ms, with headroom for spikes. Inspect shader compilation hitches and VRAM growth separately.

Acceptance requires measured results and visual captures on at least one low-tier and one intended high-tier device, with clearly documented untested tiers. Headless simulated seconds and a startup FPS label are not rendering measurements. Current benchmark status: **pending**.
