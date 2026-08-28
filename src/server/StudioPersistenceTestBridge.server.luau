--!strict

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

if not RunService:IsStudio() then
    return
end

local services = _G.RunToStrongerServerServices
if not services then
    local deadline = os.clock() + 10
    repeat
        task.wait(0.1)
        services = _G.RunToStrongerServerServices
    until services ~= nil or os.clock() >= deadline
end

if not services then
    warn("[P0.7TestBridge] Services registry not available.")
    return
end

local ProgressionConfig = require(ReplicatedStorage.Shared.Config.ProgressionConfig)
local PlayerDataService = services.PlayerDataService
local StatsService = services.StatsService
local IndexService = services.IndexService
local ChaseService = services.ChaseService
local WallService = services.WallService
local TreadmillService = services.TreadmillService
local WinService = services.WinService

local bridge = ServerStorage:FindFirstChild("P0_5TestBridge") :: BindableFunction?
if not bridge then
    bridge = Instance.new("BindableFunction")
    bridge.Name = "P0_5TestBridge"
    bridge.Parent = ServerStorage
end

local function getPlayer(): Player?
    return Players:GetPlayers()[1]
end

local function getStore()
    return DataStoreService:GetDataStore(PlayerDataService:GetResolvedDataStoreName())
end

local function getRawProfile()
    local player = getPlayer()
    if not player then
        return nil
    end

    return getStore():GetAsync(tostring(player.UserId))
end

bridge.OnInvoke = function(command: string, payload)
    local player = getPlayer()

    if command == "getSnapshot" then
        return {
            playerCount = #Players:GetPlayers(),
            userId = player and player.UserId or nil,
            ready = player and PlayerDataService:IsReady(player) or false,
            stats = player and StatsService:GetStats(player) or nil,
            profile = player and PlayerDataService:Get(player) or nil,
            raw = getRawProfile(),
            movement = player and StatsService:GetMovementDebug(player) or nil,
            progression = player and StatsService:GetProgressionDebug(player) or nil,
            training = player and TreadmillService:GetTrainingDebug(player) or nil,
            store = PlayerDataService:GetResolvedDataStoreName(),
        }
    end

    if command == "getProgressionReport" then
        return {
            report = ProgressionConfig.BuildBalanceReport(),
            warnings = ProgressionConfig.Validate(),
            worldWarnings = ProgressionConfig.ValidateGameWorld(workspace:FindFirstChild("GameWorld")),
            version = ProgressionConfig.Version,
        }
    end

    if command == "getVersionInfo" then
        return {
            ProgressionConfigVersion = ProgressionConfig.Version,
            Store = PlayerDataService:GetResolvedDataStoreName(),
        }
    end

    if not player then
        return {
            ok = false,
            error = "NO_PLAYER",
        }
    end

    if command == "waitReady" then
        return {
            ok = PlayerDataService:WaitForReady(player, payload or 15),
        }
    end

    if command == "addCoins" then
        StatsService:AddCoins(player, payload)
        return { ok = true }
    end

    if command == "addWins" then
        StatsService:AddWins(player, payload)
        return { ok = true }
    end

    if command == "addGems" then
        StatsService:AddGems(player, payload)
        return { ok = true }
    end

    if command == "setRebirths" then
        StatsService:SetRebirths(player, payload)
        return { ok = true }
    end

    if command == "addSpeed" then
        StatsService:AddSpeed(player, payload)
        return { ok = true }
    end

    if command == "setSpeed" then
        local targetSpeed = math.max(0, payload or 0)
        local ok, result = PlayerDataService:Update(player, function(data)
            data.Speed = targetSpeed
            return data.Speed
        end)
        if ok then
            StatsService:SyncPlayer(player)
        end
        return { ok = ok, result = result }
    end

    if command == "setZone" then
        StatsService:SetCurrentZone(player, payload)
        return { ok = true, zone = payload }
    end

    if command == "getMovementDebug" then
        local debugLine = StatsService:DebugPrintMovement(player)
        return {
            ok = debugLine ~= nil,
            debugLine = debugLine,
            movement = StatsService:GetMovementDebug(player),
        }
    end

    if command == "getProgressionDebug" then
        return {
            ok = true,
            progression = StatsService:GetProgressionDebug(player),
        }
    end

    if command == "getTrainingDebug" then
        return {
            ok = true,
            training = TreadmillService:GetTrainingDebug(player),
        }
    end

    if command == "getWallStatus" then
        return {
            ok = true,
            wall = WallService:GetWallStatus(player, payload or "Wall1"),
        }
    end

    if command == "collectPet" then
        IndexService:CollectPet(player, payload)
        return { ok = true }
    end

    if command == "claimZoneReward" then
        return IndexService:ClaimZoneReward(player, payload)
    end

    if command == "respawnCharacter" then
        player:LoadCharacter()
        return { ok = true }
    end

    if command == "simulateGuardianFailure" then
        local zoneId = payload or "Rocky"
        ChaseService:StartChase(player, zoneId)
        task.wait(0.2)
        ChaseService:EndChase(player, false)
        return { ok = true }
    end

    if command == "startChase" then
        local zoneId = payload or "Rocky"
        ChaseService:StartChase(player, zoneId)
        task.wait(0.2)
        return {
            ok = true,
            chase = ChaseService:GetActiveChaseDebug(player),
        }
    end

    if command == "endChase" then
        ChaseService:EndChase(player, payload == true)
        return { ok = true }
    end

    if command == "getChaseDebug" then
        return {
            ok = true,
            chase = ChaseService:GetActiveChaseDebug(player),
        }
    end

    if command == "attemptWall" then
        local wallId = (typeof(payload) == "table" and payload.wallId) or "Wall1"
        local wallPart = Instance.new("Part")
        wallPart.Name = wallId
        wallPart.Anchored = true
        wallPart.CanCollide = true
        wallPart.Size = Vector3.new(4, 4, 1)
        wallPart.Position = Vector3.new(0, 1000, 0)
        wallPart.Parent = workspace

        WallService:AttemptBreakWall(player, wallPart, wallId)

        local result = {
            wallId = wallId,
            canCollide = wallPart.CanCollide,
            transparency = wallPart.Transparency,
            wall = WallService:GetWallStatus(player, wallId),
        }

        wallPart:Destroy()
        return result
    end

    if command == "simulateWin" then
        WinService:OnPlayerWin(player)
        return { ok = true }
    end

    if command == "kickPlayer" then
        player:Kick(payload or "P0.7 test kick")
        return { ok = true }
    end

    return {
        ok = false,
        error = "UNKNOWN_COMMAND",
    }
end
