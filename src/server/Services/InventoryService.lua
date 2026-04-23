-- InventoryService.lua (ServerScriptService/Services)
-- Manages player inventory: adding/removing items, equipping weapons/armor.

local WeaponDefinitions = require(game.ReplicatedStorage.Shared.Modules.WeaponDefinitions)
local RemoteConfig      = require(game.ReplicatedStorage.Shared.Modules.RemoteConfig)

local DataService, QuestService, StatsService
local Remotes

local InventoryService = {}

local function syncInventory(player)
    local data = DataService.get(player)
    if not data then return end
    Remotes:FindFirstChild(RemoteConfig.Events.InventoryUpdated)
        :FireClient(player, data.inventory, data.equippedWeapon, data.equippedArmor)
end

function InventoryService.addItem(player, itemName, count)
    local data = DataService.get(player)
    if not data then return end

    data.inventory[itemName] = (data.inventory[itemName] or 0) + (count or 1)
    syncInventory(player)

    -- Notify QuestService of collection
    if QuestService then
        QuestService.onCollect(player, itemName)
    end
end

function InventoryService.removeItem(player, itemName, count)
    local data = DataService.get(player)
    if not data then return false end

    local current = data.inventory[itemName] or 0
    if current < (count or 1) then return false end

    data.inventory[itemName] = current - (count or 1)
    if data.inventory[itemName] <= 0 then
        data.inventory[itemName] = nil
    end
    syncInventory(player)
    return true
end

function InventoryService.equipWeapon(player, weaponName)
    local data = DataService.get(player)
    if not data then return false end
    if weaponName and not data.inventory[weaponName] then return false, "Not in inventory" end

    local weaponDef = weaponName and WeaponDefinitions.get(weaponName)
    if weaponName and not weaponDef then return false, "Unknown weapon" end

    -- Class restriction
    if weaponDef and weaponDef.allowedClasses then
        local allowed = false
        for _, c in ipairs(weaponDef.allowedClasses) do
            if c == data.class then allowed = true; break end
        end
        if not allowed then return false, "Wrong class" end
    end

    data.equippedWeapon = weaponName
    StatsService.recalculate(player)
    syncInventory(player)
    return true
end

function InventoryService.init(dataService, questService, statsService, remotesFolder)
    DataService    = dataService
    QuestService   = questService
    StatsService   = statsService
    Remotes        = remotesFolder

    local equipEvent = Remotes:FindFirstChild(RemoteConfig.Events.EquipItem)
    equipEvent.OnServerEvent:Connect(function(player, itemName)
        InventoryService.equipWeapon(player, itemName)
    end)

    local unequipEvent = Remotes:FindFirstChild(RemoteConfig.Events.UnequipItem)
    unequipEvent.OnServerEvent:Connect(function(player)
        InventoryService.equipWeapon(player, nil)
    end)

    print("[InventoryService] Initialized.")
end

return InventoryService
