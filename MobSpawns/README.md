# MobSpawns

Shows where a mob spawns. Target a mob and click **Spawns**: every spawn point of it is marked on the world map and the minimap, and an arrow leads you through them, nearest first.

## Needs

- [QuestieDB](https://www.curseforge.com/wow/addons/questiedb): the spawn data. MobSpawns doesn't load without it.
- [Questie](https://www.curseforge.com/wow/addons/questie) (or RestedXP): needed for the map marks. Without one of them MobSpawns marks nothing and says so in chat.

## Install

MobSpawns comes in the ClaudeGuide zip. Download `ClaudeGuide-<version>.zip` from the [latest release](https://github.com/apt-dzhem/wow-forever-claude-bridge/releases/latest), extract it into `World of Warcraft/_forever_/Interface/AddOns/` and fully restart the game. You can keep the `MobSpawns` folder and leave out `ClaudeGuide`, or the other way round.

## Use it

- Target a mob: the **Spawns** button shows under the target frame. Click it to mark the mob's spawns. Right-click clears the marks. Shift-drag moves the button.
- `/spawns <name>` marks a mob by name without targeting it.
- `/spawns <item name>`, or `/spawns` and a shift-clicked item link, marks every mob that drops the item.
- A mob that only lives inside a dungeon is named in chat instead of pinned.

### The farm arrow

The arrow points at the nearest marked spawn you haven't checked lately. Passing within 30 yards of a spawn checks it. A checked spawn waits for its respawn (3 minutes by default) before the arrow sends you back. When every spawn is waiting, the arrow points at the one that comes back first.

Drag the arrow to move it. Left-click skips the spawn it points at. Right-click turns it off.

## Slash commands

`/mobspawns` works everywhere `/spawns` does.

| Command | What it does |
|---------|--------------|
| `/spawns` | Marks your target's spawns. |
| `/spawns <mob or item name>` | Marks a mob, or every mob that drops the item. |
| `/spawns list` | Lists what's marked. |
| `/spawns clear` | Removes every mark. |
| `/spawns farm` | Turns the farm arrow on or off. |
| `/spawns skip` | Skips the spawn the arrow points at (`/spawns next` too). |
| `/spawns timer <seconds>` | How long a checked spawn waits before the arrow goes back to it. |
| `/spawns fresh` | Unchecks every spawn. |
| `/spawns reset` | Moves the Spawns button back under the target frame. |
| `/spawns help` | Lists the commands in chat. |

## With ClaudeGuide

ClaudeGuide's **Spawn** icon on a step to kill a unique enemy marks that enemy through MobSpawns and turns the farm arrow on. On kill steps the ClaudeGuide arrow also searches the spawn and patrol points of the step's mobs.

Other addons can use the same API, `MobSpawnsAPI`:

| Function | Returns |
|----------|---------|
| `MobSpawnsAPI.count(name)` | How many spawn points the database has for the mob (0: none known). |
| `MobSpawnsAPI.mark(name, farm)` | Marks them on the map and minimap. With `farm`, the arrow leads through them. Returns false when nothing was marked (no spawn data, or no Questie or RestedXP). |
| `MobSpawnsAPI.clear()` | Removes every mark. |
| `MobSpawnsAPI.points(name)` | Its spawn points plus points along its patrol paths, as `{ map, x, y }`. |
