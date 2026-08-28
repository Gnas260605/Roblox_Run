--!strict
--[[
    IndexTypes.luau
    Định nghĩa kiểu dữ liệu (Types) cho toàn bộ hệ thống Pet Index
]]

export type RarityType = "Common" | "Uncommon" | "Rare" | "Epic" | "Legendary" | "Mythic" | "Secret"

export type RarityDefinition = {
    Id: RarityType,
    DisplayName: string,
    Order: number,
    Color: Color3,
    Multiplier: number,
}

export type ZoneDefinition = {
    Id: string,
    DisplayName: string,
    Order: number,
    Icon: string,
    Enabled: boolean,
}

export type PetDefinition = {
    Id: string,
    DisplayName: string,
    Zone: string,
    Rarity: RarityType,
    SpeedBonus: number, -- e.g. 0.20 for +20%
    Guardian: string?,
    Icon: string,
    SortOrder: number,
    HiddenWhenLocked: boolean?,
}

export type IndexRewardDefinition = {
    RequiredPercent: number, -- e.g. 1.0 for 100%
    Rewards: {
        Coins: number?,
        SpeedBonusPercent: number?,
    }
}

export type PlayerIndexData = {
    CollectedPets: { [string]: boolean },
    ClaimedRewards: { [string]: boolean },
}

export type ZoneProgress = {
    ZoneId: string,
    TotalPets: number,
    CollectedPets: number,
    Percent: number, -- 0.0 -> 1.0
    IsComplete: boolean,
    IsClaimed: boolean,
}

export type ClaimResult = {
    Success: boolean,
    Message: string,
    RewardCash: number?,
    RewardSpeedBonus: number?,
}

return {}
