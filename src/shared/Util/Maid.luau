--!strict
--[[
    Maid.luau
    Quản lý dọn dẹp bộ nhớ (Clean connections, Instances, Functions) chống Memory Leak
]]

local Maid = {}
Maid.__index = Maid

export type Maid = {
    GiveTask: (self: Maid, task: any) -> any,
    DoCleaning: (self: Maid) -> (),
    Destroy: (self: Maid) -> (),
    [any]: any,
}

function Maid.new(): Maid
    local self = setmetatable({
        _tasks = {}
    }, Maid)
    return (self :: any) :: Maid
end

function Maid:GiveTask(task: any): any
    if not task then return nil end
    local taskId = #self._tasks + 1
    self._tasks[taskId] = task
    return taskId
end

function Maid:DoCleaning()
    local tasks = self._tasks
    for index, task in pairs(tasks) do
        if typeof(task) == "RBXScriptConnection" then
            task:Disconnect()
        elseif typeof(task) == "function" then
            task()
        elseif typeof(task) == "Instance" then
            task:Destroy()
        elseif typeof(task) == "table" then
            if typeof(task.Destroy) == "function" then
                task:Destroy()
            elseif typeof(task.Disconnect) == "function" then
                task:Disconnect()
            elseif typeof(task.DoCleaning) == "function" then
                task:DoCleaning()
            end
        end
        tasks[index] = nil
    end
end

function Maid:Destroy()
    self:DoCleaning()
end

return Maid
