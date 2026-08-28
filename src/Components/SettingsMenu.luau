--!strict
--[[
    SettingsMenu.luau
    Menu Cài đặt phong cách Simulator:
    - Header: Steel Blue / Gray với chữ "Settings" lớn + Nút [X] đỏ
    - Body: Dark Charcoal có stud texture
    - Toggles: Nhạc nền, SFX, Tự động chạy, Hiệu ứng hình ảnh
]]

local SettingsMenu = {}
SettingsMenu.__index = SettingsMenu

local UIConfig = require(script.Parent.Parent.UIConfig)
local UIUtils = require(script.Parent.Parent.UIUtils)

function SettingsMenu.new(parentScreenGui: ScreenGui)
    local self = setmetatable({}, SettingsMenu)
    self.Parent = parentScreenGui
    self.IsOpen = false
    self.States = {
        Music = true,
        SFX = true,
        AutoRun = false,
        VFX = true,
    }

    self:CreateUI()
    return self
end

function SettingsMenu:CreateUI()
    local overlay = Instance.new("TextButton")
    overlay.Name = "SettingsOverlay"
    overlay.Size = UDim2.new(1, 0, 1, 0)
    overlay.BackgroundColor3 = UIConfig.Colors.OverlayScrim
    overlay.BackgroundTransparency = 0.5
    overlay.Text = ""
    overlay.Visible = false
    overlay.Parent = self.Parent
    self.Overlay = overlay

    local modal = Instance.new("Frame")
    modal.Name = "SettingsFrame"
    modal.Size = UDim2.new(0, 480, 0, 380)
    modal.Position = UDim2.new(0.5, -240, 0.5, -190)
    modal.BackgroundColor3 = UIConfig.Colors.BodyBackground
    modal.ClipsDescendants = true
    modal.Visible = false
    modal.Parent = self.Parent
    self.Modal = modal

    UIUtils.AddCorner(modal, UIConfig.CornerRadius.Popup)
    UIUtils.AddStroke(modal, UIConfig.Colors.BorderBlack, UIConfig.StrokeThickness.Popup)
    UIUtils.AddStudPattern(modal, 0.92)

    -- Header
    local header = Instance.new("Frame")
    header.Name = "SettingsHeader"
    header.Size = UDim2.new(1, 0, 0, 52)
    header.BackgroundColor3 = UIConfig.Colors.Settings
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
    title.Text = "Settings"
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

    -- Body
    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, -24, 1, -66)
    scroll.Position = UDim2.new(0, 12, 0, 58)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 4
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.Parent = modal

    local list = Instance.new("UIListLayout")
    list.Padding = UDim.new(0, 10)
    list.Parent = scroll

    local function createToggle(name: string, labelText: string, key: string)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -6, 0, 48)
        row.BackgroundColor3 = UIConfig.Colors.CardBackground
        row.Parent = scroll
        UIUtils.AddCorner(row, UIConfig.CornerRadius.Card)
        UIUtils.AddStroke(row, UIConfig.Colors.BorderBlack, 2)

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -90, 1, 0)
        lbl.Position = UDim2.new(0, 14, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Font = UIConfig.Fonts.ButtonTitle
        lbl.TextSize = 14
        lbl.TextColor3 = UIConfig.Colors.TextWhite
        lbl.TextStrokeColor3 = UIConfig.Colors.BorderBlack
        lbl.TextStrokeTransparency = 0
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Text = labelText
        lbl.Parent = row

        local tBtn = Instance.new("TextButton")
        tBtn.Size = UDim2.new(0, 68, 0, 32)
        tBtn.Position = UDim2.new(1, -78, 0.5, -16)
        local isEnabled = self.States[key]
        tBtn.BackgroundColor3 = isEnabled and UIConfig.Colors.EquipBest or UIConfig.Colors.Close
        tBtn.Text = isEnabled and "ON" or "OFF"
        tBtn.Font = UIConfig.Fonts.HeroTitle
        tBtn.TextSize = 14
        tBtn.TextColor3 = UIConfig.Colors.TextWhite
        tBtn.TextStrokeColor3 = UIConfig.Colors.BorderBlack
        tBtn.TextStrokeTransparency = 0
        tBtn.Parent = row
        UIUtils.AddCorner(tBtn, UDim.new(0, 4))
        UIUtils.AddStroke(tBtn, UIConfig.Colors.BorderBlack, 2)

        tBtn.MouseButton1Click:Connect(function()
            self.States[key] = not self.States[key]
            local state = self.States[key]
            tBtn.Text = state and "ON" or "OFF"
            tBtn.BackgroundColor3 = state and UIConfig.Colors.EquipBest or UIConfig.Colors.Close
        end)
    end

    createToggle("Music", "🎵 Background Music", "Music")
    createToggle("SFX", "🔊 Sound Effects", "SFX")
    createToggle("AutoRun", "🏃 Auto-Train / Run", "AutoRun")
    createToggle("VFX", "✨ Particle Effects", "VFX")
end

function SettingsMenu:Open()
    self.IsOpen = true
    self.Overlay.Visible = true
    self.Modal.Visible = true
end

function SettingsMenu:Close()
    self.IsOpen = false
    self.Overlay.Visible = false
    self.Modal.Visible = false
end

function SettingsMenu:Toggle()
    if self.IsOpen then self:Close() else self:Open() end
end

return SettingsMenu
