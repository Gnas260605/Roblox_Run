--!strict
--[[
    WallController.luau
    Xu ly feedback khi va cham wall progression.
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local SpeedMath = require(ReplicatedStorage.Shared.SpeedMath)

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera

local remotesFolder = ReplicatedStorage:WaitForChild("Remotes", 10)
local wallBreakEvent = remotesFolder and remotesFolder:WaitForChild("WallBreakEvent", 10) :: RemoteEvent?
local wallBlockedEvent = remotesFolder and remotesFolder:WaitForChild("WallBlockedEvent", 10) :: RemoteEvent?

local function shakeCamera(intensity: number)
    task.spawn(function()
        for _ = 1, 6 do
            if camera then
                camera.CFrame = camera.CFrame * CFrame.Angles(
                    math.rad(math.random(-10, 10) * intensity),
                    math.rad(math.random(-10, 10) * intensity),
                    0
                )
            end
            task.wait(0.03)
        end
    end)
end

local function showBlockedNotice(reqSpeed: number, currentSpeed: number, wallName: string?)
    local playerGui = player:FindFirstChild("PlayerGui")
    if not playerGui then
        return
    end

    local screenGui = playerGui:FindFirstChild("ScreenGui") or playerGui:FindFirstChild("MainUI")
    if not screenGui then
        return
    end

    local oldNotice = screenGui:FindFirstChild("WallBlockedNotice")
    if oldNotice then
        oldNotice:Destroy()
    end

    local notice = Instance.new("TextLabel")
    notice.Name = "WallBlockedNotice"
    notice.Size = UDim2.new(0, 380, 0, 64)
    notice.Position = UDim2.new(0.5, -190, 0.35, 0)
    notice.BackgroundColor3 = Color3.fromRGB(255, 36, 48)
    notice.Font = Enum.Font.FredokaOne
    notice.TextSize = 20
    notice.TextColor3 = Color3.fromRGB(255, 255, 255)
    notice.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    notice.TextStrokeTransparency = 0
    notice.TextWrapped = true
    notice.Text = string.format(
        "%s\nNeed %s Speed | Current %s",
        wallName or "WALL LOCKED",
        SpeedMath.FormatWithCommas(reqSpeed),
        SpeedMath.FormatWithCommas(currentSpeed)
    )
    notice.Parent = screenGui

    local corner = Instance.new("UICorner", notice)
    corner.CornerRadius = UDim.new(0, 8)
    local stroke = Instance.new("UIStroke", notice)
    stroke.Thickness = 3
    stroke.Color = Color3.fromRGB(0, 0, 0)

    task.delay(2.0, function()
        if notice.Parent then
            local tween = TweenService:Create(notice, TweenInfo.new(0.4), {
                TextTransparency = 1,
                BackgroundTransparency = 1,
            })
            tween:Play()
            task.wait(0.4)
            notice:Destroy()
        end
    end)
end

if wallBreakEvent then
    wallBreakEvent.OnClientEvent:Connect(function()
        shakeCamera(0.3)
    end)
end

if wallBlockedEvent then
    wallBlockedEvent.OnClientEvent:Connect(function(reqSpeed: number, currentSpeed: number, _wallId: string?, wallName: string?)
        showBlockedNotice(reqSpeed, currentSpeed, wallName)
    end)
end

print("[Client] WallController ready")

return {}
