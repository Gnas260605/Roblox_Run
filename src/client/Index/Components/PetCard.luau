--!strict
--[[
    PetCard.luau
    Component đại diện cho 1 ô thẻ Pet trong lưới
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local IndexTypes = require(ReplicatedStorage.Shared.Types.IndexTypes)
local RarityConfig = require(ReplicatedStorage.Shared.Config.RarityConfig)
local Maid = require(ReplicatedStorage.Shared.Util.Maid)

local PetCard = {}
PetCard.__index = PetCard

export type PetCard = {
    Instance: GuiButton,
    PetData: IndexTypes.PetDefinition,
    SetCollected: (self: PetCard, isCollected: boolean) -> (),
    SetSelected: (self: PetCard, isSelected: boolean) -> (),
    Destroy: (self: PetCard) -> (),
}

function PetCard.new(parent: Instance, petData: IndexTypes.PetDefinition, onSelect: () -> ()): PetCard
    local maid = Maid.new()

    -- Tạo Instance Thẻ Pet chuẩn thiết kế
    local card = Instance.new("TextButton")
    card.Name = "Card_" .. petData.Id
    card.BackgroundColor3 = Color3.fromRGB(42, 42, 58)
    card.Text = ""
    card.AutoButtonColor = false
    card.Parent = parent

    local corner = Instance.new("UICorner", card)
    corner.CornerRadius = UDim.new(0, 6)

    local stroke = Instance.new("UIStroke", card)
    stroke.Name = "CardStroke"
    local rColor = RarityConfig[petData.Rarity] and RarityConfig[petData.Rarity].Color or Color3.fromRGB(176, 176, 176)
    stroke.Color = rColor
    stroke.Thickness = 2.5
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

    local pImg = Instance.new("ImageLabel", card)
    pImg.Name = "PetImage"
    pImg.Size = UDim2.new(1, -12, 0, 52)
    pImg.Position = UDim2.new(0, 6, 0, 4)
    pImg.BackgroundTransparency = 1
    pImg.ScaleType = Enum.ScaleType.Fit

    local qLbl = Instance.new("TextLabel", pImg)
    qLbl.Name = "QuestionMark"
    qLbl.Size = UDim2.new(1, 0, 1, 0)
    qLbl.BackgroundTransparency = 1
    qLbl.Font = Enum.Font.FredokaOne
    qLbl.TextSize = 28
    qLbl.TextColor3 = Color3.fromRGB(100, 100, 120)
    qLbl.Text = "?"

    local check = Instance.new("TextLabel", card)
    check.Name = "Checkmark"
    check.Size = UDim2.new(0, 16, 0, 16)
    check.Position = UDim2.new(1, -18, 0, 2)
    check.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
    check.Font = Enum.Font.FredokaOne
    check.TextSize = 11
    check.TextColor3 = Color3.fromRGB(255, 255, 255)
    check.Text = "✔"
    check.Visible = false
    local cCorner = Instance.new("UICorner", check)
    cCorner.CornerRadius = UDim.new(0, 8)

    local nLbl = Instance.new("TextLabel", card)
    nLbl.Name = "PetName"
    nLbl.Size = UDim2.new(1, 0, 0, 16)
    nLbl.Position = UDim2.new(0, 0, 1, -32)
    nLbl.BackgroundTransparency = 1
    nLbl.Font = Enum.Font.GothamBlack
    nLbl.TextSize = 10
    nLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    nLbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    nLbl.TextStrokeTransparency = 0

    local rLbl = Instance.new("TextLabel", card)
    rLbl.Name = "PetRarity"
    rLbl.Size = UDim2.new(1, 0, 0, 14)
    rLbl.Position = UDim2.new(0, 0, 1, -16)
    rLbl.BackgroundTransparency = 1
    rLbl.Font = Enum.Font.GothamBold
    rLbl.TextSize = 9
    rLbl.TextColor3 = rColor
    rLbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    rLbl.TextStrokeTransparency = 0
    rLbl.Text = petData.Rarity

    maid:GiveTask(card.Activated:Connect(onSelect))

    local self = setmetatable({
        Instance = card,
        PetData = petData,
        _stroke = stroke,
        _img = pImg,
        _qLbl = qLbl,
        _check = check,
        _nameLbl = nLbl,
        _rarityLbl = rLbl,
        _defaultColor = rColor,
        _maid = maid,
    }, PetCard)

    return (self :: any) :: PetCard
end

function PetCard:SetCollected(isCollected: boolean)
    if isCollected then
        self._img.Image = (self.PetData.Icon ~= "") and self.PetData.Icon or "rbxassetid://10709791437"
        self._img.ImageColor3 = Color3.fromRGB(255, 255, 255)
        self._qLbl.Visible = false
        self._check.Visible = true
        self._nameLbl.Text = self.PetData.DisplayName
    else
        self._img.Image = ""
        self._qLbl.Visible = true
        self._check.Visible = false
        self._nameLbl.Text = self.PetData.HiddenWhenLocked and "???" or self.PetData.DisplayName
    end
end

function PetCard:SetSelected(isSelected: boolean)
    if isSelected then
        self._stroke.Color = Color3.fromRGB(0, 182, 255) -- Viền sáng Cyan
        self._stroke.Thickness = 3.5
    else
        self._stroke.Color = self._defaultColor
        self._stroke.Thickness = 2.5
    end
end

function PetCard:Destroy()
    self._maid:Destroy()
    self.Instance:Destroy()
end

return PetCard
