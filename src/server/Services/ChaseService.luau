--!strict

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ChaseConfig = require(ReplicatedStorage.Shared.Config.ChaseConfig)
local ProgressionConfig = require(ReplicatedStorage.Shared.Config.ProgressionConfig)
local StatsService = require(script.Parent.StatsService)
local IndexService = require(script.Parent.IndexService)
local PlayerDataService = require(script.Parent.PlayerDataService)

local ChaseService = {}

type ActiveChase = {
    Player: Player,
    ZoneId: string,
    StartTime: number,
    Duration: number,
    GuardianPos: Vector3,
    GuardianSpeed: number,
    IsActive: boolean,
}

local ActiveChases: {[number]: ActiveChase} = {}

local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes") or Instance.new("Folder", ReplicatedStorage)
remotesFolder.Name = "Remotes"

local chaseStartEvent = remotesFolder:FindFirstChild("ChaseStartedEvent") :: RemoteEvent?
if not chaseStartEvent then
    chaseStartEvent = Instance.new("RemoteEvent", remotesFolder)
    chaseStartEvent.Name = "ChaseStartedEvent"
end

local chaseEndEvent = remotesFolder:FindFirstChild("ChaseEndedEvent") :: RemoteEvent?
if not chaseEndEvent then
    chaseEndEvent = Instance.new("RemoteEvent", remotesFolder)
    chaseEndEvent.Name = "ChaseEndedEvent"
end

local function getChaseDefinition(zoneId: string): ChaseConfig.ChaseDefinition
    local normalizedZoneId = ProgressionConfig.ResolveZoneId(zoneId)
    return ChaseConfig[normalizedZoneId] or ChaseConfig[ProgressionConfig.DefaultZoneId]
end

local function getGuardianRatio(def: ChaseConfig.ChaseDefinition, progress: number): number
    if progress <= 0.5 then
        local alpha = math.clamp(progress / 0.5, 0, 1)
        return def.EarlyRatio + ((def.MidRatio - def.EarlyRatio) * alpha)
    end

    local alpha = math.clamp((progress - 0.5) / 0.5, 0, 1)
    return def.MidRatio + ((def.LateRatio - def.MidRatio) * alpha)
end

local function resolveCheckpointCFrame(player: Player): CFrame?
    local profile = PlayerDataService:Get(player)
    local checkpointId = profile and profile.Progression.CurrentCheckpointId or nil

    if typeof(checkpointId) == "string" and checkpointId ~= "" then
        local checkpoint = Workspace:FindFirstChild(checkpointId, true)
        if checkpoint and checkpoint:IsA("BasePart") then
            return checkpoint.CFrame + Vector3.new(0, 3, 0)
        end
    end

    local spawnLocation = Workspace:FindFirstChildOfClass("SpawnLocation")
    if spawnLocation then
        return spawnLocation.CFrame + Vector3.new(0, 3, 0)
    end

    return nil
end

function ChaseService:StartChase(player: Player, zoneId: string)
    if not PlayerDataService:IsReady(player) or ActiveChases[player.UserId] then
        return
    end

    local normalizedZoneId = ProgressionConfig.ResolveZoneId(zoneId)
    local def = getChaseDefinition(normalizedZoneId)
    local char = player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then
        return
    end

    local hrp = char.HumanoidRootPart :: BasePart
    local spawnPos = hrp.Position - (hrp.CFrame.LookVector * 25)

    ActiveChases[player.UserId] = {
        Player = player,
        ZoneId = normalizedZoneId,
        StartTime = os.clock(),
        Duration = def.Duration,
        GuardianPos = spawnPos,
        GuardianSpeed = def.BaseSpeed,
        IsActive = true,
    }

    if chaseStartEvent then
        chaseStartEvent:FireClient(player, def.GuardianName, def.Duration, spawnPos)
    end
end

function ChaseService:EndChase(player: Player, success: boolean)
    local data = ActiveChases[player.UserId]
    if not data then
        return
    end

    ActiveChases[player.UserId] = nil

    if not PlayerDataService:IsReady(player) then
        return
    end

    local def = getChaseDefinition(data.ZoneId)
    if success then
        StatsService:AddCoins(player, def.RewardCoins)
        StatsService:AddGems(player, def.RewardGems)
    else
        local char = player.Character
        local checkpointCFrame = resolveCheckpointCFrame(player)
        if char and char:FindFirstChild("HumanoidRootPart") and checkpointCFrame then
            char.HumanoidRootPart.CFrame = checkpointCFrame
        end
        print(string.format("[ChaseService] %s caught in zone=%s and returned to checkpoint", player.Name, data.ZoneId))
    end

    if chaseEndEvent then
        chaseEndEvent:FireClient(player, success)
    end
end

function ChaseService:GetActiveChaseDebug(player: Player): {[string]: any}?
    local chase = ActiveChases[player.UserId]
    if not chase then
        return nil
    end

    local def = getChaseDefinition(chase.ZoneId)
    local movementDebug = StatsService:GetMovementDebug(player)
    local playerTargetSpeed = movementDebug and movementDebug.TargetWalkSpeed or def.BaseSpeed
    local elapsed = math.max(0, os.clock() - chase.StartTime)
    local progress = math.clamp(elapsed / math.max(def.Duration, 0.01), 0, 1)
    local ratio = getGuardianRatio(def, progress)

    return {
        ZoneId = chase.ZoneId,
        Elapsed = elapsed,
        Progress = progress,
        GuardianSpeed = chase.GuardianSpeed,
        PlayerTargetWalkSpeed = playerTargetSpeed,
        Ratio = ratio,
        BaseSpeed = def.BaseSpeed,
        DifficultyOffset = def.DifficultyOffset,
        MaxGuardianSpeed = def.MaxGuardianSpeed,
        GuardianStart = math.clamp((playerTargetSpeed * def.EarlyRatio) + def.DifficultyOffset, def.BaseSpeed, def.MaxGuardianSpeed),
        GuardianMid = math.clamp((playerTargetSpeed * def.MidRatio) + def.DifficultyOffset, def.BaseSpeed, def.MaxGuardianSpeed),
        GuardianLate = math.clamp((playerTargetSpeed * def.LateRatio) + def.DifficultyOffset, def.BaseSpeed, def.MaxGuardianSpeed),
    }
end

task.spawn(function()
    while true do
        task.wait(0.1)
        local now = os.clock()

        for userId, chase in pairs(ActiveChases) do
            local player = chase.Player
            local char = player.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local hrp = char.HumanoidRootPart :: BasePart
                local def = getChaseDefinition(chase.ZoneId)

                local elapsed = now - chase.StartTime
                if elapsed >= chase.Duration then
                    ChaseService:EndChase(player, true)
                else
                    local movementDebug = StatsService:GetMovementDebug(player)
                    local playerTargetSpeed = movementDebug and movementDebug.TargetWalkSpeed or def.BaseSpeed
                    local progress = math.clamp(elapsed / math.max(def.Duration, 0.01), 0, 1)
                    local ratio = getGuardianRatio(def, progress)
                    local currentSpeed = math.clamp(
                        (playerTargetSpeed * ratio) + def.DifficultyOffset,
                        def.BaseSpeed,
                        def.MaxGuardianSpeed
                    )

                    chase.GuardianSpeed = currentSpeed

                    local offset = hrp.Position - chase.GuardianPos
                    local dir = if offset.Magnitude > 0 then offset.Unit else hrp.CFrame.LookVector
                    chase.GuardianPos = chase.GuardianPos + (dir * currentSpeed * 0.1)

                    local distance = (hrp.Position - chase.GuardianPos).Magnitude
                    if distance <= def.CatchRadius then
                        ChaseService:EndChase(player, false)
                    end
                end
            else
                ActiveChases[userId] = nil
            end
        end
    end
end)

local function bindPetPedestal(part: BasePart, petId: string, zoneId: string)
    local debounce: {[Player]: boolean} = {}
    part.Touched:Connect(function(hit)
        local char = hit.Parent
        local player = Players:GetPlayerFromCharacter(char)
        if player and not debounce[player] then
            debounce[player] = true

            if PlayerDataService:IsReady(player) then
                IndexService:CollectPet(player, petId)
                ChaseService:StartChase(player, zoneId)
            end

            task.wait(5)
            debounce[player] = nil
        end
    end)
end

for _, obj in ipairs(Workspace:GetDescendants()) do
    if obj:IsA("BasePart") and (
        string.find(string.lower(obj.Name), "petpedestal") or
        string.find(string.lower(obj.Name), "petspawn")
    ) then
        local petId = obj:GetAttribute("PetId") or "Wolf"
        local zoneId = obj:GetAttribute("ZoneId") or ProgressionConfig.DefaultZoneId
        bindPetPedestal(obj, tostring(petId), tostring(zoneId))
    end
end

local function bindSafeZone(part: BasePart)
    part.Touched:Connect(function(hit)
        local char = hit.Parent
        local player = Players:GetPlayerFromCharacter(char)
        if player and PlayerDataService:IsReady(player) and ActiveChases[player.UserId] then
            ChaseService:EndChase(player, true)
        end
    end)
end

for _, obj in ipairs(Workspace:GetDescendants()) do
    if obj:IsA("BasePart") and string.find(string.lower(obj.Name), "safezone") then
        bindSafeZone(obj)
    end
end

Players.PlayerRemoving:Connect(function(player)
    ActiveChases[player.UserId] = nil
end)

return ChaseService
