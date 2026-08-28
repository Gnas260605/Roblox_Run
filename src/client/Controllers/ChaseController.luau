--!strict
--[[
    ChaseController.luau
    Giao diện và hiệu ứng kịch tính khi Guardian Chase bắt đầu
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer

local remotesFolder = ReplicatedStorage:WaitForChild("Remotes", 10)
local chaseStartEvent = remotesFolder and remotesFolder:WaitForChild("ChaseStartedEvent", 10) :: RemoteEvent?
local chaseEndEvent = remotesFolder and remotesFolder:WaitForChild("ChaseEndedEvent", 10) :: RemoteEvent?

local chaseUI: Frame? = nil
local isChasing = false

local function showChaseBanner(guardianName: string, duration: number)
    local playerGui = player:FindFirstChild("PlayerGui")
    if not playerGui then return end
    local screenGui = playerGui:FindFirstChild("ScreenGui") or playerGui:FindFirstChild("MainUI")
    if not screenGui then return end

    if chaseUI then chaseUI:Destroy() end

    -- Màn hình cảnh báo Chase
    local frame = Instance.new("Frame")
    frame.Name = "ChaseAlertFrame"
    frame.Size = UDim2.new(0, 420, 0, 80)
    frame.Position = UDim2.new(0.5, -210, 0.08, 0)
    frame.BackgroundColor3 = Color3.fromRGB(231, 76, 60)
    frame.Parent = screenGui

    local corner = Instance.new("UICorner", frame)
    corner.CornerRadius = UDim.new(0, 10)
    local stroke = Instance.new("UIStroke", frame)
    stroke.Thickness = 3.5
    stroke.Color = Color3.fromRGB(0, 0, 0)

    local title = Instance.new("TextLabel", frame)
    title.Size = UDim2.new(1, 0, 0, 40)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.FredokaOne
    title.TextSize = 28
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    title.TextStrokeTransparency = 0
    title.Text = "🚨 RUN! " .. string.upper(guardianName) .. " IS CHASING YOU!"

    local timerBarBg = Instance.new("Frame", frame)
    timerBarBg.Size = UDim2.new(1, -20, 0, 14)
    timerBarBg.Position = UDim2.new(0, 10, 1, -24)
    timerBarBg.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
    local bc = Instance.new("UICorner", timerBarBg)
    bc.CornerRadius = UDim.new(0, 7)

    local timerFill = Instance.new("Frame", timerBarBg)
    timerFill.Size = UDim2.new(1, 0, 1, 0)
    timerFill.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
    local fc = Instance.new("UICorner", timerFill)
    fc.CornerRadius = UDim.new(0, 7)

    chaseUI = frame
    isChasing = true

    -- Tween thanh thời gian rút dần về 0
    local tween = TweenService:Create(timerFill, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
        Size = UDim2.new(0, 0, 1, 0)
    })
    tween:Play()
end

local function hideChaseBanner(success: boolean)
    isChasing = false
    if chaseUI then
        local title = chaseUI:FindFirstChildOfClass("TextLabel")
        if title then
            if success then
                chaseUI.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
                title.Text = "🎉 YOU ESCAPED SAFELY!"
            else
                chaseUI.BackgroundColor3 = Color3.fromRGB(150, 40, 40)
                title.Text = "💀 CAUGHT BY GUARDIAN!"
            end
        end

        task.delay(2.0, function()
            if chaseUI then
                chaseUI:Destroy()
                chaseUI = nil
            end
        end)
    end
end

if chaseStartEvent then
    chaseStartEvent.OnClientEvent:Connect(function(guardianName: string, duration: number)
        showChaseBanner(guardianName, duration)
    end)
end

if chaseEndEvent then
    chaseEndEvent.OnClientEvent:Connect(function(success: boolean)
        hideChaseBanner(success)
    end)
end

print("👹 [Client] ChaseController đã kích hoạt!")

return {}
