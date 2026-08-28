--!strict
--[[
    ShopMenu.luau
    Cửa hàng Shop bám sát 100% Simulator Screenshot Reference:
    - Header: Bright Green với chữ "Shop" lớn + Nút [X] đỏ vuông viền đen dày
    - Body: Dark Charcoal có texture gạch studs nhẹ
    - Featured Egg Banner (BRAINROT EGG, pet drop rates %, 4 nút Buy 50/10/3/1)
    - Passes Section (x2 Growth Rainbow, x2 Money Gold)
    - Speed Section (Boots upgrades)
]]

local ShopMenu = {}
ShopMenu.__index = ShopMenu

local UIConfig = require(script.Parent.Parent.UIConfig)
local UIUtils = require(script.Parent.Parent.UIUtils)

function ShopMenu.new(parentScreenGui: ScreenGui, onPurchase: ((item: string) -> ())?)
    local self = setmetatable({}, ShopMenu)
    self.Parent = parentScreenGui
    self.OnPurchase = onPurchase
    self.IsOpen = false

    self:CreateUI()
    return self
end

function ShopMenu:CreateUI()
    -- Overlay Scrim
    local overlay = Instance.new("TextButton")
    overlay.Name = "ShopOverlay"
    overlay.Size = UDim2.new(1, 0, 1, 0)
    overlay.BackgroundColor3 = UIConfig.Colors.OverlayScrim
    overlay.BackgroundTransparency = 0.5
    overlay.Text = ""
    overlay.Visible = false
    overlay.Parent = self.Parent
    self.Overlay = overlay

    -- Main Popup Modal
    local modal = Instance.new("Frame")
    modal.Name = "ShopFrame"
    modal.Size = UDim2.new(0, 640, 0, 480)
    modal.Position = UDim2.new(0.5, -320, 0.5, -240)
    modal.BackgroundColor3 = UIConfig.Colors.BodyBackground
    modal.ClipsDescendants = true
    modal.Visible = false
    modal.Parent = self.Parent
    self.Modal = modal

    UIUtils.AddCorner(modal, UIConfig.CornerRadius.Popup)
    UIUtils.AddStroke(modal, UIConfig.Colors.BorderBlack, UIConfig.StrokeThickness.Popup)
    UIUtils.AddStudPattern(modal, 0.92)

    -- 1. HEADER (Bright Green + White Title + Red Close Button [X])
    local header = Instance.new("Frame")
    header.Name = "ShopHeader"
    header.Size = UDim2.new(1, 0, 0, 52)
    header.BackgroundColor3 = UIConfig.Colors.Shop
    header.Parent = modal
    UIUtils.AddCorner(header, UIConfig.CornerRadius.Popup)
    UIUtils.AddStroke(header, UIConfig.Colors.BorderBlack, 3)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -70, 1, 0)
    title.Position = UDim2.new(0, 16, 0, 0)
    title.BackgroundTransparency = 1
    title.Font = UIConfig.Fonts.HeroTitle
    title.TextSize = 28
    title.TextColor3 = UIConfig.Colors.TextWhite
    title.TextStrokeColor3 = UIConfig.Colors.BorderBlack
    title.TextStrokeTransparency = 0
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Text = "Shop"
    title.Parent = header

    -- Red Square Close Button [X]
    local closeBtn = Instance.new("TextButton")
    closeBtn.Name = "CloseBtn"
    closeBtn.Size = UDim2.new(0, 38, 0, 38)
    closeBtn.Position = UDim2.new(1, -44, 0.5, -19)
    closeBtn.BackgroundColor3 = UIConfig.Colors.Close
    closeBtn.Text = "X"
    closeBtn.Font = UIConfig.Fonts.HeroTitle
    closeBtn.TextSize = 22
    closeBtn.TextColor3 = UIConfig.Colors.TextWhite
    closeBtn.TextStrokeColor3 = UIConfig.Colors.BorderBlack
    closeBtn.TextStrokeTransparency = 0
    closeBtn.Parent = header
    UIUtils.AddCorner(closeBtn, UDim.new(0, 6))
    UIUtils.AddStroke(closeBtn, UIConfig.Colors.BorderBlack, 3)

    closeBtn.MouseButton1Click:Connect(function()
        self:Close()
    end)
    overlay.MouseButton1Click:Connect(function()
        self:Close()
    end)

    -- 2. SCROLLABLE BODY
    local scroll = Instance.new("ScrollingFrame")
    scroll.Name = "ShopScroll"
    scroll.Size = UDim2.new(1, -24, 1, -64)
    scroll.Position = UDim2.new(0, 12, 0, 58)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 6
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.Parent = modal

    local list = Instance.new("UIListLayout")
    list.Padding = UDim.new(0, 14)
    list.HorizontalAlignment = Enum.HorizontalAlignment.Center
    list.Parent = scroll

    -- SECTION A: FEATURED EGG BANNER ("BRAINROT EGG")
    self:CreateFeaturedEggBanner(scroll)

    -- SECTION B: PASSES SECTION
    self:CreatePassesSection(scroll)

    -- SECTION C: SPEED SECTION
    self:CreateSpeedSection(scroll)
end

function ShopMenu:CreateFeaturedEggBanner(parent: ScrollingFrame)
    local eggCard = Instance.new("Frame")
    eggCard.Name = "FeaturedEggCard"
    eggCard.Size = UDim2.new(1, -6, 0, 200)
    eggCard.BackgroundColor3 = Color3.fromRGB(245, 175, 50)
    eggCard.Parent = parent
    UIUtils.AddCorner(eggCard, UIConfig.CornerRadius.Card)
    UIUtils.AddStroke(eggCard, UIConfig.Colors.BorderBlack, 3)

    -- Top Badge & Title Row
    local badge = Instance.new("Frame")
    badge.Size = UDim2.new(0, 50, 0, 24)
    badge.Position = UDim2.new(0, 10, 0, 8)
    badge.BackgroundColor3 = UIConfig.Colors.Close
    badge.Parent = eggCard
    UIUtils.AddCorner(badge, UDim.new(0, 4))
    UIUtils.AddStroke(badge, UIConfig.Colors.BorderBlack, 1.5)

    local badgeText = Instance.new("TextLabel")
    badgeText.Size = UDim2.new(1, 0, 1, 0)
    badgeText.BackgroundTransparency = 1
    badgeText.Font = UIConfig.Fonts.HeroTitle
    badgeText.TextSize = 13
    badgeText.TextColor3 = UIConfig.Colors.TextWhite
    badgeText.TextStrokeColor3 = UIConfig.Colors.BorderBlack
    badgeText.TextStrokeTransparency = 0
    badgeText.Text = "New!"
    badgeText.Parent = badge

    local eggTitle = Instance.new("TextLabel")
    eggTitle.Size = UDim2.new(0, 260, 0, 26)
    eggTitle.Position = UDim2.new(0, 66, 0, 6)
    eggTitle.BackgroundTransparency = 1
    eggTitle.Font = UIConfig.Fonts.HeroTitle
    eggTitle.TextSize = 18
    eggTitle.TextColor3 = UIConfig.Colors.TextWhite
    eggTitle.TextStrokeColor3 = UIConfig.Colors.BorderBlack
    eggTitle.TextStrokeTransparency = 0
    eggTitle.TextXAlignment = Enum.TextXAlignment.Left
    eggTitle.Text = "BRAINROT EGG"
    eggTitle.Parent = eggCard

    local timerText = Instance.new("TextLabel")
    timerText.Size = UDim2.new(0, 150, 0, 26)
    timerText.Position = UDim2.new(1, -160, 0, 6)
    timerText.BackgroundTransparency = 1
    timerText.Font = UIConfig.Fonts.ButtonTitle
    timerText.TextSize = 14
    timerText.TextColor3 = UIConfig.Colors.Close
    timerText.TextStrokeColor3 = UIConfig.Colors.BorderBlack
    timerText.TextStrokeTransparency = 0
    timerText.TextXAlignment = Enum.TextXAlignment.Right
    timerText.Text = "2d 03h 20m 17s"
    timerText.Parent = eggCard

    -- Pet Chances Row
    local petChancesFrame = Instance.new("Frame")
    petChancesFrame.Size = UDim2.new(1, -20, 0, 76)
    petChancesFrame.Position = UDim2.new(0, 10, 0, 42)
    petChancesFrame.BackgroundColor3 = Color3.fromRGB(40, 25, 10)
    petChancesFrame.BackgroundTransparency = 0.4
    petChancesFrame.Parent = eggCard
    UIUtils.AddCorner(petChancesFrame, UDim.new(0, 6))
    UIUtils.AddStroke(petChancesFrame, UIConfig.Colors.BorderBlack, 2)

    local chancesLayout = Instance.new("UIListLayout")
    chancesLayout.FillDirection = Enum.FillDirection.Horizontal
    chancesLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    chancesLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    chancesLayout.Padding = UDim.new(0, 8)
    chancesLayout.Parent = petChancesFrame

    local drops = {
        { Chance = "39%", Icon = UIConfig.Icons.Pets },
        { Chance = "25%", Icon = UIConfig.Icons.Pets },
        { Chance = "20%", Icon = UIConfig.Icons.UnicornPet },
        { Chance = "10%", Icon = UIConfig.Icons.TigerPet },
        { Chance = "5%",  Icon = UIConfig.Icons.PhoenixPet },
        { Chance = "1%",  Icon = UIConfig.Icons.Egg },
    }

    for _, drop in ipairs(drops) do
        local slot = Instance.new("Frame")
        slot.Size = UDim2.new(0, 68, 0, 62)
        slot.BackgroundColor3 = UIConfig.Colors.CardBackground
        slot.Parent = petChancesFrame
        UIUtils.AddCorner(slot, UDim.new(0, 4))
        UIUtils.AddStroke(slot, UIConfig.Colors.BorderBlack, 1.5)

        local img = Instance.new("ImageLabel")
        img.Size = UDim2.new(0, 36, 0, 36)
        img.Position = UDim2.new(0.5, -18, 0, 4)
        img.BackgroundTransparency = 1
        img.Image = drop.Icon
        img.ScaleType = Enum.ScaleType.Fit
        img.Parent = slot

        local chanceLbl = Instance.new("TextLabel")
        chanceLbl.Size = UDim2.new(1, 0, 0, 18)
        chanceLbl.Position = UDim2.new(0, 0, 1, -20)
        chanceLbl.BackgroundTransparency = 1
        chanceLbl.Font = UIConfig.Fonts.HeroTitle
        chanceLbl.TextSize = 12
        chanceLbl.TextColor3 = UIConfig.Colors.TextGold
        chanceLbl.TextStrokeColor3 = UIConfig.Colors.BorderBlack
        chanceLbl.TextStrokeTransparency = 0
        chanceLbl.Text = drop.Chance
        chanceLbl.Parent = slot
    end

    -- Buy Multipliers Row (50 Eggs, 10 Eggs, 3 Eggs, 1 Egg)
    local buyRow = Instance.new("Frame")
    buyRow.Size = UDim2.new(1, -20, 0, 52)
    buyRow.Position = UDim2.new(0, 10, 1, -62)
    buyRow.BackgroundTransparency = 1
    buyRow.Parent = eggCard

    local buyLayout = Instance.new("UIListLayout")
    buyLayout.FillDirection = Enum.FillDirection.Horizontal
    buyLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    buyLayout.Padding = UDim.new(0, 10)
    buyLayout.Parent = buyRow

    local buyButtons = {
        { Label = "50 Eggs", Price = "3150 R$", Bg = Color3.fromRGB(220, 40, 40) },
        { Label = "10 Eggs", Price = "720 R$",  Bg = UIConfig.Colors.RobuxBuy },
        { Label = "3 Eggs",  Price = "225 R$",  Bg = UIConfig.Colors.RobuxBuy },
        { Label = "1 Egg",   Price = "90 R$",   Bg = UIConfig.Colors.RobuxBuy },
    }

    for _, b in ipairs(buyButtons) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 125, 0, 46)
        btn.BackgroundColor3 = b.Bg
        btn.Text = ""
        btn.Parent = buyRow
        UIUtils.AddCorner(btn, UIConfig.CornerRadius.Button)
        UIUtils.AddStroke(btn, UIConfig.Colors.BorderBlack, 2.5)

        local pLbl = Instance.new("TextLabel")
        pLbl.Size = UDim2.new(1, 0, 0, 24)
        pLbl.Position = UDim2.new(0, 0, 0, 2)
        pLbl.BackgroundTransparency = 1
        pLbl.Font = UIConfig.Fonts.HeroTitle
        pLbl.TextSize = 15
        pLbl.TextColor3 = UIConfig.Colors.TextWhite
        pLbl.TextStrokeColor3 = UIConfig.Colors.BorderBlack
        pLbl.TextStrokeTransparency = 0
        pLbl.Text = b.Price
        pLbl.Parent = btn

        local sLbl = Instance.new("TextLabel")
        sLbl.Size = UDim2.new(1, 0, 0, 16)
        sLbl.Position = UDim2.new(0, 0, 1, -18)
        sLbl.BackgroundTransparency = 1
        sLbl.Font = UIConfig.Fonts.Body
        sLbl.TextSize = 11
        sLbl.TextColor3 = UIConfig.Colors.TextWhite
        sLbl.TextStrokeColor3 = UIConfig.Colors.BorderBlack
        sLbl.TextStrokeTransparency = 0
        sLbl.Text = b.Label
        sLbl.Parent = btn
    end
end

function ShopMenu:CreatePassesSection(parent: ScrollingFrame)
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 34)
    title.BackgroundTransparency = 1
    title.Font = UIConfig.Fonts.HeroTitle
    title.TextSize = 22
    title.TextColor3 = UIConfig.Colors.Passes
    title.TextStrokeColor3 = UIConfig.Colors.BorderBlack
    title.TextStrokeTransparency = 0
    title.Text = "PASSES"
    title.Parent = parent

    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -6, 0, 110)
    row.BackgroundTransparency = 1
    row.Parent = parent

    local rowLayout = Instance.new("UIListLayout")
    rowLayout.FillDirection = Enum.FillDirection.Horizontal
    rowLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    rowLayout.Padding = UDim.new(0, 14)
    rowLayout.Parent = row

    -- Card 1: x2 Growth
    local card1 = Instance.new("Frame")
    card1.Size = UDim2.new(0.48, 0, 1, 0)
    card1.BackgroundColor3 = Color3.fromRGB(240, 120, 180)
    card1.Parent = row
    UIUtils.AddCorner(card1, UIConfig.CornerRadius.Card)
    UIUtils.AddStroke(card1, UIConfig.Colors.BorderBlack, 2.5)

    local c1Title = Instance.new("TextLabel")
    c1Title.Size = UDim2.new(1, 0, 0, 26)
    c1Title.Position = UDim2.new(0, 0, 0, 6)
    c1Title.BackgroundTransparency = 1
    c1Title.Font = UIConfig.Fonts.HeroTitle
    c1Title.TextSize = 16
    c1Title.TextColor3 = UIConfig.Colors.TextWhite
    c1Title.TextStrokeColor3 = UIConfig.Colors.BorderBlack
    c1Title.TextStrokeTransparency = 0
    c1Title.Text = "x2 Growth"
    c1Title.Parent = card1

    local c1Desc = Instance.new("TextLabel")
    c1Desc.Size = UDim2.new(1, -90, 0, 36)
    c1Desc.Position = UDim2.new(0, 75, 0, 32)
    c1Desc.BackgroundTransparency = 1
    c1Desc.Font = UIConfig.Fonts.Body
    c1Desc.TextSize = 13
    c1Desc.TextColor3 = UIConfig.Colors.TextWhite
    c1Desc.TextStrokeColor3 = UIConfig.Colors.BorderBlack
    c1Desc.TextStrokeTransparency = 0
    c1Desc.TextXAlignment = Enum.TextXAlignment.Left
    c1Desc.Text = "Eggs Grow\nx2 faster!"
    c1Desc.Parent = card1

    local c1Buy = Instance.new("TextButton")
    c1Buy.Size = UDim2.new(0, 90, 0, 30)
    c1Buy.Position = UDim2.new(1, -100, 1, -38)
    c1Buy.BackgroundColor3 = UIConfig.Colors.RobuxBuy
    c1Buy.Font = UIConfig.Fonts.HeroTitle
    c1Buy.TextSize = 14
    c1Buy.TextColor3 = UIConfig.Colors.TextWhite
    c1Buy.TextStrokeColor3 = UIConfig.Colors.BorderBlack
    c1Buy.TextStrokeTransparency = 0
    c1Buy.Text = "421 R$"
    c1Buy.Parent = card1
    UIUtils.AddCorner(c1Buy, UDim.new(0, 4))
    UIUtils.AddStroke(c1Buy, UIConfig.Colors.BorderBlack, 2)

    -- Card 2: x2 Money
    local card2 = Instance.new("Frame")
    card2.Size = UDim2.new(0.48, 0, 1, 0)
    card2.BackgroundColor3 = Color3.fromRGB(245, 190, 60)
    card2.Parent = row
    UIUtils.AddCorner(card2, UIConfig.CornerRadius.Card)
    UIUtils.AddStroke(card2, UIConfig.Colors.BorderBlack, 2.5)

    local c2Title = Instance.new("TextLabel")
    c2Title.Size = UDim2.new(1, 0, 0, 26)
    c2Title.Position = UDim2.new(0, 0, 0, 6)
    c2Title.BackgroundTransparency = 1
    c2Title.Font = UIConfig.Fonts.HeroTitle
    c2Title.TextSize = 16
    c2Title.TextColor3 = UIConfig.Colors.TextWhite
    c2Title.TextStrokeColor3 = UIConfig.Colors.BorderBlack
    c2Title.TextStrokeTransparency = 0
    c2Title.Text = "x2 Money"
    c2Title.Parent = card2

    local c2Desc = Instance.new("TextLabel")
    c2Desc.Size = UDim2.new(1, -90, 0, 36)
    c2Desc.Position = UDim2.new(0, 75, 0, 32)
    c2Desc.BackgroundTransparency = 1
    c2Desc.Font = UIConfig.Fonts.Body
    c2Desc.TextSize = 13
    c2Desc.TextColor3 = UIConfig.Colors.TextWhite
    c2Desc.TextStrokeColor3 = UIConfig.Colors.BorderBlack
    c2Desc.TextStrokeTransparency = 0
    c2Desc.TextXAlignment = Enum.TextXAlignment.Left
    c2Desc.Text = "Get 2x\nMoney"
    c2Desc.Parent = card2

    local c2Buy = Instance.new("TextButton")
    c2Buy.Size = UDim2.new(0, 90, 0, 30)
    c2Buy.Position = UDim2.new(1, -100, 1, -38)
    c2Buy.BackgroundColor3 = UIConfig.Colors.RobuxBuy
    c2Buy.Font = UIConfig.Fonts.HeroTitle
    c2Buy.TextSize = 14
    c2Buy.TextColor3 = UIConfig.Colors.TextWhite
    c2Buy.TextStrokeColor3 = UIConfig.Colors.BorderBlack
    c2Buy.TextStrokeTransparency = 0
    c2Buy.Text = "360 R$"
    c2Buy.Parent = card2
    UIUtils.AddCorner(c2Buy, UDim.new(0, 4))
    UIUtils.AddStroke(c2Buy, UIConfig.Colors.BorderBlack, 2)
end

function ShopMenu:CreateSpeedSection(parent: ScrollingFrame)
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 34)
    title.BackgroundTransparency = 1
    title.Font = UIConfig.Fonts.HeroTitle
    title.TextSize = 22
    title.TextColor3 = UIConfig.Colors.Index
    title.TextStrokeColor3 = UIConfig.Colors.BorderBlack
    title.TextStrokeTransparency = 0
    title.Text = "SPEED BOOTS"
    title.Parent = parent

    local grid = Instance.new("Frame")
    grid.Size = UDim2.new(1, -6, 0, 120)
    grid.BackgroundTransparency = 1
    grid.Parent = parent

    local gridLayout = Instance.new("UIGridLayout")
    gridLayout.CellSize = UDim2.new(0.31, 0, 0, 110)
    gridLayout.CellPadding = UDim2.new(0.03, 0, 0, 10)
    gridLayout.Parent = grid

    local speedCards = {
        { Name = "+150K SPEED", Price = "199 R$", Icon = UIConfig.Icons.Speed },
        { Name = "+1M SPEED",   Price = "499 R$", Icon = UIConfig.Icons.Speed },
        { Name = "+10M SPEED",  Price = "999 R$", Icon = UIConfig.Icons.Speed },
    }

    for _, c in ipairs(speedCards) do
        local card = Instance.new("Frame")
        card.BackgroundColor3 = UIConfig.Colors.CardBackground
        card.Parent = grid
        UIUtils.AddCorner(card, UIConfig.CornerRadius.Card)
        UIUtils.AddStroke(card, UIConfig.Colors.BorderBlack, 2)

        local img = Instance.new("ImageLabel")
        img.Size = UDim2.new(0, 44, 0, 44)
        img.Position = UDim2.new(0.5, -22, 0, 6)
        img.BackgroundTransparency = 1
        img.Image = c.Icon
        img.ScaleType = Enum.ScaleType.Fit
        img.Parent = card

        local nameLbl = Instance.new("TextLabel")
        nameLbl.Size = UDim2.new(1, 0, 0, 20)
        nameLbl.Position = UDim2.new(0, 0, 0, 52)
        nameLbl.BackgroundTransparency = 1
        nameLbl.Font = UIConfig.Fonts.ButtonTitle
        nameLbl.TextSize = 12
        nameLbl.TextColor3 = UIConfig.Colors.Index
        nameLbl.TextStrokeColor3 = UIConfig.Colors.BorderBlack
        nameLbl.TextStrokeTransparency = 0
        nameLbl.Text = c.Name
        nameLbl.Parent = card

        local buyBtn = Instance.new("TextButton")
        buyBtn.Size = UDim2.new(1, -16, 0, 26)
        buyBtn.Position = UDim2.new(0, 8, 1, -32)
        buyBtn.BackgroundColor3 = UIConfig.Colors.RobuxBuy
        buyBtn.Font = UIConfig.Fonts.HeroTitle
        buyBtn.TextSize = 12
        buyBtn.TextColor3 = UIConfig.Colors.TextWhite
        buyBtn.TextStrokeColor3 = UIConfig.Colors.BorderBlack
        buyBtn.TextStrokeTransparency = 0
        buyBtn.Text = c.Price
        buyBtn.Parent = card
        UIUtils.AddCorner(buyBtn, UDim.new(0, 4))
        UIUtils.AddStroke(buyBtn, UIConfig.Colors.BorderBlack, 1.5)
    end
end

function ShopMenu:Open()
    self.IsOpen = true
    self.Overlay.Visible = true
    self.Modal.Visible = true
end

function ShopMenu:Close()
    self.IsOpen = false
    self.Overlay.Visible = false
    self.Modal.Visible = false
end

function ShopMenu:Toggle()
    if self.IsOpen then self:Close() else self:Open() end
end

return ShopMenu
