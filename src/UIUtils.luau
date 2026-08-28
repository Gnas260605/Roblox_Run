--!strict
--[[
    UIUtils.luau
    Bộ công cụ xây dựng UI phong cách Roblox Simulator / Arcade
    Tạo nhanh UIStroke viền đen dày, UICorner compact, TextStroke đậm, Button có icon ảnh thật
]]

local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")

local UIConfig = require(script.Parent.UIConfig)

local UIUtils = {}

-- Thêm UICorner (4-8px)
function UIUtils.AddCorner(parent: GuiObject, radius: UDim?): UICorner
    local corner = Instance.new("UICorner")
    corner.CornerRadius = radius or UIConfig.CornerRadius.Button
    corner.Parent = parent
    return corner
end

-- Thêm UIStroke viền đen dày (3 - 4px)
function UIUtils.AddStroke(parent: GuiObject, color: Color3?, thickness: number?): UIStroke
    local stroke = Instance.new("UIStroke")
    stroke.Color = color or UIConfig.Colors.BorderBlack
    stroke.Thickness = thickness or UIConfig.StrokeThickness.MainButton
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Parent = parent
    return stroke
end

-- Thêm UIPadding
function UIUtils.AddPadding(parent: GuiObject, top: number, bottom: number, left: number, right: number): UIPadding
    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, top)
    padding.PaddingBottom = UDim.new(0, bottom)
    padding.PaddingLeft = UDim.new(0, left)
    padding.PaddingRight = UDim.new(0, right)
    padding.Parent = parent
    return padding
end

-- Thêm Stud Texture (Pattern nền nhẹ kiểu gạch Roblox)
function UIUtils.AddStudPattern(parent: GuiObject, transparency: number?): ImageLabel
    local pattern = Instance.new("ImageLabel")
    pattern.Name = "StudPatternOverlay"
    pattern.Size = UDim2.new(1, 0, 1, 0)
    pattern.BackgroundTransparency = 1
    pattern.Image = UIConfig.Icons.StudPattern
    pattern.ScaleType = Enum.ScaleType.Tile
    pattern.TileSize = UDim2.new(0, 32, 0, 32)
    pattern.ImageTransparency = transparency or 0.88
    pattern.ZIndex = parent.ZIndex
    pattern.Parent = parent
    return pattern
end

-- Tạo Label có viền chữ đen dày chuẩn Simulator
function UIUtils.CreateLabel(props: {
    Name: string?,
    Size: UDim2?,
    Position: UDim2?,
    Text: string,
    TextSize: number?,
    TextColor: Color3?,
    Font: Enum.Font?,
    Align: Enum.TextXAlignment?,
    Parent: GuiObject,
}): TextLabel
    local label = Instance.new("TextLabel")
    label.Name = props.Name or "Label"
    label.Size = props.Size or UDim2.new(1, 0, 1, 0)
    if props.Position then label.Position = props.Position end
    label.BackgroundTransparency = 1
    label.Font = props.Font or UIConfig.Fonts.ButtonTitle
    label.TextSize = props.TextSize or UIConfig.FontSizes.Body
    label.TextColor3 = props.TextColor or UIConfig.Colors.TextWhite
    label.TextStrokeColor3 = UIConfig.Colors.BorderBlack
    label.TextStrokeTransparency = 0
    label.TextXAlignment = props.Align or Enum.TextXAlignment.Center
    label.Text = props.Text
    label.Parent = props.Parent
    return label
end

-- Tạo Simulator Menu Button (Icon ảnh thật bên trái + Title to đậm bên phải + Viền đen 3.5px)
function UIUtils.CreateSimulatorButton(props: {
    Name: string,
    Size: UDim2?,
    Position: UDim2?,
    BgColor: Color3,
    IconAsset: string,
    Title: string,
    Parent: GuiObject,
    OnClick: (() -> ())?,
}): TextButton
    local btn = Instance.new("TextButton")
    btn.Name = props.Name
    btn.Size = props.Size or UDim2.new(0, 130, 0, 48)
    if props.Position then btn.Position = props.Position end
    btn.BackgroundColor3 = props.BgColor
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Parent = props.Parent

    UIUtils.AddCorner(btn, UIConfig.CornerRadius.Button)
    UIUtils.AddStroke(btn, UIConfig.Colors.BorderBlack, UIConfig.StrokeThickness.MainButton)

    -- Icon ImageLabel
    local icon = Instance.new("ImageLabel")
    icon.Name = "IconImage"
    icon.Size = UDim2.new(0, 32, 0, 32)
    icon.Position = UDim2.new(0, 8, 0.5, -16)
    icon.BackgroundTransparency = 1
    icon.Image = props.IconAsset
    icon.ScaleType = Enum.ScaleType.Fit
    icon.Parent = btn

    -- Title TextLabel (To, Đậm, Viền đen)
    local title = Instance.new("TextLabel")
    title.Name = "TitleText"
    title.Size = UDim2.new(1, -48, 1, 0)
    title.Position = UDim2.new(0, 44, 0, 0)
    title.BackgroundTransparency = 1
    title.Font = UIConfig.Fonts.ButtonTitle
    title.TextSize = UIConfig.FontSizes.ButtonTitle
    title.TextColor3 = UIConfig.Colors.TextWhite
    title.TextStrokeColor3 = UIConfig.Colors.BorderBlack
    title.TextStrokeTransparency = 0
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Text = props.Title
    title.Parent = btn

    -- Hover & Click Micro-interactions
    local origSize = btn.Size
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, UIConfig.Tweens.Fast, {
            Size = UDim2.new(origSize.X.Scale, origSize.X.Offset + 4, origSize.Y.Scale, origSize.Y.Offset + 2)
        }):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, UIConfig.Tweens.Fast, { Size = origSize }):Play()
    end)
    btn.MouseButton1Down:Connect(function()
        TweenService:Create(btn, UIConfig.Tweens.Fast, {
            Size = UDim2.new(origSize.X.Scale, origSize.X.Offset - 2, origSize.Y.Scale, origSize.Y.Offset - 2)
        }):Play()
    end)
    btn.MouseButton1Up:Connect(function()
        TweenService:Create(btn, UIConfig.Tweens.Fast, { Size = origSize }):Play()
        if props.OnClick then
            props.OnClick()
        end
    end)

    return btn
end

-- Thêm UIAspectRatioConstraint
function UIUtils.AddAspectRatio(parent: GuiObject, ratio: number, dominantAxis: Enum.DominantAxis?): UIAspectRatioConstraint
    local arc = Instance.new("UIAspectRatioConstraint")
    arc.AspectRatio = ratio
    arc.DominantAxis = dominantAxis or Enum.DominantAxis.Width
    arc.Parent = parent
    return arc
end

-- Thêm UISizeConstraint
function UIUtils.AddSizeConstraint(parent: GuiObject, minSize: Vector2?, maxSize: Vector2?): UISizeConstraint
    local sc = Instance.new("UISizeConstraint")
    if minSize then sc.MinSize = minSize end
    if maxSize then sc.MaxSize = maxSize end
    sc.Parent = parent
    return sc
end

-- Tạo Stat Badge (Hiển thị icon stat + value label với viền chữ)
function UIUtils.CreateStatBadge(props: {
    Name: string,
    IconAsset: string,
    ValueText: string,
    TextColor: Color3,
    Parent: GuiObject,
    Size: UDim2?,
    Position: UDim2?,
}): Frame
    local row = Instance.new("Frame")
    row.Name = props.Name
    row.Size = props.Size or UDim2.new(1, 0, 0, 36)
    if props.Position then row.Position = props.Position end
    row.BackgroundTransparency = 1
    row.Parent = props.Parent

    local icon = Instance.new("ImageLabel")
    icon.Name = "StatIcon"
    icon.Size = UDim2.new(0, 32, 0, 32)
    icon.Position = UDim2.new(0, 0, 0.5, -16)
    icon.BackgroundTransparency = 1
    icon.Image = props.IconAsset
    icon.ScaleType = Enum.ScaleType.Fit
    icon.Parent = row

    local text = Instance.new("TextLabel")
    text.Name = "ValueLabel"
    text.Size = UDim2.new(1, -40, 1, 0)
    text.Position = UDim2.new(0, 38, 0, 0)
    text.BackgroundTransparency = 1
    text.Font = UIConfig.Fonts.StatNumber
    text.TextSize = UIConfig.FontSizes.StatNumber
    text.TextColor3 = props.TextColor
    text.TextStrokeColor3 = UIConfig.Colors.BorderBlack
    text.TextStrokeTransparency = 0
    text.TextXAlignment = Enum.TextXAlignment.Left
    text.Text = props.ValueText
    text.Parent = row

    return row
end

-- Tạo Menu Button (Left/Right Sidebars)
function UIUtils.CreateMenuButton(props: {
    Name: string,
    Title: string,
    IconAsset: string,
    BgColor: Color3,
    Parent: GuiObject,
    Size: UDim2?,
    IsSquare: boolean?,
    OnClick: (() -> ())?,
}): GuiButton
    local isSquare = props.IsSquare or false
    local btn: GuiButton

    if isSquare then
        local imgBtn = Instance.new("ImageButton")
        imgBtn.Name = props.Name
        imgBtn.Size = props.Size or UIConfig.Sizes.RightButton
        imgBtn.BackgroundColor3 = props.BgColor
        imgBtn.Image = props.IconAsset
        imgBtn.ScaleType = Enum.ScaleType.Fit
        imgBtn.AutoButtonColor = false
        imgBtn.Parent = props.Parent

        UIUtils.AddCorner(imgBtn, UIConfig.CornerRadius.Button)
        UIUtils.AddStroke(imgBtn, UIConfig.Colors.BorderBlack, UIConfig.StrokeThickness.MainButton)
        UIUtils.AddPadding(imgBtn, 6, 6, 6, 6)
        btn = imgBtn
    else
        local txtBtn = Instance.new("TextButton")
        txtBtn.Name = props.Name
        txtBtn.Size = props.Size or UIConfig.Sizes.MenuButton
        txtBtn.BackgroundColor3 = props.BgColor
        txtBtn.Text = ""
        txtBtn.AutoButtonColor = false
        txtBtn.Parent = props.Parent

        UIUtils.AddCorner(txtBtn, UIConfig.CornerRadius.Button)
        UIUtils.AddStroke(txtBtn, UIConfig.Colors.BorderBlack, UIConfig.StrokeThickness.MainButton)

        local icon = Instance.new("ImageLabel")
        icon.Name = "IconImage"
        icon.Size = UDim2.new(0, 32, 0, 32)
        icon.Position = UDim2.new(0, 8, 0.5, -16)
        icon.BackgroundTransparency = 1
        icon.Image = props.IconAsset
        icon.ScaleType = Enum.ScaleType.Fit
        icon.Parent = txtBtn

        local title = Instance.new("TextLabel")
        title.Name = "TitleText"
        title.Size = UDim2.new(1, -48, 1, 0)
        title.Position = UDim2.new(0, 44, 0, 0)
        title.BackgroundTransparency = 1
        title.Font = UIConfig.Fonts.ButtonTitle
        title.TextSize = UIConfig.FontSizes.MenuButton
        title.TextColor3 = UIConfig.Colors.TextWhite
        title.TextStrokeColor3 = UIConfig.Colors.BorderBlack
        title.TextStrokeTransparency = 0
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.Text = props.Title
        title.Parent = txtBtn
        btn = txtBtn
    end

    if props.OnClick then
        btn.MouseButton1Click:Connect(props.OnClick)
    end

    return btn
end

-- Tạo Standard Popup Frame (Chuẩn hóa Header, Title, CloseBtn, ScrollContainer)
function UIUtils.CreateStandardPopupFrame(props: {
    Name: string,
    Title: string,
    HeaderColor: Color3,
    Size: UDim2?,
    MinSize: Vector2?,
    MaxSize: Vector2?,
    AspectRatio: number?,
    Parent: GuiObject,
}): Frame
    local frame = Instance.new("Frame")
    frame.Name = props.Name
    frame.Size = props.Size or UDim2.new(0, 600, 0, 440)
    frame.Position = UDim2.new(0.5, 0, 0.5, 0)
    frame.AnchorPoint = Vector2.new(0.5, 0.5)
    frame.BackgroundColor3 = UIConfig.Colors.BodyBackground
    frame.ClipsDescendants = true
    frame.Visible = false
    frame.ZIndex = 20
    frame.Parent = props.Parent

    UIUtils.AddCorner(frame, UIConfig.CornerRadius.Popup)
    UIUtils.AddStroke(frame, UIConfig.Colors.BorderBlack, UIConfig.StrokeThickness.Popup)
    UIUtils.AddStudPattern(frame, 0.92)

    if props.MinSize or props.MaxSize then
        UIUtils.AddSizeConstraint(frame, props.MinSize, props.MaxSize)
    end

    -- Header Bar
    local header = Instance.new("Frame")
    header.Name = "Header"
    header.Size = UIConfig.Sizes.HeaderHeight
    header.BackgroundColor3 = props.HeaderColor
    header.Parent = frame
    UIUtils.AddCorner(header, UIConfig.CornerRadius.Popup)
    UIUtils.AddStroke(header, UIConfig.Colors.BorderBlack, 2.5)

    -- Header Title
    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Size = UDim2.new(1, -60, 1, 0)
    title.Position = UDim2.new(0, 14, 0, 0)
    title.BackgroundTransparency = 1
    title.Font = UIConfig.Fonts.HeroTitle
    title.TextSize = UIConfig.FontSizes.Header
    title.TextColor3 = UIConfig.Colors.TextWhite
    title.TextStrokeColor3 = UIConfig.Colors.BorderBlack
    title.TextStrokeTransparency = 0
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Text = props.Title
    title.Parent = header

    -- Close Button [X]
    local closeBtn = Instance.new("TextButton")
    closeBtn.Name = "CloseBtn"
    closeBtn.Size = UIConfig.Sizes.CloseButton
    closeBtn.Position = UDim2.new(1, -42, 0.5, -18)
    closeBtn.BackgroundColor3 = UIConfig.Colors.Close
    closeBtn.Text = "X"
    closeBtn.Font = UIConfig.Fonts.HeroTitle
    closeBtn.TextSize = 20
    closeBtn.TextColor3 = UIConfig.Colors.TextWhite
    closeBtn.TextStrokeColor3 = UIConfig.Colors.BorderBlack
    closeBtn.TextStrokeTransparency = 0
    closeBtn.Parent = header
    UIUtils.AddCorner(closeBtn, UDim.new(0, 6))
    UIUtils.AddStroke(closeBtn, UIConfig.Colors.BorderBlack, 2.5)

    closeBtn.MouseButton1Click:Connect(function()
        frame.Visible = false
    end)

    -- Body Scroll Container
    local bodyScroll = Instance.new("ScrollingFrame")
    bodyScroll.Name = "BodyScroll"
    bodyScroll.Size = UDim2.new(1, -20, 1, -60)
    bodyScroll.Position = UDim2.new(0, 10, 0, 52)
    bodyScroll.BackgroundTransparency = 1
    bodyScroll.BorderSizePixel = 0
    bodyScroll.ScrollBarThickness = 5
    bodyScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    bodyScroll.Parent = frame

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 10)
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.Parent = bodyScroll

    return frame
end

-- Format số kiểu Simulator ($16.4T, 1.2B, 763.9M, 25K)
function UIUtils.FormatNumber(n: number): string
    if n == nil or n ~= n then return "0" end
    if n >= 1e12 then
        return string.format("%.1fT", n / 1e12)
    elseif n >= 1e9 then
        return string.format("%.1fB", n / 1e9)
    elseif n >= 1e6 then
        return string.format("%.1fM", n / 1e6)
    elseif n >= 1e3 then
        return string.format("%.1fK", n / 1e3)
    else
        return tostring(math.floor(n))
    end
end

return UIUtils
