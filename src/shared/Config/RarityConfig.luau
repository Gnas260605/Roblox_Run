--!strict
--[[
    RarityConfig.luau
    Cấu hình danh sách và bảng màu Độ Hiếm của Pet
]]

local IndexTypes = require(script.Parent.Parent.Types.IndexTypes)

local RarityConfig: { [IndexTypes.RarityType]: IndexTypes.RarityDefinition } = {
    Common = {
        Id = "Common",
        DisplayName = "Common",
        Order = 1,
        Color = Color3.fromRGB(176, 176, 176),
        Multiplier = 1.2,
    },
    Uncommon = {
        Id = "Uncommon",
        DisplayName = "Uncommon",
        Order = 2,
        Color = Color3.fromRGB(46, 204, 113),
        Multiplier = 1.8,
    },
    Rare = {
        Id = "Rare",
        DisplayName = "Rare",
        Order = 3,
        Color = Color3.fromRGB(52, 152, 255),
        Multiplier = 3.0,
    },
    Epic = {
        Id = "Epic",
        DisplayName = "Epic",
        Order = 4,
        Color = Color3.fromRGB(155, 89, 182),
        Multiplier = 6.5,
    },
    Legendary = {
        Id = "Legendary",
        DisplayName = "Legendary",
        Order = 5,
        Color = Color3.fromRGB(241, 196, 15),
        Multiplier = 15.0,
    },
    Mythic = {
        Id = "Mythic",
        DisplayName = "Mythic",
        Order = 6,
        Color = Color3.fromRGB(231, 76, 60),
        Multiplier = 40.0,
    },
    Secret = {
        Id = "Secret",
        DisplayName = "Secret",
        Order = 7,
        Color = Color3.fromRGB(255, 0, 247),
        Multiplier = 150.0,
    },
}

return RarityConfig
