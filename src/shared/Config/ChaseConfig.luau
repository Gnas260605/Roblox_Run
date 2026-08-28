--!strict

local ProgressionConfig = require(script.Parent.ProgressionConfig)

export type ChaseDefinition = {
    ZoneId: string,
    GuardianName: string,
    ModelAssetId: string?,
    Duration: number,
    BaseSpeed: number,
    DifficultyOffset: number,
    EarlyRatio: number,
    MidRatio: number,
    LateRatio: number,
    MaxGuardianSpeed: number,
    CatchRadius: number,
    RewardCoins: number,
    RewardGems: number,
}

local ChaseConfig: { [string]: ChaseDefinition } = {}

for zoneId, zone in pairs(ProgressionConfig.Zones) do
    local chase = zone.Chase
    ChaseConfig[zoneId] = {
        ZoneId = zoneId,
        GuardianName = chase.GuardianName,
        Duration = chase.Duration,
        BaseSpeed = chase.BaseSpeed,
        DifficultyOffset = chase.DifficultyOffset,
        EarlyRatio = chase.EarlyRatio,
        MidRatio = chase.MidRatio,
        LateRatio = chase.LateRatio,
        MaxGuardianSpeed = chase.MaxGuardianSpeed,
        CatchRadius = chase.CatchRadius,
        RewardCoins = chase.RewardCoins,
        RewardGems = chase.RewardGems,
    }
end

return ChaseConfig
