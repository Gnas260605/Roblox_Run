--!strict
--[[
    Centralized speed progression math:
    - persistent SpeedStat gain
    - bounded physical movement speed
    - progression debug helpers
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SpeedConfig = require(ReplicatedStorage.Shared.Config.SpeedConfig)

local SpeedMath = {}

export type MovementInfo = {
    SpeedStat: number,
    ZoneId: string,
    ZoneMaxWalkSpeed: number,
    EffectiveMaxWalkSpeed: number,
    NormalizedCurve: number,
    TargetWalkSpeed: number,
    IsSlowMode: boolean,
}

local function isFiniteNumber(value: any): boolean
    return typeof(value) == "number" and value == value and value > -math.huge and value < math.huge
end

function SpeedMath.SanitizeSpeedStat(speedStat: any): number
    if not isFiniteNumber(speedStat) then
        return 0
    end

    return math.max(0, speedStat)
end

function SpeedMath.CalculateSpeedGain(
    baseGain: number,
    treadmillMultiplier: number,
    permanentMultiplier: number,
    petMultiplier: number,
    rebirthMultiplier: number,
    boostMultiplier: number
): number
    local safeBaseGain = if isFiniteNumber(baseGain) then math.max(0, baseGain) else 0
    local safeTreadmillMultiplier = if isFiniteNumber(treadmillMultiplier) then math.max(0, treadmillMultiplier) else 0
    local safePermanentMultiplier = if isFiniteNumber(permanentMultiplier) then math.max(1, permanentMultiplier) else 1
    local safePetMultiplier = if isFiniteNumber(petMultiplier) then math.max(1, petMultiplier) else 1
    local safeRebirthMultiplier = if isFiniteNumber(rebirthMultiplier) then math.max(1, rebirthMultiplier) else 1
    local safeBoostMultiplier = if isFiniteNumber(boostMultiplier) then math.max(1, boostMultiplier) else 1

    return math.max(0, math.floor(
        safeBaseGain *
        safeTreadmillMultiplier *
        safePermanentMultiplier *
        safePetMultiplier *
        safeRebirthMultiplier *
        safeBoostMultiplier
    ))
end

function SpeedMath.GetZoneMaxWalkSpeed(zoneId: string?): number
    local zoneKey = if typeof(zoneId) == "string" and SpeedConfig.Zones[zoneId] then zoneId else SpeedConfig.DefaultZoneId
    local zoneConfig = SpeedConfig.Zones[zoneKey]
    local configuredCap = zoneConfig and zoneConfig.MaxWalkSpeed or SpeedConfig.GlobalHardMax
    return math.clamp(configuredCap, SpeedConfig.GlobalHardMin, SpeedConfig.GlobalHardMax)
end

function SpeedMath.ResolveMovementInfo(speedStat: any, zoneId: string?, isSlowMode: boolean): MovementInfo
    local sanitizedSpeed = SpeedMath.SanitizeSpeedStat(speedStat)
    local resolvedZoneId = if typeof(zoneId) == "string" and SpeedConfig.Zones[zoneId] then zoneId else SpeedConfig.DefaultZoneId
    local baseWalkSpeed = SpeedConfig.BaseWalkSpeed
    local zoneMaxWalkSpeed = SpeedMath.GetZoneMaxWalkSpeed(resolvedZoneId)
    local effectiveMaxWalkSpeed = math.clamp(zoneMaxWalkSpeed, SpeedConfig.GlobalHardMin, SpeedConfig.GlobalHardMax)

    local normalizedCurve = 0
    if sanitizedSpeed > 0 and SpeedConfig.CurveScale > 0 then
        normalizedCurve = 1 - math.exp(-(sanitizedSpeed / SpeedConfig.CurveScale))
    end
    normalizedCurve = math.clamp(normalizedCurve, 0, 1)

    local targetWalkSpeed = baseWalkSpeed + ((effectiveMaxWalkSpeed - baseWalkSpeed) * normalizedCurve)
    targetWalkSpeed = math.clamp(targetWalkSpeed, SpeedConfig.GlobalHardMin, effectiveMaxWalkSpeed)

    if isSlowMode then
        targetWalkSpeed = SpeedConfig.GlobalHardMin
    end

    return {
        SpeedStat = sanitizedSpeed,
        ZoneId = resolvedZoneId,
        ZoneMaxWalkSpeed = zoneMaxWalkSpeed,
        EffectiveMaxWalkSpeed = effectiveMaxWalkSpeed,
        NormalizedCurve = normalizedCurve,
        TargetWalkSpeed = targetWalkSpeed,
        IsSlowMode = isSlowMode,
    }
end

function SpeedMath.StatToWalkSpeed(speedStat: any, zoneId: string?, isSlowMode: boolean): number
    return SpeedMath.ResolveMovementInfo(speedStat, zoneId, isSlowMode).TargetWalkSpeed
end

function SpeedMath.GetRebirthCost(currentRebirths: number): number
    local baseCost = 10000
    local scaleFactor = 3.5
    return math.floor(baseCost * (scaleFactor ^ currentRebirths))
end

function SpeedMath.EstimateSecondsToTarget(startValue: number, targetValue: number, gainPerSecond: number): number
    local safeStart = if isFiniteNumber(startValue) then math.max(0, startValue) else 0
    local safeTarget = if isFiniteNumber(targetValue) then math.max(0, targetValue) else 0
    local safeGainPerSecond = if isFiniteNumber(gainPerSecond) then math.max(0, gainPerSecond) else 0

    if safeTarget <= safeStart then
        return 0
    end
    if safeGainPerSecond <= 0 then
        return math.huge
    end

    return (safeTarget - safeStart) / safeGainPerSecond
end

function SpeedMath.FormatWithCommas(n: number): string
    local safeNumber = if isFiniteNumber(n) then math.floor(n) else 0
    local sign = if safeNumber < 0 then "-" else ""
    local formatted = tostring(math.abs(safeNumber))

    while true do
        local nextValue, substitutions = string.gsub(formatted, "^(%d+)(%d%d%d)", "%1,%2")
        formatted = nextValue
        if substitutions == 0 then
            break
        end
    end

    return sign .. formatted
end

function SpeedMath.FormatCompact(n: number): string
    if n == nil or n ~= n then
        return "0"
    end
    if n >= 1e15 then
        return string.format("%.2fQ", n / 1e15)
    elseif n >= 1e12 then
        return string.format("%.2fT", n / 1e12)
    elseif n >= 1e9 then
        return string.format("%.2fB", n / 1e9)
    elseif n >= 1e6 then
        return string.format("%.2fM", n / 1e6)
    elseif n >= 1e3 then
        return string.format("%.1fK", n / 1e3)
    else
        return tostring(math.floor(n))
    end
end

function SpeedMath.FormatMovementDebug(info: MovementInfo, currentWalkSpeed: number): string
    return string.format(
        "[SpeedDebug] Stat=%s Zone=%s Curve=%.3f Target=%.3f Current=%.3f",
        tostring(math.floor(info.SpeedStat)),
        info.ZoneId,
        info.NormalizedCurve,
        info.TargetWalkSpeed,
        currentWalkSpeed
    )
end

return SpeedMath
