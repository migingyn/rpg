-- DataService.lua (ServerScriptService/Services)
-- Handles saving and loading player data with DataStoreService.
-- In Studio, DataStore calls may fail silently — data falls back to defaults.

local DataStoreService = game:GetService("DataStoreService")
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")

local Constants = require(game.ReplicatedStorage.Shared.Modules.Constants)
local Utilities = require(game.ReplicatedStorage.Shared.Modules.Utilities)

local DataService = {}

local PlayerDataStore = DataStoreService:GetDataStore("PlayerData_v" .. Constants.DATA_VERSION)

-- In-memory cache of loaded player data
local dataCache = {}

-- Default data template for new players
local function defaultData()
    return {
        class      = nil,        -- set on class selection
        level      = 1,
        xp         = 0,
        gold       = 0,
        statPoints = 0,

        stats = {
            health      = 100,
            mana        = 100,
            stamina     = 100,
            strength    = 10,
            defense     = 10,
            speed       = 16,
            abilityPower = 10,
        },

        allocatedStats = {
            health      = 0,
            mana        = 0,
            stamina     = 0,
            strength    = 0,
            defense     = 0,
            speed       = 0,
            abilityPower = 0,
        },

        inventory       = {},       -- { [itemName] = count }
        equippedWeapon  = nil,
        equippedArmor   = nil,

        completedQuests = {},       -- list of quest IDs
        activeQuests    = {},       -- { [questId] = { objectives = {...} } }

        unlockedAbilities = {},
        equippedAbilities = {},     -- up to 4 slots

        cosmetics = {
            skin        = "Default",
            hair        = "Default",
            aura        = nil,
            brainrotSkin = nil,
        },

        appearance = {},

        -- Gamepass flags (verified server-side with MarketplaceService)
        hasLuckyBlockAccess = false,
        hasBrainrotSkins    = false,
    }
end

-- Load data for a player (called on PlayerAdded)
function DataService.load(player)
    local key = "Player_" .. player.UserId
    local success, result = pcall(function()
        return PlayerDataStore:GetAsync(key)
    end)

    local data
    if success and result then
        -- Merge saved data with defaults to handle new fields
        data = result
        local defaults = defaultData()
        for k, v in pairs(defaults) do
            if data[k] == nil then
                data[k] = v
            end
        end
    else
        if not success then
            warn("[DataService] Failed to load data for", player.Name, ":", result)
        end
        data = defaultData()
    end

    dataCache[player.UserId] = data
    return data
end

-- Save data for a player
function DataService.save(player)
    local data = dataCache[player.UserId]
    if not data then return end

    local key = "Player_" .. player.UserId
    local success, err = pcall(function()
        PlayerDataStore:SetAsync(key, data)
    end)

    if not success then
        warn("[DataService] Failed to save data for", player.Name, ":", err)
    end
end

-- Get the cached data for a player
function DataService.get(player)
    return dataCache[player.UserId]
end

-- Update a specific field in the player's data
function DataService.set(player, key, value)
    local data = dataCache[player.UserId]
    if data then
        data[key] = value
    end
end

-- Clean up when a player leaves
function DataService.unload(player)
    DataService.save(player)
    dataCache[player.UserId] = nil
end

-- Auto-save loop
local function startAutoSave()
    while true do
        task.wait(Constants.SAVE_INTERVAL)
        for _, player in ipairs(Players:GetPlayers()) do
            DataService.save(player)
        end
    end
end

-- Hook into player events
function DataService.init()
    Players.PlayerAdded:Connect(function(player)
        DataService.load(player)
    end)

    Players.PlayerRemoving:Connect(function(player)
        DataService.unload(player)
    end)

    -- Load data for anyone already in the server (Studio testing)
    for _, player in ipairs(Players:GetPlayers()) do
        DataService.load(player)
    end

    task.spawn(startAutoSave)

    print("[DataService] Initialized.")
end

return DataService
