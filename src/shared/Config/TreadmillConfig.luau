--!strict

local ProgressionConfig = require(script.Parent.ProgressionConfig)

export type TreadmillRequirement = {
    Id: string,
    Name: string,
    Multiplier: number,
    BaseGainPerTick: number,
    ReqRebirths: number,
    IsAdminOnly: boolean?,
    ThemeColor: Color3,
    ShoeIcon: string,
}

local TreadmillConfig: { [string]: TreadmillRequirement } = {}

for treadmillId, treadmill in pairs(ProgressionConfig.Treadmills) do
    TreadmillConfig[treadmillId] = {
        Id = treadmill.Id,
        Name = treadmill.DisplayName,
        Multiplier = treadmill.BaseGainPerTick,
        BaseGainPerTick = treadmill.BaseGainPerTick,
        ReqRebirths = treadmill.ReqRebirths,
        IsAdminOnly = treadmill.IsAdminOnly,
        ThemeColor = treadmill.ThemeColor,
        ShoeIcon = treadmill.ShoeIcon,
    }
end

return TreadmillConfig
