--!strict

local TweenService = game:GetService("TweenService")

local HUDStyleConfig = require(script.Parent.HUDStyleConfig)

local Library = {}

local function getOrCreateChild(parent: Instance, className: string, name: string): Instance
    local child = parent:FindFirstChild(name)
    if child and child.ClassName == className then
        return child
    end

    child = Instance.new(className)
    child.Name = name
    child.Parent = parent
    return child
end

function Library.getOrCreateCorner(gui: Instance, name: string?, radius: number): UICorner
    local corner = getOrCreateChild(gui, "UICorner", name or "HUDCorner") :: UICorner
    corner.CornerRadius = UDim.new(0, radius)
    return corner
end

function Library.getOrCreateStroke(gui: Instance, name: string, color: Color3, thickness: number, transparency: number): UIStroke
    local stroke = getOrCreateChild(gui, "UIStroke", name) :: UIStroke
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Color = color
    stroke.Thickness = thickness
    stroke.Transparency = transparency
    return stroke
end

function Library.getOrCreateGradient(gui: Instance, name: string, colors: { Color3 }, rotation: number): UIGradient
    local gradient = getOrCreateChild(gui, "UIGradient", name) :: UIGradient
    local keypoints = table.create(#colors)
    local count = math.max(#colors - 1, 1)
    for index, color in ipairs(colors) do
        table.insert(keypoints, ColorSequenceKeypoint.new((index - 1) / count, color))
    end
    gradient.Color = ColorSequence.new(keypoints)
    gradient.Rotation = rotation
    return gradient
end

local function getOrCreateScale(gui: GuiObject): UIScale
    return getOrCreateChild(gui, "UIScale", "HUDScale") :: UIScale
end

local function getOrCreateTextConstraint(label: TextLabel | TextButton, minSize: number, maxSize: number): UITextSizeConstraint
    local constraint = getOrCreateChild(label, "UITextSizeConstraint", "HUDTextConstraint") :: UITextSizeConstraint
    constraint.MinTextSize = minSize
    constraint.MaxTextSize = maxSize
    return constraint
end

local function tweenScale(gui: GuiObject, scaleValue: number)
    local scale = getOrCreateScale(gui)
    TweenService:Create(scale, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Scale = scaleValue,
    }):Play()
end

local function findFirstDescendantOfClass(root: Instance, className: string): Instance?
    for _, child in ipairs(root:GetDescendants()) do
        if child.ClassName == className then
            return child
        end
    end
    return nil
end

local function applyIconStyle(button: GuiObject, accent: Color3)
    for _, child in ipairs(button:GetDescendants()) do
        if child:IsA("ImageLabel") or child:IsA("ImageButton") then
            child.BackgroundTransparency = 1
            child.ImageColor3 = Color3.new(
                math.clamp(accent.R + 0.15, 0, 1),
                math.clamp(accent.G + 0.15, 0, 1),
                math.clamp(accent.B + 0.15, 0, 1)
            )
            local stroke = child:FindFirstChild("HUDIconStroke")
            if not stroke then
                stroke = Instance.new("UIStroke")
                stroke.Name = "HUDIconStroke"
                stroke.Parent = child
            end
            if stroke:IsA("UIStroke") then
                stroke.Color = HUDStyleConfig.Colors.Stroke
                stroke.Thickness = 1.5
                stroke.Transparency = 0.15
            end
        end
    end
end

local function applyTextStyle(button: GuiObject)
    for _, child in ipairs(button:GetDescendants()) do
        if child:IsA("TextLabel") or child:IsA("TextButton") then
            child.BackgroundTransparency = 1
            child.Font = Enum.Font.FredokaOne
            child.TextColor3 = HUDStyleConfig.Colors.TextPrimary
            child.TextStrokeColor3 = HUDStyleConfig.Colors.Stroke
            child.TextStrokeTransparency = 0.15
            getOrCreateTextConstraint(child, 10, math.max(child.TextSize, 26))
        end
    end
end

function Library.ApplyHoverAnimation(button: GuiButton)
    if button:GetAttribute("HUDHoverBound") then
        return
    end

    button:SetAttribute("HUDHoverBound", true)
    getOrCreateScale(button).Scale = 1

    button.MouseEnter:Connect(function()
        tweenScale(button, HUDStyleConfig.HoverScale)
    end)

    button.MouseLeave:Connect(function()
        tweenScale(button, 1)
    end)
end

function Library.ApplyPressAnimation(button: GuiButton)
    if button:GetAttribute("HUDPressBound") then
        return
    end

    button:SetAttribute("HUDPressBound", true)

    button.MouseButton1Down:Connect(function()
        tweenScale(button, HUDStyleConfig.PressScale)
    end)

    local function release()
        tweenScale(button, HUDStyleConfig.HoverScale)
        task.delay(0.08, function()
            if button.Parent then
                tweenScale(button, 1)
            end
        end)
    end

    button.MouseButton1Up:Connect(release)
    button.Activated:Connect(release)
end

function Library.ApplyPanelStyle(panel: GuiObject, accent: Color3, gradientColors: { Color3 }?)
    panel.BackgroundColor3 = HUDStyleConfig.Colors.Surface
    panel.BackgroundTransparency = 0
    Library.getOrCreateCorner(panel, "HUDCorner", HUDStyleConfig.PanelCornerRadius)
    Library.getOrCreateStroke(panel, "HUDShadowStroke", HUDStyleConfig.Colors.Shadow, 3, 0.1)
    Library.getOrCreateStroke(panel, "HUDPrimaryStroke", HUDStyleConfig.Colors.Stroke, HUDStyleConfig.StrokeThickness, 0)
    Library.getOrCreateStroke(panel, "HUDAccentStroke", accent, HUDStyleConfig.InnerStrokeThickness, 0.12)
    Library.getOrCreateGradient(panel, "HUDPanelGradient", gradientColors or HUDStyleConfig.PanelGradient, 90)
end

function Library.ApplyButtonStyle(button: GuiButton, accent: Color3, gradientColors: { Color3 }?)
    button.AutoButtonColor = false
    Library.ApplyPanelStyle(button, accent, gradientColors)
    applyTextStyle(button)
    applyIconStyle(button, accent)
    Library.ApplyHoverAnimation(button)
    Library.ApplyPressAnimation(button)
end

function Library.ApplyStatCardStyle(card: GuiObject, accent: Color3, label: TextLabel?, value: TextLabel?)
    Library.ApplyPanelStyle(card, accent)

    if label then
        label.BackgroundTransparency = 1
        label.Font = Enum.Font.GothamBold
        label.TextColor3 = HUDStyleConfig.Colors.TextSecondary
        label.TextStrokeTransparency = 1
        getOrCreateTextConstraint(label, 8, math.max(label.TextSize, 18))
    end

    if value then
        value.BackgroundTransparency = 1
        value.Font = Enum.Font.FredokaOne
        value.TextColor3 = accent
        value.TextStrokeColor3 = HUDStyleConfig.Colors.Stroke
        value.TextStrokeTransparency = 0.2
        getOrCreateTextConstraint(value, 10, math.max(value.TextSize, 24))
    end

    local icon = findFirstDescendantOfClass(card, "ImageLabel")
    if icon and icon:IsA("ImageLabel") then
        icon.BackgroundTransparency = 1
        icon.ImageColor3 = accent
        local stroke = icon:FindFirstChild("HUDIconStroke")
        if not stroke then
            stroke = Instance.new("UIStroke")
            stroke.Name = "HUDIconStroke"
            stroke.Parent = icon
        end
        if stroke:IsA("UIStroke") then
            stroke.Color = HUDStyleConfig.Colors.Stroke
            stroke.Thickness = 1.5
            stroke.Transparency = 0.15
        end
    end
end

function Library.ApplyProgressBarStyle(progressBar: GuiObject, fill: GuiObject?)
    progressBar.BackgroundColor3 = HUDStyleConfig.Colors.Stroke
    progressBar.BackgroundTransparency = 0.08
    Library.getOrCreateCorner(progressBar, "HUDCorner", 999)
    Library.getOrCreateStroke(progressBar, "HUDTrackStroke", HUDStyleConfig.Colors.StrokeSoft, 1.5, 0.25)

    if fill then
        fill.BackgroundColor3 = HUDStyleConfig.Colors.Progress
        fill.ClipsDescendants = true
        Library.getOrCreateCorner(fill, "HUDCorner", 999)
        Library.getOrCreateGradient(fill, "HUDFillGradient", {
            Color3.fromRGB(93, 255, 126),
            HUDStyleConfig.Colors.Progress,
            Color3.fromRGB(22, 170, 84),
        }, 0)

        local sheen = getOrCreateChild(fill, "Frame", "HUDSheen") :: Frame
        sheen.AnchorPoint = Vector2.new(1, 0)
        sheen.Position = UDim2.new(1, 0, 0, 0)
        sheen.Size = UDim2.new(0, 28, 1, 0)
        sheen.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        sheen.BackgroundTransparency = 0.72
        sheen.BorderSizePixel = 0
        sheen.ZIndex = fill.ZIndex + 1
        Library.getOrCreateCorner(sheen, "HUDCorner", 999)
    end
end

function Library.ApplyTopStatusCardStyle(card: GuiObject, accent: Color3, title: TextLabel?, subtitle: TextLabel?)
    Library.ApplyPanelStyle(card, accent)

    if title then
        title.BackgroundTransparency = 1
        title.Font = Enum.Font.FredokaOne
        title.TextColor3 = HUDStyleConfig.Colors.TextPrimary
        title.TextStrokeColor3 = HUDStyleConfig.Colors.Stroke
        title.TextStrokeTransparency = 0.15
        getOrCreateTextConstraint(title, 12, math.max(title.TextSize, 30))
    end

    if subtitle then
        subtitle.BackgroundTransparency = 1
        subtitle.Font = Enum.Font.GothamBold
        subtitle.TextColor3 = accent
        subtitle.TextStrokeColor3 = HUDStyleConfig.Colors.Stroke
        subtitle.TextStrokeTransparency = 0.25
        getOrCreateTextConstraint(subtitle, 10, math.max(subtitle.TextSize, 20))
    end
end

function Library.ApplyCloseButtonStyle(button: GuiButton)
    button.AutoButtonColor = false
    button.BackgroundColor3 = HUDStyleConfig.Colors.Warning
    button.TextColor3 = HUDStyleConfig.Colors.TextPrimary
    button.Font = Enum.Font.FredokaOne
    button.TextStrokeColor3 = HUDStyleConfig.Colors.Stroke
    button.TextStrokeTransparency = 0.1
    Library.getOrCreateCorner(button, "HUDCorner", 10)
    Library.getOrCreateStroke(button, "HUDPrimaryStroke", HUDStyleConfig.Colors.Stroke, 2, 0)
    Library.getOrCreateGradient(button, "HUDButtonGradient", {
        Color3.fromRGB(255, 109, 100),
        HUDStyleConfig.Colors.Warning,
    }, 90)
    Library.ApplyHoverAnimation(button)
    Library.ApplyPressAnimation(button)
    getOrCreateTextConstraint(button, 8, math.max(button.TextSize, 22))
end

function Library.ApplyWindowStyle(window: GuiObject, accent: Color3)
    Library.ApplyPanelStyle(window, accent, HUDStyleConfig.WindowGradient)

    local header = window:FindFirstChild("Header", true)
    if header and header:IsA("GuiObject") then
        Library.ApplyPanelStyle(header, accent, {
            Color3.fromRGB(48, 54, 66),
            Color3.fromRGB(30, 34, 42),
        })

        for _, child in ipairs(header:GetDescendants()) do
            if child:IsA("TextLabel") then
                child.BackgroundTransparency = 1
                child.Font = Enum.Font.FredokaOne
                child.TextColor3 = HUDStyleConfig.Colors.TextPrimary
                child.TextStrokeColor3 = HUDStyleConfig.Colors.Stroke
                child.TextStrokeTransparency = 0.12
                getOrCreateTextConstraint(child, 10, math.max(child.TextSize, 28))
            elseif child:IsA("GuiButton") and child.Name == "CloseBtn" then
                Library.ApplyCloseButtonStyle(child)
            elseif child:IsA("ImageLabel") then
                child.BackgroundTransparency = 1
                child.ImageColor3 = accent
            end
        end
    end

    for _, child in ipairs(window:GetDescendants()) do
        if child:IsA("ScrollingFrame") then
            child.BackgroundColor3 = HUDStyleConfig.Colors.Surface2
            child.BackgroundTransparency = 0.08
            Library.getOrCreateCorner(child, "HUDCorner", 12)
            Library.getOrCreateStroke(child, "HUDPrimaryStroke", HUDStyleConfig.Colors.Stroke, 1.5, 0.1)
            if child.ScrollBarImageColor3 then
                child.ScrollBarImageColor3 = accent
            end
        elseif child:IsA("TextLabel") and child.Name == "TextLabel" then
            child.TextColor3 = HUDStyleConfig.Colors.TextSecondary
        end
    end
end

function Library.ApplyChaseState(card: GuiObject?, titleLabel: TextLabel?, isActive: boolean)
    if not card then
        return
    end

    local accent = if isActive then HUDStyleConfig.Colors.WarningSoft else HUDStyleConfig.Colors.IdleBlue
    local gradient = if isActive then HUDStyleConfig.ActiveChaseGradient else HUDStyleConfig.IdleChaseGradient
    Library.ApplyPanelStyle(card, accent, gradient)

    if titleLabel then
        titleLabel.TextColor3 = HUDStyleConfig.Colors.TextPrimary
        titleLabel.TextStrokeColor3 = HUDStyleConfig.Colors.Stroke
        titleLabel.TextStrokeTransparency = 0.12
    end

    local currentState = card:GetAttribute("HUDChaseActive") == true
    if currentState == isActive then
        return
    end

    card:SetAttribute("HUDChaseActive", isActive)
    local scale = getOrCreateScale(card)
    scale.Scale = 1

    local pulseToken = (card:GetAttribute("HUDChasePulseToken") or 0) + 1
    card:SetAttribute("HUDChasePulseToken", pulseToken)

    if not isActive then
        tweenScale(card, 1)
        return
    end

    task.spawn(function()
        while card.Parent and card:GetAttribute("HUDChasePulseToken") == pulseToken do
            TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
                Scale = 1.02,
            }):Play()
            task.wait(0.35)
            if not card.Parent or card:GetAttribute("HUDChasePulseToken") ~= pulseToken then
                break
            end
            TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
                Scale = 1,
            }):Play()
            task.wait(0.35)
        end
    end)
end

return Library
