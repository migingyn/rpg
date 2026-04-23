# Mythology RPG — Rojo Project

Open-world mythological RPG/bandit-beater built with **Luau** and a **Rojo** project structure.

---

## File Tree

```
rpg/
├── default.project.json          ← Rojo config
└── src/
    ├── server/
    │   ├── Main.server.lua        ← Server entry point (bootstraps all services)
    │   └── Services/
    │       ├── DataService.lua    ← DataStore save/load
    │       ├── StatsService.lua   ← Leveling, XP, stat allocation
    │       ├── ClassService.lua   ← Class selection & cosmetics
    │       ├── CombatService.lua  ← Server-auth melee hit detection
    │       ├── AbilityService.lua ← Ability resolution, cooldowns, buffs
    │       ├── QuestService.lua   ← Quest progress & rewards
    │       ├── InventoryService.lua ← Item management & equip
    │       ├── EnemyService.lua   ← NPC AI (patrol/chase/attack/respawn)
    │       └── MapService.lua     ← Zones, portals, teleportation
    ├── client/
    │   ├── Main.client.lua        ← Client entry point & input handling
    │   └── UI/
    │       ├── UIController.lua   ← Central UI manager
    │       ├── HUD.lua            ← HP/MP/SP bars, level, XP
    │       ├── ClassSelectUI.lua  ← Full-screen class picker
    │       ├── AbilityUI.lua      ← 4 ability slots with cooldown overlays
    │       ├── QuestUI.lua        ← Active quest tracker panel
    │       ├── StatsUI.lua        ← Stat sheet + allocation buttons
    │       ├── InventoryUI.lua    ← Grid inventory + equip
    │       ├── MapUI.lua          ← Zone list + travel buttons
    │       └── GamepassUI.lua     ← Gamepass shop + Lucky Block
    └── shared/
        └── Modules/
            ├── Constants.lua        ← Game-wide tuning values
            ├── Utilities.lua        ← Helper functions
            ├── RemoteConfig.lua     ← Single source of truth for Remote names
            ├── ClassDefinitions.lua ← All 8 mythological classes
            ├── AbilityDefinitions.lua ← All class abilities
            ├── WeaponDefinitions.lua  ← All weapons + rarity
            ├── EnemyDefinitions.lua   ← All enemy types + loot tables
            └── QuestDefinitions.lua   ← All quests + objectives + rewards
```

### Where scripts land after Rojo sync

| Source path | Roblox location |
|---|---|
| `src/server/` | `ServerScriptService` |
| `src/client/` | `StarterPlayer/StarterPlayerScripts` |
| `src/shared/` | `ReplicatedStorage/Shared` |

---

## Classes

| Class | Element | Difficulty |
|---|---|---|
| Demigod | Lightning | Beginner |
| Oni | Fire | Intermediate |
| Valkyrie | Holy | Intermediate |
| Kitsune | Arcane | Advanced |
| Titan | Earth | Beginner |
| Dragonborn | Dragon | Advanced |
| Angel | Light | Intermediate |
| Demon | Darkness | Advanced |

---

## Getting Started with Rojo

### 1. Install Rojo

```bash
# Via Aftman (recommended)
aftman install

# Or via cargo
cargo install rojo
```

Or download the binary from [rojo.space](https://rojo.space).

### 2. Install the Rojo Studio Plugin

In Roblox Studio, go to **Plugins → Manage Plugins** and install **Rojo** from the marketplace, or use the `.rbxm` release from the Rojo GitHub.

### 3. Start the Rojo dev server

```bash
cd /path/to/rpg
rojo serve
```

You'll see:
```
Rojo server listening on port 34872
```

### 4. Connect Roblox Studio

Open Roblox Studio with a blank place.
Click the **Rojo** plugin button → **Connect** → it will auto-detect localhost:34872.

All scripts sync instantly on save.

### 5. Test the game

- Press **Play** in Studio (server + client both run locally).
- A new player will be prompted with the class selection screen.
- After choosing a class, the HUD appears.
- Place enemy models in `workspace/Enemies`, set their `EnemyType` attribute to a key in `EnemyDefinitions` (e.g., `"BanditGrunt"`), and they will be picked up by `EnemyService` automatically.
- Place `BasePart`s with tag `Portal` and attribute `PortalZone = "BanditOutskirts"` to create travel portals.

---

## Expanding the Game

| Task | Where to edit |
|---|---|
| Add a new class | `ClassDefinitions.lua` + `AbilityDefinitions.lua` |
| Add a new ability | `AbilityDefinitions.lua` + resolve logic in `AbilityService` |
| Add a new weapon | `WeaponDefinitions.lua` |
| Add a new enemy | `EnemyDefinitions.lua` + place a Model in `workspace/Enemies` |
| Add a new quest | `QuestDefinitions.lua` |
| Add a new zone / dimension | `MapService.lua` `Zones` table |
| Configure gamepass IDs | `Constants.lua` `GAMEPASS_IDS` |
| Configure dev product IDs | `Constants.lua` `DEVPRODUCT_IDS` |

---

## TODOs (MVP → Full Game)

- [ ] Attach particle VFX assets for class auras and ability effects
- [ ] Build out the workspace map with terrain, towns, enemy zones, portals
- [ ] Implement projectile hit detection in `AbilityService`
- [ ] Add stamina drain on sprint / dodge in client input handler
- [ ] Wire `AllocateStat` RemoteEvent from `StatsUI` → `StatsService`
- [ ] Implement `MapService.isInSafeZone()` with proper volume detection
- [ ] Add NPC interaction system (proximity prompts) for quest givers
- [ ] Set real gamepass/dev product IDs in `Constants.lua`
- [ ] Add mobile UI (virtual joystick, on-screen ability buttons)
- [ ] Add character customization UI (cosmetics from `ClassDefinitions`)
- [ ] Implement loot drop spawning in `EnemyService`
- [ ] Boss phase 2 triggers in `EnemyService`
