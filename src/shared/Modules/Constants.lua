-- Constants.lua
-- Shared game-wide constants. Edit these to tune the game globally.

local Constants = {}

-- XP required per level: base * level ^ exponent
Constants.XP_BASE = 100
Constants.XP_EXPONENT = 1.5

-- Stat points awarded per level-up
Constants.STAT_POINTS_PER_LEVEL = 3

-- Max player level
Constants.MAX_LEVEL = 200

-- Combat
Constants.MELEE_RANGE = 8         -- studs
Constants.MELEE_COOLDOWN = 0.6    -- seconds
Constants.BLOCK_DAMAGE_REDUCTION = 0.5

-- Stamina
Constants.STAMINA_REGEN_RATE = 5  -- per second
Constants.DODGE_STAMINA_COST = 20
Constants.SPRINT_STAMINA_DRAIN = 8 -- per second

-- Mana
Constants.MANA_REGEN_RATE = 3     -- per second

-- DataStore
Constants.DATA_VERSION = 1
Constants.SAVE_INTERVAL = 60      -- seconds between auto-saves

-- Zones
Constants.SAFE_ZONE_TAG = "SafeZone"
Constants.ENEMY_ZONE_TAG = "EnemyZone"
Constants.PORTAL_TAG = "Portal"

-- Gamepasses (fill in actual IDs from Roblox Creator Hub)
Constants.GAMEPASS_IDS = {
    BrainrotSkins   = 0, -- TODO: replace with real gamepass ID
    LuckyBlockAccess = 0, -- TODO: replace with real gamepass ID
    VIPServer       = 0,
}

-- Dev Product IDs (one-time purchases like lucky block pulls)
Constants.DEVPRODUCT_IDS = {
    LuckyBlock_Single = 0, -- TODO: replace with real dev product ID
    LuckyBlock_Bundle = 0,
}

return Constants
