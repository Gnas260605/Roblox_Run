--!strict

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local WallConfig = require(ReplicatedStorage.Shared.Config.WallConfig)
local ProgressionConfig = require(ReplicatedStorage.Shared.Config.ProgressionConfig)
local StatsService = require(script.Parent.StatsService)
local PlayerDataService = require(script.Parent.PlayerDataService)

local WallService = {}

local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes") or Instance.new("Folder", ReplicatedStorage)
remotesFolder.Name = "Remotes"

local wallBreakEvent = remotesFolder:FindFirstChild("WallBreakEvent") :: RemoteEvent?
if not wallBreakEvent then
    wallBreakEvent = Instance.new("RemoteEvent", remotesFolder)
    wallBreakEvent.Name = "WallBreakEvent"
end

local wallBlockedEvent = remotesFolder:FindFirstChild("WallBlockedEvent") :: RemoteEvent?
if not wallBlockedEvent then
    wallBlockedEvent = Instance.new("RemoteEvent", remotesFolder)
    wallBlockedEvent.Name = "WallBlockedEvent"
end

local brokenWalls: {[BasePart]: boolean} = {}
local boundWalls: {[BasePart]: boolean} = {}

local function resolveWallDefinition(wallPart: BasePart, explicitWallId: string?): WallConfig.WallDefinition?
    local wallId = explicitWallId
    if wallId == nil or wallId == "" then
        local attrWallId = wallPart:GetAttribute("WallId")
        if typeof(attrWallId) == "string" then
            wallId = attrWallId
        else
            wallId = ProgressionConfig.ResolveWallId(wallPart.Name)
        end
    end

    if typeof(wallId) ~= "string" then
        return nil
    end

    return WallConfig[wallId]
end

function WallService:GetWallStatus(player: Player, wallId: string): {[string]: any}
    local def = WallConfig[wallId]
    local currentSpeed = StatsService:GetSpeed(player)
    if not def then
        return {
            WallId = wallId,
            Exists = false,
        }
    end

    local required = math.max(1, def.RequiredSpeed)
    return {
        WallId = def.Id,
        Exists = true,
        Name = def.Name,
        CurrentSpeed = currentSpeed,
        RequiredSpeed = def.RequiredSpeed,
        Progress = math.clamp(currentSpeed / required, 0, 1),
        Ready = currentSpeed >= def.RequiredSpeed,
    }
end

function WallService:AttemptBreakWall(player: Player, wallPart: BasePart, wallId: string?)
    if not PlayerDataService:IsReady(player) then
        return
    end

    if brokenWalls[wallPart] then
        return
    end

    local def = resolveWallDefinition(wallPart, wallId)
    if not def then
        return
    end

    local currentSpeed = StatsService:GetSpeed(player)

    if currentSpeed >= def.RequiredSpeed then
        brokenWalls[wallPart] = true
        wallPart.CanCollide = false
        wallPart.Transparency = 0.85

        local updateOk = PlayerDataService:Update(player, function(data)
            data.Progression.CompletedWalls[def.Id] = true
            data.Currencies.Coins = math.max(0, data.Currencies.Coins + def.RewardCoins)
            return true
        end)

        if updateOk then
            StatsService:SyncPlayer(player)
        end

        if wallBreakEvent then
            wallBreakEvent:FireClient(player, def.Id, wallPart.Position, def.RequiredSpeed, currentSpeed)
        end

        task.delay(6, function()
            wallPart.Transparency = 0
            wallPart.CanCollide = true
            brokenWalls[wallPart] = nil
        end)
    else
        local char = player.Character
        if char then
            local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart?
            if hrp then
                local offset = hrp.Position - wallPart.Position
                local pushBackDir = if offset.Magnitude > 0 then offset.Unit else Vector3.new(0, 0, 1)
                hrp.AssemblyLinearVelocity = pushBackDir * 40 + Vector3.new(0, 15, 0)
            end
        end

        if wallBlockedEvent then
            wallBlockedEvent:FireClient(player, def.RequiredSpeed, currentSpeed, def.Id, def.Name)
        end
    end
end

local function bindWallPart(part: BasePart)
    if boundWalls[part] then
        return
    end

    boundWalls[part] = true
    part.Touched:Connect(function(hit)
        local char = hit.Parent
        local player = Players:GetPlayerFromCharacter(char)
        if player then
            WallService:AttemptBreakWall(player, part)
        end
    end)
end

for _, obj in ipairs(Workspace:GetDescendants()) do
    if obj:IsA("BasePart") and (string.find(string.lower(obj.Name), "wall") or obj:GetAttribute("WallId") ~= nil) then
        bindWallPart(obj)
    end
end

Workspace.DescendantAdded:Connect(function(obj)
    if obj:IsA("BasePart") and (string.find(string.lower(obj.Name), "wall") or obj:GetAttribute("WallId") ~= nil) then
        bindWallPart(obj)
    end
end)

return WallService
