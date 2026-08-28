# 03 - Server Services and State Machines

## 1. PlayerDataService

Responsibilities:

- load profile;
- reconcile defaults;
- run migrations;
- lock session;
- expose safe Get/Mutate API;
- save/release;
- handle PlayerRemoving;
- BindToClose.

Không cho các service khác trực tiếp gọi DataStore.

---

# 2. StatService

Quản lý:

- Current Speed;
- effective multipliers;
- coins/gems/wins mutations.

API gợi ý:

```lua
StatService:GetSpeed(player)
StatService:AddSpeed(player, amount, reason)
StatService:SetSpeed(player, amount, reason)
StatService:AddCoins(player, amount, reason)
StatService:AddGems(player, amount, reason)
StatService:AddWins(player, amount, reason)
```

Mọi mutation nên có `reason` phục vụ debug/audit.

---

# 3. TrainingService

Flow:

```text
Player enters valid treadmill
↓
Server detects/validates presence
↓
Training session starts
↓
Server awards configured gain on interval
↓
Pet/Win/Rebirth/Gamepass multipliers applied
↓
Player leaves treadmill
↓
Training session stops
```

Không cho client tự tick tăng speed.

Ưu tiên server detect region/touch/occupancy hoặc validate liên tục vị trí.

Nếu dùng client input để bắt đầu training, server vẫn phải xác nhận player gần treadmill.

---

# 4. WallService

State flow:

```text
Locked
↓
Eligible
↓
BrokenForPlayer
```

Validation:

- wall exists;
- enabled;
- player đủ progression;
- player đủ Speed;
- player ở gần wall;
- wall chưa được xử lý duplicate cho player nếu reward one-time.

Response:

```lua
{
    Success = true,
    WallId = "Wall01",
    NextCheckpointId = "...",
}
```

Visual phá tường có thể chạy client-side sau khi server confirm.

---

# 5. CheckpointService

Responsibilities:

- register checkpoint;
- validate checkpoint progression;
- set player's latest checkpoint;
- respawn/teleport safely;
- restore on death/reset/fall.

API:

```lua
CheckpointService:SetCheckpoint(player, checkpointId)
CheckpointService:GetCheckpoint(player)
CheckpointService:TeleportToCheckpoint(player)
```

Không để client tự set checkpoint ID bất kỳ.

---

# 6. PetService

Responsibilities:

- validate pet source/spawn;
- grant pet;
- update inventory;
- update Pet Index;
- trigger chase when gameplay requires;
- equip/unequip;
- equip best;
- favorite/lock/delete;
- enforce slot limits.

Pet collect flow:

```text
Request collect
↓
Validate pet source
↓
Validate player proximity/progression
↓
Determine pet result
↓
Grant pet atomically
↓
Mark Index
↓
Start Chase
↓
Notify client
```

Nếu gameplay dùng egg/random pet trong tương lai, RNG phải chạy server-side.

---

# 7. PetIndexService

Responsibilities:

- mark first-time discovery;
- calculate zone/world completion;
- expose sanitized index data;
- validate collection reward.

Không dựa vào UI state.

---

# 8. ChaseService

Chase là state machine quan trọng nhất.

Recommended states:

```text
Idle
Starting
Running
Escaped
Caught
Cancelled
```

Transition:

```text
Idle
 ↓ collect valid pet
Starting
 ↓ guardian successfully created
Running
 ├─ reach target safe zone → Escaped
 ├─ guardian catches player → Caught
 ├─ player leaves / server shuts down → Cancelled
 └─ invalid runtime condition → Cancelled
```

Mỗi player chỉ có tối đa một ActiveChase trừ khi game design sau này đổi.

### StartChase

Server xác định:

- GuardianId;
- duration;
- checkpoint;
- target safe zone;
- chase rules.

Client không truyền Guardian speed hoặc chase duration.

### Escaped

Server xác nhận player thực sự đã tới safe zone/checkpoint hợp lệ.

Sau đó:

- stop Guardian;
- mark chase success;
- reward nếu có;
- update checkpoint/progression;
- send result event.

### Caught

Server xác nhận collision/distance/catch logic.

Sau đó:

- stop Guardian;
- set failed state;
- teleport player về checkpoint;
- không mất pet trong MVP hiện tại;
- optional penalty chỉ dùng nếu config/design đã chốt.

---

# 9. Guardian runtime

Không viết một Script copy riêng cho từng Guardian nếu behavior cơ bản giống nhau.

Dùng:

```text
GuardianConfig + GuardianController
```

Guardian có thể khác nhau bằng config:

- movement speed;
- acceleration;
- chase duration;
- model;
- SFX;
- catch radius;
- behavior type.

Nếu sau này có boss behavior đặc biệt, dùng strategy/component chứ không nhồi hàng chục `if guardian ==`.

---

# 10. WinService

Flow:

```text
Player reaches valid Win Zone
↓
Validate final progression
↓
Ensure current run not already rewarded
↓
Grant Wins
↓
Grant Coins/Gems configured
↓
Apply permanent progression if configured
↓
Reset Speed if configured
↓
Teleport Spawn / next flow
```

Win reward phải idempotent.

Spam touch WinZone không được cộng nhiều lần.

---

# 11. RewardService

Tất cả reward đi qua một gateway chung:

```lua
RewardService:Grant(player, rewardDefinition, reason)
```

RewardDefinition có thể gồm:

```lua
{
    Coins = 500,
    Gems = 20,
    Wins = 1,
    PetId = nil,
    BoostId = nil,
}
```

RewardService validate số âm/NaN/infinite.

---

# 12. RebirthService

Rebirth chưa cần cho MVP đầu nhưng contract nên rõ:

```text
Client requests rebirth
↓
Server checks requirement
↓
Server computes reward
↓
Server resets configured resources
↓
Server increments Rebirth
↓
Server applies permanent multiplier
```

Không cho client gửi multiplier muốn nhận.

---

# 13. Quest / Daily services

Các hệ thống này nhận domain events:

```text
SpeedGained
WallBroken
PetCollected
ChaseEscaped
WinCompleted
```

Thay vì QuestService polling toàn game.

Ví dụ:

```lua
GameEvents.PetCollected:Fire(player, petId)
```

QuestService subscribe và cập nhật progress.

---

# 14. Cross-service event design

Ưu tiên event có ý nghĩa domain:

```text
WallBroken(player, wallId)
PetCollected(player, petId)
ChaseStarted(player, chaseId)
ChaseEscaped(player, chaseId)
ChaseCaught(player, chaseId)
CheckpointReached(player, checkpointId)
WinCompleted(player, worldId)
```

Không phát event mơ hồ như:

```text
DataChanged
ThingDone
UpdateEverything
```
