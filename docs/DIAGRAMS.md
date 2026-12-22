# Architecture diagrams

Solid diagrams below describe current code unless labeled **future**. They show ownership and control flow, not hidden systems. There is no current event bus, physics character hierarchy or AnimationTree.

## Current chapter flow

```mermaid
flowchart TD
    Menu[Title menu] --> New[New chapter - retain shield discoveries]
    Menu --> Continue[Continue checkpoint]
    New --> S0[Stage 0 - three balloons]
    S0 --> S1[Stage 1 - Black Dog and pups]
    S1 --> S2[Stage 2 - absorb this run's core]
    S2 --> S3[Stage 3 - Riyute preparation and trade]
    Continue --> CP{Checkpoint}
    CP -->|3| S3
    CP -->|4| S4[Stage 4 - two invader batches]
    S3 -->|N or Standard countdown| S4
    S4 --> S5[Stage 5 - two elites]
    S5 --> S6[Stage 6 - Chimera and reinforcements]
    S6 --> S7[Stage 7 - reward and results]
    S0 -. hero HP zero .-> Defeat[Defeat results]
    S1 -. hero HP zero .-> Defeat
    S4 -. hero or village HP zero .-> Defeat
    S5 -. hero or village HP zero .-> Defeat
    S6 -. hero or village HP zero .-> Defeat
    Defeat --> Retry[Reload scene and choose start or continue]
    S7 --> Retry
    Retry --> Menu
```

## Current rule states

```mermaid
stateDiagram-v2
    [*] --> Move
    Move --> ParryWindow: guard rising edge and no recovery
    ParryWindow --> Guard: guard_age exceeds selected window
    ParryWindow --> ParryWindow: frontal hit / zero damage and SP gain
    ParryWindow --> Move: guard released
    Guard --> Move: guard released
    Guard --> Guard: frontal hit and SP at least 8 / chip damage
    Guard --> Stun: frontal hit and insufficient SP
    Stun --> Move: recovery expires and guard released
    Stun --> Guard: recovery expires and guard held
    Move --> Bash: permitted bash input
    Guard --> Bash: permitted bash input
    Bash --> Move: recovery expires and guard released
    Bash --> Guard: recovery expires and guard held
    note right of Move
        CAST exists in the enum but is not
        an exclusive runtime state yet.
        Back attacks can damage any guard state.
    end note
```

## Current enemy timer state machine

```mermaid
stateDiagram-v2
    [*] --> Approach
    Approach --> Windup: in range and timer expired
    Windup --> Recover: timer expired / melee range check or bolt spawn
    Recover --> Approach: chase or attack cooldown
    Approach --> Disabled: stagger or prison
    Windup --> Disabled: stagger or prison cancels windup
    Recover --> Disabled: stagger or prison
    Disabled --> Approach: both timers expire
    Windup --> Approach: taunt interrupts and forces hero
    Approach --> Dead: HP reaches zero
    Windup --> Dead: HP reaches zero
    Disabled --> Dead: HP reaches zero
    Recover --> Dead: HP reaches zero
    Dead --> [*]: notify main and queue_free
```

## Current melee parry sequence

```mermaid
sequenceDiagram
    participant Input as Player input
    participant Main as main.gd
    participant Rules as combat.gd
    participant Enemy as enemy.gd
    participant Ally as Companion logic in main
    participant Data as progression.gd
    Input->>Main: RMB rising edge
    Main->>Rules: guard(true)
    Main->>Enemy: tick(local_dt)
    Enemy->>Main: enemy_strike(self, hero, raw_damage)
    Main->>Rules: receive(damage, facing_dot, reduction, defense)
    Rules-->>Main: parry + SP + synergy
    Main->>Enemy: Set stagger to 3 seconds and add 60 hero threat
    Main->>Data: add_mastery(12)
    Main->>Main: hit stop, ring, tone, notice
    Main->>Ally: update_ally(local_dt)
    Ally->>Enemy: take_damage(base_ally_damage)
    Enemy->>Enemy: apply stagger multiplier and update threat
```

Bolt resolution currently bypasses parts of this melee callback; a shared resolver is a future task.

## Current data and checkpoint flow

```mermaid
flowchart LR
    JSON[data/shields.json] --> Progress[Progression definitions]
    Pickup[Material hold or reward] --> Absorb[absorb material]
    Absorb --> Unlock[Unlocked IDs and mastery]
    Guard[Defense and defeat rewards] --> Unlock
    Unlock --> Bonus[Derived mastered DEF and HP]
    Bonus --> Rules[Combat rules]
    Progress --> Equip[Equipped definition]
    Equip --> Rules
    Shop[Village trade] --> Inventory[Coins sword herbs potions]
    Inventory --> Snapshot[Wave-start inventory snapshot]
    Snapshot --> Save[Version 1 JSON save]
    Unlock --> Save
    Equip --> Save
    Save --> Load[Validate IDs types bounds and checkpoint]
    Load --> Progress
    Load --> Restore[Build village and optionally start Wave]
    Restore --> Inventory
    Rules --> HUD[HUD polls mutable game state]
    Inventory --> HUD
```

## Future production architecture — not implemented

```mermaid
flowchart TD
    Input[InputMap and accessibility settings] --> Controller[CharacterBody3D controller]
    AI[Navigation and behavior controller] --> Controller
    Encounter[Data-driven encounter director] --> AI
    Controller --> Resolver[Shared damage and defense resolver]
    Hitboxes[Swept hitboxes and projectiles] --> Resolver
    Resolver --> Events[Typed signals and combat events]
    Events --> Presentation[Actor presentation adapter]
    Presentation --> Rig[Skeleton3D and weapon attach points]
    Presentation --> Anim[AnimationTree and authored clips]
    Presentation --> FX[VFX audio camera and haptics]
    Events --> HUD[HUD and accessibility feedback]
    Events --> Progress[Progression and quest state]
    Progress --> Save[Versioned atomic checkpoint service]
    Scene[Authored environment scenes] --> Nav[Collision navigation lighting and LOD]
    Nav --> Controller
    Budgets[Measured GPU quality profile] --> Presentation
    Budgets --> Nav
```

Validate diagrams with the tooling described in [WORKFLOWS](WORKFLOWS.md). Syntax validation status is recorded in [TESTING](TESTING.md); future-box names are architectural targets, not evidence of code that exists.
