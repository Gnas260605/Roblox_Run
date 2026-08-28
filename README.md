# Roblox Run To Stronger

Roblox simulator project focused on a simple but extensible progression loop:

`Spawn -> Train Speed -> Break Wall -> Collect Pet -> Trigger Chase -> Escape -> Unlock Next Zone -> Repeat`

This repository is structured so both humans and AI tools can quickly understand where gameplay logic, progression rules, and UI behavior live.

## What This Repo Contains

- `src/server`: authoritative gameplay services such as player data, stats, treadmill training, wall progression, chase flow, and rewards.
- `src/client`: runtime UI controllers and local player interaction logic.
- `src/shared`: shared configs, balancing tables, math helpers, and UI builders.
- `default.project.json`: Rojo mapping from this source tree into Roblox services.
- `ROBLOX_SPEED_BREAKERS_GAME_DESIGN.md`: high-level game design specification.
- `SPEED_BREAKERS_FULL_GAME_FLOW_ALGORITHMS_v1.0.md`: source-of-truth algorithm and state-flow document.
- `HUONG_DAN_SU_DUNG.md`: UI generation and Studio usage notes.

## Fast Reading Guide

If you are reviewing this repo in ChatGPT, start in this order:

1. Read `SPEED_BREAKERS_FULL_GAME_FLOW_ALGORITHMS_v1.0.md` for the intended gameplay loop and state model.
2. Read `ROBLOX_SPEED_BREAKERS_GAME_DESIGN.md` for design goals and system context.
3. Read `default.project.json` to see how the code is mapped into Roblox.
4. Read `src/server/Services/PlayerDataService.luau` for persistence and profile shape.
5. Read `src/server/Services/StatsService.luau` for runtime stats, movement scaling, checkpoints, and HUD sync.
6. Read `src/client/MainUIController.client.luau` for how the Studio-authored HUD is wired at runtime.
7. Read `src/shared/Config/*` for balancing values, treadmill zones, walls, pets, rebirths, and progression thresholds.

## Architecture Summary

### Core gameplay systems

- `PlayerDataService`: loads, sanitizes, migrates, and saves persistent player state.
- `StatsService`: bridges saved stats to leaderstats, movement speed, zone progression, and client snapshots.
- `TreadmillService`: handles training machines and speed gain.
- `WallService`: validates wall breaking requirements and progression gates.
- `ChaseService`: manages guardian chase state and fail/success outcomes.
- `WinService`: grants final rewards and win completion flow.

### UI systems

- `MainUIController.client.luau`: binds live data and button interactions to an existing Roblox UI tree.
- `src/GenerateFullGameUI.luau` and related UI generator scripts: build or regenerate Studio UI layouts.
- `src/Components/*`: reusable HUD, shop, settings, and index UI pieces.

## Rojo Mapping

`default.project.json` maps the code like this:

- `src/shared` -> `ReplicatedStorage.Shared`
- `src/server` -> `ServerScriptService.Server`
- `src/client` -> `StarterPlayer.StarterPlayerScripts.Client`

## Notes For ChatGPT Web

ChatGPT on the web understands this project better if you give it:

- the GitHub repo link,
- this `README.md`,
- `SPEED_BREAKERS_FULL_GAME_FLOW_ALGORITHMS_v1.0.md`,
- and the specific file or folder you want reviewed.

Good prompts:

- `Read this repo and explain the gameplay algorithm: <repo-url>`
- `Review the wall progression and chase flow in src/server/Services`
- `Explain how the Roblox UI is wired from src/client/MainUIController.client.luau`

## Suggested Next Documentation

If you want this repo to be even easier for AI/code reviewers to inspect later, add:

- a small `docs/SCREEN_FLOW.md` with screenshots mapped to UI components,
- a `docs/BALANCING.md` summarizing progression numbers,
- and a short exported demo video or GIF in the GitHub repo description/release assets.
