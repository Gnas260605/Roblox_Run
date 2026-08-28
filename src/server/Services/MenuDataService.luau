--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlayerDataService = require(script.Parent.PlayerDataService)
local StatsService = require(script.Parent.StatsService)
local PetConfig = require(ReplicatedStorage.Shared.Config.PetConfig)
local ZoneConfig = require(ReplicatedStorage.Shared.Config.ZoneConfig)
local RarityConfig = require(ReplicatedStorage.Shared.Config.RarityConfig)
local RebirthConfig = require(ReplicatedStorage.Shared.Config.RebirthConfig)
local SpeedMath = require(ReplicatedStorage.Shared.SpeedMath)
local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local ProgressionConfig = require(ReplicatedStorage.Shared.Config.ProgressionConfig)

local MenuDataService = {}

local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
if not remotesFolder then
    remotesFolder = Instance.new("Folder")
    remotesFolder.Name = "Remotes"
    remotesFolder.Parent = ReplicatedStorage
end

local menuRemotes = remotesFolder:FindFirstChild("Menu")
if not menuRemotes then
    menuRemotes = Instance.new("Folder")
    menuRemotes.Name = "Menu"
    menuRemotes.Parent = remotesFolder
end

local getPetsMenuDataFunc = menuRemotes:FindFirstChild("GetPetsMenuData") :: RemoteFunction?
if not getPetsMenuDataFunc then
    getPetsMenuDataFunc = Instance.new("RemoteFunction")
    getPetsMenuDataFunc.Name = "GetPetsMenuData"
    getPetsMenuDataFunc.Parent = menuRemotes
end

local getRebirthMenuDataFunc = menuRemotes:FindFirstChild("GetRebirthMenuData") :: RemoteFunction?
if not getRebirthMenuDataFunc then
    getRebirthMenuDataFunc = Instance.new("RemoteFunction")
    getRebirthMenuDataFunc.Name = "GetRebirthMenuData"
    getRebirthMenuDataFunc.Parent = menuRemotes
end

local requestRebirthFunc = menuRemotes:FindFirstChild("RequestRebirth") :: RemoteFunction?
if not requestRebirthFunc then
    requestRebirthFunc = Instance.new("RemoteFunction")
    requestRebirthFunc.Name = "RequestRebirth"
    requestRebirthFunc.Parent = menuRemotes
end

local function buildNextUnlocks(currentRebirths: number): { string }
    local unlocks = {}

    for _, treadmill in pairs(ProgressionConfig.Treadmills) do
        if treadmill.ReqRebirths > currentRebirths then
            table.insert(unlocks, string.format("%s at %d rebirths", treadmill.DisplayName, treadmill.ReqRebirths))
        end
    end

    table.sort(unlocks)

    local trimmed = {}
    for index = 1, math.min(#unlocks, 3) do
        table.insert(trimmed, unlocks[index])
    end

    return trimmed
end

function MenuDataService:GetPetsMenuData(player: Player): {[string]: any}
    local profile = PlayerDataService:Get(player)
    if not profile then
        return {
            TotalOwned = 0,
            EquippedCount = 0,
            MaxEquipped = GameConfig.MaxEquippedPets,
            TotalCollected = 0,
            TotalDefinitions = 0,
            Pets = {},
        }
    end

    local pets = {}
    local totalOwned = 0
    local totalCollected = 0
    local equippedLookup: {[string]: boolean} = {}

    for _, petId in ipairs(profile.Pets.Equipped) do
        equippedLookup[petId] = true
    end

    for petId, petDef in pairs(PetConfig) do
        local ownedCount = math.max(0, profile.Pets.Owned[petId] or 0)
        local isCollected = profile.PetIndex.Collected[petId] == true
        if ownedCount > 0 then
            totalOwned += ownedCount
        end
        if isCollected then
            totalCollected += 1
        end

        local zoneDef = ZoneConfig[petDef.Zone]
        local rarityDef = RarityConfig[petDef.Rarity]
        table.insert(pets, {
            Id = petDef.Id,
            DisplayName = petDef.DisplayName,
            ZoneId = petDef.Zone,
            ZoneDisplayName = zoneDef and zoneDef.DisplayName or petDef.Zone,
            ZoneOrder = zoneDef and zoneDef.Order or 999,
            Rarity = petDef.Rarity,
            RarityOrder = rarityDef and rarityDef.Order or 999,
            RarityColor = rarityDef and rarityDef.Color or Color3.fromRGB(255, 255, 255),
            SpeedBonus = petDef.SpeedBonus,
            Guardian = petDef.Guardian,
            Icon = petDef.Icon,
            SortOrder = petDef.SortOrder or 999,
            HiddenWhenLocked = petDef.HiddenWhenLocked == true,
            OwnedCount = ownedCount,
            IsCollected = isCollected,
            IsEquipped = equippedLookup[petId] == true,
            IsFavorite = profile.Pets.Favorites[petId] == true,
            IsLocked = profile.Pets.Locked[petId] == true,
        })
    end

    table.sort(pets, function(a, b)
        if a.IsEquipped ~= b.IsEquipped then
            return a.IsEquipped
        end
        if a.OwnedCount ~= b.OwnedCount then
            return a.OwnedCount > b.OwnedCount
        end
        if a.ZoneOrder ~= b.ZoneOrder then
            return a.ZoneOrder < b.ZoneOrder
        end
        if a.RarityOrder ~= b.RarityOrder then
            return a.RarityOrder > b.RarityOrder
        end
        if a.SortOrder ~= b.SortOrder then
            return a.SortOrder < b.SortOrder
        end
        return a.DisplayName < b.DisplayName
    end)

    return {
        TotalOwned = totalOwned,
        EquippedCount = #profile.Pets.Equipped,
        MaxEquipped = GameConfig.MaxEquippedPets,
        TotalCollected = totalCollected,
        TotalDefinitions = #pets,
        Pets = pets,
    }
end

function MenuDataService:GetRebirthMenuData(player: Player): {[string]: any}
    local profile = PlayerDataService:Get(player)
    if not profile then
        return {
            CurrentSpeed = 0,
            CurrentRebirths = 0,
            CurrentMultiplier = 1,
            NextMultiplier = 1.25,
            RequiredSpeed = SpeedMath.GetRebirthCost(0),
            CanRebirth = false,
            ResetSpeedOnRebirth = RebirthConfig.ResetSpeedOnRebirth,
            ResetSpeedTo = RebirthConfig.ResetSpeedTo,
            NextUnlocks = buildNextUnlocks(0),
        }
    end

    local currentRebirths = math.max(0, profile.Rebirth.Count or 0)
    local currentMultiplier = math.max(1, profile.Rebirth.PermanentMultiplier or 1)
    local nextMultiplier = math.max(currentMultiplier, 1 + ((currentRebirths + 1) * 0.25))
    local requiredSpeed = SpeedMath.GetRebirthCost(currentRebirths)

    return {
        CurrentSpeed = profile.Speed,
        CurrentRebirths = currentRebirths,
        CurrentMultiplier = currentMultiplier,
        NextMultiplier = nextMultiplier,
        RequiredSpeed = requiredSpeed,
        CanRebirth = profile.Speed >= requiredSpeed,
        ResetSpeedOnRebirth = RebirthConfig.ResetSpeedOnRebirth,
        ResetSpeedTo = RebirthConfig.ResetSpeedTo,
        NextUnlocks = buildNextUnlocks(currentRebirths),
    }
end

function MenuDataService:RequestRebirth(player: Player): {[string]: any}
    if not PlayerDataService:IsReady(player) then
        return {
            Success = false,
            Message = "DATA_NOT_READY",
            Data = self:GetRebirthMenuData(player),
        }
    end

    local success, result = PlayerDataService:Update(player, function(data)
        local currentRebirths = math.max(0, data.Rebirth.Count or 0)
        local requiredSpeed = SpeedMath.GetRebirthCost(currentRebirths)
        if data.Speed < requiredSpeed then
            return {
                Success = false,
                Message = "NOT_ENOUGH_SPEED",
            }
        end

        local nextRebirths = currentRebirths + 1
        data.Rebirth.Count = nextRebirths
        data.Rebirth.PermanentMultiplier = math.max(1, 1 + (nextRebirths * 0.25))

        if RebirthConfig.ResetSpeedOnRebirth then
            data.Speed = math.max(0, RebirthConfig.ResetSpeedTo)
        end

        return {
            Success = true,
            Message = "REBIRTH_OK",
        }
    end)

    if not success then
        return {
            Success = false,
            Message = "SAVE_FAILED",
            Data = self:GetRebirthMenuData(player),
        }
    end

    StatsService:SyncPlayer(player)

    return {
        Success = result and result.Success == true,
        Message = result and result.Message or "UNKNOWN",
        Data = self:GetRebirthMenuData(player),
    }
end

getPetsMenuDataFunc.OnServerInvoke = function(player: Player)
    return MenuDataService:GetPetsMenuData(player)
end

getRebirthMenuDataFunc.OnServerInvoke = function(player: Player)
    return MenuDataService:GetRebirthMenuData(player)
end

requestRebirthFunc.OnServerInvoke = function(player: Player)
    return MenuDataService:RequestRebirth(player)
end

return MenuDataService
