-- RemoteConfig.lua
-- Single source of truth for all RemoteEvent / RemoteFunction names.
-- Both server and client require this to avoid string typos.

local RemoteConfig = {}

-- RemoteEvents (fire-and-forget)
RemoteConfig.Events = {
    -- Combat
    PlayerAttack        = "PlayerAttack",
    TakeDamage          = "TakeDamage",
    EnemyDied           = "EnemyDied",

    -- Abilities
    UseAbility          = "UseAbility",
    AbilityCooldownSync = "AbilityCooldownSync",

    -- Stats
    StatsUpdated        = "StatsUpdated",
    LevelUp             = "LevelUp",
    XPGained            = "XPGained",

    -- Class
    SelectClass         = "SelectClass",
    ClassSelected       = "ClassSelected",

    -- Quests
    AcceptQuest         = "AcceptQuest",
    QuestProgress       = "QuestProgress",
    QuestCompleted      = "QuestCompleted",

    -- Inventory
    EquipItem           = "EquipItem",
    UnequipItem         = "UnequipItem",
    InventoryUpdated    = "InventoryUpdated",

    -- Map / Portals
    TeleportRequest     = "TeleportRequest",
    ZoneChanged         = "ZoneChanged",

    -- Gamepasses / Lucky Blocks
    PullLuckyBlock      = "PullLuckyBlock",
    LuckyBlockResult    = "LuckyBlockResult",
    GamepassPurchased   = "GamepassPurchased",

    -- UI notifications
    Notification        = "Notification",
}

-- RemoteFunctions (request/response)
RemoteConfig.Functions = {
    GetPlayerData       = "GetPlayerData",
    GetClassData        = "GetClassData",
    GetQuestList        = "GetQuestList",
    GetInventory        = "GetInventory",
}

return RemoteConfig
