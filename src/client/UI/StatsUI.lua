-- StatsUI.lua
-- Panel showing player stats and stat allocation buttons.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RemoteConfig     = require(ReplicatedStorage.Shared.Modules.RemoteConfig)

local StatsUI = {}

local gui, panel
local statLabels = {}
local statPointLabel
local Remotes
local cachedData = {}

local STATS_LIST = {
    { key = "health",      label = "Health",       icon = "❤" },
    { key = "mana",        label = "Mana",         icon = "💧" },
    { key = "stamina",     label = "Stamina",       icon = "⚡" },
    { key = "strength",    label = "Strength",      icon = "⚔" },
    { key = "defense",     label = "Defense",       icon = "🛡" },
    { key = "speed",       label = "Speed",         icon = "👟" },
    { key = "abilityPower",label = "Ability Power", icon = "✨" },
}

function StatsUI.init(playerGui, remotesFolder)
    Remotes = remotesFolder

    gui      = Instance.new("ScreenGui")
    gui.Name = "StatsUI"
    gui.ResetOnSpawn = false
    gui.Enabled = false
    gui.Parent  = playerGui

    panel = Instance.new("Frame")
    panel.Size             = UDim2.new(0, 260, 0, 320)
    panel.Position         = UDim2.new(0.5, -130, 0.5, -160)
    panel.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    panel.BackgroundTransparency = 0.05
    panel.BorderSizePixel  = 0
    panel.Parent           = gui
    Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 10)

    local title = Instance.new("TextLabel")
    title.Size             = UDim2.new(1, -16, 0, 32)
    title.Position         = UDim2.new(0, 8, 0, 6)
    title.BackgroundTransparency = 1
    title.Text             = "Stats"
    title.TextColor3       = Color3.fromRGB(255, 215, 0)
    title.Font             = Enum.Font.GothamBold
    title.TextSize         = 18
    title.Parent           = panel

    statPointLabel = Instance.new("TextLabel")
    statPointLabel.Size             = UDim2.new(1, -16, 0, 18)
    statPointLabel.Position         = UDim2.new(0, 8, 0, 36)
    statPointLabel.BackgroundTransparency = 1
    statPointLabel.Text             = "Points Available: 0"
    statPointLabel.TextColor3       = Color3.fromRGB(100, 220, 100)
    statPointLabel.Font             = Enum.Font.Gotham
    statPointLabel.TextSize         = 13
    statPointLabel.Parent           = panel

    -- Stat rows
    for i, statInfo in ipairs(STATS_LIST) do
        local yOffset = 60 + (i - 1) * 34

        local rowFrame = Instance.new("Frame")
        rowFrame.Size             = UDim2.new(1, -16, 0, 28)
        rowFrame.Position         = UDim2.new(0, 8, 0, yOffset)
        rowFrame.BackgroundTransparency = 1
        rowFrame.Parent           = panel

        local iconLabel = Instance.new("TextLabel")
        iconLabel.Size             = UDim2.new(0, 24, 1, 0)
        iconLabel.BackgroundTransparency = 1
        iconLabel.Text             = statInfo.icon
        iconLabel.Font             = Enum.Font.Gotham
        iconLabel.TextSize         = 16
        iconLabel.Parent           = rowFrame

        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size             = UDim2.new(0, 100, 1, 0)
        nameLabel.Position         = UDim2.new(0, 26, 0, 0)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text             = statInfo.label
        nameLabel.TextColor3       = Color3.fromRGB(200, 200, 200)
        nameLabel.Font             = Enum.Font.Gotham
        nameLabel.TextSize         = 13
        nameLabel.TextXAlignment   = Enum.TextXAlignment.Left
        nameLabel.Parent           = rowFrame

        local valueLabel = Instance.new("TextLabel")
        valueLabel.Size             = UDim2.new(0, 50, 1, 0)
        valueLabel.Position         = UDim2.new(0, 130, 0, 0)
        valueLabel.BackgroundTransparency = 1
        valueLabel.Text             = "0"
        valueLabel.TextColor3       = Color3.new(1, 1, 1)
        valueLabel.Font             = Enum.Font.GothamBold
        valueLabel.TextSize         = 14
        valueLabel.Parent           = rowFrame

        -- + button to allocate stat point
        local btn = Instance.new("TextButton")
        btn.Size             = UDim2.new(0, 26, 0, 22)
        btn.Position         = UDim2.new(1, -28, 0.5, -11)
        btn.BackgroundColor3 = Color3.fromRGB(50, 120, 220)
        btn.BorderSizePixel  = 0
        btn.Text             = "+"
        btn.TextColor3       = Color3.new(1, 1, 1)
        btn.Font             = Enum.Font.GothamBold
        btn.TextSize         = 14
        btn.Parent           = rowFrame
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)

        local key = statInfo.key
        btn.Activated:Connect(function()
            if (cachedData.statPoints or 0) > 0 then
                -- TODO: Fire a RemoteEvent to server to allocate stat
                -- Remotes:FindFirstChild("AllocateStat"):FireServer(key)
            end
        end)

        statLabels[key] = valueLabel
    end

    -- Close button
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size             = UDim2.new(0, 28, 0, 28)
    closeBtn.Position         = UDim2.new(1, -36, 0, 6)
    closeBtn.BackgroundTransparency = 1
    closeBtn.Text             = "✕"
    closeBtn.TextColor3       = Color3.fromRGB(180, 80, 80)
    closeBtn.Font             = Enum.Font.GothamBold
    closeBtn.TextSize         = 18
    closeBtn.Parent           = panel
    closeBtn.Activated:Connect(function() StatsUI.hide() end)
end

function StatsUI.refresh(data)
    if not data then return end
    cachedData = data
    local stats = data.stats or {}
    for key, label in pairs(statLabels) do
        label.Text = tostring(math.floor(stats[key] or 0))
    end
    if statPointLabel then
        statPointLabel.Text = "Points Available: " .. (data.statPoints or 0)
    end
end

function StatsUI.show() gui.Enabled = true end
function StatsUI.hide() gui.Enabled = false end

return StatsUI
