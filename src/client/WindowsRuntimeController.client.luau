--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SpeedMath = require(ReplicatedStorage.Shared.SpeedMath)
local RarityConfig = require(ReplicatedStorage.Shared.Config.RarityConfig)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui", 10) :: PlayerGui?

if not playerGui then
    warn("[WindowsRuntimeController] Khong tim thay PlayerGui!")
    return
end

local screenGui = playerGui:WaitForChild("ScreenGui", 10) or playerGui:WaitForChild("MainUI", 10)
if not screenGui or not screenGui:IsA("ScreenGui") then
    warn("[WindowsRuntimeController] Khong tim thay ScreenGui!")
    return
end

local remotesFolder = ReplicatedStorage:WaitForChild("Remotes", 10)
local menuRemotes = remotesFolder and remotesFolder:WaitForChild("Menu", 10)
local getPetsMenuData = menuRemotes and menuRemotes:WaitForChild("GetPetsMenuData", 10) :: RemoteFunction?
local getRebirthMenuData = menuRemotes and menuRemotes:WaitForChild("GetRebirthMenuData", 10) :: RemoteFunction?
local requestRebirth = menuRemotes and menuRemotes:WaitForChild("RequestRebirth", 10) :: RemoteFunction?
local statsEvent = remotesFolder and remotesFolder:WaitForChild("StatsUpdated", 10) :: RemoteEvent?

local function findDescendant(root: Instance?, name: string): Instance?
    if not root then
        return nil
    end
    return root:FindFirstChild(name, true)
end

local appRoot = screenGui:FindFirstChild("App")
local windowsRoot = appRoot and appRoot:FindFirstChild("Windows")
local petsFrame = windowsRoot and windowsRoot:FindFirstChild("PetsFrame") :: Frame?
local rebirthFrame = windowsRoot and windowsRoot:FindFirstChild("RebirthFrame") :: Frame?

if not petsFrame and not rebirthFrame then
    return
end

local state = {
    SearchText = "",
    PetsData = nil :: {[string]: any}?,
    RebirthData = nil :: {[string]: any}?,
    SelectedPetId = nil :: string?,
    LastStats = nil :: any,
}

local petsRefs = if petsFrame then {
    SearchBox = findDescendant(petsFrame, "SearchBox") :: TextBox?,
    EquippedCount = findDescendant(petsFrame, "EquippedCount") :: TextLabel?,
    PetGrid = findDescendant(petsFrame, "PetGrid") :: ScrollingFrame?,
    PetDetailPanel = findDescendant(petsFrame, "PetDetailPanel") :: Frame?,
    BigPetImage = findDescendant(petsFrame, "BigPetImage") :: ImageLabel?,
    DetailName = findDescendant(petsFrame, "DetailName") :: TextLabel?,
    DetailRarity = findDescendant(petsFrame, "DetailRarity") :: TextLabel?,
    FooterActions = findDescendant(petsFrame, "FooterActions") :: Frame?,
    EquipBestBtn = findDescendant(petsFrame, "EquipBestBtn") :: TextButton?,
    UnequipAllBtn = findDescendant(petsFrame, "UnequipAllBtn") :: TextButton?,
} else nil

local rebirthRefs = if rebirthFrame then {
    RequiredText = findDescendant(rebirthFrame, "RequiredText") :: TextLabel?,
    NeedTitle = findDescendant(rebirthFrame, "NeedTitle") :: TextLabel?,
    RequirementBar = findDescendant(rebirthFrame, "RequirementBar") :: Frame?,
    Fill = findDescendant(rebirthFrame, "Fill") :: Frame?,
    RewardsPanel = findDescendant(rebirthFrame, "RewardsPanel") :: Frame?,
    RewardSpeed = findDescendant(rebirthFrame, "RewardSpeed") :: Frame?,
    RewardGems = findDescendant(rebirthFrame, "RewardGems") :: Frame?,
    RewardBonus = findDescendant(rebirthFrame, "RewardBonus") :: Frame?,
    RebirthActionButton = findDescendant(rebirthFrame, "RebirthActionButton") :: TextButton?,
    AutoRebirthButton = findDescendant(rebirthFrame, "AutoRebirthButton") :: TextButton?,
} else nil

local function setText(instance: Instance?, text: string)
    if instance and instance:IsA("TextLabel") then
        instance.Text = text
    elseif instance and instance:IsA("TextButton") then
        instance.Text = text
    end
end

local function clearDynamicGrid(grid: ScrollingFrame)
    for _, child in ipairs(grid:GetChildren()) do
        if not child:IsA("UIGridLayout") and not child:IsA("UIPadding") then
            child:Destroy()
        end
    end
end

local function ensureGridLayout(grid: ScrollingFrame)
    local layout = grid:FindFirstChildOfClass("UIGridLayout")
    if not layout then
        layout = Instance.new("UIGridLayout")
        layout.CellSize = UDim2.new(0, 104, 0, 116)
        layout.CellPadding = UDim2.new(0, 10, 0, 10)
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Parent = grid
    end

    local padding = grid:FindFirstChildOfClass("UIPadding")
    if not padding then
        padding = Instance.new("UIPadding")
        padding.PaddingTop = UDim.new(0, 10)
        padding.PaddingBottom = UDim.new(0, 10)
        padding.PaddingLeft = UDim.new(0, 10)
        padding.PaddingRight = UDim.new(0, 10)
        padding.Parent = grid
    end
end

local function getFilteredPets(): { [string]: any }
    local result = {}
    local petsData = state.PetsData
    if not petsData then
        return result
    end

    local searchText = string.lower(state.SearchText)
    for _, pet in ipairs(petsData.Pets or {}) do
        local haystack = string.lower(string.format("%s %s %s", pet.DisplayName or "", pet.ZoneDisplayName or "", pet.Rarity or ""))
        if searchText == "" or string.find(haystack, searchText, 1, true) then
            table.insert(result, pet)
        end
    end

    return result
end

local function updatePetDetail()
    if not petsRefs or not petsRefs.PetDetailPanel then
        return
    end

    local selectedPet
    local petsData = state.PetsData
    if petsData then
        for _, pet in ipairs(petsData.Pets or {}) do
            if pet.Id == state.SelectedPetId then
                selectedPet = pet
                break
            end
        end
    end

    if not selectedPet then
        setText(petsRefs.DetailName, "No pet selected")
        setText(petsRefs.DetailRarity, "Collect or own pets to inspect them")
        if petsRefs.BigPetImage then
            petsRefs.BigPetImage.Image = ""
        end
        for _, rowName in ipairs({ "Row_SpeedBonus", "Row_FoundIn", "Row_Guardian", "Row_Status" }) do
            local row = findDescendant(petsRefs.PetDetailPanel, rowName)
            local value = row and findDescendant(row, "ValText")
            setText(value, "--")
        end
        return
    end

    local displayName = if selectedPet.HiddenWhenLocked and not selectedPet.IsCollected and selectedPet.OwnedCount <= 0
        then "???"
        else selectedPet.DisplayName
    setText(petsRefs.DetailName, displayName)
    setText(petsRefs.DetailRarity, selectedPet.Rarity)

    if petsRefs.BigPetImage then
        petsRefs.BigPetImage.Image = selectedPet.Icon or ""
        petsRefs.BigPetImage.ImageTransparency = if selectedPet.IsCollected or selectedPet.OwnedCount > 0 then 0 else 0.55
    end

    local status = "Locked"
    if selectedPet.IsEquipped then
        status = "Equipped"
    elseif selectedPet.OwnedCount > 0 then
        status = string.format("Owned x%d", selectedPet.OwnedCount)
    elseif selectedPet.IsCollected then
        status = "Indexed"
    end

    local rows = {
        Row_SpeedBonus = string.format("+%d%%", math.floor((selectedPet.SpeedBonus or 0) * 100)),
        Row_FoundIn = selectedPet.ZoneDisplayName or selectedPet.ZoneId or "--",
        Row_Guardian = selectedPet.Guardian or "None",
        Row_Status = status,
    }

    for rowName, valueText in pairs(rows) do
        local row = findDescendant(petsRefs.PetDetailPanel, rowName)
        local value = row and findDescendant(row, "ValText")
        setText(value, valueText)
    end
end

local function renderPetsGrid()
    if not petsRefs or not petsRefs.PetGrid then
        return
    end

    ensureGridLayout(petsRefs.PetGrid)
    clearDynamicGrid(petsRefs.PetGrid)

    local pets = getFilteredPets()
    if #pets > 0 and not state.SelectedPetId then
        state.SelectedPetId = pets[1].Id
    end

    for index, pet in ipairs(pets) do
        local button = Instance.new("TextButton")
        button.Name = "PetCard_" .. pet.Id
        button.Text = ""
        button.LayoutOrder = index
        button.AutoButtonColor = false
        button.BackgroundColor3 = if state.SelectedPetId == pet.Id then Color3.fromRGB(255, 250, 218) else Color3.fromRGB(255, 255, 255)
        button.BorderSizePixel = 0
        button.Parent = petsRefs.PetGrid

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 12)
        corner.Parent = button

        local stroke = Instance.new("UIStroke")
        stroke.Color = if state.SelectedPetId == pet.Id then Color3.fromRGB(255, 184, 44) else (RarityConfig[pet.Rarity] and RarityConfig[pet.Rarity].Color or Color3.fromRGB(70, 76, 86))
        stroke.Thickness = if state.SelectedPetId == pet.Id then 2.4 else 1.6
        stroke.Parent = button

        local icon = Instance.new("ImageLabel")
        icon.Name = "PetImage"
        icon.Size = UDim2.new(0, 60, 0, 60)
        icon.Position = UDim2.new(0.5, -30, 0, 8)
        icon.BackgroundTransparency = 1
        icon.Image = pet.Icon or ""
        icon.ImageTransparency = if pet.IsCollected or pet.OwnedCount > 0 then 0 else 0.55
        icon.Parent = button

        local title = Instance.new("TextLabel")
        title.Name = "PetName"
        title.Size = UDim2.new(1, -8, 0, 18)
        title.Position = UDim2.new(0, 4, 0, 72)
        title.BackgroundTransparency = 1
        title.Font = Enum.Font.GothamBold
        title.TextSize = 12
        title.TextColor3 = Color3.fromRGB(40, 49, 62)
        title.Text = if pet.HiddenWhenLocked and not pet.IsCollected and pet.OwnedCount <= 0 then "???" else pet.DisplayName
        title.Parent = button

        local sub = Instance.new("TextLabel")
        sub.Name = "BonusText"
        sub.Size = UDim2.new(1, -8, 0, 16)
        sub.Position = UDim2.new(0, 4, 0, 90)
        sub.BackgroundTransparency = 1
        sub.Font = Enum.Font.Gotham
        sub.TextSize = 11
        sub.TextColor3 = Color3.fromRGB(96, 108, 128)
        if pet.IsEquipped then
            sub.Text = "Equipped"
        elseif pet.OwnedCount > 0 then
            sub.Text = "Owned x" .. tostring(pet.OwnedCount)
        elseif pet.IsCollected then
            sub.Text = "Indexed"
        else
            sub.Text = "Locked"
        end
        sub.Parent = button

        local badge = Instance.new("TextLabel")
        badge.Name = "RarityBadge"
        badge.Size = UDim2.new(1, -12, 0, 14)
        badge.Position = UDim2.new(0, 6, 1, -18)
        badge.BackgroundTransparency = 1
        badge.Font = Enum.Font.GothamBold
        badge.TextSize = 10
        badge.TextColor3 = RarityConfig[pet.Rarity] and RarityConfig[pet.Rarity].Color or Color3.fromRGB(160, 160, 160)
        badge.Text = string.upper(pet.Rarity or "Common")
        badge.Parent = button

        button.Activated:Connect(function()
            state.SelectedPetId = pet.Id
            renderPetsGrid()
            updatePetDetail()
        end)
    end

    updatePetDetail()
end

local function refreshPetsData()
    if not getPetsMenuData then
        return
    end

    local ok, data = pcall(function()
        return getPetsMenuData:InvokeServer()
    end)
    if not ok or not data then
        warn("[WindowsRuntimeController] Khong the lay du lieu PetsFrame")
        return
    end

    state.PetsData = data

    if petsRefs then
        setText(petsRefs.EquippedCount, string.format(
            "Equipped %d/%d  |  Owned %d  |  Indexed %d/%d",
            data.EquippedCount or 0,
            data.MaxEquipped or 0,
            data.TotalOwned or 0,
            data.TotalCollected or 0,
            data.TotalDefinitions or 0
        ))

        if petsRefs.EquipBestBtn then
            petsRefs.EquipBestBtn.Active = false
            petsRefs.EquipBestBtn.AutoButtonColor = false
            petsRefs.EquipBestBtn.Text = string.format("Owned %d", data.TotalOwned or 0)
        end

        if petsRefs.UnequipAllBtn then
            petsRefs.UnequipAllBtn.Active = false
            petsRefs.UnequipAllBtn.AutoButtonColor = false
            petsRefs.UnequipAllBtn.Text = string.format("Equipped %d", data.EquippedCount or 0)
        end
    end

    local filtered = getFilteredPets()
    if #filtered > 0 then
        local selectedStillExists = false
        for _, pet in ipairs(filtered) do
            if pet.Id == state.SelectedPetId then
                selectedStillExists = true
                break
            end
        end
        if not selectedStillExists then
            state.SelectedPetId = filtered[1].Id
        end
    else
        state.SelectedPetId = nil
    end

    renderPetsGrid()
end

local function updateRebirthButtonVisual(button: TextButton?, canRebirth: boolean)
    if not button then
        return
    end
    button.Active = true
    button.AutoButtonColor = canRebirth
    button.BackgroundColor3 = if canRebirth then Color3.fromRGB(61, 141, 255) else Color3.fromRGB(121, 131, 152)
end

local function refreshRebirthData()
    if not getRebirthMenuData then
        return
    end

    local ok, data = pcall(function()
        return getRebirthMenuData:InvokeServer()
    end)
    if not ok or not data then
        warn("[WindowsRuntimeController] Khong the lay du lieu RebirthFrame")
        return
    end

    state.RebirthData = data

    if not rebirthRefs then
        return
    end

    setText(rebirthRefs.RequiredText, string.format(
        "%s / %s Speed",
        SpeedMath.FormatCompact(data.CurrentSpeed or 0),
        SpeedMath.FormatCompact(data.RequiredSpeed or 0)
    ))
    setText(rebirthRefs.NeedTitle, string.format(
        "Rebirth %d -> %d  |  Multiplier x%.2f -> x%.2f",
        data.CurrentRebirths or 0,
        (data.CurrentRebirths or 0) + 1,
        data.CurrentMultiplier or 1,
        data.NextMultiplier or 1
    ))

    if rebirthRefs.Fill and rebirthRefs.Fill:IsA("Frame") then
        local progress = 0
        if (data.RequiredSpeed or 0) > 0 then
            progress = math.clamp((data.CurrentSpeed or 0) / data.RequiredSpeed, 0, 1)
        end
        rebirthRefs.Fill.Size = UDim2.new(progress, 0, 1, 0)
        rebirthRefs.Fill.BackgroundColor3 = if data.CanRebirth then Color3.fromRGB(89, 235, 143) else Color3.fromRGB(255, 181, 74)
    end

    local rewardSpeedText = rebirthRefs.RewardSpeed and findDescendant(rebirthRefs.RewardSpeed, "TextLabel")
    local rewardGemsText = rebirthRefs.RewardGems and findDescendant(rebirthRefs.RewardGems, "TextLabel")
    local rewardBonusText = rebirthRefs.RewardBonus and findDescendant(rebirthRefs.RewardBonus, "TextLabel")

    setText(rewardSpeedText, string.format(
        "Permanent multiplier x%.2f -> x%.2f",
        data.CurrentMultiplier or 1,
        data.NextMultiplier or 1
    ))
    setText(rewardGemsText, if data.ResetSpeedOnRebirth
        then string.format("Speed resets to %s", SpeedMath.FormatCompact(data.ResetSpeedTo or 0))
        else "Speed is preserved on rebirth"
    )
    local nextUnlocks = data.NextUnlocks or {}
    setText(rewardBonusText, if #nextUnlocks > 0
        then "Next unlocks: " .. table.concat(nextUnlocks, " | ")
        else "All current treadmill rebirth unlocks are already available"
    )

    if rebirthRefs.RebirthActionButton then
        setText(rebirthRefs.RebirthActionButton, if data.CanRebirth then "REBIRTH NOW" else "MORE SPEED NEEDED")
        updateRebirthButtonVisual(rebirthRefs.RebirthActionButton, data.CanRebirth == true)
    end

    if rebirthRefs.AutoRebirthButton then
        rebirthRefs.AutoRebirthButton.Active = false
        rebirthRefs.AutoRebirthButton.AutoButtonColor = false
        setText(rebirthRefs.AutoRebirthButton, "AUTO LATER")
    end
end

if petsRefs and petsRefs.SearchBox then
    petsRefs.SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        state.SearchText = string.lower(petsRefs.SearchBox and petsRefs.SearchBox.Text or "")
        renderPetsGrid()
    end)
end

if petsFrame then
    petsFrame:GetPropertyChangedSignal("Visible"):Connect(function()
        if petsFrame.Visible then
            refreshPetsData()
        end
    end)
end

if rebirthFrame then
    rebirthFrame:GetPropertyChangedSignal("Visible"):Connect(function()
        if rebirthFrame.Visible then
            refreshRebirthData()
        end
    end)
end

if rebirthRefs and rebirthRefs.RebirthActionButton and requestRebirth then
    rebirthRefs.RebirthActionButton.Activated:Connect(function()
        local ok, result = pcall(function()
            return requestRebirth:InvokeServer()
        end)
        if not ok or not result then
            warn("[WindowsRuntimeController] Rebirth request failed")
            return
        end

        if result.Data then
            state.RebirthData = result.Data
        end

        refreshRebirthData()
        if petsFrame and petsFrame.Visible then
            refreshPetsData()
        end
    end)
end

if statsEvent then
    statsEvent.OnClientEvent:Connect(function(stats)
        state.LastStats = stats
        if rebirthFrame and rebirthFrame.Visible then
            refreshRebirthData()
        end
    end)
end

if petsFrame and petsFrame.Visible then
    refreshPetsData()
end

if rebirthFrame and rebirthFrame.Visible then
    refreshRebirthData()
end

print("[Client] WindowsRuntimeController ready")
