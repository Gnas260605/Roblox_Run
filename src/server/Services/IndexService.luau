--!strict
--[[
    IndexService.luau
    Persistent Pet Index service backed by PlayerDataService.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local IndexTypes = require(ReplicatedStorage.Shared.Types.IndexTypes)
local PetConfig = require(ReplicatedStorage.Shared.Config.PetConfig)
local IndexRewardConfig = require(ReplicatedStorage.Shared.Config.IndexRewardConfig)
local PlayerDataService = require(script.Parent.PlayerDataService)
local StatsService = require(script.Parent.StatsService)

local IndexService = {}

local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
if not remotesFolder then
    remotesFolder = Instance.new("Folder")
    remotesFolder.Name = "Remotes"
    remotesFolder.Parent = ReplicatedStorage
end

local indexRemotes = remotesFolder:FindFirstChild("Index")
if not indexRemotes then
    indexRemotes = Instance.new("Folder")
    indexRemotes.Name = "Index"
    indexRemotes.Parent = remotesFolder
end

local getIndexFunc = indexRemotes:FindFirstChild("GetIndexData") :: RemoteFunction?
if not getIndexFunc then
    getIndexFunc = Instance.new("RemoteFunction")
    getIndexFunc.Name = "GetIndexData"
    getIndexFunc.Parent = indexRemotes
end

local claimRewardFunc = indexRemotes:FindFirstChild("ClaimIndexReward") :: RemoteFunction?
if not claimRewardFunc then
    claimRewardFunc = Instance.new("RemoteFunction")
    claimRewardFunc.Name = "ClaimIndexReward"
    claimRewardFunc.Parent = indexRemotes
end

local petCollectedEvent = indexRemotes:FindFirstChild("PetCollectedEvent") :: RemoteEvent?
if not petCollectedEvent then
    petCollectedEvent = Instance.new("RemoteEvent")
    petCollectedEvent.Name = "PetCollectedEvent"
    petCollectedEvent.Parent = indexRemotes
end

function IndexService:GetPlayerIndex(player: Player): IndexTypes.PlayerIndexData
    local data = PlayerDataService:Get(player)
    if not data then
        return {
            CollectedPets = {},
            ClaimedRewards = {},
        }
    end

    return {
        CollectedPets = data.PetIndex.Collected,
        ClaimedRewards = data.PetIndex.ClaimedRewards,
    }
end

function IndexService:IsPetCollected(player: Player, petId: string): boolean
    local data = self:GetPlayerIndex(player)
    return data.CollectedPets[petId] == true
end

function IndexService:GetZoneProgress(player: Player, zoneId: string): IndexTypes.ZoneProgress
    local data = self:GetPlayerIndex(player)
    local totalPets = 0
    local collectedCount = 0

    for _, petDef in pairs(PetConfig) do
        if petDef.Zone == zoneId then
            totalPets += 1
            if data.CollectedPets[petDef.Id] then
                collectedCount += 1
            end
        end
    end

    local percent = (totalPets > 0) and (collectedCount / totalPets) or 0
    local isComplete = (totalPets > 0) and (collectedCount >= totalPets)
    local isClaimed = data.ClaimedRewards[zoneId] == true

    return {
        ZoneId = zoneId,
        TotalPets = totalPets,
        CollectedPets = collectedCount,
        Percent = percent,
        IsComplete = isComplete,
        IsClaimed = isClaimed,
    }
end

function IndexService:CanClaimZoneReward(player: Player, zoneId: string): (boolean, string)
    local rewardDef = IndexRewardConfig[zoneId]
    if not rewardDef then
        return false, "Khu vuc khong co phan thuong hoan thanh!"
    end

    local progress = self:GetZoneProgress(player, zoneId)
    if progress.IsClaimed then
        return false, "Ban da nhan phan thuong khu vuc nay roi!"
    end

    if progress.Percent < rewardDef.RequiredPercent then
        return false, string.format("Chua hoan thanh du 100%% Index! (%d/%d)", progress.CollectedPets, progress.TotalPets)
    end

    return true, "Du dieu kien nhan thuong!"
end

function IndexService:ClaimZoneReward(player: Player, zoneId: string): IndexTypes.ClaimResult
    if not PlayerDataService:IsReady(player) then
        return { Success = false, Message = "DATA_NOT_READY" }
    end

    local rewardDef = IndexRewardConfig[zoneId]
    if not rewardDef then
        return { Success = false, Message = "Khu vuc khong co phan thuong hoan thanh!" }
    end

    local progress = self:GetZoneProgress(player, zoneId)
    if progress.IsClaimed then
        return { Success = false, Message = "ALREADY_CLAIMED" }
    end

    if progress.Percent < rewardDef.RequiredPercent then
        return {
            Success = false,
            Message = string.format("Chua hoan thanh du 100%% Index! (%d/%d)", progress.CollectedPets, progress.TotalPets),
        }
    end

    local rewardCoins = rewardDef.Rewards.Coins or 0
    local updateOk, updateResult = PlayerDataService:Update(player, function(data)
        if data.PetIndex.ClaimedRewards[zoneId] then
            return "ALREADY_CLAIMED"
        end

        data.PetIndex.ClaimedRewards[zoneId] = true
        data.Currencies.Coins = math.max(0, data.Currencies.Coins + rewardCoins)
        return "CLAIMED"
    end)

    if not updateOk then
        return { Success = false, Message = "Khong the luu phan thuong an toan!" }
    end

    if updateResult == "ALREADY_CLAIMED" then
        return { Success = false, Message = "ALREADY_CLAIMED" }
    end

    if updateResult ~= "CLAIMED" then
        return { Success = false, Message = "Khong the luu phan thuong an toan!" }
    end

    StatsService:SyncPlayer(player)

    return {
        Success = true,
        Message = "Nhan thuong thanh cong!",
        RewardCash = rewardDef.Rewards.Coins,
        RewardSpeedBonus = rewardDef.Rewards.SpeedBonusPercent,
    }
end

function IndexService:CollectPet(player: Player, petId: string)
    local petDef = PetConfig[petId]
    if not petDef or not PlayerDataService:IsReady(player) then
        return
    end

    local wasNewPet = false
    local updateOk = PlayerDataService:Update(player, function(data)
        if not data.PetIndex.Collected[petId] then
            data.PetIndex.Collected[petId] = true
            wasNewPet = true
        end
    end)

    if updateOk and wasNewPet and petCollectedEvent then
        petCollectedEvent:FireClient(player, petId)
    end
end

getIndexFunc.OnServerInvoke = function(player: Player)
    return IndexService:GetPlayerIndex(player)
end

claimRewardFunc.OnServerInvoke = function(player: Player, zoneId: string)
    if typeof(zoneId) ~= "string" then
        return { Success = false, Message = "Du lieu khong hop le!" }
    end

    return IndexService:ClaimZoneReward(player, zoneId)
end

return IndexService
