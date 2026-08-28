# 07 - AI Implementation Rules

## 1. Source of truth

AI phải đọc `SOURCE_GAME_DESIGN.md` trước.

Không thay gameplay loop:

```text
Train → Break → Collect Pet → Chase → Escape → Progress → Win
```

---

# 2. Inspect before editing

Trước khi code:

- scan Explorer/project tree;
- tìm existing data system;
- tìm existing remotes;
- tìm current stats;
- tìm current zone/wall/pet scripts;
- tìm cleanup utility;
- tìm UI integration points.

Không tạo duplicate system nếu project đã có.

---

# 3. No hard-coding rule

Không hard-code:

- zone-specific branches;
- pet-specific branches;
- wall-specific logic;
- treadmill-specific logic;
- reward amounts;
- guardian parameters.

Nếu behavior cùng loại, dùng config.

---

# 4. Do not rewrite everything

Refactor từng lớp.

Recommended order:

```text
1. Data/Profile foundation
2. Config
3. Stats
4. Training
5. Wall
6. Checkpoint
7. Pet
8. Chase
9. Win
10. Index
11. Extra systems
```

Game phải runnable sau mỗi phase.

---

# 5. Server trust rule

Mọi progression/economy authority phải ở server.

Client animation không phải game truth.

---

# 6. No invented design

Nếu source chưa quyết định:

- Speed có save hay không;
- exact Guardian speed;
- exact chase acceleration;
- exact reward values;
- exact rebirth costs;
- exact world unlock thresholds;

thì:

- expose as config;
- use existing values if project already has;
- otherwise mark TBD.

Không tự chọn số rồi coi là final.

---

# 7. Safe API design

Mỗi Service nên có API nhỏ, rõ.

Không expose profile raw table cho toàn project nếu tránh được.

---

# 8. Cleanup

Mọi:

- RBXScriptConnection;
- spawned Guardian;
- task;
- timer;
- player runtime state;

phải cleanup khi:

- chase end;
- character reset;
- PlayerRemoving;
- service shutdown.

---

# 9. Error handling

Expected user errors không nên throw stack trace.

Return typed result/error code.

Unexpected invariant errors phải warn/error rõ context.

---

# 10. Debug mode

Dùng config:

```lua
Debug = false
```

Debug logs ví dụ:

```text
[Training] Sang started GrassBasic
[Wall] Sang broke Wall02
[Pet] Sang collected Wolf
[Chase] started id=...
[Chase] escaped id=...
```

Không spam production output.

---

# 11. Naming convention

Recommended:

```text
XxxService
XxxConfig
RequestXxx
XxxStarted
XxxCompleted
```

IDs stable, không dùng DisplayName làm key nếu có thể.

---

# 12. Comments

Comment giải thích "why", không comment lại từng dòng code.

---

# 13. Test before final response

AI phải chạy/test tối thiểu theo `06_TEST_PLAN_ACCEPTANCE.md`.

Nếu không thể test trong môi trường hiện tại, phải nói rõ test nào chưa chạy.

Không được nói "production ready" nếu chưa verify.
