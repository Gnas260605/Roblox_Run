--!strict

local HUDStyleConfig = {}

HUDStyleConfig.Colors = {
    Surface = Color3.fromRGB(24, 28, 34),
    Surface2 = Color3.fromRGB(34, 39, 47),
    Stroke = Color3.fromRGB(8, 10, 13),
    StrokeSoft = Color3.fromRGB(58, 64, 74),
    Shadow = Color3.fromRGB(10, 12, 16),

    Shop = Color3.fromRGB(235, 65, 55),
    Pet = Color3.fromRGB(255, 145, 35),
    Index = Color3.fromRGB(245, 195, 35),

    Egg = Color3.fromRGB(50, 145, 255),
    Rebirth = Color3.fromRGB(145, 75, 245),

    Progress = Color3.fromRGB(55, 225, 100),
    Warning = Color3.fromRGB(245, 70, 70),
    WarningSoft = Color3.fromRGB(255, 173, 92),
    IdleBlue = Color3.fromRGB(54, 99, 173),

    Win = Color3.fromRGB(255, 195, 45),
    Speed = Color3.fromRGB(235, 55, 245),
    Coin = Color3.fromRGB(50, 220, 90),

    TextPrimary = Color3.fromRGB(255, 255, 255),
    TextSecondary = Color3.fromRGB(185, 190, 200),
    TextMuted = Color3.fromRGB(136, 143, 155),
}

HUDStyleConfig.CornerRadius = 12
HUDStyleConfig.PanelCornerRadius = 18
HUDStyleConfig.WindowCornerRadius = 16
HUDStyleConfig.StrokeThickness = 2.5
HUDStyleConfig.InnerStrokeThickness = 1.25
HUDStyleConfig.ShadowOffset = 3
HUDStyleConfig.Padding = 10
HUDStyleConfig.Spacing = 8
HUDStyleConfig.IconScale = 1.05
HUDStyleConfig.HoverScale = 1.03
HUDStyleConfig.PressScale = 0.97

HUDStyleConfig.ButtonGradients = {
    Shop = { Color3.fromRGB(164, 34, 29), Color3.fromRGB(235, 65, 55) },
    Pet = { Color3.fromRGB(184, 96, 26), Color3.fromRGB(255, 145, 35) },
    Index = { Color3.fromRGB(188, 145, 29), Color3.fromRGB(245, 195, 35) },
    Egg = { Color3.fromRGB(29, 84, 176), Color3.fromRGB(50, 145, 255) },
    Rebirth = { Color3.fromRGB(88, 47, 177), Color3.fromRGB(145, 75, 245) },
}

HUDStyleConfig.PanelGradient = {
    Color3.fromRGB(40, 46, 57),
    Color3.fromRGB(22, 25, 31),
}

HUDStyleConfig.WindowGradient = {
    Color3.fromRGB(36, 41, 50),
    Color3.fromRGB(20, 22, 28),
}

HUDStyleConfig.StatAccentAlpha = 0.15
HUDStyleConfig.IdleChaseGradient = {
    Color3.fromRGB(38, 51, 73),
    Color3.fromRGB(23, 31, 44),
}

HUDStyleConfig.ActiveChaseGradient = {
    Color3.fromRGB(120, 36, 34),
    Color3.fromRGB(71, 18, 22),
}

return HUDStyleConfig
