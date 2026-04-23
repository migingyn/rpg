-- ClassDefinitions.lua
-- All playable mythological classes. Add new classes by copying a block.
-- baseStats: starting values. statGrowth: added per level-up.

local ClassDefinitions = {}

ClassDefinitions.Classes = {

    Demigod = {
        displayName   = "Demigod",
        description   = "Born of gods and mortals. Balanced power with divine potential.",
        element       = "Lightning",
        difficulty    = "Beginner",
        baseStats = {
            health = 150, mana = 100, stamina = 120,
            strength = 12, defense = 10, speed = 16, abilityPower = 15,
        },
        statGrowth = {
            health = 10, mana = 5, stamina = 6,
            strength = 0.8, defense = 0.6, speed = 0.2, abilityPower = 0.7,
        },
        abilities     = { "DivineSmite", "OlympianBlessing", "TitanBreaker" },
        weapons       = { "Spear", "Xiphos" },
        auraColor     = Color3.fromRGB(255, 215, 0),    -- gold
        auraEffect    = "GoldSparks",                   -- TODO: particle asset name
        cosmetics     = { armor = "GreekPlate", hair = "CurlyGold" },
    },

    Oni = {
        displayName   = "Oni",
        description   = "A demon of Japanese myth. Overwhelming brute strength.",
        element       = "Fire",
        difficulty    = "Intermediate",
        baseStats = {
            health = 200, mana = 60, stamina = 140,
            strength = 18, defense = 14, speed = 14, abilityPower = 10,
        },
        statGrowth = {
            health = 14, mana = 3, stamina = 8,
            strength = 1.2, defense = 0.9, speed = 0.1, abilityPower = 0.4,
        },
        abilities     = { "IronClub", "RageForm", "InfernoRoar" },
        weapons       = { "Kanabo", "GreatAxe" },
        auraColor     = Color3.fromRGB(220, 40, 0),     -- blood red
        auraEffect    = "FireEmbers",
        cosmetics     = { armor = "OniHide", hair = "HornedTopknot" },
    },

    Valkyrie = {
        displayName   = "Valkyrie",
        description   = "Divine shieldmaiden of Asgard. Swift and radiant in battle.",
        element       = "Holy",
        difficulty    = "Intermediate",
        baseStats = {
            health = 140, mana = 120, stamina = 130,
            strength = 14, defense = 12, speed = 18, abilityPower = 16,
        },
        statGrowth = {
            health = 8, mana = 7, stamina = 7,
            strength = 0.7, defense = 0.7, speed = 0.4, abilityPower = 0.9,
        },
        abilities     = { "SpearOfGungnir", "ShieldOfFaith", "Einherjar" },
        weapons       = { "RuneSpear", "WingShield" },
        auraColor     = Color3.fromRGB(200, 220, 255),  -- pale blue-white
        auraEffect    = "HolyFeathers",
        cosmetics     = { armor = "ValkyrieWings", hair = "BraidedGold" },
    },

    Kitsune = {
        displayName   = "Kitsune",
        description   = "Nine-tailed fox spirit. Masters illusion and arcane energy.",
        element       = "Arcane",
        difficulty    = "Advanced",
        baseStats = {
            health = 110, mana = 180, stamina = 100,
            strength = 8, defense = 7, speed = 20, abilityPower = 22,
        },
        statGrowth = {
            health = 6, mana = 10, stamina = 5,
            strength = 0.3, defense = 0.3, speed = 0.5, abilityPower = 1.2,
        },
        abilities     = { "FoxFire", "IllusionClone", "NineTailsUnleash" },
        weapons       = { "FoxFangs", "SpiritOrb" },
        auraColor     = Color3.fromRGB(255, 140, 0),    -- orange
        auraEffect    = "OrangeFoxFire",
        cosmetics     = { armor = "KimonoRobes", hair = "NineTails" },
    },

    Titan = {
        displayName   = "Titan",
        description   = "Ancient colossus. Immovable force, devastating power.",
        element       = "Earth",
        difficulty    = "Beginner",
        baseStats = {
            health = 250, mana = 50, stamina = 160,
            strength = 20, defense = 18, speed = 12, abilityPower = 8,
        },
        statGrowth = {
            health = 18, mana = 2, stamina = 10,
            strength = 1.4, defense = 1.2, speed = 0.1, abilityPower = 0.3,
        },
        abilities     = { "EarthShatter", "TitanicGrasp", "TerrainBreak" },
        weapons       = { "BoulderFist", "TitanMaul" },
        auraColor     = Color3.fromRGB(100, 80, 50),    -- earth brown
        auraEffect    = "RockShards",
        cosmetics     = { armor = "StonePlate", hair = "CraggyBald" },
    },

    Dragonborn = {
        displayName   = "Dragonborn",
        description   = "Bloodline of ancient dragons. Breathes fire, scales as armor.",
        element       = "Dragon",
        difficulty    = "Advanced",
        baseStats = {
            health = 170, mana = 140, stamina = 130,
            strength = 16, defense = 15, speed = 15, abilityPower = 18,
        },
        statGrowth = {
            health = 11, mana = 7, stamina = 7,
            strength = 1.0, defense = 0.9, speed = 0.3, abilityPower = 1.0,
        },
        abilities     = { "DragonBreath", "ScaleArmor", "DragonAscension" },
        weapons       = { "DragonClaw", "TailWhip" },
        auraColor     = Color3.fromRGB(180, 30, 0),     -- dark red
        auraEffect    = "DragonFlames",
        cosmetics     = { armor = "DragonscalePlate", hair = "DragonHorns" },
    },

    Angel = {
        displayName   = "Angel",
        description   = "Celestial guardian. Heals allies and smites the wicked.",
        element       = "Light",
        difficulty    = "Intermediate",
        baseStats = {
            health = 130, mana = 160, stamina = 110,
            strength = 11, defense = 11, speed = 17, abilityPower = 20,
        },
        statGrowth = {
            health = 7, mana = 9, stamina = 5,
            strength = 0.5, defense = 0.6, speed = 0.4, abilityPower = 1.1,
        },
        abilities     = { "HolyBolt", "DivineShield", "RevelationWave" },
        weapons       = { "HolyBlade", "LightBow" },
        auraColor     = Color3.fromRGB(255, 255, 200),  -- warm white
        auraEffect    = "GlowingHalo",
        cosmetics     = { armor = "CelestialRobes", hair = "WhiteWings" },
    },

    Demon = {
        displayName   = "Demon",
        description   = "Infernal power incarnate. Sacrifices health for devastation.",
        element       = "Darkness",
        difficulty    = "Advanced",
        baseStats = {
            health = 160, mana = 130, stamina = 120,
            strength = 17, defense = 9, speed = 16, abilityPower = 19,
        },
        statGrowth = {
            health = 9, mana = 7, stamina = 6,
            strength = 1.1, defense = 0.4, speed = 0.3, abilityPower = 1.1,
        },
        abilities     = { "HellflameStrike", "SoulDrain", "InfernalForm" },
        weapons       = { "DemonicScythe", "ChainBlade" },
        auraColor     = Color3.fromRGB(80, 0, 100),     -- dark purple
        auraEffect    = "DarkShadows",
        cosmetics     = { armor = "DemonHide", hair = "CurvedHorns" },
    },
}

-- Helper: get a class definition by name, returns nil if not found
function ClassDefinitions.get(className)
    return ClassDefinitions.Classes[className]
end

-- Helper: return a list of all class names
function ClassDefinitions.allNames()
    local names = {}
    for name in pairs(ClassDefinitions.Classes) do
        table.insert(names, name)
    end
    table.sort(names)
    return names
end

return ClassDefinitions
