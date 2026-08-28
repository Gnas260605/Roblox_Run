--!strict
--[[
    ZoneButton.luau
    Component đại diện cho 1 nút chọn Zone trên thanh Sidebar
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local IndexTypes = require(ReplicatedStorage.Shared.Types.IndexTypes)
local Maid = require(ReplicatedStorage.Shared.Util.Maid)

local ZoneButton = {}
ZoneButton.__index = ZoneButton

export type ZoneButton = {
    Instance: GuiButton,
    ZoneData: IndexTypes.ZoneDefinition,
    SetSelected: (self: ZoneButton, selected: boolean) -> (),
    Destroy: (self: ZoneButton) -> (),
}

function ZoneButton.new(instance: GuiButton, zoneData: IndexTypes.ZoneDefinition, onSelect: () -> ()): ZoneButton
    local maid = Maid.new()
    local self = setmetatable({
        Instance = instance,
        ZoneData = zoneData,
        _maid = maid,
    }, ZoneButton)

    local txt = instance:FindFirstChild("ZoneTitle", true) :: TextLabel?
    if txt then
        txt.Text = zoneData.DisplayName
    end

    local icon = instance:FindFirstChild("ZoneIcon", true) :: ImageLabel?
    if icon and zoneData.Icon ~= "" then
        icon.Image = zoneData.Icon
    end

    -- Gắn sự kiện Activated an toàn
    maid:GiveTask(instance.Activated:Connect(onSelect))

    return (self :: any) :: ZoneButton
end

function ZoneButton:SetSelected(selected: boolean)
    if selected then
        self.Instance.BackgroundColor3 = Color3.fromRGB(46, 204, 113) -- Xanh lá active
    else
        self.Instance.BackgroundColor3 = Color3.fromRGB(42, 42, 58)    -- Tối inactive
    end
end

function ZoneButton:Destroy()
    self._maid:Destroy()
end

return ZoneButton
