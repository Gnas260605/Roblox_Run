# Roblox Game Design Specification

## 1. Tên dự án tạm thời
**Speed Breakers / Run, Break & Collect**

## 2. Thể loại game
- Roblox Simulator
- Speed Training
- Wall Breaking Progression
- Pet Collection
- Chase / Escape
- Casual Progression
- Mobile-friendly

## 3. Ý tưởng cốt lõi

Người chơi bắt đầu ở một khu vực an toàn, sử dụng máy chạy bộ để tăng chỉ số **Speed**. Khi đủ tốc độ, người chơi có thể vượt qua hoặc phá các bức tường chặn đường để tiến sang khu tiếp theo.

Sau mỗi bức tường là một khu vực có pet. Người chơi có thể nhặt hoặc mở pet để nhận buff. Tuy nhiên, sau khi lấy pet, một Guardian / Shadow Monster sẽ xuất hiện và truy đuổi người chơi. Người chơi phải chạy thoát tới khu an toàn hoặc checkpoint tiếp theo.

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

---

# 4. Core Gameplay Loop

## 4.1 Spawn Area
Khu vực bắt đầu của người chơi.

### Thành phần
- SpawnLocation
- Safe Zone
- Shop
- Pet Index
- Settings
- Hướng dẫn cơ bản
- Leaderboard hoặc bảng thành tích
- Khu giới thiệu treadmill
- Khu preview pet

### Mục tiêu
Giúp người chơi hiểu ngay:
- Chạy để tăng Speed
- Speed dùng để vượt tường
- Qua tường sẽ nhận pet
- Lấy pet sẽ kích hoạt Chase
- Qua đủ các khu sẽ tới Win Zone

---

# 5. Player Stats

## 5.1 Speed
Chỉ số quan trọng nhất.

Dùng để:
- Quyết định tốc độ di chuyển
- Quyết định có đủ điều kiện phá tường hay không
- Tính hiệu quả chạy treadmill
- Tạo progression giữa các khu

Ví dụ:
- Wall 1 = 20 Speed
- Wall 2 = 60 Speed
- Wall 3 = 150 Speed
- Wall 4 = 300 Speed

## 5.2 Wins
Nhận khi hoàn thành map.

Wins có thể dùng để:
- Mở world mới
- Mua upgrade
- Rebirth
- Mở treadmill xịn
- Mua pet đặc biệt

## 5.3 Coins
Tiền chính của game.

Có thể nhận từ:
- Phá tường
- Hoàn thành chase
- Nhặt pet
- Win
- Daily reward

## 5.4 Gems
Tiền hiếm.

Dùng cho:
- Pet đặc biệt
- Trails
- Premium upgrades
- Reroll pet
- Cosmetic

## 5.5 Multiplier
Multiplier có thể đến từ:
- Pets
- Wins
- Rebirth
- Gamepass
- Boost

---

# 6. Treadmill System

## 6.1 Chức năng
Người chơi đứng hoặc chạy trên treadmill để tăng Speed.

Ví dụ:
- Basic Treadmill = +1 Speed / tick
- Advanced Treadmill = +3 Speed / tick
- Fast Treadmill = +5 Speed / tick
- Elite Treadmill = +10 Speed / tick

## 6.2 Treadmill progression
### Zone 1
- Treadmill cơ bản
- Tăng chậm
- Dành cho người mới

### Zone 2
- Treadmill nhanh hơn
- Cần hoàn thành Wall 1

### Zone 3
- Treadmill cao cấp
- Cần hoàn thành Wall 2

## 6.3 Visual feedback
Khi người chơi tăng Speed:
- Floating text `+1 Speed`
- Particle nhỏ
- Âm thanh nhẹ
- Thanh Speed tăng
- Nhân vật có trail mạnh hơn khi nhanh

---

# 7. Wall Breaking System

## 7.1 Chức năng
Các bức tường là progression gate.

Mỗi tường có:
- RequiredSpeed
- Tên
- Màu sắc
- Vật liệu
- Hiệu ứng phá

Ví dụ:
- Wall 1: RequiredSpeed = 20
- Wall 2: RequiredSpeed = 60
- Wall 3: RequiredSpeed = 150

## 7.2 Khi người chơi chưa đủ Speed
- Không thể vượt qua
- Hiển thị `Need 60 Speed`
- Có thể bị bật lùi nhẹ

## 7.3 Khi đủ Speed
- Tường biến mất tạm thời hoặc vỡ
- Particle block rơi
- Camera shake nhẹ
- Sound effect
- Người chơi tiếp tục chạy

## 7.4 Wall themes
- Zone 1 = Dirt / Wood
- Zone 2 = Stone
- Zone 3 = Metal
- Zone 4 = Crystal
- Zone 5 = Dark Energy

---

# 8. Pet System

## 8.1 Pet Spawn Area
Sau mỗi wall sẽ có một khu pet.

Có thể có:
- Pet trực tiếp
- Eggs
- Pet pedestal
- Random pet spawn

## 8.2 Rarity
- Common
- Uncommon
- Rare
- Epic
- Legendary
- Mythic
- Secret

## 8.3 Pet Buff
Pet có thể tăng:
- Speed multiplier
- Coin multiplier
- Win multiplier
- Chase resistance
- Treadmill gain

Ví dụ:
- Bunny = +5% Speed
- Fox = +10% Speed
- Wolf = +20% Speed
- Dragon = +35% Speed

## 8.4 Pet Inventory
Người chơi có thể:
- Equip
- Unequip
- Equip Best
- Favorite
- Lock
- Delete
- Sort
- Search
- Xem rarity
- Xem buff

## 8.5 Pet Slots
Ví dụ:
- Default: 3 pets
- Upgrade 1: 5 pets
- Upgrade 2: 8 pets
- Maximum: 15 pets

---

# 9. Chase System

Đây là hệ thống tạo điểm khác biệt cho game.

## 9.1 Trigger
Sau khi người chơi lấy pet:
- Chase bắt đầu
- Guardian / Shadow Monster spawn phía sau

## 9.2 Enemy behavior
Enemy sẽ:
- Chạy theo player
- Tăng tốc dần
- Bám theo lane
- Chạm player gây thất bại

## 9.3 Chase duration
Ví dụ:
- Chase 1 = 10 giây
- Chase 2 = 15 giây
- Chase 3 = 20 giây
- Final Chase = 30 giây

## 9.4 Nếu bị bắt
Khuyến nghị bản đầu:
- Teleport về checkpoint
- Không mất pet
- Không phạt quá nặng

Có thể mở rộng:
- Mất một phần Speed
- Mất reward của lượt đó
- Cooldown trước khi thử lại

## 9.5 Chase themes
- Zone 1: Shadow Slime
- Zone 2: Wolf Guardian
- Zone 3: Robot Hunter
- Zone 4: Dark Beast
- Final: Shadow Boss

---

# 10. Map Progression

Map hiện tại nên theo dạng linear progression.

```text
Spawn
↓
Treadmill 1
↓
Wall 1
↓
Pet Area 1
↓
Chase 1
↓
Treadmill 2
↓
Wall 2
↓
Pet Area 2
↓
Chase 2
↓
Treadmill 3
↓
Wall 3
↓
Pet Area 3
↓
Final Chase
↓
Win Zone
```

---

# 11. Zone Design

## Zone 1 - Grass Land
- Nền xanh
- Tường đất / cỏ
- Pet dễ thương
- Treadmill cơ bản
- Chase dễ

## Zone 2 - Rocky Land
- Nền đá
- Tường stone
- Pet hiếm hơn
- Enemy nhanh hơn

## Zone 3 - Crystal / Lava
- Màu mạnh hơn
- Tường crystal
- Pet Epic / Legendary
- Chase khó hơn

## Final Zone
- Dark environment
- Final Guardian
- Win Portal
- Trophy
- Reward chest

---

# 12. Win System

## 12.1 Khi hoàn thành map
Player nhận:
- +1 Win
- Coins
- Gems
- Bonus pet chance

## 12.2 Sau Win
Có thể:
- Teleport về Spawn
- Giữ pet
- Reset Speed
- Tăng permanent multiplier

Ví dụ:
- 1 Win = +5% permanent Speed gain
- 5 Wins = unlock World 2

---

# 13. Rebirth System

Có thể thêm sau MVP.

Rebirth đổi:
- Speed
- Coins

Lấy:
- Permanent Multiplier
- Gems
- Rebirth Points

Ví dụ:
`1000 Speed → Rebirth → Speed reset về 0 → Gain x1.25 Speed permanently`

---

# 14. Shop System

## 14.1 Shop tabs
- Eggs
- Boosts
- Passes
- Trails
- Pet Slots
- Speed Upgrades

## 14.2 Boosts
Ví dụ:
- x2 Speed - 10 phút
- x2 Coins - 10 phút
- x2 Luck - 10 phút

## 14.3 Gamepasses
Có thể có:
- Auto Train
- Auto Break
- +3 Pet Equip
- x2 Speed
- VIP
- Faster Hatch

---

# 15. Trails System

Trails là cosmetic và progression.

Người chơi có thể:
- Mở trail
- Equip trail
- Unlock trail theo Speed
- Mua trail bằng Coins / Gems

Ví dụ:
- Green Trail
- Fire Trail
- Lightning Trail
- Rainbow Trail
- Dark Trail

---

# 16. Pet Index

## Chức năng
Hiển thị tất cả pet trong game.

Pet chưa có:
- Silhouette
- `???`

Pet đã mở:
- Tên
- Rarity
- Zone
- Buff

## Reward
Mỗi collection hoàn thành có reward.

Ví dụ:
- Forest Pets 8/8
- +500 Coins
- +100 Gems
- +5% Speed

---

# 17. Quest System

## Daily Quest
Ví dụ:
- Train 500 Speed
- Break 5 Walls
- Collect 3 Pets
- Survive 2 Chases

## Weekly Quest
- Win 10 times
- Get Rare pet
- Break 50 walls

Rewards:
- Coins
- Gems
- Boosts
- Eggs

---

# 18. Daily Rewards

Ví dụ:
- Day 1 = Coins
- Day 2 = Gems
- Day 3 = Speed Boost
- Day 4 = Egg
- Day 5 = Rare Pet
- Day 6 = Gems
- Day 7 = Legendary Egg

---

# 19. UI System

UI nên theo phong cách Roblox simulator hiện đại.

## HUD chính
### Left Side
- Shop
- Pets
- Index
- Trails
- Settings

### Right Side
- Egg
- Rebirth
- Auto

### Bottom Left
- Speed
- Coins
- Gems
- Multiplier

### Top Center
- Current Zone
- Current Wall Requirement
- Chase Timer khi chase bắt đầu

---

# 20. Shop UI

Popup center.

Có:
- Header sáng
- Body tối
- Close button đỏ
- Tabs
- Item cards
- Price
- Buy button
- Preview

---

# 21. Pet UI

Có:
- Pet list
- Pet icon
- Name
- Rarity
- Speed buff
- Equip / Unequip
- Equip Best
- Pet count

---

# 22. Pet Index UI

Có:
- World selector
- Pet grid
- Silhouette
- Collection progress
- Reward

---

# 23. Chase UI

Khi chase bắt đầu:
- `RUN!`
- `Guardian is chasing you!`

Hiển thị:
- Chase Timer
- Distance to Safe Zone
- Enemy Distance

Ví dụ:
- CHASE: 8.2s
- SAFE ZONE: 120 studs
- GUARDIAN: 35 studs behind

---

# 24. Wall UI

Khi tới gần Wall:
- WALL 2
- Need 60 Speed
- Current: 47 Speed

Có progress bar:
`47 / 60`

---

# 25. Notifications

Ví dụ:
- +1 Speed
- Wall Unlocked!
- New Pet: Bunny!
- Rare Pet Found!
- CHASE STARTED!
- You Escaped!
- +1 Win

---

# 26. Audio

## Music
Mỗi zone có nhạc khác nhau.

## Sound effects
- Treadmill
- Speed gain
- Wall break
- Pet collect
- Chase warning
- Enemy roar
- Win
- UI click

---

# 27. VFX

Có thể dùng:
- Speed lines
- Trails
- Particle burst
- Wall fragments
- Pet sparkle
- Chase red warning
- Win confetti

---

# 28. Camera Effects

## Wall Break
- Camera shake nhẹ

## Chase
- FOV tăng nhẹ
- Camera shake khi enemy gần
- Red vignette nếu quá gần

## Win
- Camera zoom
- Trophy focus
- Confetti

---

# 29. Checkpoint System

Mỗi zone có checkpoint.

Nếu người chơi:
- Bị enemy bắt
- Rơi khỏi map
- Reset character

thì quay lại checkpoint gần nhất.

---

# 30. Data Save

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

Có thể không lưu Speed nếu muốn reset mỗi session hoặc mỗi Win.

---

# 31. Leaderboard

Có thể có leaderboard cho:
- Most Wins
- Highest Speed
- Most Pets
- Fastest Completion

---

# 32. Mobile Support

Game cần ưu tiên mobile.

Yêu cầu:
- Button lớn
- Không quá nhiều button
- UI tự scale
- Không che center screen
- Pet inventory dùng grid responsive
- Shop popup tự scale
- Controls dễ bấm

---

# 33. Art Style

Phong cách tổng thể:
- Toy-like
- LEGO-inspired
- Roblox simulator
- Bright colors
- Clean shapes
- Thick UI outlines
- Simple textures
- Child-friendly

Map:
- Stud-style surfaces
- Grass top trim
- Dirt walls
- SmoothPlastic
- Modular Parts

---

# 34. MVP - Phiên bản đầu tiên cần làm

## MVP 1
- Spawn
- Speed stat
- 1 treadmill
- 1 wall
- 1 pet
- 1 chase enemy
- 1 checkpoint
- 1 win zone

## MVP 2
- 3 zones
- Multiple walls
- Multiple pets
- Pet inventory
- Coins
- UI cơ bản

## MVP 3
- Shop
- Pet Index
- Trails
- Rebirth
- Daily rewards

## MVP 4
- Gamepasses
- Events
- More worlds
- Leaderboards
- Polished VFX / SFX

---

# 35. Recommended Development Order

```text
1. Player Stats
2. Treadmill
3. Wall Breaking
4. Checkpoint
5. Pet Collect
6. Chase Enemy
7. Win Zone
8. UI HUD
9. Pet Inventory
10. Save System
11. Multiple Zones
12. Shop
13. Trails
14. Rebirth
15. Polish
```

---

# 36. Game Identity

Điểm khác biệt chính của game không chỉ là:

> chạy nhanh và phá tường

Mà là:

> **Train → Break → Collect Pet → Trigger Guardian Chase → Escape**

Phần Chase giúp game có:
- Áp lực
- Bất ngờ
- Replay value
- Khoảnh khắc hài hước
- Nội dung dễ viral trên TikTok / Shorts

---

# 37. Tóm tắt trải nghiệm người chơi

Người chơi vào game và thấy treadmill ngay trước mặt.

Họ train Speed, thử đập tường nhưng chưa đủ mạnh.

Sau khi train đủ, họ phá Wall 1 và vào Pet Area.

Họ lấy một pet.

Ngay lập tức:
- Cảnh báo xuất hiện
- Guardian spawn
- Nhạc thay đổi
- Người chơi phải chạy

Nếu thoát được:
- Pet được giữ
- Unlock khu sau
- Treadmill mới tốt hơn
- Wall mới khó hơn
- Pet mới hiếm hơn

Cuối map:
- Final Chase
- Win Portal
- Nhận Win
- Quay lại mạnh hơn
- Tiếp tục progression
