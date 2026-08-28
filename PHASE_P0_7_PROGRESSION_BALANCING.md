# PHASE P0.7 - PROGRESSION, ZONE & DIFFICULTY BALANCING

Date: 2026-08-28
Project: Speed Breakers / Run To Stronger
Studio verification store: `SpeedBreakers_PlayerData_DEV_v1`
Status: FAIL
P1 allowed: NO

## 1. Existing progression discovered

### Runtime world actually present in Studio

- `Workspace.GameWorld.Zones`: only `ZoneSpawn_Forest`
- `Workspace.GameWorld.Machines`: `Machine_Forest_Basic`, `Machine_Forest_Gold`, `Machine_Forest_Red`
- `Workspace.GameWorld.Walls`: `Wall_Forest_Wall_1`, `Wall_Forest_Wall_2`, `Wall_Forest_Wall_3`
- `Workspace.GameWorld.SafeZones`: `SafeZone_Forest`
- `Workspace.GameWorld.PetSpawns`: empty during audit

### Duplicate runtime structure discovered

- `ServerScriptService.Server.Services`
- `ServerScriptService.Services`

This duplication remains a verification risk because client/runtime behavior is not fully sourced from one obvious tree.

### Configured progression after refactor

| Zone | Recommended Speed | Primary Treadmill | Wall | Movement Cap | Chase Difficulty |
| --- | --- | --- | --- | --- | --- |
| Forest | 0-80 | `Treadmill` = 4/sec | 20 | 36 | 1 |
| Rocky | 20-180 | `TreadmillGold` = 12/sec | 60 | 46 | 2 |
| Crystal | 60-400 | `TreadmillDiamond` = 36/sec | 150 | 58 | 3 |
| Lava | 150-1000 | `TreadmillCandy` = 100/sec | 400 | 72 | 4 |
| Shadow | 400-2200 | `TreadmillCandy` = 100/sec | 1000 | 85 | 5 |
| Final | 1000-5000 | `TreadmillCandy` = 100/sec | none | 95 | 6 |

### Formulas now used

- Physical speed: `SpeedMath.ResolveMovementInfo(SpeedStat, ZoneId, IsSlowMode)`
- Wall readiness: `SpeedStat >= RequiredSpeed`
- Training estimate: `(RequiredSpeed - CurrentSpeed) / GainPerSecond`
- Treadmill gain path: `BaseGainPerTick x PermanentMultiplier x PetMultiplier x RebirthMultiplier x BoostMultiplier`

## 2. Runtime evidence summary

### Verified boot evidence

Observed in Studio server log on 2026-08-28:

```text
[PlayerData] BOOT store=SpeedBreakers_PlayerData_DEV_v1 ...
=== WORLD 1 BALANCE ===
FOREST ... Treadmill: 4.00/sec ... Movement cap: 36
ROCKY ... Treadmill: 12.00/sec ... Movement cap: 46
CRYSTAL ... Treadmill: 36.00/sec ... Movement cap: 58
LAVA ... Treadmill: 100.00/sec ... Movement cap: 72
SHADOW ... Treadmill: 100.00/sec ... Movement cap: 85
FINAL ... Treadmill: 100.00/sec ... Movement cap: 95
[TreadmillService] Bound treadmill touch parts=193
[PlayerData] SESSION_ACQUIRED user=876368822 ...
[PlayerData] READY user=876368822
```

### Important runtime findings

- Progression report no longer uses admin treadmill rates for normal zone estimates.
- `P0_5TestBridge:getSnapshot()` showed bounded movement at very high SpeedStat:
  - `Speed=123457`
  - `TargetWalkSpeed=36`
  - `DebugLine=[SpeedDebug] Stat=123457 Zone=Forest Curve=1.000 Target=36.000 Current=36.000`
- Fast Studio restart triggered correct lock protection:
  - `SESSION_LOCKED user=876368822 attempt=1..4`
  - `LOAD_FAILED user=876368822`
  - player was kicked instead of silently overwriting active ownership
- Client runtime still logged old `MainUIController` message while new `WallController` message appeared:
  - old: `MainUIController da ket noi thanh cong...`
  - new: `[Client] WallController ready`
  - this mismatch is evidence that client runtime sourcing is still inconsistent

## 3. Test matrix

| Test | Result | Evidence |
| --- | --- | --- |
| P7-A New Player | BLOCKED | No fresh/default profile was available in Studio runtime without cross-contaminating the current DEV profile. Automated route-to-treadmill also failed: `Can not find a route to the destination`. |
| P7-B First Wall | PASS | At `Speed=19`, `Wall1` remained collidable and `Ready=false`. At `Speed=20`, `Wall1` became `canCollide=false`, `transparency=0.85`, reward coins increased `30107 -> 30157`, and completed wall advanced next requirement to `60`. |
| P7-C Multiple Zones | BLOCKED | Actual `Workspace.GameWorld` only exposed Forest spawn/safe zone and Forest machines/walls during audit; full multi-zone progression could not be walked in live Studio. |
| P7-D Movement Cap | PASS | With `SpeedStat=123457`, runtime snapshot still showed `TargetWalkSpeed=36`, `CurrentWalkSpeed=36`, while raw persistent stat remained `123457`. Large-speed sweep also kept target capped at `36` in Forest for `10K`, `100K`, `1M`, `10M`, `1B`. |
| P7-E Respawn | PASS | Before respawn: `Speed=20`, checkpoint `ZoneSpawn_Forest`, next wall `STONE WALL (20 / 60)`. After `respawnCharacter`: `Speed=20` unchanged, checkpoint unchanged, and `CurrentWalkSpeed` settled to target `16.159`. |
| P7-F Rapid Movement | BLOCKED | No honest full-map bypass verification was possible because only Forest geometry was present in `GameWorld`, and automation pathing to treadmill/route targets was unreliable. |
| P7-G Chase Low Speed | BLOCKED | No live beatable chase run was completed at minimum intended progression with current one-player Studio automation. |
| P7-H Chase High Speed | BLOCKED | Bounded movement is verified, but chase fairness at high stat was not honestly completed end-to-end in live play. |
| P7-I Rejoin | BLOCKED | Rejoin verification was interrupted by valid session lock behavior during Studio restart. Evidence showed safe lock refusal, but not a clean complete leave/rejoin progression cycle for this phase. |
| P7-J Rebirth Regression | PASS | With `Speed=500`, after `setRebirths(8)` runtime snapshot showed `Speed=0`, `Rebirth.Count=8`, `PermanentMultiplier=3`, target walk speed recalculated to `16`. Restore run returned profile to `Count=7` and restored high speed. |
| P7-K UI Consistency | FAIL | Client query returned `hasHud=false`, while runtime still printed the old `MainUIController` log line. This means the updated progression HUD and server/UI consistency could not be verified live. |
| P7-L Large Speed | PASS | Runtime sweep at `10K`, `100K`, `1M`, `10M`, `1B` produced finite bounded values only, e.g. `TargetWalkSpeed=36` with valid debug lines and no NaN/infinity/crash. |

## 4. Detailed runtime evidence

### P7-B wall gate evidence

- Below requirement:
  - snapshot `Speed=19`
  - wall status `Ready=false`
  - wall status `CurrentSpeed=19`
  - wall status `RequiredSpeed=20`
  - attempt result `canCollide=true`
  - progress text `19 / 20`
- At requirement:
  - snapshot `Speed=20`
  - wall status `Ready=true`
  - attempt result `canCollide=false`
  - attempt result `transparency=0.85`
  - coin reward `30107 -> 30157`
  - progression advanced from `Wall1` to `Wall2`
  - next wall text became `20 / 60`

### P7-D movement cap evidence

- Baseline high stat snapshot:
  - `Speed=123457`
  - `TargetWalkSpeed=36`
  - `CurrentWalkSpeed=36`
  - `Zone=Forest`
- Large speed sweep:
  - `10000 -> TargetWalkSpeed=35.63368722222532`
  - `100000 -> TargetWalkSpeed=36`
  - `1000000 -> TargetWalkSpeed=36`
  - `10000000 -> TargetWalkSpeed=36`
  - `1000000000 -> TargetWalkSpeed=36`

### P7-E respawn evidence

- Before:
  - `Speed=20`
  - `CurrentCheckpointId=ZoneSpawn_Forest`
  - `NextWallId=Wall2`
  - `NextWallProgressText=20 / 60`
- After respawn:
  - `Speed=20`
  - `CurrentCheckpointId=ZoneSpawn_Forest`
  - `NextWallId=Wall2`
  - `CurrentWalkSpeed=16.15936170325879`
  - `TargetWalkSpeed=16.15936170325879`

### P7-J rebirth evidence

- Before rebirth:
  - `Speed=500`
  - `Rebirth.Count=7`
  - `Rebirth.PermanentMultiplier=1`
- After rebirth:
  - `Speed=0`
  - `Rebirth.Count=8`
  - `Rebirth.PermanentMultiplier=3`
  - `TargetWalkSpeed=16`
- Restored state:
  - `Speed=123457`
  - runtime profile `Rebirth.Count=7`
  - runtime profile `Rebirth.PermanentMultiplier=2.75`

### P7-K failure evidence

- Client runtime query:
  - `hasHud=false`
- Client log still came from old UI script:
  - `MainUIController da ket noi thanh cong 100% tat ca cac tinh nang!`
- This means server/UI consistency for wall requirement text was not proven live.

## 5. Persistence and regression notes

- P0.5/P0.6 movement cap behavior remained intact in live Studio.
- Speed persistence itself was not re-run as a full clean P0.7 rejoin cycle here; see P7-I blocked note.
- Rebirth reset behavior matched `RebirthConfig.ResetSpeedOnRebirth = true` and `ResetSpeedTo = 0`.
- A restore anomaly was observed after lowering rebirth count back to `7`: runtime profile showed `PermanentMultiplier=2.75` while raw stored record still showed older persisted values until a later save. This is not a P7-J failure, but it is a persistence/watch item.

## 6. Files changed in this phase

- `D:\Individua_Project\Run To Stronger\src\shared\Config\ProgressionConfig.luau`
- `D:\Individua_Project\Run To Stronger\src\shared\Config\SpeedConfig.luau`
- `D:\Individua_Project\Run To Stronger\src\shared\Config\TreadmillConfig.luau`
- `D:\Individua_Project\Run To Stronger\src\shared\Config\WallConfig.luau`
- `D:\Individua_Project\Run To Stronger\src\shared\Config\ChaseConfig.luau`
- `D:\Individua_Project\Run To Stronger\src\shared\Config\ZoneConfig.luau`
- `D:\Individua_Project\Run To Stronger\src\shared\SpeedMath.luau`
- `D:\Individua_Project\Run To Stronger\src\server\Services\StatsService.luau`
- `D:\Individua_Project\Run To Stronger\src\server\Services\TreadmillService.luau`
- `D:\Individua_Project\Run To Stronger\src\server\Services\WallService.luau`
- `D:\Individua_Project\Run To Stronger\src\server\Services\ChaseService.luau`
- `D:\Individua_Project\Run To Stronger\src\server\StudioPersistenceTestBridge.server.luau`
- `D:\Individua_Project\Run To Stronger\src\client\MainUIController.client.luau`
- `D:\Individua_Project\Run To Stronger\src\client\Controllers\WallController.luau`
- `D:\Individua_Project\Run To Stronger\PHASE_P0_7_PROGRESSION_BALANCING.md`

## 7. Remaining risks

- Actual playable `GameWorld` content is incomplete versus configured six-zone progression.
- Duplicate `ServerScriptService` trees make runtime ownership harder to trust.
- UI runtime path/source is not fully aligned; `P7-K` is an active defect.
- Automated navigation could not reach treadmill route targets, so no honest treadmill interaction PASS was recorded.
- Clean rejoin evidence for this phase is still missing because lock-safe Studio restart was observed instead.

## 8. Final gate

P0.7 status: FAIL

Reason:

- `P7-K` failed with live evidence.
- `P7-A`, `P7-C`, `P7-F`, `P7-G`, `P7-H`, and `P7-I` were not honestly completable in the current Studio/map state.

P1 IS NOT ALLOWED TO START.
