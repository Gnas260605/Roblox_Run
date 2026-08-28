--!strict
--[[
    PetConfig.luau
    Cơ sở dữ liệu tập trung cho toàn bộ Pet trong game.
    Admin thêm Pet mới chỉ cần thêm 1 entry ở đây!
]]

local IndexTypes = require(script.Parent.Parent.Types.IndexTypes)
local ZoneConfig = require(script.Parent.ZoneConfig)
local RarityConfig = require(script.Parent.RarityConfig)

local PetConfig: { [string]: IndexTypes.PetDefinition } = {
    -- Rocky Zone Pets
    Bunny = {
        Id = "Bunny",
        DisplayName = "BUNNY",
        Zone = "Rocky",
        Rarity = "Common",
        SpeedBonus = 0.05,
        Guardian = nil,
        Icon = "rbxassetid://10709791437",
        SortOrder = 10,
    },
    Deer = {
        Id = "Deer",
        DisplayName = "DEER",
        Zone = "Rocky",
        Rarity = "Common",
        SpeedBonus = 0.08,
        Guardian = nil,
        Icon = "rbxassetid://10709791437",
        SortOrder = 20,
    },
    CuteFox = {
        Id = "CuteFox",
        DisplayName = "CUTE FOX",
        Zone = "Rocky",
        Rarity = "Uncommon",
        SpeedBonus = 0.12,
        Guardian = nil,
        Icon = "rbxassetid://10709791437",
        SortOrder = 30,
    },
    Treegolem = {
        Id = "Treegolem",
        DisplayName = "TREEGOLEM",
        Zone = "Rocky",
        Rarity = "Rare",
        SpeedBonus = 0.18,
        Guardian = nil,
        Icon = "rbxassetid://10709791437",
        SortOrder = 40,
    },
    Wolf = {
        Id = "Wolf",
        DisplayName = "WOLF",
        Zone = "Rocky",
        Rarity = "Rare",
        SpeedBonus = 0.20,
        Guardian = "Alpha Wolf",
        Icon = "rbxassetid://10709791437",
        SortOrder = 50,
    },
    StoneGolem = {
        Id = "StoneGolem",
        DisplayName = "STONE GOLEM",
        Zone = "Rocky",
        Rarity = "Epic",
        SpeedBonus = 0.35,
        Guardian = nil,
        Icon = "rbxassetid://10709791437",
        SortOrder = 60,
    },
    CrystalSpider = {
        Id = "CrystalSpider",
        DisplayName = "CRYSTAL SPIDER",
        Zone = "Rocky",
        Rarity = "Epic",
        SpeedBonus = 0.45,
        Guardian = nil,
        Icon = "rbxassetid://10709791437",
        SortOrder = 70,
    },
    VolcanoDragon = {
        Id = "VolcanoDragon",
        DisplayName = "VOLCANO DRAGON",
        Zone = "Rocky",
        Rarity = "Legendary",
        SpeedBonus = 0.80,
        Guardian = "Flame Dragon",
        Icon = "rbxassetid://10709791437",
        SortOrder = 80,
    },
    FirePhoenix = {
        Id = "FirePhoenix",
        DisplayName = "FIRE PHOENIX",
        Zone = "Rocky",
        Rarity = "Legendary",
        SpeedBonus = 1.20,
        Guardian = "Sun God",
        Icon = "rbxassetid://10709791437",
        SortOrder = 90,
    },
    ShadowTiger = {
        Id = "ShadowTiger",
        DisplayName = "SHADOW TIGER",
        Zone = "Rocky",
        Rarity = "Epic",
        SpeedBonus = 0.50,
        Guardian = nil,
        Icon = "rbxassetid://10709791437",
        SortOrder = 100,
        HiddenWhenLocked = true,
    },
    GoldDragon = {
        Id = "GoldDragon",
        DisplayName = "GOLD DRAGON",
        Zone = "Rocky",
        Rarity = "Legendary",
        SpeedBonus = 1.50,
        Guardian = nil,
        Icon = "rbxassetid://10709791437",
        SortOrder = 110,
        HiddenWhenLocked = true,
    },
    DemonLord = {
        Id = "DemonLord",
        DisplayName = "DEMON LORD",
        Zone = "Rocky",
        Rarity = "Mythic",
        SpeedBonus = 3.00,
        Guardian = nil,
        Icon = "rbxassetid://10709791437",
        SortOrder = 120,
        HiddenWhenLocked = true,
    },

    -- Forest Zone Pets
    ForestSlime = {
        Id = "ForestSlime",
        DisplayName = "SLIME",
        Zone = "Forest",
        Rarity = "Common",
        SpeedBonus = 0.02,
        Guardian = nil,
        Icon = "rbxassetid://10709791437",
        SortOrder = 10,
    },
    WoodBird = {
        Id = "WoodBird",
        DisplayName = "BIRD",
        Zone = "Forest",
        Rarity = "Common",
        SpeedBonus = 0.04,
        Guardian = nil,
        Icon = "rbxassetid://10709791437",
        SortOrder = 20,
    },
    WildBoar = {
        Id = "WildBoar",
        DisplayName = "WILD BOAR",
        Zone = "Forest",
        Rarity = "Uncommon",
        SpeedBonus = 0.07,
        Guardian = nil,
        Icon = "rbxassetid://10709791437",
        SortOrder = 30,
    },
}

-- Startup Validation
for petId, def in pairs(PetConfig) do
    if not ZoneConfig[def.Zone] then
        warn(string.format("[PetConfig] Lỗi: Pet '%s' tham chiếu Zone không tồn tại '%s'", petId, def.Zone))
    end
    if not RarityConfig[def.Rarity] then
        warn(string.format("[PetConfig] Lỗi: Pet '%s' tham chiếu Rarity không tồn tại '%s'", petId, def.Rarity))
    end
    if def.SpeedBonus == nil or def.SpeedBonus < 0 then
        warn(string.format("[PetConfig] Lỗi: Pet '%s' có SpeedBonus không hợp lệ", petId))
    end
end

return PetConfig
