-- EnemyDefinitions.lua
-- All enemy/bandit types. EnemyService spawns these via NPC models in the workspace.
-- Requires matching Model in workspace with the same name as the key.

local EnemyDefinitions = {}

-- behaviorType: "Patrol" | "Stationary" | "Aggressive"
-- lootTable: weighted table { [itemName] = weight }
-- xpReward: base XP on kill (scales with player level diff)

EnemyDefinitions.Enemies = {

    -- ──────────── BANDITS (starter zone) ────────────
    BanditGrunt = {
        displayName   = "Bandit Grunt",
        health        = 80,
        damage        = 8,
        defense       = 2,
        speed         = 12,
        attackRange   = 6,
        attackCooldown = 1.5,
        detectionRange = 30,
        behaviorType  = "Patrol",
        xpReward      = 20,
        level         = 1,
        lootTable = {
            IronSword = 10,
            ["Gold_5"]  = 40,
            ["Gold_2"]  = 50,
        },
        -- TODO: assign Model in workspace
    },

    BanditArcher = {
        displayName   = "Bandit Archer",
        health        = 60,
        damage        = 12,
        defense       = 1,
        speed         = 10,
        attackRange   = 35,
        attackCooldown = 2.0,
        detectionRange = 40,
        behaviorType  = "Stationary",
        xpReward      = 25,
        level         = 2,
        lootTable = {
            ["Arrow_Bundle"] = 30,
            ["Gold_3"]       = 50,
            ["Gold_10"]      = 20,
        },
    },

    BanditCaptain = {
        displayName   = "Bandit Captain",
        health        = 200,
        damage        = 20,
        defense       = 8,
        speed         = 11,
        attackRange   = 7,
        attackCooldown = 1.2,
        detectionRange = 35,
        behaviorType  = "Aggressive",
        xpReward      = 80,
        level         = 5,
        lootTable = {
            IronSword  = 25,
            ["Gold_50"] = 40,
            WoodStaff  = 10,
            ["Gold_20"] = 25,
        },
    },

    -- ──────────── FOREST ENEMIES ────────────
    WolfSpirit = {
        displayName   = "Wolf Spirit",
        health        = 110,
        damage        = 14,
        defense       = 3,
        speed         = 16,
        attackRange   = 5,
        attackCooldown = 1.0,
        detectionRange = 35,
        behaviorType  = "Aggressive",
        xpReward      = 40,
        level         = 8,
        lootTable = {
            ["WolfPelt"]   = 35,
            ["SpiritEssence"] = 20,
            ["Gold_15"]    = 45,
        },
    },

    CorruptedDruid = {
        displayName   = "Corrupted Druid",
        health        = 150,
        damage        = 18,
        defense       = 5,
        speed         = 9,
        attackRange   = 30,  -- ranged caster
        attackCooldown = 2.5,
        detectionRange = 40,
        behaviorType  = "Stationary",
        xpReward      = 60,
        level         = 12,
        lootTable = {
            WoodStaff  = 15,
            ["DruidCrystal"] = 30,
            ["Gold_30"] = 55,
        },
    },

    -- ──────────── BOSS ────────────
    BanditWarlord = {
        displayName   = "Warlord Gorath",
        health        = 1200,
        damage        = 35,
        defense       = 15,
        speed         = 10,
        attackRange   = 8,
        attackCooldown = 0.9,
        detectionRange = 50,
        behaviorType  = "Aggressive",
        xpReward      = 500,
        level         = 20,
        isBoss        = true,
        -- Phase 2 triggers at 50% HP
        phase2Threshold = 0.5,
        phase2SpeedBonus = 4,
        phase2DamageBonus = 15,
        lootTable = {
            Spear      = 20,
            GreatAxe   = 20,
            ["Gold_200"] = 40,
            ExcaliburFragment = 5,  -- rare drop
            ["Gold_100"] = 15,
        },
        respawnTime = 300, -- 5 minutes
    },
}

function EnemyDefinitions.get(enemyName)
    return EnemyDefinitions.Enemies[enemyName]
end

-- Roll loot from an enemy's loot table
-- Returns a list of { item, count } pairs
function EnemyDefinitions.rollLoot(enemyName, random)
    random = random or Random.new()
    local enemy = EnemyDefinitions.get(enemyName)
    if not enemy then return {} end

    local loot = {}
    for item, weight in pairs(enemy.lootTable) do
        local roll = random:NextInteger(1, 100)
        if roll <= weight then
            table.insert(loot, { item = item, count = 1 })
        end
    end
    return loot
end

return EnemyDefinitions
