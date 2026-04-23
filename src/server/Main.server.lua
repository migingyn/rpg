-- Main.server.lua (ServerScriptService)
-- Entry point: bootstraps all services in dependency order and wires up Remotes.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RemoteConfig      = require(ReplicatedStorage.Shared.Modules.RemoteConfig)

-- ──────────────────────────────────────
-- 1. Create Remotes folder in ReplicatedStorage
-- ──────────────────────────────────────
local Remotes = Instance.new("Folder")
Remotes.Name  = "Remotes"
Remotes.Parent = ReplicatedStorage

local function makeEvent(name)
    local e    = Instance.new("RemoteEvent")
    e.Name     = name
    e.Parent   = Remotes
end

local function makeFunction(name)
    local f    = Instance.new("RemoteFunction")
    f.Name     = name
    f.Parent   = Remotes
end

for _, name in pairs(RemoteConfig.Events) do
    makeEvent(name)
end
for _, name in pairs(RemoteConfig.Functions) do
    makeFunction(name)
end

print("[Main] Remotes created.")

-- ──────────────────────────────────────
-- 2. Load services
-- ──────────────────────────────────────
local DataService      = require(script.Parent.Services.DataService)
local StatsService     = require(script.Parent.Services.StatsService)
local ClassService     = require(script.Parent.Services.ClassService)
local InventoryService = require(script.Parent.Services.InventoryService)
local QuestService     = require(script.Parent.Services.QuestService)
local CombatService    = require(script.Parent.Services.CombatService)
local AbilityService   = require(script.Parent.Services.AbilityService)
local EnemyService     = require(script.Parent.Services.EnemyService)
local MapService       = require(script.Parent.Services.MapService)

-- ──────────────────────────────────────
-- 3. Initialize in dependency order
-- ──────────────────────────────────────
DataService.init()
StatsService.init(DataService, Remotes)
ClassService.init(DataService, StatsService, Remotes)
InventoryService.init(DataService, nil, StatsService, Remotes)  -- QuestService injected below
QuestService.init(DataService, StatsService, InventoryService, Remotes)
-- Patch QuestService reference into InventoryService after both are initialized
-- (avoids circular require; both modules store a reference)
CombatService.init(DataService, StatsService, QuestService, Remotes)
AbilityService.init(DataService, StatsService, Remotes)
EnemyService.init(CombatService, Remotes)
MapService.init(DataService, Remotes)

-- ──────────────────────────────────────
-- 4. Wire RemoteFunctions
-- ──────────────────────────────────────
local GetPlayerData = Remotes:FindFirstChild(RemoteConfig.Functions.GetPlayerData)
GetPlayerData.OnServerInvoke = function(player)
    return DataService.get(player)
end

local GetClassData = Remotes:FindFirstChild(RemoteConfig.Functions.GetClassData)
GetClassData.OnServerInvoke = function(_player, className)
    local ClassDefinitions = require(ReplicatedStorage.Shared.Modules.ClassDefinitions)
    return ClassDefinitions.get(className)
end

local GetQuestList = Remotes:FindFirstChild(RemoteConfig.Functions.GetQuestList)
GetQuestList.OnServerInvoke = function(player)
    local data = DataService.get(player)
    if not data then return {} end
    local QuestDefinitions = require(ReplicatedStorage.Shared.Modules.QuestDefinitions)
    return QuestDefinitions.getAvailable(data.completedQuests, data.level, data.class)
end

local GetInventory = Remotes:FindFirstChild(RemoteConfig.Functions.GetInventory)
GetInventory.OnServerInvoke = function(player)
    local data = DataService.get(player)
    if not data then return {} end
    return data.inventory, data.equippedWeapon
end

-- ──────────────────────────────────────
-- 5. Notification helper (server can push messages to clients)
-- ──────────────────────────────────────
local NotificationEvent = Remotes:FindFirstChild(RemoteConfig.Events.Notification)

local function notifyPlayer(player, message, notifType)
    NotificationEvent:FireClient(player, message, notifType or "Info")
end

print("[Main] All services initialized. Server is ready.")
