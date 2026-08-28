# SPEED BREAKERS / RUN, BREAK & COLLECT
## FULL GAME FLOW + PRODUCTION ALGORITHMS v1.0

> Mục tiêu tài liệu: làm **nguồn logic chuẩn cho AI/Codex** khi code game.  
> AI không được chỉ đọc mô tả tính năng rồi tự suy diễn. Mọi hệ thống phải triển khai theo **flow + state + điều kiện + thuật toán + dữ liệu đầu vào/đầu ra** trong tài liệu này.

---

# 0. SOURCE-OF-TRUTH RULE

Gameplay cốt lõi đã chốt:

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

Các phần chưa được thiết kế gốc chốt con số cụ thể như:
- tốc độ Guardian;
- hệ số Rebirth chính xác;
- giá Robux;
- required Rebirth của từng treadmill;
- reward chính xác;
- Speed có save vĩnh viễn hay reset;

phải để trong Config/TBD, **không được AI tự nghĩ số rồi hard-code**.

---

# 1. GAME STATE MODEL

Mỗi player có 3 lớp trạng thái.

## 1.1 Persistent State

Dữ liệu lưu qua rejoin:

```lua
PlayerData = {
    Coins = 0,
    Gems = 0,
    Wins = 0,

    Rebirths = 0,

    Pets = {},
    EquippedPets = {},
    PetIndex = {},

    Trails = {},

    Progression = {
        HighestZone = 1,
        LastCheckpointId = "Spawn",
        CompletedWalls = {},
        CompletedWorlds = {},
    },

    Entitlements = {},

    Settings = {},
}
```

## 1.2 Session State

Không nhất thiết lưu:

```lua
SessionState = {
    Speed = 0,

    CurrentZoneId = "Spawn",
    CurrentCheckpointId = "Spawn",

    TrainingMachineId = nil,

    ActiveChase = nil,

    RunId = nil,
}
```

## 1.3 Runtime State

Chỉ tồn tại khi đang chơi:

```lua
Runtime = {
    Character = character,

    ActiveTrainingSession = nil,

    ActiveGuardian = nil,

    Cooldowns = {},

    LastValidPosition = nil,
}
```

---

# 2. MASTER PLAYER FLOW

```text
PLAYER JOINS
↓
Load Profile
↓
Validate / Migrate Data
↓
Create Session State
↓
Spawn at Last Valid Checkpoint or Spawn
↓
Initialize HUD
↓
Determine Current Zone
↓
Player may Train
↓
Player gains enough Speed
↓
Player attempts Wall
↓
Wall validation
├─ FAIL → show requirement → return to Train
└─ SUCCESS
    ↓
    Enter Pet Area
    ↓
    Collect Pet
    ↓
    Grant Pet
    ↓
    Trigger Guardian Chase
    ↓
    Chase State Machine
    ├─ CAUGHT
    │   ↓
    │   Return to latest Checkpoint
    │   Keep Pet
    │   Resume progression
    │
    └─ ESCAPED
        ↓
        Activate next Checkpoint
        ↓
        Unlock next Training Zone
        ↓
        Better Treadmill
        ↓
        Repeat
        ↓
        Final Chase
        ↓
        Win Zone
        ↓
        Grant Win/Rewards
        ↓
        Post-Win Reset/Return
```

---

# 3. PLAYER JOIN ALGORITHM

## Input

```text
Player
```

## Algorithm

```text
1. PlayerAdded fires.
2. Load player profile from DataStore/Profile layer.
3. If load fails:
   3.1 retry according to persistence policy.
   3.2 do NOT create fake blank writable data.
4. Reconcile missing default fields.
5. Run schema migration if DataVersion is old.
6. Validate:
   - currencies >= 0
   - valid checkpoint
   - valid pet IDs
   - equipped pets are owned
7. Create SessionState.
8. Determine starting checkpoint:
   IF saved checkpoint exists and is valid
       use saved checkpoint
   ELSE
       use Spawn.
9. CharacterAdded.
10. Move player to checkpoint.
11. Replicate sanitized state to client.
12. Mark PlayerReady = true.
13. Enable gameplay actions.
```

## Invariant

```text
No reward-sensitive action before PlayerReady == true.
```

---

# 4. TRAINING MACHINE FLOW

Game có nhiều treadmill/máy chạy với độ mạnh khác nhau.

Không viết Script riêng cho từng máy.

## 4.1 Machine Definition

```lua
TrainingMachines = {
    Starter = {
        Id = "Starter",
        ZoneId = "Spawn",
        BaseGain = 1,
        TickInterval = 1,

        UnlockRule = nil,
    },

    Machine02 = {
        Id = "Machine02",
        ZoneId = "Rocky",
        BaseGain = 5,
        TickInterval = 1,

        UnlockRule = {
            Mode = "ANY",
            Conditions = {
                {
                    Type = "Rebirth",
                    Minimum = 3,
                },

                {
                    Type = "Entitlement",
                    Id = "Machine02Permanent",
                },
            },
        },
    },
}
```

Các số trên là schema example, không phải balancing final.

---

# 5. ACCESS ALGORITHM

Dùng chung cho treadmill, zone, feature, reward.

## EvaluateUnlockRule(player, rule)

```text
IF rule == nil
    RETURN ALLOWED

results = []

FOR each condition in rule.Conditions
    result = EvaluateCondition(player, condition)
    append result

IF rule.Mode == "ANY"
    IF at least one result == true
        RETURN ALLOWED
    ELSE
        RETURN LOCKED

IF rule.Mode == "ALL"
    IF all results == true
        RETURN ALLOWED
    ELSE
        RETURN LOCKED
```

## EvaluateCondition

### Rebirth

```text
player.Rebirths >= condition.Minimum
```

### Wins

```text
player.Wins >= condition.Minimum
```

### ZoneUnlocked

```text
ZoneService:IsUnlocked(player, condition.ZoneId)
```

### WallCompleted

```text
player.Progression.CompletedWalls[WallId] == true
```

### PetOwned

```text
PetService:GetOwnedCount(player, PetId) >= RequiredCount
```

### Entitlement

```text
player.Entitlements[EntitlementId] == true
```

---

# 6. TRAINING START ALGORITHM

```text
Player touches/interacts with Machine
↓
Read MachineId
↓
Validate machine config exists
↓
Validate player Character/Humanoid alive
↓
Validate physical proximity / machine bounds
↓
Validate player may enter machine Zone
↓
Evaluate UnlockRule
├─ LOCKED
│   ↓
│   Return lock reason
│   Show:
│   - Required Rebirth / Wins / etc.
│   - optional Robux unlock
│
└─ ALLOWED
    ↓
    Stop previous training session if any
    ↓
    Create ActiveTrainingSession
    ↓
    Start controlled server tick
```

---

# 7. SPEED GAIN ALGORITHM

## Formula

```text
EffectiveGain =
BaseMachineGain
× PetMultiplier
× RebirthMultiplier
× WinMultiplier
× GamepassMultiplier
× TemporaryBoostMultiplier
```

## Pseudocode

```text
FUNCTION CalculateSpeedGain(player, machineId):

    machine = MachineConfig[machineId]

    base = machine.BaseGain

    petMultiplier = PetService:GetSpeedMultiplier(player)
    rebirthMultiplier = RebirthService:GetSpeedMultiplier(player)
    winMultiplier = WinService:GetSpeedMultiplier(player)
    passMultiplier = MonetizationService:GetSpeedMultiplier(player)
    boostMultiplier = BoostService:GetSpeedMultiplier(player)

    gain =
        base
        * petMultiplier
        * rebirthMultiplier
        * winMultiplier
        * passMultiplier
        * boostMultiplier

    RETURN SanitizeNumber(gain)
```

## Server tick

```text
WHILE training session is active:

    validate player still alive
    validate player still near machine
    validate machine still enabled

    gain = CalculateSpeedGain(...)

    StatService:AddSpeed(player, gain)

    wait machine.TickInterval
```

Không dùng RenderStepped cho server training.

---

# 8. TRAINING STOP ALGORITHM

Stop training khi:

```text
player exits machine bounds
OR character dies
OR player teleports
OR player starts another machine
OR machine becomes disabled
OR player leaves
```

Algorithm:

```text
IF ActiveTrainingSession exists
    mark session inactive
    cleanup tasks/connections
    SessionState.TrainingMachineId = nil
    notify client
```

---

# 9. PAID MACHINE UNLOCK FLOW

Nếu machine cho phép mở bằng Robux:

```text
Machine Locked
↓
UI shows normal requirement
+
Premium Unlock option
↓
Player chooses purchase
↓
Marketplace purchase flow
↓
Server receipt processing
↓
Validate ProductId
↓
Check receipt not already processed
↓
Grant permanent entitlement
↓
Persist entitlement
↓
Mark receipt processed
↓
Refresh Access state
↓
Machine usable immediately
```

## Critical rule

Nếu máy yêu cầu:

```text
Rebirth >= 5
OR
Own Machine entitlement
```

và player mua entitlement khi Rebirth = 1:

```text
CanUseMachine = true
Rebirth stays = 1
```

Không set:

```text
Rebirth = 5
```

---

# 10. WALL FLOW

Wall là progression gate.

## Wall definition

```lua
WallConfig = {
    Wall01 = {
        Id = "Wall01",
        ZoneId = "Grass",
        RequiredSpeed = 20,
        Order = 1,
        NextAreaId = "PetArea01",
    },
}
```

RequiredSpeed từ file design có ví dụ 20 / 60 / 150 / 300 nhưng production phải lấy Config thực tế.

---

# 11. WALL BREAK ALGORITHM

```text
Player reaches Wall
↓
Request/trigger Break
↓
Validate WallId
↓
Validate player alive
↓
Validate proximity
↓
Validate correct progression order
↓
Read server Speed
↓
IF Speed < RequiredSpeed
    RETURN NOT_ENOUGH_SPEED
    show:
    CurrentSpeed / RequiredSpeed
ELSE
    mark wall completed for player/run
    run break VFX
    allow access to next area
    optional reward
```

## Pseudocode

```text
FUNCTION TryBreakWall(player, wallId):

    wall = WallConfig[wallId]

    IF wall == nil
        RETURN INVALID_WALL

    IF not IsNearWall(player, wall)
        RETURN TOO_FAR

    IF not ProgressionAllowsWall(player, wall)
        RETURN WRONG_PROGRESSION

    speed = StatService:GetSpeed(player)

    IF speed < wall.RequiredSpeed
        RETURN {
            Success = false,
            Code = "NOT_ENOUGH_SPEED",
            Current = speed,
            Required = wall.RequiredSpeed,
        }

    IF AlreadyCompletedForCurrentRun(player, wallId)
        RETURN ALREADY_COMPLETED

    MarkCompleted(player, wallId)

    RETURN SUCCESS
```

---

# 12. PET AREA FLOW

Sau Wall:

```text
Wall Broken
↓
Enter Pet Area
↓
Pet becomes collectible
↓
Player interacts
↓
Validate pet source
↓
Grant pet
↓
Update Pet Index
↓
Trigger Chase
```

---

# 13. PET COLLECT ALGORITHM

```text
FUNCTION CollectPet(player, petSourceId):

1. Find pet source.
2. Validate source exists.
3. Validate source belongs to current progression.
4. Validate player is close enough.
5. Validate not already consumed if source is one-time.
6. Determine PetId.
7. Validate PetConfig[PetId].
8. Grant pet inventory.
9. Mark PetIndex collected.
10. Save/update profile state.
11. Mark source consumed for current run if required.
12. Fire domain event PetCollected.
13. Start Chase.
14. Notify client.
```

## Critical rule

Grant pet trước khi Chase.

Theo MVP:

```text
If player is caught:
pet remains owned.
```

---

# 14. PET BUFF ALGORITHM

Mỗi pet có buff.

Example schema:

```lua
Buffs = {
    SpeedMultiplier = 0.20,
    CoinMultiplier = 0,
    WinMultiplier = 0,
}
```

Đề xuất tính multiplier:

```text
TotalPetSpeedMultiplier =
1 + sum(speed bonuses of equipped pets)
```

Hoặc theo design mới nếu sau này đổi sang multiplicative.

Phương pháp phải được Config/Service hóa, không để mỗi pet tự viết Script.

---

# 15. CHASE STATE MACHINE

Đây là hệ thống tạo identity cho game.

States:

```text
IDLE
↓
STARTING
↓
RUNNING
├─ ESCAPED
├─ CAUGHT
└─ CANCELLED
```

---

# 16. START CHASE ALGORITHM

Trigger mặc định:

```text
Successful Pet Collect
```

Algorithm:

```text
FUNCTION StartChase(player, petId, sourceArea):

1. IF player already has ActiveChase:
       reject or cleanup according to policy.

2. Determine current Zone.

3. Determine GuardianConfig for current encounter.

4. Determine:
   - guardian spawn point
   - target safe zone/checkpoint
   - chase duration
   - catch radius
   - guardian movement config

5. Create unique ChaseId.

6. Create ActiveChase:
   State = STARTING.

7. Spawn Guardian.

8. Validate Guardian spawned successfully.

9. Set:
   State = RUNNING
   StartedAt = server time.

10. Notify client:
    - RUN!
    - Guardian name
    - timer
    - target safe zone

11. Start Guardian controller.
```

---

# 17. GUARDIAN CHASE ALGORITHM

High-level:

```text
WHILE chase.State == RUNNING:

    IF player no longer valid
        Cancel chase

    playerPos = validated HRP position
    guardianPos = Guardian root position

    targetDirection = playerPos - guardianPos

    desiredSpeed =
        BaseSpeed
        + acceleration based on elapsed chase time

    move Guardian toward target

    distance = magnitude(playerPos - guardianPos)

    IF distance <= CatchRadius
        CatchPlayer()
        BREAK

    IF player reached valid TargetSafeZone
        EscapeSuccess()
        BREAK

    IF chase duration exceeded
        apply encounter rule:
        either escape / fail / continue
        according to Config
```

Exact Guardian pathfinding/movement style chưa được source chốt, nên implementation có thể dùng direct movement/pathfinding tùy map nhưng phải giữ state machine trên.

---

# 18. ESCAPE ALGORITHM

```text
FUNCTION CompleteEscape(player, chaseId):

1. Validate ActiveChase exists.
2. Validate ChaseId matches.
3. Validate state == RUNNING.
4. Validate player physically reached target Safe Zone.
5. Set state = ESCAPED.
6. Stop Guardian AI.
7. Destroy Guardian.
8. Cleanup timers/tasks.
9. Activate next Checkpoint.
10. Unlock next progression step.
11. Grant configured chase reward.
12. Fire ChaseEscaped event.
13. Notify client: You Escaped!
14. Clear ActiveChase.
```

---

# 19. CAUGHT ALGORITHM

```text
FUNCTION CatchPlayer(player, chaseId):

1. Validate ActiveChase.
2. Validate state == RUNNING.
3. Set state = CAUGHT.
4. Stop Guardian.
5. Destroy Guardian.
6. Cleanup chase tasks.
7. Keep collected pet.
8. Do NOT apply heavy penalty unless config says so.
9. Teleport player to latest valid Checkpoint.
10. Fire ChaseCaught.
11. Notify client.
12. Clear ActiveChase.
```

---

# 20. CHECKPOINT FLOW

Checkpoint có vai trò:

```text
safe respawn
+
progression anchor
+
chase destination
```

Algorithm:

```text
Player reaches Checkpoint
↓
Validate checkpoint belongs to allowed progression
↓
Compare checkpoint order
↓
IF newer/equal allowed checkpoint
    save CurrentCheckpointId
    update HighestZone if necessary
↓
notify client
```

Không cho client gửi arbitrary checkpoint ID để unlock map.

---

# 21. ZONE PROGRESSION ALGORITHM

Map design hiện tại là linear progression.

```text
Zone N
↓
Train
↓
Wall N
↓
Pet N
↓
Chase N
↓
Checkpoint N+1
↓
Zone N+1
```

## Unlock zone

```text
Zone N+1 is unlocked
ONLY IF
required progression event from Zone N is completed.
```

Có thể config:

```lua
ZoneConfig = {
    Rocky = {
        Order = 2,
        UnlockRule = {
            Type = "CheckpointReached",
            CheckpointId = "RockyEntrance",
        },
    },
}
```

---

# 22. WIN FLOW

Final progression:

```text
Final Wall
↓
Final Pet/Encounter
↓
Final Chase
↓
Final Safe Zone / Win Portal
↓
Win Validation
↓
Reward
↓
Post-Win Flow
```

---

# 23. WIN ALGORITHM

```text
FUNCTION CompleteWin(player, worldId):

1. Validate player profile ready.
2. Validate WorldId.
3. Validate required final progression completed.
4. Validate current RunId has not already received Win.
5. Mark RunId completed.
6. Add +1 Win.
7. Grant configured Coins.
8. Grant configured Gems.
9. Grant optional bonus pet chance.
10. Apply permanent multiplier if design config says so.
11. Reset Speed if GameConfig.ResetSpeedOnWin == true.
12. Determine post-win destination.
13. Teleport player.
14. Save progression.
15. notify client.
```

Spam Win portal must not duplicate reward.

---

# 24. REBIRTH FLOW

Rebirth là meta progression, có thể thêm sau MVP nhưng business logic phải chuẩn.

```text
Player meets Rebirth requirement
↓
Request Rebirth
↓
Server validates requirement
↓
Reset configured resources
↓
Increment Rebirth
↓
Increase permanent multiplier
↓
Refresh machine access
↓
Respawn/return to progression start if configured
```

## Algorithm

```text
FUNCTION TryRebirth(player):

    requirement = RebirthConfig:GetRequirement(player.Rebirths + 1)

    IF player.Speed < requirement.RequiredSpeed
        RETURN NOT_ELIGIBLE

    reset configured stats
    player.Rebirths += 1

    recompute permanent multiplier

    RETURN SUCCESS
```

Exact requirement phải ở Config.

---

# 25. PET INDEX FLOW

Index không chỉ là UI.

Server truth:

```text
Pet Config
+
Player PetIndex
↓
Zone completion
↓
Reward eligibility
```

Algorithm:

```text
petsInZone = all PetConfig where ZoneId == selectedZone
collected = count where Player.PetIndex[PetId] == true
total = #petsInZone

percent =
IF total == 0
    0
ELSE
    collected / total
```

Claim:

```text
IF percent < RequiredPercent
    reject

IF reward already claimed
    reject

mark claimed
grant exact configured reward
```

---

# 26. QUEST EVENT FLOW

Không polling.

Các hệ thống phát domain event:

```text
SpeedGained
WallBroken
PetCollected
ChaseEscaped
ChaseCaught
WinCompleted
RebirthCompleted
```

QuestService lắng nghe.

Example:

```text
Quest: Break 5 Walls

On WallBroken:
    progress += 1

IF progress >= 5:
    Completed = true
```

---

# 27. DAILY REWARD FLOW

```text
Player opens Daily Reward
↓
Server reads LastClaimTimestamp
↓
Calculate current eligibility
↓
IF eligible
    grant configured Day reward
    update streak
    save timestamp
ELSE
    return remaining time
```

Không dùng client clock làm authority.

---

# 28. CURRENCY ALGORITHM

Mọi add/remove currency phải đi qua một service.

```text
AddCurrency(player, currency, amount, reason)
```

Validate:

```text
amount is number
amount finite
amount >= 0
currency exists
```

Spend:

```text
IF balance < cost
    reject

balance -= cost
```

Không để Script khác mutate Coins/Gems trực tiếp.

---

# 29. PET EQUIP ALGORITHM

```text
Request Equip Pet
↓
Validate PetId
↓
Validate player owns pet
↓
Validate not already equipped
↓
Validate equip slots
↓
Equip
↓
Recompute pet multipliers
```

Equip Best:

```text
owned pets
↓
calculate score for selected progression stat
↓
sort descending
↓
take first N based on equip slots
↓
equip deterministically
```

---

# 30. DEATH / RESET FLOW

```text
Character dies
↓
Stop training
↓
Cancel/resolve active movement tasks
↓
Cleanup Guardian if needed
↓
Respawn
↓
Teleport to latest valid Checkpoint
↓
Restore session-compatible state
```

Nếu chết trong Chase, MVP có thể coi là Caught.

Phải thống nhất trong ChaseService, không để DeathScript và ChaseScript xử lý riêng rồi conflict.

---

# 31. PLAYER LEAVE FLOW

```text
PlayerRemoving
↓
Stop training
↓
Cancel Chase
↓
Destroy Guardian
↓
Cleanup connections/tasks
↓
Validate profile
↓
Save/release profile
↓
Remove runtime state
```

---

# 32. SERVER SHUTDOWN FLOW

```text
BindToClose
↓
Stop new state-changing actions
↓
Cleanup active runtime
↓
Save/release profiles
↓
Shutdown
```

---

# 33. CORE SERVICE RESPONSIBILITIES

```text
PlayerDataService
    persistence + migrations

AccessService
    generic unlock conditions

StatService
    Speed / Coins / Gems / Wins

TrainingService
    treadmill sessions

ZoneService
    zone access/progression

WallService
    wall validation/breaking

CheckpointService
    safe progression anchors

PetService
    ownership/equip/buffs

PetIndexService
    collection tracking

ChaseService
    chase state machine

GuardianService
    guardian runtime movement

RewardService
    reward gateway

WinService
    completion logic

RebirthService
    rebirth meta progression

MonetizationService
    pass/product entitlements

QuestService
    quest progress from domain events

DailyRewardService
    daily claim state
```

Có thể merge một số Service nếu project nhỏ, nhưng trách nhiệm logic không được lẫn lộn.

---

# 34. REMOTE RULE

Client chỉ gửi intent:

```text
RequestUseMachine(machineId)
RequestBreakWall(wallId)
RequestCollectPet(sourceId)
RequestEquipPet(petId)
RequestClaimIndexReward(zoneId)
RequestRebirth()
```

Client không được gửi:

```text
gainAmount
rewardAmount
newRebirthCount
newWins
newCoins
escaped = true
petRarity
requiredSpeed
```

Server phải tự tính.

---

# 35. CONFIG-DRIVEN RULE

Không viết:

```lua
if zone == "Rocky" then
elseif zone == "Lava" then
elseif zone == "Crystal" then
```

nếu behavior khác nhau chỉ ở dữ liệu.

Dùng:

```text
ZoneConfig
WallConfig
PetConfig
GuardianConfig
TrainingMachineConfig
RewardConfig
RebirthConfig
MonetizationConfig
```

---

# 36. MASTER RUN STATE MACHINE

Mỗi run có thể mô hình hóa:

```text
SPAWNED
↓
TRAINING
↓
WALL_READY
↓
WALL_BROKEN
↓
PET_AVAILABLE
↓
PET_COLLECTED
↓
CHASE_RUNNING
├─ CHASE_FAILED
│      ↓
│   CHECKPOINT
│
└─ CHASE_ESCAPED
       ↓
    CHECKPOINT
       ↓
    NEXT_ZONE
       ↓
    TRAINING
       ↓
    ...
       ↓
    FINAL_CHASE
       ↓
      WON
```

Không nhất thiết phải lưu enum này nguyên xi trong DataStore, nhưng logic server phải tôn trọng thứ tự.

---

# 37. MAIN LOOP ALGORITHM

```text
WHILE player has not completed final zone:

    zone = GetCurrentZone(player)

    machine = GetBestAvailableTrainingMachine(player, zone)

    WHILE Speed < CurrentWall.RequiredSpeed:
        player trains
        server adds validated Speed

    result = TryBreakWall(player, CurrentWall)

    IF result fails:
        continue training

    pet = CollectAvailablePet(player)

    IF pet successfully collected:
        StartChase(player)

    chaseResult = WaitForChaseResolution()

    IF chaseResult == CAUGHT:
        ReturnToCheckpoint(player)
        continue

    IF chaseResult == ESCAPED:
        ActivateNextCheckpoint(player)
        AdvanceZone(player)

CompleteWin(player)
```

Đây là **logic gameplay**, không phải literal blocking while-loop để copy nguyên vào Roblox server.

AI phải triển khai event-driven/state-driven, không treo thread chờ cả gameplay.

---

# 38. AI IMPLEMENTATION ORDER

AI phải code theo thứ tự:

```text
PHASE 1
Audit project

PHASE 2
PlayerData + Config + AccessService

PHASE 3
Stat + Training

PHASE 4
Wall + Zone + Checkpoint

PHASE 5
Pet + Pet Index

PHASE 6
Chase + Guardian

PHASE 7
Win

PHASE 8
Rebirth + machine unlock

PHASE 9
Monetization

PHASE 10
Quest + Daily + Shop extras

PHASE 11
Integration tests
```

Không code Shop/Rebirth đẹp trước khi core loop Train → Wall → Pet → Chase → Win chạy ổn định.

---

# 39. ACCEPTANCE SCENARIO — NEW PLAYER

Expected:

```text
Join
↓
Spawn
↓
Speed = initial config
↓
Starter treadmill unlocked
↓
Higher treadmill locked
↓
Train
↓
Speed reaches Wall 1
↓
Break Wall 1
↓
Collect Pet
↓
Pet added
↓
Chase starts
↓
Escape
↓
Checkpoint activates
↓
Next treadmill/zone becomes available
```

---

# 40. ACCEPTANCE SCENARIO — PAID MACHINE

```text
Player Rebirth = 1
Machine requires Rebirth 5 OR entitlement

Before purchase:
CanUse = false

Purchase entitlement:
Entitlement = true

After receipt:
CanUse = true

Rebirth still = 1
```

---

# 41. ACCEPTANCE SCENARIO — CHASE FAIL

```text
Collect Wolf
↓
Wolf is granted
↓
Guardian starts
↓
Player caught
↓
Guardian cleanup
↓
Player returns checkpoint
↓
Wolf remains owned
```

---

# 42. ACCEPTANCE SCENARIO — WIN DUPLICATE

```text
Player reaches WinPortal
↓
CompleteWin
↓
+1 Win

Player triggers portal repeatedly
↓
No additional Win for same completed RunId
```

---

# 43. AI FINAL RULES

AI MUST NOT:

- hard-code each treadmill;
- hard-code each pet;
- hard-code each wall;
- put economy authority on client;
- treat UI state as game truth;
- silently invent missing balancing values;
- create duplicate Profile/Data systems;
- bypass progression by setting Rebirth/Wins;
- make Robux unlock modify unrelated progression;
- declare production-ready without test.

AI MUST:

- inspect existing code first;
- preserve existing compatible systems;
- use config-driven logic;
- use server authority;
- implement explicit algorithms/states;
- return exact files changed;
- report assumptions/TBD;
- run acceptance tests.
