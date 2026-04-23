-- EnemyService.lua (ServerScriptService/Services)
-- Spawns and manages enemy AI: patrol, chase, attack, respawn.
-- Enemies live in workspace.Enemies and have Humanoid models.

local RunService       = game:GetService("RunService")
local Players          = game:GetService("Players")

local EnemyDefinitions = require(game.ReplicatedStorage.Shared.Modules.EnemyDefinitions)
local Utilities        = require(game.ReplicatedStorage.Shared.Modules.Utilities)
local RemoteConfig     = require(game.ReplicatedStorage.Shared.Modules.RemoteConfig)

local CombatService
local Remotes

local EnemyService = {}

-- Active enemy instances: { [model] = { def, state, target, spawnPos, respawnTime } }
local enemies = {}

-- States
local STATE_IDLE      = "Idle"
local STATE_PATROL    = "Patrol"
local STATE_CHASE     = "Chase"
local STATE_ATTACK    = "Attack"
local STATE_DEAD      = "Dead"

-- Find the nearest player within detectionRange, or nil
local function findTarget(enemyRoot, detectionRange)
    local nearest, nearestDist = nil, detectionRange
    for _, player in ipairs(Players:GetPlayers()) do
        local char = player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root then
            local dist = (root.Position - enemyRoot.Position).Magnitude
            if dist < nearestDist then
                nearest     = player
                nearestDist = dist
            end
        end
    end
    return nearest
end

-- Move enemy toward a world position
local function moveTo(humanoid, targetPos)
    humanoid:MoveTo(targetPos)
end

-- Core AI tick for a single enemy
local function tickEnemy(model, state)
    local humanoid = model:FindFirstChildOfClass("Humanoid")
    local root     = model:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root or humanoid.Health <= 0 then
        state.aiState = STATE_DEAD
        return
    end

    local def = state.def
    local now = tick()

    if state.aiState == STATE_DEAD then return end

    local target = findTarget(root, def.detectionRange)

    if state.aiState == STATE_PATROL or state.aiState == STATE_IDLE then
        if target then
            state.aiState = STATE_CHASE
            state.target  = target
        else
            -- Simple patrol: move toward a random offset of spawn position
            if not state.patrolTarget or (root.Position - state.patrolTarget).Magnitude < 3 then
                local offset = Vector3.new(
                    math.random(-20, 20), 0, math.random(-20, 20)
                )
                state.patrolTarget = state.spawnPos + offset
            end
            humanoid.WalkSpeed = def.speed * 0.5
            moveTo(humanoid, state.patrolTarget)
        end

    elseif state.aiState == STATE_CHASE then
        if not target then
            -- Lost target — return to spawn
            state.aiState  = STATE_PATROL
            state.target   = nil
            moveTo(humanoid, state.spawnPos)
            return
        end
        local targetChar = target.Character
        local targetRoot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
        if not targetRoot then state.aiState = STATE_PATROL; return end

        local dist = (targetRoot.Position - root.Position).Magnitude
        humanoid.WalkSpeed = def.speed

        if dist <= def.attackRange then
            state.aiState = STATE_ATTACK
        else
            moveTo(humanoid, targetRoot.Position)
        end

    elseif state.aiState == STATE_ATTACK then
        local targetChar = state.target and state.target.Character
        local targetRoot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
        if not targetRoot then state.aiState = STATE_PATROL; return end

        local dist = (targetRoot.Position - root.Position).Magnitude
        if dist > def.attackRange * 1.5 then
            state.aiState = STATE_CHASE
            return
        end

        -- Check attack cooldown
        if not state.lastAttack or (now - state.lastAttack) >= def.attackCooldown then
            state.lastAttack = now
            -- Deal damage to player
            if CombatService then
                CombatService.damagePlayer(state.target, def.damage)
            end
        end
    end
end

-- Register an enemy model found in workspace.Enemies
function EnemyService.registerEnemy(model)
    local enemyType = model:GetAttribute("EnemyType")
    if not enemyType then return end

    local def = EnemyDefinitions.get(enemyType)
    if not def then
        warn("[EnemyService] Unknown enemy type:", enemyType)
        return
    end

    local humanoid = model:FindFirstChildOfClass("Humanoid")
    local root     = model:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root then return end

    -- Apply stats
    humanoid.MaxHealth = def.health
    humanoid.Health    = def.health
    humanoid.WalkSpeed = def.speed
    model:SetAttribute("Defense", def.defense)
    model:SetAttribute("XPReward", def.xpReward)

    local spawnPos = root.Position
    local state = {
        def          = def,
        aiState      = def.behaviorType == "Stationary" and STATE_IDLE or STATE_PATROL,
        target       = nil,
        spawnPos     = spawnPos,
        patrolTarget = spawnPos,
        lastAttack   = 0,
    }
    enemies[model] = state

    -- Handle death and respawn
    humanoid.Died:Connect(function()
        state.aiState = STATE_DEAD
        -- Roll loot
        local loot = EnemyDefinitions.rollLoot(enemyType)
        -- TODO: spawn loot parts in workspace near spawnPos

        -- Notify clients
        if Remotes then
            Remotes:FindFirstChild(RemoteConfig.Events.EnemyDied):FireAllClients(model)
        end

        -- Respawn
        local respawnDelay = def.respawnTime or 30
        task.delay(respawnDelay, function()
            if model and model.Parent then
                humanoid.Health = humanoid.MaxHealth
                root.CFrame     = CFrame.new(spawnPos)
                state.aiState   = def.behaviorType == "Stationary" and STATE_IDLE or STATE_PATROL
                state.target    = nil
            end
        end)
    end)
end

-- Scan workspace.Enemies for pre-placed enemy models
function EnemyService.scanWorkspace()
    local folder = workspace:FindFirstChild("Enemies")
    if not folder then
        -- Create folder if missing
        folder = Instance.new("Folder")
        folder.Name = "Enemies"
        folder.Parent = workspace
        print("[EnemyService] Created workspace.Enemies folder.")
        return
    end

    for _, child in ipairs(folder:GetChildren()) do
        EnemyService.registerEnemy(child)
    end

    -- Watch for dynamically added enemies
    folder.ChildAdded:Connect(function(child)
        task.wait(0.1)
        EnemyService.registerEnemy(child)
    end)
end

function EnemyService.init(combatService, remotesFolder)
    CombatService = combatService
    Remotes       = remotesFolder

    EnemyService.scanWorkspace()

    -- Main AI update loop (every 0.25s)
    task.spawn(function()
        while true do
            task.wait(0.25)
            for model, state in pairs(enemies) do
                if not model or not model.Parent then
                    enemies[model] = nil
                else
                    local ok, err = pcall(tickEnemy, model, state)
                    if not ok then warn("[EnemyService] AI error:", err) end
                end
            end
        end
    end)

    print("[EnemyService] Initialized.")
end

return EnemyService
