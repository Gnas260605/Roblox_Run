--!strict

local ProgressionConfig = require(script.Parent.ProgressionConfig)

export type WallDefinition = {
    Id: string,
    Name: string,
    Zone: string,
    RequiredSpeed: number,
    RewardCoins: number,
    Color: Color3,
    Material: Enum.Material,
    BreakEffect: string,
}

local WallConfig: { [string]: WallDefinition } = {}

for wallId, wall in pairs(ProgressionConfig.Walls) do
    WallConfig[wallId] = {
        Id = wall.Id,
        Name = wall.Name,
        Zone = wall.ZoneId,
        RequiredSpeed = wall.RequiredSpeed,
        RewardCoins = wall.RewardCoins,
        Color = wall.Color,
        Material = wall.Material,
        BreakEffect = wall.BreakEffect,
    }
end

return WallConfig
