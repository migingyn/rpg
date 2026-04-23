-- GamepassUI.lua
-- Gamepass shop and Lucky Block panel. Uses Roblox MarketplaceService.
-- All purchases go through official Roblox prompts — no custom payment flows.

local MarketplaceService = game:GetService("MarketplaceService")
local Players            = game:GetService("Players")
local TweenService       = game:GetService("TweenService")
local ReplicatedStorage  = game:GetService("ReplicatedStorage")

local Constants    = require(ReplicatedStorage.Shared.Modules.Constants)
local RemoteConfig = require(ReplicatedStorage.Shared.Modules.RemoteConfig)

local GamepassUI = {}

local gui, panel
local Remotes
local player = Players.LocalPlayer

-- Lucky Block reward pool (placeholder items)
local LUCKY_BLOCK_REWARDS = {
    { name = "IronSword",          weight = 30, rarity = "Common" },
    { name = "WoodStaff",          weight = 25, rarity = "Common" },
    { name = "Spear",              weight = 15, rarity = "Uncommon" },
    { name = "FoxFangs",           weight = 10, rarity = "Rare" },
    { name = "TitanMaul",          weight = 5,  rarity = "Epic" },
    { name = "ExcaliburFragment",  weight = 1,  rarity = "Legendary" },
    { name = "Gold_50",            weight = 14, rarity = "Common" },
}

local GAMEPASS_ITEMS = {
    {
        name        = "Brainrot Skin Pack",
        description = "Unlock exclusive cosmetic skin styles for your character.",
        id          = Constants.GAMEPASS_IDS.BrainrotSkins,
        icon        = "🎭",
    },
    {
        name        = "Lucky Block Access",
        description = "Unlock the ability to pull Lucky Blocks for random rare items.",
        id          = Constants.GAMEPASS_IDS.LuckyBlockAccess,
        icon        = "🎰",
    },
}

local function promptGamepass(passId)
    if passId == 0 then
        -- Gamepass not configured yet — show placeholder
        GamepassUI.showNotice("This gamepass is not yet configured.")
        return
    end
    MarketplaceService:PromptGamePassPurchase(player, passId)
end

local function promptLuckyBlock()
    local productId = Constants.DEVPRODUCT_IDS.LuckyBlock_Single
    if productId == 0 then
        GamepassUI.showNotice("Lucky Block purchases are not yet configured.")
        return
    end
    MarketplaceService:PromptProductPurchase(player, productId)
end

function GamepassUI.init(playerGui, remotesFolder)
    Remotes = remotesFolder

    gui      = Instance.new("ScreenGui")
    gui.Name = "GamepassUI"
    gui.ResetOnSpawn = false
    gui.Enabled = false
    gui.Parent  = playerGui

    panel = Instance.new("Frame")
    panel.Size             = UDim2.new(0, 340, 0, 440)
    panel.Position         = UDim2.new(0.5, -170, 0.5, -220)
    panel.BackgroundColor3 = Color3.fromRGB(12, 12, 20)
    panel.BackgroundTransparency = 0.05
    panel.BorderSizePixel  = 0
    panel.Parent           = gui
    Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 10)

    local title = Instance.new("TextLabel")
    title.Size             = UDim2.new(1, -16, 0, 32)
    title.Position         = UDim2.new(0, 8, 0, 6)
    title.BackgroundTransparency = 1
    title.Text             = "Shop"
    title.TextColor3       = Color3.fromRGB(255, 215, 0)
    title.Font             = Enum.Font.GothamBold
    title.TextSize         = 20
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
    closeBtn.Activated:Connect(function() GamepassUI.hide() end)

    -- Gamepass section
    local gpTitle = Instance.new("TextLabel")
    gpTitle.Size             = UDim2.new(1, -16, 0, 22)
    gpTitle.Position         = UDim2.new(0, 8, 0, 44)
    gpTitle.BackgroundTransparency = 1
    gpTitle.Text             = "Gamepasses"
    gpTitle.TextColor3       = Color3.fromRGB(200, 200, 200)
    gpTitle.Font             = Enum.Font.GothamBold
    gpTitle.TextSize         = 14
    gpTitle.Parent           = panel

    for i, gp in ipairs(GAMEPASS_ITEMS) do
        local yPos = 70 + (i - 1) * 80
        local card = Instance.new("Frame")
        card.Size             = UDim2.new(1, -16, 0, 70)
        card.Position         = UDim2.new(0, 8, 0, yPos)
        card.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
        card.BorderSizePixel  = 0
        card.Parent           = panel
        Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)

        local iconLabel = Instance.new("TextLabel")
        iconLabel.Size             = UDim2.new(0, 44, 0.8, 0)
        iconLabel.Position         = UDim2.new(0, 8, 0.1, 0)
        iconLabel.BackgroundTransparency = 1
        iconLabel.Text             = gp.icon
        iconLabel.Font             = Enum.Font.Gotham
        iconLabel.TextSize         = 28
        iconLabel.Parent           = card

        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size             = UDim2.new(0.55, 0, 0.45, 0)
        nameLabel.Position         = UDim2.new(0, 56, 0, 6)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text             = gp.name
        nameLabel.TextColor3       = Color3.new(1, 1, 1)
        nameLabel.Font             = Enum.Font.GothamBold
        nameLabel.TextSize         = 13
        nameLabel.TextXAlignment   = Enum.TextXAlignment.Left
        nameLabel.Parent           = card

        local descLabel = Instance.new("TextLabel")
        descLabel.Size             = UDim2.new(0.6, 0, 0.45, 0)
        descLabel.Position         = UDim2.new(0, 56, 0.5, 0)
        descLabel.BackgroundTransparency = 1
        descLabel.Text             = gp.description
        descLabel.TextColor3       = Color3.fromRGB(140, 140, 140)
        descLabel.Font             = Enum.Font.Gotham
        descLabel.TextSize         = 10
        descLabel.TextWrapped      = true
        descLabel.TextXAlignment   = Enum.TextXAlignment.Left
        descLabel.Parent           = card

        local buyBtn = Instance.new("TextButton")
        buyBtn.Size             = UDim2.new(0, 70, 0, 28)
        buyBtn.Position         = UDim2.new(1, -80, 0.5, -14)
        buyBtn.BackgroundColor3 = Color3.fromRGB(50, 160, 80)
        buyBtn.BorderSizePixel  = 0
        buyBtn.Text             = "Buy"
        buyBtn.TextColor3       = Color3.new(1, 1, 1)
        buyBtn.Font             = Enum.Font.GothamBold
        buyBtn.TextSize         = 13
        buyBtn.Parent           = card
        Instance.new("UICorner", buyBtn).CornerRadius = UDim.new(0, 6)

        local passId = gp.id
        buyBtn.Activated:Connect(function()
            promptGamepass(passId)
        end)
    end

    -- Lucky Block section
    local lbY = 70 + #GAMEPASS_ITEMS * 80 + 16

    local lbTitle = Instance.new("TextLabel")
    lbTitle.Size             = UDim2.new(1, -16, 0, 22)
    lbTitle.Position         = UDim2.new(0, 8, 0, lbY)
    lbTitle.BackgroundTransparency = 1
    lbTitle.Text             = "Lucky Blocks"
    lbTitle.TextColor3       = Color3.fromRGB(200, 200, 200)
    lbTitle.Font             = Enum.Font.GothamBold
    lbTitle.TextSize         = 14
    lbTitle.Parent           = panel

    local lbCard = Instance.new("Frame")
    lbCard.Size             = UDim2.new(1, -16, 0, 90)
    lbCard.Position         = UDim2.new(0, 8, 0, lbY + 26)
    lbCard.BackgroundColor3 = Color3.fromRGB(40, 30, 0)
    lbCard.BorderSizePixel  = 0
    lbCard.Parent           = panel
    Instance.new("UICorner", lbCard).CornerRadius = UDim.new(0, 8)

    local lbDesc = Instance.new("TextLabel")
    lbDesc.Size             = UDim2.new(0.7, 0, 1, -16)
    lbDesc.Position         = UDim2.new(0, 10, 0, 8)
    lbDesc.BackgroundTransparency = 1
    lbDesc.Text             = "🎁 Pull a Lucky Block for a random item — from Common to Legendary!\n(Requires Lucky Block Access gamepass)"
    lbDesc.TextColor3       = Color3.fromRGB(220, 180, 80)
    lbDesc.Font             = Enum.Font.Gotham
    lbDesc.TextSize         = 11
    lbDesc.TextWrapped      = true
    lbDesc.TextXAlignment   = Enum.TextXAlignment.Left
    lbDesc.Parent           = lbCard

    local pullBtn = Instance.new("TextButton")
    pullBtn.Size             = UDim2.new(0, 80, 0, 36)
    pullBtn.Position         = UDim2.new(1, -90, 0.5, -18)
    pullBtn.BackgroundColor3 = Color3.fromRGB(200, 140, 0)
    pullBtn.BorderSizePixel  = 0
    pullBtn.Text             = "Pull!"
    pullBtn.TextColor3       = Color3.new(1, 1, 1)
    pullBtn.Font             = Enum.Font.GothamBold
    pullBtn.TextSize         = 16
    pullBtn.Parent           = lbCard
    Instance.new("UICorner", pullBtn).CornerRadius = UDim.new(0, 8)

    pullBtn.Activated:Connect(function()
        promptLuckyBlock()
    end)
end

-- Show the result of a Lucky Block pull
function GamepassUI.showLuckyBlockResult(result)
    if not result then return end

    local rarityColors = {
        Common    = Color3.fromRGB(180, 180, 180),
        Uncommon  = Color3.fromRGB(50, 200, 50),
        Rare      = Color3.fromRGB(50, 100, 255),
        Epic      = Color3.fromRGB(160, 0, 240),
        Legendary = Color3.fromRGB(255, 165, 0),
    }

    local popup = Instance.new("Frame")
    popup.Size             = UDim2.new(0, 240, 0, 120)
    popup.Position         = UDim2.new(0.5, -120, 0.3, 0)
    popup.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
    popup.BorderSizePixel  = 0
    popup.ZIndex           = 10
    popup.Parent           = gui
    Instance.new("UICorner", popup).CornerRadius = UDim.new(0, 12)

    local rColor = rarityColors[result.rarity] or Color3.new(1, 1, 1)

    local stroke = Instance.new("UIStroke")
    stroke.Color     = rColor
    stroke.Thickness = 2
    stroke.Parent    = popup

    local rarityLabel = Instance.new("TextLabel")
    rarityLabel.Size             = UDim2.new(1, -16, 0, 24)
    rarityLabel.Position         = UDim2.new(0, 8, 0, 10)
    rarityLabel.BackgroundTransparency = 1
    rarityLabel.Text             = (result.rarity or "") .. "!"
    rarityLabel.TextColor3       = rColor
    rarityLabel.Font             = Enum.Font.GothamBold
    rarityLabel.TextSize         = 18
    rarityLabel.Parent           = popup

    local itemLabel = Instance.new("TextLabel")
    itemLabel.Size             = UDim2.new(1, -16, 0, 30)
    itemLabel.Position         = UDim2.new(0, 8, 0, 38)
    itemLabel.BackgroundTransparency = 1
    itemLabel.Text             = result.name or "Unknown Item"
    itemLabel.TextColor3       = Color3.new(1, 1, 1)
    itemLabel.Font             = Enum.Font.GothamBold
    itemLabel.TextSize         = 16
    itemLabel.Parent           = popup

    -- Auto-dismiss after 4 seconds
    task.delay(4, function()
        TweenService:Create(popup, TweenInfo.new(0.3), {
            BackgroundTransparency = 1,
        }):Play()
        task.delay(0.3, function() popup:Destroy() end)
    end)
end

function GamepassUI.showNotice(msg)
    -- Reuse UIController notification if available, else print
    print("[GamepassUI] Notice:", msg)
end

function GamepassUI.show() gui.Enabled = true end
function GamepassUI.hide() gui.Enabled = false end

return GamepassUI
