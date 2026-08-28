# 08 - Master Prompt for Codex / Coding AI

You are implementing the backend for an existing Roblox game named:

**Speed Breakers / Run, Break & Collect**

Read these files first and treat them as project specifications:

1. `SOURCE_GAME_DESIGN.md`
2. `01_BACKEND_MASTER_SPEC.md`
3. `02_DATA_MODEL_AND_CONFIG.md`
4. `03_SERVER_SERVICES_AND_STATE_MACHINES.md`
5. `04_REMOTE_CONTRACTS_SECURITY.md`
6. `05_PERSISTENCE_AND_SESSION.md`
7. `06_TEST_PLAN_ACCEPTANCE.md`
8. `07_AI_IMPLEMENTATION_RULES.md`

## Core gameplay contract

The core loop is:

```text
Spawn
→ Train Speed
→ Break Wall
→ Collect Pet
→ Trigger Guardian Chase
→ Escape
→ Reach Next Training Zone
→ Train Faster
→ Break Stronger Wall
→ Collect Better Pet
→ Repeat
→ Final Chase
→ Win
```

Do not change this loop unless the existing project already contains a newer explicit design decision.

## Your job

Build/refactor the backend so it is:

- server-authoritative;
- data-driven;
- modular;
- secure against simple remote exploits;
- persistent where required;
- easy to expand;
- compatible with the existing game;
- not hard-coded to current zones/pets/walls.

## Mandatory first step: inspect the project

Before creating files, inspect the current project and identify:

- existing player data/profile system;
- leaderstats/stats implementation;
- treadmill code;
- wall code;
- checkpoint code;
- pet code;
- chase/guardian code;
- win code;
- Index code;
- remotes;
- shared configs;
- Maid/Janitor/Trove/Signal utilities;
- current folder conventions.

Reuse existing infrastructure whenever reasonable.

Do not create duplicate ProfileService/ProfileStore systems.

## Architecture requirement

Use or adapt toward:

```text
Static Config
    ↓
Server Domain Services
    ↓
Server Runtime State
    ↓
Validated Remote Interface
    ↓
Client Presentation
```

## Server authority

The client must never decide:

- how much Speed is gained;
- whether a wall is breakable;
- whether a pet is granted;
- whether a chase succeeded;
- which reward is granted;
- how many Coins/Gems/Wins are added;
- whether an Index reward is claimable.

The client sends intent only.

## Config-driven requirement

Zones, treadmills, walls, pets, guardians and rewards must come from configuration/data.

Adding a new normal zone should not require rewriting core service logic.

Adding a new normal pet should not require editing PetService logic.

Adding a new normal wall should not require adding a dedicated Script.

## Chase state machine

Implement the chase lifecycle explicitly:

```text
Idle
→ Starting
→ Running
→ Escaped / Caught / Cancelled
```

Only one normal active chase per player unless existing design says otherwise.

A collected pet triggers the chase according to the game design.

If caught in the current MVP behavior:

- return player to latest checkpoint;
- do not remove the collected pet;
- do not add a heavy penalty unless an existing config/design explicitly says so.

## Persistence

Persist at least the design-specified categories:

- Wins
- Coins
- Gems
- Pets
- Equipped Pets
- Pet Index
- Trails
- Settings
- Rebirth
- Game progression

Speed persistence is not finalized by the design.

If the current project has no explicit decision, make it configurable and mark the decision as TBD.

## Security

Validate every remote:

- input type;
- ID existence;
- player state;
- progression;
- proximity when map interaction is involved;
- rate limit;
- duplicate/idempotent claim state.

Never accept reward amounts from the client.

## Reliability

Handle:

- PlayerAdded;
- CharacterAdded;
- character death/reset;
- PlayerRemoving;
- BindToClose;
- failed data load;
- duplicate requests;
- chase cleanup;
- guardian cleanup;
- stale connections.

## Do not overengineer

Use clean Roblox Luau.

Do not introduce enterprise abstractions, microservices, networking frameworks or dependency injection unless the project already uses them.

## Implementation strategy

Work in safe phases:

```text
Phase 1 - Audit existing project
Phase 2 - Data/Profile layer
Phase 3 - Shared configs
Phase 4 - Stats and Training
Phase 5 - Wall and Progression
Phase 6 - Checkpoints
Phase 7 - Pets and Pet Index
Phase 8 - Chase and Guardian
Phase 9 - Win and Rewards
Phase 10 - Integration tests and cleanup
```

Keep the game runnable after each phase.

## Required acceptance tests

Verify at minimum:

- valid treadmill increases Speed;
- fake treadmill request fails;
- wall below requirement fails;
- wall at requirement succeeds;
- duplicate wall reward cannot happen;
- valid pet collect grants pet;
- fake pet ID fails;
- pet collect starts chase;
- escape ends chase and cleans Guardian;
- caught returns to checkpoint and keeps pet;
- player leaving during chase cleans runtime;
- Win reward cannot be duplicated;
- rejoin preserves persistent data;
- Index reward cannot be claimed early;
- claimed reward cannot be claimed twice;
- remote spam does not multiply rewards.

## Required final report

When finished, return:

1. Existing systems found.
2. Architecture chosen.
3. Files created.
4. Files modified.
5. Files removed.
6. Data schema.
7. Config schema.
8. Remote contracts.
9. Service APIs.
10. Chase state machine implementation.
11. Save/load behavior.
12. Security validations.
13. Tests performed and results.
14. Remaining TODOs.
15. All assumptions/TBD decisions.

Do not silently invent missing game rules.

If a required value is not defined by the source or current codebase, expose it as config and report it as TBD.
