--!strict
--[[
    IndexRewardConfig.luau
    Cấu hình phần thưởng khi hoàn thành 100% Index của từng Zone
]]

local IndexTypes = require(script.Parent.Parent.Types.IndexTypes)

local IndexRewardConfig: { [string]: IndexTypes.IndexRewardDefinition } = {
    Rocky = {
        RequiredPercent = 1.0, -- Yêu cầu mở 100%
        Rewards = {
            Coins = 5000,
            SpeedBonusPercent = 5, -- +5% Speed vĩnh viễn
        }
    },
    Forest = {
        RequiredPercent = 1.0,
        Rewards = {
            Coins = 1000,
            SpeedBonusPercent = 2,
        }
    },
    Crystal = {
        RequiredPercent = 1.0,
        Rewards = {
            Coins = 25000,
            SpeedBonusPercent = 10,
        }
    },
    Lava = {
        RequiredPercent = 1.0,
        Rewards = {
            Coins = 100000,
            SpeedBonusPercent = 20,
        }
    },
    Shadow = {
        RequiredPercent = 1.0,
        Rewards = {
            Coins = 500000,
            SpeedBonusPercent = 35,
        }
    },
    Final = {
        RequiredPercent = 1.0,
        Rewards = {
            Coins = 2500000,
            SpeedBonusPercent = 50,
        }
    },
}

return IndexRewardConfig
