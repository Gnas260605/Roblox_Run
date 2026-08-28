--!strict

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataConfig = require(ReplicatedStorage.Shared.Config.DataConfig)

local PlayerDataService = {}

export type PlayerData = {
    Version: number,
    Speed: number,
    Currencies: {
        Coins: number,
        Gems: number,
        Wins: number,
    },
    Rebirth: {
        Count: number,
        PermanentMultiplier: number,
    },
    Progression: {
        HighestZoneId: string?,
        CurrentCheckpointId: string?,
        CompletedWalls: {[string]: boolean},
        CompletedWorlds: {[string]: boolean},
    },
    Pets: {
        Owned: {[string]: number},
        Equipped: {string},
        Favorites: {[string]: boolean},
        Locked: {[string]: boolean},
    },
    PetIndex: {
        Collected: {[string]: boolean},
        ClaimedRewards: {[string]: boolean},
    },
    Trails: {
        Owned: {[string]: boolean},
        Equipped: string?,
    },
    Entitlements: {
        Permanent: {[string]: boolean},
    },
    Settings: {[string]: any},
    DailyRewards: {
        LastClaimTimestamp: number,
        Streak: number,
    },
    Quests: {[string]: any},
}

type SessionMetadata = {
    JobId: string?,
    PlaceId: number?,
    LastHeartbeat: number?,
    ServerId: string?,
}

type StoredProfile = {
    RecordVersion: number,
    Data: PlayerData,
    Session: SessionMetadata?,
}

type ProfileRecord = {
    Data: PlayerData,
    Dirty: boolean,
    Key: string,
    LastSaveTime: number,
    LastPersistedRevision: number,
    Revision: number,
}

local RECORD_VERSION = 1
local SESSION_SERVER_ID = HttpService:GenerateGUID(false)
local SESSION_JOB_ID = if game.JobId ~= "" then game.JobId else ("STUDIO_" .. SESSION_SERVER_ID)
local SESSION_PLACE_ID = game.PlaceId

local DEFAULT_DATA: PlayerData = {
    Version = 1,
    Speed = 0,
    Currencies = {
        Coins = 0,
        Gems = 0,
        Wins = 0,
    },
    Rebirth = {
        Count = 0,
        PermanentMultiplier = 1,
    },
    Progression = {
        HighestZoneId = nil,
        CurrentCheckpointId = "Spawn",
        CompletedWalls = {},
        CompletedWorlds = {},
    },
    Pets = {
        Owned = {},
        Equipped = {},
        Favorites = {},
        Locked = {},
    },
    PetIndex = {
        Collected = {},
        ClaimedRewards = {},
    },
    Trails = {
        Owned = {},
        Equipped = nil,
    },
    Entitlements = {
        Permanent = {},
    },
    Settings = {},
    DailyRewards = {
        LastClaimTimestamp = 0,
        Streak = 0,
    },
    Quests = {},
}

local migrations: {[number]: (PlayerData) -> ()} = {}
local resolvedDataStoreName = DataConfig.GetDataStoreName()
local dataStore = DataStoreService:GetDataStore(resolvedDataStoreName)
local profiles: {[number]: ProfileRecord} = {}
local readyPlayers: {[number]: boolean} = {}
local loadingPlayers: {[number]: boolean} = {}
local shuttingDown = false

local function formatLog(code: string, message: string): string
    return string.format("[PlayerData] %s %s", code, message)
end

local function debugLog(code: string, message: string)
    if DataConfig.Debug then
        print(formatLog(code, message))
    end
end

local function warnLog(code: string, message: string)
    warn(formatLog(code, message))
end

local function deepCopy(value)
    if typeof(value) ~= "table" then
        return value
    end

    local copy = {}
    for key, child in pairs(value) do
        copy[key] = deepCopy(child)
    end
    return copy
end

local function reconcile(target, defaults)
    for key, defaultValue in pairs(defaults) do
        local currentValue = target[key]
        if currentValue == nil then
            target[key] = deepCopy(defaultValue)
        elseif typeof(defaultValue) == "table" and typeof(currentValue) == "table" then
            reconcile(currentValue, defaultValue)
        end
    end
end

local function isFiniteNumber(value: any): boolean
    return typeof(value) == "number" and value == value and value > -math.huge and value < math.huge
end

local function sanitizeNonNegativeNumber(value: any, fallback: number): number
    if not isFiniteNumber(value) then
        return fallback
    end
    return math.max(0, value)
end

local function sanitizeStringOrNil(value: any, fallback: string?): string?
    if value == nil then
        return nil
    end
    if typeof(value) == "string" then
        return value
    end
    return fallback
end

local function sanitizeBooleanMap(value: any): {[string]: boolean}
    local sanitized = {}
    if typeof(value) ~= "table" then
        return sanitized
    end

    for key, flag in pairs(value) do
        if typeof(key) == "string" and flag == true then
            sanitized[key] = true
        end
    end

    return sanitized
end

local function sanitizeCountMap(value: any): {[string]: number}
    local sanitized = {}
    if typeof(value) ~= "table" then
        return sanitized
    end

    for key, count in pairs(value) do
        if typeof(key) == "string" and isFiniteNumber(count) and count > 0 then
            sanitized[key] = math.floor(count)
        end
    end

    return sanitized
end

local function sanitizeStringArray(value: any): {string}
    local sanitized = {}
    if typeof(value) ~= "table" then
        return sanitized
    end

    for _, item in ipairs(value) do
        if typeof(item) == "string" then
            table.insert(sanitized, item)
        end
    end

    return sanitized
end

local function sanitizeSessionMetadata(value: any): SessionMetadata?
    if typeof(value) ~= "table" then
        return nil
    end

    local placeId = nil
    if isFiniteNumber(value.PlaceId) then
        placeId = math.floor(value.PlaceId)
    end

    return {
        JobId = sanitizeStringOrNil(value.JobId, nil),
        PlaceId = placeId,
        LastHeartbeat = sanitizeNonNegativeNumber(value.LastHeartbeat, 0),
        ServerId = sanitizeStringOrNil(value.ServerId, nil),
    }
end

local function runMigrations(data: PlayerData)
    local version = math.max(1, math.floor(sanitizeNonNegativeNumber(data.Version, 1)))
    while migrations[version] do
        migrations[version](data)
        version = math.max(1, math.floor(sanitizeNonNegativeNumber(data.Version, version + 1)))
    end
    data.Version = version
end

local function validateAndRepair(data: PlayerData): PlayerData
    reconcile(data, DEFAULT_DATA)
    runMigrations(data)

    data.Version = math.max(1, math.floor(sanitizeNonNegativeNumber(data.Version, 1)))
    data.Speed = sanitizeNonNegativeNumber(data.Speed, 0)

    data.Currencies.Coins = sanitizeNonNegativeNumber(data.Currencies.Coins, 0)
    data.Currencies.Gems = sanitizeNonNegativeNumber(data.Currencies.Gems, 0)
    data.Currencies.Wins = sanitizeNonNegativeNumber(data.Currencies.Wins, 0)

    data.Rebirth.Count = math.floor(sanitizeNonNegativeNumber(data.Rebirth.Count, 0))
    data.Rebirth.PermanentMultiplier = math.max(1, sanitizeNonNegativeNumber(data.Rebirth.PermanentMultiplier, 1))

    data.Progression.HighestZoneId = sanitizeStringOrNil(data.Progression.HighestZoneId, nil)
    data.Progression.CurrentCheckpointId = sanitizeStringOrNil(data.Progression.CurrentCheckpointId, "Spawn")
    data.Progression.CompletedWalls = sanitizeBooleanMap(data.Progression.CompletedWalls)
    data.Progression.CompletedWorlds = sanitizeBooleanMap(data.Progression.CompletedWorlds)

    data.Pets.Owned = sanitizeCountMap(data.Pets.Owned)
    data.Pets.Equipped = sanitizeStringArray(data.Pets.Equipped)
    data.Pets.Favorites = sanitizeBooleanMap(data.Pets.Favorites)
    data.Pets.Locked = sanitizeBooleanMap(data.Pets.Locked)

    data.PetIndex.Collected = sanitizeBooleanMap(data.PetIndex.Collected)
    data.PetIndex.ClaimedRewards = sanitizeBooleanMap(data.PetIndex.ClaimedRewards)

    data.Trails.Owned = sanitizeBooleanMap(data.Trails.Owned)
    data.Trails.Equipped = sanitizeStringOrNil(data.Trails.Equipped, nil)

    data.Entitlements.Permanent = sanitizeBooleanMap(data.Entitlements.Permanent)

    if typeof(data.Settings) ~= "table" then
        data.Settings = {}
    end

    data.DailyRewards.LastClaimTimestamp = sanitizeNonNegativeNumber(data.DailyRewards.LastClaimTimestamp, 0)
    data.DailyRewards.Streak = math.floor(sanitizeNonNegativeNumber(data.DailyRewards.Streak, 0))

    if typeof(data.Quests) ~= "table" then
        data.Quests = {}
    end

    return data
end

local function normalizeStoredProfile(rawValue: any): StoredProfile
    if typeof(rawValue) == "table" and typeof(rawValue.Data) == "table" then
        return {
            RecordVersion = math.max(1, math.floor(sanitizeNonNegativeNumber(rawValue.RecordVersion, RECORD_VERSION))),
            Data = validateAndRepair(rawValue.Data :: PlayerData),
            Session = sanitizeSessionMetadata(rawValue.Session),
        }
    end

    if typeof(rawValue) == "table" then
        return {
            RecordVersion = RECORD_VERSION,
            Data = validateAndRepair(rawValue :: PlayerData),
            Session = nil,
        }
    end

    return {
        RecordVersion = RECORD_VERSION,
        Data = deepCopy(DEFAULT_DATA),
        Session = nil,
    }
end

local function getPlayerKey(player: Player): string
    return tostring(player.UserId)
end

local function nowTimestamp(): number
    return os.time()
end

local function getRetryDelaySeconds(attempt: number): number
    return DataConfig.RetryDelaySeconds * (DataConfig.RetryBackoffMultiplier ^ math.max(0, attempt - 1))
end

local function sameSession(session: SessionMetadata?): boolean
    if not session then
        return false
    end

    if session.ServerId ~= nil then
        return session.ServerId == SESSION_SERVER_ID
    end

    return session.JobId == SESSION_JOB_ID and session.PlaceId == SESSION_PLACE_ID
end

local function isSessionStale(session: SessionMetadata?, now: number): boolean
    if not session then
        return true
    end

    local lastHeartbeat = session.LastHeartbeat or 0
    return (now - lastHeartbeat) >= DataConfig.SessionLockTimeoutSeconds
end

local function buildOwnedSession(now: number): SessionMetadata
    return {
        JobId = SESSION_JOB_ID,
        PlaceId = SESSION_PLACE_ID,
        LastHeartbeat = now,
        ServerId = SESSION_SERVER_ID,
    }
end

local function runDataStoreWithRetries(code: string, maxRetries: number, callback: () -> any): (boolean, any)
    local lastError = nil

    for attempt = 1, maxRetries do
        local success, result = pcall(callback)
        if success then
            return true, result
        end

        lastError = result
        warnLog(code, string.format("attempt=%d error=%s", attempt, tostring(result)))
        if attempt < maxRetries then
            task.wait(getRetryDelaySeconds(attempt))
        end
    end

    return false, lastError
end

local function clearRuntimeState(userId: number)
    readyPlayers[userId] = nil
    loadingPlayers[userId] = nil
    profiles[userId] = nil
end

local function acquireProfile(player: Player): (StoredProfile?, string)
    local playerKey = getPlayerKey(player)

    for attempt = 1, DataConfig.SessionAcquireMaxRetries do
        local acquisitionCode = "LOAD_FAILED"
        local dataStoreSuccess, result = pcall(function()
            return dataStore:UpdateAsync(playerKey, function(existing)
                local stored = normalizeStoredProfile(existing)
                local session = stored.Session
                local now = nowTimestamp()

                if session == nil then
                    acquisitionCode = "SESSION_ACQUIRED"
                    stored.RecordVersion = RECORD_VERSION
                    stored.Session = buildOwnedSession(now)
                    return stored
                end

                if sameSession(session) then
                    acquisitionCode = "SESSION_REUSED"
                    stored.RecordVersion = RECORD_VERSION
                    stored.Session = buildOwnedSession(now)
                    return stored
                end

                if isSessionStale(session, now) then
                    acquisitionCode = "SESSION_RECOVERED"
                    stored.RecordVersion = RECORD_VERSION
                    stored.Session = buildOwnedSession(now)
                    return stored
                end

                acquisitionCode = "SESSION_LOCKED"
                return nil
            end)
        end)

        if dataStoreSuccess and acquisitionCode ~= "SESSION_LOCKED" then
            local stored = normalizeStoredProfile(result)
            debugLog(acquisitionCode, string.format("user=%d job=%s", player.UserId, SESSION_JOB_ID))
            return stored, acquisitionCode
        end

        if dataStoreSuccess and acquisitionCode == "SESSION_LOCKED" then
            warnLog("SESSION_LOCKED", string.format("user=%d attempt=%d", player.UserId, attempt))
        else
            warnLog("LOAD_FAILED", string.format("user=%d attempt=%d error=%s", player.UserId, attempt, tostring(result)))
        end

        if attempt < DataConfig.SessionAcquireMaxRetries then
            task.wait(getRetryDelaySeconds(attempt))
        end
    end

    return nil, "LOAD_FAILED"
end

local function persistProfile(
    player: Player,
    reason: string,
    options: {saveData: boolean?, releaseSession: boolean?, failureCode: string?, successCode: string?}?
): (boolean, string)
    local profile = profiles[player.UserId]
    if not profile then
        return false, "PROFILE_MISSING"
    end

    local saveData = if options and options.saveData ~= nil then options.saveData else true
    local releaseSession = if options and options.releaseSession ~= nil then options.releaseSession else false
    local failureCode = if options and options.failureCode ~= nil
        then options.failureCode
        else if releaseSession then "SESSION_RELEASE_FAILED" else "SAVE_FAILED"
    local successCode = if options and options.successCode ~= nil
        then options.successCode
        else if releaseSession then "SESSION_RELEASED" else if saveData then "SAVED" else "HEARTBEAT"

    if saveData then
        profile.Data = validateAndRepair(profile.Data)
    end

    local revisionToSave = profile.Revision
    local snapshot = if saveData then deepCopy(profile.Data) else nil
    local operationCode = "OK"

    local success, result = runDataStoreWithRetries(
        failureCode,
        if releaseSession then DataConfig.ReleaseMaxRetries else DataConfig.SaveMaxRetries,
        function()
            operationCode = "OK"
            return dataStore:UpdateAsync(profile.Key, function(existing)
                local stored = normalizeStoredProfile(existing)
                if stored.Session ~= nil and not sameSession(stored.Session) then
                    operationCode = failureCode
                    return nil
                end

                stored.RecordVersion = RECORD_VERSION
                if snapshot ~= nil then
                    stored.Data = snapshot
                end

                if releaseSession then
                    stored.Session = nil
                else
                    stored.Session = buildOwnedSession(nowTimestamp())
                end

                return stored
            end)
        end
    )

    if not success or operationCode ~= "OK" then
        local errorCode = failureCode
        warnLog(errorCode, string.format("user=%d reason=%s detail=%s", player.UserId, reason, tostring(result)))
        return false, errorCode
    end

    if saveData then
        profile.LastPersistedRevision = revisionToSave
        profile.LastSaveTime = os.clock()
        if profile.Revision == revisionToSave then
            profile.Dirty = false
        end
    end

    if successCode == "HEARTBEAT" then
        debugLog(successCode, string.format("user=%d", player.UserId))
    else
        debugLog(successCode, string.format("user=%d reason=%s", player.UserId, reason))
    end

    return true, "OK"
end

function PlayerDataService:GetResolvedDataStoreName(): string
    return resolvedDataStoreName
end

function PlayerDataService:IsReady(player: Player): boolean
    return readyPlayers[player.UserId] == true
end

function PlayerDataService:WaitForReady(player: Player, timeoutSeconds: number?): boolean
    local timeoutAt = os.clock() + (timeoutSeconds or 15)
    while player.Parent == Players and os.clock() < timeoutAt do
        if self:IsReady(player) then
            return true
        end
        task.wait(0.1)
    end
    return self:IsReady(player)
end

function PlayerDataService:Get(player: Player): PlayerData?
    local profile = profiles[player.UserId]
    return profile and profile.Data or nil
end

function PlayerDataService:GetValue(player: Player, path: {string}): any
    local current = self:Get(player)
    if not current then
        return nil
    end

    for _, key in ipairs(path) do
        if typeof(current) ~= "table" then
            return nil
        end
        current = current[key]
    end

    return current
end

function PlayerDataService:Update(player: Player, callback: (PlayerData) -> any): (boolean, any)
    if shuttingDown then
        return false, "SHUTTING_DOWN"
    end

    local profile = profiles[player.UserId]
    if not profile or not self:IsReady(player) then
        return false, "DATA_NOT_READY"
    end

    local ok, result = pcall(callback, profile.Data)
    if not ok then
        warnLog("UPDATE_FAILED", string.format("user=%d error=%s", player.UserId, tostring(result)))
        return false, result
    end

    profile.Data = validateAndRepair(profile.Data)
    profile.Dirty = true
    profile.Revision += 1
    return true, result
end

function PlayerDataService:AddCurrency(player: Player, currencyType: string, amount: number, _reason: string?): (boolean, number?)
    if not isFiniteNumber(amount) then
        return false, nil
    end

    local normalizedAmount = math.floor(amount)
    if normalizedAmount < 0 then
        return false, nil
    end

    return self:Update(player, function(data)
        local currentValue = data.Currencies[currencyType]
        if currentValue == nil then
            error("INVALID_CURRENCY")
        end
        data.Currencies[currencyType] = math.max(0, currentValue + normalizedAmount)
        return data.Currencies[currencyType]
    end)
end

function PlayerDataService:SetCheckpoint(player: Player, checkpointId: string): boolean
    local success = self:Update(player, function(data)
        data.Progression.CurrentCheckpointId = checkpointId
        return true
    end)
    return success
end

function PlayerDataService:LoadPlayerAsync(player: Player)
    if profiles[player.UserId] or loadingPlayers[player.UserId] or shuttingDown then
        return
    end

    loadingPlayers[player.UserId] = true
    debugLog("LOADING", string.format("user=%d store=%s", player.UserId, resolvedDataStoreName))

    local storedProfile, loadCode = acquireProfile(player)
    if not storedProfile then
        loadingPlayers[player.UserId] = nil
        warnLog(loadCode, string.format("user=%d", player.UserId))
        task.defer(function()
            if player.Parent == Players then
                player:Kick("Failed to load your data safely. Please rejoin.")
            end
        end)
        return
    end

    profiles[player.UserId] = {
        Data = storedProfile.Data,
        Dirty = false,
        Key = getPlayerKey(player),
        LastSaveTime = os.clock(),
        LastPersistedRevision = 0,
        Revision = 0,
    }
    readyPlayers[player.UserId] = true
    loadingPlayers[player.UserId] = nil

    if player.Parent ~= Players then
        self:ReleasePlayer(player, "LoadedAfterLeave")
        return
    end

    debugLog("READY", string.format("user=%d", player.UserId))
end

function PlayerDataService:ReleasePlayer(player: Player, reason: string?)
    local profile = profiles[player.UserId]
    if not profile then
        readyPlayers[player.UserId] = nil
        loadingPlayers[player.UserId] = nil
        return
    end

    local shouldSaveData = profile.Dirty or reason == "shutdown" or reason == "PlayerRemoving" or reason == "LoadedAfterLeave"
    persistProfile(player, reason or "release", {
        saveData = shouldSaveData,
        releaseSession = true,
    })

    clearRuntimeState(player.UserId)
end

function PlayerDataService:Shutdown()
    if shuttingDown then
        return
    end

    shuttingDown = true
    local deadline = os.clock() + DataConfig.ShutdownTimeout

    for _, player in ipairs(Players:GetPlayers()) do
        if os.clock() >= deadline then
            warnLog("SHUTDOWN_TIMEOUT", string.format("user=%d", player.UserId))
            break
        end

        self:ReleasePlayer(player, "shutdown")
    end
end

Players.PlayerAdded:Connect(function(player)
    PlayerDataService:LoadPlayerAsync(player)
end)

Players.PlayerRemoving:Connect(function(player)
    PlayerDataService:ReleasePlayer(player, "PlayerRemoving")
end)

for _, player in ipairs(Players:GetPlayers()) do
    task.spawn(function()
        PlayerDataService:LoadPlayerAsync(player)
    end)
end

task.spawn(function()
    while not shuttingDown do
        task.wait(DataConfig.AutoSaveInterval)
        for _, player in ipairs(Players:GetPlayers()) do
            local profile = profiles[player.UserId]
            if profile and profile.Dirty then
                persistProfile(player, "Autosave", {
                    saveData = true,
                    releaseSession = false,
                })
            end
        end
    end
end)

task.spawn(function()
    while not shuttingDown do
        task.wait(DataConfig.HeartbeatInterval)
        for _, player in ipairs(Players:GetPlayers()) do
            local profile = profiles[player.UserId]
            if profile and readyPlayers[player.UserId] then
                persistProfile(player, "Heartbeat", {
                    saveData = false,
                    releaseSession = false,
                    failureCode = "HEARTBEAT_FAILED",
                    successCode = "HEARTBEAT",
                })
            end
        end
    end
end)

debugLog(
    "BOOT",
    string.format(
        "store=%s place=%d job=%s studio=%s",
        resolvedDataStoreName,
        SESSION_PLACE_ID,
        SESSION_JOB_ID,
        tostring(RunService:IsStudio())
    )
)

game:BindToClose(function()
    PlayerDataService:Shutdown()
    if RunService:IsStudio() then
        task.wait(1)
    end
end)

return PlayerDataService
