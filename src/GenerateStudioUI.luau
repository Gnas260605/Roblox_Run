--!strict
--[[
    GenerateStudioUI.luau
    Non-destructive Studio UI Generator (Runs UIBuilder to audit, preserve existing, and create missing components)
]]

local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local targetGui: ScreenGui = StarterGui:FindFirstChild("ScreenGui") or StarterGui:FindFirstChild("MainUI")
if not targetGui then
    targetGui = Instance.new("ScreenGui")
    targetGui.Name = "ScreenGui"
    targetGui.ResetOnSpawn = false
    targetGui.Parent = StarterGui
end

local UIBuilder = require(script.Parent.shared.UIBuilder)
local report = UIBuilder.Build(targetGui)

print(string.format("🚀 [Studio] Generated & Organized ScreenGui successfully! Reused: %d components, Created: %d missing components.", #report.Reused, #report.Created))

return report
