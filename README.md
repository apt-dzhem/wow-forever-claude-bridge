# wow-forever-claude-bridge

Addons for **World of Warcraft: Forever**, and a bridge that lets Claude (or any MCP client) read your character.

| Part | For | What it does |
|------|-----|--------------|
| [`ClaudeGuide/`](ClaudeGuide/README.md) | Players | Step-by-step guides with an arrow, auto quest, dungeon checklists and party features. |
| [`MobSpawns/`](MobSpawns/README.md) | Players | Marks a mob's spawns on the map and leads you through them. |
| [`ClaudeBridge/`](#for-claude-users) | Claude users | Snapshots your character into SavedVariables for the MCP server. |
| [`wow-mcp/`](#for-claude-users) | Claude users | A local MCP server that reads those snapshots. |

- [For players](#for-players)
- [For Claude users](#for-claude-users)
- [For developers](#for-developers)

## For players

You don't need Claude for any of this. ClaudeGuide and MobSpawns are ordinary addons.

### ClaudeGuide

A small window shows the step you're on, and a floating arrow points to where it happens. The guide moves on by itself as you accept quests, finish objectives and hand them in.

- **Step card:** what to do, live objective counts, quest links with level tags (`[49D]`), clickable NPC and mob names that target them, a use-item button and a map pin.
- **Arrow:** checkpoints around mountains and water, cave entrances first, the nearest of several spots.
- **Auto quest:** accepts and hands in the guide's quests when you talk to an NPC. Hold Shift to skip it. Reward choices are left to you.
- **Dungeon checklists:** every quest of a dungeon at once, by section (to pick up, in progress, not started, to turn in, can't pick up and why, done), with a card per quest that links to the Dungeon Journal. Offered when you enter, the room you're in first, with alerts when it's time to loot, click or talk.
- **Smart steps:** steps for other classes, levels or quests you don't have are skipped. Lean mode skips optional ones.
- **Party:** who has the step's quest, members' progress, share the step or the quest.
- **Levelling route:** Horde 1-60 for every Horde race and class, solo or with dungeons, written from WoW Forever's quest data and timed with a levelling simulator. Open **Levelling / Horde 1-60** and pick **Start here**.
- **Guide folders:** dungeons, levelling, quests, reputation, professions and endgame. A finished guide goes on to the next one, and a folder's guides work as one route.
- **Current steps:** every step you can work on here gets its own card at once, the way RestedXP shows them: pickups and hand-ins first, then the objectives around you.
- **Hubs and cities:** a banner at the top at a quest hub or a city says how often the route comes back, where to bind your hearthstone, when to sell, repair or top up food and drink, and what to bank. The step list shows a hub's quests by NPC, with how far each NPC is.
- **Hearthstone:** a trip offered both ways shows only the quicker one. When the hearthstone is back sooner than flying, the guide waits for it and counts down, so you can kill what's around.
- **Buyables:** what the route's quests need that the Auction House sells, with Auctionator's prices, up to your next Auction House visit, plus optional speed-ups (XP food, Camp Tent, campfire).
- **Pace:** every character's whole run on one zoomable chart: level over time played, XP, zones, what you did, flights, hub visits, hearthstones and deaths, from the whole run down to the minute, and the time left in the guide at your pace.
- **Per character:** each character keeps its own guide and place in it.

The [ClaudeGuide manual](ClaudeGuide/README.md) explains every part of the window.

### MobSpawns

Target a mob and click **Spawns**: every spawn of it is marked on the world map and minimap, and an arrow leads you through them, waiting for respawns. Needs QuestieDB, and Questie (or RestedXP) for the map marks: without one of them it marks nothing. See the [MobSpawns readme](MobSpawns/README.md).

### Install

1. Download `ClaudeGuide-<version>.zip` from the [latest release](https://github.com/apt-dzhem/wow-forever-claude-bridge/releases/latest). It holds two folders: `ClaudeGuide` and `MobSpawns`.
2. Extract it into `World of Warcraft/_forever_/Interface/AddOns/`. The result is `AddOns/ClaudeGuide/ClaudeGuide.toc` and `AddOns/MobSpawns/MobSpawns.toc`, not a folder inside a folder.
3. **Fully restart the game.** A `/reload` does not pick up new addon folders.

On your first login a welcome screen lists the companion addons below and which ones you have. `/cg welcome` opens it again.

To update, delete the old `ClaudeGuide` and `MobSpawns` folders and extract the new zip. Your progress and settings stay.

### Companion addons

ClaudeGuide works without them. Each one adds something:

| Addon | Folder | What it adds | Get it |
|-------|--------|--------------|--------|
| Questie | `Questie` | Quest markers on the map. MobSpawns needs it (or RestedXP) to mark spawns. | [CurseForge](https://www.curseforge.com/wow/addons/questie) |
| QuestieDB | `QuestieDB` | Quest levels and class tags in ClaudeGuide. MobSpawns needs it. | [CurseForge](https://www.curseforge.com/wow/addons/questiedb) |
| DungeonJournal | `ForeverDungeonJournal` | The dungeon icon and the `D` tag on dungeon quests. | [CurseForge](https://www.curseforge.com/wow/addons/dungeonjournal) |
| ForeverQuest | `ForeverQuest` | A quest tracker and world-map markers for Forever. | [CurseForge](https://www.curseforge.com/wow/addons/foreverquest) |
| ForeverGuide | `ForeverClassGuide` | A class guide: talents, trainer abilities, buff food, professions. | [CurseForge](https://www.curseforge.com/wow/addons/foreverguide) |
| Auctionator | `Auctionator` | **Find on AH** on buy steps searches with it. | [CurseForge](https://www.curseforge.com/wow/addons/auctionator) |
| Mapzeroth | `Mapzeroth` | The Route icon, and routes between zones that start by themselves. | [CurseForge](https://www.curseforge.com/wow/addons/mapzeroth) |
| MobSpawns | `MobSpawns` | The Spawn icon, and kill steps that search their mobs' spawn points. | In the ClaudeGuide zip |

### Slash commands

| Command | What it does |
|---------|--------------|
| `/cg` | Opens or closes the guide window. |
| `/cg list` | Lists every guide with its id and your progress. `/cg <id>` opens one. |
| `/cg next`, `/cg back` | Skips the step, or goes back one. |
| `/cg auto` | Auto quest: this guide's quests, every quest, or off. |
| `/cg lean` | Lean mode on or off (skips optional steps). |
| `/cg arrow`, `/cg lock` | Hides or locks the arrow. |
| `/cg welcome` | Opens the welcome screen. |
| `/cg feedback`, `/cg bug` | Reports a bug, a problem with a guide, or an idea. See [Feedback](#feedback). |
| `/cg help` | Every command in chat. |
| `/spawns` | Marks your target's spawns. `/spawns <name>` marks a mob by name. |

The [ClaudeGuide manual](ClaudeGuide/README.md#slash-commands) and the [MobSpawns readme](MobSpawns/README.md#slash-commands) list them all.

### Feedback

Report a bug, a wrong step or an idea from the game. Type `/cg feedback` (or `/cg bug`), pick **Send feedback** in the Guides menu, or right-click a step in the list and pick **Report a problem with this step**.

Describe the problem and click **Make report**. Addons can't open a web page, so you copy a link to the [issue tracker](https://github.com/apt-dzhem/wow-forever-claude-bridge/issues) with the form filled in, and paste it in your browser (you need a GitHub account). The same report is there as text too, for a report too long for a link, or for Discord.

The dialog shows what goes with your report: the addon and game versions, the open guide and step, your zone and coordinates, your level, race, class and faction, lean mode and auto quest, your companion addons, and for a bug an action the game blocked. Nothing personal goes with it: no character, realm, guild or party names. The [ClaudeGuide manual](ClaudeGuide/README.md#feedback) has the details.

## For Claude users

Let Claude (or any MCP client) read your character: quest log, completed quests, turn-in history, location, talents, gear, bags, spells, professions, reputations, installed addons, and per-fight damage, healing and tanking stats for you and your party.

| Part | What it does |
|------|--------------|
| `ClaudeBridge/` | In-game addon (Interface 16001). Snapshots your character into `ClaudeBridgeDB` every 30 s and on relevant events, and logs each quest turn-in with time, XP and money. `Combat.lua` copies every fight from the built-in damage meter, and logs dungeon runs, boss kills, loot, XP and deaths. |
| `wow-mcp/` | Local MCP server (Python, stdio). Reads the addon's SavedVariables and, if installed, the [ForeverQuest](https://www.curseforge.com/wow/addons/foreverquest) quest database to name quests and find quest givers. Also reads what DBM, RestedXP and Syndicator already save. |

With ClaudeBridge installed, `/cb guide` works like `/cg`.

### How it works

WoW addons cannot open files or sockets. They can only write SavedVariables, and the game writes those to disk on `/reload`, logout or exit. So the data on disk is as fresh as your last save:

- `/cb` prints a status line in chat.
- `/cb sync` takes a snapshot and reloads the UI, so the file on disk is current.
- `/cb last` prints the last fight's damage, healing and damage taken.

On Forever (a modern client) addons cannot read the combat log. Damage meters get their numbers from Blizzard's damage meter (`C_DamageMeter`), which hides its values while you are in combat. ClaudeBridge copies each finished fight once combat ends: every player's damage, healing, absorbs, damage taken, avoidable damage, interrupts, dispels and deaths, with the top spells for each, and the enemies' damage taken. It keeps the last 400 fights and 60 dungeon runs.

### Install

**Addon.** Download `ClaudeBridge-<version>.zip` from the [latest release](https://github.com/apt-dzhem/wow-forever-claude-bridge/releases/latest) (or copy the `ClaudeBridge/` folder of this repo) into `World of Warcraft/_forever_/Interface/AddOns/`, then fully restart the game.

**MCP server.** Needs [uv](https://docs.astral.sh/uv/). Dependencies are declared inline in `server.py`.

```sh
claude mcp add wow-forever -s user -- uv run --quiet --script /path/to/wow-mcp/server.py
```

The server looks for the game at `~/Games/battlenet/drive_c/Program Files (x86)/World of Warcraft/_forever_` (a Lutris/Wine Battle.net prefix). Set `WOW_DIR` to point elsewhere:

```sh
claude mcp add wow-forever -s user -e WOW_DIR="/path/to/_forever_" -- uv run --quiet --script /path/to/wow-mcp/server.py
```

### Tools

| Tool | Returns |
|------|---------|
| `wow_status` | Snapshot age, stored characters, which game APIs answered |
| `wow_character` | Level, XP, rested XP, gold, location, hearth, stats, buffs, group |
| `wow_quest_log` | Quest log with objectives, plus turn-in NPC and coordinates when known |
| `wow_completed_quests` | Completed quest IDs resolved to names, optional zone filter |
| `wow_recent_turnins` | Turn-in history, newest first |
| `wow_available_quests` | Quests you can pick up in a zone, with giver name and x/y |
| `wow_quest_lookup` | Search the quest database by ID or name |
| `wow_section` | Raw section: talents, equipment, bags, spells, reputations, skills, stats, buffs, group, location, addons |
| `wow_fights` | Recent fights: damage, DPS, healing, HPS, damage taken, interrupts, dispels and deaths for each player |
| `wow_fight` | One fight in full, with each player's top spells and what hit them |
| `wow_dungeon_runs` | Dungeon runs: bosses and pull times, XP/hour, gold, deaths, loot, per-player totals |
| `wow_history` | Play sessions (XP/hour), loot log, deaths |
| `wow_boss_records` | DBM kill records: pulls, kills, best time per boss |
| `wow_guide` | RestedXP current guide and step, guide progress, known flight paths |
| `wow_claudeguide` | ClaudeGuide per character: the open guide, the current step, and the place in every guide started |
| `wow_storage` | Syndicator: bags, bank, mail and gold for every character |

### Limits

- The quest database is ForeverQuest's Questie-derived data, so it only covers Classic quests. New Forever quests get names once they have passed through your quest log.
- Completion order is not available from the game. Only turn-ins recorded by the addon have timestamps.
- Your SavedVariables contain your character and guild names. They stay on your machine. This repo contains no game data.

## For developers

ClaudeGuide and MobSpawns are [wowlua](https://github.com/DomenikIrrgang/wowlua) packages: typed Lua that compiles to a normal addon. The repository root is a wowlua workspace (`wowlua.json`) with both as members. ClaudeBridge is plain Lua with its own TOC and needs no build.

### Build

Install wowlua as its [installation guide](https://github.com/DomenikIrrgang/wowlua/blob/main/docs/guide/install.md) says (one script for macOS and Linux, one for Windows). The packages need wowlua 0.13. Then, at the repository root:

| Command | What it does |
|---------|--------------|
| `wowlua check` | Type-checks both addons and every guide. Must report 0 errors. |
| `wowlua test` | Runs the tests in wowlua's emulated Forever client. All must pass. |
| `wowlua build --release` | The build players get, in `dist/release/`. |
| `wowlua dev` | Builds, watches and copies the dev build into your game while you work. |
| `wowlua install --release` | Installs the release build into your game once. |
| `wowlua package` | The release zip, in `dist/packages/`. |

`-p claude-guide` or `-p mob-spawns` picks one package.

### Write guides

Guides are typed tables in `ClaudeGuide/src/guides/`, listed in `ClaudeGuide/src/guides/index.wowlua`. [Writing guides](ClaudeGuide/docs/writing-guides.md) is the reference: every step kind and field, conditions, checklists, folders, and how to check and test them.

### Engine rules

- Never parent a secure frame (the use-item and target buttons) to the window: it would make the window protected, and the game would block every change to it in combat.
- Never register `COMBAT_LOG_EVENT_UNFILTERED`. Forever forbids it for addons.
- Never call `C_Map.SetUserWaypoint` or the `C_SuperTrack` setters. They taint Blizzard's map code. Post a map-pin link instead.
- Add or extend a test in `ClaudeGuide/tests/` for every behaviour change.

### Issue forms

`.github/ISSUE_TEMPLATE/` holds the issue forms: `bug.yml`, `guide.yml` and `feature.yml`. `/cg feedback` fills them through a new-issue link, field by field, by each field's `id` (`ClaudeGuide/src/report.wowlua`). Rename a field in both places, and keep the guide form's problem options word for word as `PROBLEMS` there. GitHub fills only text fields from a link, so the problem dropdown stays optional.

The repository is `publish.targets.github.repository` in `wowlua.json`. `REPO` in `report.wowlua` names it too: change both together.

The forms label issues `bug`, `guide` and `enhancement`. GitHub only adds labels that exist in the repository, so create `guide` once.

### Release

Set `package.version` in both `ClaudeGuide/wowlua.json` and `MobSpawns/wowlua.json` to the release's version, also when MobSpawns didn't change. One zip ships both addons, and a package whose version doesn't match the tag ships with a dev version such as `0.3.0-alpha+<hash>`. Add a section for the release to [`CHANGELOG.md`](CHANGELOG.md), then tag the commit with that version and push the tag:

```sh
git tag v0.3.0 && git push origin v0.3.0
```

The CI workflow (`.github/workflows/ci.yml`) checks, tests and builds every push to `main` and every pull request. On a `v*` tag it runs `wowlua publish`, which makes one GitHub release with `ClaudeGuide-<version>.zip` (both addons), and attaches `ClaudeBridge-<version>.zip`. ClaudeBridge keeps its own version, the `## Version` line of `ClaudeBridge/ClaudeBridge.toc`. `wowlua publish --dry-run` shows what a release would get without uploading anything.

## License

[MIT](LICENSE).
