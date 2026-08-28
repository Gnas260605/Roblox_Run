--!strict
--[[
    GenerateCleanSimulatorUI.luau
    Tạo Giao diện Simulator Tối giản & Chuẩn xác 100% theo Screenshot Mẫu:
    - Bên trái: Nút Shop (xanh lá), Nút Index (xanh dương), Switch Slow Mode
    - Bên phải: Nút Egg (cam đào vuông 64x64), Nút Pets (cam đậm vuông 64x64)
    - Góc dưới trái: Chỉ số Speed hồng (1.3B x4) & Chỉ số Cash xanh ($29.5T)
    - Góc dưới phải: Event Timer (🌙 in 1m 2s)
    - Popups: ShopFrame, IndexFrame, RightDrawer
]]

local StarterGui = game:GetService("StarterGui")
local ChangeHistoryService = game:GetService("ChangeHistoryService")

local function buildCleanUI()
    -- Đảm bảo StarterGui.ShowDevelopmentGui bật
    pcall(function()
        StarterGui.ShowDevelopmentGui = true
    end)

    -- Tìm hoặc tạo ScreenGui
    local screenGui = StarterGui:FindFirstChild("ScreenGui") or StarterGui:FindFirstChild("MainUI")
    if not screenGui then
        screenGui = Instance.new("ScreenGui")
        screenGui.Name = "ScreenGui"
        screenGui.ResetOnSpawn = false
        screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        screenGui.Parent = StarterGui
    end

    screenGui:ClearAllChildren()
    screenGui.Enabled = true

    -- Palette Màu Sắc Chuẩn Screenshot
    local C = {
        Shop = Color3.fromRGB(48, 224, 64),          -- Bright Green
        Index = Color3.fromRGB(0, 195, 255),         -- Bright Cyan
        Pets = Color3.fromRGB(255, 153, 0),          -- Warm Orange
        Egg = Color3.fromRGB(248, 170, 110),         -- Salmon / Egg Peach
        Close = Color3.fromRGB(255, 36, 48),         -- Strong Red
        Body = Color3.fromRGB(31, 35, 46),           -- Dark Slate
        Card = Color3.fromRGB(43, 48, 62),
        HeaderBeige = Color3.fromRGB(228, 198, 154),
        Border = Color3.fromRGB(0, 0, 0),
        SpeedStat = Color3.fromRGB(255, 50, 230),    -- Hot Pink / Magenta
        MoneyStat = Color3.fromRGB(50, 240, 70),     -- Neon Green
        TextWhite = Color3.fromRGB(255, 255, 255),
    }

    local Icons = {
        Shop = "rbxassetid://10734950309",
        Index = "rbxassetid://10734948834",
        Pets = "rbxassetid://10709791437",
        Egg = "rbxassetid://10709790948",
        Speed = "rbxassetid://10734952042",
        Money = "rbxassetid://10734952567",
        Stud = "rbxassetid://1310710537",
    }

    local function addCorner(parent: GuiObject, radius: number): UICorner
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, radius)
        corner.Parent = parent
        return corner
    end

    local function addStroke(parent: GuiObject, color: Color3, thickness: number): UIStroke
        local stroke = Instance.new("UIStroke")
        stroke.Color = color or C.Border
        stroke.Thickness = thickness or 3.5
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        stroke.Parent = parent
        return stroke
    end

    local function createLargeMenuBtn(name: string, title: string, iconAsset: string, bgColor: Color3, parent: GuiObject): TextButton
        local btn = Instance.new("TextButton")
        btn.Name = name
        btn.Size = UDim2.new(0, 170, 0, 58)
        btn.BackgroundColor3 = bgColor
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.Parent = parent
        addCorner(btn, 8)
        addStroke(btn, C.Border, 4)

        local icon = Instance.new("ImageLabel")
        icon.Name = "IconImage"
        icon.Size = UDim2.new(0, 38, 0, 38)
        icon.Position = UDim2.new(0, 10, 0.5, -19)
        icon.BackgroundTransparency = 1
        icon.Image = iconAsset
        icon.ScaleType = Enum.ScaleType.Fit
        icon.Parent = btn

        local text = Instance.new("TextLabel")
        text.Name = "TitleText"
        text.Size = UDim2.new(1, -56, 1, 0)
        text.Position = UDim2.new(0, 52, 0, 0)
        text.BackgroundTransparency = 1
        text.Font = Enum.Font.FredokaOne
        text.TextSize = 22
        text.TextColor3 = C.TextWhite
        text.TextStrokeColor3 = C.Border
        text.TextStrokeTransparency = 0
        text.TextXAlignment = Enum.TextXAlignment.Left
        text.Text = title
        text.Parent = btn

        return btn
    end

    -- ========================================================================
    -- [0] TOP BAR (Nút Cài đặt / Settings ở hàng trên cùng)
    -- ========================================================================
    local topBar = Instance.new("Frame")
    topBar.Name = "TopBar"
    topBar.Size = UDim2.new(0, 240, 0, 44)
    topBar.Position = UDim2.new(0, 16, 0, 12)
    topBar.BackgroundTransparency = 1
    topBar.Parent = screenGui

    local topList = Instance.new("UIListLayout")
    topList.Padding = UDim.new(0, 10)
    topList.FillDirection = Enum.FillDirection.Horizontal
    topList.VerticalAlignment = Enum.VerticalAlignment.Center
    topList.Parent = topBar

    local settingsBtn = Instance.new("ImageButton")
    settingsBtn.Name = "SettingsButton"
    settingsBtn.Size = UDim2.new(0, 40, 0, 40)
    settingsBtn.BackgroundColor3 = Color3.fromRGB(25, 28, 38)
    settingsBtn.BackgroundTransparency = 0.25
    settingsBtn.Image = "rbxassetid://10734950020"
    settingsBtn.ScaleType = Enum.ScaleType.Fit
    settingsBtn.Parent = topBar
    addCorner(settingsBtn, 20)
    addStroke(settingsBtn, C.Border, 2.5)

    -- ========================================================================
    -- [1] LEFT MENU (Shop, Index, Slow Mode)
    -- ========================================================================
    local leftMenu = Instance.new("Frame")
    leftMenu.Name = "LeftMenu"
    leftMenu.Size = UDim2.new(0, 180, 0, 180)
    leftMenu.Position = UDim2.new(0, 16, 0.40, 0)
    leftMenu.BackgroundTransparency = 1
    leftMenu.Parent = screenGui

    local leftList = Instance.new("UIListLayout")
    leftList.Padding = UDim.new(0, 10)
    leftList.FillDirection = Enum.FillDirection.Vertical
    leftList.SortOrder = Enum.SortOrder.LayoutOrder
    leftList.Parent = leftMenu

    local shopBtn = createLargeMenuBtn("Shop", "Shop", Icons.Shop, C.Shop, leftMenu)
    shopBtn.LayoutOrder = 1

    local indexBtn = createLargeMenuBtn("Index", "Index", Icons.Index, C.Index, leftMenu)
    indexBtn.LayoutOrder = 2

    -- Slow Mode Switch
    local slowRow = Instance.new("Frame")
    slowRow.Name = "SlowModeToggle"
    slowRow.Size = UDim2.new(0, 170, 0, 32)
    slowRow.BackgroundTransparency = 1
    slowRow.LayoutOrder = 3
    slowRow.Parent = leftMenu

    local slowSwitch = Instance.new("TextButton")
    slowSwitch.Name = "SwitchBtn"
    slowSwitch.Size = UDim2.new(0, 56, 0, 30)
    slowSwitch.BackgroundColor3 = Color3.fromRGB(50, 56, 70)
    slowSwitch.Text = ""
    slowSwitch.AutoButtonColor = false
    slowSwitch.Parent = slowRow
    addCorner(slowSwitch, 6)
    addStroke(slowSwitch, C.Border, 3)

    local greenKnob = Instance.new("Frame")
    greenKnob.Name = "Knob"
    greenKnob.Size = UDim2.new(0, 22, 0, 22)
    greenKnob.Position = UDim2.new(0, 4, 0.5, -11)
    greenKnob.BackgroundColor3 = C.Shop
    greenKnob.Parent = slowSwitch
    addCorner(greenKnob, 4)
    addStroke(greenKnob, C.Border, 2)

    local slowLbl = Instance.new("TextLabel")
    slowLbl.Size = UDim2.new(1, -66, 1, 0)
    slowLbl.Position = UDim2.new(0, 64, 0, 0)
    slowLbl.BackgroundTransparency = 1
    slowLbl.Font = Enum.Font.GothamBold
    slowLbl.TextSize = 14
    slowLbl.TextColor3 = C.TextWhite
    slowLbl.TextStrokeColor3 = C.Border
    slowLbl.TextStrokeTransparency = 0
    slowLbl.TextXAlignment = Enum.TextXAlignment.Left
    slowLbl.Text = "Slow Mode"
    slowLbl.Parent = slowRow

    -- ========================================================================
    -- [2] RIGHT MENU (Egg & Pets Buttons Vuông To 64x64)
    -- ========================================================================
    local rightMenu = Instance.new("Frame")
    rightMenu.Name = "RightMenu"
    rightMenu.Size = UDim2.new(0, 68, 0, 150)
    rightMenu.Position = UDim2.new(1, -80, 0.38, 0)
    rightMenu.BackgroundTransparency = 1
    rightMenu.Parent = screenGui

    local rightList = Instance.new("UIListLayout")
    rightList.Padding = UDim.new(0, 12)
    rightList.FillDirection = Enum.FillDirection.Vertical
    rightList.SortOrder = Enum.SortOrder.LayoutOrder
    rightList.Parent = rightMenu

    local eggBtn = Instance.new("ImageButton")
    eggBtn.Name = "EggButton"
    eggBtn.Size = UDim2.new(0, 64, 0, 64)
    eggBtn.BackgroundColor3 = C.Egg
    eggBtn.Image = Icons.Egg
    eggBtn.ScaleType = Enum.ScaleType.Fit
    eggBtn.LayoutOrder = 1
    eggBtn.Parent = rightMenu
    addCorner(eggBtn, 8)
    addStroke(eggBtn, C.Border, 4)

    local petsBtn = Instance.new("ImageButton")
    petsBtn.Name = "PetsButton"
    petsBtn.Size = UDim2.new(0, 64, 0, 64)
    petsBtn.BackgroundColor3 = C.Pets
    petsBtn.Image = Icons.Pets
    petsBtn.ScaleType = Enum.ScaleType.Fit
    petsBtn.LayoutOrder = 2
    petsBtn.Parent = rightMenu
    addCorner(petsBtn, 8)
    addStroke(petsBtn, C.Border, 4)

    -- ========================================================================
    -- [3] BOTTOM LEFT STATS (To & Nổi bật)
    -- ========================================================================
    local statsFrame = Instance.new("Frame")
    statsFrame.Name = "StatsContainer"
    statsFrame.Size = UDim2.new(0, 360, 0, 95)
    statsFrame.Position = UDim2.new(0, 16, 1, -110)
    statsFrame.BackgroundTransparency = 1
    statsFrame.Parent = screenGui

    -- Speed Stat
    local spdRow = Instance.new("Frame")
    spdRow.Name = "Speed"
    spdRow.Size = UDim2.new(1, 0, 0, 44)
    spdRow.BackgroundTransparency = 1
    spdRow.Parent = statsFrame

    local spdIcon = Instance.new("ImageLabel")
    spdIcon.Name = "Icon"
    spdIcon.Size = UDim2.new(0, 40, 0, 40)
    spdIcon.Position = UDim2.new(0, 0, 0.5, -20)
    spdIcon.BackgroundTransparency = 1
    spdIcon.Image = Icons.Speed
    spdIcon.ScaleType = Enum.ScaleType.Fit
    spdIcon.Parent = spdRow

    local spdText = Instance.new("TextLabel")
    spdText.Name = "ValueLabel"
    spdText.Size = UDim2.new(1, -50, 1, 0)
    spdText.Position = UDim2.new(0, 48, 0, 0)
    spdText.BackgroundTransparency = 1
    spdText.Font = Enum.Font.FredokaOne
    spdText.TextSize = 28
    spdText.TextColor3 = C.SpeedStat
    spdText.TextStrokeColor3 = C.Border
    spdText.TextStrokeTransparency = 0
    spdText.TextXAlignment = Enum.TextXAlignment.Left
    spdText.Text = "1.3B (x4)"
    spdText.Parent = spdRow

    -- Cash Stat
    local mnyRow = Instance.new("Frame")
    mnyRow.Name = "Cash"
    mnyRow.Size = UDim2.new(1, 0, 0, 44)
    mnyRow.Position = UDim2.new(0, 0, 0, 46)
    mnyRow.BackgroundTransparency = 1
    mnyRow.Parent = statsFrame

    local mnyIcon = Instance.new("ImageLabel")
    mnyIcon.Name = "Icon"
    mnyIcon.Size = UDim2.new(0, 40, 0, 40)
    mnyIcon.Position = UDim2.new(0, 0, 0.5, -20)
    mnyIcon.BackgroundTransparency = 1
    mnyIcon.Image = Icons.Money
    mnyIcon.ScaleType = Enum.ScaleType.Fit
    mnyIcon.Parent = mnyRow

    local mnyText = Instance.new("TextLabel")
    mnyText.Name = "ValueLabel"
    mnyText.Size = UDim2.new(1, -50, 1, 0)
    mnyText.Position = UDim2.new(0, 48, 0, 0)
    mnyText.BackgroundTransparency = 1
    mnyText.Font = Enum.Font.FredokaOne
    mnyText.TextSize = 28
    mnyText.TextColor3 = C.MoneyStat
    mnyText.TextStrokeColor3 = C.Border
    mnyText.TextStrokeTransparency = 0
    mnyText.TextXAlignment = Enum.TextXAlignment.Left
    mnyText.Text = "$29.5T"
    mnyText.Parent = mnyRow

    -- ========================================================================
    -- [4] BOTTOM RIGHT EVENT BADGE (🌙 in 1m 2s)
    -- ========================================================================
    local eventPill = Instance.new("Frame")
    eventPill.Name = "EventTimer"
    eventPill.Size = UDim2.new(0, 145, 0, 38)
    eventPill.Position = UDim2.new(1, -160, 1, -52)
    eventPill.BackgroundColor3 = C.Body
    eventPill.BackgroundTransparency = 0.3
    eventPill.Parent = screenGui
    addCorner(eventPill, 19)
    addStroke(eventPill, C.Border, 2.5)

    local evText = Instance.new("TextLabel")
    evText.Name = "TimeText"
    evText.Size = UDim2.new(1, 0, 1, 0)
    evText.BackgroundTransparency = 1
    evText.Font = Enum.Font.GothamBlack
    evText.TextSize = 16
    evText.TextColor3 = C.TextWhite
    evText.TextStrokeColor3 = C.Border
    evText.TextStrokeTransparency = 0
    evText.Text = "🌙 in 1m 2s"
    evText.Parent = eventPill

    -- ========================================================================
    -- [5] POPUPS (ShopFrame, IndexFrame)
    -- ========================================================================
    local framesFolder = Instance.new("Folder")
    framesFolder.Name = "Frames"
    framesFolder.Parent = screenGui

    -- Shop Frame
    local shopFrame = Instance.new("Frame")
    shopFrame.Name = "ShopFrame"
    shopFrame.Size = UDim2.new(0, 640, 0, 480)
    shopFrame.Position = UDim2.new(0.5, -320, 0.5, -240)
    shopFrame.BackgroundColor3 = C.Body
    shopFrame.Visible = false
    shopFrame.ZIndex = 20
    shopFrame.Parent = framesFolder
    addCorner(shopFrame, 8)
    addStroke(shopFrame, C.Border, 4)

    local sHeader = Instance.new("Frame")
    sHeader.Size = UDim2.new(1, 0, 0, 52)
    sHeader.BackgroundColor3 = C.Shop
    sHeader.Parent = shopFrame
    addCorner(sHeader, 8)
    addStroke(sHeader, C.Border, 3)

    local sTitle = Instance.new("TextLabel")
    sTitle.Size = UDim2.new(1, -70, 1, 0)
    sTitle.Position = UDim2.new(0, 16, 0, 0)
    sTitle.BackgroundTransparency = 1
    sTitle.Font = Enum.Font.FredokaOne
    sTitle.TextSize = 28
    sTitle.TextColor3 = C.TextWhite
    sTitle.TextStrokeColor3 = C.Border
    sTitle.TextStrokeTransparency = 0
    sTitle.TextXAlignment = Enum.TextXAlignment.Left
    sTitle.Text = "Shop"
    sTitle.Parent = sHeader

    local sClose = Instance.new("TextButton")
    sClose.Name = "CloseBtn"
    sClose.Size = UDim2.new(0, 38, 0, 38)
    sClose.Position = UDim2.new(1, -44, 0.5, -19)
    sClose.BackgroundColor3 = C.Close
    sClose.Text = "X"
    sClose.Font = Enum.Font.FredokaOne
    sClose.TextSize = 22
    sClose.TextColor3 = C.TextWhite
    sClose.TextStrokeColor3 = C.Border
    sClose.TextStrokeTransparency = 0
    sClose.Parent = sHeader
    addCorner(sClose, 6)
    addStroke(sClose, C.Border, 3)

    -- Index Frame
    local indexFrame = Instance.new("Frame")
    indexFrame.Name = "IndexFrame"
    indexFrame.Size = UDim2.new(0, 720, 0, 480)
    indexFrame.Position = UDim2.new(0.5, -360, 0.5, -240)
    indexFrame.BackgroundColor3 = C.Body
    indexFrame.Visible = false
    indexFrame.ZIndex = 20
    indexFrame.Parent = framesFolder
    addCorner(indexFrame, 8)
    addStroke(indexFrame, C.Border, 4)

    local iHeader = Instance.new("Frame")
    iHeader.Size = UDim2.new(1, 0, 0, 52)
    iHeader.BackgroundColor3 = C.Index
    iHeader.Parent = indexFrame
    addCorner(iHeader, 8)
    addStroke(iHeader, C.Border, 3)

    local iTitle = Instance.new("TextLabel")
    iTitle.Size = UDim2.new(1, -70, 1, 0)
    iTitle.Position = UDim2.new(0, 16, 0, 0)
    iTitle.BackgroundTransparency = 1
    iTitle.Font = Enum.Font.FredokaOne
    iTitle.TextSize = 28
    iTitle.TextColor3 = C.TextWhite
    iTitle.TextStrokeColor3 = C.Border
    iTitle.TextStrokeTransparency = 0
    iTitle.TextXAlignment = Enum.TextXAlignment.Left
    iTitle.Text = "Pet Index"
    iTitle.Parent = iHeader

    local iClose = Instance.new("TextButton")
    iClose.Name = "CloseBtn"
    iClose.Size = UDim2.new(0, 38, 0, 38)
    iClose.Position = UDim2.new(1, -44, 0.5, -19)
    iClose.BackgroundColor3 = C.Close
    iClose.Text = "X"
    iClose.Font = Enum.Font.FredokaOne
    iClose.TextSize = 22
    iClose.TextColor3 = C.TextWhite
    iClose.TextStrokeColor3 = C.Border
    iClose.TextStrokeTransparency = 0
    iClose.Parent = iHeader
    addCorner(iClose, 6)
    addStroke(iClose, C.Border, 3)

    -- Settings Frame
    local settingsFrame = Instance.new("Frame")
    settingsFrame.Name = "SettingsFrame"
    settingsFrame.Size = UDim2.new(0, 480, 0, 360)
    settingsFrame.Position = UDim2.new(0.5, -240, 0.5, -180)
    settingsFrame.BackgroundColor3 = C.Body
    settingsFrame.Visible = false
    settingsFrame.ZIndex = 20
    settingsFrame.Parent = framesFolder
    addCorner(settingsFrame, 8)
    addStroke(settingsFrame, C.Border, 4)

    local setHeader = Instance.new("Frame")
    setHeader.Size = UDim2.new(1, 0, 0, 52)
    setHeader.BackgroundColor3 = Color3.fromRGB(120, 140, 175)
    setHeader.Parent = settingsFrame
    addCorner(setHeader, 8)
    addStroke(setHeader, C.Border, 3)

    local setTitle = Instance.new("TextLabel")
    setTitle.Size = UDim2.new(1, -70, 1, 0)
    setTitle.Position = UDim2.new(0, 16, 0, 0)
    setTitle.BackgroundTransparency = 1
    setTitle.Font = Enum.Font.FredokaOne
    setTitle.TextSize = 28
    setTitle.TextColor3 = C.TextWhite
    setTitle.TextStrokeColor3 = C.Border
    setTitle.TextStrokeTransparency = 0
    setTitle.TextXAlignment = Enum.TextXAlignment.Left
    setTitle.Text = "Settings"
    setTitle.Parent = setHeader

    local setClose = Instance.new("TextButton")
    setClose.Name = "CloseBtn"
    setClose.Size = UDim2.new(0, 38, 0, 38)
    setClose.Position = UDim2.new(1, -44, 0.5, -19)
    setClose.BackgroundColor3 = C.Close
    setClose.Text = "X"
    setClose.Font = Enum.Font.FredokaOne
    setClose.TextSize = 22
    setClose.TextColor3 = C.TextWhite
    setClose.TextStrokeColor3 = C.Border
    setClose.TextStrokeTransparency = 0
    setClose.Parent = setHeader
    addCorner(setClose, 6)
    addStroke(setClose, C.Border, 3)

    pcall(function()
        ChangeHistoryService:SetWaypoint("Generate Clean Simulator UI")
    end)

    print("🚀 [Clean UI] Đã tạo thành công giao diện chuẩn 100% theo Screenshot Mẫu!")
    return screenGui
end

return buildCleanUI