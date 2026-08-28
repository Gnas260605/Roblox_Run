--!strict

local RunService = game:GetService("RunService")

local DataConfig = {
    ProductionDataStoreName = "SpeedBreakers_PlayerData_v1",
    DevelopmentDataStoreName = "SpeedBreakers_PlayerData_DEV_v1",
    Debug = RunService:IsStudio(),
    AutoSaveInterval = 60,
    HeartbeatInterval = 30,
    ShutdownTimeout = 25,
    LoadMaxRetries = 4,
    SaveMaxRetries = 4,
    ReleaseMaxRetries = 3,
    SessionAcquireMaxRetries = 4,
    RetryDelaySeconds = 2,
    RetryBackoffMultiplier = 1.5,
    -- Higher values delay crash recovery but reduce false-positive session takeovers.
    SessionLockTimeoutSeconds = 120,
}

function DataConfig.IsDevelopmentEnvironment(): boolean
    return RunService:IsStudio()
end

function DataConfig.GetDataStoreName(): string
    if DataConfig.IsDevelopmentEnvironment() then
        return DataConfig.DevelopmentDataStoreName
    end

    return DataConfig.ProductionDataStoreName
end

return DataConfig
