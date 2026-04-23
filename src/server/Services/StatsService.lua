-- StatsService.lua (ServerScriptService/Services)
-- Manages player stats, leveling, XP, and stat allocation.

local Players    = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants        = require(game.ReplicatedStorage.Shared.Modules.Constants)
local Utilities        = require(game.ReplicatedStorage.Shared.Modules.Utilities)
local ClassDefinitions = require(game.ReplicatedStorage.Shared.Modules.ClassDefinitions)
local RemoteConfig     = require(game.ReplicatedStorage.Shared.Modules.RemoteConfig)

local DataService  -- injected on init to avoid circular requires

local StatsService = {}

local Remotes  -- folder reference, set in init

-- Apply base + class growth + allocated stats to the character Humanoid
local function applyStatsToCharacter(player, data)
    local character = player.Character
    if not character then return end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end

    humanoid.MaxHealth = data.stats.health
    humanoid.Health    = math.min(humanoid.Health, humanoid.MaxHealth)
    humanoid.WalkSpeed = data.stats.speed
    -- TODO: apply defense, mana visually via UI (server doesn't need UI refs)
end

-- Recalculate effective stats from class base + growth + allocations
function StatsService.recalculate(player)
    local data = DataService.get(player)
    if not data then return end

    local classDef = data.class and ClassDefinitions.get(data.class)
    if not classDef then return end

    local level = data.level
    for stat, baseVal in pairs(classDef.baseStats) do
        local growth    = classDef.statGrowth[stat] or 0
        local allocated = data.allocatedStats[stat] or 0
        data.stats[stat] = baseVal + growth * (level - 1) + allocated
    end

    applyStatsToCharacter(player, data)

    -- Notify client of updated stats
    Remotes:FindFirstChild(RemoteConfig.Events.StatsUpdated)
        :FireClient(player, data.stats, data.statPoints, data.level, data.xp)
end

-- Award XP and handle level-up chains
function StatsService.awardXP(player, amount)
    local data = DataService.get(player)
    if not data then return end

    data.xp = data.xp + amount

    local leveled = false
    while data.level < Constants.MAX_LEVEL do
        local needed = Utilities.xpForLevel(data.level, Constants.XP_BASE, Constants.XP_EXPONENT)
        if data.xp >= needed then
            data.xp    = data.xp - needed
            data.level = data.level + 1
            data.statPoints = data.statPoints + Constants.STAT_POINTS_PER_LEVEL
            leveled = true
        else
            break
        end
    end

    if leveled then
        StatsService.recalculate(player)
        Remotes:FindFirstChild(RemoteConfig.Events.LevelUp):FireClient(player, data.level)
    else
        Remotes:FindFirstChild(RemoteConfig.Events.XPGained):FireClient(player, amount, data.xp)
    end
end

-- Allocate a stat point (called from client request)
function StatsService.allocateStat(player, statName)
    local data = DataService.get(player)
    if not data or data.statPoints <= 0 then return false end

    local validStats = { "health", "mana", "stamina", "strength", "defense", "speed", "abilityPower" }
    if not Utilities.contains(validStats, statName) then return false end

    data.statPoints = data.statPoints - 1
    data.allocatedStats[statName] = (data.allocatedStats[statName] or 0) + 1

    -- Per-point bonus: 5 flat for primary stats, 1 for others
    local pointBonus = { health = 5, mana = 5, stamina = 5, strength = 1, defense = 1, speed = 0.5, abilityPower = 1 }
    data.stats[statName] = data.stats[statName] + (pointBonus[statName] or 1)

    applyStatsToCharacter(player, data)
    Remotes:FindFirstChild(RemoteConfig.Events.StatsUpdated)
        :FireClient(player, data.stats, data.statPoints, data.level, data.xp)

    return true
end

function StatsService.init(dataService, remotesFolder)
    DataService = dataService
    Remotes     = remotesFolder

    -- Recalculate stats when a character spawns
    Players.PlayerAdded:Connect(function(player)
        player.CharacterAdded:Connect(function()
            task.wait(0.5) -- wait for data to be loaded
            StatsService.recalculate(player)
        end)
    end)

    -- Handle existing players (Studio)
    for _, player in ipairs(Players:GetPlayers()) do
        if player.Character then
            task.spawn(StatsService.recalculate, player)
        end
    end

    print("[StatsService] Initialized.")
end

return StatsService
