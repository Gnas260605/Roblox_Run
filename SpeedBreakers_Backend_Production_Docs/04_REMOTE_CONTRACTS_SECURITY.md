# 04 - Remote Contracts and Security

## 1. Nguyên tắc

Remote là biên giới không tin cậy.

Mọi dữ liệu từ client đều xem như hostile/untrusted.

Validate:

- type;
- length;
- enum/id;
- existence;
- state;
- proximity;
- cooldown;
- ownership;
- progression.

---

# 2. Recommended remotes

```text
Remotes
├── Training
│   ├── RequestStart
│   └── RequestStop
├── Wall
│   └── RequestBreak
├── Pet
│   ├── RequestCollect
│   ├── RequestEquip
│   ├── RequestUnequip
│   └── RequestEquipBest
├── Index
│   └── RequestClaimReward
├── Rebirth
│   └── RequestRebirth
└── ClientEvents
    ├── StatUpdated
    ├── WallBroken
    ├── PetGranted
    ├── ChaseStarted
    ├── ChaseUpdated
    ├── ChaseEnded
    └── Notification
```

---

# 3. Example remote contract

## RequestBreakWall

Client:

```lua
RequestBreakWall:FireServer(wallId)
```

Server:

```text
1. typeof(wallId) == string
2. length reasonable
3. WallConfig[wallId] exists
4. player character exists/alive
5. player is close enough
6. progression allows this wall
7. current server Speed >= RequiredSpeed
8. request not on cooldown
9. reward not duplicate
```

---

# 4. Never accept reward values

BAD:

```lua
ClaimReward:FireServer({
    Coins = 5000,
    Gems = 200,
})
```

GOOD:

```lua
ClaimReward:FireServer("RockyIndexReward")
```

Server loads exact reward from RewardConfig.

---

# 5. Rate limiting

Per-player, per-action.

Example policy:

```text
Break wall request: 5 / second max
Pet collect: 5 / second max
Equip action: 10 / second max
Claim reward: 2 / second max
Rebirth: 2 / second max
```

Exact values có thể chỉnh.

Repeated invalid spam có thể log/warn.

Không kick ngay chỉ vì lag tạo duplicate request, trừ khi anti-cheat policy riêng đã chốt.

---

# 6. Spatial validation

Các action gắn với map nên validate khoảng cách server-side:

- treadmill;
- wall;
- pet pickup;
- checkpoint;
- safe zone;
- win zone.

Không chỉ tin `Touched` phía client.

---

# 7. Idempotency

Các hành động reward-sensitive phải idempotent:

- claim index reward;
- win;
- wall one-time reward;
- daily reward;
- quest reward;
- rebirth.

Ví dụ:

```text
Request A
Request A again due to lag
```

Kết quả chỉ grant một lần.

---

# 8. Remote response pattern

Ưu tiên response có structure:

```lua
{
    Success = false,
    Code = "NOT_ENOUGH_SPEED",
}
```

Không gửi stack trace/server internals về client.

Possible error codes:

```text
INVALID_ID
INVALID_STATE
NOT_ENOUGH_SPEED
TOO_FAR
ALREADY_CLAIMED
NOT_ELIGIBLE
RATE_LIMITED
DATA_NOT_READY
```

---

# 9. Exploit resistance

Exploit client có thể:

- spam remote;
- forge wallId;
- forge petId;
- teleport local character;
- edit local UI;
- edit local ValueObject;
- call remote out of order.

Backend phải vẫn giữ invariant.

---

# 10. Anti-teleport note

Không tự động ban player chỉ vì speed/position bất thường.

Roblox physics/network ownership/lag có thể tạo false positive.

Security ưu tiên:

- reject impossible reward/action;
- correct state;
- log suspicious patterns;
- optional anti-cheat separate layer.

---

# 11. Client replication

Chỉ replicate dữ liệu client cần để render.

Không replicate:

- secret reward formulas nếu không cần;
- server-only anti-abuse state;
- raw datastore profile object.

Expose sanitized view model.
