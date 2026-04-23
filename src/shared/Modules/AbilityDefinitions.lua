-- AbilityDefinitions.lua
-- Every ability in the game. Referenced by ClassDefinitions and AbilityService.

local AbilityDefinitions = {}

-- damageMultiplier: multiplied against player's abilityPower stat
-- manaCost: deducted from mana on use
-- cooldown: seconds before re-use
-- range: stud radius of effect (0 = self)
-- effectType: hint for client VFX ("projectile", "aoe", "self", "melee")

AbilityDefinitions.Abilities = {

    -- ──────────── DEMIGOD ────────────
    DivineSmite = {
        displayName     = "Divine Smite",
        description     = "Call down a bolt of lightning on your target.",
        manaCost        = 30,
        cooldown        = 8,
        range           = 40,
        damageMultiplier = 2.5,
        effectType      = "projectile",
        -- TODO: attach lightning VFX to projectile
    },
    OlympianBlessing = {
        displayName     = "Olympian Blessing",
        description     = "Briefly boost your speed and defense.",
        manaCost        = 20,
        cooldown        = 15,
        range           = 0,
        damageMultiplier = 0,
        effectType      = "self",
        buffDuration    = 8,
        statBoosts      = { speed = 6, defense = 5 },
    },
    TitanBreaker = {
        displayName     = "Titan Breaker",
        description     = "Charge forward and slam enemies in a cone.",
        manaCost        = 40,
        cooldown        = 12,
        range           = 15,
        damageMultiplier = 3.0,
        effectType      = "melee",
    },

    -- ──────────── ONI ────────────
    IronClub = {
        displayName     = "Iron Club",
        description     = "Smash the ground, sending shockwaves through enemies ahead.",
        manaCost        = 25,
        cooldown        = 6,
        range           = 12,
        damageMultiplier = 2.8,
        effectType      = "aoe",
    },
    RageForm = {
        displayName     = "Rage Form",
        description     = "Enter a berserker state — high damage, low defense.",
        manaCost        = 50,
        cooldown        = 30,
        range           = 0,
        damageMultiplier = 0,
        effectType      = "self",
        buffDuration    = 12,
        statBoosts      = { strength = 10, abilityPower = 5 },
        statPenalties   = { defense = -6 },
    },
    InfernoRoar = {
        displayName     = "Inferno Roar",
        description     = "Release a fire roar in all directions.",
        manaCost        = 45,
        cooldown        = 18,
        range           = 20,
        damageMultiplier = 3.5,
        effectType      = "aoe",
    },

    -- ──────────── VALKYRIE ────────────
    SpearOfGungnir = {
        displayName     = "Spear of Gungnir",
        description     = "Hurl an enchanted spear that pierces through enemies.",
        manaCost        = 35,
        cooldown        = 9,
        range           = 50,
        damageMultiplier = 2.6,
        effectType      = "projectile",
    },
    ShieldOfFaith = {
        displayName     = "Shield of Faith",
        description     = "Raise a holy barrier that absorbs incoming damage.",
        manaCost        = 30,
        cooldown        = 20,
        range           = 0,
        damageMultiplier = 0,
        effectType      = "self",
        shieldAmount    = 80,   -- flat HP absorbed
        buffDuration    = 6,
    },
    Einherjar = {
        displayName     = "Einherjar",
        description     = "Summon fallen warriors to fight at your side briefly.",
        manaCost        = 60,
        cooldown        = 45,
        range           = 10,
        damageMultiplier = 1.5,
        effectType      = "aoe",
        -- TODO: spawn temporary NPC allies
    },

    -- ──────────── KITSUNE ────────────
    FoxFire = {
        displayName     = "Fox Fire",
        description     = "Launch three homing orbs of arcane fox fire.",
        manaCost        = 28,
        cooldown        = 5,
        range           = 60,
        damageMultiplier = 2.2,
        effectType      = "projectile",
        projectileCount = 3,
    },
    IllusionClone = {
        displayName     = "Illusion Clone",
        description     = "Create a decoy clone that confuses enemies.",
        manaCost        = 40,
        cooldown        = 20,
        range           = 0,
        damageMultiplier = 0,
        effectType      = "self",
        buffDuration    = 10,
        -- TODO: spawn a visual-only clone model
    },
    NineTailsUnleash = {
        displayName     = "Nine Tails Unleash",
        description     = "Unleash all nine tails — massive AoE arcane explosion.",
        manaCost        = 80,
        cooldown        = 60,
        range           = 30,
        damageMultiplier = 5.0,
        effectType      = "aoe",
    },

    -- ──────────── TITAN ────────────
    EarthShatter = {
        displayName     = "Earth Shatter",
        description     = "Slam the ground, launching enemies into the air.",
        manaCost        = 20,
        cooldown        = 7,
        range           = 14,
        damageMultiplier = 2.4,
        effectType      = "aoe",
    },
    TitanicGrasp = {
        displayName     = "Titanic Grasp",
        description     = "Grab a single target and slam them.",
        manaCost        = 35,
        cooldown        = 10,
        range           = 8,
        damageMultiplier = 3.2,
        effectType      = "melee",
    },
    TerrainBreak = {
        displayName     = "Terrain Break",
        description     = "Harden your skin — become nearly immune to damage briefly.",
        manaCost        = 50,
        cooldown        = 25,
        range           = 0,
        damageMultiplier = 0,
        effectType      = "self",
        buffDuration    = 5,
        statBoosts      = { defense = 30 },
    },

    -- ──────────── DRAGONBORN ────────────
    DragonBreath = {
        displayName     = "Dragon Breath",
        description     = "Breathe a torrent of flames in a forward cone.",
        manaCost        = 40,
        cooldown        = 10,
        range           = 25,
        damageMultiplier = 2.8,
        effectType      = "aoe",
    },
    ScaleArmor = {
        displayName     = "Scale Armor",
        description     = "Manifest dragon scales, boosting defense and health regen.",
        manaCost        = 30,
        cooldown        = 20,
        range           = 0,
        damageMultiplier = 0,
        effectType      = "self",
        buffDuration    = 10,
        statBoosts      = { defense = 12 },
        healthRegenBonus = 8, -- HP per second while active
    },
    DragonAscension = {
        displayName     = "Dragon Ascension",
        description     = "Transform briefly — gain flight and unleash raining fireballs.",
        manaCost        = 100,
        cooldown        = 90,
        range           = 40,
        damageMultiplier = 4.0,
        effectType      = "aoe",
        -- TODO: swap character model to dragon form
    },

    -- ──────────── ANGEL ────────────
    HolyBolt = {
        displayName     = "Holy Bolt",
        description     = "Fire a bolt of purifying light at a target.",
        manaCost        = 25,
        cooldown        = 5,
        range           = 50,
        damageMultiplier = 2.3,
        effectType      = "projectile",
    },
    DivineShield = {
        displayName     = "Divine Shield",
        description     = "Surround yourself with a shield that also heals allies nearby.",
        manaCost        = 45,
        cooldown        = 22,
        range           = 15,
        damageMultiplier = 0,
        effectType      = "aoe",
        shieldAmount    = 60,
        healAmount      = 40,
        buffDuration    = 7,
    },
    RevelationWave = {
        displayName     = "Revelation Wave",
        description     = "Release a divine shockwave that damages and blinds enemies.",
        manaCost        = 65,
        cooldown        = 40,
        range           = 35,
        damageMultiplier = 3.8,
        effectType      = "aoe",
        -- TODO: apply Blind debuff to enemies
    },

    -- ──────────── DEMON ────────────
    HellflameStrike = {
        displayName     = "Hellflame Strike",
        description     = "Infuse a strike with hellfire — deals bonus damage at HP cost.",
        manaCost        = 20,
        healthCost      = 15,   -- self-damage
        cooldown        = 6,
        range           = 10,
        damageMultiplier = 3.0,
        effectType      = "melee",
    },
    SoulDrain = {
        displayName     = "Soul Drain",
        description     = "Drain the life from nearby enemies to heal yourself.",
        manaCost        = 35,
        cooldown        = 14,
        range           = 18,
        damageMultiplier = 1.8,
        effectType      = "aoe",
        lifeStealRatio  = 0.5,  -- 50% of damage dealt → healed
    },
    InfernalForm = {
        displayName     = "Infernal Form",
        description     = "Unleash your true demon form — massive power spike.",
        manaCost        = 80,
        cooldown        = 60,
        range           = 0,
        damageMultiplier = 0,
        effectType      = "self",
        buffDuration    = 15,
        statBoosts      = { strength = 15, abilityPower = 15, speed = 5 },
        statPenalties   = { defense = -8 },
        -- TODO: swap character visual to demon form
    },
}

function AbilityDefinitions.get(abilityName)
    return AbilityDefinitions.Abilities[abilityName]
end

return AbilityDefinitions
