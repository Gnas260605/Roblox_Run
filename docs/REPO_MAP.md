# Repo Map

This file is a compact map for AI review, onboarding, and code navigation.

## Main code paths

- `src/server/Services/PlayerDataService.luau`
  - Persistent player profile shape
  - DataStore loading, sanitization, reconciliation, migration
- `src/server/Services/StatsService.luau`
  - Runtime stat snapshots
  - WalkSpeed scaling
  - Zone/checkpoint progression sync
- `src/server/Services/TreadmillService.luau`
  - Speed training loop
- `src/server/Services/WallService.luau`
  - Wall gate validation and unlock flow
- `src/server/Services/ChaseService.luau`
  - Guardian chase logic
- `src/server/Services/WinService.luau`
  - End-of-run reward handling

- `src/client/MainUIController.client.luau`
  - HUD buttons
  - Popup window toggles
  - Stats display
  - Live wall/chase status updates
- `src/client/Controllers/*`
  - Focused local runtime behaviors

- `src/shared/Config/*`
  - Game tuning values and progression thresholds
- `src/shared/SpeedMath.luau`
  - Speed formatting and movement calculations
- `src/shared/UI*`
  - Shared UI helpers/builders

## Documents that define intent

- `SPEED_BREAKERS_FULL_GAME_FLOW_ALGORITHMS_v1.0.md`
  - Authoritative algorithm source
- `ROBLOX_SPEED_BREAKERS_GAME_DESIGN.md`
  - Product and gameplay design intent
- `HUONG_DAN_SU_DUNG.md`
  - Roblox Studio UI generation notes

## Best entry points by topic

- Persistence: `src/server/Services/PlayerDataService.luau`
- Progression: `src/server/Services/StatsService.luau`
- Movement scaling: `src/shared/SpeedMath.luau`
- UI runtime binding: `src/client/MainUIController.client.luau`
- UI generation: `src/GenerateFullGameUI.luau`
