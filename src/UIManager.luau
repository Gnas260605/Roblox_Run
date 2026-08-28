--!strict
--[[
    UIManager.luau
    Trung tâm điều khiển kết nối toàn bộ hệ thống UI Simulator
]]

local Players = game:GetService("Players")
local localPlayer = Players.LocalPlayer

local UIConfig = require(script.Parent.UIConfig)
local UIUtils = require(script.Parent.UIUtils)
local HUD = require(script.Parent.Components.HUD)
local ShopMenu = require(script.Parent.Components.ShopMenu)
local IndexMenu = require(script.Parent.Components.IndexMenu)
local SettingsMenu = require(script.Parent.Components.SettingsMenu)

local UIManager = {}
UIManager.__index = UIManager

function UIManager.Init(playerGui: PlayerGui?): typeof(UIManager)
    local targetGui = playerGui or localPlayer:WaitForChild("PlayerGui") :: PlayerGui

    -- Tìm hoặc tạo ScreenGui
    local screenGui = targetGui:FindFirstChild("MainUI") :: ScreenGui?
    if not screenGui then
        screenGui = Instance.new("ScreenGui")
        screenGui.Name = "MainUI"
        screenGui.ResetOnSpawn = false
        screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        screenGui.Parent = targetGui
    end

    local self = setmetatable({}, UIManager)
    self.ScreenGui = screenGui

    -- Khởi tạo các popup modals
    self.Shop = ShopMenu.new(screenGui)
    self.Index = IndexMenu.new(screenGui)
    self.Settings = SettingsMenu.new(screenGui)

    -- Khởi tạo HUD
    self.HUD = HUD.new(screenGui, function(actionName)
        self:HandleAction(actionName)
    end)

    return self
end

function UIManager:HandleAction(actionName: string)
    if actionName == "OpenShop" then
        self.Shop:Toggle()
        if self.Index.IsOpen then self.Index:Close() end
        if self.Settings.IsOpen then self.Settings:Close() end
    elseif actionName == "OpenIndex" then
        self.Index:Toggle()
        if self.Shop.IsOpen then self.Shop:Close() end
        if self.Settings.IsOpen then self.Settings:Close() end
    elseif actionName == "OpenSettings" then
        self.Settings:Toggle()
        if self.Shop.IsOpen then self.Shop:Close() end
        if self.Index.IsOpen then self.Index:Close() end
    end
end

function UIManager:UpdateStats(speedText: string, moneyText: string)
    self.HUD:UpdateStats(speedText, moneyText)
end

return UIManager
