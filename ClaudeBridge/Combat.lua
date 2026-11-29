-- ClaudeBridge combat history. On this client addons cannot read the combat log; the numbers
-- Details and EllesmereUI show come from Blizzard's damage meter (C_DamageMeter). Its values are
-- "secret" while combat is on, so each fight is copied into ClaudeBridgeDB.fights once combat
-- ends, retrying until the values are readable. Also tracks dungeon runs, boss encounters,
-- loot, XP and the player's deaths so a run can be reviewed after the fact.
local DM = C_DamageMeter
local MAX_FIGHTS, MAX_RUNS, MAX_LOOT, MAX_DEATHS, MAX_PLAYS = 400, 60, 400, 100, 60
local TOP_SPELLS, TOP_ENEMIES = 10, 12
local RUN_REJOIN = 30 * 60 -- re-entering the same instance within this window continues the run

local function try(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c, d, e, f, g, h, i, j = pcall(fn, ...)
    if ok then return a, b, c, d, e, f, g, h, i, j end
    return nil
end

local function secret(v)
    return issecretvalue ~= nil and issecretvalue(v) or false
end

local function round1(v)
    if type(v) ~= "number" or v == math.floor(v) then return v end
    return math.floor(v * 10 + 0.5) / 10
end

-- Copy the plain fields of an API struct; field sets differ between meter types and builds.
local function scalars(t)
    local out = {}
    if type(t) ~= "table" then return out end
    for k, v in pairs(t) do
        local tv = type(v)
        -- some fields (spec icon, enemy names in instances) stay secret for good: skip just those
        if not secret(k) and not secret(v) and (tv == "number" or tv == "string" or tv == "boolean") and type(k) == "string" then
            out[k] = tv == "number" and round1(v) or v
        end
    end
    return out
end

local function db()
    ClaudeBridgeDB = ClaudeBridgeDB or {}
    return ClaudeBridgeDB
end

local function push(list, item, max)
    table.insert(list, 1, item)
    while #list > max do table.remove(list) end
end

local function where()
    local loc = { zone = GetRealZoneText(), subzone = GetSubZoneText() }
    local inInstance, instanceType = IsInInstance()
    if inInstance then
        local name, _, difficultyID, difficultyName, _, _, _, instanceID = GetInstanceInfo()
        loc.instance, loc.instanceType, loc.instanceID = name, instanceType, instanceID
        loc.difficulty = difficultyName ~= "" and difficultyName or difficultyID
    end
    return loc
end

local function roster()
    local out = {}
    local function add(u)
        local _, cls = UnitClass(u)
        local role = try(UnitGroupRolesAssigned, u)
        out[#out + 1] = { name = GetUnitName(u, true), class = cls, level = UnitLevel(u),
            role = role ~= "NONE" and role or nil, me = UnitIsUnit(u, "player") or nil }
    end
    add("player")
    local n = GetNumGroupMembers() or 0
    if IsInRaid() then
        for i = 1, n do if UnitExists("raid" .. i) and not UnitIsUnit("raid" .. i, "player") then add("raid" .. i) end end
    else
        for i = 1, n - 1 do if UnitExists("party" .. i) then add("party" .. i) end end
    end
    return out
end

---------------------------------------------------------------------------
-- Dungeon runs, encounters, XP
---------------------------------------------------------------------------
local run -- the open run table (also stored in ClaudeBridgeDB.runs[1])
local encounter -- the boss pull in progress / just finished
local play -- this login's play session
local lastXP, lastXPMax, lastLevel

local function openRun()
    local d = db()
    d.runs = d.runs or {}
    local loc = where()
    local last = d.runs[1]
    if last and last.instanceID == loc.instanceID and last.character == UnitName("player")
        and (not last.endedAt or time() - last.endedAt < RUN_REJOIN) then
        run = last
        run.endedAt = nil
        return
    end
    run = { id = time(), character = UnitName("player"), instance = loc.instance, instanceID = loc.instanceID,
        instanceType = loc.instanceType, difficulty = loc.difficulty, startedAt = time(),
        levelStart = UnitLevel("player"), moneyStart = GetMoney(), xpGained = 0,
        group = roster(), bosses = {}, deaths = 0, fights = 0 }
    push(d.runs, run, MAX_RUNS)
end

local function closeRun()
    if not run then return end
    run.endedAt = time()
    run.duration = run.endedAt - run.startedAt
    run.levelEnd = UnitLevel("player")
    run.moneyGained = GetMoney() - (run.moneyStart or 0)
    run = nil
end

local function checkInstance()
    local inInstance, instanceType = IsInInstance()
    if inInstance and (instanceType == "party" or instanceType == "raid") then
        if not run or run.instanceID ~= select(8, GetInstanceInfo()) then
            closeRun()
            openRun()
        end
        -- party joins after zoning in
        local g = roster()
        if #g > #(run.group or {}) then run.group = g end
    elseif run then
        closeRun()
    end
end

local function onXP()
    local xp, max, level = UnitXP("player"), UnitXPMax("player"), UnitLevel("player")
    if (max or 0) == 0 then return end
    if lastXP then
        local gained = 0
        if level == lastLevel then
            gained = xp - lastXP
        elseif level > lastLevel then
            gained = (lastXPMax - lastXP) + xp
        end
        if gained > 0 then
            if run then run.xpGained = (run.xpGained or 0) + gained end
            if play then play.xpGained = (play.xpGained or 0) + gained end
        end
    end
    lastXP, lastXPMax, lastLevel = xp, max, level
end

local function startPlay()
    local d = db()
    d.playSessions = d.playSessions or {}
    local last = d.playSessions[1]
    -- PLAYER_LOGIN also fires on /reload (and /cb sync); keep counting into the same session.
    if last and last.character == UnitName("player") and last.endedAt and time() - last.endedAt < 600 then
        play = last
        return
    end
    play = { character = UnitName("player"), startedAt = time(), levelStart = UnitLevel("player"),
        moneyStart = GetMoney(), xpGained = 0 }
    push(d.playSessions, play, MAX_PLAYS)
end

local function touchPlay()
    if not play then return end
    play.endedAt = time()
    play.levelEnd = UnitLevel("player")
    play.moneyGained = GetMoney() - (play.moneyStart or 0)
end

---------------------------------------------------------------------------
-- Damage meter capture
---------------------------------------------------------------------------
local meterTypes -- { {id=, key=} } built from Enum.DamageMeterType
local SPELL_TYPES = { DamageDone = true, HealingDone = true, Absorbs = true, DamageTaken = true,
    Deaths = true, Interrupts = true, Dispels = true, AvoidableDamageTaken = true }
local SKIP_TYPES = { Dps = true, Hps = true } -- same data as DamageDone / HealingDone

local function getMeterTypes()
    if meterTypes then return meterTypes end
    meterTypes = {}
    for key, id in pairs(Enum and Enum.DamageMeterType or {}) do
        if not SKIP_TYPES[key] then meterTypes[#meterTypes + 1] = { id = id, key = key } end
    end
    table.sort(meterTypes, function(a, b) return a.id < b.id end)
    return meterTypes
end

local function spellBreakdown(sessionID, typeID, src)
    local s = try(DM.GetCombatSessionSourceFromID, sessionID, typeID, src.sourceGUID, src.sourceCreatureID)
    if type(s) ~= "table" or secret(s.combatSpells) then return nil end
    local spells = {}
    for _, sp in ipairs(s.combatSpells or {}) do
        local e = scalars(sp)
        e.name = e.spellID and try(C_Spell.GetSpellName, e.spellID) or nil
        local det = sp.combatSpellDetails
        if type(det) == "table" and not secret(det) then
            if det.unitName or det.unitClassFilename then
                e.unit = scalars(det)
            elseif det[1] then
                e.units = {}
                for i = 1, math.min(#det, 5) do e.units[i] = scalars(det[i]) end
            end
        end
        spells[#spells + 1] = e
    end
    table.sort(spells, function(a, b) return (a.totalAmount or 0) > (b.totalAmount or 0) end)
    while #spells > TOP_SPELLS do table.remove(spells) end
    return spells
end

-- Returns the fight table, or nil + reason when the data is not readable yet.
local function readSession(info)
    local id = info.sessionID
    local name = not secret(info.name) and info.name or nil
    local duration = not secret(info.durationSeconds) and round1(info.durationSeconds) or nil
    local fight = { sessionID = id, name = name, duration = duration, meters = {} }
    for _, t in ipairs(getMeterTypes()) do
        local s = try(DM.GetCombatSessionFromID, id, t.id)
        if type(s) == "table" then
            -- the amounts are what matter: while those are secret the fight is not over yet
            if secret(s.totalAmount) or secret(s.combatSources) then return nil, "secret" end
            local m = { total = round1(s.totalAmount), sources = {} }
            for _, src in ipairs(s.combatSources or {}) do
                if secret(src.totalAmount) then return nil, "secret" end
                local e = scalars(src)
                e.sourceGUID = nil
                local guid = not secret(src.sourceGUID) and src.sourceGUID or nil
                local isPlayer = type(guid) == "string" and guid:find("^Player%-") ~= nil
                if isPlayer then e.player = true end
                if SPELL_TYPES[t.key] and isPlayer then
                    e.spells = spellBreakdown(id, t.id, src)
                end
                m.sources[#m.sources + 1] = e
            end
            table.sort(m.sources, function(a, b) return (a.totalAmount or 0) > (b.totalAmount or 0) end)
            if t.key == "EnemyDamageTaken" then
                while #m.sources > TOP_ENEMIES do table.remove(m.sources) end
            end
            if #m.sources > 0 or (m.total or 0) > 0 then fight.meters[t.key] = m end
        end
    end
    if not next(fight.meters) then return nil, "empty" end
    return fight
end

local captured = {} -- sessionIDs stored during this UI session
local retries = 0
local captureTimer

local function alreadyStored(info)
    for i, f in ipairs(db().fights or {}) do
        if i > 40 then break end
        if f.sessionID == info.sessionID and f.name == (not secret(info.name) and info.name or nil) then return true end
    end
    return false
end

local function attachEncounter(fight)
    if not encounter or encounter.attached or not encounter.endedAt then return end
    if time() - encounter.endedAt > 120 then return end
    local hit = fight.name == encounter.name
    for _, src in ipairs((fight.meters.EnemyDamageTaken or {}).sources or {}) do
        if src.name == encounter.name then hit = true end
    end
    if hit then
        fight.encounter = { id = encounter.id, name = encounter.name, kill = encounter.kill,
            difficulty = encounter.difficulty, pullSeconds = encounter.endedAt - encounter.startedAt }
        encounter.attached = true
    end
end

local capture -- forward

local function scheduleCapture(delay)
    if captureTimer then return end
    captureTimer = C_Timer.NewTimer(delay or 2, function()
        captureTimer = nil
        capture()
    end)
end

local function groupInCombat()
    if UnitAffectingCombat("player") then return true end
    local prefix, n = IsInRaid() and "raid" or "party", GetNumGroupMembers() or 0
    for i = 1, n do
        local u = prefix .. i
        if UnitExists(u) and UnitAffectingCombat(u) and not UnitIsDeadOrGhost(u) then return true end
    end
    return false
end

function capture()
    if not (DM and DM.GetAvailableCombatSessions) then return end
    -- the newest session is still growing while anyone in the group fights
    if groupInCombat() then return scheduleCapture(3) end
    local sessions = try(DM.GetAvailableCombatSessions)
    if type(sessions) ~= "table" then return end
    local d = db()
    d.fights = d.fights or {}
    local pending = false
    for _, info in ipairs(sessions) do
        local id = info.sessionID
        if id and not secret(id) and not captured[id] then
            if alreadyStored(info) then
                captured[id] = true
            else
                local ok, fight, why = pcall(readSession, info)
                d.captureStatus = { at = time(), sessionID = id, result = ok and (fight and "stored" or why) or tostring(fight) }
                if ok and fight then
                    local loc = where()
                    fight.at = time()
                    fight.character = UnitName("player")
                    fight.zone, fight.subzone, fight.instance, fight.difficulty = loc.zone, loc.subzone, loc.instance, loc.difficulty
                    fight.level = UnitLevel("player")
                    fight.group = roster()
                    fight.runId = run and run.id or nil
                    attachEncounter(fight)
                    if run then
                        run.fights = (run.fights or 0) + 1
                        local deaths = fight.meters.Deaths
                        run.deaths = (run.deaths or 0) + #(deaths and deaths.sources or {})
                    end
                    push(d.fights, fight, MAX_FIGHTS)
                    captured[id] = true
                elseif ok and why == "empty" then
                    captured[id] = true
                else
                    pending = true -- secret values or an API error: try again shortly
                end
            end
        end
    end
    if pending and retries < 20 then
        retries = retries + 1
        scheduleCapture(3)
    else
        retries = 0
    end
end

-- Exposed so /cb sync can grab the last fight before reloading.
ClaudeBridgeCombat = { capture = capture, touchPlay = touchPlay }

---------------------------------------------------------------------------
-- Loot and deaths
---------------------------------------------------------------------------
-- Only "receives loot" lines count; need/greed rolls and "selected Greed for" also arrive as
-- CHAT_MSG_LOOT and would log every rolled item once per player.
local lootPatterns
local function isReceived(text)
    if not lootPatterns then
        lootPatterns = {}
        for _, g in ipairs({ "LOOT_ITEM", "LOOT_ITEM_MULTIPLE", "LOOT_ITEM_SELF", "LOOT_ITEM_SELF_MULTIPLE",
            "LOOT_ITEM_PUSHED_SELF", "LOOT_ITEM_PUSHED_SELF_MULTIPLE", "LOOT_ITEM_CREATED_SELF",
            "LOOT_ITEM_CREATED_SELF_MULTIPLE", "LOOT_ITEM_PUSHED", "LOOT_ITEM_PUSHED_MULTIPLE" }) do
            local fmt = _G[g]
            if type(fmt) == "string" then
                local pat = fmt:gsub("([%(%)%.%+%-%*%?%[%]%^%$])", "%%%1"):gsub("%%[sd]", ".+")
                lootPatterns[#lootPatterns + 1] = "^" .. pat .. "$"
            end
        end
    end
    if #lootPatterns == 0 then return text:find("receive") ~= nil end
    for _, pat in ipairs(lootPatterns) do
        if text:find(pat) then return true end
    end
    return false
end

local function onLoot(text, looter)
    if secret(text) or secret(looter) or type(text) ~= "string" then return end
    if not isReceived(text) then return end
    local itemID = tonumber(text:match("|Hitem:(%d+)"))
    if not itemID then return end
    local me = UnitName("player")
    local who = looter and looter ~= "" and Ambiguate(looter, "short") or me
    local mine = who == me or text:find("^You ") ~= nil
    if not mine and not run then return end -- others' loot only matters inside a dungeon
    local name, _, quality = try(C_Item.GetItemInfo, itemID)
    local d = db()
    d.loot = d.loot or {}
    push(d.loot, { at = time(), who = mine and me or who, mine = mine or nil, itemID = itemID,
        name = name or text:match("|h%[(.-)%]|h"), quality = quality, count = tonumber(text:match("x(%d+)")) or 1,
        zone = GetRealZoneText(), runId = run and run.id or nil }, MAX_LOOT)
end

local function onDeath()
    local d = db()
    d.deaths = d.deaths or {}
    local loc = where()
    local x, y
    local mapID = try(C_Map.GetBestMapForUnit, "player")
    local pos = mapID and try(C_Map.GetPlayerMapPosition, mapID, "player")
    if pos then x, y = pos:GetXY() end
    push(d.deaths, { at = time(), character = UnitName("player"), level = UnitLevel("player"),
        zone = loc.zone, subzone = loc.subzone, instance = loc.instance, runId = run and run.id or nil,
        encounter = encounter and not encounter.endedAt and encounter.name or nil,
        x = x and math.floor(x * 1000 + 0.5) / 10, y = y and math.floor(y * 1000 + 0.5) / 10 }, MAX_DEATHS)
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
local f = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "PLAYER_REGEN_ENABLED",
    "ENCOUNTER_START", "ENCOUNTER_END", "PLAYER_XP_UPDATE", "PLAYER_LEVEL_UP", "CHAT_MSG_LOOT", "PLAYER_DEAD",
    "GROUP_ROSTER_UPDATE", "PLAYER_LOGOUT" }) do
    f:RegisterEvent(e)
end
if DM then pcall(f.RegisterEvent, f, "DAMAGE_METER_COMBAT_SESSION_UPDATED") end

f:SetScript("OnEvent", function(_, event, ...)
    if event == "PLAYER_LOGIN" then
        pcall(startPlay)
        pcall(onXP)
    elseif event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA" then
        pcall(checkInstance)
        scheduleCapture(2)
    elseif event == "GROUP_ROSTER_UPDATE" then
        if run then
            local ok, g = pcall(roster)
            if ok and #g > #(run.group or {}) then run.group = g end
        end
    elseif event == "PLAYER_REGEN_ENABLED" then
        scheduleCapture(1.5)
    elseif event == "DAMAGE_METER_COMBAT_SESSION_UPDATED" then
        if not UnitAffectingCombat("player") then scheduleCapture(3) end
    elseif event == "ENCOUNTER_START" then
        local id, name, difficultyID = ...
        encounter = { id = id, name = name, difficulty = difficultyID, startedAt = time() }
    elseif event == "ENCOUNTER_END" then
        local id, name, difficultyID, _, success = ...
        if not encounter or encounter.id ~= id then
            encounter = { id = id, name = name, difficulty = difficultyID, startedAt = time() }
        end
        encounter.endedAt, encounter.kill = time(), success == 1
        if run then
            run.bosses[#run.bosses + 1] = { id = id, name = name, kill = encounter.kill,
                seconds = encounter.endedAt - encounter.startedAt, at = encounter.endedAt }
        end
        scheduleCapture(2)
    elseif event == "PLAYER_XP_UPDATE" or event == "PLAYER_LEVEL_UP" then
        pcall(onXP)
    elseif event == "CHAT_MSG_LOOT" then
        pcall(onLoot, ...)
    elseif event == "PLAYER_DEAD" then
        pcall(onDeath)
    elseif event == "PLAYER_LOGOUT" then
        pcall(touchPlay)
        -- also fires on /reload; re-entering within RUN_REJOIN reopens the run
        if run then
            run.endedAt = time()
            run.duration = run.endedAt - run.startedAt
            run.moneyGained = GetMoney() - (run.moneyStart or 0)
        end
    end
end)

C_Timer.NewTicker(60, function() pcall(touchPlay) end)
