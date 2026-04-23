-- AbilityService.lua (ServerScriptService/Services)
-- Server-side ability resolution: validation, damage, cooldowns, buffs.

local Players = game:GetService("Players")

local Constants          = require(game.ReplicatedStorage.Shared.Modules.Constants)
local Utilities          = require(game.ReplicatedStorage.Shared.Modules.Utilities)
local AbilityDefinitions = require(game.ReplicatedStorage.Shared.Modules.AbilityDefinitions)
local RemoteConfig       = require(game.ReplicatedStorage.Shared.Modules.RemoteConfig)

local DataService, StatsService
local Remotes

local AbilityService = {}

-- { [userId] = { [abilityName] = lastUsedTime } }
local cooldownTracker = {}

-- Active buffs: { [userId] = { [buffId] = { endTime, statBoosts } } }
local activeBuffs = {}

local function getUserCooldowns(userId)
    cooldownTracker[userId] = cooldownTracker[userId] or {}
    return cooldownTracker[userId]
end

local function isOnCooldown(userId, abilityName, cooldown)
    local cds = getUserCooldowns(userId)
    local last = cds[abilityName]
    return last and (tick() - last) < cooldown
end

local function setOnCooldown(userId, abilityName)
    getUserCooldowns(userId)[abilityName] = tick()
end

-- Apply a damage AoE ability
local function resolveAoeDamage(player, abilityDef, data)
    local character = player.Character
    if not character then return end
    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local damage = data.stats.abilityPower * abilityDef.damageMultiplier
    local enemyFolder = workspace:FindFirstChild("Enemies")
    if not enemyFolder then return end

    for _, model in ipairs(enemyFolder:GetChildren()) do
        local eRoot = model:FindFirstChild("HumanoidRootPart")
        local humanoid = model:FindFirstChildOfClass("Humanoid")
        if eRoot and humanoid and humanoid.Health > 0 then
            if (eRoot.Position - root.Position).Magnitude <= abilityDef.range then
                local defense = model:GetAttribute("Defense") or 0
                local dealt   = math.max(1, damage - defense * 0.4)
                humanoid.Health = math.max(0, humanoid.Health - dealt)

                Remotes:FindFirstChild(RemoteConfig.Events.TakeDamage):FireAllClients(model, dealt)

                -- Lifesteal
                if abilityDef.lifeStealRatio then
                    local heal = dealt * abilityDef.lifeStealRatio
                    local h = character:FindFirstChildOfClass("Humanoid")
                    if h then h.Health = math.min(h.MaxHealth, h.Health + heal) end
                end
            end
        end
    end
end

-- Apply a self-buff ability
local function resolveSelfBuff(player, abilityDef, data)
    local userId = player.UserId
    activeBuffs[userId] = activeBuffs[userId] or {}

    local buffId = abilityDef.displayName
    activeBuffs[userId][buffId] = {
        endTime    = tick() + (abilityDef.buffDuration or 5),
        statBoosts = abilityDef.statBoosts or {},
        penalties  = abilityDef.statPenalties or {},
    }

    -- Apply boosts immediately
    for stat, bonus in pairs(abilityDef.statBoosts or {}) do
        data.stats[stat] = data.stats[stat] + bonus
    end
    for stat, penalty in pairs(abilityDef.statPenalties or {}) do
        data.stats[stat] = data.stats[stat] + penalty -- penalty is negative
    end

    StatsService.recalculate(player)

    -- Schedule buff removal
    task.delay(abilityDef.buffDuration or 5, function()
        if not activeBuffs[userId] or not activeBuffs[userId][buffId] then return end
        activeBuffs[userId][buffId] = nil
        -- Revert by recalculating from base
        StatsService.recalculate(player)
    end)
end

-- Main entry: validate and resolve an ability use
function AbilityService.useAbility(player, abilityName)
    local data = DataService.get(player)
    if not data then return false end

    -- Must be an unlocked ability
    if not Utilities.contains(data.unlockedAbilities, abilityName) then
        return false, "Ability not unlocked"
    end

    local abilityDef = AbilityDefinitions.get(abilityName)
    if not abilityDef then return false, "Unknown ability" end

    local userId = player.UserId

    if isOnCooldown(userId, abilityName, abilityDef.cooldown) then
        return false, "On cooldown"
    end

    -- Mana check
    if data.stats.mana < (abilityDef.manaCost or 0) then
        return false, "Not enough mana"
    end

    -- Health cost (e.g., HellflameStrike)
    local character = player.Character
    if abilityDef.healthCost and character then
        local h = character:FindFirstChildOfClass("Humanoid")
        if h and h.Health <= abilityDef.healthCost then
            return false, "Not enough health"
        end
        if h then h.Health = h.Health - abilityDef.healthCost end
    end

    -- Deduct mana (tracked in data, replenished by regen)
    data.stats.mana = data.stats.mana - (abilityDef.manaCost or 0)

    setOnCooldown(userId, abilityName)

    -- Sync cooldown to client
    Remotes:FindFirstChild(RemoteConfig.Events.AbilityCooldownSync)
        :FireClient(player, abilityName, abilityDef.cooldown)

    -- Resolve by effect type
    local effectType = abilityDef.effectType
    if effectType == "aoe" or effectType == "melee" then
        resolveAoeDamage(player, abilityDef, data)
    elseif effectType == "self" then
        resolveSelfBuff(player, abilityDef, data)
    elseif effectType == "projectile" then
        -- Projectile spawning handled client-side visually;
        -- server validates and schedules damage on impact via TakeDamage.
        -- TODO: implement server-side projectile hit detection
    end

    return true
end

function AbilityService.init(dataService, statsService, remotesFolder)
    DataService  = dataService
    StatsService = statsService
    Remotes      = remotesFolder

    local useEvent = Remotes:FindFirstChild(RemoteConfig.Events.UseAbility)
    useEvent.OnServerEvent:Connect(function(player, abilityName)
        AbilityService.useAbility(player, abilityName)
    end)

    Players.PlayerRemoving:Connect(function(player)
        cooldownTracker[player.UserId] = nil
        activeBuffs[player.UserId]     = nil
    end)

    -- Passive mana regen loop
    task.spawn(function()
        while true do
            task.wait(1)
            for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
                local d = DataService.get(player)
                if d then
                    local classDef = d.class and require(game.ReplicatedStorage.Shared.Modules.ClassDefinitions).get(d.class)
                    local maxMana = classDef and classDef.baseStats.mana or 100
                    if d.stats.mana < maxMana then
                        d.stats.mana = math.min(maxMana, d.stats.mana + Constants.MANA_REGEN_RATE)
                    end
                end
            end
        end
    end)

    print("[AbilityService] Initialized.")
end

return AbilityService
