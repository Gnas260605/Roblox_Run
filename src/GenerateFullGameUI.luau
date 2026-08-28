--!strict
--[[
    GenerateFullGameUI.luau
    Tạo toàn bộ Giao diện Game chuẩn 100% theo Screenshot Mẫu mới:
    1. Top Right Bar: Settings, Daily Quests, Index, VIP, Music, Social
    2. Top Left Stats: Cash Coin badge với nút [+] & Wins Trophy badge
    3. Left Menu 2x3 Grid: Rebirth, FREE Gift, Sound, Teleport, Inventory, Treadmills
    4. Right Menu: Shop Banner, 32x Speed Gamepass, Trading Banner, Custom Speed Box
    5. Bottom HUD: Big Speed Counter (224.84B Speed), Multiplier Text, Level Progress Bar, Quick Speed Buttons (+5B, +15B, +30B)
    6. Full Popups: ShopFrame, IndexFrame, SettingsFrame, InventoryFrame, RebirthFrame, TreadmillsFrame
]]

local StarterGui = game:GetService("StarterGui")
local ChangeHistoryService = game:GetService("ChangeHistoryService")

local function buildFullGameUI()
    pcall(function()
        StarterGui.ShowDevelopmentGui = true
    end)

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

    -- Color Palette
    local C = {
        BorderBlack = Color3.fromRGB(0, 0, 0),
        TextWhite = Color3.fromRGB(255, 255, 255),
        TextBlack = Color3.fromRGB(0, 0, 0),
        TextGold = Color3.fromRGB(255, 220, 50),
        TextGreen = Color3.fromRGB(50, 255, 100),
        TextPink = Color3.fromRGB(255, 100, 220),
        TextCyan = Color3.fromRGB(80, 230, 255),
        
        -- Left 2x3 Grid Colors
        Rebirth = Color3.fromRGB(255, 180, 200),
        FreeGift = Color3.fromRGB(255, 75, 75),
        Sound = Color3.fromRGB(70, 160, 255),
        Teleport = Color3.fromRGB(150, 90, 230),
        Inventory = Color3.fromRGB(255, 140, 50),
        Treadmills = Color3.fromRGB(235, 225, 210),

        -- Right Offers
        ShopBanner = Color3.fromRGB(230, 30, 60),
        SpeedPass = Color3.fromRGB(180, 40, 240),
        TradingBanner = Color3.fromRGB(255, 130, 190),
        CustomSpeedBg = Color3.fromRGB(25, 120, 200),

        -- Progress & Buttons
        ProgressBarBg = Color3.fromRGB(215, 160, 105),
        ProgressBarFill = Color3.fromRGB(255, 210, 60),
        SpeedBtn5B = Color3.fromRGB(140, 75, 40),
        SpeedBtn15B = Color3.fromRGB(190, 100, 40),
        SpeedBtn30B = Color3.fromRGB(255, 200, 30),
        GreenPlus = Color3.fromRGB(46, 204, 113),
        BodyBg = Color3.fromRGB(30, 34, 45),
    }

    local Icons = {
        Shop = "rbxassetid://10734950309",
        Index = "rbxassetid://10734948834",
        Settings = "rbxassetid://10734950020",
        Quests = "rbxassetid://10709790757",
        VIP = "rbxassetid://10709791174",
        Music = "rbxassetid://10709790387",
        Coin = "rbxassetid://10734952567",
        Trophy = "rbxassetid://10734962068",
        Rebirth = "rbxassetid://10747372992",
        Gift = "rbxassetid://10734933966",
        Sound = "rbxassetid://10734954497",
        Teleport = "rbxassetid://10747373176",
        Inventory = "rbxassetid://10734934585",
        Treadmill = "rbxassetid://10734952042",
        Lightning = "rbxassetid://10734952042",
        Diamond = "rbxassetid://10734933966",
        Shoe = "rbxassetid://10734952042",
    }

    local function addCorner(parent: GuiObject, radius: number): UICorner
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, radius)
        corner.Parent = parent
        return corner
    end

    local function addStroke(parent: GuiObject, color: Color3, thickness: number): UIStroke
        local stroke = Instance.new("UIStroke")
        stroke.Color = color or C.BorderBlack
        stroke.Thickness = thickness or 3
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        stroke.Parent = parent
        return stroke
    end

    -- ========================================================================
    -- [1] TOP RIGHT BAR (Settings, Quests, Index, VIP, Music, Social)
    -- ========================================================================
    local topRightBar = Instance.new("Frame")
    topRightBar.Name = "TopRightBar"
    topRightBar.Size = UDim2.new(0, 270, 0, 44)
    topRightBar.Position = UDim2.new(1, -280, 0, 8)
    topRightBar.BackgroundTransparency = 1
    topRightBar.Parent = screenGui

    local topList = Instance.new("UIListLayout")
    topList.Padding = UDim.new(0, 6)
    topList.FillDirection = Enum.FillDirection.Horizontal
    topList.HorizontalAlignment = Enum.HorizontalAlignment.Right
    topList.VerticalAlignment = Enum.VerticalAlignment.Center
    topList.Parent = topRightBar

    local topButtonsData = {
        { Name = "SettingsButton", Color = Color3.fromRGB(90, 110, 220), Icon = Icons.Settings, Frame = "SettingsFrame" },
        { Name = "QuestsButton", Color = Color3.fromRGB(240, 160, 50), Icon = Icons.Quests, Frame = "QuestFrame" },
        { Name = "IndexButton", Color = Color3.fromRGB(70, 170, 255), Icon = Icons.Index, Frame = "IndexFrame" },
        { Name = "VipButton", Color = Color3.fromRGB(255, 215, 0), Icon = Icons.VIP, Frame = "VipFrame" },
        { Name = "MusicButton", Color = Color3.fromRGB(180, 70, 240), Icon = Icons.Music, Frame = "MusicFrame" },
        { Name = "SocialButton", Color = Color3.fromRGB(230, 40, 60), Icon = Icons.Gift, Frame = "SocialFrame" },
    }

    for _, b in ipairs(topButtonsData) do
        local btn = Instance.new("ImageButton")
        btn.Name = b.Name
        btn.Size = UDim2.new(0, 38, 0, 38)
        btn.BackgroundColor3 = b.Color
        btn.Image = b.Icon
        btn.ScaleType = Enum.ScaleType.Fit
        btn.AutoButtonColor = true
        btn.Parent = topRightBar
        addCorner(btn, 8)
        addStroke(btn, C.BorderBlack, 2.5)
        
        local pad = Instance.new("UIPadding")
        pad.PaddingTop = UDim.new(0, 5)
        pad.PaddingBottom = UDim.new(0, 5)
        pad.PaddingLeft = UDim.new(0, 5)
        pad.PaddingRight = UDim.new(0, 5)
        pad.Parent = btn
    end

    -- ========================================================================
    -- [2] TOP LEFT STATS (Cash Coin Badge & Wins Trophy Badge)
    -- ========================================================================
    local topLeftStats = Instance.new("Frame")
    topLeftStats.Name = "TopLeftStats"
    topLeftStats.Size = UDim2.new(0, 220, 0, 80)
    topLeftStats.Position = UDim2.new(0, 16, 0, 52)
    topLeftStats.BackgroundTransparency = 1
    topLeftStats.Parent = screenGui

    -- Row 1: Cash / Coins
    local cashRow = Instance.new("Frame")
    cashRow.Name = "Cash"
    cashRow.Size = UDim2.new(1, 0, 0, 34)
    cashRow.BackgroundTransparency = 1
    cashRow.Parent = topLeftStats

    local plusBtn = Instance.new("TextButton")
    plusBtn.Name = "PlusBtn"
    plusBtn.Size = UDim2.new(0, 24, 0, 24)
    plusBtn.Position = UDim2.new(0, 0, 0.5, -12)
    plusBtn.BackgroundColor3 = C.GreenPlus
    plusBtn.Text = "+"
    plusBtn.Font = Enum.Font.GothamBlack
    plusBtn.TextSize = 18
    plusBtn.TextColor3 = C.TextWhite
    plusBtn.TextStrokeTransparency = 0
    plusBtn.TextStrokeColor3 = C.BorderBlack
    plusBtn.Parent = cashRow
    addCorner(plusBtn, 6)
    addStroke(plusBtn, C.BorderBlack, 2)

    local coinIcon = Instance.new("ImageLabel")
    coinIcon.Name = "Icon"
    coinIcon.Size = UDim2.new(0, 28, 0, 28)
    coinIcon.Position = UDim2.new(0, 28, 0.5, -14)
    coinIcon.BackgroundTransparency = 1
    coinIcon.Image = Icons.Coin
    coinIcon.ScaleType = Enum.ScaleType.Fit
    coinIcon.Parent = cashRow

    local cashText = Instance.new("TextLabel")
    cashText.Name = "ValueLabel"
    cashText.Size = UDim2.new(1, -64, 1, 0)
    cashText.Position = UDim2.new(0, 60, 0, 0)
    cashText.BackgroundTransparency = 1
    cashText.Font = Enum.Font.FredokaOne
    cashText.TextSize = 22
    cashText.TextColor3 = C.TextWhite
    cashText.TextStrokeColor3 = C.BorderBlack
    cashText.TextStrokeTransparency = 0
    cashText.TextXAlignment = Enum.TextXAlignment.Left
    cashText.Text = "10"
    cashText.Parent = cashRow

    -- Row 2: Wins / Trophy
    local winsRow = Instance.new("Frame")
    winsRow.Name = "Wins"
    winsRow.Size = UDim2.new(1, 0, 0, 34)
    winsRow.Position = UDim2.new(0, 0, 0, 36)
    winsRow.BackgroundTransparency = 1
    winsRow.Parent = topLeftStats

    local trophyIcon = Instance.new("ImageLabel")
    trophyIcon.Name = "Icon"
    trophyIcon.Size = UDim2.new(0, 28, 0, 28)
    trophyIcon.Position = UDim2.new(0, 28, 0.5, -14)
    trophyIcon.BackgroundTransparency = 1
    trophyIcon.Image = Icons.Trophy
    trophyIcon.ScaleType = Enum.ScaleType.Fit
    trophyIcon.Parent = winsRow

    local winsText = Instance.new("TextLabel")
    winsText.Name = "ValueLabel"
    winsText.Size = UDim2.new(1, -64, 1, 0)
    winsText.Position = UDim2.new(0, 60, 0, 0)
    winsText.BackgroundTransparency = 1
    winsText.Font = Enum.Font.FredokaOne
    winsText.TextSize = 22
    winsText.TextColor3 = C.TextWhite
    winsText.TextStrokeColor3 = C.BorderBlack
    winsText.TextStrokeTransparency = 0
    winsText.TextXAlignment = Enum.TextXAlignment.Left
    winsText.Text = "9.62M"
    winsText.Parent = winsRow

    -- ========================================================================
    -- [3] LEFT MENU 2x3 GRID (Rebirth, FREE!, Sound, Teleport, Inventory, Treadmills)
    -- ========================================================================
    local leftGridMenu = Instance.new("Frame")
    leftGridMenu.Name = "LeftGridMenu"
    leftGridMenu.Size = UDim2.new(0, 136, 0, 206)
    leftGridMenu.Position = UDim2.new(0, 14, 0, 138)
    leftGridMenu.BackgroundTransparency = 1
    leftGridMenu.Parent = screenGui

    local gridLayout = Instance.new("UIGridLayout")
    gridLayout.CellSize = UDim2.new(0, 62, 0, 62)
    gridLayout.CellPadding = UDim2.new(0, 8, 0, 8)
    gridLayout.FillDirection = Enum.FillDirection.Horizontal
    gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
    gridLayout.Parent = leftGridMenu

    local gridButtons = {
        { Name = "Rebirth", Title = "Rebirth", Bg = C.Rebirth, Icon = Icons.Rebirth, Target = "RebirthFrame", Order = 1 },
        { Name = "FreeGift", Title = "FREE !", Bg = C.FreeGift, Icon = Icons.Gift, Target = "DailyGiftFrame", Order = 2 },
        { Name = "Sound", Title = "Sound", Bg = C.Sound, Icon = Icons.Sound, Target = "SoundFrame", Order = 3 },
        { Name = "Teleport", Title = "Teleport", Bg = C.Teleport, Icon = Icons.Teleport, Target = "TeleportFrame", Order = 4 },
        { Name = "Inventory", Title = "Inventory", Bg = C.Inventory, Icon = Icons.Inventory, Target = "InventoryFrame", Order = 5 },
        { Name = "Treadmills", Title = "Treadmills", Bg = C.Treadmills, Icon = Icons.Treadmill, Target = "TreadmillsFrame", Order = 6 },
    }

    for _, b in ipairs(gridButtons) do
        local btn = Instance.new("TextButton")
        btn.Name = b.Name
        btn.BackgroundColor3 = b.Bg
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.LayoutOrder = b.Order
        btn.Parent = leftGridMenu
        addCorner(btn, 8)
        addStroke(btn, C.BorderBlack, 3)

        local icon = Instance.new("ImageLabel")
        icon.Name = "IconImage"
        icon.Size = UDim2.new(0, 36, 0, 36)
        icon.Position = UDim2.new(0.5, -18, 0, 4)
        icon.BackgroundTransparency = 1
        icon.Image = b.Icon
        icon.ScaleType = Enum.ScaleType.Fit
        icon.Parent = btn

        local lbl = Instance.new("TextLabel")
        lbl.Name = "TitleText"
        lbl.Size = UDim2.new(1, 0, 0, 18)
        lbl.Position = UDim2.new(0, 0, 1, -20)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.FredokaOne
        lbl.TextSize = 12
        lbl.TextColor3 = C.TextWhite
        lbl.TextStrokeColor3 = C.BorderBlack
        lbl.TextStrokeTransparency = 0
        lbl.Text = b.Title
        lbl.Parent = btn
    end

    -- ========================================================================
    -- [4] RIGHT MENU (Shop, 32x Speed Offer, Trading, Custom Speed Box)
    -- ========================================================================
    local rightMenu = Instance.new("Frame")
    rightMenu.Name = "RightMenu"
    rightMenu.Size = UDim2.new(0, 195, 0, 290)
    rightMenu.Position = UDim2.new(1, -210, 0, 80)
    rightMenu.BackgroundTransparency = 1
    rightMenu.Parent = screenGui

    local rList = Instance.new("UIListLayout")
    rList.Padding = UDim.new(0, 8)
    rList.FillDirection = Enum.FillDirection.Vertical
    rList.SortOrder = Enum.SortOrder.LayoutOrder
    rList.Parent = rightMenu

    -- 1. Shop Banner
    local shopBtn = Instance.new("TextButton")
    shopBtn.Name = "Shop"
    shopBtn.Size = UDim2.new(1, 0, 0, 50)
    shopBtn.BackgroundColor3 = C.ShopBanner
    shopBtn.Text = "Shop"
    shopBtn.Font = Enum.Font.FredokaOne
    shopBtn.TextSize = 28
    shopBtn.TextColor3 = C.TextWhite
    shopBtn.TextStrokeColor3 = C.BorderBlack
    shopBtn.TextStrokeTransparency = 0
    shopBtn.AutoButtonColor = false
    shopBtn.LayoutOrder = 1
    shopBtn.Parent = rightMenu
    addCorner(shopBtn, 8)
    addStroke(shopBtn, C.BorderBlack, 3.5)

    -- 2. 32x Speed Gamepass Offer
    local speedPass = Instance.new("Frame")
    speedPass.Name = "SpeedPassOffer"
    speedPass.Size = UDim2.new(1, 0, 0, 52)
    speedPass.BackgroundColor3 = C.SpeedPass
    speedPass.LayoutOrder = 2
    speedPass.Parent = rightMenu
    addCorner(speedPass, 8)
    addStroke(speedPass, C.BorderBlack, 3)

    local passTitle = Instance.new("TextLabel")
    passTitle.Size = UDim2.new(1, 0, 0, 26)
    passTitle.Position = UDim2.new(0, 0, 0, 2)
    passTitle.BackgroundTransparency = 1
    passTitle.Font = Enum.Font.FredokaOne
    passTitle.TextSize = 20
    passTitle.TextColor3 = C.TextWhite
    passTitle.TextStrokeColor3 = C.BorderBlack
    passTitle.TextStrokeTransparency = 0
    passTitle.Text = "32x Speed"
    passTitle.Parent = speedPass

    local passPrice = Instance.new("TextLabel")
    passPrice.Size = UDim2.new(1, 0, 0, 20)
    passPrice.Position = UDim2.new(0, 0, 0, 28)
    passPrice.BackgroundTransparency = 1
    passPrice.Font = Enum.Font.GothamBlack
    passPrice.TextSize = 13
    passPrice.TextColor3 = C.TextWhite
    passPrice.TextStrokeColor3 = C.BorderBlack
    passPrice.TextStrokeTransparency = 0
    passPrice.Text = "ONLY 86 R$"
    passPrice.Parent = speedPass

    -- 3. Trading Banner
    local tradingBtn = Instance.new("TextButton")
    tradingBtn.Name = "TradingButton"
    tradingBtn.Size = UDim2.new(1, 0, 0, 44)
    tradingBtn.BackgroundColor3 = C.TradingBanner
    tradingBtn.Text = "New! ~Trading~"
    tradingBtn.Font = Enum.Font.FredokaOne
    tradingBtn.TextSize = 18
    tradingBtn.TextColor3 = C.TextWhite
    tradingBtn.TextStrokeColor3 = C.BorderBlack
    tradingBtn.TextStrokeTransparency = 0
    tradingBtn.AutoButtonColor = false
    tradingBtn.LayoutOrder = 3
    tradingBtn.Parent = rightMenu
    addCorner(tradingBtn, 8)
    addStroke(tradingBtn, C.BorderBlack, 3)

    -- 4. Custom Speed Control Box
    local customSpeedBox = Instance.new("Frame")
    customSpeedBox.Name = "CustomSpeedBox"
    customSpeedBox.Size = UDim2.new(1, 0, 0, 78)
    customSpeedBox.BackgroundColor3 = C.CustomSpeedBg
    customSpeedBox.LayoutOrder = 4
    customSpeedBox.Parent = rightMenu
    addCorner(customSpeedBox, 8)
    addStroke(customSpeedBox, C.BorderBlack, 3)

    local csTitle = Instance.new("TextLabel")
    csTitle.Size = UDim2.new(1, 0, 0, 18)
    csTitle.Position = UDim2.new(0, 0, 0, 2)
    csTitle.BackgroundTransparency = 1
    csTitle.Font = Enum.Font.FredokaOne
    csTitle.TextSize = 14
    csTitle.TextColor3 = C.TextWhite
    csTitle.TextStrokeColor3 = C.BorderBlack
    csTitle.TextStrokeTransparency = 0
    csTitle.Text = "Custom Speed"
    csTitle.Parent = customSpeedBox

    local csMax = Instance.new("TextLabel")
    csMax.Size = UDim2.new(1, 0, 0, 14)
    csMax.Position = UDim2.new(0, 0, 0, 18)
    csMax.BackgroundTransparency = 1
    csMax.Font = Enum.Font.GothamBold
    csMax.TextSize = 10
    csMax.TextColor3 = C.TextGold
    csMax.TextStrokeColor3 = C.BorderBlack
    csMax.TextStrokeTransparency = 0
    csMax.Text = "Your Max Speed: 292"
    csMax.Parent = customSpeedBox

    local csInput = Instance.new("TextBox")
    csInput.Name = "SpeedInput"
    csInput.Size = UDim2.new(0, 110, 0, 24)
    csInput.Position = UDim2.new(0, 8, 0, 34)
    csInput.BackgroundColor3 = C.TextWhite
    csInput.Font = Enum.Font.FredokaOne
    csInput.TextSize = 14
    csInput.TextColor3 = C.TextBlack
    csInput.Text = "292"
    csInput.Parent = customSpeedBox
    addCorner(csInput, 4)
    addStroke(csInput, C.BorderBlack, 1.5)

    local csOk = Instance.new("TextButton")
    csOk.Name = "OkBtn"
    csOk.Size = UDim2.new(0, 58, 0, 24)
    csOk.Position = UDim2.new(1, -66, 0, 34)
    csOk.BackgroundColor3 = C.GreenPlus
    csOk.Font = Enum.Font.FredokaOne
    csOk.TextSize = 14
    csOk.TextColor3 = C.TextWhite
    csOk.TextStrokeColor3 = C.BorderBlack
    csOk.TextStrokeTransparency = 0
    csOk.Text = "OK"
    csOk.Parent = customSpeedBox
    addCorner(csOk, 4)
    addStroke(csOk, C.BorderBlack, 1.5)

    local csCurrent = Instance.new("TextLabel")
    csCurrent.Size = UDim2.new(1, 0, 0, 16)
    csCurrent.Position = UDim2.new(0, 0, 0, 60)
    csCurrent.BackgroundTransparency = 1
    csCurrent.Font = Enum.Font.GothamMedium
    csCurrent.TextSize = 10
    csCurrent.TextColor3 = C.TextWhite
    csCurrent.TextStrokeColor3 = C.BorderBlack
    csCurrent.TextStrokeTransparency = 0
    csCurrent.Text = "Current speed: 292"
    csCurrent.Parent = customSpeedBox

    -- ========================================================================
    -- [5] BOTTOM HUD (Center Speed, Multipliers, Level Progress, Quick Boosts)
    -- ========================================================================
    local bottomHUD = Instance.new("Frame")
    bottomHUD.Name = "BottomHUD"
    bottomHUD.Size = UDim2.new(0, 580, 0, 140)
    bottomHUD.Position = UDim2.new(0.5, -290, 1, -145)
    bottomHUD.BackgroundTransparency = 1
    bottomHUD.Parent = screenGui

    -- Big Speed Text Center
    local bigSpeed = Instance.new("TextLabel")
    bigSpeed.Name = "BigSpeedLabel"
    bigSpeed.Size = UDim2.new(1, 0, 0, 38)
    bigSpeed.Position = UDim2.new(0, 0, 0, 0)
    bigSpeed.BackgroundTransparency = 1
    bigSpeed.Font = Enum.Font.FredokaOne
    bigSpeed.TextSize = 34
    bigSpeed.TextColor3 = C.TextWhite
    bigSpeed.TextStrokeColor3 = C.BorderBlack
    bigSpeed.TextStrokeTransparency = 0
    bigSpeed.Text = "224.84B Speed"
    bigSpeed.Parent = bottomHUD

    -- Multipliers Text Left & Right
    local multLeft = Instance.new("TextLabel")
    multLeft.Name = "MultLeft"
    multLeft.Size = UDim2.new(0.48, 0, 0, 28)
    multLeft.Position = UDim2.new(0, 0, 0, 28)
    multLeft.BackgroundTransparency = 1
    multLeft.Font = Enum.Font.GothamBold
    multLeft.TextSize = 11
    multLeft.TextColor3 = C.TextGreen
    multLeft.TextStrokeColor3 = C.BorderBlack
    multLeft.TextStrokeTransparency = 0
    multLeft.TextXAlignment = Enum.TextXAlignment.Left
    multLeft.Text = "+80% Speed (Items)\nMultiplier x16 (Gamepass)"
    multLeft.Parent = bottomHUD

    local multRight = Instance.new("TextLabel")
    multRight.Name = "MultRight"
    multRight.Size = UDim2.new(0.48, 0, 0, 28)
    multRight.Position = UDim2.new(0.52, 0, 0, 28)
    multRight.BackgroundTransparency = 1
    multRight.Font = Enum.Font.GothamBold
    multRight.TextSize = 11
    multRight.TextColor3 = C.TextPink
    multRight.TextStrokeColor3 = C.BorderBlack
    multRight.TextStrokeTransparency = 0
    multRight.TextXAlignment = Enum.TextXAlignment.Right
    multRight.Text = "Multiplier x5 (Trail & Aura)\nMultiplier x5 (Rebirth)"
    multRight.Parent = bottomHUD

    -- Level Progress Bar
    local levelBarBg = Instance.new("Frame")
    levelBarBg.Name = "LevelProgressBar"
    levelBarBg.Size = UDim2.new(1, 0, 0, 32)
    levelBarBg.Position = UDim2.new(0, 0, 0, 58)
    levelBarBg.BackgroundColor3 = C.ProgressBarBg
    levelBarBg.Parent = bottomHUD
    addCorner(levelBarBg, 6)
    addStroke(levelBarBg, C.BorderBlack, 2.5)

    local levelBadge = Instance.new("TextLabel")
    levelBadge.Name = "LevelBadge"
    levelBadge.Size = UDim2.new(0, 140, 1, 0)
    levelBadge.Position = UDim2.new(0, 10, 0, 0)
    levelBadge.BackgroundTransparency = 1
    levelBadge.Font = Enum.Font.FredokaOne
    levelBadge.TextSize = 20
    levelBadge.TextColor3 = C.TextWhite
    levelBadge.TextStrokeColor3 = C.BorderBlack
    levelBadge.TextStrokeTransparency = 0
    levelBadge.TextXAlignment = Enum.TextXAlignment.Left
    levelBadge.Text = "Level 141"
    levelBadge.Parent = levelBarBg

    local expProgress = Instance.new("TextLabel")
    expProgress.Name = "ExpProgress"
    expProgress.Size = UDim2.new(0, 200, 1, 0)
    expProgress.Position = UDim2.new(1, -210, 0, 0)
    expProgress.BackgroundTransparency = 1
    expProgress.Font = Enum.Font.FredokaOne
    expProgress.TextSize = 18
    expProgress.TextColor3 = C.TextWhite
    expProgress.TextStrokeColor3 = C.BorderBlack
    expProgress.TextStrokeTransparency = 0
    expProgress.TextXAlignment = Enum.TextXAlignment.Right
    expProgress.Text = "15.14B / 31.46B"
    expProgress.Parent = levelBarBg

    -- Quick Boost Buttons Row
    local boostRow = Instance.new("Frame")
    boostRow.Name = "QuickBoostRow"
    boostRow.Size = UDim2.new(1, 0, 0, 36)
    boostRow.Position = UDim2.new(0, 0, 0, 96)
    boostRow.BackgroundTransparency = 1
    boostRow.Parent = bottomHUD

    local bList = Instance.new("UIListLayout")
    bList.Padding = UDim.new(0, 10)
    bList.FillDirection = Enum.FillDirection.Horizontal
    bList.HorizontalAlignment = Enum.HorizontalAlignment.Center
    bList.Parent = boostRow

    local quickButtons = {
        { Name = "Boost5B", Text = "+5B Speed", Bg = C.SpeedBtn5B, Size = UDim2.new(0, 140, 0, 36) },
        { Name = "Boost15B", Text = "+15B Speed", Bg = C.SpeedBtn15B, Size = UDim2.new(0, 140, 0, 36) },
        { Name = "Boost30B", Text = "+30B Speed", Bg = C.SpeedBtn30B, Size = UDim2.new(0, 150, 0, 36) },
    }

    for _, qb in ipairs(quickButtons) do
        local btn = Instance.new("TextButton")
        btn.Name = qb.Name
        btn.Size = qb.Size
        btn.BackgroundColor3 = qb.Bg
        btn.Text = ""
        btn.AutoButtonColor = true
        btn.Parent = boostRow
        addCorner(btn, 6)
        addStroke(btn, C.BorderBlack, 2.5)

        local shoe = Instance.new("ImageLabel")
        shoe.Name = "ShoeIcon"
        shoe.Size = UDim2.new(0, 24, 0, 24)
        shoe.Position = UDim2.new(0, 8, 0.5, -12)
        shoe.BackgroundTransparency = 1
        shoe.Image = Icons.Shoe
        shoe.ImageColor3 = Color3.fromRGB(255, 70, 70)
        shoe.ScaleType = Enum.ScaleType.Fit
        shoe.Parent = btn

        local bTxt = Instance.new("TextLabel")
        bTxt.Name = "BtnText"
        bTxt.Size = UDim2.new(1, -34, 1, 0)
        bTxt.Position = UDim2.new(0, 32, 0, 0)
        bTxt.BackgroundTransparency = 1
        bTxt.Font = Enum.Font.FredokaOne
        bTxt.TextSize = 16
        bTxt.TextColor3 = C.TextWhite
        bTxt.TextStrokeColor3 = C.BorderBlack
        bTxt.TextStrokeTransparency = 0
        bTxt.Text = qb.Text
        bTxt.Parent = btn
    end

    local quickPlus = Instance.new("TextButton")
    quickPlus.Name = "QuickPlusBtn"
    quickPlus.Size = UDim2.new(0, 36, 0, 36)
    quickPlus.BackgroundColor3 = C.GreenPlus
    quickPlus.Text = "+"
    quickPlus.Font = Enum.Font.FredokaOne
    quickPlus.TextSize = 22
    quickPlus.TextColor3 = C.TextWhite
    quickPlus.TextStrokeColor3 = C.BorderBlack
    quickPlus.TextStrokeTransparency = 0
    quickPlus.Parent = boostRow
    addCorner(quickPlus, 6)
    addStroke(quickPlus, C.BorderBlack, 2.5)

    -- Bottom Corner Badges
    local friendMult = Instance.new("TextLabel")
    friendMult.Name = "FriendMultiplier"
    friendMult.Size = UDim2.new(0, 200, 0, 24)
    friendMult.Position = UDim2.new(0, 16, 1, -30)
    friendMult.BackgroundTransparency = 1
    friendMult.Font = Enum.Font.GothamBold
    friendMult.TextSize = 14
    friendMult.TextColor3 = C.TextGreen
    friendMult.TextStrokeColor3 = C.BorderBlack
    friendMult.TextStrokeTransparency = 0
    friendMult.TextXAlignment = Enum.TextXAlignment.Left
    friendMult.Text = "Multiplier +0% (Friends)"
    friendMult.Parent = screenGui

    local adminTimers = Instance.new("TextLabel")
    adminTimers.Name = "AdminTimers"
    adminTimers.Size = UDim2.new(0, 220, 0, 36)
    adminTimers.Position = UDim2.new(1, -230, 1, -42)
    adminTimers.BackgroundTransparency = 1
    adminTimers.Font = Enum.Font.GothamBold
    adminTimers.TextSize = 11
    adminTimers.TextColor3 = C.TextGold
    adminTimers.TextStrokeColor3 = C.BorderBlack
    adminTimers.TextStrokeTransparency = 0
    adminTimers.TextXAlignment = Enum.TextXAlignment.Right
    adminTimers.Text = "⚡ Admin XP x20 18:16:00\n🏆 Admin Wins x2 18:16:05"
    adminTimers.Parent = screenGui

    -- ========================================================================
    -- [6] POPUPS (ShopFrame, IndexFrame, SettingsFrame, InventoryFrame, RebirthFrame)
    -- ========================================================================
    local framesFolder = Instance.new("Folder")
    framesFolder.Name = "Frames"
    framesFolder.Parent = screenGui

    local function createPopup(name: string, title: string, headerColor: Color3, size: UDim2): Frame
        local f = Instance.new("Frame")
        f.Name = name
        f.Size = size
        f.Position = UDim2.new(0.5, -size.X.Offset / 2, 0.5, -size.Y.Offset / 2)
        f.BackgroundColor3 = C.BodyBg
        f.Visible = false
        f.ZIndex = 20
        f.Parent = framesFolder
        addCorner(f, 8)
        addStroke(f, C.BorderBlack, 4)

        local header = Instance.new("Frame")
        header.Name = "Header"
        header.Size = UDim2.new(1, 0, 0, 50)
        header.BackgroundColor3 = headerColor
        header.Parent = f
        addCorner(header, 8)
        addStroke(header, C.BorderBlack, 2.5)

        local t = Instance.new("TextLabel")
        t.Name = "Title"
        t.Size = UDim2.new(1, -60, 1, 0)
        t.Position = UDim2.new(0, 14, 0, 0)
        t.BackgroundTransparency = 1
        t.Font = Enum.Font.FredokaOne
        t.TextSize = 24
        t.TextColor3 = C.TextWhite
        t.TextStrokeColor3 = C.BorderBlack
        t.TextStrokeTransparency = 0
        t.TextXAlignment = Enum.TextXAlignment.Left
        t.Text = title
        t.Parent = header

        local close = Instance.new("TextButton")
        close.Name = "CloseBtn"
        close.Size = UDim2.new(0, 36, 0, 36)
        close.Position = UDim2.new(1, -42, 0.5, -18)
        close.BackgroundColor3 = Color3.fromRGB(255, 36, 48)
        close.Text = "X"
        close.Font = Enum.Font.FredokaOne
        close.TextSize = 20
        close.TextColor3 = C.TextWhite
        close.TextStrokeColor3 = C.BorderBlack
        close.TextStrokeTransparency = 0
        close.Parent = header
        addCorner(close, 6)
        addStroke(close, C.BorderBlack, 2.5)

        -- Body Scroll Container
        local bodyScroll = Instance.new("ScrollingFrame")
        bodyScroll.Name = "BodyScroll"
        bodyScroll.Size = UDim2.new(1, -20, 1, -62)
        bodyScroll.Position = UDim2.new(0, 10, 0, 54)
        bodyScroll.BackgroundTransparency = 1
        bodyScroll.BorderSizePixel = 0
        bodyScroll.ScrollBarThickness = 5
        bodyScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
        bodyScroll.Parent = f

        local layout = Instance.new("UIListLayout")
        layout.Padding = UDim.new(0, 10)
        layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        layout.Parent = bodyScroll

        return f, bodyScroll
    end

    -- 1. Shop Frame
    local shopFrame, shopScroll = createPopup("ShopFrame", "Shop", C.ShopBanner, UDim2.new(0, 640, 0, 480))
    local eggPromo = Instance.new("Frame")
    eggPromo.Name = "EggPromoCard"
    eggPromo.Size = UDim2.new(1, -10, 0, 120)
    eggPromo.BackgroundColor3 = Color3.fromRGB(45, 50, 65)
    eggPromo.Parent = shopScroll
    addCorner(eggPromo, 8)
    addStroke(eggPromo, C.BorderBlack, 2.5)

    local eggTitle = Instance.new("TextLabel")
    eggTitle.Size = UDim2.new(1, -20, 0, 28)
    eggTitle.Position = UDim2.new(0, 10, 0, 8)
    eggTitle.BackgroundTransparency = 1
    eggTitle.Font = Enum.Font.FredokaOne
    eggTitle.TextSize = 20
    eggTitle.TextColor3 = C.TextGold
    eggTitle.TextStrokeColor3 = C.BorderBlack
    eggTitle.TextStrokeTransparency = 0
    eggTitle.TextXAlignment = Enum.TextXAlignment.Left
    eggTitle.Text = "🥚 FEATURED SPEED EGG (3x Luck Event!)"
    eggTitle.Parent = eggPromo

    -- 2. Inventory / Pets Frame
    local invFrame, invScroll = createPopup("InventoryFrame", "Pets Inventory", C.Inventory, UDim2.new(0, 640, 0, 480))
    local invTopRow = Instance.new("Frame")
    invTopRow.Name = "ActionRow"
    invTopRow.Size = UDim2.new(1, -10, 0, 42)
    invTopRow.BackgroundTransparency = 1
    invTopRow.Parent = invScroll

    local equipBestBtn = Instance.new("TextButton")
    equipBestBtn.Name = "EquipBestBtn"
    equipBestBtn.Size = UDim2.new(0, 140, 0, 36)
    equipBestBtn.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
    equipBestBtn.Text = "Equip Best"
    equipBestBtn.Font = Enum.Font.FredokaOne
    equipBestBtn.TextSize = 16
    equipBestBtn.TextColor3 = C.TextWhite
    equipBestBtn.TextStrokeColor3 = C.BorderBlack
    equipBestBtn.TextStrokeTransparency = 0
    equipBestBtn.Parent = invTopRow
    addCorner(equipBestBtn, 6)
    addStroke(equipBestBtn, C.BorderBlack, 2)

    local unequipBtn = Instance.new("TextButton")
    unequipBtn.Name = "UnequipAllBtn"
    unequipBtn.Size = UDim2.new(0, 140, 0, 36)
    unequipBtn.Position = UDim2.new(0, 150, 0, 0)
    unequipBtn.BackgroundColor3 = Color3.fromRGB(231, 76, 60)
    unequipBtn.Text = "Unequip All"
    unequipBtn.Font = Enum.Font.FredokaOne
    unequipBtn.TextSize = 16
    unequipBtn.TextColor3 = C.TextWhite
    unequipBtn.TextStrokeColor3 = C.BorderBlack
    unequipBtn.TextStrokeTransparency = 0
    unequipBtn.Parent = invTopRow
    addCorner(unequipBtn, 6)
    addStroke(unequipBtn, C.BorderBlack, 2)

    local petGrid = Instance.new("Frame")
    petGrid.Name = "PetGrid"
    petGrid.Size = UDim2.new(1, -10, 0, 340)
    petGrid.BackgroundTransparency = 1
    petGrid.Parent = invScroll

    local pGrid = Instance.new("UIGridLayout")
    pGrid.CellSize = UDim2.new(0, 95, 0, 110)
    pGrid.CellPadding = UDim2.new(0, 8, 0, 8)
    pGrid.Parent = petGrid

    local samplePets = {
        { Name = "Doggy", Rarity = "Common", Mult = "+1.5x", Color = Color3.fromRGB(150, 150, 150) },
        { Name = "Kitty", Rarity = "Rare", Mult = "+3.0x", Color = Color3.fromRGB(50, 150, 255) },
        { Name = "Bunny", Rarity = "Epic", Mult = "+8.0x", Color = Color3.fromRGB(180, 50, 255) },
        { Name = "Dragon", Rarity = "Legendary", Mult = "+25x", Color = Color3.fromRGB(255, 180, 0) },
        { Name = "Cyber Fox", Rarity = "Mythic", Mult = "+100x", Color = Color3.fromRGB(255, 50, 100) },
        { Name = "Demon Wolf", Rarity = "Secret", Mult = "+500x", Color = Color3.fromRGB(0, 255, 200) },
    }

    for _, p in ipairs(samplePets) do
        local card = Instance.new("Frame")
        card.Name = p.Name .. "Card"
        card.BackgroundColor3 = Color3.fromRGB(38, 42, 54)
        card.Parent = petGrid
        addCorner(card, 8)
        addStroke(card, p.Color, 2.5)

        local pIcon = Instance.new("ImageLabel")
        pIcon.Name = "PetIcon"
        pIcon.Size = UDim2.new(0, 50, 0, 50)
        pIcon.Position = UDim2.new(0.5, -25, 0, 6)
        pIcon.BackgroundTransparency = 1
        pIcon.Image = Icons.Inventory
        pIcon.ScaleType = Enum.ScaleType.Fit
        pIcon.Parent = card

        local pName = Instance.new("TextLabel")
        pName.Name = "PetName"
        pName.Size = UDim2.new(1, 0, 0, 18)
        pName.Position = UDim2.new(0, 0, 0, 58)
        pName.BackgroundTransparency = 1
        pName.Font = Enum.Font.FredokaOne
        pName.TextSize = 13
        pName.TextColor3 = C.TextWhite
        pName.TextStrokeColor3 = C.BorderBlack
        pName.TextStrokeTransparency = 0
        pName.Text = p.Name
        pName.Parent = card

        local pMult = Instance.new("TextLabel")
        pMult.Name = "PetMultiplier"
        pMult.Size = UDim2.new(1, 0, 0, 18)
        pMult.Position = UDim2.new(0, 0, 0, 76)
        pMult.BackgroundTransparency = 1
        pMult.Font = Enum.Font.GothamBlack
        pMult.TextSize = 12
        pMult.TextColor3 = C.TextGold
        pMult.TextStrokeColor3 = C.BorderBlack
        pMult.TextStrokeTransparency = 0
        pMult.Text = p.Mult
        pMult.Parent = card
    end

    -- 3. Rebirth Frame
    local rebFrame, rebScroll = createPopup("RebirthFrame", "Rebirth & Ascension", C.Rebirth, UDim2.new(0, 520, 0, 420))
    local rebCard = Instance.new("Frame")
    rebCard.Name = "RebirthInfoCard"
    rebCard.Size = UDim2.new(1, -10, 0, 200)
    rebCard.BackgroundColor3 = Color3.fromRGB(45, 50, 65)
    rebCard.Parent = rebScroll
    addCorner(rebCard, 8)
    addStroke(rebCard, C.BorderBlack, 2.5)

    local rebInfoText = Instance.new("TextLabel")
    rebInfoText.Size = UDim2.new(1, -20, 0, 80)
    rebInfoText.Position = UDim2.new(0, 10, 0, 10)
    rebInfoText.BackgroundTransparency = 1
    rebInfoText.Font = Enum.Font.GothamBold
    rebInfoText.TextSize = 15
    rebInfoText.TextColor3 = C.TextWhite
    rebInfoText.TextStrokeColor3 = C.BorderBlack
    rebInfoText.TextStrokeTransparency = 0
    rebInfoText.Text = "⭐ PERKS ON REBIRTH:\n• +1.5x Speed Multiplier\n• Unlock Next World Portal\n• +1 Extra Pet Equipped"
    rebInfoText.TextXAlignment = Enum.TextXAlignment.Left
    rebInfoText.Parent = rebCard

    local doRebirthBtn = Instance.new("TextButton")
    doRebirthBtn.Name = "RebirthActionBtn"
    doRebirthBtn.Size = UDim2.new(1, -40, 0, 48)
    doRebirthBtn.Position = UDim2.new(0, 20, 1, -60)
    doRebirthBtn.BackgroundColor3 = Color3.fromRGB(231, 76, 60)
    doRebirthBtn.Text = "REBIRTH NOW"
    doRebirthBtn.Font = Enum.Font.FredokaOne
    doRebirthBtn.TextSize = 22
    doRebirthBtn.TextColor3 = C.TextWhite
    doRebirthBtn.TextStrokeColor3 = C.BorderBlack
    doRebirthBtn.TextStrokeTransparency = 0
    doRebirthBtn.Parent = rebCard
    addCorner(doRebirthBtn, 8)
    addStroke(doRebirthBtn, C.BorderBlack, 3)

    -- 4. Settings Frame
    local setFrame, setScroll = createPopup("SettingsFrame", "Game Settings", Color3.fromRGB(90, 110, 220), UDim2.new(0, 480, 0, 360))
    local function addSettingToggle(name: string, labelText: string, defaultState: boolean)
        local row = Instance.new("Frame")
        row.Name = name .. "Row"
        row.Size = UDim2.new(1, -10, 0, 40)
        row.BackgroundColor3 = Color3.fromRGB(42, 46, 60)
        row.Parent = setScroll
        addCorner(row, 6)
        addStroke(row, C.BorderBlack, 2)

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -80, 1, 0)
        lbl.Position = UDim2.new(0, 12, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.FredokaOne
        lbl.TextSize = 16
        lbl.TextColor3 = C.TextWhite
        lbl.TextStrokeColor3 = C.BorderBlack
        lbl.TextStrokeTransparency = 0
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Text = labelText
        lbl.Parent = row

        local tBtn = Instance.new("TextButton")
        tBtn.Name = "ToggleBtn"
        tBtn.Size = UDim2.new(0, 56, 0, 28)
        tBtn.Position = UDim2.new(1, -66, 0.5, -14)
        tBtn.BackgroundColor3 = defaultState and Color3.fromRGB(46, 204, 113) or Color3.fromRGB(100, 105, 120)
        tBtn.Text = defaultState and "ON" or "OFF"
        tBtn.Font = Enum.Font.GothamBlack
        tBtn.TextSize = 13
        tBtn.TextColor3 = C.TextWhite
        tBtn.TextStrokeColor3 = C.BorderBlack
        tBtn.TextStrokeTransparency = 0
        tBtn.Parent = row
        addCorner(tBtn, 6)
        addStroke(tBtn, C.BorderBlack, 2)
    end

    addSettingToggle("MusicToggle", "🎵 Background Music", true)
    addSettingToggle("SfxToggle", "🔊 Sound Effects (SFX)", true)
    addSettingToggle("TradingToggle", "🤝 Trade Requests", true)
    addSettingToggle("HidePetsToggle", "🐾 Hide Other Players' Pets", false)
    addSettingToggle("LowGraphicsToggle", "⚡ Low Graphics / Performance", false)

    -- 5. Other Popups
    createPopup("IndexFrame", "Pet Index & Collection", Color3.fromRGB(70, 170, 255), UDim2.new(0, 720, 0, 480))
    createPopup("TreadmillsFrame", "Treadmills & Training", Color3.fromRGB(160, 120, 80), UDim2.new(0, 600, 0, 420))
    createPopup("DailyGiftFrame", "Daily Free Gifts", C.FreeGift, UDim2.new(0, 580, 0, 420))
    createPopup("TrailsFrame", "Trails & Effects", Color3.fromRGB(180, 70, 240), UDim2.new(0, 640, 0, 460))
    createPopup("QuestFrame", "Quests & Challenges", Color3.fromRGB(240, 160, 50), UDim2.new(0, 620, 0, 440))

    pcall(function()
        ChangeHistoryService:SetWaypoint("Generate Full Simulator UI")
    end)

    print("🚀 [Full UI] Đã tạo thành công 100% Giao diện Game chuẩn xác theo mẫu mới!")
    return screenGui
end

return buildFullGameUI