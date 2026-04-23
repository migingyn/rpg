-- UIController.lua (StarterPlayerScripts/UI)
-- Central UI manager. Boots sub-UI modules and exposes a clean API to Main.client.

local Players           = game:GetService("Players")
local TweenService      = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player    = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Sub-UI modules
local HUD          = require(script.Parent.HUD)
local ClassSelectUI = require(script.Parent.ClassSelectUI)
local QuestUI      = require(script.Parent.QuestUI)
local AbilityUI    = require(script.Parent.AbilityUI)
local StatsUI      = require(script.Parent.StatsUI)
local InventoryUI  = require(script.Parent.InventoryUI)
local MapUI        = require(script.Parent.MapUI)
local GamepassUI   = require(script.Parent.GamepassUI)

local UIController = {}
local Remotes      -- set in init

-- ──────────────────────────────────────
-- Init
-- ──────────────────────────────────────
function UIController.init(remotesFolder)
    Remotes = remotesFolder

    HUD.init(playerGui, Remotes)
    ClassSelectUI.init(playerGui, Remotes)
    QuestUI.init(playerGui, Remotes)
    AbilityUI.init(playerGui, Remotes)
    StatsUI.init(playerGui, Remotes)
    InventoryUI.init(playerGui, Remotes)
    MapUI.init(playerGui, Remotes)
    GamepassUI.init(playerGui, Remotes)

    -- Wire top-bar button clicks (TODO: add actual buttons to ScreenGui)
    -- Example pattern:
    -- topBar.QuestButton.Activated:Connect(function() UIController.togglePanel("Quest") end)
end

-- ──────────────────────────────────────
-- Panel management
-- ──────────────────────────────────────
local openPanel = nil

local panels = {
    Quest     = QuestUI,
    Stats     = StatsUI,
    Inventory = InventoryUI,
    Map       = MapUI,
    Ability   = AbilityUI,
    Gamepass  = GamepassUI,
}

function UIController.togglePanel(panelName)
    if openPanel == panelName then
        panels[panelName].hide()
        openPanel = nil
    else
        if openPanel then
            panels[openPanel].hide()
        end
        panels[panelName].show()
        openPanel = panelName
    end
end

function UIController.closeAllPanels()
    for _, panel in pairs(panels) do
        panel.hide()
    end
    openPanel = nil
end

-- ──────────────────────────────────────
-- Delegation to sub-UIs
-- ──────────────────────────────────────
function UIController.showClassSelect()
    ClassSelectUI.show()
end

function UIController.updateHUD(playerData)
    HUD.update(playerData)
end

function UIController.onLevelUp(newLevel)
    HUD.flashLevelUp(newLevel)
    UIController.showNotification("Level Up! You are now level " .. newLevel, "Success")
end

function UIController.onClassSelected(className, classDef)
    ClassSelectUI.hide()
    UIController.showNotification("You are now a " .. className .. "!", "Success")
    HUD.setClass(className, classDef)
end

function UIController.updateQuestProgress(questId, objectives)
    QuestUI.updateProgress(questId, objectives)
end

function UIController.onQuestCompleted(questId, rewards)
    QuestUI.onCompleted(questId)
    UIController.showNotification("Quest Complete!", "Success")
end

function UIController.startAbilityCooldown(abilityName, duration)
    AbilityUI.startCooldown(abilityName, duration)
end

function UIController.updateInventory(inventory, equippedWeapon)
    InventoryUI.refresh(inventory, equippedWeapon)
end

function UIController.onZoneChanged(zoneName, zoneData)
    UIController.showNotification("Entering: " .. (zoneData and zoneData.displayName or zoneName), "Info")
    MapUI.setCurrentZone(zoneName)
end

function UIController.showLuckyBlockResult(result)
    GamepassUI.showLuckyBlockResult(result)
end

-- ──────────────────────────────────────
-- Damage numbers (floating text above enemies)
-- ──────────────────────────────────────
function UIController.showDamageNumber(enemyModel, amount)
    if not enemyModel or not enemyModel.Parent then return end
    local root = enemyModel:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local billboard = Instance.new("BillboardGui")
    billboard.Adornee     = root
    billboard.Size        = UDim2.new(0, 60, 0, 30)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent      = playerGui

    local label = Instance.new("TextLabel")
    label.Size            = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text            = "-" .. math.floor(amount)
    label.TextColor3      = Color3.fromRGB(255, 80, 80)
    label.TextScaled      = true
    label.Font            = Enum.Font.GothamBold
    label.Parent          = billboard

    -- Float upward and fade
    TweenService:Create(label, TweenInfo.new(0.8), {
        TextTransparency = 1,
        Position         = UDim2.new(0, 0, -1, 0),
    }):Play()

    task.delay(0.9, function()
        billboard:Destroy()
    end)
end

-- ──────────────────────────────────────
-- Notification toast
-- ──────────────────────────────────────
function UIController.showNotification(message, notifType)
    local colors = {
        Info    = Color3.fromRGB(60, 120, 220),
        Success = Color3.fromRGB(50, 180, 80),
        Warning = Color3.fromRGB(220, 160, 0),
        Error   = Color3.fromRGB(200, 50, 50),
    }

    -- Find or create notification GUI
    local notifGui = playerGui:FindFirstChild("NotificationGui")
    if not notifGui then
        notifGui        = Instance.new("ScreenGui")
        notifGui.Name   = "NotificationGui"
        notifGui.ResetOnSpawn = false
        notifGui.Parent = playerGui
    end

    local frame = Instance.new("Frame")
    frame.Size            = UDim2.new(0, 300, 0, 50)
    frame.Position        = UDim2.new(0.5, -150, 0, -60)
    frame.BackgroundColor3 = colors[notifType] or colors.Info
    frame.BackgroundTransparency = 0.1
    frame.BorderSizePixel = 0
    frame.Parent          = notifGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent       = frame

    local label = Instance.new("TextLabel")
    label.Size            = UDim2.new(1, -16, 1, 0)
    label.Position        = UDim2.new(0, 8, 0, 0)
    label.BackgroundTransparency = 1
    label.Text            = message
    label.TextColor3      = Color3.new(1, 1, 1)
    label.TextScaled      = true
    label.Font            = Enum.Font.Gotham
    label.Parent          = frame

    -- Slide in
    local slideIn = TweenService:Create(frame, TweenInfo.new(0.3, Enum.EasingStyle.Back), {
        Position = UDim2.new(0.5, -150, 0, 20)
    })
    slideIn:Play()

    -- Slide out after 3 seconds
    task.delay(3, function()
        local slideOut = TweenService:Create(frame, TweenInfo.new(0.3), {
            Position = UDim2.new(0.5, -150, 0, -60)
        })
        slideOut:Play()
        slideOut.Completed:Connect(function()
            frame:Destroy()
        end)
    end)
end

return UIController
