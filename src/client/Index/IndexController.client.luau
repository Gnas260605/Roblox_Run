--!strict
--[[
    Client Orchestrator manages Index state and binds the live App.Windows.IndexFrame UI.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local IndexTypes = require(ReplicatedStorage.Shared.Types.IndexTypes)
local ZoneConfig = require(ReplicatedStorage.Shared.Config.ZoneConfig)
local PetConfig = require(ReplicatedStorage.Shared.Config.PetConfig)
local IndexRewardConfig = require(ReplicatedStorage.Shared.Config.IndexRewardConfig)
local Maid = require(ReplicatedStorage.Shared.Util.Maid)

local ZoneButton = require(script.Parent.Components.ZoneButton)
local PetCard = require(script.Parent.Components.PetCard)
local PetDetailPanel = require(script.Parent.Components.PetDetailPanel)
local ProgressBar = require(script.Parent.Components.ProgressBar)
local RewardPanel = require(script.Parent.Components.RewardPanel)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local screenGui = playerGui:WaitForChild("ScreenGui", 10) or playerGui:WaitForChild("MainUI", 10)

if not screenGui or not screenGui:IsA("ScreenGui") then
    warn("[IndexController] Khong tim thay ScreenGui!")
    return
end

local function findDescendant(root: Instance?, name: string): Instance?
    if not root then
        return nil
    end

    return root:FindFirstChild(name, true)
end

local appRoot = screenGui:FindFirstChild("App")
local windowsRoot = appRoot and appRoot:FindFirstChild("Windows")
local controllersRoot = screenGui:FindFirstChild("Controllers")
local hasExternalMenuController = controllersRoot and controllersRoot:FindFirstChild("MenuController", true) ~= nil
local hasInlineIndexButtonController = screenGui:FindFirstChild("IndexButtonController", true) ~= nil

local indexFrame = ((windowsRoot and windowsRoot:FindFirstChild("IndexFrame")) or findDescendant(screenGui, "IndexFrame")) :: Frame?
if not indexFrame then
    warn("[IndexController] Khong tim thay IndexFrame!")
    return
end

local remotesFolder = ReplicatedStorage:WaitForChild("Remotes", 10)
local indexRemotes = remotesFolder and remotesFolder:WaitForChild("Index", 10)
local getIndexFunc = indexRemotes and indexRemotes:WaitForChild("GetIndexData", 10) :: RemoteFunction?
local claimRewardFunc = indexRemotes and indexRemotes:WaitForChild("ClaimIndexReward", 10) :: RemoteFunction?
local petCollectedEvent = indexRemotes and indexRemotes:WaitForChild("PetCollectedEvent", 10) :: RemoteEvent?

local State = {
    SelectedZone = "Rocky",
    SelectedPet = nil :: string?,
    PlayerData = {
        CollectedPets = {},
        ClaimedRewards = {},
    } :: IndexTypes.PlayerIndexData,
    IsOpen = false,
}

local zoneButtons: { [string]: ZoneButton.ZoneButton } = {}
local petCards: { [string]: PetCard.PetCard } = {}
local detailPanelComponent: PetDetailPanel.PetDetailPanel? = nil
local progressBarComponent: ProgressBar.ProgressBar? = nil
local rewardPanelComponent: RewardPanel.RewardPanel? = nil

local cardsMaid = Maid.new()

local function getSortedPetsByZone(zoneId: string): { IndexTypes.PetDefinition }
    local pets = {}
    for _, def in pairs(PetConfig) do
        if def.Zone == zoneId then
            table.insert(pets, def)
        end
    end

    table.sort(pets, function(a, b)
        if a.SortOrder ~= b.SortOrder then
            return a.SortOrder < b.SortOrder
        end
        return a.DisplayName < b.DisplayName
    end)

    return pets
end

local function selectPet(petId: string)
    State.SelectedPet = petId
    local petDef = PetConfig[petId]
    local isCollected = State.PlayerData.CollectedPets[petId] == true
    local zoneDef = ZoneConfig[State.SelectedZone]
    local zoneName = zoneDef and zoneDef.DisplayName or State.SelectedZone

    for id, card in pairs(petCards) do
        card:SetSelected(id == petId)
    end

    if detailPanelComponent then
        detailPanelComponent:Update(petDef, isCollected, zoneName)
    end
end

local function selectZone(zoneId: string)
    State.SelectedZone = zoneId
    local zoneDef = ZoneConfig[zoneId]
    if not zoneDef then
        return
    end

    for id, zoneButton in pairs(zoneButtons) do
        zoneButton:SetSelected(id == zoneId)
    end

    cardsMaid:DoCleaning()
    petCards = {}

    local petGrid = findDescendant(indexFrame, "PetGrid") :: ScrollingFrame?
    if not petGrid then
        return
    end

    local petsInZone = getSortedPetsByZone(zoneId)
    local totalPets = #petsInZone
    local collectedCount = 0
    local firstPetToSelect: string? = nil

    for _, petDef in ipairs(petsInZone) do
        local isCollected = State.PlayerData.CollectedPets[petDef.Id] == true
        if isCollected then
            collectedCount += 1
            if not firstPetToSelect then
                firstPetToSelect = petDef.Id
            end
        end

        local card = PetCard.new(petGrid, petDef, function()
            selectPet(petDef.Id)
        end)
        card:SetCollected(isCollected)
        petCards[petDef.Id] = card
        cardsMaid:GiveTask(card)
    end

    if not firstPetToSelect and totalPets > 0 then
        firstPetToSelect = petsInZone[1].Id
    end

    if firstPetToSelect then
        selectPet(firstPetToSelect)
    elseif detailPanelComponent then
        detailPanelComponent:Update(nil, false, zoneDef.DisplayName)
    end

    if progressBarComponent then
        progressBarComponent:SetProgress(zoneDef.DisplayName, collectedCount, totalPets)
    end

    local rewardDef = IndexRewardConfig[zoneId]
    local isComplete = (totalPets > 0) and (collectedCount >= totalPets)
    local isClaimed = State.PlayerData.ClaimedRewards[zoneId] == true

    if rewardPanelComponent then
        rewardPanelComponent:SetRewardData(rewardDef, isComplete, isClaimed)
    end
end

local function claimCurrentZoneReward()
    local zoneId = State.SelectedZone
    if not claimRewardFunc then
        return
    end

    local result = claimRewardFunc:InvokeServer(zoneId)
    if result and result.Success then
        State.PlayerData.ClaimedRewards[zoneId] = true
        selectZone(zoneId)
    else
        warn("[IndexController] Khong the nhan thuong:", result and result.Message or "Loi ket noi")
    end
end

local function initUI()
    local sidebar = findDescendant(indexFrame, "SidebarZone") :: ScrollingFrame?
    if sidebar then
        local sortedZones = {}
        for _, zoneDef in pairs(ZoneConfig) do
            if zoneDef.Enabled then
                table.insert(sortedZones, zoneDef)
            end
        end

        table.sort(sortedZones, function(a, b)
            return a.Order < b.Order
        end)

        for _, zoneDef in ipairs(sortedZones) do
            local existingButton = sidebar:FindFirstChild("Zone_" .. zoneDef.Id, true) :: GuiButton?
            if existingButton then
                local component = ZoneButton.new(existingButton, zoneDef, function()
                    selectZone(zoneDef.Id)
                end)
                zoneButtons[zoneDef.Id] = component
            end
        end
    end

    local detailFrame = findDescendant(indexFrame, "PetDetailPanel") :: Frame?
    if detailFrame then
        detailPanelComponent = PetDetailPanel.new(detailFrame)
    end

    local footer = findDescendant(indexFrame, "FooterProgress") :: Frame?
    if footer then
        progressBarComponent = ProgressBar.new(footer)
        rewardPanelComponent = RewardPanel.new(footer, claimCurrentZoneReward)
    end

    if getIndexFunc then
        pcall(function()
            local serverData = getIndexFunc:InvokeServer()
            if serverData then
                State.PlayerData = serverData
            end
        end)
    end

    selectZone(State.SelectedZone)
end

if petCollectedEvent then
    petCollectedEvent.OnClientEvent:Connect(function(petId: string)
        State.PlayerData.CollectedPets[petId] = true
        local petDef = PetConfig[petId]
        if petDef and petDef.Zone == State.SelectedZone then
            selectZone(State.SelectedZone)
        end
    end)
end

local function openIndex()
    indexFrame.Visible = true
    State.IsOpen = true
    selectZone(State.SelectedZone)
end

local function closeIndex()
    indexFrame.Visible = false
    State.IsOpen = false
end

local function toggleIndex()
    if indexFrame.Visible then
        closeIndex()
    else
        openIndex()
    end
end

local indexButton = screenGui:FindFirstChild("Index", true) or screenGui:FindFirstChild("IndexButton", true)
if indexButton and indexButton:IsA("GuiButton") and not hasExternalMenuController and not hasInlineIndexButtonController then
    indexButton.Activated:Connect(toggleIndex)
end

local closeButton = indexFrame:FindFirstChild("CloseBtn", true) :: GuiButton?
if closeButton then
    closeButton.Activated:Connect(closeIndex)
end

indexFrame:GetPropertyChangedSignal("Visible"):Connect(function()
    State.IsOpen = indexFrame.Visible
    if indexFrame.Visible then
        selectZone(State.SelectedZone)
    end
end)

initUI()

print("[IndexController] Ready")
