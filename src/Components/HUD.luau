--!strict
--[[
    HUD.luau
    Giao diện HUD bám sát 100% Simulator Screenshot Reference:
    - Left Menu: [🛒 SHOP], [📖 INDEX], [🟢 Slow Mode]
    - Right Menu: [🥚 EGG], [🐾 PETS]
    - Bottom Left Stats: 👟 1.2B (x4) & 💵 $16.4T (Không dùng card trắng!)
    - Right Pet Drawer: 15/15 Active, Pet rows với nút Unequip đỏ, Equip Best xanh
]]

local HUD = {}
HUD.__index = HUD

local UIConfig = require(script.Parent.Parent.UIConfig)
local UIUtils = require(script.Parent.Parent.UIUtils)

function HUD.new(parentScreenGui: ScreenGui, onAction: (actionName: string) -> ())
    local self = setmetatable({}, HUD)
    self.Parent = parentScreenGui
    self.OnAction = onAction
    self.DrawerOpen = false

    self:CreateUI()
    return self
end

function HUD:CreateUI()
    local hudContainer = Instance.new("Frame")
    hudContainer.Name = "HUD"
    hudContainer.Size = UDim2.new(1, 0, 1, 0)
    hudContainer.BackgroundTransparency = 1
    hudContainer.Parent = self.Parent
    self.Container = hudContainer

    self:CreateLeftMenu()
    self:CreateRightMenu()
    self:CreateBottomLeftStats()
    self:CreateBottomRightEvent()
    self:CreateRightPetDrawer()
end

-- 1. LEFT MENU: [🛒 SHOP] [📖 INDEX] [🟢 Slow Mode]
function HUD:CreateLeftMenu()
    local leftMenu = Instance.new("Frame")
    leftMenu.Name = "LeftMenu"
    leftMenu.Size = UDim2.new(0, 140, 0, 170)
    leftMenu.Position = UDim2.new(0, 14, 0.45, -85)
    leftMenu.BackgroundTransparency = 1
    leftMenu.Parent = self.Container

    local list = Instance.new("UIListLayout")
    list.FillDirection = Enum.FillDirection.Vertical
    list.Padding = UDim.new(0, 8)
    list.Parent = leftMenu

    -- [🛒 SHOP] Button (Bright Green)
    UIUtils.CreateSimulatorButton({
        Name = "ShopButton",
        Size = UDim2.new(0, 130, 0, 44),
        BgColor = UIConfig.Colors.Shop,
        IconAsset = UIConfig.Icons.Shop,
        Title = "Shop",
        Parent = leftMenu,
        OnClick = function()
            if self.OnAction then self.OnAction("OpenShop") end
        end
    })

    -- [📖 INDEX] Button (Bright Cyan)
    UIUtils.CreateSimulatorButton({
        Name = "IndexButton",
        Size = UDim2.new(0, 130, 0, 44),
        BgColor = UIConfig.Colors.Index,
        IconAsset = UIConfig.Icons.Index,
        Title = "Index",
        Parent = leftMenu,
        OnClick = function()
            if self.OnAction then self.OnAction("OpenIndex") end
        end
    })

    -- [🟢 Slow Mode] Toggle Frame
    local slowMode = Instance.new("TextButton")
    slowMode.Name = "SlowModeToggle"
    slowMode.Size = UDim2.new(0, 130, 0, 36)
    slowMode.BackgroundColor3 = UIConfig.Colors.BodyBackground
    slowMode.Text = ""
    slowMode.AutoButtonColor = false
    slowMode.Parent = leftMenu

    UIUtils.AddCorner(slowMode, UIConfig.CornerRadius.Button)
    UIUtils.AddStroke(slowMode, UIConfig.Colors.BorderBlack, UIConfig.StrokeThickness.MainButton)

    local checkbox = Instance.new("Frame")
    checkbox.Name = "Checkbox"
    checkbox.Size = UDim2.new(0, 22, 0, 22)
    checkbox.Position = UDim2.new(0, 8, 0.5, -11)
    checkbox.BackgroundColor3 = UIConfig.Colors.Shop
    checkbox.Parent = slowMode
    UIUtils.AddCorner(checkbox, UDim.new(0, 4))
    UIUtils.AddStroke(checkbox, UIConfig.Colors.BorderBlack, 2)

    local slowText = Instance.new("TextLabel")
    slowText.Size = UDim2.new(1, -38, 1, 0)
    slowText.Position = UDim2.new(0, 36, 0, 0)
    slowText.BackgroundTransparency = 1
    slowText.Font = UIConfig.Fonts.Body
    slowText.TextSize = 13
    slowText.TextColor3 = UIConfig.Colors.TextWhite
    slowText.TextStrokeColor3 = UIConfig.Colors.BorderBlack
    slowText.TextStrokeTransparency = 0
    slowText.TextXAlignment = Enum.TextXAlignment.Left
    slowText.Text = "Slow Mode"
    slowText.Parent = slowMode
end

-- 2. RIGHT MENU: [🥚 EGG] [🐾 PETS]
function HUD:CreateRightMenu()
    local rightMenu = Instance.new("Frame")
    rightMenu.Name = "RightMenu"
    rightMenu.Size = UDim2.new(0, 56, 0, 120)
    rightMenu.Position = UDim2.new(1, -68, 0.38, 0)
    rightMenu.BackgroundTransparency = 1
    rightMenu.Parent = self.Container

    local list = Instance.new("UIListLayout")
    list.FillDirection = Enum.FillDirection.Vertical
    list.Padding = UDim.new(0, 10)
    list.Parent = rightMenu

    -- Egg Button
    local eggBtn = Instance.new("ImageButton")
    eggBtn.Name = "EggButton"
    eggBtn.Size = UDim2.new(0, 52, 0, 52)
    eggBtn.BackgroundColor3 = UIConfig.Colors.Egg
    eggBtn.Image = UIConfig.Icons.Egg
    eggBtn.ScaleType = Enum.ScaleType.Fit
    eggBtn.Parent = rightMenu
    UIUtils.AddCorner(eggBtn, UIConfig.CornerRadius.Button)
    UIUtils.AddStroke(eggBtn, UIConfig.Colors.BorderBlack, UIConfig.StrokeThickness.MainButton)
    UIUtils.AddPadding(eggBtn, 6, 6, 6, 6)

    eggBtn.MouseButton1Click:Connect(function()
        self:TogglePetDrawer()
    end)

    -- Pets Button
    local petsBtn = Instance.new("ImageButton")
    petsBtn.Name = "PetsButton"
    petsBtn.Size = UDim2.new(0, 52, 0, 52)
    petsBtn.BackgroundColor3 = UIConfig.Colors.Pets
    petsBtn.Image = UIConfig.Icons.Pets
    petsBtn.ScaleType = Enum.ScaleType.Fit
    petsBtn.Parent = rightMenu
    UIUtils.AddCorner(petsBtn, UIConfig.CornerRadius.Button)
    UIUtils.AddStroke(petsBtn, UIConfig.Colors.BorderBlack, UIConfig.StrokeThickness.MainButton)
    UIUtils.AddPadding(petsBtn, 6, 6, 6, 6)

    petsBtn.MouseButton1Click:Connect(function()
        self:TogglePetDrawer()
    end)
end

-- 3. BOTTOM LEFT STATS: 👟 1.2B (x4) & 💵 $16.4T (Không dùng card trắng!)
function HUD:CreateBottomLeftStats()
    local statsFrame = Instance.new("Frame")
    statsFrame.Name = "Stats"
    statsFrame.Size = UDim2.new(0, 320, 0, 80)
    statsFrame.Position = UDim2.new(0, 16, 1, -96)
    statsFrame.BackgroundTransparency = 1
    statsFrame.Parent = self.Container

    -- Speed Stat Row
    local speedRow = Instance.new("Frame")
    speedRow.Name = "SpeedStat"
    speedRow.Size = UDim2.new(1, 0, 0, 38)
    speedRow.BackgroundTransparency = 1
    speedRow.Parent = statsFrame

    local speedIcon = Instance.new("ImageLabel")
    speedIcon.Name = "SpeedIcon"
    speedIcon.Size = UDim2.new(0, 34, 0, 34)
    speedIcon.Position = UDim2.new(0, 0, 0, 2)
    speedIcon.BackgroundTransparency = 1
    speedIcon.Image = UIConfig.Icons.Speed
    speedIcon.ScaleType = Enum.ScaleType.Fit
    speedIcon.Parent = speedRow

    local speedText = Instance.new("TextLabel")
    speedText.Name = "SpeedValue"
    speedText.Size = UDim2.new(1, -42, 1, 0)
    speedText.Position = UDim2.new(0, 42, 0, 0)
    speedText.BackgroundTransparency = 1
    speedText.Font = UIConfig.Fonts.HeroTitle
    speedText.TextSize = 24
    speedText.TextColor3 = UIConfig.Colors.SpeedStat
    speedText.TextStrokeColor3 = UIConfig.Colors.BorderBlack
    speedText.TextStrokeTransparency = 0
    speedText.TextXAlignment = Enum.TextXAlignment.Left
    speedText.Text = "1.2B (x4)"
    speedText.Parent = speedRow
    self.SpeedLabel = speedText

    -- Money Stat Row
    local moneyRow = Instance.new("Frame")
    moneyRow.Name = "MoneyStat"
    moneyRow.Size = UDim2.new(1, 0, 0, 38)
    moneyRow.Position = UDim2.new(0, 0, 0, 40)
    moneyRow.BackgroundTransparency = 1
    moneyRow.Parent = statsFrame

    local moneyIcon = Instance.new("ImageLabel")
    moneyIcon.Name = "MoneyIcon"
    moneyIcon.Size = UDim2.new(0, 34, 0, 34)
    moneyIcon.Position = UDim2.new(0, 0, 0, 2)
    moneyIcon.BackgroundTransparency = 1
    moneyIcon.Image = UIConfig.Icons.Money
    moneyIcon.ScaleType = Enum.ScaleType.Fit
    moneyIcon.Parent = moneyRow

    local moneyText = Instance.new("TextLabel")
    moneyText.Name = "MoneyValue"
    moneyText.Size = UDim2.new(1, -42, 1, 0)
    moneyText.Position = UDim2.new(0, 42, 0, 0)
    moneyText.BackgroundTransparency = 1
    moneyText.Font = UIConfig.Fonts.HeroTitle
    moneyText.TextSize = 24
    moneyText.TextColor3 = UIConfig.Colors.MoneyStat
    moneyText.TextStrokeColor3 = UIConfig.Colors.BorderBlack
    moneyText.TextStrokeTransparency = 0
    moneyText.TextXAlignment = Enum.TextXAlignment.Left
    moneyText.Text = "$16.4T"
    moneyText.Parent = moneyRow
    self.MoneyLabel = moneyText
end

-- 4. BOTTOM RIGHT EVENT: 🌙 in 29s
function HUD:CreateBottomRightEvent()
    local eventPill = Instance.new("Frame")
    eventPill.Name = "EventTimer"
    eventPill.Size = UDim2.new(0, 130, 0, 36)
    eventPill.Position = UDim2.new(1, -144, 1, -50)
    eventPill.BackgroundColor3 = UIConfig.Colors.BodyBackground
    eventPill.BackgroundTransparency = 0.3
    eventPill.Parent = self.Container

    UIUtils.AddCorner(eventPill, UDim.new(0, 18))
    UIUtils.AddStroke(eventPill, UIConfig.Colors.BorderBlack, 2)

    local txt = Instance.new("TextLabel")
    txt.Size = UDim2.new(1, 0, 1, 0)
    txt.BackgroundTransparency = 1
    txt.Font = UIConfig.Fonts.ButtonTitle
    txt.TextSize = 15
    txt.TextColor3 = UIConfig.Colors.TextWhite
    txt.TextStrokeColor3 = UIConfig.Colors.BorderBlack
    txt.TextStrokeTransparency = 0
    txt.Text = "🌙 in 29s"
    txt.Parent = eventPill
end

-- 5. RIGHT PET DRAWER (15/15 Active, Pet list với Unequip đỏ, Equip Best xanh)
function HUD:CreateRightPetDrawer()
    local drawer = Instance.new("Frame")
    drawer.Name = "RightDrawer"
    drawer.Size = UDim2.new(0, 310, 0, 340)
    drawer.Position = UDim2.new(1, -320, 0.48, -170)
    drawer.BackgroundColor3 = UIConfig.Colors.BodyBackground
    drawer.Visible = true
    drawer.Parent = self.Container
    self.DrawerFrame = drawer

    UIUtils.AddCorner(drawer, UIConfig.CornerRadius.Popup)
    UIUtils.AddStroke(drawer, UIConfig.Colors.BorderBlack, UIConfig.StrokeThickness.Popup)
    UIUtils.AddStudPattern(drawer, 0.9)

    -- Toggle Arrow Button [>] (Red square)
    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Name = "ToggleDrawerBtn"
    toggleBtn.Size = UDim2.new(0, 38, 0, 38)
    toggleBtn.Position = UDim2.new(0, -48, 0.45, -19)
    toggleBtn.BackgroundColor3 = UIConfig.Colors.Close
    toggleBtn.Text = ">"
    toggleBtn.Font = UIConfig.Fonts.HeroTitle
    toggleBtn.TextSize = 22
    toggleBtn.TextColor3 = UIConfig.Colors.TextWhite
    toggleBtn.TextStrokeColor3 = UIConfig.Colors.BorderBlack
    toggleBtn.TextStrokeTransparency = 0
    toggleBtn.Parent = drawer

    UIUtils.AddCorner(toggleBtn, UDim.new(0, 6))
    UIUtils.AddStroke(toggleBtn, UIConfig.Colors.BorderBlack, 3)

    toggleBtn.MouseButton1Click:Connect(function()
        self:TogglePetDrawer()
    end)
    self.DrawerToggleBtn = toggleBtn

    -- Drawer Header Bar (Beige wooden texture style)
    local header = Instance.new("Frame")
    header.Name = "DrawerHeader"
    header.Size = UDim2.new(1, 0, 0, 44)
    header.BackgroundColor3 = UIConfig.Colors.HeaderBeige
    header.Parent = drawer
    UIUtils.AddCorner(header, UIConfig.CornerRadius.Popup)
    UIUtils.AddStroke(header, UIConfig.Colors.BorderBlack, 2.5)

    local activeLabel = Instance.new("TextLabel")
    activeLabel.Size = UDim2.new(0, 130, 1, 0)
    activeLabel.Position = UDim2.new(0, 12, 0, 0)
    activeLabel.BackgroundTransparency = 1
    activeLabel.Font = UIConfig.Fonts.HeroTitle
    activeLabel.TextSize = 16
    activeLabel.TextColor3 = UIConfig.Colors.TextWhite
    activeLabel.TextStrokeColor3 = UIConfig.Colors.BorderBlack
    activeLabel.TextStrokeTransparency = 0
    activeLabel.TextXAlignment = Enum.TextXAlignment.Left
    activeLabel.Text = "15/15 Active"
    activeLabel.Parent = header

    -- +1 EQUIP [$25T] Red Button
    local addEquipBtn = Instance.new("TextButton")
    addEquipBtn.Name = "AddEquipBtn"
    addEquipBtn.Size = UDim2.new(0, 130, 0, 30)
    addEquipBtn.Position = UDim2.new(1, -138, 0.5, -15)
    addEquipBtn.BackgroundColor3 = UIConfig.Colors.Close
    addEquipBtn.Text = "+1 EQUIP [$25T]"
    addEquipBtn.Font = UIConfig.Fonts.ButtonTitle
    addEquipBtn.TextSize = 11
    addEquipBtn.TextColor3 = UIConfig.Colors.TextWhite
    addEquipBtn.TextStrokeColor3 = UIConfig.Colors.BorderBlack
    addEquipBtn.TextStrokeTransparency = 0
    addEquipBtn.Parent = header
    UIUtils.AddCorner(addEquipBtn, UDim.new(0, 4))
    UIUtils.AddStroke(addEquipBtn, UIConfig.Colors.BorderBlack, 2)

    -- Pet Scroll List
    local scroll = Instance.new("ScrollingFrame")
    scroll.Name = "PetList"
    scroll.Size = UDim2.new(1, -16, 1, -100)
    scroll.Position = UDim2.new(0, 8, 0, 50)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 4
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.Parent = drawer

    local list = Instance.new("UIListLayout")
    list.Padding = UDim.new(0, 6)
    list.Parent = scroll

    -- Sample Pets matching screenshot
    local pets = {
        { Name = "Unicorn", Stat = "$763.9M/s", Icon = UIConfig.Icons.UnicornPet },
        { Name = "Oni Tiger", Stat = "$677M/s", Icon = UIConfig.Icons.TigerPet },
        { Name = "Phoenix", Stat = "$84.7M/s", Icon = UIConfig.Icons.PhoenixPet },
        { Name = "Tralaledon", Stat = "$30.3M/s", Icon = UIConfig.Icons.Pets },
    }

    for _, pet in ipairs(pets) do
        local row = Instance.new("Frame")
        row.Name = "PetRow_" .. pet.Name
        row.Size = UDim2.new(1, -6, 0, 52)
        row.BackgroundColor3 = UIConfig.Colors.CardBackground
        row.Parent = scroll
        UIUtils.AddCorner(row, UIConfig.CornerRadius.Card)
        UIUtils.AddStroke(row, UIConfig.Colors.BorderBlack, UIConfig.StrokeThickness.Card)

        -- Icon Thumbnail
        local thumb = Instance.new("ImageLabel")
        thumb.Size = UDim2.new(0, 40, 0, 40)
        thumb.Position = UDim2.new(0, 6, 0.5, -20)
        thumb.BackgroundColor3 = UIConfig.Colors.CardBackgroundAlt
        thumb.Image = pet.Icon
        thumb.ScaleType = Enum.ScaleType.Fit
        thumb.Parent = row
        UIUtils.AddCorner(thumb, UDim.new(0, 4))
        UIUtils.AddStroke(thumb, UIConfig.Colors.BorderBlack, 1.5)

        -- Pet Info
        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(1, -145, 1, 0)
        nameLabel.Position = UDim2.new(0, 52, 0, 0)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Font = UIConfig.Fonts.ButtonTitle
        nameLabel.TextSize = 12
        nameLabel.TextColor3 = UIConfig.Colors.SpeedStat
        nameLabel.TextStrokeColor3 = UIConfig.Colors.BorderBlack
        nameLabel.TextStrokeTransparency = 0
        nameLabel.TextXAlignment = Enum.TextXAlignment.Left
        nameLabel.Text = pet.Name .. " (" .. pet.Stat .. ")"
        nameLabel.Parent = row

        -- Unequip Button (Strong Red)
        local unequipBtn = Instance.new("TextButton")
        unequipBtn.Name = "UnequipBtn"
        unequipBtn.Size = UDim2.new(0, 78, 0, 32)
        unequipBtn.Position = UDim2.new(1, -84, 0.5, -16)
        unequipBtn.BackgroundColor3 = UIConfig.Colors.Unequip
        unequipBtn.Text = "Unequip"
        unequipBtn.Font = UIConfig.Fonts.HeroTitle
        unequipBtn.TextSize = 13
        unequipBtn.TextColor3 = UIConfig.Colors.TextWhite
        unequipBtn.TextStrokeColor3 = UIConfig.Colors.BorderBlack
        unequipBtn.TextStrokeTransparency = 0
        unequipBtn.Parent = row
        UIUtils.AddCorner(unequipBtn, UDim.new(0, 4))
        UIUtils.AddStroke(unequipBtn, UIConfig.Colors.BorderBlack, 2)
    end

    -- Bottom Equip Best Button (Bright Lime Green)
    local equipBestBtn = Instance.new("TextButton")
    equipBestBtn.Name = "EquipBestBtn"
    equipBestBtn.Size = UDim2.new(0, 160, 0, 36)
    equipBestBtn.Position = UDim2.new(1, -168, 1, -42)
    equipBestBtn.BackgroundColor3 = UIConfig.Colors.EquipBest
    equipBestBtn.Text = "Equip Best"
    equipBestBtn.Font = UIConfig.Fonts.HeroTitle
    equipBestBtn.TextSize = 16
    equipBestBtn.TextColor3 = UIConfig.Colors.TextWhite
    equipBestBtn.TextStrokeColor3 = UIConfig.Colors.BorderBlack
    equipBestBtn.TextStrokeTransparency = 0
    equipBestBtn.Parent = drawer
    UIUtils.AddCorner(equipBestBtn, UDim.new(0, 6))
    UIUtils.AddStroke(equipBestBtn, UIConfig.Colors.BorderBlack, 3)
end

function HUD:TogglePetDrawer()
    self.DrawerOpen = not self.DrawerOpen
    if self.DrawerFrame then
        self.DrawerFrame.Visible = self.DrawerOpen
    end
    if self.DrawerToggleBtn then
        self.DrawerToggleBtn.Text = self.DrawerOpen and ">" or "<"
    end
end

function HUD:UpdateStats(speedText: string, moneyText: string)
    if self.SpeedLabel then self.SpeedLabel.Text = speedText end
    if self.MoneyLabel then self.MoneyLabel.Text = moneyText end
end

return HUD
