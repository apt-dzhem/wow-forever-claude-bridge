-- ClaudeBridge: writes a snapshot of the current character into ClaudeBridgeDB.
-- WoW only flushes SavedVariables to disk on /reload, logout or exit, so
-- "/cb sync" (a ReloadUI) is how the file on disk gets refreshed.
local ADDON = ...
local VERSION = "0.2.1"

local function try(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c, d, e, f, g, h, i, j, k, l, m, n = pcall(fn, ...)
    if ok then return a, b, c, d, e, f, g, h, i, j, k, l, m, n end
    return nil
end

local function round(v, places)
    if type(v) ~= "number" then return v end
    local m = 10 ^ (places or 4)
    return math.floor(v * m + 0.5) / m
end

local snap = {}

function snap.character()
    local name, realm = UnitFullName("player")
    local raceName, raceFile, raceID = UnitRace("player")
    local className, classFile, classID = UnitClass("player")
    local restXP = GetXPExhaustion and GetXPExhaustion() or 0
    return {
        name = name, realm = realm or GetRealmName(),
        race = raceName, raceFile = raceFile, raceID = raceID,
        class = className, classFile = classFile, classID = classID,
        sex = UnitSex("player"), faction = UnitFactionGroup("player"),
        level = UnitLevel("player"),
        xp = UnitXP("player"), xpMax = UnitXPMax("player"), restedXP = restXP or 0,
        isResting = IsResting(),
        money = GetMoney(),
        health = UnitHealthMax("player"), power = UnitPowerMax("player"),
        guild = try(GetGuildInfo, "player"),
        hearth = try(GetBindLocation),
    }
end

function snap.location()
    local loc = {
        zone = GetRealZoneText(), subzone = GetSubZoneText(), minimapZone = GetMinimapZoneText(),
    }
    local mapID = try(C_Map.GetBestMapForUnit, "player")
    loc.mapID = mapID
    if mapID then
        local info = try(C_Map.GetMapInfo, mapID)
        loc.mapName = info and info.name
        loc.parentMapID = info and info.parentMapID
        local pos = try(C_Map.GetPlayerMapPosition, mapID, "player")
        if pos then
            local x, y = pos:GetXY()
            loc.x, loc.y = round(x * 100, 2), round(y * 100, 2)
        end
    end
    local inInstance, instanceType = IsInInstance()
    loc.inInstance, loc.instanceType = inInstance, instanceType
    if inInstance then loc.instanceName = try(GetInstanceInfo) end
    return loc
end

function snap.questLog()
    local out = {}
    local Q = C_QuestLog
    if not (Q and Q.GetNumQuestLogEntries) then return out end
    local n = Q.GetNumQuestLogEntries() or 0
    for i = 1, n do
        local info = try(Q.GetInfo, i)
        if info and not info.isHeader and info.questID and info.questID > 0 then
            local q = {
                id = info.questID, title = info.title, level = info.level,
                suggestedGroup = info.suggestedGroup, frequency = info.frequency,
                complete = try(Q.IsComplete, info.questID) or false,
                failed = try(Q.IsFailed, info.questID) or false,
                objectives = {},
            }
            for _, o in ipairs(try(Q.GetQuestObjectives, info.questID) or {}) do
                q.objectives[#q.objectives + 1] = {
                    text = o.text, type = o.type, done = o.finished,
                    have = o.numFulfilled, need = o.numRequired,
                }
            end
            out[#out + 1] = q
            ClaudeBridgeDB.questNames = ClaudeBridgeDB.questNames or {}
            ClaudeBridgeDB.questNames[info.questID] = info.title
        end
    end
    return out
end

function snap.completedQuests()
    local ids = try(C_QuestLog.GetAllCompletedQuestIDs)
    if type(ids) == "table" and #ids > 0 then
        table.sort(ids)
        return ids, "C_QuestLog.GetAllCompletedQuestIDs"
    end
    local map = try(GetQuestsCompleted)
    if type(map) == "table" then
        local list = {}
        for id, done in pairs(map) do if done then list[#list + 1] = id end end
        table.sort(list)
        return list, "GetQuestsCompleted"
    end
    return {}, "none"
end

-- Forever's talent API is not documented; try the modern trait API, then the
-- classic tab API, and record which one answered.
function snap.talents()
    local t = { api = "none", unspent = nil, trees = {} }
    t.unspent = try(UnitCharacterPoints, "player") or try(GetUnspentTalentPoints)

    local configID = try(C_ClassTalents and C_ClassTalents.GetActiveConfigID)
    if configID and C_Traits and C_Traits.GetConfigInfo then
        local config = try(C_Traits.GetConfigInfo, configID)
        local picked = {}
        for _, treeID in ipairs(config and config.treeIDs or {}) do
            for _, nodeID in ipairs(try(C_Traits.GetTreeNodes, treeID) or {}) do
                local node = try(C_Traits.GetNodeInfo, configID, nodeID)
                if node and (node.currentRank or 0) > 0 then
                    local entryID = node.activeEntry and node.activeEntry.entryID or (node.entryIDs and node.entryIDs[1])
                    local entry = entryID and try(C_Traits.GetEntryInfo, configID, entryID)
                    local def = entry and entry.definitionID and try(C_Traits.GetDefinitionInfo, entry.definitionID)
                    local spellID = def and def.spellID
                    picked[#picked + 1] = {
                        nodeID = nodeID, rank = node.currentRank, maxRank = node.maxRanks,
                        spellID = spellID,
                        name = (def and def.overrideName) or (spellID and try(C_Spell.GetSpellName, spellID)),
                    }
                end
            end
        end
        if #picked > 0 then
            t.api = "C_Traits"
            t.trees = { { name = "active config", talents = picked } }
            return t
        end
    end

    local tabs = try(GetNumTalentTabs)
    if tabs and tabs > 0 then
        t.api = "GetTalentInfo"
        for tab = 1, tabs do
            local a, b, c, d = try(GetTalentTabInfo, tab)
            -- classic returns (name, icon, pointsSpent, fileName); newer returns (id, name, desc, icon, pointsSpent, ...)
            local tree = { name = type(a) == "string" and a or b, talents = {} }
            for i = 1, (try(GetNumTalents, tab) or 0) do
                local name, _, tier, column, rank, maxRank = try(GetTalentInfo, tab, i)
                if type(name) == "table" then -- table-returning variant
                    local info = name
                    name, tier, column, rank, maxRank = info.name, info.tier, info.column, info.rank, info.maxRank
                end
                if name then
                    tree.talents[#tree.talents + 1] = { name = name, tier = tier, column = column, rank = rank, maxRank = maxRank }
                end
            end
            t.trees[#t.trees + 1] = tree
        end
    end
    return t
end

local SLOTS = { "HeadSlot", "NeckSlot", "ShoulderSlot", "BackSlot", "ChestSlot", "ShirtSlot", "TabardSlot",
    "WristSlot", "HandsSlot", "WaistSlot", "LegsSlot", "FeetSlot", "Finger0Slot", "Finger1Slot",
    "Trinket0Slot", "Trinket1Slot", "MainHandSlot", "SecondaryHandSlot", "RangedSlot" }

function snap.equipment()
    local out = {}
    for _, slot in ipairs(SLOTS) do
        local id = GetInventorySlotInfo(slot)
        local itemID = GetInventoryItemID("player", id)
        if itemID then
            local link = GetInventoryItemLink("player", id)
            local name, _, quality, ilvl, reqLevel, _, subType = try(C_Item.GetItemInfo, itemID)
            local cur, max = GetInventoryItemDurability(id)
            out[slot] = { itemID = itemID, name = name or (link and link:match("%[(.-)%]")), quality = quality,
                itemLevel = ilvl, reqLevel = reqLevel, subType = subType,
                durability = cur and max and max > 0 and math.floor(cur / max * 100) or nil }
        end
    end
    return out
end

function snap.bags()
    local out, free = {}, 0
    local C = C_Container
    if not C then return out end
    for bag = 0, 4 do
        free = free + (try(C.GetContainerNumFreeSlots, bag) or 0)
        for slot = 1, (try(C.GetContainerNumSlots, bag) or 0) do
            local info = try(C.GetContainerItemInfo, bag, slot)
            if info and info.itemID then
                local key = info.itemID
                local e = out[key] or { itemID = info.itemID, name = info.itemName or (info.hyperlink and info.hyperlink:match("%[(.-)%]")), quality = info.quality, count = 0 }
                e.count = e.count + (info.stackCount or 1)
                out[key] = e
            end
        end
    end
    local list = {}
    for _, e in pairs(out) do list[#list + 1] = e end
    table.sort(list, function(a, b) return (a.name or "") < (b.name or "") end)
    return { freeSlots = free, items = list }
end

function snap.skills()
    local out = {}
    for i = 1, (try(GetNumSkillLines) or 0) do
        local name, isHeader, _, rank, _, _, maxRank = try(GetSkillLineInfo, i)
        if name and not isHeader then out[#out + 1] = { name = name, rank = rank, max = maxRank } end
    end
    return out
end

function snap.reputations()
    local out = {}
    for i = 1, (try(GetNumFactions) or 0) do
        local name, _, standingID, barMin, barMax, barValue, _, _, isHeader = try(GetFactionInfo, i)
        if name and not isHeader then
            out[#out + 1] = { name = name, standing = _G["FACTION_STANDING_LABEL" .. (standingID or 4)], value = barValue and barMin and (barValue - barMin), max = barMax and barMin and (barMax - barMin) }
        end
    end
    return out
end

function snap.spells()
    local out = {}
    local SB = C_SpellBook
    if SB and SB.GetNumSpellBookSkillLines then
        for line = 1, SB.GetNumSpellBookSkillLines() do
            local li = try(SB.GetSpellBookSkillLineInfo, line)
            if li then
                for i = li.itemIndexOffset + 1, li.itemIndexOffset + li.numSpellBookItems do
                    local it = try(SB.GetSpellBookItemInfo, i, Enum.SpellBookSpellBank.Player)
                    if it and it.name and not it.isPassive then
                        out[#out + 1] = { tab = li.name, name = it.name, subName = it.subName, spellID = it.spellID or it.actionID }
                    end
                end
            end
        end
    elseif GetNumSpellTabs then
        for tab = 1, GetNumSpellTabs() do
            local tabName, _, offset, num = GetSpellTabInfo(tab)
            for i = offset + 1, offset + num do
                local name, rank = GetSpellBookItemName(i, BOOKTYPE_SPELL)
                if name then out[#out + 1] = { tab = tabName, name = name, subName = rank } end
            end
        end
    end
    return out
end

function snap.stats()
    local s = {}
    for i, key in ipairs({ "str", "agi", "sta", "int", "spi" }) do s[key] = select(2, UnitStat("player", i)) end
    s.armor = select(2, UnitArmor("player"))
    s.meleeCrit = try(GetCritChance)
    s.spellCrit = try(GetSpellCritChance, 2)
    s.dodge, s.parry, s.block = try(GetDodgeChance), try(GetParryChance), try(GetBlockChance)
    s.attackPower = (function() local b, p, n = UnitAttackPower("player"); return b and (b + p + n) end)()
    s.spellPower = try(GetSpellBonusDamage, 2)
    s.healing = try(GetSpellBonusHealing)
    s.speed = round(try(GetUnitSpeed, "player"), 2)
    return s
end

function snap.buffs()
    local out = {}
    for i = 1, 40 do
        local a = try(C_UnitAuras.GetAuraDataByIndex, "player", i, "HELPFUL")
        if not a then break end
        out[#out + 1] = { name = a.name, spellID = a.spellId, remaining = a.expirationTime and a.expirationTime > 0 and math.floor(a.expirationTime - GetTime()) or nil }
    end
    return out
end

function snap.group()
    local out = {}
    local n = GetNumGroupMembers() or 0
    if n == 0 then return out end
    local prefix = IsInRaid() and "raid" or "party"
    for i = 1, (IsInRaid() and n or n - 1) do
        local u = prefix .. i
        if UnitExists(u) then
            local _, cls = UnitClass(u)
            local role = try(UnitGroupRolesAssigned, u)
            out[#out + 1] = { name = GetUnitName(u, true), level = UnitLevel(u), class = cls, online = UnitIsConnected(u),
                role = role ~= "NONE" and role or nil }
        end
    end
    return out
end

function snap.addons()
    local A = C_AddOns or {}
    local out = {}
    local num = (A.GetNumAddOns or GetNumAddOns)()
    for i = 1, num do
        local name, title, _, loadable, reason = (A.GetAddOnInfo or GetAddOnInfo)(i)
        local loaded = (A.IsAddOnLoaded or IsAddOnLoaded)(i)
        out[#out + 1] = { name = name, title = title and title:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""),
            loaded = loaded and true or false, loadable = loadable and true or false, reason = reason,
            version = try(A.GetAddOnMetadata or GetAddOnMetadata, i, "Version") }
    end
    return out
end

-- Action slot ranges and the binding commands that press them.
local BAR_BINDINGS = {
    { first = 1, cmd = "ACTIONBUTTON" }, { first = 61, cmd = "MULTIACTIONBAR1BUTTON" },
    { first = 49, cmd = "MULTIACTIONBAR2BUTTON" }, { first = 25, cmd = "MULTIACTIONBAR3BUTTON" },
    { first = 37, cmd = "MULTIACTIONBAR4BUTTON" }, { first = 145, cmd = "MULTIACTIONBAR5BUTTON" },
    { first = 157, cmd = "MULTIACTIONBAR6BUTTON" }, { first = 169, cmd = "MULTIACTIONBAR7BUTTON" },
}

local function slotBinding(slot)
    for _, b in ipairs(BAR_BINDINGS) do
        if slot >= b.first and slot < b.first + 12 then
            local cmd = b.cmd .. (slot - b.first + 1)
            local k1, k2 = GetBindingKey(cmd)
            return cmd, k1, k2
        end
    end
end

function snap.actionBars()
    local out = {}
    for slot = 1, 180 do
        local kind, id, subType = GetActionInfo(slot)
        local cmd, k1, k2 = slotBinding(slot)
        if kind or k1 then
            local e = { slot = slot, type = kind, id = id, binding = cmd, key = k1, key2 = k2 }
            if kind == "spell" then
                e.name = try(C_Spell.GetSpellName, id)
            elseif kind == "macro" then
                local name, _, body = try(GetMacroInfo, id)
                e.name, e.body = name or try(GetActionText, slot), body
            elseif kind == "item" then
                e.name = try(C_Item.GetItemInfo, id)
            else
                e.name = subType
            end
            out[#out + 1] = e
        end
    end
    return out
end

function snap.macros()
    local out = {}
    for i = 1, 150 do
        local name, icon, body = try(GetMacroInfo, i)
        if name then out[#out + 1] = { index = i, name = name, icon = icon, body = body, perCharacter = i > 120 } end
    end
    return out
end

function snap.bindings()
    local out = {}
    for i = 1, (try(GetNumBindings) or 0) do
        local cmd, _, k1, k2 = try(GetBinding, i)
        if cmd and (k1 or k2) then out[#out + 1] = { command = cmd, key = k1, key2 = k2 } end
    end
    local cvars = {}
    for _, name in ipairs({ "autoSelfCast", "enableMouseoverCast", "mouseoverCastModifier", "ActionButtonUseKeyDown",
        "SpellQueueWindow", "lockActionBars", "SoftTargetInteract", "nameplateShowEnemies", "autoInteract" }) do
        cvars[name] = try(GetCVar, name)
    end
    return { keys = out, cvars = cvars }
end

---------------------------------------------------------------------------
-- /cb setup: Paladin bars, macros, keybinds and click-casting. Everything it
-- replaces is saved to ClaudeBridgeDB.setupBackup first; /cb undo restores it.
---------------------------------------------------------------------------
local Q = 134400 -- question-mark icon: #showtooltip picks the real one
local MACROS = {
    { "CB Judge", "#showtooltip Judgement\n/startattack\n/cast Judgement" },
    { "CB Strike", "#showtooltip Holy Strike\n/startattack\n/cast Holy Strike" },
    -- Judgement with Seal of Fury taunts: hover a loose mob and press, your target stays put
    { "CB Taunt", "#showtooltip Judgement\n/cast [@mouseover,harm,nodead][harm,nodead] Judgement" },
    { "CB HoJ", "#showtooltip Hammer of Justice\n/cast [@mouseover,harm,nodead][@focus,harm,nodead][harm,nodead] Hammer of Justice" },
    { "CB Flash", "#showtooltip Flash of Light\n/cast [@mouseover,help,nodead][help,nodead][@player] Flash of Light" },
    { "CB HLight", "#showtooltip Holy Light\n/cast [@mouseover,help,nodead][help,nodead][@player] Holy Light" },
    -- Cleanse (level 42) replaces Purify: it also removes Magic. The macro keeps its name so its button stays put.
    { "CB Purify", "#showtooltip Cleanse\n/cast [@mouseover,help,nodead][help,nodead][@player] Cleanse" },
    { "CB Freedom", "#showtooltip Blessing of Freedom\n/cast [@mouseover,help,nodead][help,nodead][@player] Blessing of Freedom" },
    -- no self fallback: BoP on yourself stops your attacks and puts Bulwark/Divine Protection on Forbearance
    { "CB BoP", "#showtooltip Blessing of Protection\n/cast [@mouseover,help,nodead][help,nodead] Blessing of Protection" },
    { "CB LoH", "#showtooltip Lay on Hands\n/stopcasting\n/cast [@mouseover,help,nodead][help,nodead][@player] Lay on Hands" },
    { "CB Might", "#showtooltip Blessing of Might\n/cast [@mouseover,help,nodead][help,nodead][@player] Blessing of Might" },
    { "CB Wisdom", "#showtooltip Blessing of Wisdom\n/cast [@mouseover,help,nodead][help,nodead][@player] Blessing of Wisdom" },
    { "CB Kings", "#showtooltip Blessing of Kings\n/cast [@mouseover,help,nodead][help,nodead][@player] Blessing of Kings" },
    { "CB Rez", "#showtooltip Redemption\n/cast [@mouseover,help,dead][help,dead] Redemption" },
    { "CB Turn", "#showtooltip Turn Undead\n/cast [@mouseover,harm,nodead][harm,nodead] Turn Undead" },
    -- execute: hover whichever mob is under 20% and finish it without retargeting
    { "CB HoW", "#showtooltip Hammer of Wrath\n/cast [@mouseover,harm,nodead][harm,nodead] Hammer of Wrath" },
    -- CB Swift (Swift Judgement) was dropped: the spell isn't in the character's spellbook and the 18 character macro slots are full.
}

-- slot -> spell name, { macro = name }, { item = id } or false (empty). Every slot of the six
-- visible bars is listed so nothing stale is left behind. Researched layout:
--   thumb grid (1-=): plain = act on target, Shift = same idea on mouseover/friend, Ctrl = setup.
--   rows: 1 core rotation, 2 secondary, 3 future spells, 4 big buttons (defensives, blessings, rez).
--   letters: reflex consumables and racials next to WASD, out-of-combat items further out.
local M = function(name) return { macro = name } end
local I = function(id) return { item = id } end
local LAYOUT = {
    -- plain 1..=  (slots 1-12)
    [1] = M("CB Judge"), [2] = M("CB Strike"), [3] = "Consecration",
    [4] = "Exorcism", [5] = M("CB HoJ"), [6] = false,              -- 6: Holy Shield later
    [7] = false, [8] = false, [9] = false,                          -- 7: Hammer of Wrath later
    [10] = "Divine Protection", [11] = "Templar's Bulwark", [12] = M("CB LoH"),
    -- Shift+1..=  (slots 37-48)
    [37] = M("CB Taunt"), [38] = M("CB Flash"), [39] = M("CB HLight"),
    [40] = M("CB Purify"), [41] = M("CB Freedom"), [42] = M("CB BoP"),
    [43] = false, [44] = false, [45] = false,
    [46] = M("CB Might"), [47] = M("CB Wisdom"), [48] = M("CB Kings"),
    -- Ctrl+1..=  (slots 25-36)
    [25] = "Righteous Fury", [26] = "Devotion Aura", [27] = "Retribution Aura",
    [28] = "Seal of Righteousness", [29] = "Seal of Fury", [30] = "Seal of the Crusader",
    [31] = "Sense Undead", [32] = false, [33] = false,
    [34] = M("CB Rez"), [35] = false, [36] = false,
    -- Q E R T F G Z X C V M4 M5  (slots 61-72)
    [61] = "Will of the Forsaken", [62] = I(858), [63] = I(5512), [64] = false, [65] = "Cannibalize", [66] = false,
    [67] = I(159), [68] = I(4604), [69] = I(1179), [70] = I(3448), [71] = false, [72] = I(6948),
    -- Shift + letters  (slots 145-156): E = mana potion, F = Turn Undead, X = second food
    [145] = false, [146] = I(2455), [147] = false, [148] = false, [149] = M("CB Turn"), [150] = false,
    [151] = false, [152] = I(2681), [153] = false, [154] = false, [155] = false, [156] = false,
    -- Ctrl + letters  (slots 157-168): free for later
    [157] = false, [158] = false, [159] = false, [160] = false, [161] = false, [162] = false,
    [163] = false, [164] = false, [165] = false, [166] = false, [167] = false, [168] = false,
}

local LETTERS = { "Q", "E", "R", "T", "F", "G", "Z", "X", "C", "V", "BUTTON4", "BUTTON5" }
local LETTER_BARS = { { "", "MULTIACTIONBAR1BUTTON" }, { "SHIFT-", "MULTIACTIONBAR5BUTTON" }, { "CTRL-", "MULTIACTIONBAR6BUTTON" } }
-- functions that lived on keys the letter rows take over
local KEYS = { BACKSPACE = "REPLY", B = "OPENALLBAGS", ["CTRL-SHIFT-C"] = "TOGGLECHARACTER0" }
for _, row in ipairs(LETTER_BARS) do
    for i, letter in ipairs(LETTERS) do KEYS[row[1] .. letter] = row[2] .. i end
end

local CVARS = { ActionButtonUseKeyDown = "1", autoSelfCast = "1", lockActionBars = "1", nameplateShowEnemies = "1" }

local function copy(t)
    if type(t) ~= "table" then return t end
    local o = {}
    for k, v in pairs(t) do o[k] = copy(v) end
    return o
end

local function readSlot(slot)
    local kind, id = GetActionInfo(slot)
    -- #showtooltip macros report the spell they show as id, so read the macro name from the slot
    if kind == "macro" then return { type = kind, name = GetActionText(slot) } end
    if kind then return { type = kind, id = id } end
    return { type = "empty" }
end

-- Highest rank of a spell in the spellbook: the bar casts whichever rank sits on it.
local function bookSpell(name)
    local SB = C_SpellBook
    if not (SB and SB.GetNumSpellBookSkillLines) then return nil end
    local bank = Enum.SpellBookSpellBank.Player
    local bestIndex, bestID
    for line = 1, SB.GetNumSpellBookSkillLines() do
        local li = try(SB.GetSpellBookSkillLineInfo, line)
        for i = li and li.itemIndexOffset + 1 or 1, li and li.itemIndexOffset + li.numSpellBookItems or 0 do
            local it = try(SB.GetSpellBookItemInfo, i, bank)
            if it and it.name == name and not it.isPassive then bestIndex, bestID = i, it.spellID or it.actionID end
        end
    end
    return bestIndex, bestID
end

local function spellID(name)
    local _, id = bookSpell(name)
    if id then return id end
    local info = try(C_Spell.GetSpellInfo, name)
    return info and info.spellID
end

local function put(slot, pickup)
    ClearCursor()
    pickup()
    if GetCursorInfo() then PlaceAction(slot) end
    ClearCursor() -- drops whatever the slot held before
end

local function placeSaved(slot, s)
    if s.type == "empty" then
        ClearCursor()
        PickupAction(slot)
        ClearCursor()
    elseif s.type == "spell" then
        put(slot, function() if C_Spell.PickupSpell then C_Spell.PickupSpell(s.id) else PickupSpell(s.id) end end)
    elseif s.type == "macro" and s.name then
        put(slot, function() PickupMacro(s.name) end)
    elseif s.type == "item" then
        put(slot, function() if C_Item.PickupItem then C_Item.PickupItem(s.id) else PickupItem(s.id) end end)
    end
end

local function say(msg) print("|cff7fbf5fClaudeBridge|r: " .. msg) end

local function setupClickCast(backup)
    local cc = EllesmereUIDB and EllesmereUIDB.clickCast
    if type(cc) ~= "table" then return "EllesmereUI click-cast not found, skipped" end
    backup.clickCast = copy(cc)
    cc.enabled = true
    for _, g in ipairs(cc.globals or {}) do
        if g.type == "dispel" then g.key = "CTRL-BUTTON1"; g.enabled = true end
    end
    cc.specs = cc.specs or {}
    local spec = try(C_SpecializationInfo and C_SpecializationInfo.GetSpecialization) or 1
    local specID = try(C_SpecializationInfo and C_SpecializationInfo.GetSpecializationInfo, spec) or 1486
    local function spell(name, key)
        return { type = "spell", spell = name, spellID = spellID(name), key = key, enabled = true,
            hovercast = false, oocOnly = false, hoverFriendly = true, hoverEnemy = false }
    end
    cc.specs[specID] = { spell("Flash of Light", "SHIFT-BUTTON1"), spell("Holy Light", "ALT-BUTTON1"),
        spell("Blessing of Freedom", "SHIFT-BUTTON2") }
    return "party-frame click-casting on (needs /reload)"
end

-- Creates missing CB macros and rewrites existing ones; returns how many were new.
local function syncMacros()
    local made = 0
    for _, m in ipairs(MACROS) do
        local idx = GetMacroIndexByName(m[1])
        if idx and idx > 0 then
            EditMacro(idx, m[1], Q, m[2])
        elseif select(2, GetNumMacros()) < (MAX_CHARACTER_MACROS or 18) then
            CreateMacro(m[1], Q, m[2], true)
            made = made + 1
        else
            say("character macro slots full, could not create " .. m[1])
        end
    end
    return made
end

-- /cb add: after learning a spell, puts it (or its CB macro) into the slot LAYOUT reserves
-- for it. Only empty slots are filled, so nothing already on the bars moves.
local function runAdd()
    if InCombatLockdown() then return say("leave combat first.") end
    syncMacros()
    -- remember what was added, so a button you later remove on purpose is never put back
    ClaudeBridgeDB.added = ClaudeBridgeDB.added or {}
    local done = ClaudeBridgeDB.added
    local added, busy = {}, {}
    for slot, what in pairs(LAYOUT) do
        if what and not (type(what) == "table" and what.item) then
            local name = type(what) == "table" and what.macro or what
            local spell = type(what) == "table" and (GetMacroBody(what.macro) or ""):match("^#showtooltip ([^\n]+)") or what
            local onBar = false
            for other = 1, 180 do
                local kind, id = GetActionInfo(other)
                if (kind == "macro" and GetActionText(other) == name)
                    or (kind == "spell" and (try(C_Spell.GetSpellInfo, id) or {}).name == spell) then onBar = true break end
            end
            if not onBar and not done[name] and spell and bookSpell(spell) then
                if GetActionInfo(slot) then
                    busy[#busy + 1] = name
                elseif type(what) == "table" then
                    put(slot, function() PickupMacro(what.macro) end)
                else
                    local index = bookSpell(what)
                    put(slot, function() C_SpellBook.PickupSpellBookItem(index, Enum.SpellBookSpellBank.Player) end)
                end
                added[#added + 1], done[name] = name, true
            end
        end
    end
    say(#added > 0 and ("added " .. table.concat(added, ", ") .. ".") or "nothing new to add.")
    if #busy > 0 then say("its slot is taken, left alone: " .. table.concat(busy, ", ")) end
end

local function runSetup()
    if InCombatLockdown() then return say("leave combat first.") end
    local db = ClaudeBridgeDB
    local backup = { at = time(), slots = {}, keys = {}, cvars = {} }

    local made = syncMacros()

    local placed, missing = 0, {}
    -- items first: some are only on the bars (none in bags) and must move before their old slot is cleared
    local order = {}
    for slot in pairs(LAYOUT) do order[#order + 1] = slot end
    local function isItem(slot) return type(LAYOUT[slot]) == "table" and LAYOUT[slot].item ~= nil end
    table.sort(order, function(a, b)
        if isItem(a) ~= isItem(b) then return isItem(a) end
        return a < b
    end)
    for _, slot in ipairs(order) do backup.slots[slot] = readSlot(slot) end
    for _, slot in ipairs(order) do
        local what = LAYOUT[slot]
        if what == false then
            ClearCursor()
            PickupAction(slot)
            ClearCursor()
        elseif type(what) == "table" and what.item then
            if select(2, GetActionInfo(slot)) ~= what.item or GetActionInfo(slot) ~= "item" then
                ClearCursor()
                if C_Item.PickupItem then C_Item.PickupItem(what.item) else PickupItem(what.item) end
                if not GetCursorInfo() then -- none in bags: move the button from wherever it sits
                    for other = 1, 180 do
                        local k, id = GetActionInfo(other)
                        if k == "item" and id == what.item and other ~= slot then PickupAction(other) break end
                    end
                end
                if GetCursorInfo() then PlaceAction(slot) end
                ClearCursor()
            end
            placed = placed + 1
        elseif type(what) == "table" then
            put(slot, function() PickupMacro(what.macro) end)
            placed = placed + 1
        else
            local index = bookSpell(what)
            if index then
                put(slot, function() C_SpellBook.PickupSpellBookItem(index, Enum.SpellBookSpellBank.Player) end)
                placed = placed + 1
            else
                missing[#missing + 1] = what
            end
        end
    end

    for key, cmd in pairs(KEYS) do
        backup.keys[key] = GetBindingAction(key) or ""
        SetBinding(key, cmd)
    end
    SaveBindings(GetCurrentBindingSet())

    for name, value in pairs(CVARS) do
        backup.cvars[name] = GetCVar(name)
        SetCVar(name, value)
    end

    local cc = setupClickCast(backup)
    -- running setup again keeps the original state for anything an earlier run already changed
    local old = db.setupBackup
    if old then
        for _, part in ipairs({ "slots", "keys", "cvars" }) do
            old[part] = old[part] or {}
            for k, v in pairs(backup[part]) do if old[part][k] == nil then old[part][k] = v end end
        end
        old.clickCast = old.clickCast or backup.clickCast
    else
        db.setupBackup = backup
    end
    local keys = 0
    for _ in pairs(KEYS) do keys = keys + 1 end
    say(("set up %d buttons, %d keys, %d new macros; %s."):format(placed, keys, made, cc))
    if #missing > 0 then say("not in your spellbook yet: " .. table.concat(missing, ", ")) end
    say("type |cffffd100/reload|r now. |cffffd100/cb undo|r puts everything back.")
end

---------------------------------------------------------------------------
-- /cb layout: EllesmereUI bars as two blocks at the bottom centre.
--   left:  three 12-wide rows   Q E R T F G Z X C V M4 M5  (plain / Shift / Ctrl)
--   right: three 3x4 grids for a 12-button mouse side   1-=  (plain / Shift / Ctrl)
---------------------------------------------------------------------------
local BTN, PAD, GRID_GAP, BLOCK_GAP = 40, 4, 14, 40

local function eabProfile()
    local db = EllesmereUIDB
    local p = db and db.profiles and db.profiles[db.activeProfile or "Default"]
    return p and p.addons and p.addons.EllesmereUIActionBars
end

local function runLayout()
    if InCombatLockdown() then return say("leave combat first.") end
    local p = eabProfile()
    if not p then return say("EllesmereUI action bars not found.") end
    local d = ClaudeBridgeDB
    local backup = { at = time(), slots = {}, keys = {}, cvars = {}, eab = { bars = copy(p.bars), barPositions = copy(p.barPositions) } }

    -- 1-2. Buttons, macros, keys and click-casting (idempotent; keeps the oldest backup).
    runSetup()

    -- 3. Bar shapes.
    local function shape(key, rows)
        p.bars[key] = p.bars[key] or {}
        local s = p.bars[key]
        s.enabled, s.alwaysHidden, s.alwaysShowButtons = true, false, true
        s.overrideNumIcons, s.overrideNumRows = 12, rows
        s.growDirection, s.iconOrder = "down", "TOPLEFT"
        s.buttonWidth, s.buttonHeight, s.buttonPadding = BTN, BTN, PAD
    end
    for _, key in ipairs({ "Bar2", "Bar6", "Bar7" }) do shape(key, 1) end
    for _, key in ipairs({ "MainBar", "Bar5", "Bar4" }) do shape(key, 4) end
    for _, key in ipairs({ "Bar3", "Bar8" }) do -- empty bars
        p.bars[key] = p.bars[key] or {}
        p.bars[key].alwaysHidden = true
    end

    -- 4. Positions, bottom-aligned where the main bar's bottom edge is now (UIParent-centre offsets).
    local rowW = 12 * BTN + 11 * PAD
    local gridW = 3 * BTN + 2 * PAD
    local totalW = rowW + BLOCK_GAP + 3 * gridW + 2 * GRID_GAP
    local main = p.barPositions and p.barPositions.MainBar
    -- after a previous run the main bar is already bottom-anchored; otherwise convert from its centre
    local bottom = main and main.point == "BOTTOMLEFT" and main.y or ((main and main.y or -552) - BTN / 2 - 3)
    local left = -totalW / 2
    local function at(key, x, y)
        p.barPositions = p.barPositions or {}
        p.barPositions[key] = { point = "BOTTOMLEFT", relPoint = "CENTER", x = math.floor(x + 0.5), y = math.floor(y + 0.5) }
    end
    at("Bar2", left, bottom + 2 * (BTN + PAD)) -- plain letters on top
    at("Bar6", left, bottom + (BTN + PAD))     -- Shift
    at("Bar7", left, bottom)                   -- Ctrl
    local gx = left + rowW + BLOCK_GAP
    at("MainBar", gx, bottom)
    at("Bar5", gx + gridW + GRID_GAP, bottom)
    at("Bar4", gx + 2 * (gridW + GRID_GAP), bottom)

    -- Merge into the setup backup so /cb undo reverts both, oldest state first.
    local b = d.setupBackup
    if not b then
        d.setupBackup = backup
    else
        for _, part in ipairs({ "slots", "keys", "cvars" }) do
            b[part] = b[part] or {}
            for k, v in pairs(backup[part]) do if b[part][k] == nil then b[part][k] = v end end
        end
        b.eab = b.eab or backup.eab
    end
    say("bars rearranged. Type |cffffd100/reload|r to see the new layout. |cffffd100/cb undo|r reverts it.")
end

-- /cb restore: puts back the exact bars and keys from Restore.lua (a snapshot taken before
-- the reinstall). Spells go on at their top rank; slots that were empty are cleared.
local function runRestore()
    if InCombatLockdown() then return say("leave combat first.") end
    local R = ClaudeBridgeRestore
    if not R then return say("Restore.lua not loaded.") end
    syncMacros()

    local order = {}
    for slot = 1, 180 do order[#order + 1] = slot end
    -- items first: one that is only on a bar must move before its old slot is cleared
    local function isItem(slot) return R.slots[slot] and R.slots[slot].item ~= nil end
    table.sort(order, function(a, b)
        if isItem(a) ~= isItem(b) then return isItem(a) end
        return a < b
    end)
    local placed, missing = 0, {}
    for _, slot in ipairs(order) do
        local what = R.slots[slot]
        if not what then
            if GetActionInfo(slot) then ClearCursor(); PickupAction(slot); ClearCursor() end
        elseif what.item then
            if GetActionInfo(slot) ~= "item" or select(2, GetActionInfo(slot)) ~= what.item then
                ClearCursor()
                if C_Item.PickupItem then C_Item.PickupItem(what.item) else PickupItem(what.item) end
                if not GetCursorInfo() then
                    for other = 1, 180 do
                        local k, id = GetActionInfo(other)
                        if k == "item" and id == what.item and other ~= slot then PickupAction(other) break end
                    end
                end
                if GetCursorInfo() then PlaceAction(slot); placed = placed + 1 else missing[#missing + 1] = "item " .. what.item end
                ClearCursor()
            else
                placed = placed + 1
            end
        elseif what.macro then
            put(slot, function() PickupMacro(what.macro) end)
            placed = placed + 1
        else
            local index = bookSpell(what.spell)
            if index then
                put(slot, function() C_SpellBook.PickupSpellBookItem(index, Enum.SpellBookSpellBank.Player) end)
                placed = placed + 1
            else
                missing[#missing + 1] = what.spell
            end
        end
    end

    -- keys: drop every binding the snapshot did not have, then set the snapshot's
    local keys = 0
    for i = 1, GetNumBindings() do
        local _, _, k1, k2 = GetBinding(i)
        for _, k in ipairs({ k1, k2 }) do
            if k and not R.keys[k] then SetBinding(k) end
        end
    end
    for key, cmd in pairs(R.keys) do
        if GetBindingAction(key) ~= cmd then SetBinding(key, cmd) end
        keys = keys + 1
    end
    SaveBindings(GetCurrentBindingSet())

    -- aura (stance) bar: centred just above the letter rows
    local p = eabProfile()
    local top = p and p.barPositions and p.barPositions.Bar2
    if top then
        p.barPositions.StanceBar = { point = "CENTER", relPoint = "CENTER", x = -7, y = top.y + BTN + 63 }
    end

    say(("restored %d buttons and %d keys from %s."):format(placed, keys, date("%b %d %H:%M", R.at)))
    if #missing > 0 then say("could not place: " .. table.concat(missing, ", ")) end
    say("type |cffffd100/reload|r now.")
end

local function runUndo()
    if InCombatLockdown() then return say("leave combat first.") end
    local b = ClaudeBridgeDB.setupBackup
    if not b then return say("nothing to undo.") end
    for slot, s in pairs(b.slots or {}) do placeSaved(tonumber(slot), s) end
    for key, cmd in pairs(b.keys or {}) do SetBinding(key, cmd ~= "" and cmd or nil) end
    SaveBindings(GetCurrentBindingSet())
    for name, value in pairs(b.cvars or {}) do if value then SetCVar(name, value) end end
    if b.clickCast and EllesmereUIDB then EllesmereUIDB.clickCast = b.clickCast end
    local p = eabProfile()
    if b.eab and p then p.bars, p.barPositions = b.eab.bars, b.eab.barPositions end
    for _, m in ipairs(MACROS) do
        local idx = GetMacroIndexByName(m[1])
        if idx and idx > 0 then DeleteMacro(idx) end
    end
    ClaudeBridgeDB.setupBackup = nil
    say("restored your old bars, keys and settings. Type |cffffd100/reload|r.")
end

-- /cb fix: keeps the bars as they are, but a raw spell dragged onto a slot (say a new rank
-- of Holy Light) goes back to its CB macro, which targets mouseover and always casts the
-- top rank. Other raw spells are bumped to their highest rank.
local function runFix()
    if InCombatLockdown() then return say("leave combat first.") end
    local bySpell, seen = {}, {}
    for _, m in ipairs(MACROS) do
        local spell = not m[3] and m[2]:match("^#showtooltip ([^\n]+)")
        if spell then
            -- Judgement has two macros (Judge, Taunt), so a raw one is left alone
            if seen[spell] then bySpell[spell] = nil else bySpell[spell], seen[spell] = m[1], true end
        end
    end
    local macros, ranks = 0, 0
    for slot = 1, 180 do
        local kind, id = GetActionInfo(slot)
        local info = kind == "spell" and try(C_Spell.GetSpellInfo, id)
        if info and info.name then
            local macro = bySpell[info.name]
            if macro and (GetMacroIndexByName(macro) or 0) > 0 then
                put(slot, function() PickupMacro(macro) end)
                macros = macros + 1
            elseif not macro then
                local index, best = bookSpell(info.name)
                if index and best and best ~= id then
                    put(slot, function() C_SpellBook.PickupSpellBookItem(index, Enum.SpellBookSpellBank.Player) end)
                    ranks = ranks + 1
                end
            end
        end
    end
    say(("%d slots back to their hover macro, %d spells raised to top rank."):format(macros, ranks))
end

-- /cb put SHIFT-2 CB HoW: puts a CB macro or a spell on the slot a key presses. Whatever
-- was there moves to the first empty slot of the same bar (then any other keyed bar).
local function runPut(args)
    if InCombatLockdown() then return say("leave combat first.") end
    local key, what = (args or ""):match("^(%S+)%s+(.+)$")
    if not key then return say("usage: /cb put SHIFT-2 CB HoW  (a key, then a CB macro or a spell name)") end
    key = key:upper()
    local slot, first
    for i = 1, 180 do
        local _, k1, k2 = slotBinding(i)
        if k1 == key or k2 == key then slot = i break end
    end
    if not slot then return say("no action button is bound to " .. key .. ".") end
    syncMacros()
    local macro
    for _, m in ipairs(MACROS) do if m[1]:lower() == what:lower() then macro = m[1] end end
    local index = not macro and bookSpell(what)
    if not macro and not index then return say(what .. " is not a CB macro or a spell in your spellbook.") end
    local kind, id = GetActionInfo(slot)
    local old = kind and (kind == "macro" and GetActionText(slot)
        or kind == "spell" and (try(C_Spell.GetSpellInfo, id) or {}).name
        or kind == "item" and try(C_Item.GetItemNameByID, id) or "the old button")
    ClearCursor()
    if macro then PickupMacro(macro) else C_SpellBook.PickupSpellBookItem(index, Enum.SpellBookSpellBank.Player) end
    if not GetCursorInfo() then return say("could not pick up " .. what .. ".") end
    PlaceAction(slot) -- the old button is now on the cursor
    local moved
    if GetCursorInfo() then
        for _, b in ipairs(BAR_BINDINGS) do if slot >= b.first and slot < b.first + 12 then first = b.first end end
        local candidates = {}
        for i = first, first + 11 do candidates[#candidates + 1] = i end
        for _, b in ipairs(BAR_BINDINGS) do
            for i = b.first, b.first + 11 do if i < first or i > first + 11 then candidates[#candidates + 1] = i end end
        end
        for _, i in ipairs(candidates) do
            local _, k1 = slotBinding(i)
            if k1 and not GetActionInfo(i) then PlaceAction(i); moved = k1 break end
        end
    end
    ClearCursor()
    say(("%s is now on %s."):format(macro or what, key) .. (old and (moved and (" " .. old .. " moved to " .. moved .. ".")
        or (" " .. old .. " was removed, no empty keyed slot left.")) or ""))
end

-- Zone names for the uiMapIDs the server-side quest database uses.
function snap.mapNames()
    local out = {}
    local zoneType = Enum and Enum.UIMapType and Enum.UIMapType.Zone or 3
    for _, root in ipairs({ 1414, 1415 }) do -- Kalimdor, Eastern Kingdoms
        for _, m in ipairs(try(C_Map.GetMapChildrenInfo, root, zoneType, true) or {}) do
            out[m.mapID] = m.name
        end
    end
    return out
end

local function takeSnapshot(reason)
    ClaudeBridgeDB = ClaudeBridgeDB or {}
    ClaudeBridgeDB.characters = ClaudeBridgeDB.characters or {}
    local c = snap.character()
    local key = (c.name or "?") .. "-" .. (c.realm or "?")
    -- During logout and loading screens unit data reads as zero (some fields before others); keep the last good snapshot.
    if (c.xpMax or 0) == 0 or (c.health or 0) == 0 then
        return ClaudeBridgeDB.characters[key]
    end
    local previous = ClaudeBridgeDB.characters[key]
    local data = { addonVersion = VERSION, savedAt = time(), reason = reason, gameVersion = (GetBuildInfo()) }
    for _, part in ipairs({ "character", "location", "questLog", "talents", "equipment", "bags", "skills",
        "reputations", "spells", "stats", "buffs", "group", "actionBars", "macros", "bindings" }) do
        local ok, v = pcall(snap[part])
        data[part] = ok and v or { error = tostring(v) }
    end
    local ok, ids, api = pcall(snap.completedQuests)
    data.completedQuests = ok and ids or {}
    data.completedQuestsApi = ok and api or ("error: " .. tostring(ids))
    if #data.completedQuests == 0 and previous and previous.completedQuests and #previous.completedQuests > 0 then
        data.completedQuests, data.completedQuestsApi = previous.completedQuests, previous.completedQuestsApi .. " (kept)"
    end
    ClaudeBridgeDB.characters[key] = data
    ClaudeBridgeDB.lastCharacter = key
    local okA, addons = pcall(snap.addons)
    ClaudeBridgeDB.addons = okA and addons or { error = tostring(addons) }
    local okM, maps = pcall(snap.mapNames)
    if okM and next(maps) then ClaudeBridgeDB.mapNames = maps end
    return data
end

local f = CreateFrame("Frame")
local pending
local function schedule(reason)
    if pending then return end
    pending = true
    C_Timer.After(1, function() pending = nil; takeSnapshot(reason) end)
end

f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("PLAYER_LOGOUT")
f:RegisterEvent("PLAYER_LEVEL_UP")
f:RegisterEvent("QUEST_TURNED_IN")
f:RegisterEvent("QUEST_ACCEPTED")
f:RegisterEvent("QUEST_LOG_UPDATE")
f:RegisterEvent("ZONE_CHANGED_NEW_AREA")
f:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
f:RegisterEvent("CHARACTER_POINTS_CHANGED")
f:RegisterEvent("TRAIT_CONFIG_UPDATED")
local function recordTurnIn(questID, xp, money)
    ClaudeBridgeDB = ClaudeBridgeDB or {}
    local names = ClaudeBridgeDB.questNames or {}
    local title = names[questID] or try(C_QuestLog.GetTitleForQuestID, questID)
    local h = ClaudeBridgeDB.turnIns or {}
    table.insert(h, 1, { id = questID, title = title, at = time(), xp = xp, money = money,
        level = UnitLevel("player"), zone = GetRealZoneText(), character = UnitName("player") })
    while #h > 300 do table.remove(h) end
    ClaudeBridgeDB.turnIns = h
end

f:SetScript("OnEvent", function(_, event, ...)
    if event == "QUEST_TURNED_IN" then pcall(recordTurnIn, ...) end
    if event == "PLAYER_LOGOUT" then
        pcall(takeSnapshot, "logout") -- skipped automatically if unit data is already gone
    else
        schedule(event)
    end
end)

-- Keep the in-memory snapshot fresh so any save (reload, logout, crash-free exit) has current data.
C_Timer.NewTicker(30, function() pcall(takeSnapshot, "timer") end)

SLASH_CLAUDEBRIDGE1 = "/cb"
SLASH_CLAUDEBRIDGE2 = "/claudebridge"
SlashCmdList.CLAUDEBRIDGE = function(msg)
    local put = (msg or ""):match("^%s*[Pp][Uu][Tt]%s+(.-)%s*$")
    if put then return runPut(put) end
    local guideArgs = (msg or ""):match("^%s*[Gg][Uu][Ii][Dd][Ee]%s*(.-)%s*$")
    if guideArgs then
        if ClaudeGuide then return ClaudeGuide.Slash(guideArgs) end
        print("|cff7fbf5fClaudeBridge|r: the ClaudeGuide addon isn't loaded.")
        return
    end
    msg = (msg or ""):lower():match("^%s*(.-)%s*$")
    if msg == "sync" then
        if ClaudeBridgeCombat then pcall(ClaudeBridgeCombat.capture); pcall(ClaudeBridgeCombat.touchPlay) end
        takeSnapshot("sync")
        ReloadUI()
        return
    end
    if msg == "setup" then return runSetup() end
    if msg == "undo" then return runUndo() end
    if msg == "layout" then return runLayout() end
    if msg == "restore" then return runRestore() end
    if msg == "fix" then return runFix() end
    if msg == "add" then return runAdd() end
    if msg == "last" then
        local fight = ClaudeBridgeDB and ClaudeBridgeDB.fights and ClaudeBridgeDB.fights[1]
        if not fight then print("|cff7fbf5fClaudeBridge|r: no fights stored yet.") return end
        print(("|cff7fbf5fClaudeBridge|r last fight: %s (%ss)"):format(fight.name or "?", fight.duration or "?"))
        for _, key in ipairs({ "DamageDone", "HealingDone", "DamageTaken" }) do
            local m = fight.meters and fight.meters[key]
            for i, src in ipairs(m and m.sources or {}) do
                if i > 5 then break end
                print(("  %s: %s %s (%s/s)"):format(key, src.name or "?", src.totalAmount or 0, src.amountPerSecond or 0))
            end
        end
        return
    end
    local d = takeSnapshot("status")
    if not d then print("|cff7fbf5fClaudeBridge|r: character data not ready yet, try again in a moment.") return end
    print(("|cff7fbf5fClaudeBridge|r %s: %s %s lvl %d, %d quests in log, %d completed (%s), talents via %s. Type |cffffd100/cb sync|r to write it to disk.")
        :format(VERSION, d.character.name or "?", d.character.class or "?", d.character.level or 0,
        #d.questLog, #d.completedQuests, d.completedQuestsApi, d.talents.api or "?"))
    print(("  %d fights, %d dungeon runs stored. |cffffd100/cb last|r shows the last fight."):format(
        #(ClaudeBridgeDB.fights or {}), #(ClaudeBridgeDB.runs or {})))
end

SLASH_CLAUDEBRIDGEWALKAWAY1 = "/walkaway"
SlashCmdList.CLAUDEBRIDGEWALKAWAY = function()
    local target = UnitExists("target") and UnitName("target")
    -- Custom emote like /wave: the game prefixes your character's name ("<Name> is walking away...").
    SendChatMessage(target and ("is walking away from %s."):format(target) or "is walking away...", "EMOTE")
end
