# 05 - Persistence and Session Reliability

## 1. Data to save from source design

Cần lưu:

- Wins
- Coins
- Gems
- Pets
- Equipped Pets
- Pet Index
- Trails
- Settings
- Rebirth
- Game progression

Speed:

- source cho phép không lưu nếu reset theo session hoặc Win;
- phải configurable/TBD.

---

# 2. Data access pattern

Không cho từng Service gọi DataStoreService trực tiếp.

Dùng một PlayerDataService/Profile layer.

```text
DataStore
   ↑
PlayerDataService
   ↑
Domain Services
```

---

# 3. Session lifecycle

```text
PlayerAdded
↓
Load profile
↓
Reconcile defaults
↓
Migrate old schema
↓
Mark DataReady
↓
Initialize runtime state
↓
Send sanitized initial state
```

Player không được dùng action reward-sensitive khi DataReady chưa hoàn tất.

---

# 4. Save lifecycle

Save/release khi:

- PlayerRemoving;
- server BindToClose;
- autosave interval nếu framework hỗ trợ.

Không save mỗi lần +1 Speed hoặc mỗi UI click.

---

# 5. Atomic mutation policy

Các mutation có reward/progression nên đi qua một function.

Example:

```lua
PlayerDataService:Update(player, function(data)
    -- validate + mutate
end)
```

Không mutate table profile từ nhiều nơi không kiểm soát.

---

# 6. Duplicate grant recovery

Các reward claim phải có persistent marker.

Example:

```lua
PetIndex.ClaimedRewards["Rocky"] = true
```

Marker và reward mutation phải thực hiện trong cùng transaction/mutation logic ở application level.

---

# 7. Data corruption prevention

Validate trước khi save:

- finite numbers;
- non-negative currency;
- valid pet IDs;
- valid checkpoint IDs;
- equipped pets owned;
- valid enum strings.

Nếu một field corrupt:

- log;
- repair bằng safe fallback;
- không wipe toàn bộ profile nếu có thể tránh.

---

# 8. Migration

Example:

```lua
if data.Version == 1 then
    data.PetIndex = data.PetIndex or {
        Collected = {},
        ClaimedRewards = {},
    }
    data.Version = 2
end
```

Mỗi migration chạy đúng một lần theo version.

---

# 9. Rejoin expectations

Sau rejoin:

Phải còn:

- Wins;
- Coins;
- Gems;
- owned pets;
- equipped pets;
- Pet Index;
- claimed index rewards;
- trails;
- settings;
- rebirth;
- progression/checkpoint theo policy.

Không còn:

- active chase;
- temporary guardian;
- open UI state;
- stale remote cooldown;
- transient task connection.

---

# 10. Server shutdown

BindToClose phải:

- stop accepting new state-changing actions nếu cần;
- flush/release profiles;
- avoid creating rewards during teardown.

---

# 11. Failure handling

Nếu load profile fail:

Không cho player chơi trong trạng thái giả rồi overwrite data.

Preferred:

- retry theo framework;
- show loading/error;
- kick với thông báo an toàn nếu không thể load sau policy retry.

Không tạo profile trắng rồi save đè dữ liệu cũ một cách mù quáng.
