--!strict
--[[
    IndexMenu.luau
    Giao diện Pet Index bám sát 100% Simulator Screenshot Reference:
    - Header: Bright Cyan với chữ "Pet Index" + Nút [X] đỏ
    - Cột Trái: Danh sách World banners
    - Cột Giữa: Grid Pets (Unlocked có ảnh, Locked có silhouette ???)
    - Cột Phải: Selected Pet Preview, Rarity, Reward & Nút CLAIM
    - Thanh Dưới: Tiến độ "Unlocked 35/86"
]]

local IndexMenu = {}
IndexMenu.__index = IndexMenu

local UIConfig = require(script.Parent.Parent.UIConfig)
local UIUtils = require(script.Parent.Parent.UIUtils)

function IndexMenu.new(parentScreenGui: ScreenGui)
    local self = setmetatable({}, IndexMenu)
    self.Parent = parentScreenGui
    self.IsOpen = false

    self:CreateUI()
    return self
end

function IndexMenu:CreateUI()
    local overlay = Instance.new("TextButton")
    overlay.Name = "IndexOverlay"
    overlay.Size = UDim2.new(1, 0, 1, 0)
    overlay.BackgroundColor3 = UIConfig.Colors.OverlayScrim
    overlay.BackgroundTransparency = 0.5
    overlay.Text = ""
    overlay.Visible = false
    overlay.Parent = self.Parent
    self.Overlay = overlay

    local modal = Instance.new("Frame")
    modal.Name = "IndexFrame"
    modal.Size = UDim2.new(0, 720, 0, 480)
    modal.Position = UDim2.new(0.5, -360, 0.5, -240)
    modal.BackgroundColor3 = UIConfig.Colors.BodyBackground
    modal.ClipsDescendants = true
    modal.Visible = false
    modal.Parent = self.Parent
    self.Modal = modal

    UIUtils.AddCorner(modal, UIConfig.CornerRadius.Popup)
    UIUtils.AddStroke(modal, UIConfig.Colors.BorderBlack, UIConfig.StrokeThickness.Popup)
    UIUtils.AddStudPattern(modal, 0.92)

    -- 1. HEADER (Bright Cyan)
    local header = Instance.new("Frame")
    header.Name = "IndexHeader"
    header.Size = UDim2.new(1, 0, 0, 52)
    header.BackgroundColor3 = UIConfig.Colors.Index
    header.Parent = modal
    UIUtils.AddCorner(header, UIConfig.CornerRadius.Popup)
    UIUtils.AddStroke(header, UIConfig.Colors.BorderBlack, 3)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -70, 1, 0)
    title.Position = UDim2.new(0, 16, 0, 0)
    title.BackgroundTransparency = 1
    title.Font = UIConfig.Fonts.HeroTitle
    title.TextSize = 26
    title.TextColor3 = UIConfig.Colors.TextWhite
    title.TextStrokeColor3 = UIConfig.Colors.BorderBlack
    title.TextStrokeTransparency = 0
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Text = "Pet Index"
    title.Parent = header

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

    closeBtn.MouseButton1Click:Connect(function() self:Close() end)
    overlay.MouseButton1Click:Connect(function() self:Close() end)

    -- 2. MAIN BODY 3-COLUMNS
    local body = Instance.new("Frame")
    body.Size = UDim2.new(1, -24, 1, -110)
    body.Position = UDim2.new(0, 12, 0, 60)
    body.BackgroundTransparency = 1
    body.Parent = modal

    -- LEFT COLUMN: World Banners
    local leftCol = Instance.new("ScrollingFrame")
    leftCol.Name = "WorldList"
    leftCol.Size = UDim2.new(0, 160, 1, 0)
    leftCol.BackgroundColor3 = UIConfig.Colors.CardBackground
    leftCol.ScrollBarThickness = 4
    leftCol.Parent = body
    UIUtils.AddCorner(leftCol, UIConfig.CornerRadius.Card)
    UIUtils.AddStroke(leftCol, UIConfig.Colors.BorderBlack, 2)

    local worldLayout = Instance.new("UIListLayout")
    worldLayout.Padding = UDim.new(0, 6)
    worldLayout.Parent = leftCol
    UIUtils.AddPadding(leftCol, 6, 6, 6, 6)

    local worlds = { "Grassland", "Desert", "Cyber World", "Lava Volcano", "Cosmic Galaxy" }
    for i, w in ipairs(worlds) do
        local wBtn = Instance.new("TextButton")
        wBtn.Size = UDim2.new(1, 0, 0, 42)
        wBtn.BackgroundColor3 = (i == 1) and UIConfig.Colors.Index or UIConfig.Colors.BodyBackground
        wBtn.Text = "🌍 " .. w
        wBtn.Font = UIConfig.Fonts.ButtonTitle
        wBtn.TextSize = 12
        wBtn.TextColor3 = UIConfig.Colors.TextWhite
        wBtn.TextStrokeColor3 = UIConfig.Colors.BorderBlack
        wBtn.TextStrokeTransparency = 0
        wBtn.Parent = leftCol
        UIUtils.AddCorner(wBtn, UDim.new(0, 4))
        UIUtils.AddStroke(wBtn, UIConfig.Colors.BorderBlack, 1.5)
    end

    -- CENTER COLUMN: Pet Grid
    local centerCol = Instance.new("ScrollingFrame")
    centerCol.Name = "PetGridScroll"
    centerCol.Size = UDim2.new(1, -380, 1, 0)
    centerCol.Position = UDim2.new(0, 170, 0, 0)
    centerCol.BackgroundColor3 = UIConfig.Colors.CardBackground
    centerCol.ScrollBarThickness = 4
    centerCol.Parent = body
    UIUtils.AddCorner(centerCol, UIConfig.CornerRadius.Card)
    UIUtils.AddStroke(centerCol, UIConfig.Colors.BorderBlack, 2)

    local grid = Instance.new("UIGridLayout")
    grid.CellSize = UDim2.new(0, 68, 0, 68)
    grid.CellPadding = UDim2.new(0, 6, 0, 6)
    grid.Parent = centerCol
    UIUtils.AddPadding(centerCol, 8, 8, 8, 8)

    for i = 1, 16 do
        local isUnlocked = (i <= 6)
        local slot = Instance.new("Frame")
        slot.BackgroundColor3 = isUnlocked and UIConfig.Colors.BodyBackground or Color3.fromRGB(20, 22, 28)
        slot.Parent = centerCol
        UIUtils.AddCorner(slot, UDim.new(0, 6))
        UIUtils.AddStroke(slot, UIConfig.Colors.BorderBlack, 1.5)

        if isUnlocked then
            local pImg = Instance.new("ImageLabel")
            pImg.Size = UDim2.new(1, -12, 1, -12)
            pImg.Position = UDim2.new(0, 6, 0, 6)
            pImg.BackgroundTransparency = 1
            pImg.Image = UIConfig.Icons.UnicornPet
            pImg.ScaleType = Enum.ScaleType.Fit
            pImg.Parent = slot
        else
            local lockLbl = Instance.new("TextLabel")
            lockLbl.Size = UDim2.new(1, 0, 1, 0)
            lockLbl.BackgroundTransparency = 1
            lockLbl.Font = UIConfig.Fonts.HeroTitle
            lockLbl.TextSize = 20
            lockLbl.TextColor3 = UIConfig.Colors.TextMuted
            lockLbl.TextStrokeColor3 = UIConfig.Colors.BorderBlack
            lockLbl.TextStrokeTransparency = 0
            lockLbl.Text = "???"
            lockLbl.Parent = slot
        end
    end

    -- RIGHT COLUMN: Selected Pet Preview & Claim
    local rightCol = Instance.new("Frame")
    rightCol.Name = "PetPreview"
    rightCol.Size = UDim2.new(0, 190, 1, 0)
    rightCol.Position = UDim2.new(1, -190, 0, 0)
    rightCol.BackgroundColor3 = UIConfig.Colors.CardBackground
    rightCol.Parent = body
    UIUtils.AddCorner(rightCol, UIConfig.CornerRadius.Card)
    UIUtils.AddStroke(rightCol, UIConfig.Colors.BorderBlack, 2)

    local previewImg = Instance.new("ImageLabel")
    previewImg.Size = UDim2.new(0, 90, 0, 90)
    previewImg.Position = UDim2.new(0.5, -45, 0, 12)
    previewImg.BackgroundTransparency = 1
    previewImg.Image = UIConfig.Icons.UnicornPet
    previewImg.ScaleType = Enum.ScaleType.Fit
    previewImg.Parent = rightCol

    local pName = Instance.new("TextLabel")
    pName.Size = UDim2.new(1, 0, 0, 24)
    pName.Position = UDim2.new(0, 0, 0, 110)
    pName.BackgroundTransparency = 1
    pName.Font = UIConfig.Fonts.HeroTitle
    pName.TextSize = 16
    pName.TextColor3 = UIConfig.Colors.SpeedStat
    pName.TextStrokeColor3 = UIConfig.Colors.BorderBlack
    pName.TextStrokeTransparency = 0
    pName.Text = "Unicorn"
    pName.Parent = rightCol

    local rarityBadge = Instance.new("TextLabel")
    rarityBadge.Size = UDim2.new(0, 110, 0, 22)
    rarityBadge.Position = UDim2.new(0.5, -55, 0, 138)
    rarityBadge.BackgroundColor3 = UIConfig.Colors.Passes
    rarityBadge.Font = UIConfig.Fonts.ButtonTitle
    rarityBadge.TextSize = 11
    rarityBadge.TextColor3 = UIConfig.Colors.TextBlack
    rarityBadge.Text = "LEGENDARY"
    rarityBadge.Parent = rightCol
    UIUtils.AddCorner(rarityBadge, UDim.new(0, 4))
    UIUtils.AddStroke(rarityBadge, UIConfig.Colors.BorderBlack, 1.5)

    local rewardLbl = Instance.new("TextLabel")
    rewardLbl.Size = UDim2.new(1, -16, 0, 36)
    rewardLbl.Position = UDim2.new(0, 8, 0, 170)
    rewardLbl.BackgroundTransparency = 1
    rewardLbl.Font = UIConfig.Fonts.Body
    rewardLbl.TextSize = 12
    rewardLbl.TextColor3 = UIConfig.Colors.MoneyStat
    rewardLbl.TextStrokeColor3 = UIConfig.Colors.BorderBlack
    rewardLbl.TextStrokeTransparency = 0
    rewardLbl.Text = "Reward:\n+15% All Multiplier"
    rewardLbl.Parent = rightCol

    local claimBtn = Instance.new("TextButton")
    claimBtn.Size = UDim2.new(1, -24, 0, 36)
    claimBtn.Position = UDim2.new(0, 12, 1, -46)
    claimBtn.BackgroundColor3 = UIConfig.Colors.EquipBest
    claimBtn.Text = "CLAIM"
    claimBtn.Font = UIConfig.Fonts.HeroTitle
    claimBtn.TextSize = 16
    claimBtn.TextColor3 = UIConfig.Colors.TextWhite
    claimBtn.TextStrokeColor3 = UIConfig.Colors.BorderBlack
    claimBtn.TextStrokeTransparency = 0
    claimBtn.Parent = rightCol
    UIUtils.AddCorner(claimBtn, UDim.new(0, 6))
    UIUtils.AddStroke(claimBtn, UIConfig.Colors.BorderBlack, 2.5)

    -- 3. BOTTOM PROGRESS BAR: Unlocked 35/86
    local bottomBar = Instance.new("Frame")
    bottomBar.Name = "BottomProgress"
    bottomBar.Size = UDim2.new(1, -24, 0, 36)
    bottomBar.Position = UDim2.new(0, 12, 1, -44)
    bottomBar.BackgroundColor3 = UIConfig.Colors.CardBackground
    bottomBar.Parent = modal
    UIUtils.AddCorner(bottomBar, UIConfig.CornerRadius.Card)
    UIUtils.AddStroke(bottomBar, UIConfig.Colors.BorderBlack, 2)

    local progressText = Instance.new("TextLabel")
    progressText.Size = UDim2.new(1, 0, 1, 0)
    progressText.BackgroundTransparency = 1
    progressText.Font = UIConfig.Fonts.HeroTitle
    progressText.TextSize = 14
    progressText.TextColor3 = UIConfig.Colors.TextWhite
    progressText.TextStrokeColor3 = UIConfig.Colors.BorderBlack
    progressText.TextStrokeTransparency = 0
    progressText.Text = "⭐ Unlocked 35/86 Pets (40%)"
    progressText.Parent = bottomBar
end

function IndexMenu:Open()
    self.IsOpen = true
    self.Overlay.Visible = true
    self.Modal.Visible = true
end

function IndexMenu:Close()
    self.IsOpen = false
    self.Overlay.Visible = false
    self.Modal.Visible = false
end

function IndexMenu:Toggle()
    if self.IsOpen then self:Close() else self:Open() end
end

return IndexMenu
