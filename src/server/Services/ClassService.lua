-- ClassService.lua (ServerScriptService/Services)
-- Handles class selection and initial stat/ability setup.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ClassDefinitions  = require(game.ReplicatedStorage.Shared.Modules.ClassDefinitions)
local AbilityDefinitions = require(game.ReplicatedStorage.Shared.Modules.AbilityDefinitions)
local RemoteConfig      = require(game.ReplicatedStorage.Shared.Modules.RemoteConfig)

local DataService, StatsService
local Remotes

local ClassService = {}

function ClassService.selectClass(player, className)
    local data = DataService.get(player)
    if not data then return false, "Data not loaded" end
    if data.class then return false, "Class already selected" end

    local classDef = ClassDefinitions.get(className)
    if not classDef then return false, "Unknown class: " .. tostring(className) end

    data.class = className

    -- Grant starting abilities
    data.unlockedAbilities = {}
    for _, abilityName in ipairs(classDef.abilities) do
        table.insert(data.unlockedAbilities, abilityName)
    end
    -- Equip first three abilities by default
    data.equippedAbilities = {}
    for i = 1, math.min(3, #data.unlockedAbilities) do
        data.equippedAbilities[i] = data.unlockedAbilities[i]
    end

    -- Apply class base stats
    for stat, value in pairs(classDef.baseStats) do
        data.stats[stat] = value
    end

    StatsService.recalculate(player)

    -- Fire class-selected event to client
    Remotes:FindFirstChild(RemoteConfig.Events.ClassSelected):FireClient(player, className, classDef)

    -- Notify all (for aura/cosmetic broadcast)
    -- TODO: replicate cosmetics to other clients via AllClients fire if desired

    print("[ClassService]", player.Name, "selected class:", className)
    return true
end

-- Called when a player's character respawns — reapply class cosmetics
function ClassService.applyClassCosmetics(player)
    local data = DataService.get(player)
    if not data or not data.class then return end

    local classDef = ClassDefinitions.get(data.class)
    if not classDef then return end

    -- TODO: apply aura particle to HumanoidRootPart
    -- local character = player.Character
    -- local root = character and character:FindFirstChild("HumanoidRootPart")
    -- if root then
    --     local aura = ReplicatedStorage:FindFirstChild(classDef.auraEffect)
    --     if aura then aura:Clone().Parent = root end
    -- end
end

function ClassService.init(dataService, statsService, remotesFolder)
    DataService  = dataService
    StatsService = statsService
    Remotes      = remotesFolder

    -- Listen for class selection from client
    local selectEvent = Remotes:FindFirstChild(RemoteConfig.Events.SelectClass)
    selectEvent.OnServerEvent:Connect(function(player, className)
        ClassService.selectClass(player, className)
    end)

    Players.PlayerAdded:Connect(function(player)
        player.CharacterAdded:Connect(function()
            task.wait(0.5)
            ClassService.applyClassCosmetics(player)
        end)
    end)

    print("[ClassService] Initialized.")
end

return ClassService
