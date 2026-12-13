# ClaudeGuide

Step-by-step guides for **World of Warcraft: Forever**. A small window shows the step you're on, a floating arrow points to where it happens, and the guide moves on by itself as you accept quests, finish objectives, loot items and hand quests in. Dungeons get a checklist of every quest inside, with alerts at the right moment.

- [Install](#install)
- [The welcome screen](#the-welcome-screen)
- [The window](#the-window)
- [The arrow](#the-arrow)
- [Map pins](#map-pins)
- [Nameplate marks](#nameplate-marks)
- [Unit alerts](#unit-alerts)
- [Guides and folders](#guides-and-folders)
- [Dungeon checklists](#dungeon-checklists)
- [Auto quest](#auto-quest)
- [Lean mode and steps that don't apply](#lean-mode-and-steps-that-dont-apply)
- [Quest log](#quest-log)
- [Playing in a party](#playing-in-a-party)
- [Companion addons](#companion-addons)
- [Slash commands](#slash-commands)
- [Keys](#keys)
- [Feedback](#feedback)
- [Your progress and settings](#your-progress-and-settings)

## Install

1. Download `ClaudeGuide-<version>.zip` from the [latest release](https://github.com/apt-dzhem/wow-forever-claude-bridge/releases/latest).
2. Extract it into `World of Warcraft/_forever_/Interface/AddOns/`. You get two folders, `ClaudeGuide` and `MobSpawns`. Check that the file `AddOns/ClaudeGuide/ClaudeGuide.toc` exists (not `AddOns/ClaudeGuide-0.5.0/ClaudeGuide/...`).
3. Fully restart the game. A `/reload` does not pick up new addon folders.

To update, delete the two old folders and extract the new zip. Your progress and settings stay.

## The welcome screen

The welcome screen opens on your first login with ClaudeGuide. It lists the [companion addons](#companion-addons) and shows which ones you have installed. Open it again any time with `/cg welcome`.

## The window

`/cg` opens and closes the window. Drag it by its background to move it.

### Header

| Part | What it does |
|------|--------------|
| Title and "Step 12 of 80" | The open guide and where you are in it (a checklist counts its quests instead). The thin bar under it is your progress. |
| **Guides** | The guide menu: your guides, in folders, with how far you are in each. A folder opens beside the menu, one level at a time. Under the guides, **Reset this guide's progress** starts the open guide over (not shown for a dungeon checklist). The last lines, **Welcome & addons** and **Send feedback**, open the welcome screen and the [feedback dialog](#feedback). |
| **-** / **+** | Folds the window down to the step card, or opens it again. |
| **x** | Closes the window. |
| **Next guide >** | Shows when the guide is in a folder with an unfinished guide after it. Jumps to that guide. |
| "ends ~48.6" | At the end of the progress bar: the level you'll be at when the guide is done, from your XP now, the quest XP left at your level and the kill XP that comes with it at your pace. Green when the next guide of the folder starts at or below it. Orange with the next guide's level ("ends ~48.6, next guide 49") when it starts higher: keep the optional steps, or expect to grind. |

### The step card

The card shows the current step. When you're on several steps at once (an any-order group, or other quests you can work on here), each of them gets a card: see [Current steps](#current-steps).

| Part | What it means |
|------|---------------|
| Coloured bar and icon | The kind of step: go, fly, talk, accept, complete, turn in or do. A dungeon quest gets the dungeon icon. |
| "STEP 12 · ACCEPT" | The step number and its kind. "5 spots" means the step can happen at several places. |
| Info icon | Click it for the step's note (a tip, or where exactly to look) in a panel beside the guide. Click again, its x or Escape closes it. |
| **Skip >** (top right) | Skips the step. It reads **Done >** on a step that can't tell by itself when it's finished: click it when you're done. A train step finishes by itself once you know its spell. See [Steps that tick themselves](#steps-that-tick-themselves). |
| The text | What to do. Gold quest names are links: click one to open the quest in your quest log. |
| "[49D]" before a quest | The quest's level, in its difficulty colour, and its type: `+` elite or group, `D` dungeon, `R` raid, `C` class quest. |
| Names with a crosshair | NPC and mob names you can click: ClaudeGuide targets that NPC or mob when it's nearby and marks it with a cross. When it isn't nearby your target stays as it was. |
| "~12 kills · 1450 XP @25%" | What the step costs and what it's worth: the kills it takes, the quest's XP, and the drop chance of the item. On a step where you kill, your count takes the place of the estimate: "5/12 kills". Once ClaudeGuide knows your kill time (after 100 kills on kill steps, per party size), the estimate gets its time: "0/12 kills (~4 min)". While you kill, the step's own time per kill shows: "5/12 kills · 21 s/kill". |
| "3150 XP (2575 now)" | The XP the quest really pays you, when it isn't the guide's number: a quest 6 or more levels below you pays less (80% at 6 levels, down to 10% at 10), and what your turn-ins paid lately over the guide's numbers counts too (Forever's Cozy Sleeping Bag: +3%). The quest's level comes from QuestieDB or your quest log. |
| "XP buffs: eat ..." | On a step where you kill, out of combat: eat the Well Fed food with +5% XP from kills you carry, or sleep on your Cozy Sleeping Bag (+3% XP) once you have it. At most once every 10 minutes, in chat too. The line goes once the buff is up. |
| "Start together: wait for everyone" | An escort or event the whole party has to start at the same moment. See [Auto quest](#auto-quest). |
| "Take: [item]" | On a hand-in: the reward the guide takes. [Auto quest](#auto-quest) picks it for you. |
| Objective lines | The quest's objectives with live counts, and items in your bags ("Tough Tusk: 3/8"). A grind step shows its XP target: "Level 23 + 4500 XP: 1200/4500". A tick means done. Click a line to open the quest. |
| Place and coordinates | Where the step happens: the zone and x, y, or "Checkpoint 2/4", "Spot 1/3", the cave entrance or "Searching Mob Name" while the arrow leads you there. |
| Route icon | Shows with [Mapzeroth](#companion-addons): plans the trip there by flights, boats and your hearth. |
| Pin icon | Posts a map pin of the spot in your chat. Click the pin link to put it on your map. |

A step at one NPC with several quests lists each hand-in and accept as its own line. A line that can't be done yet says why: "not in your quest log", "not finished: 3/8" or "after Quest Name".

The bottom row of the card shows only what the step needs:

| Part | What it does |
|------|--------------|
| Use-item button (left) | Uses the step's quest item. It also works in combat. When the step has no item but another current step has, the button uses that one. |
| Spell button | Casts the step's spell (Walk on Air, a teleport). It sits right of the use-item button, or in its place. It also works in combat. |
| Party ticks and crosses | Each party member: a tick when they have the step's quest, a red cross when they don't, or their progress ("Ally 3/8") when they run ClaudeGuide too. A member who runs ClaudeGuide also shows where they are: "step 41 (you 44) · 50.3" (their step in your list, and their level), or the guide they're in. It's orange when you're more than 5 steps or half a level apart, or in different guides. |
| **Find on AH** | On a buy step while the Auction House is open: searches the item (in Auctionator when you have it). |

### Steps that tick themselves

Besides quests, items and places, these steps tick themselves while they're on a card:

- A visit to a vendor, trainer, stable master, bank, mailbox, flight master, innkeeper or the Auction House: when you close its window. The innkeeper's vendor window counts as part of the visit.
- Equip an item: once you wear it, or at once when you already do.
- Cast a spell (a teleport, Walk on Air): when you cast it.
- Die and respawn: when you're alive again, at the spirit healer or at your corpse.
- Get a flight path: when you discover it, or when the flight map shows you know it already.
- Set your hearthstone: when it's set.
- Talk to an NPC: when its window closes after the step's option was picked.

Their button reads **Skip >**.

### Hubs and cities

When the step on the card is at a HUB (a place the route keeps coming back to for pickups and hand-ins, like the Crossroads) or a CITY (a bank and an Auction House), a banner shows at the top of the window, over the cards:

- The badge (HUB or CITY), the place's name, and icons for what's there: innkeeper, flight master, food and drink, repair, bank, Auction House, mailbox. Hover an icon for the NPC.
- One line: the pickups and hand-ins left on this visit, which visit this is ("visit 2/4") and how often the route comes back ("back 2×, +4 later": in this guide, and in the later guides of its folder, which are one route).
- Advice: bind your hearthstone here when the route comes back at least twice more soon (the rest of this guide and the next one) and it isn't bound here yet; sell your junk when your bags are nearly full; repair when your gear is below 40%; top up the vendor food for your level (and drink, for a class with mana) when you have fewer than 10.
- In a city with a bank: which items in your bags the route still needs, split into what to keep in your bags (needed before your next bank) and what to bank (only needed after it).
- **Buyables**: in a city it opens by itself once per visit when there's something to buy. It covers the route up to the next place with an Auction House, across guides, since that's what you have to carry until then.

In the step list a visit reads as a block: the place's row (with how many of its steps are done), then each NPC with the quests to pick up and hand in there, and the visit's other steps. At the visit you're at, each NPC row shows how far that NPC is ("here" when you're next to it), and the list makes room for the whole block. The visit's pickups and hand-ins get no cards of their own: the main card shows the one to do now, and the list shows the rest by NPC. A visit with fewer than two steps at NPCs stays a plain list.

In combat the banner doesn't come, go or change size (the card's buttons can't move then); it catches up when the fight ends.

### Pace

ClaudeGuide records your pace: every minute you play, the XP it brought (kills, quests, other such as exploration), what you mostly did (fighting, moving, a flight, waiting for the hearthstone, eating or drinking, a vendor, the bank / AH / mail, a trainer, talking to NPCs, dead, AFK, idle or a loading screen), the guide that was open, your level and the zone you were in. It also notes what happened on the way: the hearthstone used, where you set it, each flight and where it landed, each visit to a hub or city of the route, each dungeon and each death. When a guide is finished, its pace is locked as history.

The stopwatch in the window's header (or `/cg pace`) opens the pace panel on one character's whole run, every guide it played on one chart. The time on it is time played: logging off isn't on it, and a session break is a thin cut through the chart.

- **Zone**: a band for each stay in a zone, with its name.
- **Level**: your level over time played. The steeper the line, the faster you levelled; a flat stretch is time without XP. A faint line marks each hearthstone.
- **XP/h**: your XP per hour over the hour played before each moment, quests on top of kills (near the start of the record, over the time recorded so far). A big hand-in lifts it for an hour. The white line is the average of what's in view, with its value on the left.
- **Doing**: what you mostly did in each stretch: fighting, travelling, NPCs and services, or nothing. The stretches get shorter as you zoom in: an hour, then 10 minutes, down to a minute.
- **Trips**: flights, hub and city visits and dungeons, as bars with their names when they fit.
- **Events**: the hearthstone, binds and deaths, as icons.
- **Run**: the whole run, with the part in view.

Drag across the chart to zoom to that stretch. Click a zone band to zoom to that stay, the level line to zoom to that level, a trip or an event to zoom to it. The mouse wheel zooms in and out around the pointer, right-click goes back a step, and dragging the run strip moves the view along the run. **Reset zoom**, over the figures, shows the whole run again. On the left, every character on your account, and the chosen one's guides in the order it played them, with the time played on each: click one to zoom to it. Hover anything for its details: the time played and the date, your level, the zone and guide, and the XP, kills and activities of what's under the pointer.

Over the chart, five figures for what's in view: XP per hour (and while gaining XP), time played, levels gained, the share of quest XP, and hearthstones, flights and deaths; then, at your XP per hour of the last hour played, how long the open guide still takes and when you'll reach 60. Under the chart:

- **Where the time in view went**: each activity with its time and share.
- **Levels**: each level reached in view and the time you played at the level before ("47 in 58 min"), next to the same level by another character on your account: green when faster, red when slower. "(part)" marks a level ClaudeGuide only saw part of. The time per level is counted the way Pace counts, every second the game runs, so it comes close to `/played` without asking the server for it.
- **Kills**: how many you killed in view, your time per kill (the median time from one kill to the next, on kill steps outdoors, for the party size you played most), the time in the fight per kill, and the share of rested XP in your kill XP.

The header's "~42 min left" is the rest of the open guide at your pace: the quest XP left at your level and the kill XP that comes with it. The panel's title row shows your hearthstone: ready, or how long until it's back, and where it's bound (the stopwatch's tooltip says the same).

Minutes recorded before ClaudeGuide kept the level and zone still show: their level comes back from your level-ups and the XP of each minute, their zone band carries the guide's name, and their flights come from the minutes spent flying.

### Hearthstone

A guide can offer a trip both ways: hearth, or fly (or ride) there. Exactly one of the two steps shows, and ClaudeGuide picks the quicker one:

- The hearthstone is ready (a shaman's Astral Recall counts too): hearth.
- It's cooling down, but it's back sooner than the other way would get you to where it's bound: wait for it. The card counts down ("Hearthstone back in 3:40 (the other way takes ~11 min)") and tells you to kill what's around meanwhile, so the wait still brings XP. The other way is priced by [Mapzeroth](#companion-addons) when it's installed (flights, boats, zeppelins), else as a straight ride.
- It's back later than that: the step for the other way shows instead.

Once you've hearthed, the step for the other way never comes up after you land. If the answer changes on the way (the hearthstone comes back while you ride to the flight master), the guide switches to the hearth. When your hearthstone is bound somewhere else, the other way shows, so a guide never sends you to the wrong inn. ClaudeGuide remembers the spot you bound at for each character.

### Buyables

The coin in the window's header (or `/cg buy`) opens **Buyables** beside the window: what the open guide's quests still need that you can buy at the Auction House instead of farming. Per step it lists each item, how many you still need, and what that costs at [Auctionator](#companion-addons)'s last scan prices, with the total on top. An item counts when Auctionator has a price for it, so quest items and soulbound drops are left out. A quest you don't have yet shows `?` for the count, from its item objectives in QuestieDB, and stays out of the total.

It opens by itself when you open the Auction House and the guide has something to buy, and closes with it. Under the items, **Speed-ups** (optional, not in the total) lists what makes the levelling faster that you don't carry yet: Well Fed food with +5% XP from kills for your level, a Camp Tent for rested XP, and wood and tinder for a campfire. At the Auction House, click an item to search it, or **Search all on the AH** to search every item at once.
| Share icon | Shares the step's quest with your party when someone is missing it, else opens it in your quest log. |
| Spawn icon | On a step to kill one unique enemy (a named or rare mob): marks its spawn points on the map and lets MobSpawns' arrow lead you through them. Right-click clears the marks. Needs [MobSpawns](../MobSpawns/README.md), and Questie or RestedXP for the marks. Without one of them it only says so in chat. |
| Chat icon | Posts the step to party chat: the quest, what to do with its live count, and a map pin. |

### Current steps

You can be on several steps at once, the way RestedXP shows them: every step of an any-order group still to do, and other steps you can work on right now (objectives of quests you already have, in the same area, before the next flight). Each gets a card and is highlighted in the step list. The main card comes first, the others follow in guide order.

One of them is the main card, with everything above: the arrow points at it, and it has the name links and the use-item button. That's the nearest step of a group, or the first one when they have no place. It always sits right under the header, so its use-item button stays put in combat. The others are small cards with their number, kind, distance, text and live objectives:

- A complete quest whose hand-in is within 150 yards also gets a card, even when the guide passed that step earlier. Skip takes it away.
- Click a small card to make it the main one. The guide keeps its place.
- Its **Skip** (or **Done**) button ticks that step off.
- An item icon means the step uses an item. The main card's use-item button has it when the main step has none.

### The step list

Under that is every step of the guide. The current step has a blue bar, finished steps a tick.

- Click a step to go to it.
- Hover a step to see its text, note and coordinates.
- Right-click a step for **Mark as skipped** or **Mark as to do**. Skipped steps are greyed out. **Report a problem with this step** opens the [feedback dialog](#feedback) about that step.
- Click a gold quest name in a row to open the quest.

The list scrolls to the current step, also after a reload.

## The arrow

The floating arrow points at the current step's spot.

- It is blue when you face the spot and turns red as you turn away. It turns green and bounces when you're there.
- Below it are the distance and what to do. Without a spot it rests grey and says "no waypoint" or "in a dungeon" (the game gives addons no position inside instances).
- Steps can have checkpoints that lead around mountains, cliffs and water. The arrow walks you through them in order.
- A step inside a cave points at the cave's entrance first, then at the spot inside.
- A step with several possible spots points at the nearest one you haven't checked yet. On a circuit (a camp you walk round) it starts over once you've checked them all, or a spot comes back when its mobs respawn.
- On a kill step it can search the spawn and patrol points of the step's mobs, with MobSpawns.
- While Mapzeroth leads a route, ClaudeGuide's arrow steps aside.
- While you're dead and released (a ghost), it points at your corpse. On a step to respawn at a spirit healer, it points at that spirit healer instead, when the step has its spot.

Drag the arrow to move it. Right-click it to open or close the window. `/cg arrow` hides or shows it, `/cg lock` locks it in place.

## Map pins

ClaudeGuide puts pins on the world map and the minimap:

- The step on the main card and the next four steps with a place. Each pin has the step's number from the step list and the colour of its kind. The main step's pin is the biggest and lies on top.
- The main step's checkpoints still to walk and its cave entrance, as small blue dots.
- A step with several spots gets a pin on each. Spots you've checked are faded.
- The minimap pin the arrow points at stays on the minimap's edge when it's out of range. While the arrow searches a kill step's mobs, that's the step's own pin.

Hover a pin to see its step. `/cg pins` turns the pins off and on. They need Questie or RestedXP, which bring the map library ClaudeGuide uses. Without one of them there are no pins.

## Nameplate marks

A mark shows over the nameplate of the main step's NPC or mob: a yellow `!` over an NPC you pick a quest up from or talk to, a yellow `?` over one you hand a quest in to, and a red cross over the mobs you kill on the step. At most five at once. Inside dungeons and raids there are none: the game doesn't let addons mark nameplates there.

Tip: turn on friendly nameplates in the game's options (Shift+V), so NPCs get a nameplate too. If they still don't, type `/console nameplateShowFriendlyNPCs 1` once.

## Unit alerts

Some steps watch for a unit: a rare, a named mob, or an NPC that walks around. When its nameplate shows up or you mouse over it, a raid warning names it, with a sound, a chat line and a flash of the game's icon in your taskbar. Once a minute per unit at most. A step to kill one named mob watches for that mob by itself.

## Guides and folders

Open the **Guides** menu or type `/cg list` to see every guide. Guides sit in folders such as Dungeons, Levelling, Quests, Reputation, Professions and Endgame. Click a folder to open it beside the menu, and click it again to close it: only one branch is open at a time, and it's open again the next time. Each guide shows how many of its steps are done (a checklist: its quests).

- **Your race and class:** a folder lists the guides for your character. Guides for other races or classes (another race's starting zone) sit together under **Other races and classes** at the end.
- **Start here:** a levelling route's folder starts with the guide to play now: of the guides for your race and class that aren't done, the first of those that start closest to your level, at or below it.
- **Level ranges:** a folder with more than 14 guides lists them by level range ("Levels 20-28").
- A panel taller than your screen scrolls with the mouse wheel.

- `/cg <id>` opens a guide by its id. `/cg list` shows each guide as "Title (id), 3/12".
- In a folder, a finished guide goes straight on to the next guide in that folder. The **Next guide >** button jumps there any time.
- A folder's guides, in order, are one route: hubs count your returns over all of it, and a city's Buyables and bank advice look ahead across its guides. Guides for another race (a starting zone) or class (a class branch) are left out of your route.
- A new guide that took over an older one (renamed or merged) keeps you on it: you move to the new guide.
- A finished guide in a folder stays in the list with a tick. A one-time guide outside a folder disappears once it's done.
- A new guide opens by itself after an update when it fits your level. Others are announced in chat. An update with many new guides at once (a whole route) is announced in one line, and none of them opens by itself.
- At level 55 a Horde character with a guide open (not a dungeon checklist) gets one reminder to pick up Blood and Thunder from Warlord Goretooth in Kargath. The note he gives starts Warlord's Command, a Lower Blackrock Spire quest.

The guides that ship with ClaudeGuide are for the Horde:

- **Levelling / Horde 1-60** and **Levelling / Horde 1-60 (dungeons)**: a levelling route from 1 to 60 for every Horde race and class, solo or with the dungeon runs that pay. Each race starts in its own zone and the routes meet at the Crossroads at about 12. Open the folder and pick **Start here**: it's the guide for your race, class and level. Quests the route skips are optional steps that lean mode hides (`/cg lean` off shows them), and the short kill steps end at a level and XP target, so doing those quests shortens them.
- Dungeon quest runs (Blackrock Depths, Lower Blackrock Spire, Dire Maul East, Maraudon, Sunken Temple, Blackmaw Hold, Zul'Farrak and the dungeons on the levelling route), attunements and endgame errands.

You can [write your own](docs/writing-guides.md).

## Dungeon checklists

A checklist shows every quest of a dungeon at once instead of one step at a time. When you enter the dungeon (or its zone), the guide window offers it with an orange **DUNGEON** button under its header: click it to swap to the checklist, and click the button again (now **Back to** your guide) to swap back. `/cg dungeon` does the same. Nothing swaps by itself, on the way in or out, unless you turn on `/cg autozone`. Its reminders fire either way. When a dungeon has checklists in several folders, you get the one in the folder of the guide you had open.

- The quests are small rows, like the step list, under a heading per section: **PICK UP** (you can take it now), **IN PROGRESS** (you have it and something moved), **NOT STARTED** (you have it, nothing done yet), **TURN IN**, **CAN'T PICK UP** and **DONE**. Each heading shows its count; click it to fold or open the section (DONE starts folded). Within a section, the quests of the room you're in come first.
- The right of a row says the most useful thing at a glance: "inside" for a quest that starts or ends in the dungeon, the counts still open ("3/8"), or why you can't take it ("Lvl 58", "Paladin", "Chain 2/5", "Friendly", "Locked out"). Hover a row for more.
- **Why you can't take it** comes from the guide's own conditions and, when you have them, the **Dungeon Journal** (ForeverDungeonJournal: the level a quest needs, its class, profession and race, quests that lock it out, quests not on Forever, and the chain of quests before it) and **QuestieDB** (prerequisites, reputation, profession skill). Quests for other classes are listed there too ("Priest only"), so you know what your party can take.
- Click a row for the quest's card, above the list: everything about it in one place. Why you can't take it yet, with the chain before it (done, in your log, and the next one with where it starts), the journal's objective or your live objectives, the items it needs from your bags, where it starts and ends, the journal's warning and note, the guide's tip, the effort and the rewards. Where to go now (its turn-in once you have it, else its pickup) has the step card's **Route** and **Pin** icons after it. Top right, the Dungeon Journal's book opens the journal at the quest (at the chain's next quest when that's what holds it back) and the quest log's **!** opens it in your quest log. The step card has the same two for a dungeon quest, left of Skip: one icon per action, the same in every view. Click the row again, or x, to close the card. The quest's name on the card opens it.
- Alerts tell you what to do at the right moment: when you see or target a unit, pull or kill a boss, see your target die, or enter a room ("loot the key", "talk to the spirit now"). They show as a raid warning with a sound and a chat line, and stay on top of the checklist for a few minutes.
- Before you leave (after a boss kill, or when you cast your Hearthstone) it lists the quests you hand in inside.
- A target button and a use-item button show at the top while a quest needs them.
- The arrow points at the nearest unfinished spot of your quests in the open world around the dungeon. Without one it points at a quest to hand in, then at one you can pick up now.

## Auto quest

When you talk to an NPC, ClaudeGuide accepts and hands in the open guide's quests for you. It also does what the step on the card says at that NPC:

- At a flight master, it opens the flight map. It doesn't take the flight: with [Mapzeroth](#companion-addons) the trip goes past this flight master, so Mapzeroth's ring marks the flight to click. `/cg autofly` (off by default) takes the flight to where the step goes by itself; without a flight there from this flight master, it says so in chat and leaves the map open.
- At an innkeeper, it sets your hearthstone and confirms it.
- At an NPC with talk options, it picks the option the step names.
- When the step names its flight master or innkeeper, only that one: another innkeeper you talk to on the way doesn't get your hearthstone.

Then:

- Hold **Shift** while you talk to the NPC to do it yourself.
- When a quest offers a choice of rewards, ClaudeGuide takes the one the guide names (the card says "Take: [item]"). When the guide names none, or the quest doesn't offer it, the choice is yours.
- Escorts and events the party has to start together are never accepted or handed in for you. The card says "Start together: wait for everyone".
- Inside a dungeon or raid it does nothing, so the group can get ready for what a hand-in or a talk option starts.
- It leaves the quests of skipped steps alone.

`/cg auto` switches between three modes:

| Mode | What it does |
|------|--------------|
| On for this guide's quests | The default. Only the open guide's quests. |
| On for every quest | Every quest, except grey ones, and every hand-in. |
| Off | Nothing: no quests, flights, hearthstone or talk options. |

Flights (with `/cg autofly`), the hearthstone and talk options only ever follow the steps on your cards, in both modes that are on.

## Lean mode and steps that don't apply

Some steps only apply to some characters: another class, a quest you don't have or already did, another level or zone, an item you don't carry, a spell you already know, a purchase you can't afford or don't need (your weapon is better), or a skill you don't have. ClaudeGuide skips those steps. They don't show in the list or the counts, and the arrow and auto quest leave them alone. The guide looks again when your quest log, bags, zone, level, XP, spells, money, gear or skills change.

Guides also mark low-value steps as optional. **Lean mode** skips them. It is on by default. `/cg lean` turns it off, and optional steps show with an "optional" tag.

## Quest log

ClaudeGuide checks your quest log against your route: the open guide from the step you're on, the next guides in its folder, and the dungeon checklists on the way.

- **In the quest log**, the quest you open shows a ClaudeGuide line next to the Back button, or under the title of its own window. It names the step that uses the quest next ("Step 41: turn in at Marshal's Refuge", or "Duo 53-54, step 12: complete" in a later guide), its dungeon's checklist, or the step that needs it done first. A quest the route doesn't use again says **Not on your route**, in orange.
- **At login and with `/cg questlog`**, chat lists the quests in your log the route never uses again. Click one to open it in the quest log. ClaudeGuide never abandons anything: that's up to you. It leaves out escorts and events the party starts together, class quests, and quests a later step or quest still needs.
- **Missing prerequisites**: when a later step accepts a quest whose prerequisite isn't done, isn't in your log and isn't picked up earlier on the route, chat says which. Once per session for each quest, at login and when you open a guide. `/cg questlog` lists them all again. The prerequisites come from QuestieDB.

## Playing in a party

- **Chat icon** and `/cg share` post the current step to party chat, at most once every 10 seconds.
- **Share icon** shares the step's quest with members who don't have it.
- **Party ticks and crosses** on the card show who has the step's quest. Members who run ClaudeGuide too also show their progress, and where they are: their step and level next to yours, orange when you drift apart.
- **Auto share**: a guide quest you accept is shared with the party members who run ClaudeGuide and don't have it, once per quest, a moment after you accept it. A member the guide's step for it isn't for (another class or race), or who is past that quest in the same guide, doesn't count. Quests the whole party has to start together (escorts, events) are never shared. `/cg autoshare` turns it off or on again.
- Auto quest works in an open-world party like it does solo.

## Companion addons

ClaudeGuide works on its own. These addons add to it. ClaudeGuide loads after them when you have them.

| Addon | Folder | What it adds | Get it |
|-------|--------|--------------|--------|
| Questie and QuestieDB | `Questie`, `QuestieDB` | Quest levels and class tags ("[49C]") from QuestieDB, and the prerequisites the [quest log](#quest-log) check warns about. Questie (or RestedXP) brings the map library the [map pins](#map-pins) need. MobSpawns needs QuestieDB, and Questie (or RestedXP) to mark the map. | [Questie](https://www.curseforge.com/wow/addons/questie), [QuestieDB](https://www.curseforge.com/wow/addons/questiedb) |
| DungeonJournal | `ForeverDungeonJournal` | The dungeon icon and the `D` tag on dungeon quests, Forever's own dungeons included. Why a [checklist](#dungeon-checklists) quest can't be picked up yet (level, class, profession, prerequisite chains), and the book icon that opens the journal at a quest. | [CurseForge](https://www.curseforge.com/wow/addons/dungeonjournal) |
| ForeverQuest | `ForeverQuest` | A quest tracker and world-map markers for Forever. | [CurseForge](https://www.curseforge.com/wow/addons/foreverquest) |
| ForeverGuide | `ForeverClassGuide` | A class guide: talents, trainer abilities, buff food, professions. | [CurseForge](https://www.curseforge.com/wow/addons/foreverguide) |
| Auctionator | `Auctionator` | **Find on AH** searches in Auctionator's shopping tab, and [Buyables](#buyables) shows its prices. | [CurseForge](https://www.curseforge.com/wow/addons/auctionator) |
| Mapzeroth | `Mapzeroth` | The Route icon. A step in another zone starts a route there by itself, and travel steps are left to Mapzeroth, except a trip with an item to use on the way. A fly step's route goes past its flight master, so Mapzeroth's ring marks the flight to click. | [CurseForge](https://www.curseforge.com/wow/addons/mapzeroth) |
| MobSpawns | `MobSpawns` | The Spawn icon, and kill steps that search their mobs' spawn points. | In the ClaudeGuide zip. See [MobSpawns](../MobSpawns/README.md). |

## Slash commands

`/claudeguide` works everywhere `/cg` does. With ClaudeBridge installed, `/cb guide` does too.

| Command | What it does |
|---------|--------------|
| `/cg` | Opens or closes the window. |
| `/cg welcome` | Opens the welcome screen. |
| `/cg list` | Lists every guide, by folder, with its id and your progress. |
| `/cg <id>` | Opens the guide with that id. |
| `/cg next` | Skips the current step (Skip / Done). |
| `/cg back` | Goes back one step. |
| `/cg pin` | Posts a map pin of the current spot in your chat. |
| `/cg route` | Mapzeroth plans the trip to the current step. |
| `/cg share` | Posts the current step to party chat. |
| `/cg kills` | Shows the kills counted on this step. `/cg kills +5` adds 5, `/cg kills -5` takes 5 off, `/cg kills 20` sets the count. |
| `/cg arrow` | Hides or shows the floating arrow. |
| `/cg lock` | Locks or unlocks the arrow. |
| `/cg pins` | Turns the [map pins](#map-pins) off or on. |
| `/cg auto` | Switches auto quest: this guide's quests, every quest, off. Off also stops the flights, the hearthstone and the talk options. |
| `/cg autoshare` | Turns auto share on or off: guide quests you accept go to party members who run ClaudeGuide and lack them. |
| `/cg autofly` | Turns auto fly on or off (off by default): at the flight master, a fly step takes its flight by itself. Off, Mapzeroth's ring marks the flight and you click it. |
| `/cg dungeon` | Swaps to the [dungeon checklist](#dungeon-checklists) the window offers, or back to your guide. Same as the **DUNGEON** button. |
| `/cg autozone` | Turns the automatic dungeon swap on or off (off by default): the checklist opens by itself on the way in and your guide comes back on the way out. |
| `/cg lean` | Turns lean mode on or off. |
| `/cg questlog` | Lists the quests in your log your route doesn't use again, and the missing prerequisites. See [Quest log](#quest-log). |
| `/cg buy` | Opens or closes [Buyables](#buyables): what the guide needs that the Auction House sells, with prices. |
| `/cg pace` | Opens or closes the [pace panel](#pace): a character's whole run on one zoomable chart (level, XP, zones, what you did, flights, hub visits, hearthstones, deaths), for all your characters. |
| `/cg reset` | Resets the open guide's progress (not a dungeon checklist's). |
| `/cg feedback` | Opens the [feedback dialog](#feedback): a bug, a problem with a guide, or an idea. |
| `/cg bug` | Opens the feedback dialog for a bug report. |
| `/cg help` | Lists the commands in chat. |

## Keys

The game's Key Bindings list ClaudeGuide's keys under AddOns:

| Key | What it does |
|-----|--------------|
| Use the step's item | The use-item button. |
| Cast the step's spell | The spell button. |
| Target the step's mob | Targets the main card's mob or NPC when it's nearby and marks it, like a click on its name. In a checklist, the quest's target button. |

They also work in combat. A step that comes up during a fight gets the keys once the fight is over.

## Feedback

A bug, a wrong step, or an idea? Report it from the game:

- `/cg feedback` opens the feedback dialog, and `/cg bug` opens it for a bug.
- **Guides** > **Send feedback** opens it too.
- Right-click a step in the list and pick **Report a problem with this step** for a guide issue about that step.

Pick what it is: **Bug**, **Guide issue** or **Idea**. For a guide issue, pick what's wrong: a wrong or missing step, a bad marker, arrow or route, unclear or wrong text, a wrong quest, NPC or item, or something else. The title is optional: left empty, the report gets the one shown in grey, such as "[Guide] Bad marker: Rot and Regret, step 12". Describe the problem and click **Make report**.

An addon can't open a web page, so the dialog gives you two things to copy. Click a box and press Ctrl+C.

1. A link to the [issue tracker](https://github.com/apt-dzhem/wow-forever-claude-bridge/issues) with the form filled in. Paste it in your browser's address bar. You need a GitHub account to send it.
2. The same report as text. Paste it into the issue when the report was too long for the link (the dialog says so), on Discord, or when you closed the browser tab.

Under **Sent with it**, the dialog shows everything that goes with your report:

| What | Why |
|------|-----|
| The ClaudeGuide and MobSpawns versions, and the game's version and build | Which code you run. |
| The open guide, and the step: its number, kind, quest ID, text, note and place | Which step it's about. |
| Your zone and subzone, map ID and coordinates | Where you stand. |
| Your level, race, class and faction | Steps depend on them. |
| Lean mode and auto quest | They change which steps you see and what happens at an NPC. |
| Which companion addons are loaded | Some parts of the card need them. |
| For a bug: the action the game blocked, if that was in the last hour | What went wrong. |

Nothing personal goes with it: no character, realm, guild or party names. The issue tracker is public, so don't type them into the description either.

ClaudeGuide keeps your last 20 reports in `ClaudeGuideDB`.

## Your progress and settings

ClaudeGuide saves your progress and its settings in `ClaudeGuideDB` in your `WTF` folder. It is one file for your account, but each character has its own open guide and its own place in every guide: an alt starts where it is, not where your main is. Each character also keeps its last 1000 kills (for its kill time), its level-ups and what its last turn-ins paid. The settings (window, arrow, map pins, lean mode, auto quest, auto share) are shared. A guide update keeps your place. **Reset this guide's progress** in the Guides menu (or `/cg reset`) starts the open guide over, and puts you back where your quest log says you are.

Progress saved before 0.4 was shared by all your characters. It goes to the first character you log in with whose level fits the guide it had open; your other characters start fresh. That character's open guide is placed again from its quest log, since another character may have moved it.

If the game ever blocks an action and names ClaudeGuide, ClaudeGuide says so in chat. Please report it with `/cg feedback`: in the hour after it, the dialog opens as a bug report with that action attached.
