--!strict
--[[
    PetDetailPanel.luau
    Component quản lý Panel xem trước chi tiết Pet bên cột phải
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local IndexTypes = require(ReplicatedStorage.Shared.Types.IndexTypes)
local RarityConfig = require(ReplicatedStorage.Shared.Config.RarityConfig)

local PetDetailPanel = {}
PetDetailPanel.__index = PetDetailPanel

export type PetDetailPanel = {
    Instance: Frame,
    Update: (self: PetDetailPanel, petData: IndexTypes.PetDefinition?, isCollected: boolean, zoneName: string) -> (),
}

function PetDetailPanel.new(panelInstance: Frame): PetDetailPanel
    local self = setmetatable({
        Instance = panelInstance,
        _bigImg = panelInstance:FindFirstChild("BigPetImage", true) :: ImageLabel?,
        _nameLbl = panelInstance:FindFirstChild("DetailName", true) :: TextLabel?,
        _rarityLbl = panelInstance:FindFirstChild("DetailRarity", true) :: TextLabel?,
        _speedRow = panelInstance:FindFirstChild("Row_SpeedBonus", true),
        _foundRow = panelInstance:FindFirstChild("Row_FoundIn", true),
        _guardianRow = panelInstance:FindFirstChild("Row_Guardian", true),
        _statusRow = panelInstance:FindFirstChild("Row_Status", true),
    }, PetDetailPanel)

    return (self :: any) :: PetDetailPanel
end

function PetDetailPanel:Update(petData: IndexTypes.PetDefinition?, isCollected: boolean, zoneName: string)
    if not petData then
        if self._nameLbl then self._nameLbl.Text = "SELECT A PET" end
        if self._rarityLbl then self._rarityLbl.Text = "" end
        if self._bigImg then self._bigImg.Image = "" end
        return
    end

    -- 1. Tên & Độ hiếm
    if self._nameLbl then
        if isCollected or not petData.HiddenWhenLocked then
            self._nameLbl.Text = petData.DisplayName
        else
            self._nameLbl.Text = "???"
        end
    end

    if self._rarityLbl then
        self._rarityLbl.Text = petData.Rarity
        local rColor = RarityConfig[petData.Rarity] and RarityConfig[petData.Rarity].Color or Color3.fromRGB(255, 255, 255)
        self._rarityLbl.TextColor3 = rColor
    end

    -- 2. Ảnh lớn
    if self._bigImg then
        if isCollected then
            self._bigImg.Image = (petData.Icon ~= "") and petData.Icon or "rbxassetid://10709791437"
            self._bigImg.ImageColor3 = Color3.fromRGB(255, 255, 255)
        else
            self._bigImg.Image = (petData.Icon ~= "") and petData.Icon or "rbxassetid://10709791437"
            self._bigImg.ImageColor3 = Color3.fromRGB(0, 0, 0) -- Bóng đen Silhouette khi chưa mở
        end
    end

    -- 3. Thông số Speed Bonus
    if self._speedRow then
        local v = self._speedRow:FindFirstChild("ValText") :: TextLabel?
        if v then
            if isCollected or not petData.HiddenWhenLocked then
                local percentBonus = math.floor(petData.SpeedBonus * 100)
                v.Text = string.format("+%d%%", percentBonus)
                v.TextColor3 = Color3.fromRGB(46, 204, 113)
            else
                v.Text = "???"
                v.TextColor3 = Color3.fromRGB(150, 150, 160)
            end
        end
    end

    -- 4. Khu vực xuất hiện (Found In)
    if self._foundRow then
        local v = self._foundRow:FindFirstChild("ValText") :: TextLabel?
        if v then v.Text = zoneName .. " Zone" end
    end

    -- 5. Thú đuôi / Guardian
    if self._guardianRow then
        local v = self._guardianRow:FindFirstChild("ValText") :: TextLabel?
        if v then
            v.Text = petData.Guardian or "None"
            v.TextColor3 = petData.Guardian and Color3.fromRGB(155, 89, 182) or Color3.fromRGB(200, 200, 220)
        end
    end

    -- 6. Trạng thái thu thập (Status)
    if self._statusRow then
        local v = self._statusRow:FindFirstChild("ValText") :: TextLabel?
        if v then
            if isCollected then
                v.Text = "✔ Collected"
                v.TextColor3 = Color3.fromRGB(46, 204, 113)
            else
                v.Text = "❌ Not Collected"
                v.TextColor3 = Color3.fromRGB(231, 76, 60)
            end
        end
    end
end

return PetDetailPanel
