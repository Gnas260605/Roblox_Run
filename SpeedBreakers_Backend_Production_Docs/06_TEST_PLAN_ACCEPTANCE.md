# 06 - Test Plan and Acceptance Criteria

## 1. Mục tiêu

AI không được kết luận "done" chỉ vì không còn syntax error.

Phải test behavior.

---

# 2. Player Data tests

### New player

Expected:

- default profile hợp lệ;
- currencies không âm;
- pet inventory rỗng hoặc đúng default;
- checkpoint/spawn đúng;
- no error.

### Rejoin

Expected persistent data còn nguyên.

### Two servers / session lock

Không được load cùng profile writable ở hai server đồng thời.

---

# 3. Training tests

### Valid treadmill

- đứng đúng treadmill;
- Speed tăng đúng config.

### Leave treadmill

- gain dừng.

### Remote spam

- không nhân đôi tick.

### Fake treadmill ID

- reject.

### Far-away request

- reject.

---

# 4. Wall tests

### Under requirement

Example:

```text
Required = 60
Player Speed = 47
```

Expected:

```text
NOT_ENOUGH_SPEED
```

No progression/reward.

### Meets requirement

Expected:

- wall success;
- progression updated;
- client notified.

### Spam same wall

No duplicate reward.

### Future wall out of order

Reject if progression requires earlier content.

---

# 5. Pet collect tests

### Valid collect

Expected:

- pet ownership increment;
- Pet Index marked;
- Chase starts.

### Duplicate collect request

Must not duplicate one-time pickup unless design says spawn is repeatable.

### Invalid pet ID

Reject safely.

### Far away

Reject.

---

# 6. Chase tests

### Start

One ActiveChase max per player.

### Escape

Player reaches correct target Safe Zone:

- chase ends as Escaped;
- guardian cleanup;
- reward/progression once;
- checkpoint updates if intended.

### Caught

- chase ends as Caught;
- guardian cleanup;
- teleport to checkpoint;
- pet remains in MVP behavior.

### Player dies

No orphan guardian/tasks.

### Player leaves

Cleanup.

### Server shutdown

Cleanup without reward duplication.

---

# 7. Checkpoint tests

- valid checkpoint sets;
- older checkpoint cannot downgrade if policy forbids;
- invalid ID rejected;
- death returns to latest valid checkpoint.

---

# 8. Win tests

### Valid final completion

- +Win;
- configured coins/gems;
- final reward once;
- post-win flow correct.

### WinZone touch spam

Only one reward per completed run.

---

# 9. Pet inventory tests

- equip owned pet;
- reject unowned;
- slot limit enforced;
- unequip;
- equip best deterministic;
- delete respects locked/favorite rules if implemented;
- rejoin preserves equip state.

---

# 10. Pet Index tests

- uncollected pet hidden;
- collected pet visible;
- completion count correct;
- reward locked before requirement;
- claim works once;
- rejoin stays claimed.

---

# 11. Economy tests

For each currency mutation:

- cannot become NaN;
- cannot become infinity;
- cannot become negative unless explicitly allowed;
- client cannot set arbitrary value.

---

# 12. Exploit simulation

From command bar/test client attempt:

```text
Break end-game wall at spawn
Claim index reward without pets
Collect Secret pet by sending ID
Send huge reward amount
Spam Win remote
Equip pet not owned
Start chase with arbitrary Guardian
```

All must fail safely.

---

# 13. Performance tests

Test with multiple players.

Watch:

- server heartbeat;
- memory;
- orphan connections;
- guardian count;
- remote frequency;
- datastore call volume.

No per-frame server loops for each player unless absolutely necessary.

---

# 14. Regression checklist

Before merge:

- Spawn works.
- Train works.
- Break works.
- Collect pet works.
- Chase starts.
- Escape works.
- Caught works.
- Checkpoint works.
- Win works.
- Rejoin works.
- Index works.
- Mobile client receives correct state.
- No Output errors.

---

# 15. Acceptance gate for AI

AI must return:

1. Files created.
2. Files changed.
3. Config added.
4. Remote contracts.
5. Data schema.
6. Test results.
7. Known TODOs.
8. Any assumptions.

If any gameplay behavior was not defined by source, AI must mark it as:

```text
TBD / requires game-owner decision
```

không được âm thầm tự quyết.
