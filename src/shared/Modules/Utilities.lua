-- Utilities.lua
-- General-purpose helper functions used across server and client.

local Utilities = {}

-- XP needed to reach a given level
function Utilities.xpForLevel(level, base, exponent)
    return math.floor(base * (level ^ exponent))
end

-- Clamp a value between min and max
function Utilities.clamp(value, min, max)
    return math.max(min, math.min(max, value))
end

-- Round a number to the nearest integer
function Utilities.round(n)
    return math.floor(n + 0.5)
end

-- Format a large number with commas: 1234567 → "1,234,567"
function Utilities.formatNumber(n)
    local s = tostring(math.floor(n))
    local result = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
    return result:gsub("^,", "")
end

-- Format seconds as MM:SS
function Utilities.formatTime(seconds)
    local m = math.floor(seconds / 60)
    local s = math.floor(seconds % 60)
    return string.format("%02d:%02d", m, s)
end

-- Deep-copy a table
function Utilities.deepCopy(original)
    local copy = {}
    for k, v in pairs(original) do
        if type(v) == "table" then
            copy[k] = Utilities.deepCopy(v)
        else
            copy[k] = v
        end
    end
    return copy
end

-- Check if a value exists in an array
function Utilities.contains(array, value)
    for _, v in ipairs(array) do
        if v == value then return true end
    end
    return false
end

-- Return all players within radius of a position
function Utilities.getPlayersInRadius(position, radius)
    local result = {}
    for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
        local character = player.Character
        if character then
            local root = character:FindFirstChild("HumanoidRootPart")
            if root and (root.Position - position).Magnitude <= radius then
                table.insert(result, player)
            end
        end
    end
    return result
end

-- Apply a tween-like lerp on a value
function Utilities.lerp(a, b, t)
    return a + (b - a) * t
end

return Utilities
