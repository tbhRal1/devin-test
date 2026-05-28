# Car Clicker Tycoon 🏎️

A Roblox clicker game themed around cars! Click to earn cash, upgrade your car parts, test your car's distance, hatch pets from eggs, climb the skill tree, and rebirth for massive multipliers.

## Game Systems

### 🔧 Car Parts Progression
Eight upgradeable car parts, each with unique bonuses:

| Part | Click Bonus | Distance Bonus | Special |
|------|-------------|----------------|---------|
| **Engine** | +1/lv flat | +5/lv flat | Core power |
| **Tires** | +1%/lv mult | +8/lv flat | Grip |
| **Transmission** | +2%/lv mult | +1%/lv mult | Smooth shifting |
| **Suspension** | — | +15/lv + 2%/lv | Bump absorption |
| **Nitro** | — | +5%/lv mult | Boost (max lv 50) |
| **Body Kit** | +2/lv + 1%/lv | +10/lv + 1%/lv | Aero |
| **Exhaust** | +1/lv + 0.5%/lv | +3/lv + 0.5%/lv | Flow |
| **Turbocharger** | +5/lv + 3%/lv | +20/lv + 3%/lv | Forced induction (max lv 30) |

Each part has exponential cost scaling. Economy skill tree nodes can reduce costs.

### 🏁 Distance Testing
- Click **"Start Distance Test"** to send your car on a test run
- Distance is calculated from all your car part upgrades and multipliers
- Earn **Stars** based on distance traveled (0.5 stars per stud)
- 15-second cooldown between tests (reducible via skill tree)
- Stars are the **only** currency for opening eggs

### 🥚 Pets & Eggs
Open eggs using Stars earned from distance testing:

| Egg | Star Cost | Rebirth Req | Best Drop |
|-----|-----------|-------------|-----------|
| Basic Egg | 10 | 0 | Mustang (Rare) |
| Sport Egg | 50 | 0 | Ferrari (Epic) |
| Exotic Egg | 200 | 3 | F1 Racer (Mythical) |
| Hyper Egg | 1,000 | 10 | Hypercar X (Mythical) |
| Mythical Egg | 5,000 | 25 | Hypercar X (Mythical) |

**Pet Rarities:** Common → Uncommon → Rare → Epic → Legendary → Mythical

Pets provide multipliers when equipped:
- Click Multiplier
- Cash Multiplier
- Star Multiplier
- Distance Multiplier

Equip up to 3 pets (expandable to 5 via rebirth milestones). Inventory holds 50 pets max.

### 🌟 Skill Tree
Four branches with interconnected skill nodes:

- **Power** — Click power, critical strike chance (3x damage)
- **Speed** — Distance bonuses, test cooldown reduction
- **Luck** — Better pet rarity drops, star earnings
- **Economy** — Cash multipliers, upgrade cost reduction

Earn skill points from leveling up (1 SP/level) and rebirths (5+ SP each).

### 🔄 Rebirths
Reset your cash, car parts, level, and XP in exchange for:
- **Permanent earnings multiplier** (+25% per rebirth)
- **Skill points** (5 + bonus per rebirth)
- **Milestone unlocks**

**Milestones:**
| Rebirth | Unlock |
|---------|--------|
| 1 | Auto-Clicker (1 click/sec) |
| 3 | Exotic Egg |
| 5 | +1 Pet Slot |
| 10 | Hyper Egg |
| 15 | +1 Pet Slot |
| 20 | Permanent 2x Stars |
| 25 | Mythical Egg |
| 50 | Permanent 3x Click |
| 75 | Golden Aura + 5x Earnings |
| 100 | Max Prestige + 10x Earnings |

**Persists through rebirth:** Stars, Pets, Equipped Pets, Skill Tree, Milestones

## Project Structure

```
default.project.json          -- Rojo project config
src/
├── ReplicatedStorage/
│   ├── Events/
│   │   └── init.lua          -- RemoteEvents & RemoteFunctions
│   └── Modules/
│       ├── GameConfig.lua    -- Global settings & formatting
│       ├── CarPartsConfig.lua-- Car part definitions & formulas
│       ├── PetsConfig.lua    -- Pets, eggs, drop tables
│       ├── SkillTreeConfig.lua-- Skill tree nodes & branches
│       └── RebirthConfig.lua -- Rebirth formulas & milestones
├── ServerScriptService/
│   ├── DataManager.server.lua-- Player data persistence (DataStore)
│   └── GameServer.server.lua -- All server game logic
├── StarterGui/
│   └── MainUI.client.lua     -- Full game UI (programmatic)
└── StarterPlayerScripts/
    └── GameClient.client.lua -- Client controller & API
```

## Setup

### Prerequisites
- [Rojo](https://rojo.space/) (v7+) for syncing to Roblox Studio
- Roblox Studio

### Installation
1. Clone this repository
2. Install Rojo: `aftman add rojo-rbx/rojo`
3. Start the Rojo dev server: `rojo serve`
4. In Roblox Studio, connect via the Rojo plugin
5. Play-test in Studio

### Without Rojo
You can manually copy each `.lua` file into the corresponding Roblox service in Studio:
- `src/ServerScriptService/*.server.lua` → ServerScriptService (as Scripts)
- `src/ReplicatedStorage/**/*.lua` → ReplicatedStorage (as ModuleScripts)
- `src/StarterGui/*.client.lua` → StarterGui (as LocalScripts)
- `src/StarterPlayerScripts/*.client.lua` → StarterPlayer > StarterPlayerScripts (as LocalScripts)

## Tuning

All game balance values are centralized in the config modules under `src/ReplicatedStorage/Modules/`. Adjust costs, multipliers, drop rates, and scaling exponents there.
