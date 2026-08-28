--!strict
-- Speed Breakers Studio UI Admin Panel
-- Phase A: tree resolver, mapping audit, and safe preview helpers for Edit mode.

local StarterGui = game:GetService("StarterGui")
local ChangeHistoryService = game:GetService("ChangeHistoryService")

local TOOLBAR_NAME = "Speed Breakers UI"
local BUTTON_NAME = "UI Admin"
local WIDGET_TITLE = "Speed Breakers UI Admin"

type GuiButtonLike = TextButton
type Severity = "PASS" | "WARN" | "FAIL" | "INFO"
type TargetBehavior = "Window" | "Overlay" | "None"
type ComponentDef = {
    Id: string,
    DisplayName: string,
    Kind: string,
    Path: string,
    ExpectedClass: string?,
    TargetBehavior: TargetBehavior,
    TargetPath: string?,
    Notes: string?,
}
type AuditEntry = {
    Severity: Severity,
    Title: string,
    Detail: string,
    Path: string?,
}

local Registry: { ComponentDef } = {
    {
        Id = "ShopButton",
        DisplayName = "Shop",
        Kind = "Button",
        Path = "StarterGui.ScreenGui.App.HUD.LeftMenu.MainButtons.Shop",
        ExpectedClass = "ImageButton",
        TargetBehavior = "Window",
        TargetPath = "StarterGui.ScreenGui.App.Windows.ShopFrame",
    },
    {
        Id = "PetButton",
        DisplayName = "Pet",
        Kind = "Button",
        Path = "StarterGui.ScreenGui.App.HUD.LeftMenu.MainButtons.Pet",
        ExpectedClass = "ImageButton",
        TargetBehavior = "Window",
        TargetPath = "StarterGui.ScreenGui.App.Windows.PetsFrame",
    },
    {
        Id = "IndexButton",
        DisplayName = "Index",
        Kind = "Button",
        Path = "StarterGui.ScreenGui.App.HUD.LeftMenu.MainButtons.Index",
        ExpectedClass = "ImageButton",
        TargetBehavior = "Window",
        TargetPath = "StarterGui.ScreenGui.App.Windows.IndexFrame",
    },
    {
        Id = "EggButton",
        DisplayName = "Egg",
        Kind = "OverlayAction",
        Path = "StarterGui.ScreenGui.App.HUD.RightMenu.Egg",
        ExpectedClass = "ImageButton",
        TargetBehavior = "Overlay",
        TargetPath = "StarterGui.ScreenGui.App.Overlay",
        Notes = "Current runtime toggles Overlay instead of opening a window.",
    },
    {
        Id = "RebirthButton",
        DisplayName = "Rebirth",
        Kind = "Button",
        Path = "StarterGui.ScreenGui.App.HUD.RightMenu.Rebirth",
        ExpectedClass = "ImageButton",
        TargetBehavior = "Window",
        TargetPath = "StarterGui.ScreenGui.App.Windows.RebirthFrame",
    },
    {
        Id = "SlowModeToggle",
        DisplayName = "Slow Mode",
        Kind = "Toggle",
        Path = "StarterGui.ScreenGui.App.HUD.LeftMenu.Toggles.SlowModeToggle",
        ExpectedClass = "TextButton",
        TargetBehavior = "None",
    },
    {
        Id = "WallStatus",
        DisplayName = "Wall Status",
        Kind = "TopStatus",
        Path = "StarterGui.ScreenGui.App.HUD.TopCenter.WallStatus",
        ExpectedClass = "Frame",
        TargetBehavior = "None",
    },
    {
        Id = "ChaseStatus",
        DisplayName = "Chase Status",
        Kind = "TopStatus",
        Path = "StarterGui.ScreenGui.App.HUD.TopCenter.ChaseStatus",
        ExpectedClass = "Frame",
        TargetBehavior = "None",
    },
    {
        Id = "SpeedStat",
        DisplayName = "Speed",
        Kind = "StatCard",
        Path = "StarterGui.ScreenGui.App.HUD.BottomStats.Speed",
        ExpectedClass = "Frame",
        TargetBehavior = "None",
    },
    {
        Id = "WinStat",
        DisplayName = "Wins",
        Kind = "StatCard",
        Path = "StarterGui.ScreenGui.App.HUD.BottomStats.Win",
        ExpectedClass = "Frame",
        TargetBehavior = "None",
    },
    {
        Id = "CashStat",
        DisplayName = "Cash",
        Kind = "StatCard",
        Path = "StarterGui.ScreenGui.App.HUD.BottomStats.Cash",
        ExpectedClass = "Frame",
        TargetBehavior = "None",
    },
    {
        Id = "ShopFrame",
        DisplayName = "Shop Frame",
        Kind = "Window",
        Path = "StarterGui.ScreenGui.App.Windows.ShopFrame",
        ExpectedClass = "Frame",
        TargetBehavior = "None",
    },
    {
        Id = "IndexFrame",
        DisplayName = "Index Frame",
        Kind = "Window",
        Path = "StarterGui.ScreenGui.App.Windows.IndexFrame",
        ExpectedClass = "Frame",
        TargetBehavior = "None",
    },
    {
        Id = "PetsFrame",
        DisplayName = "Pets Frame",
        Kind = "Window",
        Path = "StarterGui.ScreenGui.App.Windows.PetsFrame",
        ExpectedClass = "Frame",
        TargetBehavior = "None",
    },
    {
        Id = "RebirthFrame",
        DisplayName = "Rebirth Frame",
        Kind = "Window",
        Path = "StarterGui.ScreenGui.App.Windows.RebirthFrame",
        ExpectedClass = "Frame",
        TargetBehavior = "None",
    },
}

local Resolver = {}

local function splitPath(path: string): { string }
    local segments = {}
    for segment in string.gmatch(path, "[^.]+") do
        table.insert(segments, segment)
    end
    return segments
end

function Resolver.resolve(path: string, expectedClass: string?): Instance?
    local segments = splitPath(path)
    local current: Instance = game

    for index, segment in ipairs(segments) do
        if index == 1 and segment == "StarterGui" then
            current = StarterGui
        elseif index == 1 and segment == "game" then
            current = game
        else
            local nextNode = current:FindFirstChild(segment)
            if not nextNode then
                return nil
            end
            current = nextNode
        end
    end

    if expectedClass and current.ClassName ~= expectedClass then
        return nil
    end

    return current
end

function Resolver.findScreenGui(): ScreenGui?
    local screenGui = StarterGui:FindFirstChild("ScreenGui") or StarterGui:FindFirstChild("MainUI")
    if screenGui and screenGui:IsA("ScreenGui") then
        return screenGui
    end
    return nil
end

function Resolver.collectTargets(): { [string]: GuiObject? }
    return {
        Shop = Resolver.resolve("StarterGui.ScreenGui.App.Windows.ShopFrame", "Frame") :: GuiObject?,
        Pet = Resolver.resolve("StarterGui.ScreenGui.App.Windows.PetsFrame", "Frame") :: GuiObject?,
        Index = Resolver.resolve("StarterGui.ScreenGui.App.Windows.IndexFrame", "Frame") :: GuiObject?,
        Rebirth = Resolver.resolve("StarterGui.ScreenGui.App.Windows.RebirthFrame", "Frame") :: GuiObject?,
        Overlay = Resolver.resolve("StarterGui.ScreenGui.App.Overlay", "Frame") :: GuiObject?,
        HUD = Resolver.resolve("StarterGui.ScreenGui.App.HUD", "Frame") :: GuiObject?,
    }
end

local PreviewState = {
    PreviewEnabled = false,
    SingleWindowMode = true,
    ShowHud = true,
    ActiveWindowName = nil :: string?,
    OriginalVisible = {} :: { [Instance]: boolean },
}

function PreviewState.trackVisible(instance: Instance?)
    if instance and instance:IsA("GuiObject") and PreviewState.OriginalVisible[instance] == nil then
        PreviewState.OriginalVisible[instance] = instance.Visible
    end
end

function PreviewState.restoreOriginalState()
    for instance, visible in pairs(PreviewState.OriginalVisible) do
        if instance.Parent and instance:IsA("GuiObject") then
            instance.Visible = visible
        end
    end
    PreviewState.OriginalVisible = {}
    PreviewState.ActiveWindowName = nil
end

local toolbar = plugin:CreateToolbar(TOOLBAR_NAME)
local toolbarButton = toolbar:CreateButton(
    BUTTON_NAME,
    "Open the Speed Breakers Studio UI Admin Panel",
    "rbxassetid://10734950309"
)
toolbarButton.ClickableWhenViewportHidden = true

local widgetInfo = DockWidgetPluginGuiInfo.new(
    Enum.InitialDockState.Right,
    true,
    false,
    420,
    620,
    360,
    420
)

local widget = plugin:CreateDockWidgetPluginGui("SpeedBreakersUIAdminWidget", widgetInfo)
widget.Title = WIDGET_TITLE

local root = Instance.new("Frame")
root.Name = "Root"
root.Size = UDim2.fromScale(1, 1)
root.BackgroundColor3 = Color3.fromRGB(23, 26, 32)
root.BorderSizePixel = 0
root.Parent = widget

local rootPadding = Instance.new("UIPadding")
rootPadding.PaddingTop = UDim.new(0, 12)
rootPadding.PaddingBottom = UDim.new(0, 12)
rootPadding.PaddingLeft = UDim.new(0, 12)
rootPadding.PaddingRight = UDim.new(0, 12)
rootPadding.Parent = root

local rootList = Instance.new("UIListLayout")
rootList.Padding = UDim.new(0, 8)
rootList.FillDirection = Enum.FillDirection.Vertical
rootList.SortOrder = Enum.SortOrder.LayoutOrder
rootList.Parent = root

local function styleButton(button: GuiButtonLike, color: Color3)
    button.AutoButtonColor = false
    button.BackgroundColor3 = color
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 14
    button.BorderSizePixel = 0

    local corner = button:FindFirstChild("UICorner") or Instance.new("UICorner")
    corner.Name = "UICorner"
    corner.Parent = button
    if corner:IsA("UICorner") then
        corner.CornerRadius = UDim.new(0, 8)
    end

    local stroke = button:FindFirstChild("UIStroke") or Instance.new("UIStroke")
    stroke.Name = "UIStroke"
    stroke.Parent = button
    if stroke:IsA("UIStroke") then
        stroke.Color = Color3.fromRGB(7, 10, 13)
        stroke.Thickness = 2
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    end
end

local function createLabel(text: string, height: number, size: number, color: Color3, parent: Instance?): TextLabel
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.new(1, 0, 0, height)
    label.Font = Enum.Font.GothamBold
    label.TextSize = size
    label.TextColor3 = color
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextWrapped = true
    label.Text = text
    label.Parent = parent or root
    return label
end

local function createSection(text: string): TextLabel
    return createLabel(text, 22, 15, Color3.fromRGB(238, 241, 245), root)
end

local function createInfoCard(height: number): Frame
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, height)
    card.BackgroundColor3 = Color3.fromRGB(31, 36, 44)
    card.BorderSizePixel = 0
    card.Parent = root

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = card

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(56, 64, 78)
    stroke.Thickness = 1.5
    stroke.Parent = card

    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, 10)
    padding.PaddingBottom = UDim.new(0, 10)
    padding.PaddingLeft = UDim.new(0, 10)
    padding.PaddingRight = UDim.new(0, 10)
    padding.Parent = card

    return card
end

local function createActionButton(parent: Instance, text: string, color: Color3, widthScale: number?): TextButton
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(widthScale or 1, 0, 0, 32)
    button.Text = text
    styleButton(button, color)
    button.Parent = parent
    return button
end

local function createRow(parent: Instance, height: number): Frame
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, height)
    row.BackgroundTransparency = 1
    row.Parent = parent

    local rowList = Instance.new("UIListLayout")
    rowList.FillDirection = Enum.FillDirection.Horizontal
    rowList.Padding = UDim.new(0, 8)
    rowList.VerticalAlignment = Enum.VerticalAlignment.Center
    rowList.Parent = row

    return row
end

local titleLabel = createLabel("Studio UI Admin", 30, 20, Color3.fromRGB(255, 255, 255), root)
titleLabel.Font = Enum.Font.FredokaOne

local subtitleLabel = createLabel("Audit current ScreenGui > Controllers / App and preview safe targets.", 38, 13, Color3.fromRGB(183, 190, 201), root)

local actionsCard = createInfoCard(78)
local actionsList = Instance.new("UIListLayout")
actionsList.FillDirection = Enum.FillDirection.Vertical
actionsList.Padding = UDim.new(0, 8)
actionsList.Parent = actionsCard

local firstRow = createRow(actionsCard, 32)
local previewToggleButton = createActionButton(firstRow, "Preview: OFF", Color3.fromRGB(95, 99, 110), 0.32)
local refreshAuditButton = createActionButton(firstRow, "Run Audit", Color3.fromRGB(63, 116, 198), 0.32)
local restoreButton = createActionButton(firstRow, "Restore", Color3.fromRGB(88, 93, 103), 0.32)

local secondRow = createRow(actionsCard, 32)

local singleWindowButton = createActionButton(secondRow, "Single Window: ON", Color3.fromRGB(52, 122, 92), 0.49)
local showHudButton = createActionButton(secondRow, "Show HUD: ON", Color3.fromRGB(52, 122, 92), 0.49)

local thirdRow = createRow(actionsCard, 32)
local repairBindingsButton = createActionButton(thirdRow, "Repair MenuController", Color3.fromRGB(180, 76, 58), 0.49)
local createMissingFramesButton = createActionButton(thirdRow, "Create Or Refresh Frames", Color3.fromRGB(119, 88, 208), 0.49)

local summaryHeader = createSection("Audit Summary")
local summaryCard = createInfoCard(96)

local summaryList = Instance.new("UIListLayout")
summaryList.FillDirection = Enum.FillDirection.Vertical
summaryList.Padding = UDim.new(0, 4)
summaryList.Parent = summaryCard

local summaryLine1 = createLabel("", 18, 13, Color3.fromRGB(255, 255, 255), summaryCard)
local summaryLine2 = createLabel("", 18, 13, Color3.fromRGB(183, 190, 201), summaryCard)
local summaryLine3 = createLabel("", 18, 13, Color3.fromRGB(183, 190, 201), summaryCard)
local summaryLine4 = createLabel("", 18, 13, Color3.fromRGB(183, 190, 201), summaryCard)

local targetsHeader = createSection("Quick Preview")
local targetButtonRow = createInfoCard(74)
local targetRow = createRow(targetButtonRow, 32)

local shopButton = createActionButton(targetRow, "Shop", Color3.fromRGB(200, 67, 55), 0.19)
local petButton = createActionButton(targetRow, "Pet", Color3.fromRGB(219, 134, 52), 0.19)
local indexButton = createActionButton(targetRow, "Index", Color3.fromRGB(214, 178, 53), 0.19)
local eggButton = createActionButton(targetRow, "Egg", Color3.fromRGB(69, 139, 234), 0.19)
local rebirthButton = createActionButton(targetRow, "Rebirth", Color3.fromRGB(137, 91, 231), 0.19)

local reportHeader = createSection("Audit Report")
local reportFrame = Instance.new("ScrollingFrame")
reportFrame.Size = UDim2.new(1, 0, 1, -420)
reportFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
reportFrame.CanvasSize = UDim2.new()
reportFrame.ScrollBarThickness = 6
reportFrame.BackgroundColor3 = Color3.fromRGB(31, 36, 44)
reportFrame.BorderSizePixel = 0
reportFrame.Parent = root

local reportCorner = Instance.new("UICorner")
reportCorner.CornerRadius = UDim.new(0, 10)
reportCorner.Parent = reportFrame

local reportStroke = Instance.new("UIStroke")
reportStroke.Color = Color3.fromRGB(56, 64, 78)
reportStroke.Thickness = 1.5
reportStroke.Parent = reportFrame

local reportPadding = Instance.new("UIPadding")
reportPadding.PaddingTop = UDim.new(0, 10)
reportPadding.PaddingBottom = UDim.new(0, 10)
reportPadding.PaddingLeft = UDim.new(0, 10)
reportPadding.PaddingRight = UDim.new(0, 10)
reportPadding.Parent = reportFrame

local reportList = Instance.new("UIListLayout")
reportList.Padding = UDim.new(0, 6)
reportList.SortOrder = Enum.SortOrder.LayoutOrder
reportList.Parent = reportFrame

local reportEntries: { Frame } = {}

local function clearReport()
    for _, child in ipairs(reportEntries) do
        child:Destroy()
    end
    reportEntries = {}
end

local function severityColor(severity: Severity): Color3
    if severity == "PASS" then
        return Color3.fromRGB(59, 191, 105)
    elseif severity == "WARN" then
        return Color3.fromRGB(236, 170, 66)
    elseif severity == "FAIL" then
        return Color3.fromRGB(224, 73, 73)
    end
    return Color3.fromRGB(89, 155, 234)
end

local function appendReport(entry: AuditEntry)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 76)
    card.BackgroundColor3 = Color3.fromRGB(39, 44, 54)
    card.BorderSizePixel = 0
    card.Parent = reportFrame

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = card

    local stroke = Instance.new("UIStroke")
    stroke.Color = severityColor(entry.Severity)
    stroke.Thickness = 1.5
    stroke.Parent = card

    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 8)
    pad.PaddingBottom = UDim.new(0, 8)
    pad.PaddingLeft = UDim.new(0, 8)
    pad.PaddingRight = UDim.new(0, 8)
    pad.Parent = card

    local title = Instance.new("TextLabel")
    title.BackgroundTransparency = 1
    title.Size = UDim2.new(1, 0, 0, 18)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 13
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextColor3 = severityColor(entry.Severity)
    title.Text = string.format("[%s] %s", entry.Severity, entry.Title)
    title.Parent = card

    local detail = Instance.new("TextLabel")
    detail.BackgroundTransparency = 1
    detail.Position = UDim2.new(0, 0, 0, 22)
    detail.Size = UDim2.new(1, 0, 0, 30)
    detail.Font = Enum.Font.Gotham
    detail.TextSize = 12
    detail.TextWrapped = true
    detail.TextXAlignment = Enum.TextXAlignment.Left
    detail.TextYAlignment = Enum.TextYAlignment.Top
    detail.TextColor3 = Color3.fromRGB(235, 238, 243)
    detail.Text = entry.Detail
    detail.Parent = card

    local pathLabel = Instance.new("TextLabel")
    pathLabel.BackgroundTransparency = 1
    pathLabel.Position = UDim2.new(0, 0, 1, -14)
    pathLabel.Size = UDim2.new(1, 0, 0, 12)
    pathLabel.Font = Enum.Font.Code
    pathLabel.TextSize = 11
    pathLabel.TextXAlignment = Enum.TextXAlignment.Left
    pathLabel.TextColor3 = Color3.fromRGB(145, 153, 167)
    pathLabel.Text = entry.Path or ""
    pathLabel.Parent = card

    table.insert(reportEntries, card)
end

local PreviewController = {}

function PreviewController.closeAll()
    local targets = Resolver.collectTargets()
    for key, instance in pairs(targets) do
        if key ~= "HUD" and instance and instance:IsA("GuiObject") then
            PreviewState.trackVisible(instance)
            instance.Visible = false
        end
    end
    PreviewState.ActiveWindowName = nil
end

function PreviewController.setHudVisible(visible: boolean)
    local hud = Resolver.collectTargets().HUD
    if hud then
        PreviewState.trackVisible(hud)
        hud.Visible = visible
    end
end

function PreviewController.previewWindow(windowName: string)
    if not PreviewState.PreviewEnabled then
        return
    end

    local targets = Resolver.collectTargets()
    local targetWindow = targets[windowName]
    if not targetWindow then
        return
    end

    PreviewState.trackVisible(targetWindow)

    if PreviewState.SingleWindowMode then
        for key, instance in pairs(targets) do
            if key ~= "HUD" and key ~= "Overlay" and instance and instance ~= targetWindow then
                PreviewState.trackVisible(instance)
                instance.Visible = false
            end
        end
    end

    targetWindow.Visible = not targetWindow.Visible or PreviewState.SingleWindowMode
    PreviewState.ActiveWindowName = windowName
end

function PreviewController.previewOverlay()
    if not PreviewState.PreviewEnabled then
        return
    end

    local overlay = Resolver.collectTargets().Overlay
    if overlay then
        PreviewState.trackVisible(overlay)
        overlay.Visible = not overlay.Visible
    end
end

function PreviewController.setPreviewEnabled(enabled: boolean)
    PreviewState.PreviewEnabled = enabled
    if not enabled then
        PreviewState.restoreOriginalState()
    else
        PreviewController.setHudVisible(PreviewState.ShowHud)
    end
end

local function auditComponent(component: ComponentDef): { AuditEntry }
    local entries = {}
    local instance = Resolver.resolve(component.Path, component.ExpectedClass)

    if not instance then
        table.insert(entries, {
            Severity = "WARN",
            Title = component.DisplayName .. " missing",
            Detail = string.format("%s was not found at the expected path.", component.DisplayName),
            Path = component.Path,
        })
        return entries
    end

    table.insert(entries, {
        Severity = "PASS",
        Title = component.DisplayName .. " found",
        Detail = string.format("%s resolved as %s.", component.DisplayName, instance.ClassName),
        Path = component.Path,
    })

    if component.TargetPath then
        local target = Resolver.resolve(component.TargetPath)
        if target then
            local detail = if component.TargetBehavior == "Overlay"
                then string.format("%s is mapped to Overlay.", component.DisplayName)
                else string.format("%s is mapped to %s.", component.DisplayName, target.Name)
            table.insert(entries, {
                Severity = if component.TargetBehavior == "Overlay" then "INFO" else "PASS",
                Title = component.DisplayName .. " target",
                Detail = detail,
                Path = component.TargetPath,
            })
        else
            table.insert(entries, {
                Severity = "WARN",
                Title = component.DisplayName .. " missing target",
                Detail = string.format("%s expects target %s, but it does not exist.", component.DisplayName, component.TargetPath),
                Path = component.TargetPath,
            })
        end
    elseif component.Notes then
        table.insert(entries, {
            Severity = "INFO",
            Title = component.DisplayName .. " note",
            Detail = component.Notes,
            Path = component.Path,
        })
    end

    return entries
end

local function auditControllers(): { AuditEntry }
    local entries = {}
    local menuController = Resolver.resolve("StarterGui.ScreenGui.Controllers.MenuController", "LocalScript")
    if menuController and menuController:IsA("LocalScript") then
        local source = menuController.Source
        if string.find(source, "local screenGui = script.Parent", 1, true) then
            table.insert(entries, {
                Severity = "FAIL",
                Title = "MenuController root mismatch",
                Detail = "MenuController uses script.Parent as screenGui even though the script lives under ScreenGui.Controllers. That makes it search inside Controllers instead of the full ScreenGui tree.",
                Path = "StarterGui.ScreenGui.Controllers.MenuController",
            })
        else
            table.insert(entries, {
                Severity = "PASS",
                Title = "MenuController root",
                Detail = "MenuController root reference does not match the known broken pattern.",
                Path = "StarterGui.ScreenGui.Controllers.MenuController",
            })
        end
    else
        table.insert(entries, {
            Severity = "WARN",
            Title = "MenuController missing",
            Detail = "Controllers.MenuController was not found.",
            Path = "StarterGui.ScreenGui.Controllers.MenuController",
        })
    end

    local indexInline = Resolver.resolve("StarterGui.ScreenGui.App.HUD.LeftMenu.MainButtons.Index.IndexButtonController", "LocalScript")
    if indexInline then
        table.insert(entries, {
            Severity = "INFO",
            Title = "Index dedicated controller",
            Detail = "Index has its own IndexButtonController, so external fallback binds should avoid double-toggle.",
            Path = "StarterGui.ScreenGui.App.HUD.LeftMenu.MainButtons.Index.IndexButtonController",
        })
    end

    return entries
end

local function runAudit(): { AuditEntry }
    local entries = {}

    local screenGui = Resolver.findScreenGui()
    if not screenGui then
        table.insert(entries, {
            Severity = "FAIL",
            Title = "ScreenGui missing",
            Detail = "Could not find StarterGui.ScreenGui or StarterGui.MainUI.",
            Path = "StarterGui",
        })
        return entries
    end

    table.insert(entries, {
        Severity = "PASS",
        Title = "ScreenGui found",
        Detail = string.format("Resolved root ScreenGui as %s.", screenGui.Name),
        Path = "StarterGui." .. screenGui.Name,
    })

    for _, component in ipairs(Registry) do
        for _, entry in ipairs(auditComponent(component)) do
            table.insert(entries, entry)
        end
    end

    for _, entry in ipairs(auditControllers()) do
        table.insert(entries, entry)
    end

    return entries
end

local function repairMenuController(): (boolean, string)
    local menuController = Resolver.resolve("StarterGui.ScreenGui.Controllers.MenuController", "LocalScript")
    if not menuController or not menuController:IsA("LocalScript") then
        return false, "MenuController was not found."
    end

    local source = menuController.Source
    local oldLine = "local screenGui = script.Parent"
    local newLine = "local screenGui = script:FindFirstAncestorOfClass(\"ScreenGui\")"

    if string.find(source, newLine, 1, true) then
        return true, "MenuController already uses the fixed ScreenGui root."
    end

    if not string.find(source, oldLine, 1, true) then
        return false, "MenuController does not match the expected broken pattern, so no safe auto-fix was applied."
    end

    menuController.Source = string.gsub(source, oldLine, newLine, 1)
    pcall(function()
        ChangeHistoryService:SetWaypoint("Repair MenuController Root")
    end)

    return true, "MenuController root binding was repaired."
end

local function getOrCreate(parent: Instance, className: string, name: string): Instance
    local child = parent:FindFirstChild(name)
    if child and child.ClassName == className then
        return child
    end

    child = Instance.new(className)
    child.Name = name
    child.Parent = parent
    return child
end

local function stylePanel(panel: GuiObject, background: Color3)
    panel.BackgroundColor3 = background
    panel.BorderSizePixel = 0

    local corner = getOrCreate(panel, "UICorner", "UICorner")
    if corner:IsA("UICorner") then
        corner.CornerRadius = UDim.new(0, 14)
    end

    local stroke = getOrCreate(panel, "UIStroke", "UIStroke")
    if stroke:IsA("UIStroke") then
        stroke.Color = Color3.fromRGB(9, 12, 16)
        stroke.Thickness = 2
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    end
end

local function styleText(label: TextLabel | TextButton | TextBox, size: number, font: Enum.Font, color: Color3)
    label.BackgroundTransparency = 1
    label.Font = font
    label.TextSize = size
    label.TextColor3 = color
    label.TextStrokeColor3 = Color3.fromRGB(7, 10, 13)
    label.TextStrokeTransparency = 0.15
end

local function createHeader(parent: Frame, titleText: string, accent: Color3)
    local header = getOrCreate(parent, "Frame", "Header") :: Frame
    header.Size = UDim2.new(1, -24, 0, 52)
    header.Position = UDim2.new(0, 12, 0, 12)
    stylePanel(header, accent)

    local title = getOrCreate(header, "TextLabel", "TextLabel") :: TextLabel
    title.Size = UDim2.new(1, -64, 1, 0)
    title.Position = UDim2.new(0, 14, 0, 0)
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Text = titleText
    styleText(title, 22, Enum.Font.FredokaOne, Color3.fromRGB(255, 255, 255))

    local close = getOrCreate(header, "TextButton", "CloseBtn") :: TextButton
    close.Size = UDim2.new(0, 38, 0, 38)
    close.Position = UDim2.new(1, -46, 0.5, -19)
    close.Text = "X"
    close.AutoButtonColor = false
    stylePanel(close, Color3.fromRGB(239, 74, 74))
    styleText(close, 20, Enum.Font.FredokaOne, Color3.fromRGB(255, 255, 255))
end

local function createPetsFrame(windowsRoot: GuiObject): boolean
    local existing = windowsRoot:FindFirstChild("PetsFrame")
    if existing then
        existing:Destroy()
    end

    local frame = Instance.new("Frame")
    frame.Name = "PetsFrame"
    frame.Size = UDim2.new(0, 760, 0, 470)
    frame.AnchorPoint = Vector2.new(0.5, 0.5)
    frame.Position = UDim2.new(0.5, 0, 0.5, 0)
    frame.Visible = false
    frame.ZIndex = 20
    frame.Parent = windowsRoot
    stylePanel(frame, Color3.fromRGB(244, 248, 255))

    createHeader(frame, "Pets", Color3.fromRGB(70, 152, 255))

    local equipped = Instance.new("TextLabel")
    equipped.Name = "EquippedCount"
    equipped.Size = UDim2.new(0, 200, 0, 30)
    equipped.Position = UDim2.new(0, 18, 0, 74)
    equipped.Text = "Equipped 0/3"
    equipped.TextXAlignment = Enum.TextXAlignment.Left
    equipped.Parent = frame
    styleText(equipped, 18, Enum.Font.GothamBold, Color3.fromRGB(39, 49, 66))

    local search = Instance.new("TextBox")
    search.Name = "SearchBox"
    search.Size = UDim2.new(0, 220, 0, 34)
    search.Position = UDim2.new(1, -238, 0, 72)
    search.PlaceholderText = "Search pets..."
    search.Text = ""
    search.ClearTextOnFocus = false
    search.Parent = frame
    stylePanel(search, Color3.fromRGB(255, 255, 255))
    styleText(search, 16, Enum.Font.Gotham, Color3.fromRGB(49, 59, 78))
    search.PlaceholderColor3 = Color3.fromRGB(132, 141, 159)

    local grid = Instance.new("ScrollingFrame")
    grid.Name = "PetGrid"
    grid.Size = UDim2.new(0, 450, 0, 330)
    grid.Position = UDim2.new(0, 18, 0, 118)
    grid.BackgroundColor3 = Color3.fromRGB(232, 240, 255)
    grid.BorderSizePixel = 0
    grid.ScrollBarThickness = 6
    grid.AutomaticCanvasSize = Enum.AutomaticSize.Y
    grid.CanvasSize = UDim2.new()
    grid.Parent = frame
    stylePanel(grid, Color3.fromRGB(232, 240, 255))

    local gridPadding = Instance.new("UIPadding")
    gridPadding.PaddingTop = UDim.new(0, 10)
    gridPadding.PaddingBottom = UDim.new(0, 10)
    gridPadding.PaddingLeft = UDim.new(0, 10)
    gridPadding.PaddingRight = UDim.new(0, 10)
    gridPadding.Parent = grid

    local gridLayout = Instance.new("UIGridLayout")
    gridLayout.CellSize = UDim2.new(0, 96, 0, 112)
    gridLayout.CellPadding = UDim2.new(0, 10, 0, 10)
    gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
    gridLayout.Parent = grid

    for index = 1, 8 do
        local card = Instance.new("Frame")
        card.Name = "PetCard_" .. index
        card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        card.BorderSizePixel = 0
        card.Parent = grid
        stylePanel(card, Color3.fromRGB(255, 255, 255))

        local icon = Instance.new("ImageLabel")
        icon.Name = "PetImage"
        icon.Size = UDim2.new(0, 62, 0, 62)
        icon.Position = UDim2.new(0.5, -31, 0, 10)
        icon.BackgroundTransparency = 1
        icon.Image = ""
        icon.Parent = card

        local name = Instance.new("TextLabel")
        name.Name = "PetName"
        name.Size = UDim2.new(1, -10, 0, 18)
        name.Position = UDim2.new(0, 5, 0, 76)
        name.Text = "Pet " .. index
        name.Parent = card
        styleText(name, 14, Enum.Font.GothamBold, Color3.fromRGB(53, 62, 81))

        local bonus = Instance.new("TextLabel")
        bonus.Name = "BonusText"
        bonus.Size = UDim2.new(1, -10, 0, 16)
        bonus.Position = UDim2.new(0, 5, 0, 94)
        bonus.Text = "+0 Speed"
        bonus.Parent = card
        styleText(bonus, 12, Enum.Font.Gotham, Color3.fromRGB(94, 109, 140))
    end

    local detail = Instance.new("Frame")
    detail.Name = "PetDetailPanel"
    detail.Size = UDim2.new(0, 256, 0, 330)
    detail.Position = UDim2.new(1, -274, 0, 118)
    detail.Parent = frame
    stylePanel(detail, Color3.fromRGB(235, 243, 255))

    local petImage = Instance.new("ImageLabel")
    petImage.Name = "BigPetImage"
    petImage.Size = UDim2.new(0, 112, 0, 112)
    petImage.Position = UDim2.new(0.5, -56, 0, 18)
    petImage.BackgroundTransparency = 1
    petImage.Image = ""
    petImage.Parent = detail

    local detailName = Instance.new("TextLabel")
    detailName.Name = "DetailName"
    detailName.Size = UDim2.new(1, -16, 0, 26)
    detailName.Position = UDim2.new(0, 8, 0, 140)
    detailName.Text = "Select a pet"
    detailName.Parent = detail
    styleText(detailName, 22, Enum.Font.FredokaOne, Color3.fromRGB(49, 60, 80))

    local detailRarity = Instance.new("TextLabel")
    detailRarity.Name = "DetailRarity"
    detailRarity.Size = UDim2.new(1, -16, 0, 20)
    detailRarity.Position = UDim2.new(0, 8, 0, 168)
    detailRarity.Text = "Common"
    detailRarity.Parent = detail
    styleText(detailRarity, 16, Enum.Font.GothamBold, Color3.fromRGB(255, 167, 58))

    local rowNames = {
        { "Row_SpeedBonus", "Speed Bonus" },
        { "Row_FoundIn", "Found In" },
        { "Row_Guardian", "Guardian" },
        { "Row_Status", "Status" },
    }

    for rowIndex, rowData in ipairs(rowNames) do
        local row = Instance.new("Frame")
        row.Name = rowData[1]
        row.Size = UDim2.new(1, -20, 0, 34)
        row.Position = UDim2.new(0, 10, 0, 202 + ((rowIndex - 1) * 32))
        row.BackgroundTransparency = 1
        row.Parent = detail

        local label = Instance.new("TextLabel")
        label.Name = "TextLabel"
        label.Size = UDim2.new(0.52, 0, 1, 0)
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Text = rowData[2]
        label.Parent = row
        styleText(label, 14, Enum.Font.GothamBold, Color3.fromRGB(71, 83, 104))

        local value = Instance.new("TextLabel")
        value.Name = "ValText"
        value.Size = UDim2.new(0.48, 0, 1, 0)
        value.Position = UDim2.new(0.52, 0, 0, 0)
        value.TextXAlignment = Enum.TextXAlignment.Right
        value.Text = "--"
        value.Parent = row
        styleText(value, 14, Enum.Font.Gotham, Color3.fromRGB(43, 54, 74))
    end

    local footer = Instance.new("Frame")
    footer.Name = "FooterActions"
    footer.Size = UDim2.new(1, -24, 0, 44)
    footer.Position = UDim2.new(0, 12, 1, -56)
    footer.BackgroundTransparency = 1
    footer.Parent = frame

    local footerList = Instance.new("UIListLayout")
    footerList.FillDirection = Enum.FillDirection.Horizontal
    footerList.Padding = UDim.new(0, 10)
    footerList.Parent = footer

    local equip = Instance.new("TextButton")
    equip.Name = "EquipBestBtn"
    equip.Size = UDim2.new(0.5, -5, 1, 0)
    equip.Text = "Equip Best"
    equip.AutoButtonColor = false
    equip.Parent = footer
    stylePanel(equip, Color3.fromRGB(79, 209, 116))
    styleText(equip, 18, Enum.Font.FredokaOne, Color3.fromRGB(255, 255, 255))

    local unequip = Instance.new("TextButton")
    unequip.Name = "UnequipAllBtn"
    unequip.Size = UDim2.new(0.5, -5, 1, 0)
    unequip.Text = "Unequip All"
    unequip.AutoButtonColor = false
    unequip.Parent = footer
    stylePanel(unequip, Color3.fromRGB(88, 104, 136))
    styleText(unequip, 18, Enum.Font.FredokaOne, Color3.fromRGB(255, 255, 255))

    return true
end

local function createRebirthFrame(windowsRoot: GuiObject): boolean
    local existing = windowsRoot:FindFirstChild("RebirthFrame")
    if existing then
        existing:Destroy()
    end

    local frame = Instance.new("Frame")
    frame.Name = "RebirthFrame"
    frame.Size = UDim2.new(0, 540, 0, 430)
    frame.AnchorPoint = Vector2.new(0.5, 0.5)
    frame.Position = UDim2.new(0.5, 0, 0.5, 0)
    frame.Visible = false
    frame.ZIndex = 20
    frame.Parent = windowsRoot
    stylePanel(frame, Color3.fromRGB(249, 245, 255))

    createHeader(frame, "Rebirth", Color3.fromRGB(151, 91, 246))

    local hero = Instance.new("Frame")
    hero.Name = "HeroPanel"
    hero.Size = UDim2.new(1, -24, 0, 96)
    hero.Position = UDim2.new(0, 12, 0, 74)
    hero.Parent = frame
    stylePanel(hero, Color3.fromRGB(234, 221, 255))

    local needTitle = Instance.new("TextLabel")
    needTitle.Name = "NeedTitle"
    needTitle.Size = UDim2.new(1, -16, 0, 24)
    needTitle.Position = UDim2.new(0, 8, 0, 10)
    needTitle.Text = "You Need"
    needTitle.Parent = hero
    styleText(needTitle, 18, Enum.Font.GothamBold, Color3.fromRGB(88, 65, 145))

    local required = Instance.new("TextLabel")
    required.Name = "RequiredText"
    required.Size = UDim2.new(1, -16, 0, 34)
    required.Position = UDim2.new(0, 8, 0, 34)
    required.Text = "0 Speed"
    required.Parent = hero
    styleText(required, 30, Enum.Font.FredokaOne, Color3.fromRGB(65, 80, 112))

    local progress = Instance.new("Frame")
    progress.Name = "RequirementBar"
    progress.Size = UDim2.new(1, -16, 0, 18)
    progress.Position = UDim2.new(0, 8, 1, -28)
    progress.Parent = hero
    stylePanel(progress, Color3.fromRGB(76, 58, 120))

    local fill = Instance.new("Frame")
    fill.Name = "Fill"
    fill.Size = UDim2.new(0.35, 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(111, 246, 170)
    fill.BorderSizePixel = 0
    fill.Parent = progress
    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(0, 14)
    fillCorner.Parent = fill

    local rewards = Instance.new("Frame")
    rewards.Name = "RewardsPanel"
    rewards.Size = UDim2.new(1, -24, 0, 152)
    rewards.Position = UDim2.new(0, 12, 0, 184)
    rewards.Parent = frame
    stylePanel(rewards, Color3.fromRGB(236, 243, 255))

    local rewardsTitle = Instance.new("TextLabel")
    rewardsTitle.Name = "RewardsTitle"
    rewardsTitle.Size = UDim2.new(1, -16, 0, 24)
    rewardsTitle.Position = UDim2.new(0, 8, 0, 10)
    rewardsTitle.Text = "You Receive"
    rewardsTitle.Parent = rewards
    styleText(rewardsTitle, 18, Enum.Font.GothamBold, Color3.fromRGB(52, 73, 118))

    local rewardRows = {
        { "RewardSpeed", "+0% Speed Growth", Color3.fromRGB(255, 132, 98) },
        { "RewardGems", "+0 Gems", Color3.fromRGB(74, 173, 255) },
        { "RewardBonus", "Unlock stronger rebirth scaling", Color3.fromRGB(255, 207, 84) },
    }

    for index, rowData in ipairs(rewardRows) do
        local row = Instance.new("Frame")
        row.Name = rowData[1]
        row.Size = UDim2.new(1, -16, 0, 34)
        row.Position = UDim2.new(0, 8, 0, 40 + ((index - 1) * 38))
        row.Parent = rewards
        stylePanel(row, rowData[3])

        local text = Instance.new("TextLabel")
        text.Name = "TextLabel"
        text.Size = UDim2.new(1, -14, 1, 0)
        text.Position = UDim2.new(0, 7, 0, 0)
        text.TextXAlignment = Enum.TextXAlignment.Left
        text.Text = rowData[2]
        text.Parent = row
        styleText(text, 16, Enum.Font.GothamBold, Color3.fromRGB(255, 255, 255))
    end

    local rebirthButton = Instance.new("TextButton")
    rebirthButton.Name = "RebirthActionButton"
    rebirthButton.Size = UDim2.new(0.58, -6, 0, 48)
    rebirthButton.Position = UDim2.new(0, 12, 1, -60)
    rebirthButton.Text = "Rebirth"
    rebirthButton.AutoButtonColor = false
    rebirthButton.Parent = frame
    stylePanel(rebirthButton, Color3.fromRGB(83, 142, 255))
    styleText(rebirthButton, 24, Enum.Font.FredokaOne, Color3.fromRGB(255, 255, 255))

    local autoButton = Instance.new("TextButton")
    autoButton.Name = "AutoRebirthButton"
    autoButton.Size = UDim2.new(0.42, -6, 0, 48)
    autoButton.Position = UDim2.new(0.58, 6, 1, -60)
    autoButton.Text = "Auto Rebirth"
    autoButton.AutoButtonColor = false
    autoButton.Parent = frame
    stylePanel(autoButton, Color3.fromRGB(191, 66, 73))
    styleText(autoButton, 18, Enum.Font.FredokaOne, Color3.fromRGB(255, 255, 255))

    return true
end

local function createMissingFrames(): (boolean, string)
    local windowsRoot = Resolver.resolve("StarterGui.ScreenGui.App.Windows", "Frame")
    if not windowsRoot or not windowsRoot:IsA("GuiObject") then
        return false, "App.Windows was not found, so missing frames could not be created."
    end

    local created = {}

    if createPetsFrame(windowsRoot) then
        table.insert(created, "PetsFrame")
    end

    if createRebirthFrame(windowsRoot) then
        table.insert(created, "RebirthFrame")
    end

    pcall(function()
        ChangeHistoryService:SetWaypoint("Create Or Refresh UI Frames")
    end)

    if #created == 0 then
        return true, "PetsFrame and RebirthFrame were refreshed."
    end

    return true, "Created or refreshed " .. table.concat(created, ", ") .. "."
end

local function refreshControlState(entries: { AuditEntry }?)
    previewToggleButton.Text = if PreviewState.PreviewEnabled then "Preview: ON" else "Preview: OFF"
    previewToggleButton.BackgroundColor3 = if PreviewState.PreviewEnabled then Color3.fromRGB(56, 148, 87) else Color3.fromRGB(95, 99, 110)

    singleWindowButton.Text = if PreviewState.SingleWindowMode then "Single Window: ON" else "Single Window: OFF"
    singleWindowButton.BackgroundColor3 = if PreviewState.SingleWindowMode then Color3.fromRGB(52, 122, 92) else Color3.fromRGB(86, 92, 103)

    showHudButton.Text = if PreviewState.ShowHud then "Show HUD: ON" else "Show HUD: OFF"
    showHudButton.BackgroundColor3 = if PreviewState.ShowHud then Color3.fromRGB(52, 122, 92) else Color3.fromRGB(86, 92, 103)

    local targets = Resolver.collectTargets()
    shopButton.Active = PreviewState.PreviewEnabled and targets.Shop ~= nil
    shopButton.TextTransparency = if shopButton.Active then 0 else 0.35
    petButton.Active = PreviewState.PreviewEnabled and targets.Pet ~= nil
    petButton.Text = if targets.Pet then "Pet" else "Pet (missing)"
    petButton.TextTransparency = if petButton.Active then 0 else 0.35
    indexButton.Active = PreviewState.PreviewEnabled and targets.Index ~= nil
    indexButton.TextTransparency = if indexButton.Active then 0 else 0.35
    eggButton.Active = PreviewState.PreviewEnabled and targets.Overlay ~= nil
    eggButton.Text = if targets.Overlay then "Egg" else "Egg (missing)"
    eggButton.TextTransparency = if eggButton.Active then 0 else 0.35
    rebirthButton.Active = PreviewState.PreviewEnabled and targets.Rebirth ~= nil
    rebirthButton.Text = if targets.Rebirth then "Rebirth" else "Rebirth (missing)"
    rebirthButton.TextTransparency = if rebirthButton.Active then 0 else 0.35

    if entries then
        local passCount = 0
        local warnCount = 0
        local failCount = 0
        local infoCount = 0

        for _, entry in ipairs(entries) do
            if entry.Severity == "PASS" then
                passCount += 1
            elseif entry.Severity == "WARN" then
                warnCount += 1
            elseif entry.Severity == "FAIL" then
                failCount += 1
            else
                infoCount += 1
            end
        end

        summaryLine1.Text = string.format("PASS %d  |  WARN %d  |  FAIL %d  |  INFO %d", passCount, warnCount, failCount, infoCount)
        summaryLine2.Text = "Current missing targets should be visible as WARN entries below."
        summaryLine3.Text = "Known runtime shape: Shop/Index are windows, Egg uses Overlay."
        summaryLine4.Text = "Use Preview mode only for safe visibility testing in Edit mode."
    end
end

local currentEntries = runAudit()

local function redrawAudit()
    currentEntries = runAudit()
    clearReport()
    for _, entry in ipairs(currentEntries) do
        appendReport(entry)
    end
    refreshControlState(currentEntries)
end

toolbarButton.Click:Connect(function()
    widget.Enabled = not widget.Enabled
end)

previewToggleButton.Activated:Connect(function()
    PreviewController.setPreviewEnabled(not PreviewState.PreviewEnabled)
    refreshControlState(currentEntries)
end)

refreshAuditButton.Activated:Connect(redrawAudit)

restoreButton.Activated:Connect(function()
    PreviewController.setPreviewEnabled(false)
    PreviewState.restoreOriginalState()
    refreshControlState(currentEntries)
end)

repairBindingsButton.Activated:Connect(function()
    local okRepair, message = repairMenuController()
    if okRepair then
        repairBindingsButton.Text = "Repair Applied"
        repairBindingsButton.BackgroundColor3 = Color3.fromRGB(58, 149, 92)
    else
        repairBindingsButton.Text = "Repair Failed"
        repairBindingsButton.BackgroundColor3 = Color3.fromRGB(177, 72, 72)
    end
    print("[UIAdmin] " .. message)
    redrawAudit()
    task.delay(2, function()
        if repairBindingsButton.Parent then
            repairBindingsButton.Text = "Repair MenuController"
            repairBindingsButton.BackgroundColor3 = Color3.fromRGB(180, 76, 58)
        end
    end)
end)

createMissingFramesButton.Activated:Connect(function()
    local okCreate, message = createMissingFrames()
    if okCreate then
            createMissingFramesButton.Text = "Frames Created"
            createMissingFramesButton.BackgroundColor3 = Color3.fromRGB(58, 149, 92)
    else
        createMissingFramesButton.Text = "Create Failed"
        createMissingFramesButton.BackgroundColor3 = Color3.fromRGB(177, 72, 72)
    end
    print("[UIAdmin] " .. message)
    redrawAudit()
    task.delay(2, function()
        if createMissingFramesButton.Parent then
            createMissingFramesButton.Text = "Create Or Refresh Frames"
            createMissingFramesButton.BackgroundColor3 = Color3.fromRGB(119, 88, 208)
        end
    end)
end)

singleWindowButton.Activated:Connect(function()
    PreviewState.SingleWindowMode = not PreviewState.SingleWindowMode
    refreshControlState(currentEntries)
end)

showHudButton.Activated:Connect(function()
    PreviewState.ShowHud = not PreviewState.ShowHud
    if PreviewState.PreviewEnabled then
        PreviewController.setHudVisible(PreviewState.ShowHud)
    end
    refreshControlState(currentEntries)
end)

shopButton.Activated:Connect(function()
    PreviewController.previewWindow("Shop")
end)

petButton.Activated:Connect(function()
    PreviewController.previewWindow("Pet")
end)

indexButton.Activated:Connect(function()
    PreviewController.previewWindow("Index")
end)

eggButton.Activated:Connect(function()
    PreviewController.previewOverlay()
end)

rebirthButton.Activated:Connect(function()
    PreviewController.previewWindow("Rebirth")
end)

local ok, pluginUnloadingSignal = pcall(function()
    return plugin.Unloading
end)

if ok and pluginUnloadingSignal then
    pluginUnloadingSignal:Connect(function()
        PreviewController.setPreviewEnabled(false)
        PreviewState.restoreOriginalState()
    end)
end

widget.Enabled = true
redrawAudit()

print("[UIAdmin] Speed Breakers Studio UI Admin ready.")
