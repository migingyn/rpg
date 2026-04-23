-- Main.client.lua (StarterPlayerScripts)
-- Client entry point: waits for remotes, then boots UI and input handling.

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService  = game:GetService("UserInputService")
local RunService        = game:GetService("RunService")

local player  = Players.LocalPlayer
local mouse   = player:GetMouse()

-- Wait for remotes to be created by the server
local Remotes = ReplicatedStorage:WaitForChild("Remotes", 15)
if not Remotes then
    error("[Main.client] Remotes folder not found — is the server running?")
end

local RemoteConfig = require(ReplicatedStorage.Shared.Modules.RemoteConfig)

local function getEvent(name)
    return Remotes:WaitForChild(name, 10)
end
local function getFunction(name)
    return Remotes:WaitForChild(name, 10)
end

-- ──────────────────────────────────────
-- Load UI controller
-- ──────────────────────────────────────
local UIController = require(script.Parent.UI.UIController)
UIController.init(Remotes)

-- ──────────────────────────────────────
-- Fetch initial player data from server
-- ──────────────────────────────────────
local GetPlayerData = getFunction(RemoteConfig.Functions.GetPlayerData)
local playerData    = GetPlayerData:InvokeServer()

-- If no class yet, show class select screen
if not playerData or not playerData.class then
    UIController.showClassSelect()
end

-- ──────────────────────────────────────
-- INPUT: Melee Attack (Left Mouse Button / Mobile tap)
-- ──────────────────────────────────────
local PlayerAttack = getEvent(RemoteConfig.Events.PlayerAttack)
local lastAttackTime = 0
local ATTACK_COOLDOWN = 0.6

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end

    -- M1 / tap to attack
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        local now = tick()
        if (now - lastAttackTime) >= ATTACK_COOLDOWN then
            lastAttackTime = now
            PlayerAttack:FireServer()
        end
    end
end)

-- ──────────────────────────────────────
-- INPUT: Ability keys (1-4 for equipped abilities)
-- ──────────────────────────────calls────
local UseAbility = getEvent(RemoteConfig.Events.UseAbility)

local abilityKeys = {
    [Enum.KeyCode.One]   = 1,
    [Enum.KeyCode.Two]   = 2,
    [Enum.KeyCode.Three] = 3,
    [Enum.KeyCode.Four]  = 4,
}

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    local slot = abilityKeys[input.KeyCode]
    if slot and playerData and playerData.equippedAbilities then
        local abilityName = playerData.equippedAbilities[slot]
        if abilityName then
            UseAbility:FireServer(abilityName)
        end
    end
end)

-- ──────────────────────────────────────
-- Listen for server events → update UI
-- ──────────────────────────────────────
getEvent(RemoteConfig.Events.StatsUpdated).OnClientEvent:Connect(function(stats, statPoints, level, xp)
    playerData.stats      = stats
    playerData.statPoints = statPoints
    playerData.level      = level
    playerData.xp         = xp
    UIController.updateHUD(playerData)
end)

getEvent(RemoteConfig.Events.LevelUp).OnClientEvent:Connect(function(newLevel)
    playerData.level = newLevel
    UIController.onLevelUp(newLevel)
end)

getEvent(RemoteConfig.Events.ClassSelected).OnClientEvent:Connect(function(className, classDef)
    playerData.class = className
    UIController.onClassSelected(className, classDef)
end)

getEvent(RemoteConfig.Events.QuestProgress).OnClientEvent:Connect(function(questId, objectives)
    UIController.updateQuestProgress(questId, objectives)
end)

getEvent(RemoteConfig.Events.QuestCompleted).OnClientEvent:Connect(function(questId, rewards)
    UIController.onQuestCompleted(questId, rewards)
end)

getEvent(RemoteConfig.Events.AbilityCooldownSync).OnClientEvent:Connect(function(abilityName, cooldown)
    UIController.startAbilityCooldown(abilityName, cooldown)
end)

getEvent(RemoteConfig.Events.InventoryUpdated).OnClientEvent:Connect(function(inventory, equippedWeapon)
    playerData.inventory      = inventory
    playerData.equippedWeapon = equippedWeapon
    UIController.updateInventory(inventory, equippedWeapon)
end)

getEvent(RemoteConfig.Events.TakeDamage).OnClientEvent:Connect(function(enemyModel, amount)
    UIController.showDamageNumber(enemyModel, amount)
end)

getEvent(RemoteConfig.Events.Notification).OnClientEvent:Connect(function(message, notifType)
    UIController.showNotification(message, notifType)
end)

getEvent(RemoteConfig.Events.ZoneChanged).OnClientEvent:Connect(function(zoneName, zoneData)
    UIController.onZoneChanged(zoneName, zoneData)
end)

getEvent(RemoteConfig.Events.LuckyBlockResult).OnClientEvent:Connect(function(result)
    UIController.showLuckyBlockResult(result)
end)

print("[Main.client] Client initialized for", player.Name)
