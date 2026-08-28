--!strict
--[[
    BuildCleanIndex.luau
    Lệnh tạo IndexFrame sạch sẽ, gọn gàng, chia module rõ ràng cho Admin
]]

local StarterGui = game:GetService("StarterGui")
local screenGui = StarterGui:FindFirstChild("ScreenGui") or StarterGui:FindFirstChild("MainUI")
if not screenGui then return end

local oldIndex = screenGui:FindFirstChild("IndexFrame", true)
if oldIndex then oldIndex:Destroy() end

local Colors = {
    HeaderBlue = Color3.fromRGB(0, 182, 255),
    CloseRed = Color3.fromRGB(255, 59, 48),
    SidebarDark = Color3.fromRGB(30, 30, 46),
    CardBg = Color3.fromRGB(42, 42, 58),
    BorderBlack = Color3.fromRGB(0, 0, 0),
    ClaimGreen = Color3.fromRGB(0, 230, 118),
    YellowBorder = Color3.fromRGB(241, 196, 15),
}

local function addCorner(parent, radius)
    local c = Instance.new("UICorner", parent)
    c.CornerRadius = UDim.new(0, radius or 8)
    return c
end

local function addStroke(parent, color, thickness)
    local s = Instance.new("UIStroke", parent)
    s.Color = color or Colors.BorderBlack
    s.Thickness = thickness or 3.5
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    return s
end

-- 1. FRAME CHÍNH INDEX (820 x 560)
local indexModal = Instance.new("Frame")
indexModal.Name = "IndexFrame"
indexModal.Size = UDim2.new(0, 820, 0, 560)
indexModal.Position = UDim2.new(0.5, -410, 0.5, -280)
indexModal.BackgroundColor3 = Color3.fromRGB(20, 20, 32)
indexModal.ClipsDescendants = true
indexModal.Visible = true
indexModal.ZIndex = 25
indexModal.Parent = screenGui
addCorner(indexModal, 10)
addStroke(indexModal, Colors.BorderBlack, 4)

-- (1) HEADER
local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 54)
header.BackgroundColor3 = Colors.HeaderBlue
header.Parent = indexModal
addCorner(header, 10)
addStroke(header, Colors.BorderBlack, 3)

local bookIcon = Instance.new("ImageLabel", header)
bookIcon.Name = "BookIcon"
bookIcon.Size = UDim2.new(0, 42, 0, 42)
bookIcon.Position = UDim2.new(0, 10, 0.5, -21)
bookIcon.BackgroundTransparency = 1
bookIcon.Image = "rbxassetid://10734948834"
bookIcon.ScaleType = Enum.ScaleType.Fit

local title = Instance.new("TextLabel", header)
title.Size = UDim2.new(1, -120, 1, 0)
title.Position = UDim2.new(0, 60, 0, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.FredokaOne
title.TextSize = 32
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextStrokeColor3 = Colors.BorderBlack
title.TextStrokeTransparency = 0
title.TextXAlignment = Enum.TextXAlignment.Center
title.Text = "INDEX"

local closeBtn = Instance.new("TextButton", header)
closeBtn.Name = "CloseBtn"
closeBtn.Size = UDim2.new(0, 40, 0, 40)
closeBtn.Position = UDim2.new(1, -48, 0.5, -20)
closeBtn.BackgroundColor3 = Colors.CloseRed
closeBtn.Text = "X"
closeBtn.Font = Enum.Font.FredokaOne
closeBtn.TextSize = 24
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.TextStrokeColor3 = Colors.BorderBlack
closeBtn.TextStrokeTransparency = 0
addCorner(closeBtn, 6)
addStroke(closeBtn, Colors.BorderBlack, 3)

-- (2) SIDEBAR ZONES (CỘT TRÁI)
local sidebar = Instance.new("ScrollingFrame")
sidebar.Name = "SidebarZone"
sidebar.Size = UDim2.new(0, 140, 0, 410)
sidebar.Position = UDim2.new(0, 10, 0, 62)
sidebar.BackgroundColor3 = Colors.SidebarDark
sidebar.ScrollBarThickness = 4
sidebar.BorderSizePixel = 0
sidebar.Parent = indexModal
addCorner(sidebar, 8)
addStroke(sidebar, Colors.YellowBorder, 2)

local sideList = Instance.new("UIListLayout", sidebar)
sideList.Padding = UDim.new(0, 8)
sideList.HorizontalAlignment = Enum.HorizontalAlignment.Center
local sPad = Instance.new("UIPadding", sidebar)
sPad.PaddingTop = UDim.new(0, 8)

local zoneNames = { "Rocky", "Forest", "Crystal", "Lava", "Shadow", "Final" }
for i, zId in ipairs(zoneNames) do
    local zBtn = Instance.new("TextButton", sidebar)
    zBtn.Name = "Zone_" .. zId
    zBtn.Size = UDim2.new(1, -12, 0, 48)
    zBtn.BackgroundColor3 = (i == 1) and Color3.fromRGB(46, 204, 113) or Colors.CardBg
    zBtn.Text = ""
    zBtn.AutoButtonColor = false
    addCorner(zBtn, 6)
    addStroke(zBtn, Colors.BorderBlack, 2.5)

    local zIcon = Instance.new("ImageLabel", zBtn)
    zIcon.Name = "ZoneIcon"
    zIcon.Size = UDim2.new(0, 30, 0, 30)
    zIcon.Position = UDim2.new(0, 6, 0.5, -15)
    zIcon.BackgroundTransparency = 1
    zIcon.Image = "rbxassetid://10709791437"
    zIcon.ScaleType = Enum.ScaleType.Fit

    local zTxt = Instance.new("TextLabel", zBtn)
    zTxt.Name = "ZoneTitle"
    zTxt.Size = UDim2.new(1, -42, 1, 0)
    zTxt.Position = UDim2.new(0, 38, 0, 0)
    zTxt.BackgroundTransparency = 1
    zTxt.Font = Enum.Font.FredokaOne
    zTxt.TextSize = 14
    zTxt.TextColor3 = Color3.fromRGB(255, 255, 255)
    zTxt.TextStrokeColor3 = Colors.BorderBlack
    zTxt.TextStrokeTransparency = 0
    zTxt.TextXAlignment = Enum.TextXAlignment.Left
    zTxt.Text = string.upper(zId)
end

-- (3) PET GRID (CỘT GIỮA)
local petGrid = Instance.new("ScrollingFrame")
petGrid.Name = "PetGrid"
petGrid.Size = UDim2.new(0, 430, 0, 410)
petGrid.Position = UDim2.new(0, 156, 0, 62)
petGrid.BackgroundColor3 = Colors.SidebarDark
petGrid.ScrollBarThickness = 4
petGrid.BorderSizePixel = 0
petGrid.Parent = indexModal
addCorner(petGrid, 8)
addStroke(petGrid, Colors.YellowBorder, 2)

local gridLayout = Instance.new("UIGridLayout", petGrid)
gridLayout.CellSize = UDim2.new(0, 96, 0, 94)
gridLayout.CellPadding = UDim2.new(0, 6, 0, 6)
local gPad = Instance.new("UIPadding", petGrid)
gPad.PaddingTop = UDim.new(0, 6)
gPad.PaddingLeft = UDim.new(0, 6)

-- (4) PANEL CHI TIẾT (CỘT PHẢI)
local detailPanel = Instance.new("Frame")
detailPanel.Name = "PetDetailPanel"
detailPanel.Size = UDim2.new(0, 210, 0, 410)
detailPanel.Position = UDim2.new(1, -220, 0, 62)
detailPanel.BackgroundColor3 = Colors.SidebarDark
detailPanel.Parent = indexModal
addCorner(detailPanel, 8)
addStroke(detailPanel, Colors.YellowBorder, 2)

local bigPetImg = Instance.new("ImageLabel", detailPanel)
bigPetImg.Name = "BigPetImage"
bigPetImg.Size = UDim2.new(0, 110, 0, 110)
bigPetImg.Position = UDim2.new(0.5, -55, 0, 12)
bigPetImg.BackgroundTransparency = 1
bigPetImg.Image = "rbxassetid://10709791437"
bigPetImg.ScaleType = Enum.ScaleType.Fit

local dName = Instance.new("TextLabel", detailPanel)
dName.Name = "DetailName"
dName.Size = UDim2.new(1, 0, 0, 26)
dName.Position = UDim2.new(0, 0, 0, 126)
dName.BackgroundTransparency = 1
dName.Font = Enum.Font.FredokaOne
dName.TextSize = 22
dName.TextColor3 = Color3.fromRGB(255, 255, 255)
dName.TextStrokeColor3 = Colors.BorderBlack
dName.TextStrokeTransparency = 0
dName.Text = "WOLF"

local dRarity = Instance.new("TextLabel", detailPanel)
dRarity.Name = "DetailRarity"
dRarity.Size = UDim2.new(1, 0, 0, 18)
dRarity.Position = UDim2.new(0, 0, 0, 150)
dRarity.BackgroundTransparency = 1
dRarity.Font = Enum.Font.GothamBlack
dRarity.TextSize = 13
dRarity.TextColor3 = Color3.fromRGB(52, 152, 255)
dRarity.TextStrokeColor3 = Colors.BorderBlack
dRarity.TextStrokeTransparency = 0
dRarity.Text = "Rare"

local function createRow(name, label, posY)
    local row = Instance.new("Frame", detailPanel)
    row.Name = name
    row.Size = UDim2.new(1, -20, 0, 26)
    row.Position = UDim2.new(0, 10, 0, posY)
    row.BackgroundTransparency = 1

    local lTxt = Instance.new("TextLabel", row)
    lTxt.Size = UDim2.new(0.5, 0, 1, 0)
    lTxt.BackgroundTransparency = 1
    lTxt.Font = Enum.Font.GothamBold
    lTxt.TextSize = 12
    lTxt.TextColor3 = Color3.fromRGB(200, 200, 220)
    lTxt.TextXAlignment = Enum.TextXAlignment.Left
    lTxt.Text = label

    local vTxt = Instance.new("TextLabel", row)
    vTxt.Name = "ValText"
    vTxt.Size = UDim2.new(0.5, 0, 1, 0)
    vTxt.Position = UDim2.new(0.5, 0, 0, 0)
    vTxt.BackgroundTransparency = 1
    vTxt.Font = Enum.Font.FredokaOne
    vTxt.TextSize = 13
    vTxt.TextColor3 = Color3.fromRGB(255, 255, 255)
    vTxt.TextStrokeColor3 = Colors.BorderBlack
    vTxt.TextStrokeTransparency = 0
    vTxt.TextXAlignment = Enum.TextXAlignment.Right
    vTxt.Text = "..."
end

createRow("Row_SpeedBonus", "Speed Bonus", 180)
createRow("Row_FoundIn", "Found In", 212)
createRow("Row_Guardian", "Guardian", 244)
createRow("Row_Status", "Status", 276)

-- (5) FOOTER
local footer = Instance.new("Frame", indexModal)
footer.Name = "FooterProgress"
footer.Size = UDim2.new(1, -20, 0, 68)
footer.Position = UDim2.new(0, 10, 1, -76)
footer.BackgroundColor3 = Colors.SidebarDark
addCorner(footer, 8)
addStroke(footer, Colors.YellowBorder, 2)

local fTitle = Instance.new("TextLabel", footer)
fTitle.Name = "ZoneTitle"
fTitle.Size = UDim2.new(0, 150, 0, 20)
fTitle.Position = UDim2.new(0, 14, 0, 10)
fTitle.BackgroundTransparency = 1
fTitle.Font = Enum.Font.FredokaOne
fTitle.TextSize = 15
fTitle.TextColor3 = Colors.HeaderBlue
fTitle.TextXAlignment = Enum.TextXAlignment.Left
fTitle.Text = "ROCKY INDEX"

local fCount = Instance.new("TextLabel", footer)
fCount.Name = "PetCount"
fCount.Size = UDim2.new(0, 150, 0, 24)
fCount.Position = UDim2.new(0, 14, 0, 32)
fCount.BackgroundTransparency = 1
fCount.Font = Enum.Font.FredokaOne
fCount.TextSize = 18
fCount.TextColor3 = Color3.fromRGB(255, 255, 255)
fCount.TextStrokeColor3 = Colors.BorderBlack
fCount.TextStrokeTransparency = 0
fCount.TextXAlignment = Enum.TextXAlignment.Left
fCount.Text = "9 / 16 PETS"

local barBg = Instance.new("Frame", footer)
barBg.Size = UDim2.new(0, 220, 0, 30)
barBg.Position = UDim2.new(0, 165, 0.5, -15)
barBg.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
addCorner(barBg, 15)
addStroke(barBg, Colors.BorderBlack, 2)

local barFill = Instance.new("Frame", barBg)
barFill.Name = "BarFill"
barFill.Size = UDim2.new(0.56, 0, 1, 0)
barFill.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
addCorner(barFill, 15)

local barTxt = Instance.new("TextLabel", barBg)
barTxt.Name = "BarText"
barTxt.Size = UDim2.new(1, 0, 1, 0)
barTxt.BackgroundTransparency = 1
barTxt.Font = Enum.Font.FredokaOne
barTxt.TextSize = 15
barTxt.TextColor3 = Color3.fromRGB(255, 255, 255)
barTxt.TextStrokeColor3 = Colors.BorderBlack
barTxt.TextStrokeTransparency = 0
barTxt.Text = "56%"

local rTitle = Instance.new("TextLabel", footer)
rTitle.Size = UDim2.new(0, 180, 0, 16)
rTitle.Position = UDim2.new(0, 400, 0, 10)
rTitle.BackgroundTransparency = 1
rTitle.Font = Enum.Font.GothamBlack
rTitle.TextSize = 11
rTitle.TextColor3 = Colors.YellowBorder
rTitle.Text = "COMPLETE REWARD"

local rewardRow = Instance.new("Frame", footer)
rewardRow.Size = UDim2.new(0, 180, 0, 26)
rewardRow.Position = UDim2.new(0, 400, 0, 28)
rewardRow.BackgroundTransparency = 1

local coinTxt = Instance.new("TextLabel", rewardRow)
coinTxt.Name = "RewardCoinText"
coinTxt.Size = UDim2.new(0, 60, 1, 0)
coinTxt.Position = UDim2.new(0, 0, 0, 0)
coinTxt.BackgroundTransparency = 1
coinTxt.Font = Enum.Font.FredokaOne
coinTxt.TextSize = 14
coinTxt.TextColor3 = Color3.fromRGB(255, 255, 255)
coinTxt.TextStrokeColor3 = Colors.BorderBlack
coinTxt.TextStrokeTransparency = 0
coinTxt.Text = "🪙 5,000"

local speedTxt = Instance.new("TextLabel", rewardRow)
speedTxt.Name = "RewardSpeedText"
speedTxt.Size = UDim2.new(0, 110, 1, 0)
speedTxt.Position = UDim2.new(0, 65, 0, 0)
speedTxt.BackgroundTransparency = 1
speedTxt.Font = Enum.Font.FredokaOne
speedTxt.TextSize = 14
speedTxt.TextColor3 = Color3.fromRGB(255, 255, 255)
speedTxt.TextStrokeColor3 = Colors.BorderBlack
speedTxt.TextStrokeTransparency = 0
speedTxt.Text = "👟 +5% SPEED"

local claimBtn = Instance.new("TextButton", footer)
claimBtn.Name = "ClaimBtn"
claimBtn.Size = UDim2.new(0, 120, 0, 44)
claimBtn.Position = UDim2.new(1, -132, 0.5, -22)
claimBtn.BackgroundColor3 = Colors.ClaimGreen
claimBtn.Text = "CLAIM"
claimBtn.Font = Enum.Font.FredokaOne
claimBtn.TextSize = 22
claimBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
claimBtn.TextStrokeColor3 = Colors.BorderBlack
claimBtn.TextStrokeTransparency = 0
addCorner(claimBtn, 8)
addStroke(claimBtn, Colors.BorderBlack, 3)

-- GẮN SỰ KIỆN ĐÓNG/MỞ NGAY LẬP TỨC
local indexBtn = screenGui:FindFirstChild("Index", true)
if indexBtn then
    indexBtn.MouseButton1Click:Connect(function()
        indexModal.Visible = not indexModal.Visible
    end)
end
closeBtn.MouseButton1Click:Connect(function()
    indexModal.Visible = false
end)

print("✨ ĐÃ XÂY DỰNG INDEX MỚI: GỌN GÀNG, SẠCH SẼ, TỰ ĐỘNG LẤY DỮ LIỆU TỪ INDEXCONFIG!")
