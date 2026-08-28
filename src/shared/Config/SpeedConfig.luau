--!strict

local ProgressionConfig = require(script.Parent.ProgressionConfig)

local zones = {}
for zoneId, zone in pairs(ProgressionConfig.Zones) do
    zones[zoneId] = {
        MaxWalkSpeed = zone.MovementCap,
    }
end

local SpeedConfig = {
    DefaultZoneId = ProgressionConfig.DefaultZoneId,
    BaseWalkSpeed = 16,
    GlobalHardMin = 16,
    GlobalHardMax = 100,
    CurveScale = 2500,
    AccelerationSeconds = 0.7,
    DecelerationSeconds = 0.25,
    SnapThreshold = 0.05,
    Zones = zones,
}

return SpeedConfig
