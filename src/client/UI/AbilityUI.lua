-- AbilityUI.lua
-- Shows 4 equipped ability slots with icons, names, and cooldown overlays.

local TweenService     = game:GetService("TweenService")
local AbilityDefinitions = require(game.ReplicatedStorage.Shared.Modules.AbilityDefinitions)

local AbilityUI = {}

local gui, slots
local SLOT_SIZE   = 60
local SLOT_PAD    = 8
local NUM_SLOTS   = 4

-- Track active cooldowns: { [abilityName] = endTime }
local cooldowns = {}

function AbilityUI.init(playerGui, _remotes)
    gui = Instance.new("ScreenGui")
    gui.Name         = "AbilityUI"
    gui.ResetOnSpawn = false
    gui.Parent       = playerGui

    local container = Instance.new("Frame")
    container.Size             = UDim2.new(0, (SLOT_SIZE + SLOT_PAD) * NUM_SLOTS - SLOT_PAD, 0, SLOT_SIZE)
    container.Position         = UDim2.new(0.5, -((SLOT_SIZE + SLOT_PAD) * NUM_SLOTS - SLOT_PAD) / 2, 1, -80)
    container.BackgroundTransparency = 1
    container.Parent           = gui

    slots = {}
    for i = 1, NUM_SLOTS do
        local slotFrame = Instance.new("Frame")
        slotFrame.Size             = UDim2.new(0, SLOT_SIZE, 0, SLOT_SIZE)
        slotFrame.Position         = UDim2.new(0, (i - 1) * (SLOT_SIZE + SLOT_PAD), 0, 0)
        slotFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
        slotFrame.BorderSizePixel  = 0
        slotFrame.Name             = "Slot_" .. i
        slotFrame.Parent           = container

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 6)
        corner.Parent       = slotFrame

        -- Keybind label
        local keyLabel = Instance.new("TextLabel")
        keyLabel.Size             = UDim2.new(0, 18, 0, 18)
        keyLabel.Position         = UDim2.new(0, 3, 0, 3)
        keyLabel.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
        keyLabel.BackgroundTransparency = 0.2
        keyLabel.BorderSizePixel  = 0
        keyLabel.Text             = tostring(i)
        keyLabel.TextColor3       = Color3.fromRGB(180, 180, 180)
        keyLabel.Font             = Enum.Font.GothamBold
        keyLabel.TextSize         = 10
        keyLabel.ZIndex           = 3
        keyLabel.Parent           = slotFrame
        Instance.new("UICorner", keyLabel).CornerRadius = UDim.new(0, 3)

        -- Ability name
        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size             = UDim2.new(1, -4, 0, 16)
        nameLabel.Position         = UDim2.new(0, 2, 1, -18)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text             = ""
        nameLabel.TextColor3       = Color3.new(1, 1, 1)
        nameLabel.Font             = Enum.Font.Gotham
        nameLabel.TextSize         = 9
        nameLabel.TextWrapped      = true
        nameLabel.ZIndex           = 3
        nameLabel.Parent           = slotFrame

        -- Cooldown overlay
        local overlay = Instance.new("Frame")
        overlay.Size             = UDim2.new(1, 0, 1, 0)
        overlay.BackgroundColor3 = Color3.new(0, 0, 0)
        overlay.BackgroundTransparency = 0.4
        overlay.BorderSizePixel  = 0
        overlay.Visible          = false
        overlay.ZIndex           = 2
        overlay.Name             = "CooldownOverlay"
        overlay.Parent           = slotFrame
        Instance.new("UICorner", overlay).CornerRadius = UDim.new(0, 6)

        local cooldownLabel = Instance.new("TextLabel")
        cooldownLabel.Size             = UDim2.new(1, 0, 1, 0)
        cooldownLabel.BackgroundTransparency = 1
        cooldownLabel.Text             = ""
        cooldownLabel.TextColor3       = Color3.new(1, 1, 1)
        cooldownLabel.Font             = Enum.Font.GothamBold
        cooldownLabel.TextScaled       = true
        cooldownLabel.ZIndex           = 3
        cooldownLabel.Parent           = overlay

        slots[i] = {
            frame     = slotFrame,
            nameLabel = nameLabel,
            overlay   = overlay,
            cdLabel   = cooldownLabel,
            ability   = nil,
        }
    end
end

-- Set which abilities are in each slot (called when playerData loads)
function AbilityUI.setEquipped(equippedAbilities)
    for i, slot in ipairs(slots) do
        local abilityName = equippedAbilities and equippedAbilities[i]
        slot.ability      = abilityName
        if abilityName then
            local def = AbilityDefinitions.get(abilityName)
            slot.nameLabel.Text = def and def.displayName or abilityName
        else
            slot.nameLabel.Text = ""
        end
    end
end

-- Start cooldown animation for a given ability
function AbilityUI.startCooldown(abilityName, duration)
    local endTime = tick() + duration
    cooldowns[abilityName] = endTime

    for _, slot in ipairs(slots) do
        if slot.ability == abilityName then
            slot.overlay.Visible = true
            local startTime = tick()

            -- Update loop
            task.spawn(function()
                while tick() < endTime do
                    local remaining = endTime - tick()
                    slot.cdLabel.Text = string.format("%.1f", remaining)
                    -- Shrink overlay from top as cooldown drains
                    local ratio = remaining / duration
                    slot.overlay.Size     = UDim2.new(1, 0, ratio, 0)
                    slot.overlay.Position = UDim2.new(0, 0, 1 - ratio, 0)
                    task.wait(0.05)
                end
                slot.overlay.Visible  = false
                slot.overlay.Size     = UDim2.new(1, 0, 1, 0)
                slot.overlay.Position = UDim2.new(0, 0, 0, 0)
                slot.cdLabel.Text     = ""
                cooldowns[abilityName] = nil
            end)
        end
    end
end

function AbilityUI.show() gui.Enabled = true end
function AbilityUI.hide() gui.Enabled = false end

return AbilityUI
