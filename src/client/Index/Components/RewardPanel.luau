--!strict
--[[
    RewardPanel.luau
    Component quản lý phần thưởng và nút CLAIM hoàn thành Zone
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local IndexTypes = require(ReplicatedStorage.Shared.Types.IndexTypes)
local SpeedMath = require(ReplicatedStorage.Shared.SpeedMath)
local Maid = require(ReplicatedStorage.Shared.Util.Maid)

local RewardPanel = {}
RewardPanel.__index = RewardPanel

export type RewardPanel = {
    Instance: Frame,
    SetRewardData: (self: RewardPanel, rewardDef: IndexTypes.IndexRewardDefinition?, isComplete: boolean, isClaimed: boolean) -> (),
    Destroy: (self: RewardPanel) -> (),
}

function RewardPanel.new(footerInstance: Frame, onClaim: () -> ()): RewardPanel
    local maid = Maid.new()
    local claimBtn = footerInstance:FindFirstChild("ClaimBtn", true) :: TextButton?

    local self = setmetatable({
        Instance = footerInstance,
        _coinTxt = footerInstance:FindFirstChild("RewardCoinText", true) :: TextLabel?,
        _speedTxt = footerInstance:FindFirstChild("RewardSpeedText", true) :: TextLabel?,
        _claimBtn = claimBtn,
        _maid = maid,
        _isClaimable = false,
    }, RewardPanel)

    if claimBtn then
        maid:GiveTask(claimBtn.Activated:Connect(function()
            if self._isClaimable then
                onClaim()
            end
        end))
    end

    return (self :: any) :: RewardPanel
end

function RewardPanel:SetRewardData(rewardDef: IndexTypes.IndexRewardDefinition?, isComplete: boolean, isClaimed: boolean)
    -- 1. Hiển thị phần thưởng
    if rewardDef and rewardDef.Rewards then
        if self._coinTxt then
            local coins = rewardDef.Rewards.Coins or 0
            self._coinTxt.Text = "🪙 " .. SpeedMath.FormatCompact(coins)
        end
        if self._speedTxt then
            local bonus = rewardDef.Rewards.SpeedBonusPercent or 0
            self._speedTxt.Text = string.format("👟 +%d%% SPEED", bonus)
        end
    else
        if self._coinTxt then self._coinTxt.Text = "None" end
        if self._speedTxt then self._speedTxt.Text = "" end
    end

    -- 2. Cập nhật trạng thái nút CLAIM (LOCKED / CLAIM / CLAIMED)
    if not self._claimBtn then return end

    if isClaimed then
        -- ĐÃ NHẬN
        self._isClaimable = false
        self._claimBtn.Text = "CLAIMED"
        self._claimBtn.BackgroundColor3 = Color3.fromRGB(70, 75, 90) -- Xám đậm
        self._claimBtn.AutoButtonColor = false
    elseif isComplete then
        -- ĐỦ ĐIỀU KIỆN NHẬN
        self._isClaimable = true
        self._claimBtn.Text = "CLAIM"
        self._claimBtn.BackgroundColor3 = Color3.fromRGB(0, 230, 118) -- Xanh lá sáng
        self._claimBtn.AutoButtonColor = true
    else
        -- CHƯA ĐỦ ĐIỀU KIỆN (LOCKED)
        self._isClaimable = false
        self._claimBtn.Text = "LOCKED"
        self._claimBtn.BackgroundColor3 = Color3.fromRGB(100, 105, 120) -- Xám khóa
        self._claimBtn.AutoButtonColor = false
    end
end

function RewardPanel:Destroy()
    self._maid:Destroy()
end

return RewardPanel
