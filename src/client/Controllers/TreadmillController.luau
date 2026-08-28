--!strict
--[[
    TreadmillController.luau
    Xử lý hiệu ứng Giày Bay (Floating Shoes), số cộng điểm theo Theme màu và thông báo khóa Rebirth
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local SpeedMath = require(ReplicatedStorage.Shared.SpeedMath)

local player = Players.LocalPlayer

local remotesFolder = ReplicatedStorage:WaitForChild("Remotes", 10)
local gainEvent = remotesFolder and remotesFolder:WaitForChild("TreadmillGainEvent", 10) :: RemoteEvent?
local lockedEvent = remotesFolder and remotesFolder:WaitForChild("TreadmillLockedEvent", 10) :: RemoteEvent?

-- 1. HIỆU ỨNG GIÀY BAY LÊN KÈM SỐ THEO THEME MÀU
local function showFloatingShoeGain(amount: number, themeColor: Color3?, shoeAssetId: string?)
    local char = player.Character
    if not char then return end

    local head = char:FindFirstChild("Head") :: BasePart?
    if not head then return end

    local color = themeColor or Color3.fromRGB(0, 220, 255)
    local iconId = (shoeAssetId and shoeAssetId ~= "") and shoeAssetId or "rbxassetid://10734952042"

    local bill = Instance.new("BillboardGui")
    bill.Size = UDim2.new(0, 160, 0, 48)
    bill.StudsOffset = Vector3.new(math.random(-15, 15) * 0.1, 1.2, math.random(-5, 5) * 0.1)
    bill.AlwaysOnTop = true
    bill.Parent = head

    local container = Instance.new("Frame", bill)
    container.Size = UDim2.new(1, 0, 1, 0)
    container.BackgroundTransparency = 1

    -- Icon Chiếc Giày Thể Thao Bay Lên
    local shoeImg = Instance.new("ImageLabel", container)
    shoeImg.Name = "ShoeIcon"
    shoeImg.Size = UDim2.new(0, 32, 0, 32)
    shoeImg.Position = UDim2.new(0, 0, 0.5, -16)
    shoeImg.BackgroundTransparency = 1
    shoeImg.Image = iconId
    shoeImg.ScaleType = Enum.ScaleType.Fit

    -- Chữ Số Cộng Điểm (VD: +9 SPEED / +100T SPEED)
    local txt = Instance.new("TextLabel", container)
    txt.Size = UDim2.new(1, -36, 1, 0)
    txt.Position = UDim2.new(0, 36, 0, 0)
    txt.BackgroundTransparency = 1
    txt.Font = Enum.Font.FredokaOne
    txt.TextSize = 22
    txt.TextColor3 = color
    txt.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    txt.TextStrokeTransparency = 0
    txt.TextXAlignment = Enum.TextXAlignment.Left
    txt.Text = "+" .. SpeedMath.FormatCompact(amount) .. " SPEED"

    -- Hiệu ứng Giày và Chữ bay vút lên trời và mờ dần
    local targetOffset = bill.StudsOffset + Vector3.new(0, 3.5, 0)
    local tweenMove = TweenService:Create(bill, TweenInfo.new(0.9, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        StudsOffset = targetOffset
    })
    local tweenFadeText = TweenService:Create(txt, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        TextTransparency = 1,
        TextStrokeTransparency = 1,
    })
    local tweenFadeShoe = TweenService:Create(shoeImg, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        ImageTransparency = 1,
    })

    tweenMove:Play()
    tweenFadeText:Play()
    tweenFadeShoe:Play()

    task.delay(0.95, function()
        bill:Destroy()
    end)
end

-- 2. HIỆN POP-UP KHI CHƯA ĐỦ REBIRTH / KHÔNG PHẢI ADMIN
local function showLockedNotice(message: string)
    local playerGui = player:FindFirstChild("PlayerGui")
    if not playerGui then return end
    local screenGui = playerGui:FindFirstChild("ScreenGui") or playerGui:FindFirstChild("MainUI")
    if not screenGui then return end

    local oldNotice = screenGui:FindFirstChild("TreadmillLockedNotice")
    if oldNotice then oldNotice:Destroy() end

    local notice = Instance.new("TextLabel")
    notice.Name = "TreadmillLockedNotice"
    notice.Size = UDim2.new(0, 420, 0, 56)
    notice.Position = UDim2.new(0.5, -210, 0.28, 0)
    notice.BackgroundColor3 = Color3.fromRGB(231, 76, 60)
    notice.Font = Enum.Font.FredokaOne
    notice.TextSize = 20
    notice.TextColor3 = Color3.fromRGB(255, 255, 255)
    notice.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    notice.TextStrokeTransparency = 0
    notice.Text = message
    notice.Parent = screenGui

    local corner = Instance.new("UICorner", notice)
    corner.CornerRadius = UDim.new(0, 8)
    local stroke = Instance.new("UIStroke", notice)
    stroke.Thickness = 3.5
    stroke.Color = Color3.fromRGB(0, 0, 0)

    task.delay(2.5, function()
        if notice.Parent then
            local tween = TweenService:Create(notice, TweenInfo.new(0.4), { TextTransparency = 1, BackgroundTransparency = 1 })
            tween:Play()
            task.wait(0.4)
            notice:Destroy()
        end
    end)
end

if gainEvent then
    gainEvent.OnClientEvent:Connect(function(amount: number, themeColor: Color3?, shoeAssetId: string?)
        showFloatingShoeGain(amount, themeColor, shoeAssetId)
    end)
end

if lockedEvent then
    lockedEvent.OnClientEvent:Connect(function(message: string)
        showLockedNotice(message)
    end)
end

print("👟 [Client] TreadmillController: Hiệu ứng Giày Bay & Thông báo Rebirth đã kích hoạt!")

return {}
