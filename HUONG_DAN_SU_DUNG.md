# 🎮 HƯỚNG DẪN BỘ UI ROBLOX SIMULATOR ("Run To Stronger")

Bộ UI đã được **REWORK 100% bám sát screenshot reference** phong cách Roblox Simulator:
- Viền đen cực dày (`UIStroke Thickness = 3.5 - 4px`).
- Màu tươi nổi bật: Shop (Bright Green), Index (Bright Cyan), Pets (Warm Orange), Close (Strong Red).
- Icon hình ảnh thật (`ImageLabel` / `ImageButton`), **không dùng chữ cái**.
- Chữ to, đậm, viền đen dày (`FredokaOne` / `GothamBlack` với `TextStrokeTransparency = 0`).
- Toàn bộ UI tồn tại dưới dạng **Instance thật trong StarterGui**, dễ dàng click chọn và sửa trực tiếp trong **Edit Mode**.

---

## 📁 Cấu Trúc File & Module

```text
Run To Stronger/
├── src/
│   ├── UIConfig.luau             -- 🎨 Bảng màu Simulator, Asset IDs Icon thật, Font, Độ dày Stroke
│   ├── ThemeConfig.luau          -- 🔗 Bridge trỏ sang UIConfig
│   ├── UIUtils.luau              -- 🛠️ Hàm tiện ích tạo Button icon ảnh, Viền đen dày, Stud texture
│   ├── UIManager.luau            -- 🎮 Bộ điều khiển kết nối tương tác
│   ├── GenerateStudioUI.luau     -- ⚡ Script sinh 100% Instance thật vào StarterGui
│   └── Components/
│       ├── HUD.luau              -- 📊 LeftMenu (Shop, Index, SlowMode), RightMenu, Stats, RightDrawer
│       ├── ShopMenu.luau         -- 🛒 Shop Modal (Header xanh lá, Egg Banner, Passes, Speed Boots)
│       ├── IndexMenu.luau        -- 📖 Pet Index 3 cột (World, Grid locked/unlocked, Preview/Claim)
│       └── SettingsMenu.luau     -- ⚙️ Settings Modal
└── HUONG_DAN_SU_DUNG.md
```

---

## ⚡ Cách Tạo Instance Thật Trong Roblox Studio Edit Mode

1. Mở dự án trong **Roblox Studio**.
2. Mở cửa sổ **Command Bar** (`View` -> `Command Bar`).
3. Mở file [`src/GenerateStudioUI.luau`](file:///d:/Individua_Project/Run%20To%20Stronger/src/GenerateStudioUI.luau), copy toàn bộ nội dung.
4. Dán vào Command Bar và nhấn **Enter**.
5. Trong cửa sổ **Explorer**, bạn sẽ thấy cây UI hoàn chỉnh:

```text
StarterGui
└── MainUI
    ├── HUD
    │   ├── LeftMenu (ShopButton, IndexButton, SlowModeToggle)
    │   ├── RightMenu (EggButton, PetsButton)
    │   ├── Stats (SpeedStat 👟 1.2B, MoneyStat 💵 $16.4T)
    │   ├── EventTimer (🌙 in 29s)
    │   └── RightDrawer (15/15 Active, Pet rows với nút Unequip đỏ, Equip Best xanh)
    └── Popups
        ├── ShopFrame (Shop modal chuẩn)
        ├── IndexFrame (Pet Index modal)
        └── SettingsFrame (Settings modal)
```

Bạn có thể chỉnh sửa Position, Size, Màu sắc, Font chữ của từng Frame ngay trong **Roblox Studio Edit Mode**!
