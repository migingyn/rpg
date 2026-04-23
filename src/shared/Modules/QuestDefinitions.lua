-- QuestDefinitions.lua
-- Quest data: objectives, dialogue, rewards, and prerequisites.
-- QuestService tracks player progress against these definitions.

local QuestDefinitions = {}

-- objectiveType: "Kill" | "Collect" | "Reach" | "TalkTo" | "Survive"
-- prerequisites: list of quest IDs that must be complete first

QuestDefinitions.Quests = {

    -- ──────────── PROLOGUE ────────────
    Q001_Awakening = {
        id           = "Q001_Awakening",
        displayName  = "The Awakening",
        description  = "Speak with the Elder to learn about your mythological heritage.",
        category     = "Main",
        prerequisites = {},
        npcGiver     = "Elder Theron",
        npcGiverPos  = Vector3.new(0, 5, 0), -- TODO: update with real position
        dialogue = {
            start   = "Ah, I've been waiting for you. The divine bloodlines are stirring again...",
            progress = "There is much to learn. First, choose your path.",
            complete = "You have chosen. Now the real journey begins.",
        },
        objectives = {
            { type = "TalkTo", target = "Elder Theron", count = 1, description = "Speak with Elder Theron" },
        },
        rewards = {
            xp    = 50,
            gold  = 10,
            items = {},
        },
    },

    Q002_FirstBlood = {
        id           = "Q002_FirstBlood",
        displayName  = "First Blood",
        description  = "Bandits have been terrorizing the village. Drive them off.",
        category     = "Main",
        prerequisites = { "Q001_Awakening" },
        npcGiver     = "Village Guard Maris",
        npcGiverPos  = Vector3.new(50, 5, 20),
        dialogue = {
            start   = "Thank the gods you're here! Bandits ambushed our supply route.",
            progress = "Keep at it — there are still bandits out there!",
            complete = "You saved us. Please, take this as thanks.",
        },
        objectives = {
            { type = "Kill",    target = "BanditGrunt",  count = 5,  description = "Defeat 5 Bandit Grunts" },
            { type = "Kill",    target = "BanditArcher", count = 2,  description = "Defeat 2 Bandit Archers" },
        },
        rewards = {
            xp    = 150,
            gold  = 50,
            items = { "IronSword" },
        },
    },

    Q003_WarlordRising = {
        id           = "Q003_WarlordRising",
        displayName  = "Warlord Rising",
        description  = "The bandit Warlord Gorath has taken the old fort. Defeat him.",
        category     = "Main",
        prerequisites = { "Q002_FirstBlood" },
        minLevel     = 15,
        npcGiver     = "Commander Lyra",
        npcGiverPos  = Vector3.new(200, 5, 100),
        dialogue = {
            start   = "Gorath has been gathering bandits for months. He must be stopped.",
            progress = "You'll find the warlord at the fort's inner keep.",
            complete = "Incredible. The fort is reclaimed. You are a true hero.",
        },
        objectives = {
            { type = "Kill",    target = "BanditWarlord", count = 1,  description = "Defeat Warlord Gorath" },
        },
        rewards = {
            xp    = 800,
            gold  = 200,
            items = { "Spear" },
            skillPoints = 2,
        },
    },

    -- ──────────── SIDE QUESTS ────────────
    QS001_HerbGathering = {
        id           = "QS001_HerbGathering",
        displayName  = "Herb Gathering",
        description  = "Collect healing herbs from the forest for the village healer.",
        category     = "Side",
        prerequisites = {},
        npcGiver     = "Healer Syla",
        npcGiverPos  = Vector3.new(30, 5, -20),
        dialogue = {
            start   = "I'm running low on moonbloom herbs. They grow in the forest.",
            progress = "Keep gathering — I need more moonbloom.",
            complete = "Perfect! These will last us a while. Thank you.",
        },
        objectives = {
            { type = "Collect", target = "MoonbloomHerb", count = 8, description = "Collect 8 Moonbloom Herbs" },
        },
        rewards = {
            xp    = 80,
            gold  = 30,
            items = { "HealthPotion_x3" },
        },
    },

    QS002_LostScroll = {
        id           = "QS002_LostScroll",
        displayName  = "The Lost Scroll",
        description  = "Recover the Ancient Scroll stolen from the library.",
        category     = "Side",
        prerequisites = { "Q001_Awakening" },
        npcGiver     = "Scholar Aldric",
        npcGiverPos  = Vector3.new(-60, 5, 40),
        dialogue = {
            start   = "Those bandits took a priceless scroll from our archives!",
            progress = "The captain likely has it. Search their camp.",
            complete = "This scroll contains forbidden class knowledge. You have my thanks.",
        },
        objectives = {
            { type = "Kill",    target = "BanditCaptain", count = 1, description = "Defeat the Bandit Captain" },
            { type = "Collect", target = "AncientScroll", count = 1, description = "Recover the Ancient Scroll" },
        },
        rewards = {
            xp    = 200,
            gold  = 75,
            items = { "WoodStaff" },
        },
    },

    -- ──────────── CLASS QUESTS (unlock advanced abilities) ────────────
    QC001_OniRitual = {
        id           = "QC001_OniRitual",
        displayName  = "The Oni Ritual",
        description  = "Only an Oni. Prove your worth in the Trial of Flames.",
        category     = "Class",
        prerequisites = { "Q002_FirstBlood" },
        classRequired = "Oni",
        minLevel     = 10,
        npcGiver     = "Oni Elder Kazuma",
        npcGiverPos  = Vector3.new(400, 5, 300),
        dialogue = {
            start   = "You carry Oni blood, but have you the will to master it?",
            progress = "Complete the trial or be consumed.",
            complete = "You have survived. Inferno Roar is yours to command.",
        },
        objectives = {
            { type = "Kill",    target = "WolfSpirit", count = 10, description = "Slay 10 Wolf Spirits" },
            { type = "Survive", target = "TrialOfFlames", count = 1, description = "Survive the Trial of Flames" },
        },
        rewards = {
            xp    = 400,
            gold  = 100,
            abilityUnlock = "InfernoRoar",
        },
    },
}

function QuestDefinitions.get(questId)
    return QuestDefinitions.Quests[questId]
end

-- Return all quests a player is eligible for given their completed quests, level, class
function QuestDefinitions.getAvailable(completedIds, playerLevel, playerClass)
    local available = {}
    for id, quest in pairs(QuestDefinitions.Quests) do
        -- Check not already completed
        if not table.find(completedIds, id) then
            -- Check prerequisites
            local prereqsMet = true
            for _, prereq in ipairs(quest.prerequisites or {}) do
                if not table.find(completedIds, prereq) then
                    prereqsMet = false
                    break
                end
            end
            -- Check level
            local levelOk = not quest.minLevel or playerLevel >= quest.minLevel
            -- Check class
            local classOk = not quest.classRequired or quest.classRequired == playerClass
            if prereqsMet and levelOk and classOk then
                table.insert(available, quest)
            end
        end
    end
    return available
end

return QuestDefinitions
