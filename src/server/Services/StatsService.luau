--!strict
--[[
    Authoritative StatsService: bridges persistent PlayerData (Speed, currencies, rebirth)
    with runtime leaderstats, bounded physical movement, progression state, and client UI sync.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local SpeedMath = require(ReplicatedStorage.Shared.SpeedMath)
local PlayerDataService = require(script.Parent.PlayerDataService)
local RebirthConfig = require(ReplicatedStorage.Shared.Config.RebirthConfig)
local SpeedConfig = require(ReplicatedStorage.Shared.Config.SpeedConfig)
local ProgressionConfig = require(ReplicatedStorage.Shared.Config.ProgressionConfig)

local StatsService = {}

export type PlayerStats = {
    Speed: number,
    Coins: number,
    Wins: number,
    Gems: number,
    Rebirths: number,
    IsSlowMode: boolean,
    CurrentZoneId: string,
    CurrentZoneDisplayName: string,
    TargetWalkSpeed: number,
    CurrentWalkSpeed: number,
    HighestZoneId: string?,
    CurrentCheckpointId: string?,
    NextWallId: string?,
    NextWallName: string?,
    NextWallRequiredSpeed: number,
    NextWallProgress: number,
    NextWallProgressText: string,
    ConfigVersion: string,
}

type SessionStats = {
    IsSlowMode: boolean,
    CurrentZoneId: string,
    CurrentWalkSpeed: number,
    TargetWalkSpeed: number,
    LastAppliedWalkSpeed: number,
}

local sessionStatsByUserId: {[number]: SessionStats} = {}
local zonePartsByInstance: {[BasePart]: string} = {}
local didPrintBootBalance = false

local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
if not remotesFolder then
    remotesFolder = Instance.new("Folder")
    remotesFolder.Name = "Remotes"
    remotesFolder.Parent = ReplicatedStorage
end

local statsEvent = remotesFolder:FindFirstChild("StatsUpdated") :: RemoteEvent?
if not statsEvent then
    statsEvent = Instance.new("RemoteEvent")
    statsEvent.Name = "StatsUpdated"
    statsEvent.Parent = remotesFolder
end

local slowModeEvent = remotesFolder:FindFirstChild("SetSlowMode") :: RemoteEvent?
if not slowModeEvent then
    slowModeEvent = Instance.new("RemoteEvent")
    slowModeEvent.Name = "SetSlowMode"
    slowModeEvent.Parent = remotesFolder
end

local statsRequest = remotesFolder:FindFirstChild("GetStatsSnapshot") :: RemoteFunction?
if not statsRequest then
    statsRequest = Instance.new("RemoteFunction")
    statsRequest.Name = "GetStatsSnapshot"
    statsRequest.Parent = remotesFolder
end

local function ensureLeaderstats(player: Player): (Folder, NumberValue, NumberValue, NumberValue)
    local leaderstats = player:FindFirstChild("leaderstats") or Instance.new("Folder")
    leaderstats.Name = "leaderstats"
    leaderstats.Parent = player

    local speedVal = leaderstats:FindFirstChild("Speed") or Instance.new("NumberValue")
    speedVal.Name = "Speed"
    speedVal.Parent = leaderstats

    local winsVal = leaderstats:FindFirstChild("Wins") or Instance.new("NumberValue")
    winsVal.Name = "Wins"
    winsVal.Parent = leaderstats

    local coinsVal = leaderstats:FindFirstChild("Cash") or Instance.new("NumberValue")
    coinsVal.Name = "Cash"
    coinsVal.Parent = leaderstats

    return leaderstats, speedVal :: NumberValue, winsVal :: NumberValue, coinsVal :: NumberValue
end

local function getMovementState(player: Player): (SessionStats?, SpeedMath.MovementInfo?)
    local session = sessionStatsByUserId[player.UserId]
    if not session then
        return nil, nil
    end

    local profile = PlayerDataService:Get(player)
    local movementInfo = SpeedMath.ResolveMovementInfo(profile and profile.Speed or 0, session.CurrentZoneId, session.IsSlowMode)
    session.CurrentZoneId = movementInfo.ZoneId
    session.TargetWalkSpeed = movementInfo.TargetWalkSpeed
    return session, movementInfo
end

local function applyHumanoidWalkSpeed(player: Player, walkSpeed: number)
    local char = player.Character
    if not char then
        return
    end

    local humanoid = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 2) :: Humanoid?
    if humanoid then
        humanoid.WalkSpeed = walkSpeed
    end
end

local function extractZoneIdFromName(name: string): string?
    local zoneSpawnSuffix = string.match(name, "^ZoneSpawn_(.+)$")
    if zoneSpawnSuffix and zoneSpawnSuffix ~= "" then
        return zoneSpawnSuffix
    end

    local zoneSuffix = string.match(name, "^Zone_(.+)$")
    if zoneSuffix and zoneSuffix ~= "" then
        return zoneSuffix
    end

    return nil
end

local function getNextWallProgress(profile): (string?, string?, number, number, string)
    local nextWall = ProgressionConfig.GetNextWallForProgress(profile.Speed, profile.Progression.CompletedWalls)
    if not nextWall then
        return nil, nil, 0, 1, "0 / 0"
    end

    local required = math.max(1, nextWall.RequiredSpeed)
    local progress = math.clamp(profile.Speed / required, 0, 1)
    local currentText = SpeedMath.FormatWithCommas(math.min(profile.Speed, required))
    local requiredText = SpeedMath.FormatWithCommas(required)
    return nextWall.Id, nextWall.Name, required, progress, string.format("%s / %s", currentText, requiredText)
end

local function buildSnapshot(player: Player): PlayerStats?
    local session, movementInfo = getMovementState(player)
    if not session or not movementInfo then
        return nil
    end

    local profile = PlayerDataService:Get(player)
    if not profile then
        return nil
    end

    local zone = ProgressionConfig.GetZone(session.CurrentZoneId)
    local nextWallId, nextWallName, nextWallRequiredSpeed, nextWallProgress, nextWallProgressText = getNextWallProgress(profile)

    return {
        Speed = profile.Speed,
        Coins = profile.Currencies.Coins,
        Wins = profile.Currencies.Wins,
        Gems = profile.Currencies.Gems,
        Rebirths = profile.Rebirth.Count,
        IsSlowMode = session.IsSlowMode,
        CurrentZoneId = movementInfo.ZoneId,
        CurrentZoneDisplayName = zone.DisplayName,
        TargetWalkSpeed = session.TargetWalkSpeed,
        CurrentWalkSpeed = session.CurrentWalkSpeed,
        HighestZoneId = profile.Progression.HighestZoneId,
        CurrentCheckpointId = profile.Progression.CurrentCheckpointId,
        NextWallId = nextWallId,
        NextWallName = nextWallName,
        NextWallRequiredSpeed = nextWallRequiredSpeed,
        NextWallProgress = nextWallProgress,
        NextWallProgressText = nextWallProgressText,
        ConfigVersion = ProgressionConfig.Version,
    }
end

local function updatePersistentProgression(player: Player, zoneId: string)
    if not PlayerDataService:IsReady(player) then
        return
    end

    local normalizedZoneId = ProgressionConfig.ResolveZoneId(zoneId)
    local zone = ProgressionConfig.GetZone(normalizedZoneId)
    local updateOk = PlayerDataService:Update(player, function(data)
        local changed = false
        if data.Progression.CurrentCheckpointId ~= zone.CheckpointId then
            data.Progression.CurrentCheckpointId = zone.CheckpointId
            changed = true
        end

        local currentHighest = data.Progression.HighestZoneId
        local currentHighestOrder = if currentHighest and ProgressionConfig.Zones[currentHighest]
            then ProgressionConfig.Zones[currentHighest].Order
            else 0
        if currentHighest == nil or currentHighestOrder < zone.Order then
            data.Progression.HighestZoneId = normalizedZoneId
            changed = true
        end

        return changed
    end)

    if updateOk then
        StatsService:SyncPlayer(player)
    end
end

function StatsService:SyncPlayer(player: Player)
    local snapshot = buildSnapshot(player)
    if not snapshot then
        return
    end

    local _, speedVal, winsVal, coinsVal = ensureLeaderstats(player)
    speedVal.Value = snapshot.Speed
    winsVal.Value = snapshot.Wins
    coinsVal.Value = snapshot.Coins

    self:UpdateWalkSpeed(player)

    if statsEvent then
        snapshot = buildSnapshot(player)
        statsEvent:FireClient(player, snapshot)
    end
end

function StatsService:InitPlayer(player: Player)
    if sessionStatsByUserId[player.UserId] then
        return
    end

    sessionStatsByUserId[player.UserId] = {
        IsSlowMode = false,
        CurrentZoneId = ProgressionConfig.DefaultZoneId,
        CurrentWalkSpeed = SpeedConfig.BaseWalkSpeed,
        TargetWalkSpeed = SpeedConfig.BaseWalkSpeed,
        LastAppliedWalkSpeed = 0,
    }

    local _, speedVal, winsVal, coinsVal = ensureLeaderstats(player)
    speedVal.Value = 0
    winsVal.Value = 0
    coinsVal.Value = 0

    player.CharacterAdded:Connect(function(char)
        task.spawn(function()
            local humanoid = char:WaitForChild("Humanoid", 5) :: Humanoid?
            if humanoid then
                local session = sessionStatsByUserId[player.UserId]
                if session then
                    humanoid.WalkSpeed = session.CurrentWalkSpeed
                    session.LastAppliedWalkSpeed = session.CurrentWalkSpeed
                end
                self:UpdateWalkSpeed(player)
            end
        end)
    end)

    task.spawn(function()
        if PlayerDataService:WaitForReady(player, 15) then
            updatePersistentProgression(player, ProgressionConfig.DefaultZoneId)
            self:SyncPlayer(player)
        end
    end)
end

function StatsService:GetStats(player: Player): PlayerStats?
    return buildSnapshot(player)
end

function StatsService:GetSpeed(player: Player): number
    local profile = PlayerDataService:Get(player)
    return profile and profile.Speed or 0
end

function StatsService:GetTrainingMultipliers(player: Player): {[string]: number}
    local profile = PlayerDataService:Get(player)
    local rebirthCount = profile and math.max(0, profile.Rebirth.Count or 0) or 0
    local storedPermanentMultiplier = profile and math.max(1, profile.Rebirth.PermanentMultiplier or 1) or 1
    local derivedPermanentMultiplier = math.max(1, 1 + (rebirthCount * 0.25))
    local permanentMultiplier = math.max(storedPermanentMultiplier, derivedPermanentMultiplier)

    return {
        PermanentMultiplier = permanentMultiplier,
        PetMultiplier = 1,
        RebirthMultiplier = 1,
        BoostMultiplier = 1,
    }
end

function StatsService:GetMovementDebug(player: Player): {[string]: any}?
    local session, movementInfo = getMovementState(player)
    if not session or not movementInfo then
        return nil
    end

    local zone = ProgressionConfig.GetZone(movementInfo.ZoneId)
    return {
        SpeedStat = movementInfo.SpeedStat,
        ZoneId = movementInfo.ZoneId,
        ZoneDisplayName = zone.DisplayName,
        ZoneMaxWalkSpeed = movementInfo.ZoneMaxWalkSpeed,
        EffectiveMaxWalkSpeed = movementInfo.EffectiveMaxWalkSpeed,
        NormalizedCurve = movementInfo.NormalizedCurve,
        TargetWalkSpeed = movementInfo.TargetWalkSpeed,
        CurrentWalkSpeed = session.CurrentWalkSpeed,
        IsSlowMode = movementInfo.IsSlowMode,
        DebugLine = SpeedMath.FormatMovementDebug(movementInfo, session.CurrentWalkSpeed),
    }
end

function StatsService:DebugPrintMovement(player: Player): string?
    local debugInfo = self:GetMovementDebug(player)
    if not debugInfo then
        return nil
    end

    if RunService:IsStudio() then
        print(debugInfo.DebugLine)
    end

    return debugInfo.DebugLine
end

function StatsService:GetProgressionDebug(player: Player): {[string]: any}?
    local profile = PlayerDataService:Get(player)
    local session = sessionStatsByUserId[player.UserId]
    if not profile or not session then
        return nil
    end

    local zone = ProgressionConfig.GetZone(session.CurrentZoneId)
    local nextWall = ProgressionConfig.GetNextWallForProgress(profile.Speed, profile.Progression.CompletedWalls)
    local nextWallRequiredSpeed = nextWall and nextWall.RequiredSpeed or profile.Speed
    local baseTreadmillId = zone.TreadmillIds[1]
    local treadmillDef = baseTreadmillId and ProgressionConfig.GetTreadmillById(baseTreadmillId) or nil
    local gainPerSecond = treadmillDef and (treadmillDef.BaseGainPerTick / ProgressionConfig.TreadmillTickSeconds) or 0
    local estimatedSeconds = SpeedMath.EstimateSecondsToTarget(profile.Speed, nextWallRequiredSpeed, gainPerSecond)

    return {
        ZoneId = zone.Id,
        ZoneDisplayName = zone.DisplayName,
        CurrentCheckpointId = profile.Progression.CurrentCheckpointId,
        HighestZoneId = profile.Progression.HighestZoneId,
        NextWallId = nextWall and nextWall.Id or nil,
        NextWallRequiredSpeed = nextWallRequiredSpeed,
        BaseTreadmillId = treadmillDef and treadmillDef.Id or nil,
        GainPerSecond = gainPerSecond,
        EstimatedSecondsToWall = estimatedSeconds,
        DebugLine = string.format(
            "[ProgressionDebug] Zone=%s RequiredSpeed=%s StartingSpeed=%s GainPerSecond=%.2f EstimatedSeconds=%.2f",
            zone.Id,
            tostring(nextWallRequiredSpeed),
            tostring(profile.Speed),
            gainPerSecond,
            estimatedSeconds
        ),
    }
end

function StatsService:SetCurrentZone(player: Player, zoneId: string)
    local session = sessionStatsByUserId[player.UserId]
    if not session then
        return
    end

    local normalizedZoneId = ProgressionConfig.ResolveZoneId(zoneId)
    if session.CurrentZoneId == normalizedZoneId then
        return
    end

    session.CurrentZoneId = normalizedZoneId
    updatePersistentProgression(player, normalizedZoneId)
    self:UpdateWalkSpeed(player)
    self:SyncPlayer(player)
end

function StatsService:AddSpeed(player: Player, amount: number)
    if not PlayerDataService:IsReady(player) then
        return
    end

    if typeof(amount) ~= "number" or amount ~= amount or amount <= 0 then
        return
    end

    local normalizedAmount = math.max(0, math.floor(amount))
    local success = PlayerDataService:Update(player, function(data)
        data.Speed = math.max(0, data.Speed + normalizedAmount)
        return data.Speed
    end)
    if success then
        self:SyncPlayer(player)
    end
end

function StatsService:AddCoins(player: Player, amount: number)
    if not PlayerDataService:IsReady(player) then
        return
    end

    local success = PlayerDataService:AddCurrency(player, "Coins", amount, "StatsService:AddCoins")
    if success then
        self:SyncPlayer(player)
    end
end

function StatsService:AddGems(player: Player, amount: number)
    if not PlayerDataService:IsReady(player) then
        return
    end

    local success = PlayerDataService:AddCurrency(player, "Gems", amount, "StatsService:AddGems")
    if success then
        self:SyncPlayer(player)
    end
end

function StatsService:AddWins(player: Player, amount: number)
    if not PlayerDataService:IsReady(player) then
        return
    end

    local success = PlayerDataService:AddCurrency(player, "Wins", amount, "StatsService:AddWins")
    if success then
        self:SyncPlayer(player)
    end
end

function StatsService:SetRebirths(player: Player, amount: number)
    if not PlayerDataService:IsReady(player) then
        return
    end

    local success = PlayerDataService:Update(player, function(data)
        local nextRebirthCount = math.max(0, math.floor(amount))
        local didIncrease = nextRebirthCount > data.Rebirth.Count
        data.Rebirth.Count = nextRebirthCount
        data.Rebirth.PermanentMultiplier = math.max(1, 1 + (nextRebirthCount * 0.25))

        if didIncrease and RebirthConfig.ResetSpeedOnRebirth then
            data.Speed = math.max(0, RebirthConfig.ResetSpeedTo)
        end
    end)
    if success then
        self:SyncPlayer(player)
    end
end

function StatsService:SetSlowMode(player: Player, enabled: boolean)
    local session = sessionStatsByUserId[player.UserId]
    if not session then
        return
    end

    session.IsSlowMode = enabled
    self:UpdateWalkSpeed(player)
    self:SyncPlayer(player)
end

function StatsService:UpdateWalkSpeed(player: Player, snapImmediately: boolean?)
    local session, movementInfo = getMovementState(player)
    if not session or not movementInfo then
        return
    end

    session.TargetWalkSpeed = movementInfo.TargetWalkSpeed
    if snapImmediately then
        session.CurrentWalkSpeed = movementInfo.TargetWalkSpeed
        applyHumanoidWalkSpeed(player, session.CurrentWalkSpeed)
        session.LastAppliedWalkSpeed = session.CurrentWalkSpeed
    end
end

function StatsService:ResetSpeedForNextRun(player: Player)
    self:SyncPlayer(player)
end

local function bindZonePart(part: BasePart, zoneId: string)
    if zonePartsByInstance[part] then
        return
    end

    local normalizedZoneId = ProgressionConfig.ResolveZoneId(zoneId)
    zonePartsByInstance[part] = normalizedZoneId
    part.Touched:Connect(function(hit)
        local player = Players:GetPlayerFromCharacter(hit.Parent)
        if player then
            StatsService:SetCurrentZone(player, normalizedZoneId)
        end
    end)
end

local function tryBindZoneInstance(instance: Instance)
    if not instance:IsA("BasePart") then
        return
    end

    local zoneId = instance:GetAttribute("ZoneId")
    if typeof(zoneId) ~= "string" or zoneId == "" then
        zoneId = extractZoneIdFromName(instance.Name)
    end

    if typeof(zoneId) == "string" and zoneId ~= "" then
        bindZonePart(instance, zoneId)
    end
end

Players.PlayerAdded:Connect(function(player)
    StatsService:InitPlayer(player)
end)

for _, player in ipairs(Players:GetPlayers()) do
    task.spawn(function()
        StatsService:InitPlayer(player)
    end)
end

Players.PlayerRemoving:Connect(function(player)
    sessionStatsByUserId[player.UserId] = nil
end)

slowModeEvent.OnServerEvent:Connect(function(player: Player, enabled: boolean)
    if typeof(enabled) ~= "boolean" then
        return
    end

    StatsService:SetSlowMode(player, enabled)
end)

statsRequest.OnServerInvoke = function(player: Player)
    return StatsService:GetStats(player)
end

local zonesFolder = Workspace:FindFirstChild("GameWorld") and Workspace.GameWorld:FindFirstChild("Zones")
if zonesFolder then
    for _, zonePart in ipairs(zonesFolder:GetDescendants()) do
        tryBindZoneInstance(zonePart)
    end

    zonesFolder.DescendantAdded:Connect(tryBindZoneInstance)
end

RunService.Heartbeat:Connect(function(deltaTime)
    for _, player in ipairs(Players:GetPlayers()) do
        local session, movementInfo = getMovementState(player)
        if session and movementInfo then
            local target = movementInfo.TargetWalkSpeed
            local current = session.CurrentWalkSpeed
            local duration = if target < current then SpeedConfig.DecelerationSeconds else SpeedConfig.AccelerationSeconds
            local alpha = if duration <= 0 then 1 else math.clamp(deltaTime / duration, 0, 1)
            local nextSpeed = current + ((target - current) * alpha)

            if math.abs(target - nextSpeed) <= SpeedConfig.SnapThreshold then
                nextSpeed = target
            end

            session.CurrentWalkSpeed = math.clamp(nextSpeed, SpeedConfig.GlobalHardMin, SpeedConfig.GlobalHardMax)
            if math.abs(session.CurrentWalkSpeed - session.LastAppliedWalkSpeed) >= SpeedConfig.SnapThreshold then
                applyHumanoidWalkSpeed(player, session.CurrentWalkSpeed)
                session.LastAppliedWalkSpeed = session.CurrentWalkSpeed
            end
        end
    end
end)

if RunService:IsStudio() and not didPrintBootBalance then
    didPrintBootBalance = true
    for _, warningText in ipairs(ProgressionConfig.Validate()) do
        warn("[ProgressionConfig] " .. warningText)
    end
    for _, warningText in ipairs(ProgressionConfig.ValidateGameWorld(Workspace:FindFirstChild("GameWorld"))) do
        warn(warningText)
    end
    print(string.format("[Progression] ServerConfigVersion=%s", tostring(ProgressionConfig.Version)))
    print(ProgressionConfig.BuildBalanceReport())
end

return StatsService
