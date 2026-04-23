-- QuestService.lua (ServerScriptService/Services)
-- Tracks quest progress, triggers completion, and awards rewards.

local Players = game:GetService("Players")

local QuestDefinitions = require(game.ReplicatedStorage.Shared.Modules.QuestDefinitions)
local RemoteConfig     = require(game.ReplicatedStorage.Shared.Modules.RemoteConfig)
local Utilities        = require(game.ReplicatedStorage.Shared.Modules.Utilities)

local DataService, StatsService, InventoryService
local Remotes

local QuestService = {}

-- Check if all objectives are complete and award rewards if so
local function checkQuestCompletion(player, questId)
    local data = DataService.get(player)
    if not data then return end

    local progress = data.activeQuests[questId]
    if not progress then return end

    local questDef = QuestDefinitions.get(questId)
    if not questDef then return end

    for i, obj in ipairs(questDef.objectives) do
        local prog = progress.objectives[i] or 0
        if prog < obj.count then return end -- not done yet
    end

    -- All objectives done — complete the quest
    data.activeQuests[questId]  = nil
    table.insert(data.completedQuests, questId)

    local rewards = questDef.rewards
    if rewards then
        if rewards.xp    then StatsService.awardXP(player, rewards.xp) end
        if rewards.gold  then data.gold = data.gold + rewards.gold end
        if rewards.skillPoints then
            data.statPoints = data.statPoints + rewards.skillPoints
        end
        if rewards.items then
            for _, itemName in ipairs(rewards.items) do
                InventoryService.addItem(player, itemName, 1)
            end
        end
        if rewards.abilityUnlock then
            if not Utilities.contains(data.unlockedAbilities, rewards.abilityUnlock) then
                table.insert(data.unlockedAbilities, rewards.abilityUnlock)
            end
        end
    end

    Remotes:FindFirstChild(RemoteConfig.Events.QuestCompleted):FireClient(player, questId, rewards)
end

-- Accept a quest
function QuestService.acceptQuest(player, questId)
    local data = DataService.get(player)
    if not data then return false end

    if data.activeQuests[questId] then return false, "Already active" end
    if Utilities.contains(data.completedQuests, questId) then return false, "Already completed" end

    local questDef = QuestDefinitions.get(questId)
    if not questDef then return false, "Unknown quest" end

    -- Check prerequisites and eligibility
    local available = QuestDefinitions.getAvailable(data.completedQuests, data.level, data.class)
    local eligible  = false
    for _, q in ipairs(available) do
        if q.id == questId then eligible = true; break end
    end
    if not eligible then return false, "Not eligible" end

    -- Initialize objective progress
    local objectives = {}
    for i = 1, #questDef.objectives do
        objectives[i] = 0
    end
    data.activeQuests[questId] = { objectives = objectives }

    Remotes:FindFirstChild(RemoteConfig.Events.QuestProgress):FireClient(player, questId, objectives)
    return true
end

-- Called by CombatService when an enemy is killed
function QuestService.onKill(player, enemyType)
    local data = DataService.get(player)
    if not data then return end

    for questId, progress in pairs(data.activeQuests) do
        local questDef = QuestDefinitions.get(questId)
        if questDef then
            for i, obj in ipairs(questDef.objectives) do
                if obj.type == "Kill" and obj.target == enemyType then
                    progress.objectives[i] = (progress.objectives[i] or 0) + 1
                    Remotes:FindFirstChild(RemoteConfig.Events.QuestProgress)
                        :FireClient(player, questId, progress.objectives)
                    checkQuestCompletion(player, questId)
                end
            end
        end
    end
end

-- Called by InventoryService when an item is collected
function QuestService.onCollect(player, itemName)
    local data = DataService.get(player)
    if not data then return end

    for questId, progress in pairs(data.activeQuests) do
        local questDef = QuestDefinitions.get(questId)
        if questDef then
            for i, obj in ipairs(questDef.objectives) do
                if obj.type == "Collect" and obj.target == itemName then
                    progress.objectives[i] = (progress.objectives[i] or 0) + 1
                    Remotes:FindFirstChild(RemoteConfig.Events.QuestProgress)
                        :FireClient(player, questId, progress.objectives)
                    checkQuestCompletion(player, questId)
                end
            end
        end
    end
end

-- Called when a player talks to an NPC
function QuestService.onTalkTo(player, npcName)
    local data = DataService.get(player)
    if not data then return end

    for questId, progress in pairs(data.activeQuests) do
        local questDef = QuestDefinitions.get(questId)
        if questDef then
            for i, obj in ipairs(questDef.objectives) do
                if obj.type == "TalkTo" and obj.target == npcName then
                    if (progress.objectives[i] or 0) < obj.count then
                        progress.objectives[i] = (progress.objectives[i] or 0) + 1
                        Remotes:FindFirstChild(RemoteConfig.Events.QuestProgress)
                            :FireClient(player, questId, progress.objectives)
                        checkQuestCompletion(player, questId)
                    end
                end
            end
        end
    end
end

function QuestService.init(dataService, statsService, inventoryService, remotesFolder)
    DataService      = dataService
    StatsService     = statsService
    InventoryService = inventoryService
    Remotes          = remotesFolder

    local acceptEvent = Remotes:FindFirstChild(RemoteConfig.Events.AcceptQuest)
    acceptEvent.OnServerEvent:Connect(function(player, questId)
        QuestService.acceptQuest(player, questId)
    end)

    print("[QuestService] Initialized.")
end

return QuestService
