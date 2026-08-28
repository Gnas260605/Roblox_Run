--!strict
--[[
    UIConfig.luau
    Centralized UI Configuration (Source of Truth for All Simulator UI Components)
]]

local UIConfig = {}

-- 1. COLOR PALETTE (Theme Tokens)
UIConfig.Colors = {
    -- Buttons & Headers
    Shop = Color3.fromRGB(48, 224, 64),          -- Bright Green
    Index = Color3.fromRGB(0, 195, 255),         -- Bright Cyan / Blue
    Pets = Color3.fromRGB(255, 153, 0),          -- Warm Orange
    Egg = Color3.fromRGB(248, 170, 110),         -- Salmon / Egg Peach
    Trails = Color3.fromRGB(168, 85, 247),       -- Bright Purple
    Rebirth = Color3.fromRGB(255, 87, 87),       -- Crimson Coral
    DailyReward = Color3.fromRGB(255, 215, 0),   -- Golden Yellow
    Quests = Color3.fromRGB(59, 130, 246),       -- Royal Blue
    Settings = Color3.fromRGB(120, 140, 175),    -- Slate Steel
    Close = Color3.fromRGB(255, 36, 48),         -- Strong Red
    EquipBest = Color3.fromRGB(55, 235, 65),     -- Lime Green
    Unequip = Color3.fromRGB(255, 36, 48),       -- Strong Red
    Passes = Color3.fromRGB(255, 204, 0),        -- Gold
    RobuxBuy = Color3.fromRGB(60, 230, 80),      -- Emerald Green

    -- Body & Backgrounds
    BodyBackground = Color3.fromRGB(31, 35, 46), -- Dark Slate
    CardBackground = Color3.fromRGB(43, 48, 62),
    CardBackgroundAlt = Color3.fromRGB(25, 28, 38),
    HeaderBeige = Color3.fromRGB(228, 198, 154),
    OverlayScrim = Color3.fromRGB(15, 18, 25),

    -- Stats & Badges
    BorderBlack = Color3.fromRGB(0, 0, 0),
    SpeedStat = Color3.fromRGB(255, 50, 230),      -- Hot Pink / Magenta
    SpeedMultiplier = Color3.fromRGB(55, 235, 65), -- Green (x4)
    MoneyStat = Color3.fromRGB(50, 240, 70),       -- Neon Green
    GemsStat = Color3.fromRGB(0, 210, 255),        -- Diamond Cyan
    WinsStat = Color3.fromRGB(255, 215, 0),        -- Gold Trophy
    MultiplierStat = Color3.fromRGB(255, 165, 0),  -- Energy Orange

    -- Text
    TextWhite = Color3.fromRGB(255, 255, 255),
    TextBlack = Color3.fromRGB(0, 0, 0),
    TextGold = Color3.fromRGB(255, 215, 0),
    TextMuted = Color3.fromRGB(180, 190, 205),
}

-- 2. TWEEN ANIMATION TOKENS
UIConfig.Tweens = {
    Fast = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    Medium = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    Slow = TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    Bounce = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
}

-- 3. ICON ASSET IDS
UIConfig.Icons = {
    Shop = "rbxassetid://10734950309",
    Index = "rbxassetid://10734948834",
    Pets = "rbxassetid://10709791437",
    Egg = "rbxassetid://10709790948",
    Trails = "rbxassetid://10709790387",
    Rebirth = "rbxassetid://10709791174",
    DailyReward = "rbxassetid://10709790537",
    Quests = "rbxassetid://10709790757",
    Settings = "rbxassetid://10734950020",
    Speed = "rbxassetid://10734952042",
    Money = "rbxassetid://10734952567",
    Gems = "rbxassetid://10709790537",
    Wins = "rbxassetid://10709791174",
    Multiplier = "rbxassetid://10734952042",
    Close = "rbxassetid://10747384394",
    StudPattern = "rbxassetid://1310710537",
}

-- 3. HUD STAT DEFINITIONS
export type StatConfig = {
    Key: string,
    Name: string,
    Title: string,
    Icon: string,
    Color: Color3,
    DefaultValue: string,
    Order: number,
}

UIConfig.Stats = {
    Cash = {
        Key = "Cash",
        Name = "Cash",
        Title = "Cash",
        Icon = UIConfig.Icons.Money,
        Color = UIConfig.Colors.MoneyStat,
        DefaultValue = "$0",
        Order = 1,
    },
    Speed = {
        Key = "Speed",
        Name = "Speed",
        Title = "Speed",
        Icon = UIConfig.Icons.Speed,
        Color = UIConfig.Colors.SpeedStat,
        DefaultValue = "0",
        Order = 2,
    },
    Gems = {
        Key = "Gems",
        Name = "Gems",
        Title = "Gems",
        Icon = UIConfig.Icons.Gems,
        Color = UIConfig.Colors.GemsStat,
        DefaultValue = "0",
        Order = 3,
    },
    Wins = {
        Key = "Wins",
        Name = "Wins",
        Title = "Wins",
        Icon = UIConfig.Icons.Wins,
        Color = UIConfig.Colors.WinsStat,
        DefaultValue = "0",
        Order = 4,
    },
    Multiplier = {
        Key = "Multiplier",
        Name = "Multiplier",
        Title = "Multiplier",
        Icon = UIConfig.Icons.Multiplier,
        Color = UIConfig.Colors.SpeedMultiplier,
        DefaultValue = "x1.0",
        Order = 5,
    },
}

-- 4. MENU BUTTON DEFINITIONS
export type ButtonConfig = {
    Name: string,
    Title: string,
    Side: "Left" | "Right",
    Order: number,
    Icon: string,
    BgColor: Color3,
    TargetFrame: string,
}

UIConfig.Buttons = {
    -- Left Menu (Vertical stack)
    Shop = {
        Name = "Shop",
        Title = "Shop",
        Side = "Left",
        Order = 1,
        Icon = UIConfig.Icons.Shop,
        BgColor = UIConfig.Colors.Shop,
        TargetFrame = "ShopFrame",
    },
    Index = {
        Name = "Index",
        Title = "Index",
        Side = "Left",
        Order = 2,
        Icon = UIConfig.Icons.Index,
        BgColor = UIConfig.Colors.Index,
        TargetFrame = "IndexFrame",
    },
    Rebirth = {
        Name = "Rebirth",
        Title = "Rebirth",
        Side = "Left",
        Order = 3,
        Icon = UIConfig.Icons.Rebirth,
        BgColor = UIConfig.Colors.Rebirth,
        TargetFrame = "RebirthFrame",
    },
    Settings = {
        Name = "Settings",
        Title = "Settings",
        Side = "Left",
        Order = 4,
        Icon = UIConfig.Icons.Settings,
        BgColor = UIConfig.Colors.Settings,
        TargetFrame = "SettingsFrame",
    },

    -- Right Menu (Vertical stack)
    Pets = {
        Name = "Pets",
        Title = "Pets",
        Side = "Right",
        Order = 1,
        Icon = UIConfig.Icons.Pets,
        BgColor = UIConfig.Colors.Pets,
        TargetFrame = "PetsFrame",
    },
    Trails = {
        Name = "Trails",
        Title = "Trails",
        Side = "Right",
        Order = 2,
        Icon = UIConfig.Icons.Trails,
        BgColor = UIConfig.Colors.Trails,
        TargetFrame = "TrailsFrame",
    },
    DailyReward = {
        Name = "DailyReward",
        Title = "Daily",
        Side = "Right",
        Order = 3,
        Icon = UIConfig.Icons.DailyReward,
        BgColor = UIConfig.Colors.DailyReward,
        TargetFrame = "DailyRewardFrame",
    },
    Quests = {
        Name = "Quests",
        Title = "Quests",
        Side = "Right",
        Order = 4,
        Icon = UIConfig.Icons.Quests,
        BgColor = UIConfig.Colors.Quests,
        TargetFrame = "QuestFrame",
    },
}

-- 5. POPUP FRAME DEFINITIONS
export type FrameConfig = {
    Name: string,
    Title: string,
    HeaderColor: Color3,
    Size: UDim2,
    MinSize: Vector2,
    MaxSize: Vector2,
    AspectRatio: number,
}

UIConfig.Frames = {
    ShopFrame = {
        Name = "ShopFrame",
        Title = "Shop",
        HeaderColor = UIConfig.Colors.Shop,
        Size = UDim2.new(0, 640, 0, 480),
        MinSize = Vector2.new(300, 240),
        MaxSize = Vector2.new(800, 600),
        AspectRatio = 1.33,
    },
    PetsFrame = {
        Name = "PetsFrame",
        Title = "Pets Inventory",
        HeaderColor = UIConfig.Colors.Pets,
        Size = UDim2.new(0, 680, 0, 480),
        MinSize = Vector2.new(300, 240),
        MaxSize = Vector2.new(850, 600),
        AspectRatio = 1.41,
    },
    IndexFrame = {
        Name = "IndexFrame",
        Title = "Pet Index",
        HeaderColor = UIConfig.Colors.Index,
        Size = UDim2.new(0, 720, 0, 480),
        MinSize = Vector2.new(320, 240),
        MaxSize = Vector2.new(900, 600),
        AspectRatio = 1.5,
    },
    TrailsFrame = {
        Name = "TrailsFrame",
        Title = "Trails",
        HeaderColor = UIConfig.Colors.Trails,
        Size = UDim2.new(0, 640, 0, 460),
        MinSize = Vector2.new(300, 240),
        MaxSize = Vector2.new(800, 580),
        AspectRatio = 1.39,
    },
    SettingsFrame = {
        Name = "SettingsFrame",
        Title = "Settings",
        HeaderColor = UIConfig.Colors.Settings,
        Size = UDim2.new(0, 480, 0, 380),
        MinSize = Vector2.new(280, 220),
        MaxSize = Vector2.new(600, 480),
        AspectRatio = 1.26,
    },
    RebirthFrame = {
        Name = "RebirthFrame",
        Title = "Rebirth",
        HeaderColor = UIConfig.Colors.Rebirth,
        Size = UDim2.new(0, 520, 0, 400),
        MinSize = Vector2.new(280, 220),
        MaxSize = Vector2.new(650, 500),
        AspectRatio = 1.30,
    },
    DailyRewardFrame = {
        Name = "DailyRewardFrame",
        Title = "Daily Rewards",
        HeaderColor = UIConfig.Colors.DailyReward,
        Size = UDim2.new(0, 600, 0, 420),
        MinSize = Vector2.new(300, 240),
        MaxSize = Vector2.new(750, 520),
        AspectRatio = 1.42,
    },
    QuestFrame = {
        Name = "QuestFrame",
        Title = "Quests",
        HeaderColor = UIConfig.Colors.Quests,
        Size = UDim2.new(0, 620, 0, 440),
        MinSize = Vector2.new(300, 240),
        MaxSize = Vector2.new(780, 550),
        AspectRatio = 1.40,
    },
}

-- 6. TYPOGRAPHY & SIZES
UIConfig.Fonts = {
    HeroTitle = Enum.Font.FredokaOne,
    ButtonTitle = Enum.Font.FredokaOne,
    StatNumber = Enum.Font.FredokaOne,
    Header = Enum.Font.GothamBlack,
    Body = Enum.Font.GothamBold,
    Caption = Enum.Font.GothamMedium,
}

UIConfig.FontSizes = {
    HeroTitle = 28,
    MenuButton = 20,
    StatNumber = 24,
    Header = 22,
    Body = 14,
    Small = 12,
}

UIConfig.Sizes = {
    MenuButton = UDim2.new(0, 160, 0, 52),
    RightButton = UDim2.new(0, 56, 0, 56),
    StatRow = UDim2.new(1, 0, 0, 36),
    StatIcon = UDim2.new(0, 32, 0, 32),
    HeaderHeight = UDim2.new(1, 0, 0, 48),
    CloseButton = UDim2.new(0, 36, 0, 36),
}

UIConfig.CornerRadius = {
    Button = UDim.new(0, 8),
    Popup = UDim.new(0, 8),
    Card = UDim.new(0, 6),
    Badge = UDim.new(0, 6),
    Small = UDim.new(0, 4),
    Pill = UDim.new(0, 18),
}

UIConfig.StrokeThickness = {
    MainButton = 3.5,
    Popup = 4.0,
    Card = 2.0,
    Stat = 2.0,
    Small = 1.5,
}

UIConfig.Responsive = {
    MobileBreakpoint = 600,
    TabletBreakpoint = 900,
    BaseResolution = Vector2.new(1920, 1080),
}

return UIConfig
