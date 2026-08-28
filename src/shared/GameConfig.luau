--!strict
--[[
    Deprecated compatibility adapter.
    Legacy consumers may still require GameConfig, but progression values must
    now resolve from Shared.Config.ProgressionConfig so client and server use
    the same canonical balance source.
]]

local ProgressionConfig = require(script.Parent.Config.ProgressionConfig)

local GameConfig = {}

GameConfig.Deprecated = true
GameConfig.Version = ProgressionConfig.Version
GameConfig.DefaultZoneId = ProgressionConfig.DefaultZoneId
GameConfig.BaseWalkSpeed = 16
GameConfig.MaxWalkSpeed = 350
GameConfig.SaveSpeed = true

GameConfig.Zones = {}
for zoneId, zone in pairs(ProgressionConfig.Zones) do
    local primaryWall = zone.PrimaryWallId and ProgressionConfig.Walls[zone.PrimaryWallId] or nil
    GameConfig.Zones[zoneId] = {
        Id = zone.Id,
        Name = zone.DisplayName,
        ReqSpeed = primaryWall and primaryWall.RequiredSpeed or zone.RecommendedSpeedStart,
        RewardCash = primaryWall and primaryWall.RewardCoins or 0,
        RewardSpeedBonus = zone.ChaseDifficulty,
        Icon = "rbxassetid://10709791437",
    }
end

GameConfig.Rarities = {
    Common = { Name = "Common", Color = Color3.fromRGB(176, 176, 176), Multiplier = 1.2 },
    Uncommon = { Name = "Uncommon", Color = Color3.fromRGB(46, 204, 113), Multiplier = 1.8 },
    Rare = { Name = "Rare", Color = Color3.fromRGB(52, 152, 255), Multiplier = 3.0 },
    Epic = { Name = "Epic", Color = Color3.fromRGB(155, 89, 182), Multiplier = 6.5 },
    Legendary = { Name = "Legendary", Color = Color3.fromRGB(241, 196, 15), Multiplier = 15.0 },
    Mythic = { Name = "Mythic", Color = Color3.fromRGB(231, 76, 60), Multiplier = 40.0 },
    Secret = { Name = "Secret", Color = Color3.fromRGB(255, 0, 247), Multiplier = 150.0 },
}

GameConfig.Pets = {}
GameConfig.Eggs = {}
GameConfig.MaxEquippedPets = 15

return GameConfig
