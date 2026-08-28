--!strict
--[[
    ProgressBar.luau
    Component quản lý thanh tiến độ hoàn thành Zone trong Footer
]]

local ProgressBar = {}
ProgressBar.__index = ProgressBar

export type ProgressBar = {
    Instance: Frame,
    SetProgress: (self: ProgressBar, zoneName: string, collected: number, total: number) -> (),
}

function ProgressBar.new(footerInstance: Frame): ProgressBar
    local self = setmetatable({
        Instance = footerInstance,
        _titleLbl = footerInstance:FindFirstChild("ZoneTitle", true) :: TextLabel?,
        _countLbl = footerInstance:FindFirstChild("PetCount", true) :: TextLabel?,
        _barFill = footerInstance:FindFirstChild("BarFill", true) :: GuiObject?,
        _barTxt = footerInstance:FindFirstChild("BarText", true) :: TextLabel?,
    }, ProgressBar)

    return (self :: any) :: ProgressBar
end

function ProgressBar:SetProgress(zoneName: string, collected: number, total: number)
    if self._titleLbl then
        self._titleLbl.Text = zoneName .. " INDEX"
    end

    if self._countLbl then
        self._countLbl.Text = string.format("%d / %d PETS", collected, math.max(total, 1))
    end

    local percent = (total > 0) and (collected / total) or 0
    local percentInt = math.floor(percent * 100)

    if self._barFill then
        self._barFill.Size = UDim2.new(math.clamp(percent, 0, 1), 0, 1, 0)
    end

    if self._barTxt then
        self._barTxt.Text = percentInt .. "%"
    end
end

return ProgressBar
