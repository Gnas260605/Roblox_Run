# 02 - Data Model and Config

## 1. Nguyên tắc

Tách:

- **Static design data**: Config.
- **Runtime player state**: Player profile/session.
- **Temporary gameplay state**: Session-only server memory.

Không trộn ba loại này.

---

# 2. Static config

## ZoneConfig

```lua
return {
    Grass = {
        Id = "Grass",
        DisplayName = "Grass Land",
        Order = 1,
        Enabled = true,
    },

    Rocky = {
        Id = "Rocky",
        DisplayName = "Rocky Land",
        Order = 2,
        Enabled = true,
    },

    Crystal = {
        Id = "Crystal",
        DisplayName = "Crystal",
        Order = 3,
        Enabled = true,
    },
}
```

Tên thực tế phải bám theo map/project hiện tại.

---

## TreadmillConfig

```lua
return {
    GrassBasic = {
        Id = "GrassBasic",
        ZoneId = "Grass",
        GainPerTick = 1,
        TickInterval = 1,
        RequiredProgress = nil,
    },
}
```

Các giá trị +1/+3/+5/+10 trong source là ví dụ design; production nên đặt trong config.

---

## WallConfig

```lua
return {
    Wall01 = {
        Id = "Wall01",
        ZoneId = "Grass",
        Order = 1,
        RequiredSpeed = 20,
        NextCheckpointId = "CP_Grass_01",
        RewardId = "Wall01Reward",
    },
}
```

Wall requirement 20/60/150/300 trong source hiện là ví dụ progression, không mặc định coi là final nếu map thật khác.

---

## PetConfig

```lua
return {
    Bunny = {
        Id = "Bunny",
        DisplayName = "Bunny",
        Rarity = "Common",
        ZoneId = "Grass",
        Buffs = {
            SpeedMultiplier = 0.05,
        },
    },

    Wolf = {
        Id = "Wolf",
        DisplayName = "Wolf",
        Rarity = "Rare",
        ZoneId = "Rocky",
        Buffs = {
            SpeedMultiplier = 0.20,
        },
    },
}
```

Buff ví dụ từ source:

- Bunny +5% Speed
- Fox +10%
- Wolf +20%
- Dragon +35%

Nếu game thật đã đổi thì config phải dùng dữ liệu hiện tại, không lấy ví dụ làm final.

---

## GuardianConfig

```lua
return {
    ShadowSlime = {
        Id = "ShadowSlime",
        ZoneId = "Grass",
        ChaseDuration = 10,
        BaseSpeed = 0,
        Acceleration = 0,
    },
}
```

Source định hướng:

- Zone 1: Shadow Slime
- Zone 2: Wolf Guardian
- Zone 3: Robot Hunter
- Zone 4: Dark Beast
- Final: Shadow Boss

Các chỉ số AI/speed cụ thể chưa được source chốt, phải để config/TBD.

---

# 3. Persistent player profile

Recommended schema:

```lua
export type PlayerProfileData = {
    Version: number,

    Currencies: {
        Coins: number,
        Gems: number,
        Wins: number,
    },

    Progression: {
        HighestZoneId: string?,
        CurrentCheckpointId: string?,
        CompletedWalls: {[string]: boolean},
        CompletedWorlds: {[string]: boolean},
    },

    Pets: {
        Owned: {[string]: number},
        Equipped: {string},
        Favorites: {[string]: boolean},
        Locked: {[string]: boolean},
    },

    PetIndex: {
        Collected: {[string]: boolean},
        ClaimedRewards: {[string]: boolean},
    },

    Trails: {
        Owned: {[string]: boolean},
        Equipped: string?,
    },

    Rebirth: {
        Count: number,
        PermanentMultiplier: number,
    },

    Settings: {
        MusicEnabled: boolean,
        SfxEnabled: boolean,
    },

    DailyRewards: {
        LastClaimTimestamp: number,
        Streak: number,
    },

    Quests: {
        -- future
    },
}
```

---

# 4. Session-only state

Không cần lưu:

```lua
SessionState = {
    CurrentSpeed = 0,
    CurrentZoneId = "Grass",
    IsTraining = false,
    ActiveTreadmillId = nil,

    ActiveChase = nil,

    LastRemoteCall = {},
}
```

Source nói Speed có thể không lưu nếu reset mỗi session hoặc mỗi Win.

Vì chưa chốt, implement phải làm configurable:

```lua
GameConfig.SaveSpeed = false
```

---

# 5. Active Chase runtime object

```lua
ActiveChase = {
    ChaseId = "GUID/unique-id",
    Player = player,
    GuardianId = "ShadowSlime",
    SourcePetId = "Bunny",

    StartedAt = os.clock(),
    EndsAt = os.clock() + duration,

    StartCheckpointId = "CP01",
    TargetSafeZoneId = "CP02",

    State = "Running",
}
```

Không lưu ActiveChase xuống DataStore.

---

# 6. Data invariants

Luôn đảm bảo:

```text
Coins >= 0
Gems >= 0
Wins >= 0
Rebirth.Count >= 0
Pet owned count >= 0
Equipped pet IDs phải tồn tại trong Owned
Equipped count <= slot limit
Checkpoint ID phải tồn tại
Collected PetIndex ID phải tồn tại trong PetConfig
```

---

# 7. Schema versioning

Profile cần:

```lua
Version = 1
```

Khi thay schema:

```text
v1 → v2 migration
```

Không sửa trực tiếp assumption cũ rồi mong DataStore tự tương thích.

---

# 8. Config validation at boot

Server phải warn/error khi:

- duplicate ID;
- invalid ZoneId;
- invalid Pet rarity;
- wall references missing checkpoint;
- reward references missing RewardId;
- guardian references missing zone;
- RequiredSpeed < 0;
- GainPerTick <= 0;
- invalid progression order.

Production recommendation:

```lua
ConfigValidator:ValidateAll()
```

và fail fast trong Studio nếu config nghiêm trọng bị sai.
