--!strict
--[[
    NotificationToast.luau
    Toast redesign: panel sang, de doc, co thanh accent de thong bao
    thanh cong/canh bao/thong tin ro hon.
]]

local NotificationToast = {}
NotificationToast.__index = NotificationToast

local ThemeConfig = require(script.Parent.Parent.ThemeConfig)
local UIUtils = require(script.Parent.Parent.UIUtils)

function NotificationToast.new(parentScreenGui: ScreenGui)
    local self = setmetatable({}, NotificationToast)
    self.Parent = parentScreenGui

    local container = Instance.new("Frame")
    container.Name = "ToastContainer"
    container.Size = UDim2.new(0, 340, 0, 420)
    container.Position = UDim2.new(1, -356, 0, 18)
    container.BackgroundTransparency = 1
    container.Parent = self.Parent
    self.Container = container

    local list = Instance.new("UIListLayout")
    list.FillDirection = Enum.FillDirection.Vertical
    list.VerticalAlignment = Enum.VerticalAlignment.Top
    list.HorizontalAlignment = Enum.HorizontalAlignment.Right
    list.Padding = UDim.new(0, 8)
    list.Parent = container

    return self
end

function NotificationToast:Show(message: string, toastType: ("Success" | "Warning" | "Danger" | "Info")?, duration: number?)
    local tType = toastType or "Info"
    local dur = duration or 3.5

    local colorMap = {
        Success = { Color = ThemeConfig.Colors.Success, Label = "Success" },
        Warning = { Color = ThemeConfig.Colors.Warning, Label = "Warning" },
        Danger = { Color = ThemeConfig.Colors.Danger, Label = "Alert" },
        Info = { Color = ThemeConfig.Colors.SecondaryAccent, Label = "Info" },
    }

    local config = colorMap[tType] or colorMap.Info

    local toast = Instance.new("Frame")
    toast.Name = "ToastItem"
    toast.Size = UDim2.new(1, 0, 0, 66)
    toast.BackgroundColor3 = ThemeConfig.Colors.PanelSurface
    toast.BackgroundTransparency = 1
    toast.Parent = self.Container

    UIUtils.AddCorner(toast, ThemeConfig.CornerRadius.Large)
    UIUtils.AddStroke(toast, ThemeConfig.Colors.StrokeDark, ThemeConfig.StrokeThickness.Medium)

    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(0, 10, 1, -14)
    accentBar.Position = UDim2.new(0, 8, 0, 7)
    accentBar.BackgroundColor3 = config.Color
    accentBar.Parent = toast
    UIUtils.AddCorner(accentBar, ThemeConfig.CornerRadius.Pill)

    local tag = Instance.new("TextLabel")
    tag.Size = UDim2.new(0, 76, 0, 22)
    tag.Position = UDim2.new(0, 28, 0, 10)
    tag.BackgroundColor3 = ThemeConfig.Colors.PanelSurfaceAlt
    tag.BackgroundTransparency = 1
    tag.Font = ThemeConfig.Fonts.Heading
    tag.TextSize = 11
    tag.TextColor3 = ThemeConfig.Colors.TextPrimary
    tag.Text = config.Label
    tag.Parent = toast
    UIUtils.AddCorner(tag, ThemeConfig.CornerRadius.Pill)

    local text = Instance.new("TextLabel")
    text.Size = UDim2.new(1, -118, 0, 34)
    text.Position = UDim2.new(0, 28, 0, 28)
    text.BackgroundTransparency = 1
    text.Font = ThemeConfig.Fonts.Body
    text.TextSize = 13
    text.TextColor3 = ThemeConfig.Colors.TextPrimary
    text.TextXAlignment = Enum.TextXAlignment.Left
    text.TextYAlignment = Enum.TextYAlignment.Top
    text.TextWrapped = true
    text.Text = message
    text.Parent = toast

    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 14, 0, 14)
    dot.Position = UDim2.new(1, -24, 0, 14)
    dot.BackgroundColor3 = config.Color
    dot.Parent = toast
    UIUtils.AddCorner(dot, ThemeConfig.CornerRadius.Pill)

    UIUtils.PlaySound(ThemeConfig.Sounds.Notification, 0.4)

    text.TextTransparency = 1
    tag.TextTransparency = 1
    dot.BackgroundTransparency = 1

    UIUtils.Tween(toast, ThemeConfig.Tweens.Normal, { BackgroundTransparency = 0 })
    UIUtils.Tween(text, ThemeConfig.Tweens.Normal, { TextTransparency = 0 })
    UIUtils.Tween(tag, ThemeConfig.Tweens.Normal, { TextTransparency = 0 })
    UIUtils.Tween(dot, ThemeConfig.Tweens.Normal, { BackgroundTransparency = 0 })

    task.delay(dur, function()
        if toast.Parent then
            local outTween = UIUtils.Tween(toast, ThemeConfig.Tweens.Fast, {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0)
            })

            UIUtils.Tween(text, ThemeConfig.Tweens.Fast, { TextTransparency = 1 })
            UIUtils.Tween(tag, ThemeConfig.Tweens.Fast, { TextTransparency = 1 })
            UIUtils.Tween(dot, ThemeConfig.Tweens.Fast, { BackgroundTransparency = 1 })

            outTween.Completed:Connect(function()
                toast:Destroy()
            end)
        end
    end)
end

return NotificationToast
