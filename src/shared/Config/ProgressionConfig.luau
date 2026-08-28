--!strict

local ProgressionConfig = {}
ProgressionConfig.Version = "P0.7.1-2026-08-28"

export type TreadmillDefinition = {
    Id: string,
    DisplayName: string,
    ZoneId: string,
    BaseGainPerTick: number,
    ReqRebirths: number,
    IsAdminOnly: boolean?,
    ThemeColor: Color3,
    ShoeIcon: string,
    Aliases: {string},
}

export type WallDefinition = {
    Id: string,
    Name: string,
    ZoneId: string,
    RequiredSpeed: number,
    RewardCoins: number,
    Color: Color3,
    Material: Enum.Material,
    BreakEffect: string,
    Aliases: {string},
}

export type ChaseDefinition = {
    GuardianName: string,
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

export type ZoneDefinition = {
    Id: string,
    WorldId: string,
    DisplayName: string,
    Order: number,
    Enabled: boolean,
    MovementCap: number,
    RecommendedSpeedStart: number,
    RecommendedSpeedEnd: number,
    CheckpointId: string,
    SafeZoneId: string?,
    NextZoneId: string?,
    TreadmillIds: {string},
    PrimaryWallId: string?,
    ChaseDifficulty: number,
    Chase: ChaseDefinition,
}

ProgressionConfig.DefaultWorldId = "World1"
ProgressionConfig.DefaultZoneId = "Forest"
ProgressionConfig.TreadmillTickSeconds = 0.25
ProgressionConfig.PassiveGainPerStep = 1
ProgressionConfig.PassiveGainStepSeconds = 0.5

local zones: {[string]: ZoneDefinition} = {
    Forest = {
        Id = "Forest",
        WorldId = "World1",
        DisplayName = "FOREST",
        Order = 1,
        Enabled = true,
        MovementCap = 36,
        RecommendedSpeedStart = 0,
        RecommendedSpeedEnd = 80,
        CheckpointId = "ZoneSpawn_Forest",
        SafeZoneId = "SafeZone_Forest",
        NextZoneId = "Rocky",
        TreadmillIds = { "Treadmill", "TreadmillGold" },
        PrimaryWallId = "Wall1",
        ChaseDifficulty = 1,
        Chase = {
            GuardianName = "Shadow Slime",
            Duration = 10,
            BaseSpeed = 18,
            DifficultyOffset = 1,
            EarlyRatio = 0.88,
            MidRatio = 0.96,
            LateRatio = 1.02,
            MaxGuardianSpeed = 38,
            CatchRadius = 5,
            RewardCoins = 100,
            RewardGems = 5,
        },
    },
    Rocky = {
        Id = "Rocky",
        WorldId = "World1",
        DisplayName = "ROCKY",
        Order = 2,
        Enabled = true,
        MovementCap = 46,
        RecommendedSpeedStart = 20,
        RecommendedSpeedEnd = 180,
        CheckpointId = "ZoneSpawn_Rocky",
        SafeZoneId = "SafeZone_Rocky",
        NextZoneId = "Crystal",
        TreadmillIds = { "TreadmillGold", "TreadmillDiamond" },
        PrimaryWallId = "Wall2",
        ChaseDifficulty = 2,
        Chase = {
            GuardianName = "Alpha Wolf",
            Duration = 15,
            BaseSpeed = 28,
            DifficultyOffset = 2,
            EarlyRatio = 0.88,
            MidRatio = 0.96,
            LateRatio = 1.02,
            MaxGuardianSpeed = 48,
            CatchRadius = 5.5,
            RewardCoins = 500,
            RewardGems = 15,
        },
    },
    Crystal = {
        Id = "Crystal",
        WorldId = "World1",
        DisplayName = "CRYSTAL",
        Order = 3,
        Enabled = true,
        MovementCap = 58,
        RecommendedSpeedStart = 60,
        RecommendedSpeedEnd = 400,
        CheckpointId = "ZoneSpawn_Crystal",
        SafeZoneId = "SafeZone_Crystal",
        NextZoneId = "Lava",
        TreadmillIds = { "TreadmillDiamond" },
        PrimaryWallId = "Wall3",
        ChaseDifficulty = 3,
        Chase = {
            GuardianName = "Robot Hunter",
            Duration = 20,
            BaseSpeed = 45,
            DifficultyOffset = 3,
            EarlyRatio = 0.88,
            MidRatio = 0.96,
            LateRatio = 1.02,
            MaxGuardianSpeed = 60,
            CatchRadius = 6,
            RewardCoins = 2500,
            RewardGems = 50,
        },
    },
    Lava = {
        Id = "Lava",
        WorldId = "World1",
        DisplayName = "LAVA",
        Order = 4,
        Enabled = true,
        MovementCap = 72,
        RecommendedSpeedStart = 150,
        RecommendedSpeedEnd = 1000,
        CheckpointId = "ZoneSpawn_Lava",
        SafeZoneId = "SafeZone_Lava",
        NextZoneId = "Shadow",
        TreadmillIds = { "TreadmillCandy" },
        PrimaryWallId = "Wall4",
        ChaseDifficulty = 4,
        Chase = {
            GuardianName = "Flame Dragon",
            Duration = 25,
            BaseSpeed = 70,
            DifficultyOffset = 4,
            EarlyRatio = 0.88,
            MidRatio = 0.96,
            LateRatio = 1.02,
            MaxGuardianSpeed = 74,
            CatchRadius = 7,
            RewardCoins = 10000,
            RewardGems = 150,
        },
    },
    Shadow = {
        Id = "Shadow",
        WorldId = "World1",
        DisplayName = "SHADOW",
        Order = 5,
        Enabled = true,
        MovementCap = 85,
        RecommendedSpeedStart = 400,
        RecommendedSpeedEnd = 2200,
        CheckpointId = "ZoneSpawn_Shadow",
        SafeZoneId = "SafeZone_Shadow",
        NextZoneId = "Final",
        TreadmillIds = { "TreadmillCandy" },
        PrimaryWallId = "Wall5",
        ChaseDifficulty = 5,
        Chase = {
            GuardianName = "Shadow Lord Boss",
            Duration = 30,
            BaseSpeed = 82,
            DifficultyOffset = 5,
            EarlyRatio = 0.88,
            MidRatio = 0.96,
            LateRatio = 1.02,
            MaxGuardianSpeed = 88,
            CatchRadius = 8,
            RewardCoins = 50000,
            RewardGems = 500,
        },
    },
    Final = {
        Id = "Final",
        WorldId = "World1",
        DisplayName = "FINAL",
        Order = 6,
        Enabled = true,
        MovementCap = 95,
        RecommendedSpeedStart = 1000,
        RecommendedSpeedEnd = 5000,
        CheckpointId = "ZoneSpawn_Final",
        SafeZoneId = "SafeZone_Final",
        NextZoneId = nil,
        TreadmillIds = { "TreadmillCandy" },
        PrimaryWallId = nil,
        ChaseDifficulty = 6,
        Chase = {
            GuardianName = "Final Warden",
            Duration = 35,
            BaseSpeed = 90,
            DifficultyOffset = 6,
            EarlyRatio = 0.9,
            MidRatio = 0.98,
            LateRatio = 1.04,
            MaxGuardianSpeed = 96,
            CatchRadius = 8.5,
            RewardCoins = 100000,
            RewardGems = 1000,
        },
    },
}

local treadmills: {[string]: TreadmillDefinition} = {
    Treadmill = {
        Id = "Treadmill",
        DisplayName = "x1 SPEED",
        ZoneId = "Forest",
        BaseGainPerTick = 1,
        ReqRebirths = 0,
        ThemeColor = Color3.fromRGB(46, 204, 113),
        ShoeIcon = "rbxassetid://10734952042",
        Aliases = { "Treadmill", "Machine_Forest_Basic" },
    },
    TreadmillGold = {
        Id = "TreadmillGold",
        DisplayName = "x3 SPEED",
        ZoneId = "Forest",
        BaseGainPerTick = 3,
        ReqRebirths = 1,
        ThemeColor = Color3.fromRGB(241, 196, 15),
        ShoeIcon = "rbxassetid://10734952042",
        Aliases = { "TreadmillGold", "Machine_Forest_Gold" },
    },
    TreadmillDiamond = {
        Id = "TreadmillDiamond",
        DisplayName = "x9 SPEED",
        ZoneId = "Rocky",
        BaseGainPerTick = 9,
        ReqRebirths = 3,
        ThemeColor = Color3.fromRGB(0, 220, 255),
        ShoeIcon = "rbxassetid://10734952042",
        Aliases = { "TreadmillDiamond" },
    },
    TreadmillCandy = {
        Id = "TreadmillCandy",
        DisplayName = "x25 SPEED",
        ZoneId = "Lava",
        BaseGainPerTick = 25,
        ReqRebirths = 5,
        ThemeColor = Color3.fromRGB(255, 105, 180),
        ShoeIcon = "rbxassetid://10734952042",
        Aliases = { "TreadmillCandy" },
    },
    Treadmill50M = {
        Id = "Treadmill50M",
        DisplayName = "x50M SPEED (ADMIN)",
        ZoneId = "Shadow",
        BaseGainPerTick = 50 * 1e6,
        ReqRebirths = 0,
        IsAdminOnly = true,
        ThemeColor = Color3.fromRGB(255, 60, 0),
        ShoeIcon = "rbxassetid://10734952042",
        Aliases = { "Treadmill50M" },
    },
    TreadmillAdmin = {
        Id = "TreadmillAdmin",
        DisplayName = "x100T SPEED (ADMIN)",
        ZoneId = "Final",
        BaseGainPerTick = 100 * 1e12,
        ReqRebirths = 0,
        IsAdminOnly = true,
        ThemeColor = Color3.fromRGB(255, 215, 0),
        ShoeIcon = "rbxassetid://10734952042",
        Aliases = { "TreadmillAdmin", "Machine_Forest_Red" },
    },
}

local walls: {[string]: WallDefinition} = {
    Wall1 = {
        Id = "Wall1",
        Name = "DIRT WALL",
        ZoneId = "Forest",
        RequiredSpeed = 20,
        RewardCoins = 50,
        Color = Color3.fromRGB(139, 90, 43),
        Material = Enum.Material.Wood,
        BreakEffect = "WoodBreak",
        Aliases = { "Wall1", "Wall_Forest_Wall_1" },
    },
    Wall2 = {
        Id = "Wall2",
        Name = "STONE WALL",
        ZoneId = "Rocky",
        RequiredSpeed = 60,
        RewardCoins = 250,
        Color = Color3.fromRGB(128, 128, 128),
        Material = Enum.Material.Slate,
        BreakEffect = "StoneBreak",
        Aliases = { "Wall2", "Wall_Forest_Wall_2" },
    },
    Wall3 = {
        Id = "Wall3",
        Name = "CRYSTAL WALL",
        ZoneId = "Crystal",
        RequiredSpeed = 150,
        RewardCoins = 1000,
        Color = Color3.fromRGB(0, 195, 255),
        Material = Enum.Material.Glass,
        BreakEffect = "CrystalBreak",
        Aliases = { "Wall3", "Wall_Forest_Wall_3" },
    },
    Wall4 = {
        Id = "Wall4",
        Name = "LAVA WALL",
        ZoneId = "Lava",
        RequiredSpeed = 400,
        RewardCoins = 5000,
        Color = Color3.fromRGB(255, 69, 0),
        Material = Enum.Material.Basalt,
        BreakEffect = "LavaBreak",
        Aliases = { "Wall4" },
    },
    Wall5 = {
        Id = "Wall5",
        Name = "SHADOW WALL",
        ZoneId = "Shadow",
        RequiredSpeed = 1000,
        RewardCoins = 25000,
        Color = Color3.fromRGB(75, 0, 130),
        Material = Enum.Material.ForceField,
        BreakEffect = "ShadowBreak",
        Aliases = { "Wall5" },
    },
}

ProgressionConfig.Zones = zones
ProgressionConfig.Treadmills = treadmills
ProgressionConfig.Walls = walls

local function isFiniteNumber(value: any): boolean
    return typeof(value) == "number" and value == value and value > -math.huge and value < math.huge
end

function ProgressionConfig.ResolveZoneId(zoneId: string?): string
    if typeof(zoneId) == "string" and zones[zoneId] then
        return zoneId
    end

    return ProgressionConfig.DefaultZoneId
end

function ProgressionConfig.GetZone(zoneId: string?): ZoneDefinition
    return zones[ProgressionConfig.ResolveZoneId(zoneId)]
end

function ProgressionConfig.GetOrderedZones(): {ZoneDefinition}
    local ordered = {}
    for _, zone in pairs(zones) do
        table.insert(ordered, zone)
    end

    table.sort(ordered, function(a, b)
        return a.Order < b.Order
    end)

    return ordered
end

function ProgressionConfig.GetTreadmillById(treadmillId: string): TreadmillDefinition?
    return treadmills[treadmillId]
end

function ProgressionConfig.ResolveTreadmillId(instanceName: string): string?
    if treadmills[instanceName] then
        return instanceName
    end

    local lower = string.lower(instanceName)
    for treadmillId, treadmill in pairs(treadmills) do
        for _, alias in ipairs(treadmill.Aliases) do
            if alias == instanceName or string.lower(alias) == lower then
                return treadmillId
            end
        end
    end

    if string.find(lower, "50m") or string.find(lower, "50_m") then
        return "Treadmill50M"
    end
    if string.find(lower, "100t") or string.find(lower, "admin") or string.find(lower, "red") then
        return "TreadmillAdmin"
    end
    if string.find(lower, "candy") or string.find(lower, "25") then
        return "TreadmillCandy"
    end
    if string.find(lower, "diamond") or string.find(lower, "9") then
        return "TreadmillDiamond"
    end
    if string.find(lower, "gold") or string.find(lower, "3") then
        return "TreadmillGold"
    end
    if string.find(lower, "basic") or string.find(lower, "treadmill") then
        return "Treadmill"
    end

    return nil
end

function ProgressionConfig.ResolveTreadmill(instanceName: string): TreadmillDefinition?
    local treadmillId = ProgressionConfig.ResolveTreadmillId(instanceName)
    return treadmillId and treadmills[treadmillId] or nil
end

function ProgressionConfig.GetWallById(wallId: string): WallDefinition?
    return walls[wallId]
end

function ProgressionConfig.ResolveWallId(instanceName: string): string?
    if walls[instanceName] then
        return instanceName
    end

    for wallId, wall in pairs(walls) do
        for _, alias in ipairs(wall.Aliases) do
            if alias == instanceName then
                return wallId
            end
        end
    end

    local suffix = string.match(instanceName, "Wall_(%d+)$")
    if suffix then
        local wallId = "Wall" .. suffix
        if walls[wallId] then
            return wallId
        end
    end

    local directWallId = string.match(instanceName, "^(Wall%d+)$")
    if directWallId and walls[directWallId] then
        return directWallId
    end

    return nil
end

function ProgressionConfig.ResolveWall(instanceName: string): WallDefinition?
    local wallId = ProgressionConfig.ResolveWallId(instanceName)
    return wallId and walls[wallId] or nil
end

function ProgressionConfig.GetNextWallForProgress(currentSpeed: number, completedWalls: {[string]: boolean}?): WallDefinition?
    local orderedWalls = {}
    for _, wall in pairs(walls) do
        table.insert(orderedWalls, wall)
    end

    table.sort(orderedWalls, function(a, b)
        if a.RequiredSpeed == b.RequiredSpeed then
            return a.Id < b.Id
        end
        return a.RequiredSpeed < b.RequiredSpeed
    end)

    for _, wall in ipairs(orderedWalls) do
        local completed = completedWalls and completedWalls[wall.Id] == true
        if not completed then
            return wall
        end
    end

    return orderedWalls[#orderedWalls]
end

function ProgressionConfig.GetCheckpointIdForZone(zoneId: string?): string
    return ProgressionConfig.GetZone(zoneId).CheckpointId
end

function ProgressionConfig.EstimateTrainingSeconds(startSpeed: number, requiredSpeed: number, gainPerSecond: number): number
    local safeStart = if isFiniteNumber(startSpeed) then math.max(0, startSpeed) else 0
    local safeRequired = if isFiniteNumber(requiredSpeed) then math.max(0, requiredSpeed) else 0
    local safeGainPerSecond = if isFiniteNumber(gainPerSecond) then math.max(0, gainPerSecond) else 0

    if safeRequired <= safeStart then
        return 0
    end
    if safeGainPerSecond <= 0 then
        return math.huge
    end

    return (safeRequired - safeStart) / safeGainPerSecond
end

function ProgressionConfig.GetZoneBalanceSnapshot(zoneId: string): {[string]: any}
    local zone = ProgressionConfig.GetZone(zoneId)
    local primaryWall = zone.PrimaryWallId and walls[zone.PrimaryWallId] or nil
    local firstTreadmill = treadmills[zone.TreadmillIds[1]]
    local gainPerSecond = if firstTreadmill then (firstTreadmill.BaseGainPerTick / ProgressionConfig.TreadmillTickSeconds) else 0
    local estimatedSeconds = if primaryWall
        then ProgressionConfig.EstimateTrainingSeconds(zone.RecommendedSpeedStart, primaryWall.RequiredSpeed, gainPerSecond)
        else 0

    return {
        ZoneId = zone.Id,
        DisplayName = zone.DisplayName,
        RecommendedSpeedStart = zone.RecommendedSpeedStart,
        RecommendedSpeedEnd = zone.RecommendedSpeedEnd,
        MovementCap = zone.MovementCap,
        PrimaryWallId = primaryWall and primaryWall.Id or nil,
        PrimaryWallRequiredSpeed = primaryWall and primaryWall.RequiredSpeed or nil,
        TreadmillId = firstTreadmill and firstTreadmill.Id or nil,
        TreadmillGainPerTick = firstTreadmill and firstTreadmill.BaseGainPerTick or 0,
        TreadmillGainPerSecond = gainPerSecond,
        EstimatedTrainingSeconds = estimatedSeconds,
        ChaseDifficulty = zone.ChaseDifficulty,
    }
end

function ProgressionConfig.BuildBalanceReport(): string
    local lines = {
        "=== WORLD 1 BALANCE ===",
    }

    for _, zone in ipairs(ProgressionConfig.GetOrderedZones()) do
        local snapshot = ProgressionConfig.GetZoneBalanceSnapshot(zone.Id)
        table.insert(lines, zone.DisplayName)
        table.insert(lines, string.format("Start Speed: %d", snapshot.RecommendedSpeedStart))
        table.insert(lines, string.format("Wall: %s", tostring(snapshot.PrimaryWallRequiredSpeed or 0)))
        table.insert(lines, string.format("Treadmill: %.2f/sec", snapshot.TreadmillGainPerSecond))
        table.insert(lines, string.format("Estimated training: %.2f sec", snapshot.EstimatedTrainingSeconds))
        table.insert(lines, string.format("Movement cap: %d", snapshot.MovementCap))
        table.insert(lines, string.format("Chase difficulty: %d", snapshot.ChaseDifficulty))
        table.insert(lines, "")
    end

    return table.concat(lines, "\n")
end

function ProgressionConfig.Validate(): {string}
    local warnings = {}
    local seenOrders: {[number]: string} = {}

    for zoneId, zone in pairs(zones) do
        if seenOrders[zone.Order] then
            table.insert(warnings, string.format("Duplicate zone order %d for '%s' and '%s'", zone.Order, seenOrders[zone.Order], zoneId))
        else
            seenOrders[zone.Order] = zoneId
        end

        if zone.MovementCap < 0 then
            table.insert(warnings, string.format("Zone '%s' has negative MovementCap", zoneId))
        end
        if zone.PrimaryWallId and not walls[zone.PrimaryWallId] then
            table.insert(warnings, string.format("Zone '%s' references missing wall '%s'", zoneId, zone.PrimaryWallId))
        end
        if zone.NextZoneId and not zones[zone.NextZoneId] then
            table.insert(warnings, string.format("Zone '%s' references missing next zone '%s'", zoneId, zone.NextZoneId))
        end
        if zone.CheckpointId == "" then
            table.insert(warnings, string.format("Zone '%s' is missing checkpoint", zoneId))
        end
    end

    for treadmillId, treadmill in pairs(treadmills) do
        if treadmill.BaseGainPerTick < 0 then
            table.insert(warnings, string.format("Treadmill '%s' has negative BaseGainPerTick", treadmillId))
        end
        if not zones[treadmill.ZoneId] then
            table.insert(warnings, string.format("Treadmill '%s' references missing zone '%s'", treadmillId, treadmill.ZoneId))
        end
    end

    for wallId, wall in pairs(walls) do
        if wall.RequiredSpeed <= 0 then
            table.insert(warnings, string.format("Wall '%s' has invalid RequiredSpeed %s", wallId, tostring(wall.RequiredSpeed)))
        end
        if wall.RewardCoins < 0 then
            table.insert(warnings, string.format("Wall '%s' has negative RewardCoins", wallId))
        end
        if not zones[wall.ZoneId] then
            table.insert(warnings, string.format("Wall '%s' references missing zone '%s'", wallId, wall.ZoneId))
        end
    end

    table.sort(warnings)
    return warnings
end

function ProgressionConfig.ValidateGameWorld(gameWorld: Instance?): {string}
    local warnings = {}
    if gameWorld == nil then
        table.insert(warnings, "[ProgressionValidation] Workspace.GameWorld is missing")
        return warnings
    end

    local zonesFolder = gameWorld:FindFirstChild("Zones")
    local machinesFolder = gameWorld:FindFirstChild("Machines")
    local wallsFolder = gameWorld:FindFirstChild("Walls")
    local safeZonesFolder = gameWorld:FindFirstChild("SafeZones")

    for _, zone in ipairs(ProgressionConfig.GetOrderedZones()) do
        local zoneSpawnName = zone.CheckpointId
        if not zonesFolder or not zonesFolder:FindFirstChild(zoneSpawnName, true) then
            table.insert(warnings, string.format("[ProgressionValidation] Zone %s configured but checkpoint '%s' is missing", zone.Id, zoneSpawnName))
        end

        if zone.SafeZoneId and zone.SafeZoneId ~= "" then
            if not safeZonesFolder or not safeZonesFolder:FindFirstChild(zone.SafeZoneId, true) then
                table.insert(warnings, string.format("[ProgressionValidation] Zone %s configured but safe zone '%s' is missing", zone.Id, zone.SafeZoneId))
            end
        end

        for _, treadmillId in ipairs(zone.TreadmillIds) do
            local treadmill = treadmills[treadmillId]
            local found = false
            if treadmill and machinesFolder then
                for _, alias in ipairs(treadmill.Aliases) do
                    if machinesFolder:FindFirstChild(alias, true) then
                        found = true
                        break
                    end
                end
            end
            if not found then
                table.insert(warnings, string.format("[ProgressionValidation] Zone %s configured but treadmill '%s' has no matching GameWorld machine", zone.Id, treadmillId))
            end
        end

        if zone.PrimaryWallId then
            local wall = walls[zone.PrimaryWallId]
            local found = false
            if wall and wallsFolder then
                for _, alias in ipairs(wall.Aliases) do
                    if wallsFolder:FindFirstChild(alias, true) then
                        found = true
                        break
                    end
                end
            end
            if not found then
                table.insert(warnings, string.format("[ProgressionValidation] Zone %s configured but wall '%s' has no matching GameWorld wall", zone.Id, zone.PrimaryWallId))
            end
        end
    end

    table.sort(warnings)
    return warnings
end

return ProgressionConfig
