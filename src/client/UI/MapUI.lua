-- MapUI.lua
-- World map panel with zone cards and teleport buttons.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RemoteConfig     = require(ReplicatedStorage.Shared.Modules.RemoteConfig)

local MapUI = {}

local gui, scroll
local Remotes
local currentZone = nil

-- Pulled from MapService definition (mirrored here for display only)
local ZONES = {
    { name = "StartingVillage",    display = "Starting Village",     minLevel = 0,  safe = true },
    { name = "BanditOutskirts",    display = "Bandit Outskirts",     minLevel = 1,  safe = false },
    { name = "EnchantedForest",    display = "Enchanted Forest",     minLevel = 10, safe = false },
    { name = "OniTemple",          display = "Oni Temple",           minLevel = 20, safe = false },
    { name = "CelestialDimension", display = "Celestial Dimension",  minLevel = 50, safe = false },
    { name = "InfernalRealm",      display = "Infernal Realm",       minLevel = 80, safe = false },
}

function MapUI.init(playerGui, remotesFolder)
    Remotes = remotesFolder

    gui      = Instance.new("ScreenGui")
    gui.Name = "MapUI"
    gui.ResetOnSpawn = false
    gui.Enabled = false
    gui.Parent  = playerGui

    local panel = Instance.new("Frame")
    panel.Size             = UDim2.new(0, 320, 0, 420)
    panel.Position         = UDim2.new(0.5, -160, 0.5, -210)
    panel.BackgroundColor3 = Color3.fromRGB(12, 12, 18)
    panel.BackgroundTransparency = 0.05
    panel.BorderSizePixel  = 0
    panel.Parent           = gui
    Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 10)

    local title = Instance.new("TextLabel")
    title.Size             = UDim2.new(1, -16, 0, 32)
    title.Position         = UDim2.new(0, 8, 0, 6)
    title.BackgroundTransparency = 1
    title.Text             = "World Map"
    title.TextColor3       = Color3.fromRGB(255, 215, 0)
    title.Font             = Enum.Font.GothamBold
    title.TextSize         = 18
    title.Parent           = panel

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size             = UDim2.new(0, 28, 0, 28)
    closeBtn.Position         = UDim2.new(1, -36, 0, 4)
    closeBtn.BackgroundTransparency = 1
    closeBtn.Text             = "✕"
    closeBtn.TextColor3       = Color3.fromRGB(180, 80, 80)
    closeBtn.Font             = Enum.Font.GothamBold
    closeBtn.TextSize         = 18
    closeBtn.Parent           = panel
    closeBtn.Activated:Connect(function() MapUI.hide() end)

    scroll = Instance.new("ScrollingFrame")
    scroll.Size             = UDim2.new(1, -12, 1, -50)
    scroll.Position         = UDim2.new(0, 6, 0, 46)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel  = 0
    scroll.ScrollBarThickness = 4
    scroll.Parent           = panel

    local layout = Instance.new("UIListLayout")
    layout.Padding   = UDim.new(0, 6)
    layout.Parent    = scroll

    local TeleportRequest = Remotes:FindFirstChild(RemoteConfig.Events.TeleportRequest)

    for _, zone in ipairs(ZONES) do
        local card = Instance.new("Frame")
        card.Size             = UDim2.new(1, -8, 0, 56)
        card.BackgroundColor3 = zone.safe and Color3.fromRGB(20, 40, 20) or Color3.fromRGB(35, 20, 20)
        card.BorderSizePixel  = 0
        card.Parent           = scroll
        Instance.new("UICorner", card).CornerRadius = UDim.new(0, 6)

        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size             = UDim2.new(0.6, 0, 0.5, 0)
        nameLabel.Position         = UDim2.new(0, 10, 0, 6)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text             = zone.display
        nameLabel.TextColor3       = Color3.new(1, 1, 1)
        nameLabel.Font             = Enum.Font.GothamBold
        nameLabel.TextSize         = 13
        nameLabel.TextXAlignment   = Enum.TextXAlignment.Left
        nameLabel.Parent           = card

        local levelLabel = Instance.new("TextLabel")
        levelLabel.Size             = UDim2.new(0.6, 0, 0.4, 0)
        levelLabel.Position         = UDim2.new(0, 10, 0.5, 2)
        levelLabel.BackgroundTransparency = 1
        levelLabel.Text             = zone.minLevel == 0 and "Any level" or "Lv. " .. zone.minLevel .. "+"
        levelLabel.TextColor3       = Color3.fromRGB(150, 150, 150)
        levelLabel.Font             = Enum.Font.Gotham
        levelLabel.TextSize         = 11
        levelLabel.TextXAlignment   = Enum.TextXAlignment.Left
        levelLabel.Parent           = card

        local safeTag = Instance.new("TextLabel")
        safeTag.Size             = UDim2.new(0, 50, 0, 18)
        safeTag.Position         = UDim2.new(0, 10, 0.5, -9)
        safeTag.BackgroundColor3 = zone.safe and Color3.fromRGB(40, 160, 40) or Color3.fromRGB(160, 40, 40)
        safeTag.BackgroundTransparency = 0.2
        safeTag.BorderSizePixel  = 0
        safeTag.Text             = zone.safe and "Safe" or "Danger"
        safeTag.TextColor3       = Color3.new(1, 1, 1)
        safeTag.Font             = Enum.Font.Gotham
        safeTag.TextSize         = 10
        safeTag.Parent           = card
        safeTag.Position         = UDim2.new(0.6, 0, 0.5, -9)
        Instance.new("UICorner", safeTag).CornerRadius = UDim.new(0, 4)

        local tpBtn = Instance.new("TextButton")
        tpBtn.Size             = UDim2.new(0, 70, 0, 30)
        tpBtn.Position         = UDim2.new(1, -80, 0.5, -15)
        tpBtn.BackgroundColor3 = Color3.fromRGB(50, 100, 200)
        tpBtn.BorderSizePixel  = 0
        tpBtn.Text             = "Travel"
        tpBtn.TextColor3       = Color3.new(1, 1, 1)
        tpBtn.Font             = Enum.Font.GothamBold
        tpBtn.TextSize         = 12
        tpBtn.Parent           = card
        Instance.new("UICorner", tpBtn).CornerRadius = UDim.new(0, 6)

        local zoneName = zone.name
        tpBtn.Activated:Connect(function()
            if TeleportRequest then
                TeleportRequest:FireServer(zoneName)
            end
        end)
    end
end

function MapUI.setCurrentZone(zoneName)
    currentZone = zoneName
    -- TODO: visually highlight the current zone card
end

function MapUI.show() gui.Enabled = true end
function MapUI.hide() gui.Enabled = false end

return MapUI
