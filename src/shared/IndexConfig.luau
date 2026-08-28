--!strict
--[[
    IndexConfig.luau
    BẢNG QUẢN LÝ DỮ LIỆU PET INDEX (DÀNH RIÊNG CHO ADMIN TÙY CHỈNH DỄ DÀNG)
    
    👉 HƯỚNG DẪN DÙNG CHO ADMIN:
    - Muốn thêm Zone mới: Thêm 1 bảng trong IndexConfig.Zones
    - Muốn thêm Pet mới: Chỉ cần thêm dòng trong danh sách Pets của Zone đó
    - Muốn đổi ảnh / chỉ số: Chỉ cần sửa link ảnh "rbxassetid://..." hoặc số Bonus
]]

local IndexConfig = {}

-- BẢNG MÀU ĐỘ HIẾM (RARITY COLORS)
IndexConfig.RarityColors = {
    ["Common"] = Color3.fromRGB(176, 176, 176),
    ["Uncommon"] = Color3.fromRGB(46, 204, 113),
    ["Rare"] = Color3.fromRGB(52, 152, 255),
    ["Epic"] = Color3.fromRGB(155, 89, 182),
    ["Legendary"] = Color3.fromRGB(241, 196, 15),
    ["Mythic"] = Color3.fromRGB(231, 76, 60),
    ["Secret"] = Color3.fromRGB(255, 0, 247),
}

-- DANH SÁCH KHU VỰC VÀ PET CỦA TỪNG KHU VỰC
IndexConfig.Zones = {
    {
        Id = "Rocky",
        Name = "ROCKY",
        Icon = "rbxassetid://10709791437",
        RewardCash = "5,000",
        RewardSpeed = "+5% SPEED",
        Pets = {
            { Id = "Bunny", Name = "BUNNY", Rarity = "Common", Bonus = "+5%", Guardian = "None", Image = "rbxassetid://10709791437", Unlocked = true },
            { Id = "Deer", Name = "DEER", Rarity = "Common", Bonus = "+8%", Guardian = "None", Image = "rbxassetid://10709791437", Unlocked = true },
            { Id = "CuteFox", Name = "CUTE FOX", Rarity = "Uncommon", Bonus = "+12%", Guardian = "None", Image = "rbxassetid://10709791437", Unlocked = true },
            { Id = "Treegolem", Name = "TREEGOLEM", Rarity = "Rare", Bonus = "+18%", Guardian = "None", Image = "rbxassetid://10709791437", Unlocked = true },
            { Id = "Wolf", Name = "WOLF", Rarity = "Rare", Bonus = "+20%", Guardian = "Alpha Wolf", Image = "rbxassetid://10709791437", Unlocked = true },
            { Id = "StoneGolem", Name = "STONE GOLEM", Rarity = "Epic", Bonus = "+35%", Guardian = "None", Image = "rbxassetid://10709791437", Unlocked = true },
            { Id = "CrystalSpider", Name = "CRYSTAL SPIDER", Rarity = "Epic", Bonus = "+45%", Guardian = "None", Image = "rbxassetid://10709791437", Unlocked = true },
            { Id = "VolcanoDragon", Name = "VOLCANO DRAGON", Rarity = "Legendary", Bonus = "+80%", Guardian = "Flame Dragon", Image = "rbxassetid://10709791437", Unlocked = true },
            { Id = "FirePhoenix", Name = "FIRE PHOENIX", Rarity = "Legendary", Bonus = "+120%", Guardian = "Sun God", Image = "rbxassetid://10709791437", Unlocked = true },
            -- Pet khóa (Chưa mở)
            { Id = "ShadowTiger", Name = "???", Rarity = "Epic", Bonus = "+50%", Guardian = "None", Image = "", Unlocked = false },
            { Id = "GoldDragon", Name = "???", Rarity = "Legendary", Bonus = "+150%", Guardian = "None", Image = "", Unlocked = false },
            { Id = "DemonLord", Name = "???", Rarity = "Mythic", Bonus = "+300%", Guardian = "None", Image = "", Unlocked = false },
            { Id = "GalaxyBeast", Name = "???", Rarity = "Mythic", Bonus = "+500%", Guardian = "None", Image = "", Unlocked = false },
            { Id = "VoidReaper", Name = "???", Rarity = "Secret", Bonus = "+1000%", Guardian = "None", Image = "", Unlocked = false },
            { Id = "Chronos", Name = "???", Rarity = "Secret", Bonus = "+2500%", Guardian = "None", Image = "", Unlocked = false },
            { Id = "InfiniteGod", Name = "???", Rarity = "Secret", Bonus = "+5000%", Guardian = "None", Image = "", Unlocked = false },
        }
    },
    {
        Id = "Forest",
        Name = "FOREST",
        Icon = "rbxassetid://10709791437",
        RewardCash = "1,000",
        RewardSpeed = "+2% SPEED",
        Pets = {
            { Id = "GreenSlime", Name = "SLIME", Rarity = "Common", Bonus = "+2%", Guardian = "None", Image = "rbxassetid://10709791437", Unlocked = true },
            { Id = "WoodBird", Name = "BIRD", Rarity = "Common", Bonus = "+4%", Guardian = "None", Image = "rbxassetid://10709791437", Unlocked = true },
            { Id = "WildBoar", Name = "BOAR", Rarity = "Uncommon", Bonus = "+6%", Guardian = "None", Image = "rbxassetid://10709791437", Unlocked = true },
        }
    },
    {
        Id = "Crystal",
        Name = "CRYSTAL",
        Icon = "rbxassetid://10709791437",
        RewardCash = "25,000",
        RewardSpeed = "+10% SPEED",
        Pets = {}
    },
    {
        Id = "Lava",
        Name = "LAVA",
        Icon = "rbxassetid://10709791437",
        RewardCash = "100,000",
        RewardSpeed = "+20% SPEED",
        Pets = {}
    },
    {
        Id = "Shadow",
        Name = "SHADOW",
        Icon = "rbxassetid://10709791437",
        RewardCash = "500,000",
        RewardSpeed = "+35% SPEED",
        Pets = {}
    },
    {
        Id = "Final",
        Name = "FINAL",
        Icon = "rbxassetid://10709791437",
        RewardCash = "2,500,000",
        RewardSpeed = "+50% SPEED",
        Pets = {}
    },
}

return IndexConfig
