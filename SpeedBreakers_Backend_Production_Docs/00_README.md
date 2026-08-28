# SPEED BREAKERS / RUN, BREAK & COLLECT
## Backend Production Documentation Pack

Bộ tài liệu này dùng làm **nguồn đặc tả cho AI/Codex khi code backend Roblox**.

Mục tiêu chính:

- Giữ đúng gameplay loop đã chốt.
- Không hard-code zone, wall, treadmill, pet, guardian, reward vào logic server.
- Server-authoritative cho toàn bộ dữ liệu quan trọng.
- Tách rõ Config / Service / State / Remote / Persistence.
- Có contract rõ giữa client và server.
- Có test acceptance trước khi merge.
- Có thể thêm zone, wall, pet, guardian trong tương lai mà không phải sửa controller/service cốt lõi.

## Nguồn thiết kế

Tài liệu gameplay gốc trong gói:

- `SOURCE_GAME_DESIGN.md`

Gameplay loop chính:

```text
Spawn
→ Train Speed
→ Break Wall
→ Collect Pet
→ Trigger Chase
→ Escape
→ Reach Next Training Zone
→ Train Faster
→ Break Stronger Wall
→ Collect Better Pet
→ Repeat
→ Final Chase
→ Win
```

## Thứ tự AI nên đọc

1. `SOURCE_GAME_DESIGN.md`
2. `01_BACKEND_MASTER_SPEC.md`
3. `02_DATA_MODEL_AND_CONFIG.md`
4. `03_SERVER_SERVICES_AND_STATE_MACHINES.md`
5. `04_REMOTE_CONTRACTS_SECURITY.md`
6. `05_PERSISTENCE_AND_SESSION.md`
7. `06_TEST_PLAN_ACCEPTANCE.md`
8. `07_AI_IMPLEMENTATION_RULES.md`
9. `08_MASTER_CODING_PROMPT.md`

## Quy tắc ưu tiên khi có xung đột

1. Gameplay đã ghi trong `SOURCE_GAME_DESIGN.md`.
2. Contract trong bộ backend này.
3. Kiến trúc hiện có của project Roblox.
4. AI không được tự chế gameplay mới để “cho tiện code”.

Nếu project đã có ProfileStore/ProfileService, Janitor/Trove/Maid, Signal, Remote wrapper, Service framework hoặc config system tương đương thì **tái sử dụng**, không tạo hệ thống trùng lặp.

## Definition of Done

Backend chỉ được coi là đạt production khi:

- Client không thể tự cộng Speed/Coins/Gems/Wins.
- Client không thể tự đánh dấu pet đã collect.
- Client không thể tự quyết định phá wall.
- Client không thể tự quyết định chase thành công.
- Client không thể tự claim reward bằng cách gửi reward amount.
- Rejoin không làm mất các dữ liệu cần lưu.
- Death/reset/fall xử lý checkpoint đúng.
- Remote spam không tạo duplicate reward.
- Thêm zone/pet/wall mới chủ yếu bằng config.
- Test các hệ thống chính đều pass.
