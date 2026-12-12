# Writing guides

A guide is a typed table in `ClaudeGuide/src/guides/`. The compiler checks every guide against the schema in [`src/types.wowlua`](../src/types.wowlua) when it builds, so a typo (a wrong kind, a misspelled field) is a build error instead of a broken step in the game. The tests then open every guide and draw every step.

- [A first guide](#a-first-guide)
- [Guide fields](#guide-fields)
- [Steps](#steps)
- [How a step finishes](#how-a-step-finishes)
- [Text, notes and links](#text-notes-and-links)
- [Places: map, checkpoints, caves and spots](#places-map-checkpoints-caves-and-spots)
- [One step per NPC: parts](#one-step-per-npc-parts)
- [Conditions: classes, races, onlyIf and optional](#conditions-classes-races-onlyif-and-optional)
- [Any-order groups](#any-order-groups)
- [NPCs and actions: windows, gear, spells, death, flights, the hearthstone and gossip](#npcs-and-actions-windows-gear-spells-death-flights-the-hearthstone-and-gossip)
- [Rewards](#rewards)
- [Buttons: targets, useItem, useSpell and buy](#buttons-targets-useitem-usespell-and-buy)
- [Effort hints](#effort-hints)
- [Party quests: sync](#party-quests-sync)
- [Dungeon checklists](#dungeon-checklists)
- [Folders, Next guide and one-time guides](#folders-next-guide-and-one-time-guides)
- [Guide packs](#guide-packs)
- [Getting the facts](#getting-the-facts)
- [Check and test](#check-and-test)

## A first guide

One guide per file. The file exports `guide`:

```wowlua
-- src/guides/my_chain.wowlua
import DUSTWALLOW from "/maps"
import type Guide from "/types"

export const guide: Guide = {
    id = "my-chain",
    title = "My quest chain",
    folder = "Quests",
    minLevel = 35, maxLevel = 45,
    steps = {
        { kind = "accept", quest = 12345, map = DUSTWALLOW, x = 35.0, y = 46.4,
          text = "Accept |cffffd100First Quest|r from Some Npc", targets = { "Some Npc" } },
        { kind = "complete", quest = 12345, map = DUSTWALLOW, x = 43.6, y = 34.2,
          text = "Kill 8 Swamp Lurkers", targets = { "Swamp Lurker" }, kills = 8 },
        { kind = "turnin", quest = 12345, map = DUSTWALLOW, x = 35.0, y = 46.4,
          text = "Turn in |cffffd100First Quest|r to Some Npc", targets = { "Some Npc" } },
    },
}
```

Then list it in [`src/guides/index.wowlua`](../src/guides/index.wowlua): import it and add it to `guides`. That list sets the order of the Guides menu and `/cg list`: guides without a folder first, then each folder in the order its first guide appears, and inside a folder its guides in list order. Next guide follows the list order too.

```wowlua
import guide as myChain from "./my_chain"

export const guides: Guide[] = {
    -- ...
    myChain,
}
```

Map constants (uiMapIDs) live in [`src/maps.wowlua`](../src/maps.wowlua). Add the ones you need.

## Guide fields

| Field | Type | What it does |
|-------|------|--------------|
| `id` | string | Unique. `/cg <id>` opens the guide, and progress is saved under it. A new id opens by itself after an update (see `minLevel`). |
| `title` | string | Shown in the header, the Guides menu and `/cg list`. |
| `subtitle` | string | Optional line about the guide. |
| `mode` | `"steps"` or `"checklist"` | `"steps"` (the default) shows one step at a time. `"checklist"` shows every goal at once. |
| `steps` | Step[] | The steps of a steps guide. |
| `goals` | Goal[] | The quests of a checklist. |
| `folder` | string | `"Endgame/Attunements"`: the folder in the Guides menu, nested by `/`. A folder's steps guides, in the order of `index.wowlua`, are one route (a guide group): see [Guide groups](#guide-groups). |
| `races`, `classes` | string[] | A guide for these races (a starting zone) or classes (a class branch of a route) only: other characters never get it as their folder's next guide, and it doesn't open by itself for them. |
| `replaces` | string[] | Ids of guides this one took over (renamed or merged): a character who had one of them open gets this one. |
| `oneTime` | boolean | The guide closes and drops out of the lists once every step is done. In a folder it stays listed with a tick. |
| `minLevel`, `maxLevel` | number | A new guide only opens by itself on a character in this range. Others are announced in chat. |
| `autoZone` | string | A checklist is offered (the window's DUNGEON button) when you enter this zone, subzone or instance (the exact name); `/cg autozone` opens it by itself instead. |
| `instanceID` | number | ...or this instance, whatever its name (the 8th value of `GetInstanceInfo()`). |

After an update, the last new guide that fits the character's level opens by itself. A new checklist with `autoZone` waits for its zone instead. A guide without a range always fits, so give every levelling guide a range.

## Steps

Every step has a `kind` and a `text`. The other fields are optional.

| Kind | Use it for |
|------|------------|
| `go` | Walk or ride somewhere. |
| `fly` | Take a flight. Put the spot on the departure flight master. |
| `talk` | Talk to an NPC, or a visit with several quests (see [parts](#one-step-per-npc-parts)). |
| `accept` | Accept a quest. |
| `complete` | Finish a quest's objectives, or one of them. |
| `turnin` | Hand a quest in. |
| `do` | Anything else: buy, craft, train, use something. |

| Field | Type | What it does |
|-------|------|--------------|
| `text` | string | What to do. See [Text, notes and links](#text-notes-and-links). |
| `note` | string | A tip behind the card's info icon: a click opens it in a panel beside the guide. |
| `quest` | number | The quest ID the step is about. |
| `obj` | number | One objective of `quest`, by its position in the quest log (1, 2, ...). |
| `item`, `count` | number | An item to collect and how many (default 1). The card shows the bag count. |
| `itemName` | string | The item's name until the client has it. |
| `level` | number | Done once the character reaches this level (grinding, trainer timing). |
| `levelXP` | number | With `level`: done once you're this much XP into that level, so a grind doesn't stop early. `level = 23, levelXP = 4500` is level 23 plus 4500 XP. The card shows the XP so far. |
| `spell` | number | A train step: done once you know this spell (its spell ID). Use kind `do` with the trainer's spot. |
| `map`, `x`, `y` | number | Where it happens: a uiMapID and 0-100 map coordinates. |
| `radius` | number | Yards that count as arrived on a `go` step (default 12). |
| `via` | Via[] | Checkpoints before the spot. |
| `cave` | Cave | The spot is inside this cave. |
| `spots` | StepSpot[] | Several possible places for the step. |
| `loop` | boolean or number | With `spots`: a circuit the arrow keeps going round. A number is a respawn time in seconds. |
| `parts` | StepPart[] | Several quests at one NPC. |
| `group` | string | Neighbouring steps with one group: any order, nearest first. |
| `targets` | string[] | Mobs or NPCs to target. |
| `scan` | string[] | Units to watch for: an alert when one shows up. |
| `useItem` | number | A button that uses this item. |
| `useSpell` | number | A button that casts this spell. |
| `buy` | boolean | An Auction House purchase of `item`. |
| `at` | string | Done when you close this NPC's window: `"merchant"`, `"trainer"`, `"stable"`, `"bank"`, `"mail"`, `"flightmaster"`, `"innkeeper"` or `"auction"`. |
| `equip` | number | Done once this item is worn. |
| `cast` | number | Done when you cast this spell. |
| `resurrect` | boolean | Done when you're alive again. Its place is the spirit healer. |
| `learnFlight` | string | Done when you learn this flight path (a part of its name). |
| `flyTo` | string | At the flight master: takes the flight to this node (a part of its name). |
| `bind` | boolean | At the innkeeper: sets the hearthstone here. Done once it's set. |
| `gossip` | (number or string)[] | At the NPC: picks the first of these options it offers. |
| `reward` | number | A hand-in's reward: its item ID, or its place (1-10) among the choices. |
| `classes` | string[] | Only for these classes. |
| `races` | string[] | Only for these races: race tokens, `UnitRace`'s second value (`"Tauren"`, `"Orc"`, `"Troll"`, `"Scourge"`; `"Undead"` counts as `"Scourge"`). |
| `onlyIf` | Cond | Only while this holds. |
| `optional` | boolean | Low value: skipped in lean mode. |
| `xp`, `kills`, `drop` | number | Effort hints on the card. |
| `sync` | boolean | The party starts it together: never auto accepted or handed in. |

## How a step finishes

| Kind | Finishes when |
|------|---------------|
| `accept` | The quest is in the log (or already handed in). |
| `turnin` | The quest is handed in. |
| `complete` | All objectives are done, or just objective `obj`. |
| `talk` | Its `obj` is done, or its quest is handed in. A `talk` step with only a `quest` finishes on the hand-in: talking to the NPC doesn't finish it. |
| `go` | You arrive within `radius` yards (with `spots`: at any of them, unless it has `loop`), or its `obj` is done. |
| `fly` | You take off while it's the current step, or you land 200+ yards from its flight master. Arriving at the flight master doesn't finish it. |
| `do` | Its quest is complete, or its `obj` is done. |
| any | Its quest is handed in, `item` reaches `count` in the bags, the character reaches `level` (and `levelXP` into it), or you know `spell`. |
| without `quest`, `parts`, `item`, `level` or `spell` | Its `at` window closes, its `equip` item is worn, its `cast` spell is cast, you're alive again (`resurrect`), its `learnFlight` path is learned, the hearthstone is set (`bind`), or (only `gossip`) the NPC's window closes after a pick. See [NPCs and actions](#npcs-and-actions-windows-gear-spells-death-flights-the-hearthstone-and-gossip). |
| with `parts` | Every part that applies is done. Nothing else counts on such a step. |

The card's button reads **Skip** on a step that can finish by itself: one with a `quest`, an `item`, a `level`, a `spell`, `parts` or one of the fields of [NPCs and actions](#npcs-and-actions-windows-gear-spells-death-flights-the-hearthstone-and-gossip), or a `go` or `fly` step with a place (`map` and `x`). Every other step shows **Done**, and only the player's click finishes it: a `do` or `talk` step with none of those, and a `go` or `fly` step without a place (a `fly` step still finishes when you take off). Prefer a step that tracks itself: give it a `quest`, an `item`, an `obj`, a `level`, or an `at`, `equip` or `cast`.

A later quest step that's already done moves the guide past the steps before it. Only a `turnin` step or `turnin` part that's handed in, or a `complete` step without an `item` whose objectives are done, counts. An accept, or items already in the bags, never does. The guide stops at the first earlier step that applies and isn't done yet with a `quest`, an `item`, `parts` or a `spell` (a quest step, crafting, shopping, training), or with one of the fields of [NPCs and actions](#npcs-and-actions-windows-gear-spells-death-flights-the-hearthstone-and-gossip) other than `flyTo` (a flight path to get, the hearthstone to set, a vendor to visit), or at a trip still needed to get to the next stop. A travel step (a `go` or `fly` step with nothing of its own: no quest, item, level, spell, targets, spots or scan, and none of the fields of NPCs and actions but `flyTo`) is skipped once everything it leads to is done, or when you're already where it goes. With Mapzeroth installed, it plans the travel and those steps leave the list.

## Text, notes and links

- Write quest names in gold: `|cffffd100Quest Name|r`. The window turns them into links that open the quest, with a level tag such as `[49D]`.
- The guide learns which quest a gold name is from three places: the text of an accept or turn-in step or part with exactly one gold name, the text of any other step with a `quest` that starts with its one gold name, and a checklist goal's `title`. The first text that names it wins. A learned name is a link in every text of the guide.
- A gold name the guide hasn't learned is a link when a quest in your log has that title. Else, when it's the text's only gold name and the step or part has a `quest` (or an `onlyIf` that waits on one quest), it links to that quest, with a level tag only when the name is that quest's title.
- So: write `|cffffd100Quest Name|r` in every accept and turn-in text, one quest per text. When another step is about a quest, start its text with the gold name: `|cffffd100Quest Name|r: loot the bones`.
- Use gold for quest names only, never for items or places. A gold item name on a step with a `quest` becomes a link to that quest, and a text that starts with one teaches the guide the item's name as the quest's.
- Write NPC and mob names from `targets` exactly as the game spells them ("Accept X from Some Npc"). Each name in the text becomes a target link.
- Put what the player must do in `text`, and the details (where exactly to look, a respawn, a trick) in `note`. The note only shows when the player clicks the info icon, in a panel about 300 pixels wide, so a few sentences read fine. Gold quest names in it are links too.
- Coordinates are 0-100 percentages on a uiMapID. To read your own spot in the game:

  ```
  /run local m=C_Map.GetBestMapForUnit("player") local p=C_Map.GetPlayerMapPosition(m,"player") print(m, p.x*100, p.y*100)
  ```

## Places: map, checkpoints, caves and spots

**Checkpoints (`via`).** Add them whenever the straight line crosses mountains, cliffs, deep water, a building or a multi-floor building. They are walked in order before the step's spot. Reaching a later checkpoint skips ahead.

| Via field | What it does |
|-----------|--------------|
| `x`, `y` | The checkpoint. |
| `map` | Defaults to the step's map. |
| `text` | Shown on the card ("Ramp up"). |
| `radius` | Yards that count as reached (default 15). |

**Caves (`cave`).** On every step whose spot is inside a cave, mine, hive or tunnel. The arrow points at the entrance until you're inside, then at the spot. The step's `via` checkpoints come after the entrance: the way on inside. You count as inside once you came within `radius` yards of the entrance (or of the spot), on this step or an earlier step in the same cave, or when your subzone is the cave's `name`. That sticks, also through a reload, until the guide moves on to a step in the open or in another cave.

| Cave field | What it does |
|------------|--------------|
| `x`, `y` | The entrance. |
| `map` | Defaults to the step's map. |
| `name` | The cave's own subzone name, as the game shows it inside. |
| `radius` | Yards, default 15. |

**Spots (`spots`).** One step that can happen at several places: an NPC with spawn spots, a rare's patrol, mob camps. Write one step, never several identical steps. The card says "5 spots", the arrow goes to the nearest spot not checked yet, and reaching a spot checks it. A `go` step without an objective is done at any of them. Keep `map`, `x`, `y` on the step as the first spot.

| Spot field | What it does |
|------------|--------------|
| `x`, `y` | The spot. |
| `map` | Defaults to the step's map. |
| `text` | Shown on the card. |
| `radius` | Yards that count as checked (default 20). |

**Loops (`loop`).** A step with `spots` stops cycling once every spot is checked: the arrow then rests on the nearest one. `loop = true` makes it a circuit: once every spot is checked, they all count as unchecked again, except the one you're at, and the arrow goes on to the nearest. `loop = 300` gives each spot a respawn time instead: a spot counts as unchecked again 300 seconds after you checked it, and while every spot is waiting the arrow points at the one back soonest. Reaching a spot never finishes a looping step, not even a `go` step: its quest, item or level does, or the card's button. Use it for kill and collect camps you walk round until the objective is done.

```wowlua
{ kind = "complete", quest = 12345, obj = 1, map = ASHENVALE, x = 39.1, y = 63.2, loop = true,
  text = "Kill 10 Some Mobs", targets = { "Some Mob" },
  spots = { { x = 39.1, y = 63.2 }, { x = 40.4, y = 66.0 }, { x = 42.8, y = 64.7 } } },
```

**Mob search.** A step with `targets` and `kills` (not an accept, turn-in, talk, fly or sync step, and not one with `spots` or `cave`) makes the arrow search the mobs' spawn and patrol points on the step's map, nearest first, when MobSpawns is installed. A step with `kills = 1` searches only the mob its text names. When that mob has 15 spawn points or fewer (a named or rare mob), the card gets the Spawn icon for it.

## One step per NPC: parts

Several hand-ins and accepts at one NPC are one step with `parts`. Use kind `accept` or `turnin` when every part is that kind, else `talk`. Put the NPC in `targets`.

```wowlua
{ kind = "talk", map = DUSTWALLOW, x = 35.0, y = 46.4, targets = { "Some Npc" },
  text = "Hand in and pick up at Some Npc",
  parts = {
      { kind = "turnin", quest = 12345, text = "Turn in |cffffd100First Quest|r", xp = 2100 },
      { kind = "accept", quest = 12346, text = "Accept |cffffd100Second Quest|r", onlyIf = { done = { 12345 } } },
      { kind = "turnin", quest = 12350, text = "Turn in |cffffd100Side Quest|r", onlyIf = { ready = { 12350 } } },
  } },
```

| Part field | What it does |
|------------|--------------|
| `kind` | `"accept"` or `"turnin"`. |
| `quest` | The quest ID. |
| `text` | The part's line on the card. |
| `note`, `xp` | As on a step. |
| `reward` | A hand-in's reward, as on a step. See [Rewards](#rewards). |
| `classes`, `races`, `onlyIf`, `optional`, `sync` | As on a step, for this part only. |

The step is done when every part that applies is. It applies while any part does. The card lists each part with a tick, or the reason it can't be done yet ("not finished: 3/8", "after First Quest"). Auto quest takes each part.

Counts in a parts step's text follow what's still to do there: "Talk to X: turn in 2, accept 1", "Turn in 3 quests to X" and "Accept 2 quests from X" drop to the hand-ins and accepts not done yet, and a clause with none left goes. A quest handed in on an earlier visit doesn't read as one to accept. The step's XP on the card is the sum of the open parts' `xp`.

## Conditions: classes, races, onlyIf and optional

A step (or part, or goal) that doesn't apply is skipped everywhere: it's never the current step, the arrow and routes never lead to it, it's left out of the list and the counts, and auto quest leaves its quest alone (unless another step that applies names the same quest). Conditions are checked again whenever the guide moves on: quest log, zone and bag changes, turn-ins, level-ups, XP, spells learned, money, gear, skills and lean mode. Once the guide has passed a skipped step it stays passed, even if it applies later.

`classes = { "DRUID", "PRIEST" }` takes the game's class tokens. `races = { "Tauren", "Troll" }` takes the race tokens (`UnitRace`'s second value), for start-zone and racial steps.

`onlyIf` is a `Cond`. Every field you give must hold, and a list holds when it holds for every quest (or spell) in it:

| Cond field | Holds when |
|------------|------------|
| `onQuest = { ids }` | Every listed quest is in the log. |
| `notOnQuest = { ids }` | None of them is in the log. |
| `done = { ids }` | Every listed quest is handed in. |
| `notDone = { ids }` | None of them is handed in. |
| `ready = { ids }` | Every listed quest is in the log and complete. |
| `notReady = { ids }` | None of them is ready to hand in: each is out of the log, or in it with objectives left. With `onQuest`: in progress. |
| `any = { conds }` | At least one of these `Cond`s holds: `any = { { onQuest = { 1 } }, { onQuest = { 2 } } }` is "on either quest". |
| `minLevel`, `maxLevel` | The character's level is in range. |
| `zone` | You're in this zone, subzone or map: its name, or its uiMapID as text (`"1445"`). A list: in any of them. |
| `notZone` | You're not (a trip you can skip when you're already there). A list: in none of them. |
| `hasItem` | This item is in the bags. With `hasCount`, at least that many. |
| `noItem` | This item isn't in the bags. With `maxCount`, at most that many of it. |
| `knows = { ids }` | You know every listed spell (spell IDs). Your pet's spells count. |
| `notKnows = { ids }` | You know none of them (a train step you can skip). |
| `money = { min, max }` | The copper you carry is in range (both ends count, either can be left out): `{ min = 1500 }` is at least 15 silver. |
| `gear = { slot, dps, armor, quality }` | The item in that slot is weaker: each stat you give is below its value (DPS rounded to 0.1, quality 0 poor to 4 epic, 7 heirloom). An empty slot counts as weaker. Slots: 1 head, 5 chest, 7 legs, 9 wrists, 16 main hand, 17 off hand, 18 ranged. |
| `skill = { id or name, min, max }` | Your rank in a skill is in range (not learned is 0). With neither `min` nor `max`: learned. `id` is the skill line (129 First Aid, 185 Cooking, 762 Riding); `name` is as the Skills tab shows it, but a collapsed header there hides it, so prefer `id`. |
| `hearth = "Town"` | The hearthstone is the way to Town now: it's bound there, and it's ready (or a shaman's Astral Recall is), back sooner than the other way would get you there, or just used. `""` means wherever it's bound. |
| `notHearth = "Town"` | It isn't: take the other way. |
| `boundAt` | Your hearthstone is set at this town or inn, as `GetBindLocation()` names it (any case). |
| `notBoundAt` | It isn't (a "set your hearthstone" step you can skip). |

Common uses:

- A hand-in of a quest that may not be done yet: `onlyIf = { ready = { 12350 } }`.
- A catch-up step for a quest the player may have: `onlyIf = { onQuest = { 12350 } }`.
- A step that needs an item: `onlyIf = { hasItem = 4567, hasCount = 5 }`. Never write "press Done if you don't have X".
- A train step: `{ kind = "do", spell = 8921, ... }` finishes once you know the spell. A step for a spell you may know already: `onlyIf = { notKnows = { 8921 } }`.
- A vendor upgrade: `onlyIf = { money = { min = 10000 }, gear = { slot = 16, dps = 12.5 } }` shows only when you can afford it and your weapon is worse.
- A grind that should end with XP to spare: `level = 23, levelXP = 4500`.
- A trip both ways, hearth or fly: two neighbouring steps, one with `hearth = "Town"` and one with `notHearth = "Town"`, naming the same town. Exactly one applies, so the player never reads "hearth, or else fly". Bound elsewhere, the other way shows. Give the hearth step `useItem = 6948` (the card's button) and the spot it lands on:

  ```lua
  { kind = "go", useItem = 6948, map = TANARIS, x = 52.5, y = 27.9, text = "Hearth to Gadgetzan",
    onlyIf = { hearth = "Gadgetzan" } },
  { kind = "fly", map = DUSTWALLOW, x = 35.6, y = 31.9, text = "Fly to Gadgetzan",
    onlyIf = { notHearth = "Gadgetzan" } },
  ```

  While the hearthstone cools down, ClaudeGuide compares the wait with the other way (Mapzeroth's travel time, else a straight ride). When waiting is quicker, the hearth step stays and its card counts down. If the answer changes while one of the two is current (the hearthstone comes back while you ride to the flight master), the guide switches to the other one. Once you've hearthed, or when you're already at the inn, the other way's step doesn't come up. Mapzeroth never takes over these steps, because it doesn't wait for a hearthstone.
- A plain hearth step (`useItem = 6948`, no pair) shows the cooldown on its card: wait for it when that's quicker than travelling, otherwise travel.
- A bind step that's only needed when the hearthstone is set elsewhere: `onlyIf = { notBoundAt = "Gadgetzan" }`.

`optional = true` marks a low-value step. Lean mode (on by default, `/cg lean`) skips it like a step whose conditions don't hold. A complete optional quest is still handed in when the player talks to its NPC.

## Any-order groups

Give neighbouring steps the same `group` when they can be done in any order ("kill at A and collect at B", "collect these four crystals and open that pack as you quest"). Every unfinished step of the group gets its own card at the same time. The nearest one is the main card, which the arrow points at; with no places, the first one still to do. Skip on the main card also skips the group's other steps for the same quest and objective.

Give a step a place only when it happens there. A step done anywhere, such as opening a container in your bags, has no `map`, `x` or `y`, so the arrow doesn't lead to the turn-in by mistake.

## NPCs and actions: windows, gear, spells, death, flights, the hearthstone and gossip

These fields make a step finish by itself, instead of waiting for **Done**. Each counts only while the step is on a card (the main card, the rest of its any-order group, or another current step), and only on a step without a `quest`, `parts`, an `item`, a `level` or a `spell`: on a step with those, they decide. Give a vendor visit after the hand-ins its own step.

| Field | Done when |
|-------|-----------|
| `at = "merchant"` | You close that NPC's window: `"merchant"` (any vendor), `"trainer"`, `"stable"`, `"bank"`, `"mail"`, `"flightmaster"` (the flight map), `"innkeeper"` (its talk window, or the vendor window opened from it) or `"auction"`. |
| `equip = itemID` | The item is worn, also when it already is. |
| `cast = spellID` | You cast the spell. |
| `resurrect = true` | You're alive again: at the spirit healer, at your corpse, or by a resurrection. |
| `learnFlight = "Crossroads"` | You discover a flight path, or the flight map shows one whose name holds this text (any case). |
| `bind = true` | Your hearthstone is set. |
| `gossip = { ... }` | On a step with nothing else that finishes it: the NPC's window closes after one of its options was picked. |

While [auto quest](../README.md#auto-quest) is on, ClaudeGuide also acts at the NPC. Shift held, auto quest off, a party or raid instance, or a `sync` step: it leaves it to the player. It takes the guide's quests first.

- `flyTo = "Orgrimmar"`: at the flight master, picks "Show me where I can fly", then takes the flight to the node whose name holds this text. Give it a `fly` step: it's done when you take off.
- `bind = true`: at the innkeeper, picks "Make this inn your home" and confirms it.
- A step with `targets` does these two only at one of its `targets`: another flight master or innkeeper on the way is left alone. Name the NPC, so the hearthstone is never set at the wrong inn.
- `gossip = { 141556, "rest of the story", "" }`: at the NPC, picks the first of these options it offers. A number is a `gossipOptionID`. A string is a part of the option's text (any case); `""` is the first option. Text and `""` picks happen only at one of the step's `targets`; a step without `targets` picks only at an object (a crystal, a book), never at an NPC you talk to. It picks on every page of the talk, at most 5 times.

```wowlua
{ kind = "talk", at = "merchant", targets = { "Some Innkeeper" }, map = BARRENS, x = 45.6, y = 59.0,
  text = "Sell your junk and restock on food at Some Innkeeper" },
{ kind = "talk", bind = true, targets = { "Some Innkeeper" }, map = BARRENS, x = 45.6, y = 59.0,
  text = "Set your hearthstone here", onlyIf = { notBoundAt = "Some Town" } },
{ kind = "talk", learnFlight = "Some Town", targets = { "Some Flight Master" }, map = BARRENS, x = 46.0, y = 58.0,
  text = "Get the Some Town flight path" },
{ kind = "fly", flyTo = "Orgrimmar", targets = { "Some Flight Master" }, map = BARRENS, x = 46.0, y = 58.0,
  text = "Fly to Orgrimmar" },
{ kind = "do", equip = 4794, useItem = 4794, text = "Equip the new bracers" },
{ kind = "do", cast = 3567, text = "Cast Teleport: Orgrimmar" },
{ kind = "do", resurrect = true, map = WINTERSPRING, x = 62.0, y = 35.6,
  text = "Die and respawn at the Spirit Healer" },
```

Use `do` or `talk` for these steps, not `go`: a `go` step is done on arrival. A step with one of them (`flyTo` aside) is never skipped as pointless travel.

The place of a `resurrect` step is the spirit healer: while you're a ghost the arrow points there. On every other step a ghost's arrow points at the corpse.

## Rewards

`reward` on a `turnin` step, or on a `turnin` part, names the reward to take when the quest offers a choice: its item ID, or its place among the choices (1 to 10, in the order the quest window shows them). The card says "Take: [item]" (or "Take: reward 2"), and auto quest takes it. Without `reward`, or when the quest doesn't offer it, the player picks.

```wowlua
{ kind = "turnin", quest = 12345, reward = 4794, text = "Turn in |cffffd100First Quest|r" },
```

## Buttons: targets, useItem, useSpell and buy

- `targets = { "Mob Name" }`: names in the text become target links. Clicking one targets that mob or NPC when it's nearby and marks it with a cross. Names the text doesn't contain get one link under the text. On the main step, a mark shows over their nameplates too: a yellow `!` (accept, talk) or `?` (hand-in) over the NPC, a red cross over the mobs of any other step.
- `scan = { "Rare Name" }`: while the step is one of the current steps, a nameplate or mouseover of that unit raises an alert: a raid warning, a sound and a chat line, at most once a minute per unit. Use it for rares, named mobs and wandering NPCs worth stopping for. A step with `kills = 1` watches for the mob its text names without it.
- `useItem = itemID`: a button that uses the item. Use it on every step that says "use X".
- `useSpell = spellID`: a button that casts the spell, right of the use-item button. Add `cast` with the same spell when casting it finishes the step.
- `buy = true` with `item` and `count`: while the Auction House is open, the card shows **Find on AH**, which searches the item (in Auctionator, else the Blizzard Buy tab).

## Effort hints

`kills`, `xp` and `drop` show on the card as "~12 kills · 1450 XP @25%", so the player can tell what a step costs and what it's worth. `drop` is the item's drop chance in percent. A step with `targets` or `kills` (not an accept, turn-in, talk or parts step) counts kills from the XP messages: kills of its `targets`, or any kill on a step with `kills` but no targets. The count takes the estimate's place: from the start with `kills` ("0/12 kills", then "5/12 kills"), and without it once something was killed ("5 kills"), so a step whose `targets` only name an NPC to talk to shows no count. `/cg kills` shows the count and corrects it.

## Party quests: sync

`sync = true` marks a quest the whole party has to accept or start at the same moment: escorts, timed or summoned events, arena fights. Auto quest never accepts or hands it in, in any mode, and the card says "Start together: wait for everyone". Quests the client tags as escorts, or whose objectives escort or protect someone, count as sync without it, but mark them anyway.

## Dungeon checklists

A checklist (`mode = "checklist"`) shows every goal at once with live objectives. Use it for "do every quest in this dungeon". Order the goals along the route through the dungeon, and give the guide `autoZone` (and `instanceID`) so the window offers it there (its reminders fire even before you swap to it).

The window lists the goals as small rows by section (to pick up, in progress, not started, to turn in, can't pick up, done), in guide order within each, and a click on a row opens the goal's card with all of its fields. A goal that doesn't apply because of `classes`, `races` or `onlyIf` is listed under "can't pick up" with the reason (it still stays out of the counts, the arrow, reminders and auto quest); one marked `optional` is left out while lean mode is on, and one whose `onlyIf.onQuest` names its own quest is listed only while you have it. The reasons also come from the Dungeon Journal and QuestieDB when they're loaded (its level, class, profession, race, lock-outs and prerequisite chains; reputation and skill), so there's no need to copy those into `onlyIf`. The card's Dungeon Journal icon (the journal's book, also on the step card of a dungeon quest) opens the journal at the quest (for a quest the journal lists in several dungeons, the one named like `autoZone`).

```wowlua
export const guide: Guide = {
    id = "my-dungeon", title = "My Dungeon quests", mode = "checklist",
    folder = "Dungeons/My Dungeon", autoZone = "My Dungeon",
    goals = {
        { quest = 12345, title = "First Quest", tip = "Drops from the first boss",
          pickup = "Some Npc, outside the gate", turnin = "Some Npc",
          map = DUSTWALLOW, x = 39.2, y = 86.3,
          tmap = DUSTWALLOW, tx = 39.2, ty = 86.3,
          items = { { id = 4567, name = "Quest Helper Item", count = 1 } },
          reminders = { { on = "kill", name = "First Boss", text = "Loot the head", item = 4568 } } },
    },
}
```

| Goal field | What it does |
|------------|--------------|
| `quest`, `title` | The quest and its name. |
| `tip` | A line on the goal's card. |
| `pickup`, `turnin` | Who and where: shown while it's to pick up or to hand in. |
| `map`, `x`, `y` | The pickup spot: the arrow goes there while the quest isn't in the log. |
| `tmap`, `tx`, `ty` | The turn-in spot: the arrow goes there once it's ready. |
| `startsInside` | The quest starts inside the dungeon. |
| `turninInside` | It's handed in inside (a `turnin` text saying "inside" counts too). Listed under "Hand in before you leave". |
| `spots` | Places for the quest in the zone. |
| `reminders` | Alerts at the right moment. |
| `items` | Bag checks: `{ id, name, count }`. |
| `targets`, `useItem` | Target and use-item buttons while the quest is in progress. |
| `rooms` | Dungeon rooms (subzone names) where it happens: sorted first while you're in one. |
| `classes`, `races`, `onlyIf`, `optional`, `sync`, `xp`, `kills`, `drop` | As on a step. |

**Spots** on a goal: `{ x, y, map, text, obj, item, count, needs, radius }`. Give every goal spot a `map`: unlike a step's spots, there's no map to fall back on, and a spot without one is never pointed at. The arrow points at the nearest unfinished spot of any quest in progress. A spot is done when its objective `obj` or its `item` is, and `needs = itemID` holds it back until you have that item. The game gives no position inside instances, so spots only help in the open world and outer areas.

**Reminders** on a goal: a raid warning, a chat line and a sound.

| Reminder field | What it does |
|----------------|--------------|
| `on` | `"unit"`: you target, mouse over or see the nameplate of `name` (a boss pull counts). `"kill"`: a boss fight named `name` ends in a win, or your target named `name` dies. A mob that isn't a boss only counts while you have it targeted. `"zone"`: you enter the subzone `name`. |
| `name` | The unit or subzone name, as the game spells it (case doesn't matter). |
| `text` | What to do now. |
| `item` | Quiet once you have this item. |
| `obj` | Quiet once this objective is done. |
| `needs` | Only once you have this item. |
| `missing` | Only while the quest isn't in the log (quests that start inside; mark the goal `startsInside`). |
| `ready` | Still fires when the quest is ready to hand in (hand-in reminders). |
| `onlyReady` | Fires only when the quest is ready to hand in. |
| `active` | Fires only while the quest is in the log and not yet ready. |

A reminder fires once per visit while its quest stays in the same state: it can fire again once the quest is picked up or ready to hand in. A loading screen starts a new visit. Give every in-dungeon interaction a reminder: items to click, NPCs to talk to after a boss, quest items to loot from a boss, spirits to use an item on.

Include the quests that start inside, and only one faction's versions of a quest.

## Folders, Next guide and one-time guides

Give every guide a `folder` ("Dungeons/Blackrock Depths", "Levelling/Horde 1-60", "Quests", "Professions", "Reputation", "Endgame/Attunements"). The Guides menu nests folders by `/`. Inside a folder a finished steps guide goes straight on to the next unfinished steps guide in list order (checklists are passed over: they open in their dungeon), and the header's Next guide button jumps there any time. So list a folder's guides in play order in `index.wowlua`. A finished guide in a folder stays listed with a tick.

`oneTime = true` suits one-off errands ("go get quest X"): once every step is done, the guide closes and drops out of the lists (in a folder it stays with a tick).

## Guide packs

A guide pack is a separate addon that adds guides to ClaudeGuide without changing it. Its TOC lists ClaudeGuide as a dependency, so ClaudeGuide loads first, and its files call `ClaudeGuideAPI.RegisterGuides` while they load:

```toc
## Interface: 16001
## Title: My guide pack
## Dependencies: ClaudeGuide

MyPack.lua
```

```lua
-- MyPack.lua
ClaudeGuideAPI.RegisterGuides("My pack", {
    {
        id = "mypack-first-chain",
        title = "My quest chain",
        folder = "Quests",               -- listed as My pack/Quests
        minLevel = 35, maxLevel = 45,
        steps = {
            { kind = "accept", quest = 12345, map = 1445, x = 35.0, y = 46.4,
              text = "Accept |cffffd100First Quest|r from Some Npc", targets = { "Some Npc" } },
            { kind = "turnin", quest = 12345, map = 1445, x = 35.0, y = 46.4,
              text = "Turn in |cffffd100First Quest|r to Some Npc", targets = { "Some Npc" } },
        },
    },
})
```

The guides are plain Lua tables in the format of this page. Map ids are numbers (`1445` is Dustwallow Marsh): the constants of [`src/maps.wowlua`](../src/maps.wowlua) exist only inside ClaudeGuide. No compiler checks a pack, so ClaudeGuide checks each guide lightly when it registers: a non-empty `id` of letters, digits, `-`, `_` and `.`, a `title`, and either `steps` (each a table with a known `kind` and a `text`) or, with `mode = "checklist"`, `goals` (each with a `quest` number and a `title`). Other fields are taken as they are.

- Every guide of the pack goes into a top-level folder named after the pack (`My pack`, or `My pack/Quests` for a guide with `folder = "Quests"`). A `/` in the pack's name becomes `-`. So a pack's guides form their own routes (Next guide, guide groups) and never join one of ClaudeGuide's. A pack can't take the name of one of ClaudeGuide's own top-level folders.
- Pack guides come after ClaudeGuide's own in the Guides menu and `/cg list`, in the pack's order, packs in the order they registered.
- A pack can't replace a guide: a guide whose id is already taken (by one of ClaudeGuide's guides, another pack's, or one of their `replaces`) is skipped, and a `replaces` entry naming such an id is dropped. Inside one pack, the first guide with an id wins.
- Progress is saved per character under the guide's id, as for every guide, so keep ids stable: a renamed guide loses its progress unless the new one lists the old id in `replaces`. A pack guide added since the last login is announced and may open by itself, like a new guide of ClaudeGuide's.
- Registering the same pack name again replaces that pack's guides (`RegisterGuides("My pack", {})` removes them).
- A guide that fails the check is skipped and the rest still register. A pack whose guides aren't a list, or without a name, is not loaded. Either way chat gets one line per pack per session, naming the first problems, after login.

`RegisterGuides(packName, guides)` returns the number of guides added and, when something was skipped or the pack was rejected, a short text saying what. Registering after login works too: the guides show at once. `ClaudeGuideAPI.version` is `1`, and `ClaudeGuideAPI.GetPacks()` returns `{ [packName] = number of guides }` for every pack registered.

## Getting the facts

Never guess quest IDs or coordinates.

- Quest IDs, NPCs and their spots: in the game, [Wowhead](https://www.wowhead.com/), and the Questie and ForeverQuest databases in your `AddOns` folder.
- Objective order for `obj`: the order the quest log lists them.
- If a spot is still a guess, say so in the note: "Approximate spot: ...".
- Route around terrain with `via` rather than letting the arrow point through a mountain.

## Check and test

Run these at the repository root (see [the root README](../../README.md#for-developers) for installing wowlua):

```sh
wowlua check    # type-checks every guide against the schema: must report 0 errors
wowlua test     # every guide opens and draws every step, every reminder fires, and the engine's tests
```

`wowlua build --release` makes the build players get, in `dist/release/`. `wowlua dev` builds, watches and copies the addon into your game while you work.

## Guide groups

A folder's guides, in the order `index.wowlua` lists them, are one route cut into guides by level: a
guide group. The first guide's first step to the last guide's last step is one long list, and
everything that plans ahead reads it that way:

- "Next guide" and opening the next guide by itself when one is finished.
- Hubs and cities count your returns over the whole route, and weigh the rest of this guide and the
  next one for the hearthstone advice.
- In a city with an Auction House, Buyables covers the route up to the next place with an Auction
  House, across guides; the bank advice splits what you carry into what the route needs before your
  next bank (keep it) and after it (bank it).

So put a group's guides in the list in play order, give each the same `folder`, and leave other
guides out of that folder. Checklists in the folder are left out of the route (they open in their
dungeon), and so are guides for another race or class (`classes`, `races` on the guide).
