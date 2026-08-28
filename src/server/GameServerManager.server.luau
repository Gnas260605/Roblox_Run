--!strict

local PlayerDataService = require(script.Parent.Services.PlayerDataService)
local StatsService = require(script.Parent.Services.StatsService)
local IndexService = require(script.Parent.Services.IndexService)
local MenuDataService = require(script.Parent.Services.MenuDataService)
local TreadmillService = require(script.Parent.Services.TreadmillService)
local WallService = require(script.Parent.Services.WallService)
local ChaseService = require(script.Parent.Services.ChaseService)
local WinService = require(script.Parent.Services.WinService)

local services = {
    PlayerDataService = PlayerDataService,
    StatsService = StatsService,
    IndexService = IndexService,
    MenuDataService = MenuDataService,
    TreadmillService = TreadmillService,
    WallService = WallService,
    ChaseService = ChaseService,
    WinService = WinService,
}

print("[Server] Services boot order:")
print("  - PlayerDataService")
print("  - StatsService")
print("  - IndexService")
print("  - MenuDataService")
print("  - TreadmillService")
print("  - WallService")
print("  - ChaseService")
print("  - WinService")

_G.RunToStrongerServerServices = services

return services
