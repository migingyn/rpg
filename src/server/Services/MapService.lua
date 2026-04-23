-- MapService.lua (ServerScriptService/Services)
-- Handles zones, portals, safe zones, and dimension teleportation.

local Players         = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")

local Constants    = require(game.ReplicatedStorage.Shared.Modules.Constants)
local RemoteConfig = require(game.ReplicatedStorage.Shared.Modules.RemoteConfig)

local DataService
local Remotes

local MapService = {}

-- Zone definitions: name, level requirement, description, placeId (0 = same server)
MapService.Zones = {
    StartingVillage = {
        displayName  = "Starting Village",
        description  = "A peaceful village. Safe for new adventurers.",
        minLevel     = 0,
        isSafeZone   = true,
        placeId      = 0,
        spawnPos     = Vector3.new(0, 5, 0),
    },
    BanditOutskirts = {
        displayName  = "Bandit Outskirts",
        description  = "Roving bandits plague these fields.",
        minLevel     = 1,
        isSafeZone   = false,
        placeId      = 0,
        spawnPos     = Vector3.new(200, 5, 50),
    },
    EnchantedForest = {
        displayName  = "Enchanted Forest",
        description  = "Ancient magic flows through these trees.",
        minLevel     = 10,
        isSafeZone   = false,
        placeId      = 0,
        spawnPos     = Vector3.new(500, 5, 300),
    },
    OniTemple = {
        displayName  = "Oni Temple",
        description  = "Sacred grounds of the Oni clan.",
        minLevel     = 20,
        isSafeZone   = false,
        placeId      = 0,
        spawnPos     = Vector3.new(800, 5, 600),
    },
    CelestialDimension = {
        displayName  = "Celestial Dimension",
        description  = "A heavenly realm accessible through a divine portal.",
        minLevel     = 50,
        isSafeZone   = false,
        placeId      = 0, -- TODO: set to actual Place ID for separate server
        spawnPos     = Vector3.new(0, 500, 0),
    },
    InfernalRealm = {
        displayName  = "Infernal Realm",
        description  = "The demon dimension. Survive if you can.",
        minLevel     = 80,
        isSafeZone   = false,
        placeId      = 0, -- TODO: set to actual Place ID
        spawnPos     = Vector3.new(0, -500, 0),
    },
}

-- Track which zone each player is currently in
local playerZones = {}

function MapService.getZone(zoneName)
    return MapService.Zones[zoneName]
end

-- Teleport a player to a zone (within same place or TeleportService for separate places)
function MapService.teleportToZone(player, zoneName)
    local data = DataService.get(player)
    if not data then return false, "Data not loaded" end

    local zone = MapService.Zones[zoneName]
    if not zone then return false, "Unknown zone" end

    -- Level gate
    if data.level < zone.minLevel then
        return false, "Requires level " .. zone.minLevel
    end

    -- If separate place, use TeleportService
    if zone.placeId and zone.placeId > 0 then
        local ok, err = pcall(function()
            TeleportService:TeleportAsync(zone.placeId, { player })
        end)
        if not ok then
            warn("[MapService] TeleportAsync failed:", err)
            return false, "Teleport failed"
        end
        return true
    end

    -- Same place: move character
    local character = player.Character
    local root      = character and character:FindFirstChild("HumanoidRootPart")
    if root then
        root.CFrame = CFrame.new(zone.spawnPos + Vector3.new(0, 3, 0))
    end

    playerZones[player.UserId] = zoneName
    Remotes:FindFirstChild(RemoteConfig.Events.ZoneChanged):FireClient(player, zoneName, zone)
    return true
end

-- Scan workspace for Portal parts tagged with the portal tag
function MapService.setupPortals()
    local function connectPortal(part)
        if not part:GetAttribute("PortalZone") then return end
        local zoneName = part:GetAttribute("PortalZone")

        part.Touched:Connect(function(hit)
            local character = hit.Parent
            local player    = Players:GetPlayerFromCharacter(character)
            if not player then return end

            MapService.teleportToZone(player, zoneName)
        end)
    end

    -- Scan existing tagged parts
    for _, desc in ipairs(workspace:GetDescendants()) do
        if desc:IsA("BasePart") and desc:HasTag(Constants.PORTAL_TAG) then
            connectPortal(desc)
        end
    end

    workspace.DescendantAdded:Connect(function(desc)
        if desc:IsA("BasePart") and desc:HasTag(Constants.PORTAL_TAG) then
            connectPortal(desc)
        end
    end)
end

-- Mark safe zones: disable damage inside parts tagged SafeZone
function MapService.setupSafeZones()
    -- Safe zone logic: CombatService checks this before applying player damage
    -- TODO: tag safe zone volumes in workspace and expose a lookup function
    -- MapService.isInSafeZone(position) → bool
end

function MapService.isInSafeZone(position)
    -- TODO: check against safe zone volume bounding boxes
    return false
end

function MapService.init(dataService, remotesFolder)
    DataService = dataService
    Remotes     = remotesFolder

    -- Handle teleport requests from client (e.g., map UI)
    local teleportEvent = Remotes:FindFirstChild(RemoteConfig.Events.TeleportRequest)
    teleportEvent.OnServerEvent:Connect(function(player, zoneName)
        MapService.teleportToZone(player, zoneName)
    end)

    MapService.setupPortals()
    MapService.setupSafeZones()

    Players.PlayerRemoving:Connect(function(player)
        playerZones[player.UserId] = nil
    end)

    print("[MapService] Initialized.")
end

return MapService
