## PHASE P0.5 Studio Persistence Test Checklist

Date: 2026-08-28

### Required Studio setup

1. Open the target place in Roblox Studio.
2. Open `Game Settings` -> `Security`.
3. Enable `Enable Studio Access to API Services`.
4. Save/publish if Roblox Studio requires it for DataStore access.
5. Use the DEV store only:
   - `SpeedBreakers_PlayerData_DEV_v1`
6. Keep production store untouched:
   - `SpeedBreakers_PlayerData_v1`

### Sync path

- Rojo source: `src/shared` -> `ReplicatedStorage.Shared`
- Rojo source: `src/server` -> `ServerScriptService.Server`
- Rojo serve command:

```powershell
.\rojo.exe serve default.project.json
```

### Runtime verification steps

Run each test in Roblox Studio Play mode after API access is enabled.

#### Test A - Coins persistence

1. Join.
2. Run server command to add `100` Coins.
3. Leave.
4. Rejoin.
5. Verify Coins stayed `+100`.

#### Test B - Wins persistence

1. Join.
2. Grant `1` Win on the server.
3. Leave.
4. Rejoin.
5. Verify Wins persisted.

#### Test C - Gems persistence

1. Join.
2. Grant Gems on the server.
3. Leave.
4. Rejoin.
5. Verify Gems persisted.

#### Test D - Rebirth persistence

1. Join.
2. Set a non-zero Rebirth count on the server.
3. Leave.
4. Rejoin.
5. Verify Rebirth persisted.

#### Test E - Index collection persistence

1. Join.
2. Mark one pet collected on the server.
3. Leave.
4. Rejoin.
5. Verify the pet is still collected.

#### Test F - Index reward idempotency

1. Make the player eligible for one zone reward.
2. Claim once.
3. Attempt repeated immediate claims.
4. Verify only one claim succeeds.
5. Leave and rejoin.
6. Attempt claim again.
7. Verify response is `ALREADY_CLAIMED`.

#### Test G - Speed persistence

1. Join place.
2. Check initial Speed = X.
3. Gain Speed through the real server stat API (`addSpeed` with amount, e.g. `+500`).
4. Confirm runtime Speed = Y (e.g. `500`).
5. Leave place (or simulate rejoin).
6. Rejoin.
7. Confirm raw DEV DataStore Speed = Y.
8. Confirm runtime loaded Speed = Y.
9. Result is PASS only if the exact value survives rejoin.

#### Test G1 - Character respawn preserves Speed

1. Ensure player has non-zero Speed = Y (e.g. `500`).
2. Trigger character respawn/death (`respawnCharacter` or reset character).
3. Confirm runtime Speed remains Y (`500`).
4. Confirm Humanoid `WalkSpeed` is accurately calculated and applied (`SpeedMath.StatToWalkSpeed(Y, false)`).

#### Test G2 - Guardian failure preserves Speed

1. Ensure player has non-zero Speed = Y (e.g. `500`).
2. Trigger Guardian chase and let Guardian catch player / fail chase (`simulateGuardianFailure`).
3. Confirm player is returned to Spawn area.
4. Confirm Speed remains Y (`500`) without unintended loss.

#### Test G3 - Rebirth reset behavior is config-driven and persists

1. Ensure player has non-zero Speed = Y (e.g. `500`), Rebirth count = R.
2. Trigger Rebirth (`setRebirths` to R + 1).
3. If `RebirthConfig.ResetSpeedOnRebirth == true`, confirm runtime Speed resets to `RebirthConfig.ResetSpeedTo` (e.g. `0`).
4. Leave and rejoin.
5. Confirm raw DEV DataStore and loaded runtime reflect Rebirth = R + 1 and Speed = 0.

#### Test H - Rapid leave

1. Mutate persistent state.
2. Leave immediately.
3. Rejoin.
4. Verify latest state persisted.

#### Test I - Server shutdown

1. Mutate persistent state.
2. Stop Play normally.
3. Start Play again.
4. Rejoin.
5. Verify latest state persisted.

#### Test J - Two different players

1. Join as Player A.
2. Mutate A data.
3. Join as Player B in a second test client if available.
4. Mutate B data differently.
5. Rejoin both.
6. Verify data isolation.

#### Test K - Concurrent session ownership

1. Open two server processes if the environment allows it.
2. Try to load the same profile in both.
3. Verify only one server acquires writable ownership.
4. Verify the second server logs `SESSION_LOCKED` and does not become ready.

#### Test L - Stale session recovery

1. Create a profile lock in one server.
2. Simulate a stale owner past `SessionLockTimeoutSeconds`.
3. Rejoin from a new server.
4. Verify ownership can be recovered only after the stale threshold.

### Useful expected logs

- `[PlayerData] BOOT store=SpeedBreakers_PlayerData_DEV_v1 ...`
- `[PlayerData] LOADING user=...`
- `[PlayerData] SESSION_ACQUIRED user=...`
- `[PlayerData] SESSION_RECOVERED user=...`
- `[PlayerData] SAVED user=... reason=Autosave`
- `[PlayerData] SESSION_RELEASED user=...`
- `[PlayerData] SESSION_LOCKED user=...`
- `[PlayerData] LOAD_FAILED user=...`

### Final runtime result on 2026-08-28

P0.5 gate status: `BLOCKED`

Resolved store confirmed in Studio runtime:

- `SpeedBreakers_PlayerData_DEV_v1`

Production store written during this verification:

- `No observed writes to SpeedBreakers_PlayerData_v1`

### Observed runtime evidence

Initial successful DEV DataStore access:

- Direct server probe `UpdateAsync('codex_probe_direct', ...)` returned success
- Server log showed `[PlayerData] BOOT store=SpeedBreakers_PlayerData_DEV_v1 ...`
- Server log showed `[PlayerData] SESSION_ACQUIRED user=876368822 ...`
- Server log showed `[PlayerData] READY user=876368822`

Test A evidence:

- Before mutate: `Coins=0`
- After live mutate: `Coins=100`
- After rejoin: raw store `Coins=100`, loaded profile `Coins=100`

Test B/C/D evidence:

- Before mutate: `Wins=0`, `Gems=0`, `Rebirth.Count=0`
- After live mutate: `Wins=1`, `Gems=25`, `Rebirth.Count=3`
- After rejoin: raw store and loaded profile still `Wins=1`, `Gems=25`, `Rebirth.Count=3`

Test E/F evidence:

- Rocky pets collected live into `PetIndex.Collected`
- First claim result: `Success=true`, `RewardCash=5000`
- Second same-session claim result: `ALREADY_CLAIMED`
- Third same-session claim result: `ALREADY_CLAIMED`
- After rejoin: `ClaimedRewards.Rocky=true`, collected Rocky pets remained present
- After rejoin claim result: `ALREADY_CLAIMED`

Test G evidence:

- Before mutate: `Speed=0`
- After live server API gain: `Speed=500`
- After second live server API gain: `Speed=2000`
- After rejoin: raw DEV store `Speed=2000`, loaded runtime `Speed=2000`

Test G1 evidence:

- Before respawn: runtime `Speed=2000`
- After `player:LoadCharacter()`: runtime `Speed=2000`
- `Humanoid.WalkSpeed` before respawn: `88.62743377685547`
- `Humanoid.WalkSpeed` after respawn: `88.62743377685547`
- `SpeedMath.StatToWalkSpeed(2000, false)` expected: `88.62743594999665`

Test G2 evidence:

- Before guardian failure: runtime `Speed=2000`
- After Guardian catch / chase failure: runtime `Speed=2000`

Test G3 evidence:

- Runtime `RebirthConfig`: `ResetSpeedOnRebirth=true`, `ResetSpeedTo=0`
- Before rebirth increase: `Rebirth.Count=3`, `Speed=2000`
- After rebirth increase to `4`: runtime `Speed=0`
- After rejoin: raw DEV store `Rebirth.Count=4`, raw DEV store `Speed=0`, loaded runtime `Speed=0`

Test H evidence:

- Before mutate: `Coins=5100`
- After live mutate: `Coins=5107`
- Player was kicked immediately with `Rapid leave test`
- After rejoin: raw store and loaded profile both showed `Coins=5107`

Test I evidence:

- Before mutate: `Wins=1`
- After live mutate: `Wins=3`
- After normal Play stop and rejoin: raw store and loaded profile both showed `Wins=3`

Test K evidence:

- A second same-user runtime loader hit:
- `[PlayerData] SESSION_LOCKED user=876368822 attempt=1`
- `[PlayerData] SESSION_LOCKED user=876368822 attempt=2`
- `[PlayerData] SESSION_LOCKED user=876368822 attempt=3`
- `[PlayerData] SESSION_LOCKED user=876368822 attempt=4`
- Followed by `Server Kick Message: Failed to load your data safely. Please rejoin.`

Test L evidence:

- In `Edit` mode, the DEV record for user `876368822` was seeded with a foreign session:
- `JobId=FOREIGN_STALE_JOB`
- `ServerId=FOREIGN_STALE_SERVER`
- `LastHeartbeat = now - 121`
- Config threshold remained `SessionLockTimeoutSeconds = 120`
- On next Studio Play start, server log showed:
- `[PlayerData] SESSION_RECOVERED user=876368822 job=STUDIO_2e81005c-22b6-4e4e-812f-111f221853a0`
- Post-recovery runtime snapshot showed loaded profile ready on `SpeedBreakers_PlayerData_DEV_v1` with the new session owner attached.

### Final matrix

| Test | Result | Evidence summary |
| --- | --- | --- |
| A - Coins persistence | PASS | `Coins 0 -> 100 -> 100 after rejoin` on `SpeedBreakers_PlayerData_DEV_v1`. |
| B - Wins persistence | PASS | `Wins 0 -> 1 -> 1 after rejoin`. |
| C - Gems persistence | PASS | `Gems 0 -> 25 -> 25 after rejoin`. |
| D - Rebirth persistence | PASS | `Rebirth.Count 0 -> 3 -> 3 after rejoin`. |
| E - Index collection persistence | PASS | Rocky `PetIndex.Collected` entries persisted after rejoin. |
| F - Index reward idempotency | PASS | One Rocky claim succeeded, repeated same-session and post-rejoin claims returned `ALREADY_CLAIMED`. |
| G - Speed persistence | PASS | `Speed 0 -> 500 -> 2000`, then after rejoin raw DEV store and loaded runtime both showed `Speed=2000`. |
| G1 - Respawn preserves Speed | PASS | Character respawn preserved exact runtime `Speed=2000`; `Humanoid.WalkSpeed` stayed `88.62743377685547`, matching `SpeedMath.StatToWalkSpeed(2000, false)`. |
| G2 - Guardian failure preserves Speed | PASS | Guardian catch returned player to failure state without changing runtime `Speed=2000`. |
| G3 - Rebirth reset & persistence | PASS | `RebirthConfig` reset Speed from `2000` to `0`, and raw DEV store plus loaded runtime stayed `0` after rejoin. |
| H - Rapid leave | PASS | `Coins 5100 -> 5107`, immediate kick, `Coins 5107` still loaded after rejoin. |
| I - Server shutdown | PASS | `Wins 1 -> 3`, normal stop, `Wins 3` loaded after restart/rejoin. |
| J - Two-player isolation | BLOCKED | Current Studio session only exposed one playable user/client, so no honest two-player runtime isolation evidence could be captured. |
| K - Concurrent session ownership | PASS | Second same-user loader was rejected with `SESSION_LOCKED` and did not silently overwrite the active session. |
| L - Stale session recovery | PASS | Foreign lock seeded at `now - 121` with timeout `120`; next runtime logged `SESSION_RECOVERED` and reacquired ownership. |

### Before / after checkpoints captured

Before mutation:

- Runtime config probe returned `resolvedStore = SpeedBreakers_PlayerData_DEV_v1`
- Runtime config probe returned `sessionLockTimeoutSeconds = 120`
- Runtime player probe returned `ready = true`

After live mutation:

- Test A: `Coins=100`
- Test B/C/D: `Wins=1`, `Gems=25`, `Rebirth.Count=3`
- Test E/F: Rocky collected set filled, `ClaimedRewards.Rocky=true`, `Coins=5100`
- Test G: `Speed=2000`
- Test G1: respawn preserved `Speed=2000`
- Test G2: Guardian failure preserved `Speed=2000`
- Test G3: rebirth reset changed `Speed=0`
- Test H: `Coins=5107`
- Test I: `Wins=3`

After leave / rejoin:

- Test A: `Coins=100`
- Test B/C/D: `Wins=1`, `Gems=25`, `Rebirth.Count=3`
- Test E/F: `ClaimedRewards.Rocky=true`, Rocky collection persisted, re-claim `ALREADY_CLAIMED`
- Test G: `Speed=2000`
- Test G1: `Speed=2000`, `Humanoid.WalkSpeed=88.62743377685547`
- Test G3: `Speed=0` after rebirth reset and rejoin
- Test H: `Coins=5107`
- Test I: `Wins=3`
- Test L: stale foreign lock at `now - 121` recovered on next runtime start

### Conclusion

The tested single-player persistence path on the DEV DataStore is working in Studio runtime, same-user concurrent acquisition rejection was observed live, and stale-lock recovery was observed live only after seeding a stale foreign session older than the `120s` timeout.

P0.5 is still not fully approved because Test `J` is blocked by the current one-player Studio environment, so the gate for P1 stays closed.
