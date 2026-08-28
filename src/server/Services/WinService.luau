--!strict

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local StatsService = require(script.Parent.StatsService)
local PlayerDataService = require(script.Parent.PlayerDataService)

local WinService = {}

local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes") or Instance.new("Folder", ReplicatedStorage)
remotesFolder.Name = "Remotes"

local winEvent = remotesFolder:FindFirstChild("PlayerWinEvent") :: RemoteEvent?
if not winEvent then
    winEvent = Instance.new("RemoteEvent", remotesFolder)
    winEvent.Name = "PlayerWinEvent"
end

local winDebounce: { [number]: boolean } = {}

function WinService:OnPlayerWin(player: Player)
    if not PlayerDataService:IsReady(player) then
        return
    end

    if winDebounce[player.UserId] then
        return
    end
    winDebounce[player.UserId] = true

    StatsService:AddWins(player, 1)
    StatsService:AddCoins(player, 1000)

    if winEvent then
        winEvent:FireClient(player)
    end

    task.delay(1.5, function()
        local char = player.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            local spawnLoc = Workspace:FindFirstChildOfClass("SpawnLocation")
            if spawnLoc then
                char.HumanoidRootPart.CFrame = spawnLoc.CFrame + Vector3.new(0, 3, 0)
            end
        end

        task.wait(1.5)
        winDebounce[player.UserId] = nil
    end)
end

local function bindWinPortal(part: BasePart)
    part.Touched:Connect(function(hit)
        local char = hit.Parent
        local player = Players:GetPlayerFromCharacter(char)
        if player then
            WinService:OnPlayerWin(player)
        end
    end)
end

for _, obj in ipairs(Workspace:GetDescendants()) do
    if obj:IsA("BasePart") and (string.find(string.lower(obj.Name), "winportal") or string.find(string.lower(obj.Name), "trophy")) then
        bindWinPortal(obj)
    end
end

Workspace.DescendantAdded:Connect(function(obj)
    if obj:IsA("BasePart") and (string.find(string.lower(obj.Name), "winportal") or string.find(string.lower(obj.Name), "trophy")) then
        bindWinPortal(obj)
    end
end)

Players.PlayerRemoving:Connect(function(player)
    winDebounce[player.UserId] = nil
end)

return WinService
