--!strict

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local TreadmillConfig = require(ReplicatedStorage.Shared.Config.TreadmillConfig)
local ProgressionConfig = require(ReplicatedStorage.Shared.Config.ProgressionConfig)
local SpeedMath = require(ReplicatedStorage.Shared.SpeedMath)
local StatsService = require(script.Parent.StatsService)
local PlayerDataService = require(script.Parent.PlayerDataService)

local TreadmillService = {}

type RunnerInfo = {
    Config: TreadmillConfig.TreadmillRequirement,
    LastTick: number,
    SourceName: string,
}

local ActiveRunners: {[number]: RunnerInfo} = {}
local boundInstances: {[Instance]: boolean} = {}
local boundTouchParts = 0

local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes") or Instance.new("Folder", ReplicatedStorage)
remotesFolder.Name = "Remotes"

local gainEvent = remotesFolder:FindFirstChild("TreadmillGainEvent") :: RemoteEvent?
if not gainEvent then
    gainEvent = Instance.new("RemoteEvent", remotesFolder)
    gainEvent.Name = "TreadmillGainEvent"
end

local lockedEvent = remotesFolder:FindFirstChild("TreadmillLockedEvent") :: RemoteEvent?
if not lockedEvent then
    lockedEvent = Instance.new("RemoteEvent", remotesFolder)
    lockedEvent.Name = "TreadmillLockedEvent"
end

local function isPlayerAdmin(player: Player): boolean
    if game.CreatorType == Enum.CreatorType.User and game.CreatorId == player.UserId then
        return true
    end
    if player.UserId <= 0 then
        return true
    end
    return false
end

local function matchTreadmillConfig(instanceName: string): TreadmillConfig.TreadmillRequirement
    local treadmillDef = ProgressionConfig.ResolveTreadmill(instanceName)
    if treadmillDef and TreadmillConfig[treadmillDef.Id] then
        return TreadmillConfig[treadmillDef.Id]
    end
    return TreadmillConfig.Treadmill
end

local function getGainPerTick(player: Player, config: TreadmillConfig.TreadmillRequirement): number
    local multipliers = StatsService:GetTrainingMultipliers(player)
    return SpeedMath.CalculateSpeedGain(
        1,
        config.BaseGainPerTick,
        multipliers.PermanentMultiplier,
        multipliers.PetMultiplier,
        multipliers.RebirthMultiplier,
        multipliers.BoostMultiplier
    )
end

function TreadmillService:CanUseTreadmill(player: Player, config: TreadmillConfig.TreadmillRequirement): (boolean, string)
    if not PlayerDataService:IsReady(player) then
        return false, "DATA_NOT_READY"
    end

    if config.IsAdminOnly and not isPlayerAdmin(player) then
        return false, "ADMIN_ONLY"
    end

    local stats = StatsService:GetStats(player)
    local currentRebirths = stats and stats.Rebirths or 0
    if currentRebirths < config.ReqRebirths then
        return false, string.format("REBIRTH_REQUIRED_%d", config.ReqRebirths)
    end

    return true, "OK"
end

function TreadmillService:GetTrainingDebug(player: Player): {[string]: any}
    local runnerInfo = ActiveRunners[player.UserId]
    if not runnerInfo then
        return {
            Active = false,
        }
    end

    local gainPerTick = getGainPerTick(player, runnerInfo.Config)
    return {
        Active = true,
        TreadmillId = runnerInfo.Config.Id,
        TreadmillName = runnerInfo.SourceName,
        GainPerTick = gainPerTick,
        GainPerSecond = gainPerTick / ProgressionConfig.TreadmillTickSeconds,
    }
end

function TreadmillService:StartTraining(player: Player, config: TreadmillConfig.TreadmillRequirement, sourceName: string?)
    local canUse, message = self:CanUseTreadmill(player, config)
    if not canUse then
        local char = player.Character
        if char then
            local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart?
            if hrp then
                hrp.AssemblyLinearVelocity = -hrp.CFrame.LookVector * 30 + Vector3.new(0, 10, 0)
            end
        end
        if lockedEvent then
            lockedEvent:FireClient(player, message)
        end
        return
    end

    ActiveRunners[player.UserId] = {
        Config = config,
        LastTick = os.clock(),
        SourceName = sourceName or config.Id,
    }
end

function TreadmillService:StopTraining(player: Player)
    ActiveRunners[player.UserId] = nil
end

task.spawn(function()
    local lastPassiveTick: {[number]: number} = {}

    while true do
        task.wait(ProgressionConfig.TreadmillTickSeconds)
        local now = os.clock()

        for _, player in ipairs(Players:GetPlayers()) do
            local char = player.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
            local humanoid = char and char:FindFirstChildOfClass("Humanoid")

            if hrp and humanoid then
                local runnerInfo = ActiveRunners[player.UserId]

                if runnerInfo then
                    if (now - runnerInfo.LastTick) >= ProgressionConfig.TreadmillTickSeconds then
                        runnerInfo.LastTick = now

                        local gain = getGainPerTick(player, runnerInfo.Config)
                        StatsService:AddSpeed(player, gain)

                        if gainEvent then
                            gainEvent:FireClient(player, gain, runnerInfo.Config.ThemeColor, runnerInfo.Config.ShoeIcon)
                        end
                    end
                else
                    if PlayerDataService:IsReady(player) then
                        local isMoving = (hrp.AssemblyLinearVelocity.Magnitude > 2.0) or (humanoid.MoveDirection.Magnitude > 0.1)
                        if isMoving then
                            local lastTick = lastPassiveTick[player.UserId] or 0
                            if (now - lastTick) >= ProgressionConfig.PassiveGainStepSeconds then
                                lastPassiveTick[player.UserId] = now
                                StatsService:AddSpeed(player, ProgressionConfig.PassiveGainPerStep)
                            end
                        end
                    end
                end
            else
                ActiveRunners[player.UserId] = nil
                lastPassiveTick[player.UserId] = nil
            end
        end
    end
end)

local function bindTouchPart(part: BasePart, config: TreadmillConfig.TreadmillRequirement, sourceName: string)
    if boundInstances[part] then
        return
    end

    boundInstances[part] = true
    boundTouchParts += 1

    part.Touched:Connect(function(hit)
        local player = Players:GetPlayerFromCharacter(hit.Parent)
        if player then
            TreadmillService:StartTraining(player, config, sourceName)
        end
    end)

    part.TouchEnded:Connect(function(hit)
        local player = Players:GetPlayerFromCharacter(hit.Parent)
        if player then
            TreadmillService:StopTraining(player)
        end
    end)
end

local function bindTreadmillInstance(instance: Instance)
    if boundInstances[instance] then
        return
    end

    local config = matchTreadmillConfig(instance.Name)
    if instance:IsA("Model") then
        boundInstances[instance] = true
        for _, desc in ipairs(instance:GetDescendants()) do
            if desc:IsA("BasePart") and desc.CanCollide then
                bindTouchPart(desc, config, instance.Name)
            end
        end
        return
    end

    if instance:IsA("BasePart") and instance.CanCollide then
        bindTouchPart(instance, config, instance.Name)
    end
end

local function shouldBindTreadmill(instance: Instance): boolean
    if ProgressionConfig.ResolveTreadmillId(instance.Name) ~= nil then
        return true
    end

    if instance.Parent and instance.Parent.Name == "Machines" and instance:IsA("BasePart") then
        return true
    end

    return false
end

for _, obj in ipairs(Workspace:GetDescendants()) do
    if shouldBindTreadmill(obj) then
        bindTreadmillInstance(obj)
    end
end

Workspace.DescendantAdded:Connect(function(obj)
    if shouldBindTreadmill(obj) then
        bindTreadmillInstance(obj)
    end
end)

Players.PlayerRemoving:Connect(function(player)
    ActiveRunners[player.UserId] = nil
end)

if RunService:IsStudio() then
    print(string.format("[TreadmillService] Bound treadmill touch parts=%d", boundTouchParts))
end

return TreadmillService
