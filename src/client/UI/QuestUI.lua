-- QuestUI.lua
-- Side-panel showing active quests, objectives, and rewards.

local TweenService     = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RemoteConfig     = require(ReplicatedStorage.Shared.Modules.RemoteConfig)
local QuestDefinitions = require(ReplicatedStorage.Shared.Modules.QuestDefinitions)

local QuestUI = {}

local gui, panel
local questRows = {} -- { [questId] = { frame, objectives = {} } }
local Remotes

function QuestUI.init(playerGui, remotesFolder)
    Remotes = remotesFolder

    gui      = Instance.new("ScreenGui")
    gui.Name = "QuestUI"
    gui.ResetOnSpawn = false
    gui.Enabled = false
    gui.Parent  = playerGui

    panel = Instance.new("Frame")
    panel.Size             = UDim2.new(0, 280, 0.6, 0)
    panel.Position         = UDim2.new(1, -290, 0.2, 0)
    panel.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    panel.BackgroundTransparency = 0.1
    panel.BorderSizePixel  = 0
    panel.Parent           = gui

    Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 10)

    local title = Instance.new("TextLabel")
    title.Size             = UDim2.new(1, -16, 0, 36)
    title.Position         = UDim2.new(0, 8, 0, 6)
    title.BackgroundTransparency = 1
    title.Text             = "Quests"
    title.TextColor3       = Color3.fromRGB(255, 215, 0)
    title.Font             = Enum.Font.GothamBold
    title.TextSize         = 20
    title.Parent           = panel

    local scrollFrame = Instance.new("ScrollingFrame")
    scrollFrame.Size             = UDim2.new(1, -12, 1, -50)
    scrollFrame.Position         = UDim2.new(0, 6, 0, 46)
    scrollFrame.BackgroundTransparency = 1
    scrollFrame.BorderSizePixel  = 0
    scrollFrame.ScrollBarThickness = 4
    scrollFrame.Parent           = panel

    local layout = Instance.new("UIListLayout")
    layout.Padding          = UDim.new(0, 8)
    layout.SortOrder        = Enum.SortOrder.LayoutOrder
    layout.Parent           = scrollFrame

    QuestUI._scroll = scrollFrame
end

local function getOrCreateQuestRow(questId)
    if questRows[questId] then return questRows[questId] end

    local questDef = QuestDefinitions.get(questId)
    if not questDef then return nil end

    local scroll = QuestUI._scroll

    local row = Instance.new("Frame")
    row.Size             = UDim2.new(1, -8, 0, 80)
    row.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    row.BorderSizePixel  = 0
    row.LayoutOrder      = 0
    row.Parent           = scroll
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

    local categoryColors = {
        Main  = Color3.fromRGB(255, 215, 0),
        Side  = Color3.fromRGB(100, 200, 255),
        Class = Color3.fromRGB(160, 60, 220),
    }
    local strip = Instance.new("Frame")
    strip.Size             = UDim2.new(0, 4, 1, 0)
    strip.BackgroundColor3 = categoryColors[questDef.category] or Color3.new(1, 1, 1)
    strip.BorderSizePixel  = 0
    strip.Parent           = row
    Instance.new("UICorner", strip).CornerRadius = UDim.new(0, 4)

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size             = UDim2.new(1, -14, 0, 20)
    nameLabel.Position         = UDim2.new(0, 10, 0, 4)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text             = questDef.displayName
    nameLabel.TextColor3       = Color3.new(1, 1, 1)
    nameLabel.Font             = Enum.Font.GothamBold
    nameLabel.TextSize         = 13
    nameLabel.TextXAlignment   = Enum.TextXAlignment.Left
    nameLabel.Parent           = row

    local objContainer = Instance.new("Frame")
    objContainer.Size             = UDim2.new(1, -14, 1, -26)
    objContainer.Position         = UDim2.new(0, 10, 0, 26)
    objContainer.BackgroundTransparency = 1
    objContainer.Parent           = row

    local objLayout = Instance.new("UIListLayout")
    objLayout.Padding   = UDim.new(0, 2)
    objLayout.Parent    = objContainer

    -- Build objective labels
    local objLabels = {}
    for i, obj in ipairs(questDef.objectives) do
        local label = Instance.new("TextLabel")
        label.Size             = UDim2.new(1, 0, 0, 14)
        label.BackgroundTransparency = 1
        label.Text             = "○ " .. obj.description .. " (0/" .. obj.count .. ")"
        label.TextColor3       = Color3.fromRGB(150, 150, 150)
        label.Font             = Enum.Font.Gotham
        label.TextSize         = 11
        label.TextXAlignment   = Enum.TextXAlignment.Left
        label.Parent           = objContainer
        objLabels[i]           = { label = label, obj = obj }
    end

    questRows[questId] = {
        frame      = row,
        objLabels  = objLabels,
        questDef   = questDef,
    }
    return questRows[questId]
end

function QuestUI.updateProgress(questId, objectives)
    local row = getOrCreateQuestRow(questId)
    if not row then return end

    for i, entry in ipairs(row.objLabels) do
        local prog = objectives[i] or 0
        local done = prog >= entry.obj.count
        entry.label.Text       = (done and "✓ " or "○ ") .. entry.obj.description .. " (" .. prog .. "/" .. entry.obj.count .. ")"
        entry.label.TextColor3 = done and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(150, 150, 150)
    end
end

function QuestUI.onCompleted(questId)
    local row = questRows[questId]
    if not row then return end
    -- Flash green then remove
    TweenService:Create(row.frame, TweenInfo.new(0.4), {
        BackgroundColor3 = Color3.fromRGB(30, 80, 30)
    }):Play()
    task.delay(1.5, function()
        row.frame:Destroy()
        questRows[questId] = nil
    end)
end

function QuestUI.show()
    gui.Enabled = true
end

function QuestUI.hide()
    gui.Enabled = false
end

return QuestUI
