# /// script
# requires-python = ">=3.11"
# dependencies = ["mcp>=1.2,<2"]
# ///
"""wow-forever MCP server: reads the ClaudeBridge addon's SavedVariables and
ForeverQuest's quest database (Questie-derived) from the local WoW install, plus what
DBM, RestedXP and Syndicator already save (boss records, guide progress, bank/mail)."""
import glob
import os
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import luasv  # noqa: E402
from mcp.server.fastmcp import FastMCP  # noqa: E402

WOW = os.environ.get("WOW_DIR", os.path.expanduser(
    "~/Games/battlenet/drive_c/Program Files (x86)/World of Warcraft/_forever_"))
QUEST_DB = os.path.join(WOW, "Interface/AddOns/ForeverQuest/DatabaseData.lua")

# Classic uiMapIDs used by the quest database; the addon's own map list overrides these.
MAP_NAMES = {
    1411: "Durotar", 1412: "Mulgore", 1413: "The Barrens", 1416: "Alterac Mountains", 1417: "Arathi Highlands",
    1418: "Badlands", 1419: "Blasted Lands", 1420: "Tirisfal Glades", 1421: "Silverpine Forest",
    1422: "Western Plaguelands", 1423: "Eastern Plaguelands", 1424: "Hillsbrad Foothills", 1425: "The Hinterlands",
    1426: "Dun Morogh", 1427: "Searing Gorge", 1428: "Burning Steppes", 1429: "Elwynn Forest", 1430: "Deadwind Pass",
    1431: "Duskwood", 1432: "Loch Modan", 1433: "Redridge Mountains", 1434: "Stranglethorn Vale",
    1435: "Swamp of Sorrows", 1436: "Westfall", 1437: "Wetlands", 1438: "Teldrassil", 1439: "Darkshore",
    1440: "Ashenvale", 1441: "Thousand Needles", 1442: "Stonetalon Mountains", 1443: "Desolace", 1444: "Feralas",
    1445: "Dustwallow Marsh", 1446: "Tanaris", 1447: "Azshara", 1448: "Felwood", 1449: "Un'Goro Crater",
    1450: "Moonglade", 1451: "Silithus", 1452: "Winterspring", 1453: "Stormwind City", 1454: "Orgrimmar",
    1455: "Ironforge", 1456: "Thunder Bluff", 1457: "Darnassus", 1458: "Undercity",
}

mcp = FastMCP("wow-forever")
_cache = {}


def _load(path):
    mtime = os.path.getmtime(path)
    hit = _cache.get(path)
    if hit and hit[0] == mtime:
        return hit[1]
    data = luasv.load_assignments(path)
    _cache[path] = (mtime, data)
    return data


def _sv_path():
    paths = glob.glob(os.path.join(WOW, "WTF/Account/*/SavedVariables/ClaudeBridge.lua"))
    if not paths:
        raise RuntimeError("No ClaudeBridge.lua SavedVariables yet. Log in with the addon enabled, then /reload or /cb sync.")
    return max(paths, key=os.path.getmtime)


def _bridge():
    return _load(_sv_path()).get("ClaudeBridgeDB") or {}


def _char(name=None):
    db = _bridge()
    chars = db.get("characters") or {}
    key = name or db.get("lastCharacter")
    if key not in chars:
        match = [k for k in chars if name and k.lower().startswith(name.lower())]
        if not match:
            raise RuntimeError(f"Character {key!r} not found. Known: {list(chars)}")
        key = match[0]
    return key, chars[key]


def _qdb():
    return _load(QUEST_DB)["F.locationDB"]


def _map_names():
    names = dict(MAP_NAMES)
    try:
        for k, v in (_bridge().get("mapNames") or {}).items():
            names[int(k)] = v
    except RuntimeError:
        pass
    return names


def _resolve_map(zone):
    names = _map_names()
    if isinstance(zone, int) or (isinstance(zone, str) and zone.isdigit()):
        return int(zone)
    z = zone.lower()
    for mid, n in names.items():
        if n.lower() == z:
            return mid
    for mid, n in names.items():
        if z in n.lower():
            return mid
    raise RuntimeError(f"Unknown zone {zone!r}")


def _target(key, map_id=None):
    t = _qdb()["targets"].get(key)
    if not t:
        return {"id": key}
    names = _map_names()
    locs = []
    for mid, pts in (t.get("maps") or {}).items():
        if map_id and mid != map_id:
            continue
        x, y = pts[0]
        locs.append({"zone": names.get(mid, mid), "x": round(x * 100, 1), "y": round(y * 100, 1), "spawns": len(pts)})
    kind = {"n": "npc", "o": "object", "i": "item"}.get(key[0], key[0])
    return {"name": t.get("name"), "type": kind, "locations": locs}


def _bit(mask, n):
    return mask == 0 or (n and 1 <= n <= 32 and (mask >> (n - 1)) & 1 == 1)


def _age(ts):
    s = int(time.time() - ts)
    return f"{s}s" if s < 120 else f"{s // 60}m" if s < 7200 else f"{s // 3600}h"


@mcp.tool()
def wow_status() -> dict:
    """Snapshot freshness, which characters are stored, and data sources. Call first; tell the user to /cb sync in game if stale."""
    path = _sv_path()
    db = _bridge()
    chars = {k: {"level": v.get("character", {}).get("level"), "savedAt": time.strftime("%Y-%m-%d %H:%M:%S", time.localtime(v.get("savedAt", 0))),
                 "age": _age(v.get("savedAt", 0)), "reason": v.get("reason"), "completedQuestsApi": v.get("completedQuestsApi"),
                 "talentApi": (v.get("talents") or {}).get("api")} for k, v in (db.get("characters") or {}).items()}
    return {"file": path, "fileWritten": _age(os.path.getmtime(path)) + " ago", "lastCharacter": db.get("lastCharacter"),
            "characters": chars, "questDatabase": QUEST_DB if os.path.exists(QUEST_DB) else "missing",
            "note": "Data is only as fresh as the last /reload, /cb sync or logout."}


@mcp.tool()
def wow_character(character: str | None = None) -> dict:
    """Character overview: level/XP/rested, gold, location (zone, subzone, x/y), hearth, stats, professions, buffs, party."""
    key, c = _char(character)
    ch = dict(c.get("character") or {})
    if "money" in ch:
        m = ch["money"]
        ch["gold"] = f"{m // 10000}g {m // 100 % 100}s {m % 100}c"
    if ch.get("xpMax"):
        ch["xpPercent"] = round(100 * ch["xp"] / ch["xpMax"], 1)
    return {"key": key, "savedAgo": _age(c.get("savedAt", 0)), "character": ch, "location": c.get("location"),
            "stats": c.get("stats"), "skills": c.get("skills"), "buffs": c.get("buffs"), "group": c.get("group")}


@mcp.tool()
def wow_quest_log(character: str | None = None) -> list:
    """Current quest log with objectives and progress, enriched with turn-in NPC and location from the quest database when known."""
    _, c = _char(character)
    quests = (_qdb())["quests"]
    out = []
    for q in c.get("questLog") or []:
        r = quests.get(q.get("id"))
        if r:
            q = dict(q, turnIn=[_target(k) for k in r.get("ends") or []], startedBy=[_target(k) for k in r.get("starts") or []][:1])
        out.append(q)
    return out


@mcp.tool()
def wow_completed_quests(character: str | None = None, zone: str | None = None) -> dict:
    """Completed quest IDs resolved to names/levels where the database knows them. Optional zone filters to quests started in that zone."""
    _, c = _char(character)
    quests = _qdb()["quests"]
    ids = c.get("completedQuests") or []
    zone_ids = set(_qdb()["starts"].get(_resolve_map(zone), [])) if zone else None
    seen = {int(k): v for k, v in (_bridge().get("questNames") or {}).items()}
    known, unknown = [], []
    for i in ids:
        if zone_ids is not None and i not in zone_ids:
            continue
        r = quests.get(i)
        if r:
            known.append({"id": i, "name": r["name"], "level": r["level"]})
        elif i in seen:
            known.append({"id": i, "name": seen[i], "level": None, "forever": True})
        else:
            unknown.append(i)
    return {"total": len(ids), "api": c.get("completedQuestsApi"), "shown": len(known) + len(unknown),
            "quests": sorted(known, key=lambda q: q["level"] if q["level"] is not None else 999),
            "unknownIds": unknown if zone_ids is None else [],
            "note": "Unknown IDs are mostly new Forever quests not in the Questie-derived database."}


def _eligible(qid, r, level, race, cls, done, inlog):
    taken = lambda q: q in inlog or q in done  # noqa: E731
    if r.get("blocked") or taken(qid) or level < r["min"] or (r["max"] > 0 and level > r["max"]):
        return False
    if not _bit(r["races"], race) or not _bit(r["classes"], cls):
        return False
    if any(q not in done for q in r["all"]):
        return False
    if r["any"] and not any(q in done for q in r["any"]):
        return False
    if any(q <= 0 or taken(q) for q in r["exclusive"]):
        return False
    if r["next"] > 0 and taken(r["next"]):
        return False
    if r["parent"] > 0 and r["parent"] not in inlog:
        return False
    if r["untilQuest"] > 0 and r["untilQuest"] in done:
        return False
    if r["starting"] > 0 and not taken(r["starting"]):
        return False
    if r["disabled"] > 0 and r["disabled"] in inlog:
        return False
    if r["breadcrumb"] > 0 and taken(r["breadcrumb"]):
        return False
    return True


@mcp.tool()
def wow_available_quests(zone: str | None = None, character: str | None = None, max_above: int = 3, min_below: int = 7) -> dict:
    """Quests the character can pick up now in a zone (default: current zone), with quest-giver name and x/y.
    Uses ForeverQuest's Questie-derived database: classic quests only, new Forever quests are not listed.
    max_above / min_below bound quest level relative to the character's level."""
    _, c = _char(character)
    ch = c.get("character") or {}
    level, race, cls = ch.get("level", 1), ch.get("raceID"), ch.get("classID")
    db = _qdb()
    map_id = _resolve_map(zone) if zone else (c.get("location") or {}).get("mapID")
    if map_id not in db["starts"]:
        parent = (c.get("location") or {}).get("parentMapID")
        if not zone and parent in db["starts"]:
            map_id = parent
    done = set(c.get("completedQuests") or [])
    inlog = {q["id"] for q in c.get("questLog") or []}
    out = []
    for qid in db["starts"].get(map_id, []):
        r = db["quests"].get(qid)
        if not r or not (level - min_below <= r["level"] <= level + max_above):
            continue
        if _eligible(qid, r, level, race, cls, done, inlog):
            out.append({"id": qid, "name": r["name"], "level": r["level"], "minLevel": r["min"],
                        "giver": [_target(k, map_id) for k in r.get("starts") or []][:2]})
    out.sort(key=lambda q: (q["level"], q["name"]))
    return {"zone": _map_names().get(map_id, map_id), "mapID": map_id, "characterLevel": level, "count": len(out), "quests": out}


@mcp.tool()
def wow_quest_lookup(query: str, character: str | None = None) -> list:
    """Find quests in the database by ID or name fragment: level, start/end NPCs with coordinates, objectives, and whether this character completed it."""
    db = _qdb()
    try:
        _, c = _char(character)
        done = set(c.get("completedQuests") or [])
        inlog = {q["id"] for q in c.get("questLog") or []}
    except RuntimeError:
        done, inlog = set(), set()
    if query.isdigit():
        hits = [int(query)] if int(query) in db["quests"] else []
    else:
        ql = query.lower()
        hits = [i for i, r in db["quests"].items() if ql in r["name"].lower()][:15]
    out = []
    for i in hits:
        r = db["quests"][i]
        out.append({"id": i, "name": r["name"], "level": r["level"], "minLevel": r["min"],
                    "status": "completed" if i in done else "in log" if i in inlog else "not done",
                    "start": [_target(k) for k in r["starts"]], "end": [_target(k) for k in r["ends"]],
                    "objectives": [{"text": o.get("label"), "where": _target(o["target"]) if o.get("target") else None} for o in r["objectives"]],
                    "requires": r["all"] + r["any"], "next": r["next"] or None})
    return out


@mcp.tool()
def wow_recent_turnins(limit: int = 20, character: str | None = None) -> list:
    """Most recent quest turn-ins (newest first) with time, XP and money gained. Recorded by the addon since v0.1.1."""
    db = _bridge()
    who = (character or db.get("lastCharacter") or "").split("-")[0]
    out = []
    for t in db.get("turnIns") or []:
        if who and t.get("character") and t["character"] != who:
            continue
        out.append(dict(t, when=time.strftime("%Y-%m-%d %H:%M", time.localtime(t.get("at", 0))), ago=_age(t.get("at", 0))))
        if len(out) >= limit:
            break
    return out


SECTIONS = ["talents", "equipment", "bags", "spells", "reputations", "skills", "stats", "buffs", "group", "location", "addons",
            "actionBars", "macros", "bindings"]


@mcp.tool()
def wow_section(section: str, character: str | None = None):
    """Raw snapshot section. One of: talents, equipment, bags, spells, reputations, skills, stats, buffs, group, location, addons,
    actionBars (each slot: spell/macro/item and the key that presses it), macros, bindings (all bound keys + cast CVars)."""
    if section not in SECTIONS:
        raise RuntimeError(f"section must be one of {SECTIONS}")
    if section == "addons":
        return _bridge().get("addons")
    _, c = _char(character)
    return c.get(section)


# --- combat history (ClaudeBridge 0.2+, copied from Blizzard's damage meter after each fight) ---

METRICS = [("DamageDone", "damage"), ("HealingDone", "healing"), ("Absorbs", "absorbs"),
           ("DamageTaken", "damageTaken"), ("AvoidableDamageTaken", "avoidableTaken"),
           ("Interrupts", "interrupts"), ("Dispels", "dispels"), ("Deaths", "deaths")]


def _when(ts):
    return time.strftime("%Y-%m-%d %H:%M", time.localtime(ts or 0))


def _players(fight):
    """Per-player totals for one fight across every meter, damage dealers first."""
    rows = {}
    for key, label in METRICS:
        for s in ((fight.get("meters") or {}).get(key) or {}).get("sources") or []:
            if not s.get("player") and key != "Deaths":
                continue
            r = rows.setdefault(s.get("name"), {"name": s.get("name"), "class": s.get("classFilename")})
            if key == "Deaths":
                r["deaths"] = r.get("deaths", 0) + 1
                continue
            r[label] = r.get(label, 0) + (s.get("totalAmount") or 0)
            if key in ("DamageDone", "HealingDone"):
                r["dps" if key == "DamageDone" else "hps"] = s.get("amountPerSecond")
    for r in rows.values():
        r["role"] = next((g.get("role") for g in fight.get("group") or [] if g.get("name") == r["name"]), None)
    return sorted(rows.values(), key=lambda r: -(r.get("damage") or 0))


def _fights(character=None):
    db = _bridge()
    who = (character or db.get("lastCharacter") or "").split("-")[0]
    return [f for f in db.get("fights") or [] if not who or f.get("character") in (None, who)]


def _fight_summary(i, f):
    return {"index": i, "when": _when(f.get("at")), "name": f.get("name"), "seconds": f.get("duration"),
            "where": f.get("instance") or f.get("zone"), "encounter": f.get("encounter"), "players": _players(f)}


@mcp.tool()
def wow_fights(limit: int = 15, instance: str | None = None, bosses_only: bool = False, character: str | None = None) -> dict:
    """Recent fights (newest first) from the damage meter: per player damage, DPS, healing, HPS, absorbs, damage taken,
    avoidable damage taken, interrupts, dispels and deaths, plus boss encounter and kill. Filter by instance name or bosses only.
    Use wow_fight(index) for the per-spell breakdown."""
    out = []
    for i, f in enumerate(_fights(character)):
        if instance and instance.lower() not in (f.get("instance") or f.get("zone") or "").lower():
            continue
        if bosses_only and not f.get("encounter"):
            continue
        out.append(_fight_summary(i, f))
        if len(out) >= limit:
            break
    return {"count": len(out), "fights": out,
            "note": "Recorded by ClaudeBridge 0.2+ after each fight; /cb sync or /reload writes them to disk."}


@mcp.tool()
def wow_fight(index: int = 0, character: str | None = None) -> dict:
    """One fight in full: every meter (damage, healing, absorbs, damage taken, avoidable, interrupts, dispels, deaths,
    enemy damage taken) with each player's top spells and who/what hit them. index 0 = most recent (see wow_fights)."""
    fights = _fights(character)
    if not 0 <= index < len(fights):
        raise RuntimeError(f"No fight at index {index}; {len(fights)} stored.")
    f = fights[index]
    return dict(_fight_summary(index, f), meters=f.get("meters"), group=f.get("group"), level=f.get("level"))


@mcp.tool()
def wow_dungeon_runs(limit: int = 5, character: str | None = None) -> list:
    """Dungeon runs (newest first): instance, duration, bosses with kill/pull time, XP and gold gained, XP/hour,
    deaths, loot, and per-player totals across all the run's fights (damage, DPS, healing, HPS, taken, interrupts...)."""
    db = _bridge()
    who = (character or db.get("lastCharacter") or "").split("-")[0]
    fights = db.get("fights") or []
    loot = db.get("loot") or []
    out = []
    for r in db.get("runs") or []:
        if who and r.get("character") not in (None, who):
            continue
        rf = [f for f in fights if f.get("runId") == r.get("id")]
        totals, active = {}, 0
        for f in rf:
            active += f.get("duration") or 0
            for p in _players(f):
                t = totals.setdefault(p["name"], {"name": p["name"], "class": p.get("class"), "role": p.get("role")})
                for k in ("damage", "healing", "absorbs", "damageTaken", "avoidableTaken", "interrupts", "dispels", "deaths"):
                    if p.get(k):
                        t[k] = t.get(k, 0) + p[k]
        for t in totals.values():
            if active:
                t["dps"] = round((t.get("damage") or 0) / active, 1)
                t["hps"] = round((t.get("healing") or 0) / active, 1)
        dur = r.get("duration") or ((r.get("endedAt") or time.time()) - r.get("startedAt", time.time()))
        xp = r.get("xpGained") or 0
        m = r.get("moneyGained")
        out.append({
            "instance": r.get("instance"), "difficulty": r.get("difficulty"), "started": _when(r.get("startedAt")),
            "minutes": round(dur / 60, 1), "open": not r.get("endedAt"), "level": [r.get("levelStart"), r.get("levelEnd")],
            "xpGained": xp, "xpPerHour": round(xp * 3600 / dur) if dur > 60 else None,
            "goldGained": None if m is None else f"{m // 10000}g {m // 100 % 100}s {m % 100}c",
            "bosses": r.get("bosses"), "deaths": r.get("deaths"), "fights": len(rf), "combatSeconds": round(active),
            "group": r.get("group"),
            "players": sorted(totals.values(), key=lambda t: -(t.get("damage") or 0)),
            "loot": [{"who": l.get("who"), "item": l.get("name"), "itemID": l.get("itemID"), "quality": l.get("quality"),
                      "count": l.get("count")} for l in loot if l.get("runId") == r.get("id")],
        })
        if len(out) >= limit:
            break
    return out


@mcp.tool()
def wow_history(kind: str = "sessions", limit: int = 20, character: str | None = None) -> list:
    """Logged history, newest first. kind: "sessions" (play sessions with XP/hour and gold gained), "loot" (items you
    looted, plus party loot inside dungeons), "deaths" (where and when you died)."""
    keys = {"sessions": "playSessions", "loot": "loot", "deaths": "deaths"}
    if kind not in keys:
        raise RuntimeError(f"kind must be one of {list(keys)}")
    db = _bridge()
    who = (character or db.get("lastCharacter") or "").split("-")[0]
    out = []
    for e in db.get(keys[kind]) or []:
        if who and e.get("character") not in (None, who) and not (kind == "loot" and e.get("runId")):
            continue
        e = dict(e, when=_when(e.get("at") or e.get("startedAt")))
        if kind == "sessions":
            dur = (e.get("endedAt") or time.time()) - e.get("startedAt", time.time())
            e["minutes"] = round(dur / 60)
            e["xpPerHour"] = round((e.get("xpGained") or 0) * 3600 / dur) if dur > 300 else None
        out.append(e)
        if len(out) >= limit:
            break
    return out


# --- data other addons already save ---

def _char_sv(name):
    paths = glob.glob(os.path.join(WOW, "WTF/Account/*/*/*/SavedVariables", name))
    if not paths:
        raise RuntimeError(f"{name} not found; is the addon installed and have you logged out or reloaded since?")
    return _load(max(paths, key=os.path.getmtime))


def _acct_sv(name):
    paths = glob.glob(os.path.join(WOW, "WTF/Account/*/SavedVariables", name))
    if not paths:
        raise RuntimeError(f"{name} not found.")
    return _load(max(paths, key=os.path.getmtime))


def _split_camel(s):
    import re
    s = re.sub(r"(?<=[a-z])(?=[A-Z])", " ", s)
    return re.sub(r"(?<=[a-z])(the|of)(?= [A-Z])", r" \1", s)  # "Ruinsof Lordaeron" -> "Ruins of Lordaeron"


def _read(path, limit=-1):
    try:
        with open(path, encoding="utf-8", errors="replace") as fh:
            return fh.read(limit)
    except OSError:
        return ""


def _dbm_names():
    """DBM mod id -> (instance, boss). Boss names come from DBM's English locale (by encounter ID or mod name),
    falling back to the mod's file name."""
    import re
    names = {}
    for addon in glob.glob(os.path.join(WOW, "Interface/AddOns/DBM-Party-*")):
        enc = {}
        for i, n in re.findall(r'\[(\d+)\]\s*=\s*"([^"]+)"', _read(os.path.join(addon, "locale.generated.lua"))):
            enc.setdefault(i, n)  # the enUS block comes first
        by_mod = dict(re.findall(r'GetModLocalization\("(\w+)"\).*?name\s*=\s*"([^"]+)"',
                                 _read(os.path.join(addon, "localization.en.lua")), re.S))
        for path in glob.glob(os.path.join(addon, "**/*.lua"), recursive=True):
            head = _read(path, 3000)
            m = re.search(r'DBM:NewMod\(\s*("?)(\w+)\1', head)
            if not m:
                continue
            e = re.search(r"SetEncounterID\((\d+)", head)
            boss = by_mod.get(m.group(2)) or (e and enc.get(e.group(1))) or _split_camel(os.path.basename(path)[:-4])
            names[m.group(2)] = (_split_camel(os.path.basename(os.path.dirname(path))), boss)
    return names


@mcp.tool()
def wow_boss_records() -> list:
    """Boss kill records from DBM: pulls, kills, best and last kill time per boss and difficulty."""
    names = _dbm_names()
    out = []
    for path in glob.glob(os.path.join(WOW, "WTF/Account/*/*/*/SavedVariables/DBM-*.lua")):
        for var, stats in _load(path).items():
            if not var.endswith("_SavedStats") or not isinstance(stats, dict):
                continue
            for mod, st in stats.items():
                if not isinstance(st, dict):
                    continue
                for diff in sorted({k[:-5] for k in st if k.endswith("Pulls")}):
                    pulls = st.get(diff + "Pulls") or 0
                    if not pulls:
                        continue
                    inst, boss = names.get(str(mod), (None, str(mod)))
                    out.append({"instance": inst, "boss": boss, "difficulty": diff, "pulls": pulls,
                                "kills": st.get(diff + "Kills") or 0,
                                "bestSeconds": round(st[diff + "BestTime"], 1) if st.get(diff + "BestTime") else None,
                                "lastSeconds": round(st[diff + "LastTime"], 1) if st.get(diff + "LastTime") else None})
    return sorted(out, key=lambda r: (r["instance"] or "", r["boss"]))


@mcp.tool()
def wow_guide() -> dict:
    """RestedXP guide state: current guide and step, progress through each guide, and known flight paths."""
    r = _char_sv("RXPGuides.lua").get("RXPCData") or {}
    progress = {k: v for k, v in (r.get("guideProgress") or {}).items() if isinstance(v, dict)}
    return {"currentGuideGroup": r.get("currentGuideGroup"), "currentGuide": r.get("currentGuideName"),
            "currentStep": r.get("currentStep"), "guideProgress": progress,
            "flightPaths": sorted((r.get("flightPaths") or {}).values()) if isinstance(r.get("flightPaths"), dict) else r.get("flightPaths"),
            "note": "Read from RXPGuides' saved data; fresh as of the last /reload or logout."}


@mcp.tool()
def wow_claudeguide(character: str | None = None) -> dict:
    """ClaudeGuide state of one character (default: the last one played): the guide it has open, its
    current step, and its place in every guide it started. Each character has its own."""
    key, _ = _char(character)
    db = _acct_sv("ClaudeGuide.lua").get("ClaudeGuideDB") or {}
    chars = db.get("chars") or {}
    if key not in chars:
        name = key.split("-")[0].lower()
        key = next((k for k in chars if k.lower().split("-")[0] == name), key)
    st = chars.get(key) or {}
    shared = not chars and db.get("progress")    # saved by ClaudeGuide before 0.4: one progress for all
    if shared:
        st = {"current": db.get("current"), "progress": db.get("progress")}

    def place(p):
        parts = (p.get("key") or "").split("|", 3)
        done = p.get("done") or {}
        count = sum(1 for v in (done.values() if isinstance(done, dict) else done) if v)
        return {"step": p.get("cur"), "stepText": parts[3] if len(parts) == 4 else None, "stepsBehind": count}

    progress = {gid: place(p) for gid, p in (st.get("progress") or {}).items() if isinstance(p, dict)}
    out = {"character": key, "currentGuide": st.get("current"),
           "currentStep": progress.get(st.get("current") or ""), "guides": progress,
           "note": "Read from ClaudeGuide's saved data; fresh as of the last /cb sync, /reload or logout."}
    if shared:
        out["sharedProgress"] = ("Saved by ClaudeGuide before 0.4: every character shared this progress. "
                                 "It becomes per character at the next login or /reload with 0.4.")
    if db.get("legacy"):
        out["sharedProgressWaiting"] = ("Progress saved before it was per character; the first character whose "
                                        "level fits its open guide takes it at login.")
    return out


@mcp.tool()
def wow_storage(character: str | None = None) -> dict:
    """Items and gold across all characters from Syndicator: bags, bank, mail, equipped, per character.
    Bank and mail only appear after visiting them in game."""
    data = (_acct_sv("Syndicator.lua").get("SYNDICATOR_DATA") or {}).get("Characters") or {}

    def items(containers):
        out = {}
        for bag in containers or []:
            for it in bag if isinstance(bag, list) else []:
                if isinstance(it, dict) and it.get("itemID"):
                    name = (it.get("itemLink") or "").split("[")[-1].split("]")[0] or str(it["itemID"])
                    e = out.setdefault(it["itemID"], {"name": name, "itemID": it["itemID"], "quality": it.get("quality"), "count": 0})
                    e["count"] += it.get("itemCount") or 1
        return sorted(out.values(), key=lambda e: e["name"])

    res = {}
    for key, c in data.items():
        if character and not key.lower().startswith(character.lower()):
            continue
        m = c.get("money") or 0
        res[key] = {"gold": f"{m // 10000}g {m // 100 % 100}s {m % 100}c", "class": (c.get("details") or {}).get("className"),
                    "bags": items(c.get("bags")), "bank": items(c.get("bank")), "mail": items([c.get("mail")])}
    return res


if __name__ == "__main__":
    mcp.run()
