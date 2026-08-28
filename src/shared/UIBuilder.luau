--!strict
--[[
    UIBuilder.luau
    Non-destructive UI Builder & Component Registry for ScreenGui
    
    Principles:
    1. UIConfig is the single source of truth.
    2. Inspects existing UI first.
    3. Reuses & preserves all existing working UI without overwriting or renaming.
    4. Generates ONLY missing components.
    5. Organizes hierarchy cleanly into:
       ScreenGui
       ├── HUD (Stats: Cash, Gems, Wins, Speed, Multiplier)
       ├── LeftMenu (Shop, Index, Rebirth, Settings)
       ├── RightMenu (Pets, Trails, DailyReward, Quests)
       ├── Frames (ShopFrame, PetsFrame, IndexFrame, TrailsFrame, SettingsFrame, RebirthFrame, DailyRewardFrame, QuestFrame)
       ├── SlowModeToggle
       └── MenuController
    6. Compatible with Roblox Studio Edit Mode and runtime PlayerGui.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local sharedFolder = script.Parent
local UIConfig = require(sharedFolder.UIConfig)
local UIUtils = require(sharedFolder.UIUtils)

local UIBuilder = {}

export type BuildReport = {
    Reused: {string},
    Created: {string},
    Hierarchy: {[string]: any},
}

-- Helper: Locate an instance recursively by candidate names
local function findExisting(parent: Instance, candidateNames: {string}): GuiObject?
    for _, name in ipairs(candidateNames) do
        local found = parent:FindFirstChild(name, true)
        if found and found:IsA("GuiObject") then
            return found
        end
    end
    return nil
end

-- Helper: Ensure a container Frame exists under parent and has correct properties
local function ensureContainerFrame(parent: Instance, name: string, defaultProps: {[string]: any}): Frame
    local frame = parent:FindFirstChild(name)
    if not (frame and frame:IsA("Frame")) then
        frame = Instance.new("Frame")
        frame.Name = name
        frame.Parent = parent
    end

    for prop, val in pairs(defaultProps) do
        (frame :: any)[prop] = val
    end
    return frame :: Frame
end

-- Main Build & Reorganize Function
function UIBuilder.Build(screenGui: ScreenGui): BuildReport
    local report: BuildReport = {
        Reused = {},
        Created = {},
        Hierarchy = {},
    }

    screenGui.ResetOnSpawn = false
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    -- ========================================================================
    -- 1. ENSURE STRUCTURAL CONTAINERS
    -- ========================================================================
    local hud = ensureContainerFrame(screenGui, "HUD", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        ClipsDescendants = false,
        Visible = true,
        ZIndex = 5,
    })

    local statsContainer = ensureContainerFrame(hud, "StatsContainer", {
        Size = UDim2.new(0, 320, 0, 220),
        Position = UDim2.new(0, 16, 1, -230),
        BackgroundTransparency = 1,
        ClipsDescendants = false,
        Visible = true,
        ZIndex = 5,
    })

    local statsList = statsContainer:FindFirstChildOfClass("UIListLayout")
    if not statsList then
        statsList = Instance.new("UIListLayout")
        statsList.Padding = UDim.new(0, 6)
        statsList.FillDirection = Enum.FillDirection.Vertical
        statsList.VerticalAlignment = Enum.VerticalAlignment.Bottom
        statsList.SortOrder = Enum.SortOrder.LayoutOrder
        statsList.Parent = statsContainer
    end

    local leftMenu = ensureContainerFrame(screenGui, "LeftMenu", {
        Size = UDim2.new(0, 170, 0, 340),
        Position = UDim2.new(0, 14, 0.30, 0),
        BackgroundTransparency = 1,
        ClipsDescendants = false,
        Visible = true,
        ZIndex = 10,
    })

    local leftList = leftMenu:FindFirstChildOfClass("UIListLayout")
    if not leftList then
        leftList = Instance.new("UIListLayout")
        leftList.Padding = UDim.new(0, 8)
        leftList.FillDirection = Enum.FillDirection.Vertical
        leftList.SortOrder = Enum.SortOrder.LayoutOrder
        leftList.Parent = leftMenu
    end

    local rightMenu = ensureContainerFrame(screenGui, "RightMenu", {
        Size = UDim2.new(0, 68, 0, 300),
        Position = UDim2.new(1, -78, 0.30, 0),
        BackgroundTransparency = 1,
        ClipsDescendants = false,
        Visible = true,
        ZIndex = 10,
    })

    local rightList = rightMenu:FindFirstChildOfClass("UIListLayout")
    if not rightList then
        rightList = Instance.new("UIListLayout")
        rightList.Padding = UDim.new(0, 10)
        rightList.FillDirection = Enum.FillDirection.Vertical
        rightList.SortOrder = Enum.SortOrder.LayoutOrder
        rightList.Parent = rightMenu
    end

    local frames = ensureContainerFrame(screenGui, "Frames", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        ClipsDescendants = false,
        Visible = true,
        ZIndex = 20,
    })

    -- ========================================================================
    -- 2. AUDIT & REUSE / GENERATE HUD STATS
    -- ========================================================================
    local statCandidates: {[string]: {string}} = {
        Cash = { "Cash", "MoneyStat", "CashStat", "Money" },
        Speed = { "Speed", "SpeedStat", "SpeedValue" },
        Gems = { "Gems", "GemsStat", "GemStat" },
        Wins = { "Wins", "WinsStat", "WinStat" },
        Multiplier = { "Multiplier", "MultiplierStat", "SpeedMultiplier" },
    }

    for statKey, cfg in pairs(UIConfig.Stats) do
        local candidates = statCandidates[statKey] or { statKey }
        local existing = findExisting(screenGui, candidates)

        if existing then
            -- Reuse existing stat instance: reset local position for UIListLayout
            existing.Parent = statsContainer
            existing.Position = UDim2.new(0, 0, 0, 0)
            existing.Visible = true
            if existing:IsA("GuiObject") then
                existing.LayoutOrder = cfg.Order
            end
            table.insert(report.Reused, "HUD." .. statKey .. " (" .. existing.Name .. ")")
        else
            -- Create missing stat badge
            local badge = UIUtils.CreateStatBadge({
                Name = cfg.Name,
                IconAsset = cfg.Icon,
                ValueText = cfg.DefaultValue,
                TextColor = cfg.Color,
                Parent = statsContainer,
            })
            badge.Position = UDim2.new(0, 0, 0, 0)
            badge.Visible = true
            badge.LayoutOrder = cfg.Order
            table.insert(report.Created, "HUD." .. statKey)
        end
    end

    -- ========================================================================
    -- 3. AUDIT & REUSE / GENERATE MENU BUTTONS
    -- ========================================================================
    local buttonCandidates: {[string]: {string}} = {
        Shop = { "Shop", "ShopButton", "ShopBtn" },
        Index = { "Index", "IndexButton", "IndexBtn" },
        Rebirth = { "Rebirth", "RebirthButton", "RebirthBtn" },
        Settings = { "Settings", "SettingsButton", "SettingsBtn" },
        Pets = { "Pets", "PetsButton", "PetsBtn" },
        Trails = { "Trails", "TrailsButton", "TrailsBtn" },
        DailyReward = { "DailyReward", "DailyRewardButton", "DailyBtn", "Daily" },
        Quests = { "Quests", "QuestsButton", "QuestButton", "Quest" },
    }

    for btnKey, btnCfg in pairs(UIConfig.Buttons) do
        local candidates = buttonCandidates[btnKey] or { btnKey }
        local existing = findExisting(screenGui, candidates)
        local targetParent = if btnCfg.Side == "Left" then leftMenu else rightMenu

        if existing then
            -- Reuse existing button: reset local position for UIListLayout
            existing.Parent = targetParent
            existing.Position = UDim2.new(0, 0, 0, 0)
            existing.Visible = true
            if existing:IsA("GuiObject") then
                existing.LayoutOrder = btnCfg.Order
            end
            table.insert(report.Reused, btnCfg.Side .. "Menu." .. btnKey .. " (" .. existing.Name .. ")")
        else
            -- Create missing button
            local isSquare = (btnCfg.Side == "Right")
            local newBtn = UIUtils.CreateMenuButton({
                Name = btnCfg.Name,
                Title = btnCfg.Title,
                IconAsset = btnCfg.Icon,
                BgColor = btnCfg.BgColor,
                Parent = targetParent,
                IsSquare = isSquare,
            })
            newBtn.Position = UDim2.new(0, 0, 0, 0)
            newBtn.Visible = true
            newBtn.LayoutOrder = btnCfg.Order
            table.insert(report.Created, btnCfg.Side .. "Menu." .. btnKey)
        end
    end

    -- ========================================================================
    -- 4. AUDIT & REUSE / GENERATE POPUP FRAMES
    -- ========================================================================
    local frameCandidates: {[string]: {string}} = {
        ShopFrame = { "ShopFrame", "ShopModal" },
        PetsFrame = { "PetsFrame", "PetInventory", "PetsModal" },
        IndexFrame = { "IndexFrame", "IndexModal", "PetIndex" },
        TrailsFrame = { "TrailsFrame", "TrailsModal" },
        SettingsFrame = { "SettingsFrame", "SettingsModal" },
        RebirthFrame = { "RebirthFrame", "RebirthModal" },
        DailyRewardFrame = { "DailyRewardFrame", "DailyRewardModal", "DailyRewardsFrame" },
        QuestFrame = { "QuestFrame", "QuestsFrame", "QuestModal" },
    }

    for frameKey, frameCfg in pairs(UIConfig.Frames) do
        local candidates = frameCandidates[frameKey] or { frameKey }
        local existing = findExisting(screenGui, candidates)

        if existing then
            -- Reuse existing frame
            existing.Parent = frames
            table.insert(report.Reused, "Frames." .. frameKey .. " (" .. existing.Name .. ")")
        else
            -- Create missing frame
            local newFrame = UIUtils.CreateStandardPopupFrame({
                Name = frameCfg.Name,
                Title = frameCfg.Title,
                HeaderColor = frameCfg.HeaderColor,
                Size = frameCfg.Size,
                MinSize = frameCfg.MinSize,
                MaxSize = frameCfg.MaxSize,
                AspectRatio = frameCfg.AspectRatio,
                Parent = frames,
            })
            table.insert(report.Created, "Frames." .. frameKey)
        end
    end

    -- ========================================================================
    -- 5. PRESERVE SLOW MODE TOGGLE
    -- ========================================================================
    local slowToggle = findExisting(screenGui, { "SlowModeToggle", "SlowMode", "SlowModeContainer" })
    if slowToggle then
        slowToggle.Parent = leftMenu
        slowToggle.Position = UDim2.new(0, 0, 0, 0)
        slowToggle.Visible = true
        if slowToggle:IsA("GuiObject") then
            slowToggle.LayoutOrder = 99
        end
        table.insert(report.Reused, "SlowModeToggle (" .. slowToggle.Name .. ")")
    end

    -- ========================================================================
    -- 6. RESPONSIVE SCALING & SAFETY CHECKS
    -- ========================================================================
    local uiScale = screenGui:FindFirstChildOfClass("UIScale")
    if not uiScale then
        uiScale = Instance.new("UIScale")
        uiScale.Scale = 1.0
        uiScale.Parent = screenGui
    end

    print(string.format("✅ [UIBuilder] UI Built successfully. Reused: %d, Created: %d components.", #report.Reused, #report.Created))
    return report
end

return UIBuilder