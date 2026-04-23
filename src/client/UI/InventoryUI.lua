-- InventoryUI.lua
-- Grid-based inventory panel. Click an item to equip/use.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RemoteConfig     = require(ReplicatedStorage.Shared.Modules.RemoteConfig)
local WeaponDefinitions = require(ReplicatedStorage.Shared.Modules.WeaponDefinitions)

local InventoryUI = {}

local gui, itemGrid
local Remotes
local GRID_COLS = 5
local CELL_SIZE = 52

function InventoryUI.init(playerGui, remotesFolder)
    Remotes = remotesFolder

    gui      = Instance.new("ScreenGui")
    gui.Name = "InventoryUI"
    gui.ResetOnSpawn = false
    gui.Enabled = false
    gui.Parent  = playerGui

    local panel = Instance.new("Frame")
    panel.Size             = UDim2.new(0, 290, 0, 360)
    panel.Position         = UDim2.new(0.5, -145, 0.5, -180)
    panel.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    panel.BackgroundTransparency = 0.05
    panel.BorderSizePixel  = 0
    panel.Parent           = gui
    Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 10)

    local title = Instance.new("TextLabel")
    title.Size             = UDim2.new(1, -16, 0, 32)
    title.Position         = UDim2.new(0, 8, 0, 6)
    title.BackgroundTransparency = 1
    title.Text             = "Inventory"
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
    closeBtn.Activated:Connect(function() InventoryUI.hide() end)

    local scroll = Instance.new("ScrollingFrame")
    scroll.Size             = UDim2.new(1, -12, 1, -50)
    scroll.Position         = UDim2.new(0, 6, 0, 46)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel  = 0
    scroll.ScrollBarThickness = 4
    scroll.Parent           = panel

    local grid = Instance.new("UIGridLayout")
    grid.CellSize    = UDim2.new(0, CELL_SIZE, 0, CELL_SIZE)
    grid.CellPadding = UDim2.new(0, 6, 0, 6)
    grid.Parent      = scroll

    itemGrid = scroll
    InventoryUI._panel = panel
end

local function rarityColor(weaponDef)
    if not weaponDef then return Color3.fromRGB(60, 60, 70) end
    return WeaponDefinitions.RarityColors[weaponDef.rarity] or Color3.fromRGB(60, 60, 70)
end

function InventoryUI.refresh(inventory, equippedWeapon)
    if not itemGrid then return end

    -- Clear existing cells
    for _, child in ipairs(itemGrid:GetChildren()) do
        if not child:IsA("UIGridLayout") then
            child:Destroy()
        end
    end

    local EquipItem = Remotes:FindFirstChild(RemoteConfig.Events.EquipItem)

    for itemName, count in pairs(inventory or {}) do
        if count > 0 then
            local weaponDef = WeaponDefinitions.get(itemName)

            local cell = Instance.new("Frame")
            cell.Size             = UDim2.new(0, CELL_SIZE, 0, CELL_SIZE)
            cell.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
            cell.BorderSizePixel  = 0
            cell.Parent           = itemGrid
            Instance.new("UICorner", cell).CornerRadius = UDim.new(0, 6)

            -- Rarity border
            local borderColor = rarityColor(weaponDef)
            local stroke = Instance.new("UIStroke")
            stroke.Color     = borderColor
            stroke.Thickness = equippedWeapon == itemName and 2 or 0
            stroke.Parent    = cell

            -- Item name (abbreviated)
            local label = Instance.new("TextLabel")
            label.Size             = UDim2.new(1, -4, 0.7, 0)
            label.Position         = UDim2.new(0, 2, 0, 4)
            label.BackgroundTransparency = 1
            label.Text             = weaponDef and weaponDef.displayName or itemName
            label.TextColor3       = Color3.new(1, 1, 1)
            label.Font             = Enum.Font.Gotham
            label.TextSize         = 9
            label.TextWrapped      = true
            label.Parent           = cell

            -- Count badge
            local countLabel = Instance.new("TextLabel")
            countLabel.Size             = UDim2.new(0, 20, 0, 16)
            countLabel.Position         = UDim2.new(1, -22, 1, -18)
            countLabel.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
            countLabel.BackgroundTransparency = 0.2
            countLabel.BorderSizePixel  = 0
            countLabel.Text             = "x" .. count
            countLabel.TextColor3       = Color3.fromRGB(180, 180, 180)
            countLabel.Font             = Enum.Font.Gotham
            countLabel.TextSize         = 9
            countLabel.Parent           = cell
            Instance.new("UICorner", countLabel).CornerRadius = UDim.new(0, 3)

            -- Click to equip if it's a weapon
            if weaponDef then
                local btn = Instance.new("TextButton")
                btn.Size             = UDim2.new(1, 0, 1, 0)
                btn.BackgroundTransparency = 1
                btn.Text             = ""
                btn.Parent           = cell
                btn.Activated:Connect(function()
                    if EquipItem then
                        EquipItem:FireServer(itemName)
                    end
                end)
            end
        end
    end
end

function InventoryUI.show() gui.Enabled = true end
function InventoryUI.hide() gui.Enabled = false end

return InventoryUI
