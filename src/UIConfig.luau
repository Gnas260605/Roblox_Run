--!strict
--[[
    UIConfig.luau (Bridge to ReplicatedStorage.Shared.UIConfig / Direct Fallback)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local sharedModule = script.Parent:FindFirstChild("shared") or ReplicatedStorage:FindFirstChild("Shared")

if sharedModule and sharedModule:FindFirstChild("UIConfig") then
    return require(sharedModule.UIConfig)
end

local UIConfig = require(script.Parent.shared.UIConfig)
return UIConfig
