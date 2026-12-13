# Changelog

One release ships ClaudeGuide and MobSpawns together in one zip, both at the version of the tag.

## Unreleased

### ClaudeGuide

- Dungeon checklists, redrawn like the step list: the quests are small rows under a heading per section, in this order: **PICK UP** (you can take it now), **IN PROGRESS** (you have it and something moved), **NOT STARTED** (you have it, nothing done yet), **TURN IN**, **CAN'T PICK UP** and **DONE** (folded until you click its heading; any heading folds). A row shows the counts still open, "inside", or why you can't take it. Click a row for the quest's card: why not (with the chain of quests before it, the next one and where it starts), the objective or your live objectives, items, where it starts and ends, warnings, tip, effort and rewards, with the step card's icons: **Route** and **Pin** after where to go now (the turn-in once you have it, else the pickup), and top right the Dungeon Journal's book (at that quest, or at the chain's next quest) and the quest log's **!**. The step card shows the book and the **!** for a dungeon quest too.
- Why a quest can't be picked up comes from the guide's conditions plus, when loaded, the Dungeon Journal (level, class, profession, race, lock-outs, quests not on Forever, prerequisite chains) and QuestieDB (prerequisites, reputation, skill, exclusive quests). Quests for other classes are listed under CAN'T PICK UP instead of hidden. The arrow no longer points at a pickup you can't take yet.
- A dungeon's checklist is offered, never forced on you: entering a dungeon (or an outdoor area) with a checklist no longer swaps your guide away. The guide window shows an orange **DUNGEON** button under its header instead; it swaps to the checklist, and while the checklist shows, the same button takes you back to your guide (/cg dungeon does either). Leaving the dungeon no longer swaps back by itself either. The checklist's reminders and hand-in calls fire while you stay on your guide. /cg autozone (off by default) brings back the automatic swap on the way in and out.
- Mapzeroth no longer takes over a trip with an item to use on the way: a go step with `useItem` (the Shrouding potion through Darkwhisper Gorge into Mount Hyjal) stays on the card with its checkpoints, instead of being handed to Mapzeroth, which would plan the trip without the item.
- Hand-ins that need a reputation standing wait for it: a turn-in step whose quest still has an unfinished reputation objective (a Deadwood or Winterfall Ritual Totem at Unfriendly with Timbermaw Hold, which Kernda only takes at Neutral) no longer applies, so the guide doesn't send you to an NPC who won't take it. Once the standing is there the quest is complete and the step comes back as a hand-in nearby.
- Flights are never taken by themselves: at the flight master a fly step opens the flight map and leaves the click to you. With Mapzeroth installed, a fly step's route goes past its flight master (also within the zone), so Mapzeroth's ring marks the flight to take. /cg autofly (off by default) brings back taking the flight by itself.
- Item icons next to item names on the card: the bank and top-up advice, bag counts, the checklist's use-item hint and the reward line.
- Blackrock Depths: A Taste of Flame gets a use-item button for the Altered Black Dragonflight Molt, a warning when Bael'Gar shows up and another when he dies: use the molt on his corpse straight away, it despawns.
- Kill counts: a step on a quest's kill objective shows the quest log's count ("6/10 kills"), kills made on earlier steps included, instead of only the kills counted while the step was current ("2/10 kills" with 6/10 in the quest log). Steps for drops still count their kills against the estimate.
- Skipping an accept skips its quest's later steps: Skip (or Mark as skipped) on an accept step, or on a talk step's accepts, for a quest you haven't taken drops that quest for the character. Its objective, travel and hand-in steps in every guide no longer apply, nor do the quests that need it first (QuestieDB) and their steps. A chat line says so. A later accept step of the same quest still shows, and accepting the quest after all, or Back over the skipped accept, brings everything back. Steps the guide passes because they don't apply to you drop nothing.
- Pace panel, redrawn: one chart per character for its whole run, every guide on one axis of time played, from the whole run down to the minute. Lanes for the zone, your level over time, your XP per hour over the hour played before each moment (quests on kills, with the average in view), what you mostly did, trips (flights, hub and city visits, dungeons) and events (hearthstone, binds, deaths), plus a strip of the whole run. Drag across the chart to zoom to a stretch; click a zone, the level line, a trip, an event or a guide in the list to zoom to it; the wheel zooms, right-click goes back, Reset zoom shows the whole run. Five figures and a breakdown of where the time went follow the view, with the levels gained in it next to another character's run, and the time left in the guide and to level 60 at your XP per hour of the last hour played. The colours keep one meaning each in every lane and were checked for colour blindness.
- Pace now records each minute's level and zone, the hearthstone used and set, flights with where they landed, hub and city visits, dungeons and deaths. Minutes recorded before keep working: their level is worked out from the level-ups, their flights from the minutes spent flying. The minute saved at logout keeps the last level read in the world (the client had already let go of your XP, so the level line dipped there), and the chart ignores such readings in minutes saved before.

## 0.6.0

ClaudeGuide 0.6.0 and MobSpawns 0.6.0 (unchanged). A Horde levelling route from 1 to 60 for every Horde race and class, solo and with dungeons; a Guides menu in side panels; the hub view; guide packs.

### ClaudeGuide 0.6.0

- Levelling route, Horde 1-60: two folders, **Levelling / Horde 1-60** (solo) and **Levelling / Horde 1-60 (dungeons)**, for all five Horde races (Orc, Troll, Tauren, Undead, Skyborne) and every class they can play. Each race starts in its own zone (Durotar, Mulgore, Tirisfal Glades, Zephras Isle) and meets the others at the Crossroads at about 12; from there one path runs to 60 through the Barrens, Hillsbrad, Thousand Needles, Desolace, Stranglethorn, the Riverglades, Tanaris, Feralas, Dustwallow, the Hinterlands, Un'Goro, Felwood, the Plaguelands, Winterspring, Silithus and Mount Hyjal. Class quests and trainer visits are in it for every class, gated by class. The dungeon folder adds the runs that pay (Wailing Caverns, Shadowfang Keep, the City of Dalaran, The Drowned City, Maraudon, Zul'Farrak, Blackmaw Hold, Blackrock Depths, Lower Blackrock Spire and more), each with a checklist that opens inside.
- The route was written from WoW Forever's own quest data and timed, choice by choice, with a levelling simulator calibrated on logged play: quests are kept where they pay for your class, short kill steps at named camps close the gaps. Quests the route skips are still in the guides as optional steps: lean mode (on by default) hides them; turn it off with `/cg lean` to quest more, and the kill steps that end at a level and XP target shorten or drop by themselves. It hasn't been played through in game yet: report anything wrong with `/cg feedback`.
- "Start here" in a route folder picks the guide for your race, class and level, so a character can join at any level.
- Guides menu: a folder opens in its own panel beside the menu, one level at a time, instead of growing the menu down the screen. The open branch is remembered. Names that don't fit are cut short, never wrapped over the next row.
- A folder lists the guides for your race and class; other races' starting zones and other classes' guides sit under "Other races and classes". A levelling route's folder starts with "Start here:", the guide to play now for your level. A folder with more than 14 guides is split into level ranges, and a panel taller than the screen scrolls.
- Hubs and cities: the banner sits at the top of the window, over the cards, with one line for the visit ("2 pickups, 1 hand-in · visit 1/3 · back 2×, +4 later"). In the step list a visit reads as a block: the place, then each NPC with the quests to pick up and hand in there, and how far the NPC is at the visit you're at. The visit's pickups and hand-ins no longer get a card each. In combat the banner holds still until the fight ends.
- Guide packs: another addon (its TOC lists ClaudeGuide as a dependency) can add guides with `ClaudeGuideAPI.RegisterGuides(packName, guides)`. They show in the Guides menu and `/cg list` under a folder named after the pack, after ClaudeGuide's own, and keep their progress per character like any guide. A pack can't replace one of ClaudeGuide's guides or another pack's. Guides that fail a light check are skipped, with one chat line per pack. See "Guide packs" in docs/writing-guides.md.
- Feedback: a report about a guide from a guide pack names the pack only, never the guide's steps.

## 0.5.0

ClaudeGuide 0.5.0 and MobSpawns 0.5.0 (unchanged). RestedXP parity: steps that finish themselves, NPC automation, map pins, loops, unit alerts, nameplate marks, the route in the quest log and RestedXP's conditions; measured kill time, XP at your level and level splits.

### ClaudeGuide 0.5.0

- Quest log: the quest you open in the quest log shows which step of your route uses it next ("Step 41: turn in at Marshal's Refuge"), or "Not on your route". At login and with `/cg questlog`, chat lists the quests in your log the route never uses again, as links that open them. Nothing is abandoned for you. A later step that accepts a quest whose prerequisite you skipped (QuestieDB) gets one chat line.
- Hand-ins close by: a quest in your log that's complete gets a card when you're within 150 yards of where the guide hands it in, also when the guide passed that hand-in earlier (the quest wasn't done yet then). Skip takes the card away.
- Map pins on the world map and the minimap: the main step and the next four steps with a place, numbered like the step list and coloured by kind, plus the main step's spots (faded once checked), checkpoints and cave entrance. Hover a pin for its step. They need Questie or RestedXP (HereBeDragons). `/cg pins` turns them off and on.
- Looping spots: a step with `spots` and `loop = true` is a circuit. Once every spot is checked the arrow goes round again, from the spot you're at. `loop = <seconds>` gives each spot a respawn time instead. Reaching a spot never finishes a looping step.
- Unit alerts: a step's `scan` names, and the mob of a one-kill step, raise a raid warning with a sound and a taskbar flash when its nameplate shows up or you mouse over it. Once a minute per unit.
- Nameplate marks: a yellow `!` or `?` over the main step's quest NPC, a red cross over its mobs. At most five, never inside an instance. Turn on friendly nameplates for NPCs.
- Steps that tick themselves: a visit to a vendor, trainer, stable master, bank, mailbox, flight master, innkeeper or the Auction House is done when you close its window (`at`); equip an item when you wear it (`equip`); cast a spell when you cast it (`cast`); die and respawn when you're alive again (`resurrect`); get a flight path when you discover it or the flight map shows you know it (`learnFlight`). Their button reads Skip. A hand-in done first, out of order, doesn't pass them: the guide stops at the one still to do.
- Auto quest also acts at the NPC for the steps on your cards: at the flight master it takes the flight (`flyTo`), at the innkeeper it sets your hearthstone and confirms it (`bind`), at an NPC with talk options it picks the step's option (`gossip`). A step that names its NPC (`targets`) only gets that one: another innkeeper on the way doesn't get your hearthstone. Shift held, auto quest off or inside a dungeon or raid: it leaves them to you. `/cg auto` off stops them too.
- Reward choice: a hand-in can name the reward to take (`reward`, an item or its place). Auto quest takes it, and the card says "Take: [item]".
- A spell button (`useSpell`) right of the use-item button, for Walk on Air, a teleport and the like.
- Keys in the game's Key Bindings, under AddOns: use the step's item, cast the step's spell, target the step's mob.
- While you're a ghost the arrow points at your corpse, or on a step to respawn at a spirit healer, at that spirit healer.
- Kill time: every kill is logged per character (the last 1000) with the time since the previous kill, the time in the fight, the mob's level against yours, the party size, its rested XP and the step it counted for. The step log names each step by what it is, not only its place, so it still fits after a guide update.
- Kill steps show their time once your kill time is known ("0/12 kills (~4 min)", after 100 kills per party size), and while you kill the step's own rate ("5/12 kills · 21 s/kill"). The pace panel shows a guide's kills, your time per kill, the time in the fight and the rested share.
- Quest XP at your level: a quest 6 or more levels below you pays less, and ClaudeGuide learns what your turn-ins pay over the guide's numbers (Forever's Cozy Sleeping Bag: +3%). The card shows it when it differs ("3150 XP (2575 now)"), and the time left counts each quest's XP once, at your level, with the kill XP that comes with it.
- Level checkpoint: the end of the progress bar shows the level you'll be at when the guide is done ("ends ~48.6"), orange with the next guide's level when that guide starts higher.
- XP-buff reminder: on a kill step, out of combat, eat the Well Fed food with +5% XP from kills you carry, or sleep on the Cozy Sleeping Bag once you have it. At most once every 10 minutes.
- Party: members running ClaudeGuide show their step and level next to yours ("step 41 (you 44) · 50.3"), orange when you drift apart. Older versions still read the messages.
- Auto share: a guide quest you accept goes to party members running ClaudeGuide who don't have it, once per quest, never an escort or event. `/cg autoshare` turns it off.
- Level splits: the pace panel shows the time played at each level on a guide, next to an earlier run of the guide (yours, or another character's). Click a character's name for its levels on every guide.
- Steps can depend on more of your character, as RestedXP's guides do: quests not in your log (`notOnQuest`) or not ready to hand in (`notReady`), any of several conditions (`any`), a list of zones (`zone`, `notZone`), at most some of an item (`maxCount`), spells you know or don't (`knows`, `notKnows`), your money (`money`), the item in a gear slot (`gear`) and a skill's rank (`skill`). A "buy the axe" stop shows only when you can afford it and your weapon is worse; a train step for a spell you know is skipped.
- A train step (`spell`) finishes once you know the spell, so its button reads Skip.
- A grind step can aim past a level (`levelXP`: level 23 plus 4500 XP), so it doesn't stop early. The card shows the XP so far.
- Steps are looked at again when you learn a spell, your money, gear or skills change, or you gain XP.

## 0.4.0

ClaudeGuide 0.4.0 and MobSpawns 0.4.0 (unchanged). Several current steps at once, Buyables, Pace, hubs and cities, the hearthstone, and progress per character.

### ClaudeGuide 0.4.0

- A step with several hand-ins and accepts at one NPC counts only what's left there, in its text and XP: a quest you handed in on an earlier visit no longer reads as one to accept.
- Several current steps at once, the way RestedXP shows them: every unfinished step of an any-order group and every other step you can work on here gets its own card, in guide order, and all of them are highlighted in the step list. The main card keeps the arrow, name links and use-item button. The others are small cards: click one to make it the main card, or use its Skip/Done button. They replace the "At the same time" lines and the "Also active" rows.
- The use-item button takes another current step's item when the main step has none.
- Skip on a grouped step no longer skips the group's other items for the same quest: skipping one colour of crystal keeps the others.
- Buyables (the coin in the header, `/cg buy`): what the guide's quests still need that the Auction House sells, per step, with Auctionator's prices and the total. It opens with the Auction House, and searches one item or all of them.
- Progress is per character: each character has its own open guide and its own place in every guide, so an alt no longer shows your main's step (or passes steps that only don't apply to the alt). Progress saved before goes to the first character you log in with whose level fits the guide it had open; its open guide is placed again from its quest log.
- Pace: every minute played on a guide is recorded per character, its XP split into kills, quests and other, and what you did in a minute without XP (flight, eating, vendor, bank, trainer, NPCs, dead, AFK, idle, loading). A finished guide's pace is locked. The stopwatch in the header (`/cg pace`) shows every character's guides with their XP per hour and a minute-by-minute timeline; the header estimates the time left in the open guide at your pace.
- Hubs and cities: a banner over the cards at a HUB or CITY with its services, which visit this is, how often the route comes back, this visit's pickups and hand-ins, and advice: bind the hearthstone here, sell, repair, top up the vendor food (and drink for a class with mana) for your level. In a city, what to bank and what to keep in your bags for the route ahead, and Buyables opens by itself once per visit.
- Guide groups: a folder's guides, in order, are one route. Hub returns count over all of it, and a city's Buyables covers the route up to the next place with an Auction House, across guides. Guides for another race or class are left out of the route.
- Buyables lists optional speed-ups you don't carry yet: Well Fed food with +5% XP from kills for your level, a Camp Tent, and wood and tinder for a campfire. Places (7 cities, 42 hubs) and consumables are generated from the guides and Forever's game data.
- A small card of a collect step shows its bag count instead of every objective of its quest.
- A guide can name the guides it replaces (`replaces`): a character who had one of them open gets the new one.
- Many new guides at once (an update with whole routes) are announced in one line and none opens by itself.
- The hearthstone as a condition: a trip offered both ways (`onlyIf.hearth = "Town"` / `notHearth = "Town"`) shows only the quicker one. When the hearthstone is back sooner than the other way would get you there, the guide waits for it and the card counts down. The other way is priced by Mapzeroth when it's installed, else as a straight ride. Bound elsewhere, the other way shows. If the answer changes while you're on one of the two steps, the guide switches. Astral Recall counts as a hearthstone. Once you've hearthed, the other way's step never comes up after you land. `boundAt` and `notBoundAt` gate bind steps. A plain hearth step says whether to wait or travel. The pace timeline marks the minutes spent waiting for it, and the pace panel shows its cooldown.
- The main card always comes first, right under the header, and the HUB/CITY banner sits under the cards: the use-item button no longer moves mid-fight.
- Upgrading keeps your place: the character that takes the progress saved before 0.4 (the first one that has been through the guide it had open) keeps its step, its Done and Skip marks and its log. A guide taken over by another (`replaces`) keeps your progress and pace too.
- On Forever a character is keyed by its full name (first name and surname), not the first name alone.
- Races on steps, parts, goals and guides; classes on guides (a class branch of a route is only the next guide for those classes); entering a dungeon opens the checklist in the open guide's folder.

### MobSpawns 0.5.0

- No changes: same version as ClaudeGuide, since one zip ships both.

### MobSpawns 0.4.0

- No changes: same version as ClaudeGuide, since one zip ships both.

### wow-mcp

- `wow_claudeguide`: ClaudeGuide's open guide, current step and place in every guide, per character.

## 0.3.0

The first release for players: ClaudeGuide 0.3.0 and MobSpawns 0.3.0.

### ClaudeGuide 0.3.0

Getting started:

- A welcome screen on the first login (and `/cg welcome`) lists the companion addons and which of them you have.
- The texts no longer assume Claude or ClaudeBridge. `/cb guide` still opens the window when ClaudeBridge is installed.
- Send feedback from the game: `/cg feedback` (or `/cg bug`, Guides > Send feedback, or Report a problem with this step in a list step's right-click menu) makes a bug report, guide issue or idea. You copy a GitHub link that fills the issue form with the guide, step, versions and addons, and nothing personal, or the same report as text. A blocked action in chat now points there.

The step card:

- Quest names are links that open the quest in your quest log, with a level tag such as `[49D]` (`+` elite or group, `D` dungeon, `R` raid, `C` class).
- A clearer card: icons, colours and links instead of text. The step's note opens from the info icon, in a panel beside the guide.
- A Skip button on every step that finishes by itself, and Done on the steps only you can tick. Each step's ending is logged.
- One step per NPC: every hand-in and accept at that NPC is a line on one card, with the reason when one can't be done yet.
- Steps with several possible spots (a rare's spawns, a patrol, camps): the arrow goes to the nearest spot you haven't checked.
- Cave steps lead to the cave's entrance first. Fly steps finish when you take off.
- Every step of an any-order group shows on the card.
- "Also active" rows under the card: other quests you can work on in the same area. Click one to make it the main step.
- Kill steps show "~12 kills · 1450 XP @25%" and count your kills (`/cg kills`).
- Mob and NPC names in the text are target links. A Spawn button marks a unique enemy's spawn points through MobSpawns, and kill steps search their mobs' spawn and patrol points.
- The target and use-item buttons follow the window when you drag it.

The guide:

- Steps that don't apply to your character are skipped: other classes, quests you don't have or already did, another level, zone or bag content.
- Lean mode skips optional low-value steps (on by default, `/cg lean`).
- The guide looks again after a level-up and after zone and bag changes.
- Nothing moves during loading screens, so a portal or a dungeon entrance can't skip steps.
- Guide folders in the Guides menu and `/cg list`. In a folder, a finished guide goes straight on to the next one, and the Next guide button jumps there any time.
- Right-click a step in the list to mark it as skipped or as to do. The list scrolls to the current step after a reload.
- Checklist goals take class and other conditions too.
- The level 55 Blood and Thunder reminder is for the Horde only, and comes once per character while you follow a steps guide.
- `/cg <id>` opens a guide by the id `/cg list` shows; the old `/cg <number>` is gone.
- A quest name clicked in combat opens in the quest log once the fight is over.

Quests and parties:

- Auto quest works in an open-world party too, and leaves the quests of skipped steps alone.
- Escorts and events the party has to start together are never accepted or handed in for you, and the card says to wait for everyone.
- Share the step to party chat (`/cg share` or the Chat icon), and share the step's quest with the Share icon.
- Party progress on the card: who has the step's quest, and for members who run ClaudeGuide, how far they are.

### MobSpawns 0.3.0

- An API for other addons (`MobSpawnsAPI`): count a mob's spawn points, mark them with the farm arrow on, clear the marks, and get its spawn and patrol path points. ClaudeGuide's Spawn button uses it.
- `/spawns` with an item link says when Questie or RestedXP is missing, like a mob name does.

### Release

- Release zips on GitHub Releases, built by CI on every version tag. ClaudeBridge is attached as its own zip.
- `OptionalDeps` on the companion addons, so the game loads them before ClaudeGuide.
- Player docs, a guide-writing reference and an MIT license.
- Issue forms on GitHub for bug reports, guide issues and feature requests.

## 0.2.0

ClaudeGuide 0.2.0 and MobSpawns 0.1.0, before releases were published.

### ClaudeGuide 0.2.0

- A guide window with a card for the current step, the step list and a floating arrow to the step's spot.
- Steps finish by themselves from your quest log, bags, level and position.
- Checkpoints that route the arrow around terrain, and any-order groups of steps.
- Auto accept and hand-in of the guide's quests. Hold Shift to skip it; reward choices are left to you.
- Dungeon checklists that open by themselves in their dungeon, with reminders when you see, target or kill a unit or enter a room, and a list of what to hand in before you leave.
- A use-item button and a target button on the card.
- Find on AH on buy steps (Auctionator, or the Blizzard Buy tab).
- Mapzeroth routes to the step, map pins in chat, and a reminder for a quest that opens at a level.

### MobSpawns 0.1.0

- A Spawns button under the target frame: marks every spawn of your target on the world map and minimap, from QuestieDB.
- `/spawns <mob or item name>` marks a mob, or every mob that drops the item.
- A farm arrow that leads you through the marked spawns and waits for respawns.
