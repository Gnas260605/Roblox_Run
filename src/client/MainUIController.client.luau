--!strict
--[[
    Main UI controller resolves the live HUD tree and preserves the existing
    Studio-authored visual design. This script only binds runtime data and
    toggles existing UI state.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SpeedMath = require(ReplicatedStorage.Shared.SpeedMath)
local ProgressionConfig = require(ReplicatedStorage.Shared.Config.ProgressionConfig)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui", 10) :: PlayerGui?

if not playerGui then
    warn("[MainUIController] Khong tim thay PlayerGui!")
    return
end

local screenGui = playerGui:WaitForChild("ScreenGui", 10) or playerGui:WaitForChild("MainUI", 10)
if not screenGui or not screenGui:IsA("ScreenGui") then
    warn("[MainUIController] Khong tim thay ScreenGui trong PlayerGui!")
    return
end

screenGui.Enabled = true

local function ensureVisible(gui: Instance?)
    if gui and gui:IsA("GuiObject") then
        gui.Visible = true
    end
end

local function findDescendant(root: Instance?, name: string): Instance?
    if not root then
        return nil
    end
    return root:FindFirstChild(name, true)
end

local function findPath(root: Instance?, path: string): Instance?
    local current = root
    for segment in string.gmatch(path, "[^.]+") do
        current = current and current:FindFirstChild(segment) or nil
        if not current then
            return nil
        end
    end
    return current
end

local function findGuiObject(paths: { string }): GuiObject?
    for _, path in ipairs(paths) do
        local instance = findPath(screenGui, path)
        if instance and instance:IsA("GuiObject") then
            return instance
        end
    end
    return nil
end

local function findGuiButton(paths: { string }): GuiButton?
    for _, path in ipairs(paths) do
        local instance = findPath(screenGui, path)
        if instance and instance:IsA("GuiButton") then
            return instance
        end
    end
    return nil
end

local function findValueLabel(root: GuiObject?, names: { string }): TextLabel?
    if not root then
        return nil
    end

    for _, name in ipairs(names) do
        local child = findDescendant(root, name)
        if child and child:IsA("TextLabel") then
            return child
        end
    end

    for _, child in ipairs(root:GetDescendants()) do
        if child:IsA("TextLabel") and child.Name ~= "TextLabel" then
            return child
        end
    end

    return nil
end

local appRoot = screenGui:FindFirstChild("App")
local hudRoot = appRoot and appRoot:FindFirstChild("HUD")
local windowsRoot = appRoot and appRoot:FindFirstChild("Windows")
local overlayRoot = appRoot and appRoot:FindFirstChild("Overlay")
local controllersRoot = screenGui:FindFirstChild("Controllers")
local hasExternalMenuController = controllersRoot and controllersRoot:FindFirstChild("MenuController", true) ~= nil
local hasInlineIndexButtonController = screenGui:FindFirstChild("IndexButtonController", true) ~= nil

for _, gui in ipairs({ appRoot, hudRoot, windowsRoot }) do
    ensureVisible(gui)
end

local refs = {
    Buttons = {
        Shop = findGuiButton({ "App.HUD.LeftMenu.MainButtons.Shop", "Shop", "ShopButton" }),
        Pet = findGuiButton({ "App.HUD.LeftMenu.MainButtons.Pet", "PetsButton" }),
        Index = findGuiButton({ "App.HUD.LeftMenu.MainButtons.Index", "Index", "IndexButton" }),
        SlowMode = findGuiButton({ "App.HUD.LeftMenu.Toggles.SlowModeToggle", "SlowModeToggle" }),
        Egg = findGuiButton({ "App.HUD.RightMenu.Egg", "Egg", "EggButton" }),
        Rebirth = findGuiButton({ "App.HUD.RightMenu.Rebirth", "Rebirth" }),
    },
    Windows = {
        Shop = findGuiObject({ "App.Windows.ShopFrame", "ShopFrame" }),
        Index = findGuiObject({ "App.Windows.IndexFrame", "IndexFrame" }),
        Pets = findGuiObject({ "App.Windows.PetsFrame", "PetsFrame" }),
        Rebirth = findGuiObject({ "App.Windows.RebirthFrame", "RebirthFrame" }),
    },
    Stats = {
        Speed = findGuiObject({ "App.HUD.BottomStats.Speed", "Speed", "SpeedStat" }),
        Wins = findGuiObject({ "App.HUD.BottomStats.Win", "App.HUD.BottomStats.Wins", "Win", "WinsStat" }),
        Cash = findGuiObject({ "App.HUD.BottomStats.Cash", "Cash", "MoneyStat" }),
    },
    Top = {
        WallStatus = findGuiObject({ "App.HUD.TopCenter.WallStatus", "WallStatus" }),
        ChaseStatus = findGuiObject({ "App.HUD.TopCenter.ChaseStatus", "ChaseStatus" }),
    },
}

local wallTitle = refs.Top.WallStatus and findDescendant(refs.Top.WallStatus, "Title")
local wallRequirement = refs.Top.WallStatus and findDescendant(refs.Top.WallStatus, "Requirement")
local wallProgressBar = refs.Top.WallStatus and findDescendant(refs.Top.WallStatus, "ProgressBar")
local wallProgressFill = wallProgressBar and findDescendant(wallProgressBar, "Fill")
local chaseTitle = refs.Top.ChaseStatus and findDescendant(refs.Top.ChaseStatus, "Title")

local speedValueLabel = findValueLabel(refs.Stats.Speed, { "speed", "ValueLabel", "Value", "Amount" })
local cashValueLabel = findValueLabel(refs.Stats.Cash, { "cash", "ValueLabel", "Value", "Amount" })
local winsValueLabel = findValueLabel(refs.Stats.Wins, { "Win", "Wins", "ValueLabel", "Value", "Amount" })

local managedFrames = {
    refs.Windows.Shop,
    refs.Windows.Index,
    refs.Windows.Pets,
    refs.Windows.Rebirth,
}

local function bindButton(button: GuiButton?, onClick: () -> ())
    if not button then
        return
    end

    button.Visible = true
    button.Active = true
    button.Selectable = true
    button.Activated:Connect(onClick)
end

local function openExclusive(targetFrame: GuiObject?)
    if not targetFrame then
        return
    end

    local shouldOpen = not targetFrame.Visible
    for _, frame in ipairs(managedFrames) do
        if frame then
            frame.Visible = false
        end
    end
    targetFrame.Visible = shouldOpen
end

local function bindWindowButton(button: GuiButton?, targetFrame: GuiObject?, missingFrameName: string, shouldBind: boolean?)
    if not button then
        return
    end

    button.Visible = true
    button.Active = true
    button.Selectable = true

    if shouldBind == false then
        return
    end

    if not targetFrame then
        warn(string.format("[MainUIController] Missing frame for button %s -> %s", button.Name, missingFrameName))
        return
    end

    bindButton(button, function()
        openExclusive(targetFrame)
    end)
end

if not hasExternalMenuController then
    bindButton(refs.Buttons.Shop, function()
        openExclusive(refs.Windows.Shop)
    end)
else
    -- Studio MenuController currently exists under ScreenGui.Controllers and can
    -- fail to resolve the HUD tree from that parent, so Shop gets a safe local fallback.
    bindWindowButton(refs.Buttons.Shop, refs.Windows.Shop, "ShopFrame")
end

bindWindowButton(refs.Buttons.Index, refs.Windows.Index, "IndexFrame", not hasInlineIndexButtonController)
bindWindowButton(refs.Buttons.Pet, refs.Windows.Pets, "PetsFrame")
bindWindowButton(refs.Buttons.Rebirth, refs.Windows.Rebirth, "RebirthFrame")

for _, frame in ipairs(managedFrames) do
    if frame then
        local closeButton = findDescendant(frame, "CloseBtn")
        if closeButton and closeButton:IsA("GuiButton") then
            bindButton(closeButton, function()
                frame.Visible = false
            end)
        end
    end
end

local remotesFolder = ReplicatedStorage:WaitForChild("Remotes", 10)
local statsEvent = remotesFolder and remotesFolder:WaitForChild("StatsUpdated", 10) :: RemoteEvent?
local setSlowModeEvent = remotesFolder and remotesFolder:WaitForChild("SetSlowMode", 10) :: RemoteEvent?
local getStatsSnapshot = remotesFolder and remotesFolder:WaitForChild("GetStatsSnapshot", 10) :: RemoteFunction?

local isSlowMode = false

if refs.Buttons.SlowMode then
    local knob = findDescendant(refs.Buttons.SlowMode, "Knob") or findDescendant(refs.Buttons.SlowMode, "Checkbox")
    bindButton(refs.Buttons.SlowMode, function()
        isSlowMode = not isSlowMode
        if knob and knob:IsA("GuiObject") then
            knob.BackgroundColor3 = if isSlowMode then Color3.fromRGB(46, 204, 113) else Color3.fromRGB(80, 85, 100)
        end
        if setSlowModeEvent then
            setSlowModeEvent:FireServer(isSlowMode)
        end
    end)
end

if refs.Buttons.Egg and overlayRoot and overlayRoot:IsA("GuiObject") then
    bindButton(refs.Buttons.Egg, function()
        overlayRoot.Visible = not overlayRoot.Visible
    end)
end

if refs.Buttons.Pet then
    refs.Buttons.Pet.Active = true
    refs.Buttons.Pet.Selectable = true
end

local function setText(label: Instance?, text: string)
    if label and label:IsA("TextLabel") then
        label.Text = text
    end
end

local function updateWallProgress(progress: number)
    if wallProgressFill and wallProgressFill:IsA("Frame") then
        wallProgressFill.Size = UDim2.new(math.clamp(progress, 0, 1), 0, 1, 0)
    end
end

local function updateStats(stats: any)
    if not stats then
        return
    end

    setText(speedValueLabel, SpeedMath.FormatCompact(stats.Speed or 0))
    setText(cashValueLabel, SpeedMath.FormatCompact(stats.Coins or 0))
    setText(winsValueLabel, SpeedMath.FormatCompact(stats.Wins or 0))
    setText(wallTitle, string.upper(stats.NextWallDisplayName or stats.NextWallName or "WALL"))
    setText(wallRequirement, string.format("Need %s Speed", SpeedMath.FormatCompact(stats.NextWallRequiredSpeed or 0)))
    updateWallProgress(stats.NextWallProgress or 0)

    if chaseTitle and chaseTitle:IsA("TextLabel") then
        chaseTitle.Text = if stats.IsChasing then "RUN!" else "--"
    end
end

if getStatsSnapshot then
    local ok, snapshot = pcall(function()
        return getStatsSnapshot:InvokeServer()
    end)
    if ok and snapshot then
        updateStats(snapshot)
        print(string.format(
            "[Progression] ClientConfigVersion=%s ServerConfigVersion=%s",
            tostring(ProgressionConfig.Version),
            tostring(snapshot.ConfigVersion)
        ))
    else
        warn("[MainUIController] Failed to fetch initial stats snapshot")
    end
end

if statsEvent then
    statsEvent.OnClientEvent:Connect(function(stats)
        updateStats(stats)
    end)
end

pcall(function()
    require(script.Parent.Controllers.TreadmillController)
    require(script.Parent.Controllers.WallController)
    require(script.Parent.Controllers.ChaseController)
end)

print("[Client] MainUIController ready")
