-- HUD.lua
-- Main heads-up display: health bar, mana bar, stamina bar, level/XP, class badge.

local TweenService = game:GetService("TweenService")
local Constants    = require(game.ReplicatedStorage.Shared.Modules.Constants)
local Utilities    = require(game.ReplicatedStorage.Shared.Modules.Utilities)

local HUD = {}

local hudGui, healthBar, manaBar, staminaBar
local levelLabel, xpBar, classLabel
local playerGui

local function makeBar(parent, yPos, color, label)
    local frame = Instance.new("Frame")
    frame.Size              = UDim2.new(0, 200, 0, 16)
    frame.Position          = UDim2.new(0, 12, 0, yPos)
    frame.BackgroundColor3  = Color3.fromRGB(30, 30, 30)
    frame.BorderSizePixel   = 0
    frame.Name              = label .. "BG"
    frame.Parent            = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 4)
    corner.Parent       = frame

    local fill = Instance.new("Frame")
    fill.Size             = UDim2.new(1, 0, 1, 0)
    fill.BackgroundColor3 = color
    fill.BorderSizePixel  = 0
    fill.Name             = "Fill"
    fill.Parent           = frame

    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(0, 4)
    fillCorner.Parent       = fill

    local text = Instance.new("TextLabel")
    text.Size                  = UDim2.new(1, 0, 1, 0)
    text.BackgroundTransparency = 1
    text.Text                  = label
    text.TextColor3            = Color3.new(1, 1, 1)
    text.TextScaled            = true
    text.Font                  = Enum.Font.Gotham
    text.Parent                = frame

    return fill
end

function HUD.init(gui, _remotes)
    playerGui = gui

    hudGui        = Instance.new("ScreenGui")
    hudGui.Name   = "HUD"
    hudGui.ResetOnSpawn = false
    hudGui.Parent = playerGui

    local container = Instance.new("Frame")
    container.Size              = UDim2.new(0, 224, 0, 110)
    container.Position          = UDim2.new(0, 10, 1, -120)
    container.BackgroundColor3  = Color3.fromRGB(15, 15, 15)
    container.BackgroundTransparency = 0.3
    container.BorderSizePixel   = 0
    container.Parent            = hudGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent       = container

    healthBar  = makeBar(container, 8,  Color3.fromRGB(200, 50, 50),  "HP")
    manaBar    = makeBar(container, 32, Color3.fromRGB(50, 100, 220),  "MP")
    staminaBar = makeBar(container, 56, Color3.fromRGB(50, 180, 80),   "SP")

    -- Level & XP row
    levelLabel = Instance.new("TextLabel")
    levelLabel.Size             = UDim2.new(0, 60, 0, 18)
    levelLabel.Position         = UDim2.new(0, 12, 0, 80)
    levelLabel.BackgroundTransparency = 1
    levelLabel.Text             = "Lv. 1"
    levelLabel.TextColor3       = Color3.fromRGB(255, 215, 0)
    levelLabel.Font             = Enum.Font.GothamBold
    levelLabel.TextScaled       = true
    levelLabel.Parent           = container

    xpBar = makeBar(container, 82, Color3.fromRGB(180, 120, 0), "XP")
    xpBar.Parent.Size = UDim2.new(0, 130, 0, 14)
    xpBar.Parent.Position = UDim2.new(0, 80, 0, 83)

    -- Class badge (top-left corner of screen)
    classLabel = Instance.new("TextLabel")
    classLabel.Size             = UDim2.new(0, 140, 0, 28)
    classLabel.Position         = UDim2.new(0, 10, 0, 10)
    classLabel.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    classLabel.BackgroundTransparency = 0.2
    classLabel.BorderSizePixel  = 0
    classLabel.Text             = "No Class"
    classLabel.TextColor3       = Color3.fromRGB(255, 215, 0)
    classLabel.Font             = Enum.Font.GothamBold
    classLabel.TextScaled       = true
    classLabel.Parent           = hudGui

    local classCorner = Instance.new("UICorner")
    classCorner.CornerRadius = UDim.new(0, 6)
    classCorner.Parent       = classLabel
end

local function setBarFill(fill, ratio)
    ratio = math.clamp(ratio, 0, 1)
    TweenService:Create(fill, TweenInfo.new(0.2), {
        Size = UDim2.new(ratio, 0, 1, 0)
    }):Play()
end

function HUD.update(data)
    if not hudGui then return end
    local stats = data.stats

    local classDef = data.class and require(game.ReplicatedStorage.Shared.Modules.ClassDefinitions).get(data.class)
    local maxHP    = classDef and classDef.baseStats.health or 100
    local maxMP    = classDef and classDef.baseStats.mana or 100
    local maxSP    = classDef and classDef.baseStats.stamina or 100

    setBarFill(healthBar,  stats.health  / maxHP)
    setBarFill(manaBar,    stats.mana    / maxMP)
    setBarFill(staminaBar, stats.stamina / maxSP)

    levelLabel.Text = "Lv. " .. data.level

    local xpNeeded = Utilities.xpForLevel(data.level, Constants.XP_BASE, Constants.XP_EXPONENT)
    setBarFill(xpBar, xpNeeded > 0 and data.xp / xpNeeded or 0)
end

function HUD.setClass(className, _classDef)
    if classLabel then
        classLabel.Text = className
    end
end

function HUD.flashLevelUp(newLevel)
    if not levelLabel then return end
    levelLabel.Text = "Lv. " .. newLevel
    -- Brief white flash
    TweenService:Create(levelLabel, TweenInfo.new(0.1), {
        TextColor3 = Color3.new(1, 1, 1)
    }):Play()
    task.delay(0.3, function()
        TweenService:Create(levelLabel, TweenInfo.new(0.3), {
            TextColor3 = Color3.fromRGB(255, 215, 0)
        }):Play()
    end)
end

return HUD
