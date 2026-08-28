# PROMPT HOÀN CHỈNH – ROBLOX ADMIN PANEL CHO PET / INDEX / EGG / BOOST

Bạn đang làm việc trong một dự án Roblox Simulator tên **Speed Breakers / Run, Break & Collect**.

Game có gameplay chính:
Train Speed → Break Wall → Collect Pet → Trigger Chase → Escape → mở khu mới.

Hệ thống Pet hiện tại có:
- Rarity: Common, Uncommon, Rare, Epic, Legendary, Mythic, Secret
- Pet Buff:
  - Speed multiplier
  - Coin multiplier
  - Win multiplier
  - Chase resistance
  - Treadmill gain
- Pet Inventory
- Pet Index
- Eggs
- Worlds / Zones
- Collection progress
- Pet images
- Pet rarity
- Pet order
- Pet drop rate
- Pet boosts

Tôi muốn bạn **thiết kế và code một hệ thống Admin Panel hoàn chỉnh trong Roblox Studio** để tôi có thể quản lý Pet, Pet Index, Egg, Boost và các dữ liệu liên quan **ngay trong game mà không cần sửa code thủ công mỗi lần**.

---

# 1. MỤC TIÊU CHÍNH

Hãy tạo một Admin Panel có kiến trúc mở rộng, data-driven, không hard-code từng pet trong UI.

Admin Panel phải cho phép:

- Thêm pet mới
- Sửa pet
- Duplicate pet
- Disable pet
- Thay Image Asset ID nhanh
- Chỉnh rarity
- Chỉnh zone
- Chỉnh world
- Chỉnh thứ tự pet trong Index
- Chỉnh drop rate
- Chỉnh tất cả boost
- Chỉnh trạng thái Secret
- Chỉnh trạng thái Enabled
- Quản lý pet trong Egg
- Quản lý Index
- Quản lý collection reward
- Quản lý event pet
- Preview pet realtime trước khi lưu
- Search
- Filter
- Sort
- Save dữ liệu
- Validate dữ liệu trước khi save
- Có log thay đổi
- Hệ thống phải mở rộng về sau

Không được thiết kế kiểu mỗi pet có một script riêng.

---

# 2. BẢO MẬT ADMIN – CỰC KỲ QUAN TRỌNG

Admin Panel này chỉ được phép sử dụng bởi chủ game.

Tạo một cấu hình kiểu:

```lua
local ADMIN_USER_IDS = {
    123456789, -- thay bằng UserId của tôi
}
```

Yêu cầu:

- Không chỉ ẩn GUI ở client.
- Server phải kiểm tra quyền lại mỗi lần client gửi yêu cầu.
- RemoteEvent / RemoteFunction không được tin dữ liệu client.
- Mọi thay đổi dữ liệu phải validate ở server.
- Người chơi thường không được phép gọi các chức năng admin dù họ exploit GUI.
- Không được dựa vào DisplayName hoặc Username để xác thực.
- Chỉ dùng UserId.
- Nếu người không phải admin gửi RemoteEvent admin thì server phải reject.
- Không expose DataStore key hoặc logic nhạy cảm cho client.

Kiến trúc quyền:

Player joins
→ Server kiểm tra UserId
→ Nếu Admin:
   → Client được phép mở Admin Panel
→ Nếu không:
   → Không tạo quyền admin

Và với mỗi thay đổi:

Client
→ RemoteEvent
→ Server
→ Check UserId
→ Validate payload
→ Apply thay đổi
→ Save
→ Return kết quả

---

# 3. KIẾN TRÚC HỆ THỐNG

Không hard-code UI kiểu:

```lua
BunnyButton.Image = "..."
FoxButton.Image = "..."
```

Thay vào đó sử dụng hệ thống data-driven.

Ví dụ Pet Data:

```lua
{
    Id = "bunny_001",
    Name = "Bunny",

    ImageId = "rbxassetid://123456789",

    Rarity = "Common",

    World = 1,
    Zone = "GrassLand",

    IndexOrder = 1,

    Enabled = true,
    Secret = false,

    Boosts = {
        Speed = 1.05,
        Coins = 1.00,
        Wins = 1.00,
        Luck = 1.00,
        Treadmill = 1.00,
        ChaseResistance = 0
    }
}
```

Pet Index UI, Egg UI và Inventory phải lấy dữ liệu từ Pet Data thay vì tạo logic riêng cho từng pet.

---

# 4. CẤU TRÚC FOLDER / MODULESCRIPT

Hãy tự đề xuất và tạo một kiến trúc rõ ràng, ví dụ:

```text
ReplicatedStorage
│
├── Remotes
│   └── Admin
│       ├── GetAdminData
│       ├── SavePet
│       ├── CreatePet
│       ├── DuplicatePet
│       ├── TogglePet
│       ├── SaveEgg
│       ├── SaveIndexOrder
│       └── GetAdminLogs
│
├── Shared
│   ├── PetDefinitions
│   ├── EggDefinitions
│   ├── RarityDefinitions
│   └── Config
│
ServerScriptService
│
├── Admin
│   ├── AdminService
│   ├── AdminPermissionService
│   ├── PetAdminService
│   ├── EggAdminService
│   ├── AdminValidationService
│   └── AdminAuditService
│
├── Data
│   └── GameDataService
│
StarterGui
│
└── AdminGui
    ├── Main
    ├── Sidebar
    ├── PetManager
    ├── EggManager
    ├── IndexManager
    ├── BoostManager
    ├── Events
    ├── Logs
    └── Templates
```

Bạn có thể cải thiện cấu trúc nếu thấy có cách tốt hơn.

Không được đặt toàn bộ hệ thống vào một script khổng lồ.

---

# 5. ADMIN PANEL UI

Thiết kế Admin Panel theo phong cách Roblox simulator hiện đại.

Phong cách game:
- Bright colors
- Clean shapes
- Rounded corners
- Thick UI outlines
- Child-friendly
- Toy-like
- LEGO-inspired
- Simulator UI

Nhưng Admin Panel có thể tối hơn và chuyên nghiệp hơn để dễ quản lý.

Layout desktop:

```text
┌──────────────────────────────────────────────────────────────┐
│ ADMIN PANEL                                          [ X ]   │
├──────────────┬───────────────────────────────────────────────┤
│ Dashboard    │                                               │
│ Pets         │              CONTENT AREA                     │
│ Eggs         │                                               │
│ Index        │                                               │
│ Boosts       │                                               │
│ Worlds       │                                               │
│ Events       │                                               │
│ Economy      │                                               │
│ Players      │                                               │
│ Logs         │                                               │
│ Settings     │                                               │
└──────────────┴───────────────────────────────────────────────┘
```

Yêu cầu:
- UIScale
- UIAspectRatioConstraint nếu cần
- AutomaticSize ở các component thích hợp
- ScrollingFrame cho danh sách dài
- UIListLayout / UIGridLayout
- Không dùng Offset cố định cho toàn bộ UI
- Responsive với nhiều resolution
- Không che quá nhiều màn hình
- Có Close button
- Có animation mở / đóng nhẹ
- Có hover / selected state
- Có notification thành công / lỗi

---

# 6. PET MANAGER

Tab Pets là chức năng chính.

Hiển thị danh sách pet.

Mỗi pet card có:
- Image
- Name
- Rarity
- Zone
- Index Order
- Enabled
- Secret

Có Search bar:

```text
Search pets...
```

Filter:
- World
- Zone
- Rarity
- Enabled
- Disabled
- Secret
- Event

Sort:
- Index Order
- Name
- Rarity
- Drop rate
- Speed boost

Khi chọn pet, mở Pet Editor.

---

# 7. PET EDITOR

Pet Editor phải có các trường:

### General

- Pet Name
- Internal ID
- Image Asset ID
- World
- Zone
- Rarity
- Index Order
- Enabled
- Secret

### Boosts

- Speed multiplier
- Coin multiplier
- Win multiplier
- Luck multiplier
- Treadmill multiplier
- Chase Resistance

Ví dụ:

```text
Speed
[ 1.25x ]

Coins
[ 1.10x ]

Wins
[ 1.00x ]

Luck
[ 1.15x ]

Treadmill
[ 1.20x ]

Chase Resistance
[ 5% ]
```

### Buttons

```text
DELETE / ARCHIVE
DUPLICATE
SAVE CHANGES
```

Khuyến nghị:
Không xóa cứng pet đã được player sở hữu.

Thay vào đó:

```text
Enabled = false
```

hoặc archive.

---

# 8. THAY HÌNH PET NHANH

Tôi muốn thao tác thay ảnh thật nhanh.

Trong Pet Editor:

```text
Pet Image

[ LARGE PREVIEW ]

Image Asset ID
[_____________________]

[ APPLY IMAGE ]
```

Khi nhập Asset ID:
- Normalize thành `rbxassetid://ID`
- Update preview ngay
- Không save vào hệ thống cho tới khi bấm Save
- Validate input
- Nếu Asset ID trống hoặc sai format thì báo lỗi

Pet Index và Pet Inventory phải tự lấy ImageId mới sau khi data được cập nhật.

---

# 9. LIVE PREVIEW

Bên phải Pet Editor phải có Live Preview.

Ví dụ:

```text
┌──────────────────┐
│      DRAGON      │
│                  │
│     [ IMAGE ]    │
│                  │
│   LEGENDARY      │
│                  │
│ Speed x1.75      │
│ Coins x1.30      │
│ Wins x1.10       │
└──────────────────┘
```

Khi admin đổi:
- Image
- Name
- Rarity
- Boost

Preview phải đổi ngay nhưng chưa save.

---

# 10. RARITY SYSTEM

Rarity:

```text
Common
Uncommon
Rare
Epic
Legendary
Mythic
Secret
```

Tạo RarityDefinitions ModuleScript.

Ví dụ mỗi rarity có:

```lua
{
    Name = "Legendary",
    Color = Color3.fromRGB(...),
    SortOrder = 5,
    GlowEnabled = true,
}
```

Không hard-code màu rarity ở nhiều GUI khác nhau.

Pet Index, Inventory và Admin Panel phải đọc từ cùng RarityDefinitions.

---

# 11. PET INDEX MANAGER

Game có Pet Index theo từng World / Zone.

Admin phải chỉnh được:

- Pet nào thuộc Index nào
- Pet order
- Collection reward
- Hidden / silhouette behavior
- Có hiển thị Secret pet hay không
- World
- Zone

Danh sách ví dụ:

```text
WORLD 1 / FOREST

1 Bunny
2 Cat
3 Fox
4 Wolf
5 Dragon
6 ???
```

Cho phép:
- Move Up
- Move Down
- hoặc nhập IndexOrder
- nếu dễ thì hỗ trợ drag/drop

Index phía player phải sort theo IndexOrder.

---

# 12. PET CHƯA MỞ

Pet chưa được player sở hữu có mode:

```text
Silhouette
???
Hidden
RarityOnly
```

Ví dụ Secret:
- Hình đen
- Name = ???
- Rarity có thể hidden hoặc Secret

Admin có thể cấu hình behavior.

---

# 13. COLLECTION PROGRESS

Mỗi Zone có Collection Progress.

Ví dụ:

```text
FOREST INDEX
6 / 12 PETS
50%
```

Admin có thể chỉnh reward:

```text
Coins = 5000
Gems = 100
SpeedPermanentBonus = 0.05
```

Player hoàn thành Index mới được CLAIM.

Server phải validate trước khi trao reward.

---

# 14. EGG MANAGER

Tạo Egg Manager.

Mỗi Egg có:

- Egg ID
- Name
- Image
- World
- Zone
- Currency
- Price
- Enabled
- Pet pool
- Hatch animation
- Event flag

Ví dụ:

```text
Grass Egg

Price:
500 Coins

Image:
rbxassetid://...

Pets:
Bunny
Cat
Fox
Wolf
Dragon
```

Admin có thể Add / Remove pet khỏi Egg.

---

# 15. DROP RATE EDITOR

Đây là chức năng cực kỳ quan trọng.

Egg Editor hiển thị:

```text
Bunny          40%
Cat            30%
Fox            20%
Wolf            8%
Dragon          1.9%
Secret          0.1%

TOTAL          100%
```

Nếu Total != 100:

```text
⚠ Drop rate total = 103%
```

Không cho Save khi dữ liệu không hợp lệ.

Có nút:

```text
AUTO NORMALIZE
```

Nếu bấm:
- Tự scale toàn bộ rate để tổng thành 100
- Giữ tỷ lệ tương đối

Dùng weighted random trên server.

Không được để client quyết định pet roll.

---

# 16. WEIGHTED RANDOM

Thiết kế thuật toán hatch an toàn.

Ví dụ:
- Server lấy Egg data
- Server lấy rate
- Server random
- Server quyết định pet
- Server cấp pet
- Client chỉ hiển thị animation

Không làm:

```text
Client random pet
→ gửi server "I got Dragon"
```

---

# 17. BOOST EDITOR

Admin có tab Boosts.

Mỗi pet chỉnh được:

- Speed
- Coins
- Wins
- Luck
- Treadmill
- ChaseResistance

Thiết kế để sau này thêm boost mới không phải sửa toàn bộ code.

Ví dụ dùng dictionary thay vì field cứng ở nhiều nơi.

---

# 18. DUPLICATE PET

Có nút:

```text
DUPLICATE PET
```

Khi duplicate:
- Tạo Internal ID mới
- Copy các thông số
- Name thêm "Copy"
- Không được trùng ID
- Chưa Enabled nếu thấy an toàn hơn

Ví dụ:

```text
Blue Dragon
→
Blue Dragon Copy
```

---

# 19. CREATE PET

Có nút:

```text
+ NEW PET
```

Form:

```text
Pet Name
Internal ID
Image ID
World
Zone
Rarity
Index Order

Speed
Coins
Wins
Luck
Treadmill
Chase Resistance

Enabled
Secret
```

Validate:
- ID không được trống
- ID không trùng
- Rarity hợp lệ
- World hợp lệ
- Boost không âm
- IndexOrder hợp lệ
- Image ID format hợp lệ

---

# 20. DISABLE / ARCHIVE PET

Không xóa cứng pet nếu có khả năng player đã sở hữu.

Nếu Disabled:

- Không xuất hiện trong Egg
- Không roll được
- Có thể ẩn khỏi Index
- Player đã sở hữu vẫn giữ
- Inventory không bị lỗi
- Save data cũ vẫn load được

---

# 21. EVENT PET

Hỗ trợ pet event.

Ví dụ:

```text
Halloween Dragon

EventEnabled = true
StartTime = ...
EndTime = ...
```

Admin có thể:
- Bật / tắt thủ công
- Hoặc cấu hình thời gian

Nếu hết event:
- Không còn roll
- Player đã sở hữu vẫn giữ

---

# 22. WORLD / ZONE

Pet phải tham chiếu theo:
- World
- Zone

Ví dụ:
- World 1 / Grass Land
- World 1 / Rocky Land
- World 1 / Crystal
- World 1 / Lava
- World 1 / Shadow
- Final

Không copy logic riêng cho từng zone.

---

# 23. SEARCH / FILTER / SORT

Pet Manager phải hỗ trợ:

Search:
```text
Dragon
```

Filter:
- Rarity
- Zone
- World
- Enabled
- Secret
- Event

Sort:
- Name
- Index Order
- Rarity
- Boost
- Drop Rate

Search/filter phải chạy nhanh với hàng trăm pet.

---

# 24. SAVE SYSTEM

Dữ liệu admin cần có cơ chế lưu.

Hãy thiết kế rõ:
- Static default definitions
- Runtime override
- Persistent admin settings

Không sửa trực tiếp ModuleScript source lúc game đang chạy.

Dùng DataStore cho các override / config runtime cần lưu.

Có version schema.

Ví dụ:

```lua
SchemaVersion = 1
```

Nếu tương lai thay cấu trúc dữ liệu, có thể migrate.

---

# 25. CACHE

Không gọi DataStore mỗi frame hoặc mỗi lần UI mở.

Server:
- Load config
- Cache trong memory
- Admin save → update cache → save DataStore
- Player systems đọc cache

Có retry / pcall.

Không spam DataStore.

---

# 26. DATA VALIDATION

Tạo AdminValidationService.

Validate ít nhất:

Pet:
- Id
- Name
- ImageId
- Rarity
- Zone
- World
- IndexOrder
- Boosts

Egg:
- Id
- Price
- Currency
- DropRates
- Total rate

Các số phải:
- finite
- không NaN
- không infinity
- không âm nếu không được phép
- có min / max phù hợp

String:
- giới hạn độ dài
- trim whitespace

---

# 27. ADMIN LOG

Tạo Audit Log.

Mỗi thay đổi lưu:

```text
Timestamp
Admin UserId
Action
Object Type
Object ID
Old Value
New Value
```

Ví dụ:

```text
21:31
Admin 123456789
UPDATE PET
dragon_001
Speed: 1.75 → 1.60
```

Admin Panel tab Logs có thể xem lịch sử gần nhất.

Không cần lưu log vô hạn.

Có giới hạn số log.

---

# 28. CONFIRMATION DIALOG

Các hành động nguy hiểm cần confirmation:

- Disable pet
- Archive pet
- Remove pet khỏi Egg
- Reset config

Ví dụ:

```text
Disable Dragon?

Players who already own this pet will keep it.

[CANCEL] [DISABLE]
```

---

# 29. UNSAVED CHANGES

Nếu admin chỉnh pet nhưng chưa Save rồi chọn pet khác:

Hiện popup:

```text
You have unsaved changes.

Discard changes?

[CANCEL] [DISCARD]
```

Hoặc hỗ trợ Save trước khi chuyển.

---

# 30. NOTIFICATIONS

Ví dụ:

```text
✓ Pet saved successfully
✓ Egg updated
✓ Image updated

⚠ Drop rates must total 100%
⚠ Invalid Asset ID
✕ Permission denied
✕ Save failed
```

---

# 31. ADMIN PANEL KEYBIND / OPEN BUTTON

Chỉ Admin nhìn thấy nút mở Admin Panel.

Có thể thêm keybind cho PC:

```text
F2
```

Nhưng quyền thật vẫn do server quyết định.

---

# 32. PLAYER-FACING PET INDEX

Pet Index hiện tại của game cần:
- World selector
- Zone selector
- Pet grid
- Pet silhouette
- Collection progress
- Collection reward
- Detail panel

Các pet card:
- Image
- Name
- Rarity
- Zone
- Buff

Pet chưa mở:
- Silhouette
- ???

Pet đã mở:
- Full data

Admin thay PetData thì player-facing Index phải phản ánh dữ liệu mới mà không có logic duplicate.

---

# 33. RARITY COLOR

Dùng một source duy nhất.

Có thể bắt đầu từ:

```text
Common      = Gray
Uncommon    = Green
Rare        = Blue
Epic        = Purple
Legendary   = Gold
Mythic      = Red
Secret      = Pink / Neon
```

Nhưng đặt trong RarityDefinitions.

---

# 34. KHÔNG HARD-CODE

Tuyệt đối tránh kiểu:

```lua
if petName == "Bunny" then
...
elseif petName == "Fox" then
...
```

hoặc:

```lua
local DragonDropRate = 0.5
```

ở nhiều script.

Mọi thông số pet phải đến từ data/config.

---

# 35. KHÔNG PHÁ HỆ THỐNG HIỆN TẠI

Nếu project đã có:
- Pet inventory
- Pet Index
- Egg system
- Save system
- UI

thì:

1. Inspect code hiện tại trước.
2. Tìm dependency.
3. Không xóa hệ thống đang hoạt động nếu chưa cần.
4. Refactor từng phần.
5. Giữ backward compatibility nếu có thể.
6. Không đổi tên object tùy tiện nếu đang được script khác tham chiếu.

---

# 36. YÊU CẦU VỀ CODE

Code phải:
- Modular
- Dễ đọc
- Có type annotation nếu phù hợp
- Không dùng magic number rải rác
- Không dùng wait()
- Dùng task.wait() nếu thực sự cần
- Không tạo connection leak
- Disconnect event khi destroy UI nếu cần
- Không spam loop
- Không dùng while true vô nghĩa
- Không trust client
- Không hard-code pet
- Có comments ở phần quan trọng
- Có clear naming
- Dễ mở rộng

---

# 37. REMOTE SECURITY

Mọi Remote phải:
- Rate limit nếu cần
- Check admin
- Validate action
- Validate object ID
- Validate value
- Không nhận Instance tùy ý từ client nếu không cần
- Không cho client gửi cả table khổng lồ rồi server tin hoàn toàn

Nên gửi patch rõ ràng hoặc sanitized payload.

---

# 38. RATE LIMIT ADMIN REMOTE

Mặc dù chỉ admin dùng, vẫn nên có lightweight rate limit.

Ví dụ:
- Save không quá vài request/giây
- Reject spam request bất thường

---

# 39. AUTO NORMALIZE RATE

Viết helper:

```lua
NormalizeRates(rates)
```

Ví dụ input:

```text
40
30
20
15
```

Total = 105

Output phải scale thành tổng 100 nhưng giữ tỷ lệ tương đối.

Xử lý sai số floating point.

---

# 40. BACKUP / RESTORE

Nếu có thể, Admin Panel nên có:

```text
Export Snapshot
Restore Previous Snapshot
```

Không cần file thật từ client.

Có thể lưu vài version config gần nhất ở server/DataStore.

Ít nhất hãy thiết kế system để sau này có thể thêm.

---

# 41. DASHBOARD

Admin Dashboard có thể hiển thị:

```text
Total Pets
Enabled Pets
Disabled Pets
Egg Count
Secret Pets
World Count
Last Save
Config Version
```

Không cần quá phức tạp.

---

# 42. MỞ RỘNG SAU NÀY

Hệ thống Admin Panel phải có thể mở rộng thành:

```text
Admin
├── Dashboard
├── Pets
├── Eggs
├── Index
├── Boosts
├── Worlds
├── Events
├── Walls
├── Treadmills
├── Chase
├── Economy
├── Players
├── Announcements
├── Logs
└── Settings
```

Nhưng giai đoạn này ưu tiên:

1. Pets
2. Eggs
3. Index
4. Boosts
5. Logs

---

# 43. CÁCH THỰC HIỆN

Không viết tất cả trong một lần rồi bỏ đó.

Hãy triển khai theo thứ tự:

## Phase 1
Inspect project hiện tại.

Liệt kê:
- Script nào liên quan Pet
- Script nào liên quan Egg
- Script nào liên quan Index
- Script nào liên quan Save
- GUI hiện tại
- Remote hiện tại

## Phase 2
Tạo data model chung:
- PetDefinitions
- RarityDefinitions
- EggDefinitions

## Phase 3
Tạo server Admin services và permission.

## Phase 4
Tạo Admin Panel UI.

## Phase 5
Pet Manager.

## Phase 6
Egg Manager + Drop Rate.

## Phase 7
Index Manager.

## Phase 8
Persistence + Audit Logs.

## Phase 9
Kết nối player-facing Pet Index.

## Phase 10
Test toàn bộ.

---

# 44. TEST CASE BẮT BUỘC

Test các trường hợp:

### Permission
- Admin mở panel được
- Player thường không mở được
- Player exploit Remote bị reject

### Pet
- Create Pet
- Duplicate Pet
- Edit Pet
- Change Image
- Change Rarity
- Change Boost
- Disable Pet
- Pet player đang sở hữu không bị mất

### Index
- Change IndexOrder
- Index sort đúng
- Locked pet hiển thị đúng
- Secret pet đúng behavior

### Egg
- Add pet
- Remove pet
- Edit rate
- Total != 100 bị reject
- Normalize
- Hatch server-side

### Save
- Save thành công
- Rejoin server config vẫn còn
- DataStore fail không crash game
- Cache không mất

### UI
- Search
- Filter
- Sort
- Scrolling
- Unsaved change warning
- Preview

---

# 45. DEBUG MODE

Có một Config:

```lua
DEBUG_ADMIN = true
```

Khi true:
- log chi tiết
- warning rõ ràng

Khi production:
```lua
DEBUG_ADMIN = false
```

Không spam output.

---

# 46. KHÔNG DÙNG PLUGIN NGOÀI NẾU KHÔNG CẦN

Ưu tiên Roblox native:
- ScreenGui
- Frames
- TextButtons
- TextBoxes
- ImageLabels
- UIGridLayout
- UIListLayout
- UICorner
- UIStroke
- UIScale
- RemoteEvent
- RemoteFunction
- DataStoreService
- ModuleScripts

Không phụ thuộc package ngoài trừ khi project đã có.

---

# 47. KẾT QUẢ TÔI MUỐN TỪ BẠN

Sau khi inspect project, hãy:

1. Nói rõ kiến trúc bạn sẽ dùng.
2. Nêu các file/script cần tạo hoặc sửa.
3. Không xóa code hiện tại tùy tiện.
4. Sau đó triển khai code từng phần.
5. Mỗi lần tạo file phải đặt đúng vị trí Roblox Explorer.
6. Kết nối các module với nhau.
7. Hoàn thành Admin Panel có thể chạy thật.
8. Test permission và server validation.
9. Test Pet Manager.
10. Test Egg rate.
11. Test Pet Index.
12. Test persistence.
13. Fix lỗi nếu gặp.

Không chỉ tạo mockup UI.

Tôi cần hệ thống hoạt động thật.

---

# 48. QUY TẮC QUAN TRỌNG CUỐI CÙNG

- Không hard-code pet.
- Không trust client.
- Admin authorization phải nằm ở server.
- Dữ liệu phải data-driven.
- Pet Index phải lấy từ cùng data source.
- Egg hatch phải do server quyết định.
- Không xóa pet cứng nếu ảnh hưởng save cũ.
- UI phải responsive.
- Không phá cấu trúc game hiện tại.
- Có validation trước khi save.
- Có audit log.
- Có khả năng mở rộng thêm Walls, Treadmills, Chase và Economy sau này.

Hãy bắt đầu bằng việc **inspect toàn bộ hệ thống Pet / Egg / Index hiện có trong project**, sau đó đề xuất kế hoạch refactor tối thiểu cần thiết trước khi code.
