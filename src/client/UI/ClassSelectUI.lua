-- ClassSelectUI.lua
-- Full-screen class selection screen shown to new players.

local TweenService     = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RemoteConfig     = require(ReplicatedStorage.Shared.Modules.RemoteConfig)
local ClassDefinitions = require(ReplicatedStorage.Shared.Modules.ClassDefinitions)

local ClassSelectUI = {}
local gui, mainFrame
local Remotes

local CARD_WIDTH  = 160
local CARD_HEIGHT = 200
local CARD_PAD    = 12

-- Color theme per difficulty
local difficultyColors = {
    Beginner     = Color3.fromRGB(50, 180, 80),
    Intermediate = Color3.fromRGB(220, 160, 0),
    Advanced     = Color3.fromRGB(200, 50, 50),
}

local function makeClassCard(parent, className, classDef, xOffset, onSelect)
    local card = Instance.new("Frame")
    card.Size             = UDim2.new(0, CARD_WIDTH, 0, CARD_HEIGHT)
    card.Position         = UDim2.new(0, xOffset, 0.5, -CARD_HEIGHT / 2)
    card.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    card.BorderSizePixel  = 0
    card.Parent           = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent       = card

    -- Aura color strip at top
    local strip = Instance.new("Frame")
    strip.Size             = UDim2.new(1, 0, 0, 6)
    strip.BackgroundColor3 = classDef.auraColor or Color3.new(1, 1, 1)
    strip.BorderSizePixel  = 0
    strip.Parent           = card
    Instance.new("UICorner", strip).CornerRadius = UDim.new(0, 10)

    -- Class name
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size             = UDim2.new(1, -10, 0, 30)
    nameLabel.Position         = UDim2.new(0, 5, 0, 12)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text             = classDef.displayName
    nameLabel.TextColor3       = Color3.new(1, 1, 1)
    nameLabel.Font             = Enum.Font.GothamBold
    nameLabel.TextScaled       = true
    nameLabel.Parent           = card

    -- Element
    local elementLabel = Instance.new("TextLabel")
    elementLabel.Size             = UDim2.new(1, -10, 0, 20)
    elementLabel.Position         = UDim2.new(0, 5, 0, 44)
    elementLabel.BackgroundTransparency = 1
    elementLabel.Text             = "⚡ " .. (classDef.element or "")
    elementLabel.TextColor3       = classDef.auraColor or Color3.new(1, 1, 1)
    elementLabel.Font             = Enum.Font.Gotham
    elementLabel.TextScaled       = true
    elementLabel.Parent           = card

    -- Description
    local descLabel = Instance.new("TextLabel")
    descLabel.Size             = UDim2.new(1, -10, 0, 60)
    descLabel.Position         = UDim2.new(0, 5, 0, 68)
    descLabel.BackgroundTransparency = 1
    descLabel.Text             = classDef.description
    descLabel.TextColor3       = Color3.fromRGB(180, 180, 180)
    descLabel.Font             = Enum.Font.Gotham
    descLabel.TextSize         = 11
    descLabel.TextWrapped      = true
    descLabel.TextXAlignment   = Enum.TextXAlignment.Left
    descLabel.Parent           = card

    -- Difficulty badge
    local diffLabel = Instance.new("TextLabel")
    diffLabel.Size             = UDim2.new(0, 90, 0, 20)
    diffLabel.Position         = UDim2.new(0, 5, 0, 132)
    diffLabel.BackgroundColor3 = difficultyColors[classDef.difficulty] or Color3.fromRGB(100, 100, 100)
    diffLabel.BackgroundTransparency = 0.2
    diffLabel.BorderSizePixel  = 0
    diffLabel.Text             = classDef.difficulty or ""
    diffLabel.TextColor3       = Color3.new(1, 1, 1)
    diffLabel.Font             = Enum.Font.GothamBold
    diffLabel.TextSize         = 10
    diffLabel.Parent           = card
    Instance.new("UICorner", diffLabel).CornerRadius = UDim.new(0, 4)

    -- Select button
    local btn = Instance.new("TextButton")
    btn.Size             = UDim2.new(1, -16, 0, 30)
    btn.Position         = UDim2.new(0, 8, 1, -38)
    btn.BackgroundColor3 = classDef.auraColor or Color3.fromRGB(60, 120, 220)
    btn.BorderSizePixel  = 0
    btn.Text             = "Choose"
    btn.TextColor3       = Color3.new(1, 1, 1)
    btn.Font             = Enum.Font.GothamBold
    btn.TextSize         = 14
    btn.Parent           = card
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    btn.Activated:Connect(function()
        onSelect(className)
    end)

    -- Hover effect
    card.MouseEnter:Connect(function()
        TweenService:Create(card, TweenInfo.new(0.15), {
            Size = UDim2.new(0, CARD_WIDTH + 8, 0, CARD_HEIGHT + 8),
        }):Play()
    end)
    card.MouseLeave:Connect(function()
        TweenService:Create(card, TweenInfo.new(0.15), {
            Size = UDim2.new(0, CARD_WIDTH, 0, CARD_HEIGHT),
        }):Play()
    end)

    return card
end

function ClassSelectUI.init(playerGui, remotesFolder)
    Remotes = remotesFolder

    gui      = Instance.new("ScreenGui")
    gui.Name = "ClassSelectGui"
    gui.ResetOnSpawn = false
    gui.Enabled = false
    gui.Parent  = playerGui

    -- Dark overlay
    local overlay = Instance.new("Frame")
    overlay.Size             = UDim2.new(1, 0, 1, 0)
    overlay.BackgroundColor3 = Color3.new(0, 0, 0)
    overlay.BackgroundTransparency = 0.3
    overlay.BorderSizePixel  = 0
    overlay.Parent           = gui

    -- Title
    local title = Instance.new("TextLabel")
    title.Size             = UDim2.new(1, 0, 0, 60)
    title.Position         = UDim2.new(0, 0, 0, 20)
    title.BackgroundTransparency = 1
    title.Text             = "Choose Your Path"
    title.TextColor3       = Color3.fromRGB(255, 215, 0)
    title.Font             = Enum.Font.GothamBold
    title.TextSize         = 36
    title.Parent           = gui

    local subtitle = Instance.new("TextLabel")
    subtitle.Size             = UDim2.new(1, 0, 0, 24)
    subtitle.Position         = UDim2.new(0, 0, 0, 70)
    subtitle.BackgroundTransparency = 1
    subtitle.Text             = "Your class defines your destiny"
    subtitle.TextColor3       = Color3.fromRGB(180, 180, 180)
    subtitle.Font             = Enum.Font.Gotham
    subtitle.TextSize         = 16
    subtitle.Parent           = gui

    -- Scrolling card row
    local scrollFrame = Instance.new("ScrollingFrame")
    scrollFrame.Size             = UDim2.new(1, -40, 0, CARD_HEIGHT + 40)
    scrollFrame.Position         = UDim2.new(0, 20, 0.5, -CARD_HEIGHT / 2)
    scrollFrame.BackgroundTransparency = 1
    scrollFrame.BorderSizePixel  = 0
    scrollFrame.ScrollBarThickness = 6
    scrollFrame.ScrollingDirection = Enum.ScrollingDirection.X
    scrollFrame.Parent           = gui

    local classNames = ClassDefinitions.allNames()
    local totalWidth = #classNames * (CARD_WIDTH + CARD_PAD) - CARD_PAD
    scrollFrame.CanvasSize = UDim2.new(0, totalWidth, 0, 0)

    local SelectClass = Remotes:FindFirstChild(RemoteConfig.Events.SelectClass)

    for i, className in ipairs(classNames) do
        local classDef = ClassDefinitions.get(className)
        local xOffset  = (i - 1) * (CARD_WIDTH + CARD_PAD)
        makeClassCard(scrollFrame, className, classDef, xOffset, function(chosen)
            SelectClass:FireServer(chosen)
            ClassSelectUI.hide()
        end)
    end

    mainFrame = gui
end

function ClassSelectUI.show()
    gui.Enabled = true
end

function ClassSelectUI.hide()
    gui.Enabled = false
end

return ClassSelectUI
