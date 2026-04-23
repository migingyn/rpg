-- WeaponDefinitions.lua
-- Weapon stats and metadata. Weapons are found in loot or quest rewards.

local WeaponDefinitions = {}

-- damage: flat bonus damage on top of player strength
-- speed: attack speed modifier (1.0 = default)
-- range: melee reach in studs
-- allowedClasses: nil = any class can use it

WeaponDefinitions.Weapons = {

    -- ──────────── COMMON ────────────
    IronSword = {
        displayName    = "Iron Sword",
        description    = "A reliable blade for any warrior.",
        rarity         = "Common",
        damage         = 12,
        speed          = 1.0,
        range          = 6,
        allowedClasses = nil,
        modelId        = 0, -- TODO: replace with asset ID
    },
    WoodStaff = {
        displayName    = "Apprentice Staff",
        description    = "Channels basic magical energy.",
        rarity         = "Common",
        damage         = 8,
        speed          = 1.1,
        range          = 6,
        abilityPowerBonus = 5,
        allowedClasses = nil,
        modelId        = 0,
    },

    -- ──────────── DEMIGOD ────────────
    Spear = {
        displayName    = "Olympian Spear",
        description    = "Blessed by the gods of Olympus.",
        rarity         = "Uncommon",
        damage         = 18,
        speed          = 1.0,
        range          = 9,
        allowedClasses = { "Demigod" },
        modelId        = 0,
    },
    Xiphos = {
        displayName    = "Xiphos Blade",
        description    = "A double-edged Greek short sword.",
        rarity         = "Uncommon",
        damage         = 16,
        speed          = 1.3,
        range          = 6,
        allowedClasses = { "Demigod" },
        modelId        = 0,
    },

    -- ──────────── ONI ────────────
    Kanabo = {
        displayName    = "Kanabo Club",
        description    = "A studded iron club that crushes bone.",
        rarity         = "Uncommon",
        damage         = 28,
        speed          = 0.7,
        range          = 7,
        allowedClasses = { "Oni" },
        modelId        = 0,
    },
    GreatAxe = {
        displayName    = "Demon Great Axe",
        description    = "Cleaves through multiple enemies.",
        rarity         = "Rare",
        damage         = 32,
        speed          = 0.65,
        range          = 8,
        allowedClasses = { "Oni" },
        modelId        = 0,
    },

    -- ──────────── VALKYRIE ────────────
    RuneSpear = {
        displayName    = "Runic Spear",
        description    = "Inscribed with Norse runes that crackle with power.",
        rarity         = "Rare",
        damage         = 22,
        speed          = 1.05,
        range          = 10,
        allowedClasses = { "Valkyrie" },
        modelId        = 0,
    },
    WingShield = {
        displayName    = "Valkyrion Shield",
        description    = "Not just for blocking — can bash and stun.",
        rarity         = "Uncommon",
        damage         = 10,
        speed          = 1.0,
        range          = 5,
        defenseBonus   = 8,
        allowedClasses = { "Valkyrie" },
        modelId        = 0,
    },

    -- ──────────── KITSUNE ────────────
    FoxFangs = {
        displayName    = "Kitsune Fangs",
        description    = "Ethereal blades formed from fox spirit energy.",
        rarity         = "Rare",
        damage         = 14,
        speed          = 1.6,
        range          = 5,
        abilityPowerBonus = 10,
        allowedClasses = { "Kitsune" },
        modelId        = 0,
    },
    SpiritOrb = {
        displayName    = "Spirit Orb",
        description    = "A floating orb that amplifies arcane abilities.",
        rarity         = "Rare",
        damage         = 6,
        speed          = 1.2,
        range          = 6,
        abilityPowerBonus = 18,
        allowedClasses = { "Kitsune" },
        modelId        = 0,
    },

    -- ──────────── TITAN ────────────
    BoulderFist = {
        displayName    = "Boulder Fist",
        description    = "Stone-encased gauntlets that shatter the earth.",
        rarity         = "Rare",
        damage         = 35,
        speed          = 0.6,
        range          = 7,
        allowedClasses = { "Titan" },
        modelId        = 0,
    },
    TitanMaul = {
        displayName    = "Titan's Maul",
        description    = "A maul carved from a mountain peak.",
        rarity         = "Epic",
        damage         = 42,
        speed          = 0.5,
        range          = 9,
        allowedClasses = { "Titan" },
        modelId        = 0,
    },

    -- ──────────── DRAGONBORN ────────────
    DragonClaw = {
        displayName    = "Dragonbone Claw",
        description    = "A gauntlet of true dragon bone.",
        rarity         = "Epic",
        damage         = 26,
        speed          = 1.1,
        range          = 7,
        allowedClasses = { "Dragonborn" },
        modelId        = 0,
    },

    -- ──────────── ANGEL ────────────
    HolyBlade = {
        displayName    = "Blade of Celestia",
        description    = "Radiates holy energy that harms the undead.",
        rarity         = "Epic",
        damage         = 20,
        speed          = 1.1,
        range          = 7,
        abilityPowerBonus = 12,
        allowedClasses = { "Angel" },
        modelId        = 0,
    },

    -- ──────────── DEMON ────────────
    DemonicScythe = {
        displayName    = "Infernal Scythe",
        description    = "Each swing tears at body and soul alike.",
        rarity         = "Epic",
        damage         = 30,
        speed          = 0.9,
        range          = 10,
        lifeStealBonus = 0.08, -- 8% lifesteal
        allowedClasses = { "Demon" },
        modelId        = 0,
    },
    ChainBlade = {
        displayName    = "Soul Chain Blade",
        description    = "Extends on ethereal chains — can strike from a distance.",
        rarity         = "Rare",
        damage         = 22,
        speed          = 1.0,
        range          = 18,
        allowedClasses = { "Demon" },
        modelId        = 0,
    },

    -- ──────────── LEGENDARY ────────────
    ExcaliburFragment = {
        displayName    = "Fragment of Excalibur",
        description    = "A shard of the legendary blade. Grants power beyond class.",
        rarity         = "Legendary",
        damage         = 50,
        speed          = 1.2,
        range          = 8,
        abilityPowerBonus = 20,
        allowedClasses = nil,
        modelId        = 0,
    },
}

-- Rarity display colors
WeaponDefinitions.RarityColors = {
    Common    = Color3.fromRGB(200, 200, 200),
    Uncommon  = Color3.fromRGB(50, 200, 50),
    Rare      = Color3.fromRGB(50, 100, 255),
    Epic      = Color3.fromRGB(160, 0, 240),
    Legendary = Color3.fromRGB(255, 165, 0),
}

function WeaponDefinitions.get(weaponName)
    return WeaponDefinitions.Weapons[weaponName]
end

return WeaponDefinitions
