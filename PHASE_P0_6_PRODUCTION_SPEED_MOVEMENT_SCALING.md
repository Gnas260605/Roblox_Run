## PHASE P0.6 - Production Speed & Movement Scaling

Date: 2026-08-28

### Scope

- P0.6 only
- SpeedStat remains persistent in `PlayerData`
- Physical movement is derived, bounded, and not persisted
- DEV store used during Studio verification: `SpeedBreakers_PlayerData_DEV_v1`
- Production store not targeted during this verification

### Existing formula discovered

Before this phase, the project used:

```lua
local scaledSpeed = 16 + (math.log10(speedStat + 1) * 22)
return math.clamp(scaledSpeed, 16, 350)
```

Observed issues:

- `SpeedStat` and physical movement logic were tightly coupled.
- Zone-specific movement caps did not exist.
- `350` physical `WalkSpeed` was too high for production traversal safety.
- `SyncPlayer()` snapped movement immediately, defeating any smoothing.
- Chase speed was based on a separate unbounded acceleration model rather than bounded player movement.

### New formula

`SpeedStat` stays authoritative and persistent.

`MovementSpeed` is now derived from:

```lua
normalized = 1 - math.exp(-(speedStat / CurveScale))
targetWalkSpeed = BaseWalkSpeed + ((effectiveMaxWalkSpeed - BaseWalkSpeed) * normalized)
targetWalkSpeed = math.clamp(targetWalkSpeed, GlobalHardMin, effectiveMaxWalkSpeed)
```

Where:

- `effectiveMaxWalkSpeed` is the zone physical cap, clamped to the global hard cap
- `SpeedStat` is never overwritten by zone caps
- wall checks still use authoritative `SpeedStat`
- chase logic now uses bounded player physical target speed

### Config values chosen

`src/shared/Config/SpeedConfig.luau`

- `BaseWalkSpeed = 16`
- `GlobalHardMin = 16`
- `GlobalHardMax = 100`
- `CurveScale = 2500`
- `AccelerationSeconds = 0.7`
- `DecelerationSeconds = 0.25`
- `SnapThreshold = 0.05`
- `DefaultZoneId = "Forest"`

### Zone cap table

| Zone | MaxWalkSpeed |
| --- | --- |
| Forest | 36 |
| Rocky | 46 |
| Crystal | 58 |
| Lava | 72 |
| Shadow | 85 |
| Final | 95 |

### SpeedStat -> WalkSpeed table

Runtime evidence from Studio:

| SpeedStat | Zone | TargetWalkSpeed | CurrentWalkSpeed observed |
| --- | --- | --- | --- |
| 0 | Forest | 16.000 | 16.000 |
| 10 | Forest | 16.080 | 16.080 |
| 50 | Forest | 16.396 | 16.312 |
| 100 | Forest | 16.784 | 16.659 |
| 500 | Forest | 19.625 | 18.834 |
| 1000 | Rocky | 25.890 | 24.020 |
| 2000 | Rocky | 32.520 | 30.391 |
| 5000 | Rocky | 41.940 | 38.868 |
| 10000 | Rocky | 45.451 | 43.704 |
| 100000 | Forest | 36.000 | 36.115 |
| 1000000 | Forest | 36.000 | 36.000 |
| 10000000 | Forest | 36.000 | 36.000 |
| 1000000000 | Forest | 36.000 | 36.000 |

### Files changed

- `src/shared/Config/SpeedConfig.luau`
- `src/shared/SpeedMath.luau`
- `src/server/Services/StatsService.luau`
- `src/server/Services/WallService.luau`
- `src/shared/Config/ChaseConfig.luau`
- `src/server/Services/ChaseService.luau`
- `src/client/MainUIController.client.luau`
- `src/server/StudioPersistenceTestBridge.server.luau`

### Runtime evidence highlights

Observed server logs:

- `[PlayerData] BOOT store=SpeedBreakers_PlayerData_DEV_v1 ...`
- `[PlayerData] SESSION_ACQUIRED user=876368822 ...`
- `[PlayerData] READY user=876368822`
- `[SpeedDebug] Stat=0 Zone=Forest Curve=0.000 Target=16.000 Current=16.000`
- `[SpeedDebug] Stat=100000 Zone=Rocky Curve=1.000 Target=46.000 Current=43.346`
- `[SpeedDebug] Stat=100000 Zone=Final Curve=1.000 Target=95.000 Current=91.122`
- `[ChaseService] jokerick_Hiep da bi Guardian tom!`

### Test matrix

| Test | Result | Evidence |
| --- | --- | --- |
| S1 New player | PASS | Set `SpeedStat=0` in `Forest`; runtime debug showed `Target=16.000`, `Current=16.000`, `Humanoid.WalkSpeed=16`. |
| S2 Early progression | PASS | At `10/50/100/500`, runtime target increased gradually from `16.080` to `19.625`; current movement also rose without unsafe jumps. |
| S3 Mid progression | PASS | At `1000/2000/5000/10000` in `Rocky`, target rose `25.890 -> 45.451`, confirming continued growth with slowing curve. |
| S4 Extreme progression | PASS | At `100K/1M/10M/1B` in `Forest`, `TargetWalkSpeed` remained capped at `36` while `SpeedStat` stayed huge. |
| S5 Zone transition | PASS | Same `SpeedStat=100000` transitioned `Forest 36 -> Rocky 46 -> Crystal 58 -> Lava 72 -> Shadow 85 -> Final 95`. Immediate and settled samples showed smoothing instead of an instant jump. |
| S6 Respawn | PASS | Controlled rerun with anchored character: before respawn `SpeedStat=2000`, after respawn `SpeedStat=2000`; `Humanoid.WalkSpeed` recalculated to `32.5201301574707`. |
| S7 Wall eligibility | PASS | With `SpeedStat=1000` in `Forest`, physical target was only `22.594`, but `attemptWall(Wall5)` returned `canCollide=false`, `transparency=0.85`, proving wall logic uses authoritative `SpeedStat`, not physical `WalkSpeed`. |
| S8 Rebirth | PASS | Controlled rerun: before rebirth `SpeedStat=2000`, `Target=32.520`; after rebirth count increase `SpeedStat=0`, `Target=16`, `Current=16`, `Humanoid.WalkSpeed=16`. |
| S9 Chase | PASS | Live chase debug stayed bounded. `low`: player target `16.080`, Guardian `18`. `mid`: player target `32.520`, Guardian `30.67 -> 30.83`. `high/extreme`: player target `85`, Guardian remained bounded at `82`, under `MaxGuardianSpeed=88`. |
| S10 Mobile-like control safety | PASS | At `SpeedStat=1B` in `Final`, runtime target capped at `95`. Client movement test over about 1 second moved from `z=-867.7452` to `z=-899.5518` (about `31.8 studs`) with no evidence of uncapped overshoot or map-skipping. |
| S11 No persistence regression | PASS | Set exact `SpeedStat=123456`, anchored player, left, rejoined, then raw DEV store and runtime profile both loaded exact `Speed=123456`; derived runtime movement recalculated to `Forest Target=36`. |

### Remaining risks

- The current place only exposes one zone spawn marker in live geometry, so some multi-zone transition evidence used the Studio debug bridge to drive authoritative zone changes.
- The game still has an unrelated Studio warning from `ServerScriptService.ShootingDummyAI:137`.
- Client log output still displayed the older localized success line in Studio output, although authoritative movement behavior was verified from server snapshots and `Humanoid.WalkSpeed`.

### Status

P0.6 status: `PASS`

P1 was not started.
