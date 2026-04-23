-- CombatService.lua (ServerScriptService/Services)
-- Server-authoritative melee combat: hit detection, damage, cooldowns.

local Players   = game:GetService("Players")
local RunService = game:GetService("RunService")

local Constants        = require(game.ReplicatedStorage.Shared.Modules.Constants)
local Utilities        = require(game.ReplicatedStorage.Shared.Modules.Utilities)
local WeaponDefinitions = require(game.ReplicatedStorage.Shared.Modules.WeaponDefinitions)
local RemoteConfig     = require(game.ReplicatedStorage.Shared.Modules.RemoteConfig)

local DataService, StatsService, QuestService
local Remotes

local CombatService = {}

-- Track per-player attack cooldowns: { [userId] = lastAttackTime }
local attackCooldowns = {}

-- Apply damage to a Humanoid with defense reduction
local function applyDamage(humanoid, rawDamage, defense)
    local reduced = math.max(1, rawDamage - defense * 0.5)
    humanoid.Health = math.max(0, humanoid.Health - reduced)
    return reduced
end

-- Find all enemy Humanoids within melee range of an attacker position
local function getEnemiesInRange(attacker, position, range)
    local hits = {}
    -- Check NPCs tagged as enemies
    local enemyFolder = workspace:FindFirstChild("Enemies")
    if enemyFolder then
        for _, model in ipairs(enemyFolder:GetChildren()) do
            local root = model:FindFirstChild("HumanoidRootPart")
            local humanoid = model:FindFirstChildOfClass("Humanoid")
            if root and humanoid and humanoid.Health > 0 then
                if (root.Position - position).Magnitude <= range then
                    table.insert(hits, { model = model, humanoid = humanoid })
                end
            end
        end
    end
    return hits
end

-- Handle a player melee attack
function CombatService.playerAttack(player)
    local userId = player.UserId
    local now    = tick()

    -- Cooldown check
    if attackCooldowns[userId] and (now - attackCooldowns[userId]) < Constants.MELEE_COOLDOWN then
        return -- silently ignore rapid spam
    end
    attackCooldowns[userId] = now

    local data = DataService.get(player)
    if not data then return end

    local character = player.Character
    if not character then return end
    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    -- Calculate damage
    local weaponDef = data.equippedWeapon and WeaponDefinitions.get(data.equippedWeapon)
    local weaponDamage = weaponDef and weaponDef.damage or 0
    local rawDamage    = data.stats.strength * 1.5 + weaponDamage

    -- Hit enemies in range
    local hits = getEnemiesInRange(player, root.Position, Constants.MELEE_RANGE)
    for _, hit in ipairs(hits) do
        local defense   = hit.model:GetAttribute("Defense") or 0
        local dealtDmg  = applyDamage(hit.humanoid, rawDamage, defense)

        -- Notify clients of damage number
        Remotes:FindFirstChild(RemoteConfig.Events.TakeDamage):FireAllClients(
            hit.model, dealtDmg
        )

        -- If enemy died, award XP
        if hit.humanoid.Health <= 0 then
            local enemyType = hit.model:GetAttribute("EnemyType")
            local xpReward  = hit.model:GetAttribute("XPReward") or 20

            StatsService.awardXP(player, xpReward)

            -- Notify quest service of kill
            if QuestService and enemyType then
                QuestService.onKill(player, enemyType)
            end

            Remotes:FindFirstChild(RemoteConfig.Events.EnemyDied):FireAllClients(hit.model)
        end
    end
end

-- Handle damage dealt to a player (from enemy AI scripts)
function CombatService.damagePlayer(player, rawDamage)
    local data = DataService.get(player)
    if not data then return end

    local character = player.Character
    if not character then return end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then return end

    local reduced = math.max(1, rawDamage - data.stats.defense * 0.5)
    humanoid.Health = math.max(0, humanoid.Health - reduced)

    Remotes:FindFirstChild(RemoteConfig.Events.TakeDamage):FireClient(player, nil, reduced)
end

function CombatService.init(dataService, statsService, questService, remotesFolder)
    DataService  = dataService
    StatsService = statsService
    QuestService = questService
    Remotes      = remotesFolder

    -- Listen for player attack input from client
    local attackEvent = Remotes:FindFirstChild(RemoteConfig.Events.PlayerAttack)
    attackEvent.OnServerEvent:Connect(function(player)
        CombatService.playerAttack(player)
    end)

    -- Clean up cooldown on leave
    Players.PlayerRemoving:Connect(function(player)
        attackCooldowns[player.UserId] = nil
    end)

    print("[CombatService] Initialized.")
end

return CombatService
