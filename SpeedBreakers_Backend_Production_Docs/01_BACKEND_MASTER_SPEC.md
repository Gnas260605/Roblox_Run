# 01 - Backend Master Specification

## 1. Mục tiêu hệ thống

Backend của Speed Breakers phải phục vụ gameplay:

```text
Train Speed
→ Break Wall
→ Collect Pet
→ Start Chase
→ Escape / Fail
→ Reach Checkpoint
→ Continue Progression
→ Final Chase
→ Win
```

Backend phải là **nguồn sự thật duy nhất** cho progression và reward.

Client chỉ có trách nhiệm:

- nhận input;
- hiển thị UI;
- animation/VFX/SFX;
- gửi intent hợp lệ lên server;
- render dữ liệu được server xác nhận.

---

# 2. Các domain chính

Backend được chia tối thiểu thành:

```text
PlayerData
Speed / Training
Wall Progression
Zone Progression
Checkpoint
Pet Collection
Pet Inventory / Equip
Chase
Currency / Rewards
Win
Index
Quest
Daily Reward
Rebirth
Shop / Gamepass hooks
```

MVP có thể chưa triển khai tất cả domain, nhưng kiến trúc không được khóa cứng khiến các domain sau khó thêm.

---

# 3. Server-authoritative rules

Server quyết định:

- Speed hiện tại.
- Speed gain hợp lệ.
- Wall nào player được phép phá.
- Zone/checkpoint player đã unlock.
- Pet nào player collect.
- Chase có được bắt đầu hay không.
- Guardian nào spawn.
- Chase thắng/thua.
- Reward.
- Coins/Gems/Wins.
- Pet Index.
- Rebirth.
- Daily/quest reward.
- Data save.

Client tuyệt đối không gửi các kết quả như:

```text
"I gained 100 Speed"
"I broke Wall 5"
"I escaped"
"Give me 5000 Coins"
"I collected Secret Dragon"
```

Client chỉ gửi intent/context tối thiểu.

Ví dụ:

```text
RequestTrain(treadmillId)
RequestBreakWall(wallId)
RequestCollectPet(petSpawnId)
RequestClaimReward(rewardId)
```

Server tự kiểm tra toàn bộ điều kiện.

---

# 4. Recommended server project structure

```text
ReplicatedStorage
├── Shared
│   ├── Config
│   │   ├── GameConfig.lua
│   │   ├── ZoneConfig.lua
│   │   ├── TreadmillConfig.lua
│   │   ├── WallConfig.lua
│   │   ├── PetConfig.lua
│   │   ├── GuardianConfig.lua
│   │   ├── RewardConfig.lua
│   │   ├── RarityConfig.lua
│   │   └── EconomyConfig.lua
│   ├── Types
│   └── Util
└── Remotes

ServerScriptService
├── Bootstrap.server.lua
└── Services
    ├── PlayerDataService.lua
    ├── StatService.lua
    ├── TrainingService.lua
    ├── ZoneService.lua
    ├── WallService.lua
    ├── CheckpointService.lua
    ├── PetService.lua
    ├── PetIndexService.lua
    ├── ChaseService.lua
    ├── RewardService.lua
    ├── WinService.lua
    ├── QuestService.lua
    ├── DailyRewardService.lua
    └── RebirthService.lua
```

Có thể đổi tên cho phù hợp project hiện tại.

Không bắt buộc phải tạo mọi Service ngay lập tức.

---

# 5. Dependency direction

Ưu tiên dependency một chiều:

```text
Config
 ↓
Domain Services
 ↓
Orchestration Services
 ↓
Remote handlers
```

Ví dụ:

```text
WallService
  ├── StatService
  ├── ZoneService
  └── RewardService
```

Không để các Service gọi vòng tròn lẫn nhau.

Nếu có quan hệ vòng tròn, dùng event/signal hoặc tách logic chung thành module khác.

---

# 6. Main progression invariant

Player chỉ được tiến tới nội dung tiếp theo khi server xác nhận.

Ví dụ wall:

```text
Player requests Wall 2
↓
Server checks Wall 2 exists
↓
Server checks current progression allows Wall 2
↓
Server checks Speed >= RequiredSpeed
↓
Server validates player position / proximity if needed
↓
Server marks wall/progression result
↓
Server grants reward if configured
↓
Server notifies client
```

---

# 7. Soft failure policy

Theo game design hiện tại, khi Chase thất bại bản đầu nên:

- teleport về checkpoint gần nhất;
- không mất pet;
- không phạt quá nặng.

Không tự thêm penalty lớn nếu chưa có quyết định thiết kế.

---

# 8. Win behavior

Source design cho phép sau Win:

- +1 Win;
- Coins;
- Gems;
- bonus pet chance;
- teleport về Spawn;
- giữ pet;
- Speed có thể reset tùy thiết kế;
- Win có thể tạo permanent multiplier.

Điểm chưa chốt phải để config/TBD, không hard-code bằng suy đoán.

Ví dụ:

```lua
WinConfig = {
    ResetSpeedOnWin = true, -- TBD by game owner
}
```

---

# 9. Scalability target

Kiến trúc phải hỗ trợ:

- nhiều world;
- nhiều zone;
- nhiều wall;
- nhiều treadmill;
- nhiều pet;
- nhiều Guardian;
- future events;
- future rebirth;
- future monetization.

Không viết logic kiểu:

```lua
if zone == "Rocky" then
elseif zone == "Forest" then
elseif zone == "Lava" then
```

nếu hành vi có thể biểu diễn bằng config.

---

# 10. Production rules

- `--!strict` nơi phù hợp.
- Validate config khi server boot.
- Không dùng magic number rải rác.
- Không dùng `wait()`.
- Không dùng loop vô hạn không kiểm soát.
- Không dùng `RenderStepped` phía server.
- Không tin Attribute/ValueObject do client có thể ảnh hưởng gián tiếp.
- Cleanup connections/tasks.
- Idempotent reward operations.
- Có rate limiting remote.
- Có session ownership/data locking.
- Có logging debug bật/tắt.
