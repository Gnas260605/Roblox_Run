--!strict
--[[
    IndexController.luau
    Client Script tự động nạp dữ liệu từ IndexConfig lên IndexFrame
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local IndexConfig = require(ReplicatedStorage.Shared.IndexConfig)

local screenGui = script:FindFirstAncestorOfClass("ScreenGui")
if not screenGui then return end

local indexFrame = screenGui:FindFirstChild("IndexFrame", true)
if not indexFrame then return end

local sidebar = indexFrame:FindFirstChild("SidebarZone", true)
local petGrid = indexFrame:FindFirstChild("PetGrid", true)
local detailPanel = indexFrame:FindFirstChild("PetDetailPanel", true)
local footer = indexFrame:FindFirstChild("FooterProgress", true)

local currentZoneIndex = 1
local currentPetSelected = nil

-- Cập nhật chi tiết Pet bên cột phải
local function updateDetail(pet, zoneName)
    if not detailPanel or not pet then return end
    currentPetSelected = pet

    local bigImg = detailPanel:FindFirstChild("BigPetImage", true) :: ImageLabel?
    if bigImg then
        bigImg.Image = (pet.Unlocked and pet.Image ~= "") and pet.Image or "rbxassetid://10709791437"
    end

    local dName = detailPanel:FindFirstChild("DetailName", true) :: TextLabel?
    if dName then dName.Text = pet.Name end

    local dRarity = detailPanel:FindFirstChild("DetailRarity", true) :: TextLabel?
    if dRarity then
        dRarity.Text = pet.Rarity
        dRarity.TextColor3 = IndexConfig.RarityColors[pet.Rarity] or Color3.fromRGB(255, 255, 255)
    end

    local speedRow = detailPanel:FindFirstChild("Row_SpeedBonus", true)
    if speedRow then
        local v = speedRow:FindFirstChild("ValText") :: TextLabel?
        if v then v.Text = pet.Bonus end
    end

    local foundRow = detailPanel:FindFirstChild("Row_FoundIn", true)
    if foundRow then
        local v = foundRow:FindFirstChild("ValText") :: TextLabel?
        if v then v.Text = zoneName .. " Zone" end
    end

    local guardianRow = detailPanel:FindFirstChild("Row_Guardian", true)
    if guardianRow then
        local v = guardianRow:FindFirstChild("ValText") :: TextLabel?
        if v then v.Text = pet.Guardian or "None" end
    end

    local statusRow = detailPanel:FindFirstChild("Row_Status", true)
    if statusRow then
        local v = statusRow:FindFirstChild("ValText") :: TextLabel?
        if v then
            v.Text = pet.Unlocked and "✔ Collected" or "❌ Not Collected"
            v.TextColor3 = pet.Unlocked and Color3.fromRGB(46, 204, 113) or Color3.fromRGB(231, 76, 60)
        end
    end
end

-- Render danh sách Pet của Zone đang chọn
local function renderZone(zoneIndex: number)
    currentZoneIndex = zoneIndex
    local zone = IndexConfig.Zones[zoneIndex]
    if not zone or not petGrid then return end

    -- Xóa các card cũ
    for _, child in ipairs(petGrid:GetChildren()) do
        if child:IsA("GuiButton") or child:IsA("Frame") then
            child:Destroy()
        end
    end

    local unlockedCount = 0
    local totalPets = #zone.Pets

    for i, pet in ipairs(zone.Pets) do
        if pet.Unlocked then unlockedCount += 1 end

        local card = Instance.new("TextButton")
        card.Name = "Card_" .. pet.Id
        card.BackgroundColor3 = Color3.fromRGB(42, 42, 58)
        card.Text = ""
        card.AutoButtonColor = false
        card.Parent = petGrid

        local c = Instance.new("UICorner", card)
        c.CornerRadius = UDim.new(0, 6)

        local rColor = IndexConfig.RarityColors[pet.Rarity] or Color3.fromRGB(176, 176, 176)
        local stroke = Instance.new("UIStroke", card)
        stroke.Color = (i == 1) and Color3.fromRGB(0, 182, 255) or rColor
        stroke.Thickness = 2.5
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

        local pImg = Instance.new("ImageLabel", card)
        pImg.Name = "PetImage"
        pImg.Size = UDim2.new(1, -12, 0, 52)
        pImg.Position = UDim2.new(0, 6, 0, 4)
        pImg.BackgroundTransparency = 1
        pImg.Image = (pet.Unlocked and pet.Image ~= "") and pet.Image or ""
        pImg.ScaleType = Enum.ScaleType.Fit

        if not pet.Unlocked then
            local qLbl = Instance.new("TextLabel", pImg)
            qLbl.Size = UDim2.new(1, 0, 1, 0)
            qLbl.BackgroundTransparency = 1
            qLbl.Font = Enum.Font.FredokaOne
            qLbl.TextSize = 28
            qLbl.TextColor3 = Color3.fromRGB(100, 100, 120)
            qLbl.Text = "?"
        else
            local check = Instance.new("TextLabel", card)
            check.Size = UDim2.new(0, 16, 0, 16)
            check.Position = UDim2.new(1, -18, 0, 2)
            check.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
            check.Font = Enum.Font.FredokaOne
            check.TextSize = 11
            check.TextColor3 = Color3.fromRGB(255, 255, 255)
            check.Text = "✔"
            local cc = Instance.new("UICorner", check)
            cc.CornerRadius = UDim.new(0, 8)
        end

        local nLbl = Instance.new("TextLabel", card)
        nLbl.Size = UDim2.new(1, 0, 0, 16)
        nLbl.Position = UDim2.new(0, 0, 1, -32)
        nLbl.BackgroundTransparency = 1
        nLbl.Font = Enum.Font.GothamBlack
        nLbl.TextSize = 10
        nLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
        nLbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        nLbl.TextStrokeTransparency = 0
        nLbl.Text = pet.Name

        local rLbl = Instance.new("TextLabel", card)
        rLbl.Size = UDim2.new(1, 0, 0, 14)
        rLbl.Position = UDim2.new(0, 0, 1, -16)
        rLbl.BackgroundTransparency = 1
        rLbl.Font = Enum.Font.GothamBold
        rLbl.TextSize = 9
        rLbl.TextColor3 = rColor
        rLbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        rLbl.TextStrokeTransparency = 0
        rLbl.Text = pet.Rarity

        -- Click để xem chi tiết bên phải
        card.MouseButton1Click:Connect(function()
            updateDetail(pet, zone.Name)
        end)
    end

    -- Chọn mặc định pet đầu tiên
    if zone.Pets[1] then
        updateDetail(zone.Pets[1], zone.Name)
    end

    -- Cập nhật Footer
    if footer then
        local fTitle = footer:FindFirstChild("ZoneTitle", true) :: TextLabel?
        if fTitle then fTitle.Text = zone.Name .. " INDEX" end

        local fCount = footer:FindFirstChild("PetCount", true) :: TextLabel?
        if fCount then fCount.Text = string.format("%d / %d PETS", unlockedCount, math.max(totalPets, 1)) end

        local percent = (totalPets > 0) and math.floor((unlockedCount / totalPets) * 100) or 0
        local barFill = footer:FindFirstChild("BarFill", true) :: GuiObject?
        if barFill then barFill.Size = UDim2.new(percent / 100, 0, 1, 0) end

        local barTxt = footer:FindFirstChild("BarText", true) :: TextLabel?
        if barTxt then barTxt.Text = percent .. "%" end

        local rCoin = footer:FindFirstChild("RewardCoinText", true) :: TextLabel?
        if rCoin then rCoin.Text = zone.RewardCash end

        local rSpeed = footer:FindFirstChild("RewardSpeedText", true) :: TextLabel?
        if rSpeed then rSpeed.Text = zone.RewardSpeed end
    end
end

-- Render Sidebar Zones
if sidebar then
    for i, zone in ipairs(IndexConfig.Zones) do
        local zBtn = sidebar:FindFirstChild("Zone_" .. zone.Id, true) :: TextButton?
        if zBtn then
            zBtn.MouseButton1Click:Connect(function()
                -- Đổi màu active
                for _, other in ipairs(sidebar:GetChildren()) do
                    if other:IsA("TextButton") then
                        other.BackgroundColor3 = Color3.fromRGB(42, 42, 58)
                    end
                end
                zBtn.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
                renderZone(i)
            end)
        end
    end
end

-- Render zone 1 đầu tiên
renderZone(1)

print("📖 [IndexController] Đã nạp thành công dữ liệu IndexConfig cho Admin!")
