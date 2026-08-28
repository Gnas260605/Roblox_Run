--!strict

local IndexTypes = require(script.Parent.Parent.Types.IndexTypes)
local ProgressionConfig = require(script.Parent.ProgressionConfig)

local ZoneConfig: { [string]: IndexTypes.ZoneDefinition } = {}

for zoneId, zone in pairs(ProgressionConfig.Zones) do
    ZoneConfig[zoneId] = {
        Id = zone.Id,
        DisplayName = zone.DisplayName,
        Order = zone.Order,
        Icon = "rbxassetid://10709791437",
        Enabled = zone.Enabled,
    }
end

local usedOrders: { [number]: string } = {}
for zoneId, def in pairs(ZoneConfig) do
    if usedOrders[def.Order] then
        warn(string.format("[ZoneConfig] Duplicate Order %d between '%s' and '%s'", def.Order, zoneId, usedOrders[def.Order]))
    else
        usedOrders[def.Order] = zoneId
    end
end

return ZoneConfig
