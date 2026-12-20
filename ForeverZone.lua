----------------------------------------------------------------------
-- VoidQuest — WoW Forever: every quest in a zone, and where the known ones start
--
-- Data: ForeverQuests.lua (generated from Blizzard's Game Data API, namespace
-- static-forever-us: all ~6,850 real Forever quests with zone, faction, class, race,
-- XP, money and rewards). The API has NO locations, and Forever's map shows no "!" for
-- quests that aren't in your log (GetAvailableQuestLines is empty for its Classic
-- zones, checked 2026-11-05). So a quest's spot comes from VoidQuest's own learning
-- (QuestStarts.lua: where you accepted it, or where you saw it offered) and the
-- bundled ForeverSeed.lua (the same, from the author's characters). Quests without a
-- known spot are still listed, so you can see what a zone has left.
--
-- Window: the guide panel's "Zone" button (Forever only) or `/vq fz`.
-- World map: a "!" for every quest you can still do whose start is known.
-- Loaded everywhere; does nothing outside Forever (VoidQuest.ForeverQuests is nil).
----------------------------------------------------------------------
local _, ns = ...
local VQ = VoidQuest
local F = {}
VQ.Forever = F

local ZONE_MAP = (Enum and Enum.UIMapType and Enum.UIMapType.Zone) or 3
local DUNGEON_MAP = (Enum and Enum.UIMapType and Enum.UIMapType.Dungeon) or 4
local PIN_TEMPLATE = "VoidQuestForeverPinTemplate"
local FLAG_TEXT = { d = "daily", w = "weekly", r = "repeatable", D = "dungeon", R = "raid", E = "elite", P = "PvP" }

local function safe(fn, ...) if not fn then return nil end local ok, a, b, c = pcall(fn, ...) if ok then return a, b, c end end
local function Secret(v) return issecretvalue and issecretvalue(v) end

function F:Active() return VQ.ForeverQuests ~= nil end

----------------------------------------------------------------------
-- Data
----------------------------------------------------------------------
-- One quest as a table. Raw rows are positional (see ForeverQuests.lua's header).
function F:Info(id)
    local r = VQ.ForeverQuests and VQ.ForeverQuests[id]
    if not r then return nil end
    local names = VQ.ForeverNames or {}
    return {
        id = id, title = r[1], zone = names[r[2]], faction = r[3], xp = r[4], money = r[5],
        flags = r[6], classes = r[7], races = r[8], group = names[r[9]], rewards = r[10],
        rewardIDs = r[11], reps = r[12] or "", spell = r[13] or 0, needRep = r[14] or "",
    }
end

----------------------------------------------------------------------
-- Rewards: which items you choose from and which you get anyway
----------------------------------------------------------------------
-- Field 10 forms: "A" · "A, B" (you get both) · "choose: A / B" · "A, B; choose: C / D" ·
-- "unsplit: A / B / C" (filled from VoidDB: the items, NOT which are a choice; guessing put
-- Vorrel's Boots in Vorrel's Revenge's choice, it's given on top). Names follow field 11's IDs.
-- What the game says wins: a quest in your log, else the split saved when a quest giver showed
-- the quest (VoidQuestDB.rewardSplit, "g:1,2|c:3,4"), else the data.

-- data text + IDs -> { given = {ids}, choice = {ids}, known = bool, names = {[id] = name} }
function F:ParseRewards(text, idText)
    local ids = {}
    for tok in (idText or ""):gmatch("%d+") do ids[#ids + 1] = tonumber(tok) end
    text = type(text) == "string" and text or ""
    local names, given, choice, known = {}, {}, {}, true
    local list, nGiven = {}, nil
    local u = text:match("^unsplit:%s*(.*)$")
    if u then
        known = false
        for n in (u .. " / "):gmatch("(.-) / ") do if n ~= "" then list[#list + 1] = n end end
    else
        local g, c = text:match("^(.-);?%s*choose:%s*(.*)$")
        if not g then g, c = text, "" end
        for n in (g .. ", "):gmatch("(.-), ") do if n ~= "" then list[#list + 1] = n end end
        nGiven = #list
        for n in (c .. " / "):gmatch("(.-) / ") do if n ~= "" then list[#list + 1] = n end end
    end
    local paired = #list == #ids
    for i, id in ipairs(ids) do
        if paired then names[id] = list[i] end
        if known and nGiven and i > nGiven then choice[#choice + 1] = id else given[#given + 1] = id end
    end
    if not known then given = ids end
    return { given = given, choice = choice, known = known and #ids > 0, names = names, list = list }
end

-- pcall that keeps every return (safe() keeps 3; the itemID is the 6th)
local function call(fn, ...)
    if not fn then return nil end
    local t = { pcall(fn, ...) }
    if t[1] then return unpack(t, 2, 9) end
end
-- Get*Info returns name, texture, count, quality, usable, itemID
local function idFrom(...)
    local id = select(6, ...)
    return type(id) == "number" and id > 0 and id or nil
end
local function idFromLink(link) return type(link) == "string" and tonumber(link:match("item:(%d+)")) or nil end

-- the split the game shows: "log" = this quest in your log, "giver" = the quest giver's window
local function readSplit(where, qid)
    local given, choice = {}, {}
    local function add(list, info, link)
        local id = idFrom(info()) or idFromLink(link())
        if not id then return false end
        list[#list + 1] = id
        return true
    end
    if where == "log" then
        for i = 1, safe(GetNumQuestLogRewards, qid) or 0 do
            if not add(given, function() return call(GetQuestLogRewardInfo, i, qid) end,
                function() return call(GetQuestLogItemLink, "reward", i, qid) end) then return nil end
        end
        for i = 1, safe(GetNumQuestLogChoices, qid) or 0 do
            if not add(choice, function() return call(GetQuestLogChoiceInfo, i, qid) end,
                function() return call(GetQuestLogItemLink, "choice", i, qid) end) then return nil end
        end
    else
        for i = 1, safe(GetNumQuestRewards) or 0 do
            if not add(given, function() return call(GetQuestItemInfo, "reward", i) end,
                function() return call(GetQuestItemLink, "reward", i) end) then return nil end
        end
        for i = 1, safe(GetNumQuestChoices) or 0 do
            if not add(choice, function() return call(GetQuestItemInfo, "choice", i) end,
                function() return call(GetQuestItemLink, "choice", i) end) then return nil end
        end
    end
    if #given + #choice == 0 then return nil end   -- not loaded yet, or no items: keep what we had
    -- a single "choice" is handed to you (the game picks it)
    if #choice == 1 then given[#given + 1] = choice[1]; choice = {} end
    return given, choice
end

local function save(qid, given, choice)
    if not (qid and given) or type(VoidQuestDB) ~= "table" then return end
    VoidQuestDB.rewardSplit = VoidQuestDB.rewardSplit or {}
    VoidQuestDB.rewardSplit[qid] = "g:" .. table.concat(given, ",") .. "|c:" .. table.concat(choice, ",")
end

local function learned(qid)
    local s = type(VoidQuestDB) == "table" and VoidQuestDB.rewardSplit and VoidQuestDB.rewardSplit[qid]
    if type(s) ~= "string" then return nil end
    local g, c = s:match("^g:([%d,]*)|c:([%d,]*)$")
    if not g then return nil end
    local given, choice = {}, {}
    for t in g:gmatch("%d+") do given[#given + 1] = tonumber(t) end
    for t in c:gmatch("%d+") do choice[#choice + 1] = tonumber(t) end
    return given, choice
end

-- the best split known for a quest: { given, choice, known, names, source = "log"/"giver"/"data" }
function F:RewardSplit(qid)
    local r = VQ.ForeverQuests and VQ.ForeverQuests[qid]
    local data = self:ParseRewards(r and r[10], r and r[11])
    local given, choice, source
    if safe(C_QuestLog.GetLogIndexForQuestID, qid) then
        given, choice = readSplit("log", qid)
        if given then save(qid, given, choice); source = "log" end
    end
    if not given then
        given, choice = learned(qid)
        if given then source = "giver" end
    end
    if not given then data.source = "data"; return data end
    return { given = given, choice = choice, known = true, names = data.names, source = source }
end

-- "Sword of Omen" · "A, B" · "pick one: A / B" · "A, and pick one: B / C" ·
-- "A / B / C (not known yet which are a choice)"; nil when the quest gives no items
function F:RewardText(qid)
    local s = self:RewardSplit(qid)
    local function name(id) return s.names[id] or safe(C_Item.GetItemNameByID, id) or ("item " .. id) end
    local function join(list, sep)
        local t = {}
        for _, id in ipairs(list) do t[#t + 1] = name(id) end
        return table.concat(t, sep)
    end
    if #s.given + #s.choice == 0 then return nil end
    if not s.known then
        -- one name left = the others are unknown items, so it may be one choice of several
        if #s.given == 1 then return name(s.given[1]) .. " (and rewards not known yet)" end
        return join(s.given, " / ") .. " (not known yet which are a choice)"
    end
    if #s.choice == 0 then return join(s.given, ", ") end
    if #s.given == 0 then return "pick one: " .. join(s.choice, " / ") end
    return join(s.given, ", ") .. ", and pick one: " .. join(s.choice, " / ")
end

-- true = you pick one of several, false = you don't, nil = not known
function F:RewardPickOne(qid)
    local s = self:RewardSplit(qid)
    if not s.known then return nil end
    return #s.choice > 1
end

-- learn the split whenever a quest giver shows a quest's rewards (offer or turn-in)
do
    local ev = CreateFrame("Frame")
    ev:RegisterEvent("QUEST_DETAIL")
    ev:RegisterEvent("QUEST_COMPLETE")
    ev:SetScript("OnEvent", function()
        if not F:Active() then return end
        local qid = safe(GetQuestID)
        if not (qid and qid > 0) then return end
        local given, choice = readSplit("giver", qid)
        if given then save(qid, given, choice) end
    end)
end

local me   -- player faction letter, class token, race name
local function Me()
    if me then return me end
    local fac = UnitFactionGroup("player")
    local _, cls = UnitClass("player")
    local race = UnitRace("player")
    me = { fac = (fac == "Alliance" and "A") or (fac == "Horde" and "H") or "", cls = cls or "", race = race or "" }
    return me
end

-- Plain-text list contains (comma separated, no patterns).
local function inList(list, v)
    if list == "" then return true end
    for item in list:gmatch("[^,]+") do if item == v then return true end end
    return false
end

-- Can this character ever do it? (faction, class, race; level is not in the data)
-- quest ID of a data row (built once): the faction table is keyed by ID, the callers pass rows
local idOfRow
local function IdOf(r)
    if not idOfRow then
        idOfRow = {}
        for id, row in pairs(VQ.ForeverQuests or {}) do idOfRow[row] = id end
    end
    return idOfRow[r]
end

function F:Eligible(r)
    local m = Me()
    -- Blizzard leaves the faction blank on most Forever quests (the user, 2026-11-10, Horde: "i am seeing
    -- quests for ironforge"); VoidDB's races fill it in (ForeverFaction.lua), and "X" = hidden
    -- developer quests, for no one
    local fac = r[3]
    if fac == "" and VQ.ForeverFaction then
        local id = IdOf(r)
        local known = id and VQ.ForeverFaction[id]
        if known == "X" then return false end
        fac = known or ""
    elseif VQ.ForeverFaction then
        local id = IdOf(r)
        if id and VQ.ForeverFaction[id] == "X" then return false end
    end
    if fac ~= "" and m.fac ~= "" and fac ~= m.fac then return false end
    if not inList(r[7], m.cls) then return false end
    if not inList(r[8], m.race) then return false end
    -- not for this character at all (another class or race, closed off): F:Rule
    local id = IdOf(r)
    if id and self:Rule(id) == "never" then return false end
    return true
end

-- done / log / open
function F:Status(id)
    if safe(C_QuestLog.IsQuestFlaggedCompleted, id) then return "done" end
    if safe(C_QuestLog.GetLogIndexForQuestID, id) then return "log" end
    return "open"
end

-- Quest level: loads async (RequestLoadQuestByID -> QUEST_DATA_LOAD_RESULT). 0 = unknown.
local levels, asked = {}, {}
function F:Level(id)
    if levels[id] then return levels[id] end
    -- the quest data's level first: the game hands back YOUR level for a quest it hasn't loaded, and that went into
    -- VoidQuestDB.qlv (867 quests at 60; Disrupt the Attacks, level 12, at 17: the user 2026-11-26)
    local rr = VQ.ForeverRules and VQ.ForeverRules[id]
    if rr and rr.lv then levels[id] = rr.lv; return rr.lv end
    -- kept across sessions (the Quest Book asks for thousands; a quest's level doesn't change)
    local saved = VoidQuestDB and VoidQuestDB.qlv and VoidQuestDB.qlv[id]
    if saved then levels[id] = saved; return saved end
    local lv = safe(C_QuestLog.GetQuestDifficultyLevel, id)
    if lv and not Secret(lv) and lv > 0 then
        levels[id] = lv
        if VoidQuestDB then VoidQuestDB.qlv = VoidQuestDB.qlv or {}; VoidQuestDB.qlv[id] = lv end
        return lv
    end
    if not asked[id] and C_QuestLog.RequestLoadQuestByID then
        asked[id] = GetTime()
        safe(C_QuestLog.RequestLoadQuestByID, id)
    end
    return 0
end

-- Is the level in, so the "too high" check is real? A map "!" waits for it (the user, 2026-11-10:
-- on a fresh install "a lot of quests that went away after a few sec": every level was still
-- unknown, so every quest showed until the levels came in and the too-high ones dropped). A quest
-- the server never answers for shows after LEVEL_WAIT anyway, rather than never.
local LEVEL_WAIT = 8
function F:LevelSettled(id)
    if self:Level(id) > 0 then return true end
    local t = asked[id]
    return type(t) == "number" and GetTime() - t > LEVEL_WAIT
end

-- The level if it's known already (cache, saved, or the client has it), WITHOUT asking the server:
-- the Quest Book classifies 7,000 quests at once and asks for missing levels a few at a time.
function F:KnownLevel(id)
    if levels[id] then return levels[id] end
    local rr = VQ.ForeverRules and VQ.ForeverRules[id]
    if rr and rr.lv then levels[id] = rr.lv; return rr.lv end   -- (see F:Level)
    local saved = VoidQuestDB and VoidQuestDB.qlv and VoidQuestDB.qlv[id]
    if saved then levels[id] = saved; return saved end
    local lv = safe(C_QuestLog.GetQuestDifficultyLevel, id)
    if lv and not Secret(lv) and lv > 0 then
        levels[id] = lv
        if VoidQuestDB then VoidQuestDB.qlv = VoidQuestDB.qlv or {}; VoidQuestDB.qlv[id] = lv end
        return lv
    end
    return 0
end

-- Can you take it NOW? The game has no API for a quest's required level, so it's learned:
--   blocked: the last time you talked to its giver it wasn't offered to you (too low a
--            level, or an earlier quest first). Per character; back to "maybe" when you
--            level past it, and checked again the next time you talk to them.
--   red:     its level is 5+ above yours (the game colours it red: too hard anyway).
-- Returns available, reason ("" when available).
local RED = 5

-- Grey (low-level) quests: Blizzard hides their "!" unless Low-Level Quests is on (map
-- Filter, or minimap tracking), and so do we, for the map pins and the guide's pick-up
-- step (the user, 2026-11-07: Derek Swiftdigger had a pin but no "!" in the world).
local function lowLevelHidden(id)
    if C_Minimap and C_Minimap.IsTrackingHiddenQuests and safe(C_Minimap.IsTrackingHiddenQuests) then return false end
    local t = safe(C_QuestLog.IsQuestTrivial, id)
    if t == nil or Secret(t) then return false end
    return t and true or false
end

----------------------------------------------------------------------
-- What a quest needs before its giver offers it (ForeverRules.lua, from VoidDB:
-- tools/cmd/vq-rules). The user, 2026-11-11: a "!" for the third "The Swarm Grows" at a
-- giver who only offers it after the first two; "we need to fix anything like this through
-- all the quests". F:Rule(id) -> kind, reason:
--   "never": not for this character (another class or race, past its max level, closed by a
--            quest you did, a lead-in whose quest you already have): no "!", not listed
--   "later": not yet (level, an earlier quest, profession skill, reputation, a holiday)
--   nil:     nothing in the way
----------------------------------------------------------------------
local function bitSet(mask, id)
    if not (mask and id and id > 0) then return true end
    return math.floor(mask / 2 ^ (id - 1)) % 2 == 1
end
-- A quest this character could ever take (faction, class, race), for picking which of a quest's
-- "any one of" earlier quests to point at: Wasteland (1124) takes the Horde "Rabine Saturna" (1123)
-- or the Alliance one (6762), and the Horde one was named to Alliance players too (the user, 2026-11-24).
local function forMe(q)
    local r = VQ.ForeverQuests and VQ.ForeverQuests[q]
    if not r then return false end
    local m = Me()
    local fac = r[3]
    if fac == "" and VQ.ForeverFaction then fac = VQ.ForeverFaction[q] or "" end
    if fac == "X" or (fac ~= "" and m.fac ~= "" and fac ~= m.fac) then return false end
    if not inList(r[7] or "", m.cls) or not inList(r[8] or "", m.race) then return false end
    local rr = VQ.ForeverRules and VQ.ForeverRules[q]
    if rr then
        local _, _, cls = UnitClass("player")
        local _, _, race = UnitRace("player")
        if rr.c and not bitSet(rr.c, cls) then return false end
        if rr.r and not bitSet(rr.r, race) then return false end
    end
    return true
end
F.ForMe = function(_, q) return forMe(q) end   -- (FastLevel's quests off the route: never the other faction's)
-- F.assumeDone: quests the route planner will have you turn in first (RoutePlan.lua asks "could
-- I take this once those are done?" for follow-ups; nil the rest of the time)
local function doneQ(q) return (F.assumeDone and F.assumeDone[q]) or safe(C_QuestLog.IsQuestFlaggedCompleted, q) == true end
local function inLogQ(q) return safe(C_QuestLog.GetLogIndexForQuestID, q) ~= nil end
local function titleQ(q)
    local t = C_QuestLog.GetTitleForQuestID and safe(C_QuestLog.GetTitleForQuestID, q)
    if (not t or t == "") and VQ.ForeverQuests and VQ.ForeverQuests[q] then t = VQ.ForeverQuests[q][1] end
    return t and ("\"" .. t .. "\"") or "an earlier quest"
end
-- "any one of" earlier quests (rr.py) still to do: the one in your log, else the first one for your
-- faction / class / race; nil when one of them is done (or there are none)
local function pickAny(rr)
    if not (rr and rr.py) then return nil end
    for _, q in ipairs(rr.py) do if doneQ(q) then return nil end end
    for _, q in ipairs(rr.py) do if inLogQ(q) then return q end end
    for _, q in ipairs(rr.py) do if forMe(q) then return q end end
    return rr.py[1]
end
-- the first step still to do back down a chain (1147 -> 1146 -> 1145)
local function undonePrev(rr)
    if not rr then return nil end
    for _, q in ipairs(rr.pa or {}) do if not doneQ(q) then return q end end
    return pickAny(rr)
end
-- the first quest still to do down a chain of earlier quests (1147 -> 1146 -> 1145)
-- The whole way down: the Demon Hide Sack's line is 22 quests, and a stop after 10 named one in the middle
-- (the user, 2026-12-19). A quest in your log is where you are, whatever comes before it.
local function firstStep(q)
    local seen = { [q] = true }
    while not inLogQ(q) do
        local p = undonePrev(VQ.ForeverRules and VQ.ForeverRules[q])
        if not p or seen[p] then break end
        seen[p] = true
        q = p
    end
    return q
end
F.FirstStep = function(_, q) return firstStep(q) end
-- where a quest starts, in words: "from Rabine Saturna in Moonglade" (nil when nothing is known)
local function fromText(q)
    local s = VQ.Starts and VQ.Starts:Get(q)
    local zone = s and s.m and safe(C_Map.GetMapInfo, s.m)
    local giver = VQ.Starts and VQ.Starts.Giver and VQ.Starts:Giver(q)
    local where = {}
    if giver then where[#where + 1] = "from " .. giver end
    if zone and zone.name then where[#where + 1] = "in " .. zone.name end
    return #where > 0 and table.concat(where, " ") or nil
end
F.FromText = function(_, q) return fromText(q) end
local function needsText(q)
    q = firstStep(q)
    if inLogQ(q) then return ("Finish and turn in %s first (it's in your log)"):format(titleQ(q)) end
    local from = fromText(q)
    return ("Needs %s %sfirst"):format(titleQ(q), from and (from .. " ") or "")
end

-- The earlier quests still to do before this one, first one first, as tooltip lines (nil when none):
--   1. "The New Frontier" from Bluff Runner Windstrider in Thunder Bluff (or: Warcaller Gorlach in Orgrimmar)
--   2. "Rabine Saturna" from Arch Druid Hamuul Runetotem in Thunder Bluff
-- The user, 2026-11-24: Wasteland in the Quest Book told neither what comes before it nor where it starts.
-- Every quest it needs counts: all of rr.pa (Codex 11-24: following only the first one left the others
-- out) and one of rr.py; each step's own earlier quests come before it. At most MAX_STEPS lines;
-- all the steps are counted (the Demon Hide Sack's line is 22 quests), up to ALL_STEPS.
local MAX_STEPS, ALL_STEPS = 12, 60
function F:ChainSteps(id)
    local steps, seen = {}, { [id] = true }
    local function walk(q, depth)
        if depth > 40 or #steps >= ALL_STEPS or inLogQ(q) then return end   -- in your log: its own are done
        local rr = VQ.ForeverRules and VQ.ForeverRules[q]
        if not rr then return end
        local need = {}
        for _, p in ipairs(rr.pa or {}) do if not doneQ(p) then need[#need + 1] = { q = p } end end
        local any = pickAny(rr)
        if any then need[#need + 1] = { q = any, py = rr.py } end
        for _, s in ipairs(need) do
            if not seen[s.q] and #steps < ALL_STEPS then
                seen[s.q] = true
                walk(s.q, depth + 1)
                -- the same step from other givers ("any one of" alternatives for this character)
                s.alts = {}
                for _, o in ipairs(s.py or {}) do
                    if o ~= s.q and forMe(o) and not doneQ(o) then
                        local f = fromText(o)
                        if f then s.alts[#s.alts + 1] = (f:gsub("^from ", "")) end
                    end
                end
                steps[#steps + 1] = s
            end
        end
    end
    walk(id, 0)
    if #steps == 0 then return nil end
    local out = {}
    for i, s in ipairs(steps) do
        local tail
        if inLogQ(s.q) then tail = "(in your log)"
        else
            tail = fromText(s.q) or "(start not known yet)"
            if #s.alts > 0 then tail = tail .. " (or: " .. table.concat(s.alts, ", ") .. ")" end
        end
        out[#out + 1] = ("%d. %s %s"):format(i, titleQ(s.q), tail)
        if i == MAX_STEPS and #steps > MAX_STEPS then
            out[#out + 1] = ("...and %d more after those"):format(#steps - MAX_STEPS)
            break
        end
    end
    local ids = {}
    for i, s in ipairs(steps) do ids[i] = s.q end
    return out, ids   -- 2nd: EVERY quest ID in order (can be more than the lines shown: the count on the book row)
end
local SKILL = { [129] = "First Aid", [164] = "Blacksmithing", [165] = "Leatherworking", [171] = "Alchemy",
    [182] = "Herbalism", [185] = "Cooking", [186] = "Mining", [197] = "Tailoring", [202] = "Engineering",
    [333] = "Enchanting", [356] = "Fishing", [393] = "Skinning", [755] = "Jewelcrafting", [773] = "Inscription" }
local function mySkill(line)
    if not (GetProfessions and GetProfessionInfo) then return nil end
    local raw = { pcall(GetProfessions) }   -- up to 6 (Cooking, Fishing, First Aid last): not safe(), which keeps 3
    if not raw[1] then return nil end
    table.remove(raw, 1)
    for i = 1, 6 do
        local idx = raw[i]
        if idx then
            local ok, _, _, rank, _, _, _, l = pcall(GetProfessionInfo, idx)
            if ok and l == line then return rank or 0 end
        end
    end
    return 0   -- not learned
end
local STANDING = { "Hated", "Hostile", "Unfriendly", "Neutral", "Friendly", "Honored", "Revered", "Exalted" }
local function standingOfRaw(v)
    if v >= 42000 then return 8 elseif v >= 21000 then return 7 elseif v >= 9000 then return 6
    elseif v >= 3000 then return 5 elseif v >= 0 then return 4 elseif v >= -3000 then return 3
    elseif v >= -6000 then return 2 end
    return 1
end
-- standing tier (1-8), the faction's name, and raw reputation points when the game gives them
-- (Codex 11-11: tiers alone let 3000 rep pass a 5000 requirement, both Friendly)
local function myStanding(fid)
    local d = C_Reputation and C_Reputation.GetFactionDataByID and safe(C_Reputation.GetFactionDataByID, fid)
    local r = d and d.reaction
    if type(r) == "number" and not Secret(r) then
        local raw = d.currentStanding
        if type(raw) ~= "number" or Secret(raw) then raw = nil end
        return r, d.name, raw
    end
end

-- a holiday on the calendar today (Darkmoon Faire, Lunar Festival, ...). Unknown (no calendar data)
-- counts as yes: a holiday quest is only held back when the calendar says nothing is on (Codex 11-11)
local holidayAt, holidayOn = 0, true
local function holidayToday()
    if GetTime() - holidayAt < 60 then return holidayOn end
    holidayAt = GetTime()
    local t = C_DateAndTime and C_DateAndTime.GetCurrentCalendarTime and safe(C_DateAndTime.GetCurrentCalendarTime)
    local n = t and C_Calendar and C_Calendar.GetNumDayEvents and safe(C_Calendar.GetNumDayEvents, 0, t.monthDay)
    if type(n) ~= "number" or n == 0 then holidayOn = true; return true end
    holidayOn = false
    for i = 1, n do
        local e = safe(C_Calendar.GetDayEvent, 0, t.monthDay, i)
        -- an event we can't read is unknown: don't hold holiday quests back (Codex 11-11)
        if not e or e.calendarType == "HOLIDAY" then holidayOn = true; break end
    end
    return holidayOn
end

function F:Rule(id)
    local rr = VQ.ForeverRules and VQ.ForeverRules[id]
    if not rr then return nil end
    local _, _, cls = UnitClass("player")
    local _, _, race = UnitRace("player")
    if rr.c and not bitSet(rr.c, cls) then return "never", "For another class" end
    if rr.r and not bitSet(rr.r, race) then return "never", "For other races" end
    local lvl = UnitLevel("player") or 0
    if rr.xl and lvl > rr.xl then return "never", ("Only up to level %d"):format(rr.xl) end
    if rr.db and doneQ(rr.db) then return "never", "Closed: you did " .. titleQ(rr.db) end
    for _, q in ipairs(rr.ex or {}) do
        if doneQ(q) or inLogQ(q) then return "never", "Can't do both: you did or took " .. titleQ(q) end
    end
    if rr.bf and (doneQ(rr.bf) or inLogQ(rr.bf)) then
        return "never", "A lead-in for " .. titleQ(rr.bf) .. ", which you already have"
    end
    if rr.rx then
        local mine, _, raw = myStanding(rr.rx[1])
        local past = (raw and raw > rr.rx[2]) or (not raw and mine and mine > standingOfRaw(rr.rx[2]))
        if past then return "never", "Your reputation is past what it allows" end
    end
    if rr.hol and not holidayToday() then return "later", "A holiday quest: only while its holiday is on" end
    -- level AND an earlier quest: say both (the level alone hid Wasteland's earlier quests, 2026-11-24);
    -- no 3rd value while the level is short, so no grey "go here first" pin for a quest years away
    if rr.ml and lvl < rr.ml then
        local why = ("Needs level %d"):format(rr.ml)
        if undonePrev(rr) then
            local n = needsText(id):gsub("^Needs ", "", 1):gsub("^Finish", "finish", 1)
            why = why .. ", and " .. n
        end
        return "later", why
    end
    if undonePrev(rr) then return "later", needsText(id), firstStep(id) end   -- 3rd: where to go first
    if rr.sk then
        local have = mySkill(rr.sk[1])
        if have and have < rr.sk[2] then
            return "later", ("Needs %s %d"):format(SKILL[rr.sk[1]] or "a profession", rr.sk[2])
        end
    end
    if rr.rp then
        local mine, name, raw = myStanding(rr.rp[1])
        local need = standingOfRaw(rr.rp[2])
        if (raw and raw < rr.rp[2]) or (not raw and mine and mine < need) then return "later", ("Needs %s with %s"):format(STANDING[need] or "more", name or "a faction") end
    end
    if rr.sp and IsPlayerSpell then
        local known = safe(IsPlayerSpell, math.abs(rr.sp))
        if rr.sp > 0 and known == false then return "later", "Needs a spell you haven't learned yet" end
        if rr.sp < 0 and known == true then return "never", "Not for characters who know that spell" end
    end
    return nil
end

-- An escort's giver walks off with whoever took it and is gone for everyone until that escort
-- ends (the user, 2026-11-11, at Free at Last: "there is no npc here to get it").
-- EscortWatch adds quests players proved are escorts, and how long they waited at the giver.
function F:EscortNote(id)
    local W = VQ.EscortWatch
    local isEscort = (VQ.ForeverEscort and VQ.ForeverEscort[id]) or (W and W:IsEscort(id))
    if not isEscort then return nil end
    local giver = VQ.Starts and VQ.Starts.Giver and VQ.Starts:Giver(id)
    local wait = W and W:Wait(id)
    local back = (wait and wait > 0) and ("Players waited about %d%s minutes."):format(wait, wait >= 15 and "+" or "")
        or "Back in a few minutes."
    return ("Escort quest: if %s isn't here, another player is on the escort. %s"):format(giver or "the giver", back)
end

-- Items a quest needs that ANOTHER quest gives as its reward (the user, 2026-11-12, Catch of the
-- Day: "Talk to Jinar'Zillen ... bring 2 Bloodbelly Fish", and Jinar'Zillen only offers "Fish in a
-- Bucket", which looks like a low-level side quest but is how you get the fish).
-- Reward names come from ForeverQuests (field 10: "A", "A, B" or "choose: A / B").
local rewardIndex   -- lower-case item name -> { quest ids that reward it }
local function RewardIndex()
    if rewardIndex then return rewardIndex end
    rewardIndex = {}
    for id, r in pairs(VQ.ForeverQuests or {}) do
        for _, name in ipairs(F:ParseRewards(r[10], r[11]).list) do
            if name ~= "" then
                local k = name:lower()
                local t = rewardIndex[k]
                if not t then t = {}; rewardIndex[k] = t end
                t[#t + 1] = id
            end
        end
    end
    return rewardIndex
end

-- An objective's item name: "Bloodbelly Fish: 0/2" or "0/2 Bloodbelly Fish".
local function objectiveItem(o)
    if type(o) ~= "table" or o.finished or type(o.text) ~= "string" then return nil end
    if issecretvalue and issecretvalue(o.text) then return nil end
    if o.type and o.type ~= "item" then return nil end
    local n = o.text:match("^(.-):%s*%d+%s*/%s*%d+") or o.text:match("^%d+%s*/%s*%d+%s+(.+)$")
    return n and n ~= "" and n or nil
end

-- -> { { item, src, title, giver, spot }, ... } for the unfinished item objectives of a quest in
-- your log that another quest hands out. The source quest whose giver the quest's own text names
-- wins (Catch of the Day names Jinar'Zillen), then one in the same zone. Done ones that can't be
-- repeated are skipped.
function F:ItemSources(qid)
    if not (qid and VQ.ForeverQuests) then return nil end
    local objs = safe(C_QuestLog.GetQuestObjectives, qid)
    if type(objs) ~= "table" or #objs == 0 then return nil end
    local idx, out = RewardIndex(), nil
    local own = VQ.ForeverQuests[qid]
    local text = ""
    local li = safe(C_QuestLog.GetLogIndexForQuestID, qid)
    if li and GetQuestLogQuestText then
        local ok, story, todo = pcall(GetQuestLogQuestText, li)
        if ok then text = ((type(todo) == "string" and todo or "") .. " " .. (type(story) == "string" and story or "")) end
        if issecretvalue and issecretvalue(text) then text = "" end
    end
    for _, o in ipairs(objs) do
        local item = objectiveItem(o)
        local list = item and idx[item:lower()]
        if list then
            local best, bestScore
            for _, src in ipairs(list) do
                local r = VQ.ForeverQuests[src]
                local repeatable = r and type(r[6]) == "string" and r[6]:find("[rdw]") ~= nil
                if src ~= qid and r and (repeatable or self:Status(src) ~= "done") then
                    local giver = VQ.Starts and VQ.Starts:Giver(src)
                    local named = giver and text:find(giver, 1, true) ~= nil
                    local sameZone = own and r[2] == own[2]
                    -- only a real hand-off: the quest names its giver, or it's a no-XP quest in the same
                    -- zone (Fish in a Bucket). Plain rewards (Catch of the Day itself gives Mithril Ore)
                    -- mustn't send someone who needs ore off to a quest.
                    if named or (sameZone and (tonumber(r[4]) or 0) == 0) then
                        local score = (named and 4 or 0) + (sameZone and 2 or 0) + (self:Spot(src) and 1 or 0)
                        if not bestScore or score > bestScore then best, bestScore = src, score end
                    end
                end
            end
            if best then
                -- what the source quest asks for in turn (the user, 2026-11-12: Fish in a Bucket wants 5
                -- Shellfish, from Shellfish Traps by Shadowprey or the Auction House)
                local asks
                for _, m in ipairs(VQ.ForeverMobs and VQ.ForeverMobs[best] or {}) do
                    if m[1] == "d" and (m[3] or 0) ~= 0 then
                        local iname = C_Item and C_Item.GetItemNameByID and safe(C_Item.GetItemNameByID, m[3])
                        local from = VQ.ForeverMobNames and VQ.ForeverMobNames[m[2]]
                        if iname and not (asks and asks:find(iname, 1, true)) then
                            asks = (asks and (asks .. ", ") or "") .. iname .. (from and (" from a " .. from) or "")
                        end
                    end
                end
                out = out or {}
                out[#out + 1] = { item = item, src = best, title = VQ.ForeverQuests[best][1],
                    giver = VQ.Starts and VQ.Starts:Giver(best), spot = self:Spot(best), asks = asks }
            end
        end
    end
    return out
end

-- "Bloodbelly Fish: take 'Fish in a Bucket' from Jinar'Zillen (it gives them)." or nil
function F:ItemSourceNote(qid)
    local list = self:ItemSources(qid)
    if not list then return nil end
    local parts = {}
    for _, s in ipairs(list) do
        parts[#parts + 1] = ("%s: take '%s'%s, it gives them%s."):format(s.item, s.title or "?",
            s.giver and (" from " .. s.giver) or "",
            s.asks and (" (it asks for " .. s.asks .. ", or buy them)") or "")
    end
    return table.concat(parts, " ")
end

function F:Available(id)
    if lowLevelHidden(id) then
        return false, "Low level: Blizzard hides these (map Filter > Low-Level Quests shows them)"
    end
    local lvl = UnitLevel("player") or 0
    local b = not self.assumeDone and VoidQuestCharDB and VoidQuestCharDB.blocked and VoidQuestCharDB.blocked[id]
    if b and lvl <= b then return false, "Not offered to you yet (level or an earlier quest first)" end
    -- a known earlier quest you haven't turned in: no "!" yet, and say which one
    -- what VoidDB says the quest needs (F:Rule); only quests it has nothing on fall back to
    -- the earlier quest of a known chain link
    local kind, why, first = self:Rule(id)
    if kind then return false, why, first end
    local prev = not (VQ.ForeverRules and VQ.ForeverRules[id]) and VQ.Chains and VQ.Chains.Earlier and VQ.Chains:Earlier(id)
    if prev then
        -- back to the first step still to do (1147 -> 1146 -> 1145: Korran, not Belgrom)
        for _ = 1, 10 do
            local p = VQ.Chains:Earlier(prev)
            if not p or p == id then break end
            prev = p
        end
        local t = (C_QuestLog.GetTitleForQuestID and safe(C_QuestLog.GetTitleForQuestID, prev)) or (VQ.ForeverQuests and VQ.ForeverQuests[prev] and VQ.ForeverQuests[prev][1])
        local s = VQ.Starts and VQ.Starts:Get(prev)
        local zone = s and s.m and C_Map.GetMapInfo(s.m)
        local where = {}
        local giver = VQ.Starts and VQ.Starts.Giver and VQ.Starts:Giver(prev)
        if giver then where[#where + 1] = "from " .. giver end
        if zone and zone.name then where[#where + 1] = "in " .. zone.name end
        return false, ("Needs %s %sfirst"):format(t and ("\"" .. t .. "\"") or "an earlier quest",
            #where > 0 and (table.concat(where, " ") .. " ") or ""), prev   -- 3rd: the grey pin's first step (Codex 11-11)
    end
    local ql = self:Level(id)
    if ql > 0 and ql >= lvl + RED then return false, ("Level %d: too high for you yet"):format(ql) end
    return true, ""
end

-- Where it starts: learned (this install) or seeded. { m, x, y, how } or nil.
function F:Spot(id)
    local s = VQ.Starts and VQ.Starts:Get(id)
    if s and s.m and s.x and s.y and s.m > 0 and s.x > 0 and s.y > 0 then return s end
end

-- byZone[name] = { ids } (built once)
local byZone
local function Index()
    if byZone then return byZone end
    byZone = {}
    local names = VQ.ForeverNames or {}
    for id, r in pairs(VQ.ForeverQuests or {}) do
        local z = names[r[2]] or names[r[9]] or "Other"
        local t = byZone[z]
        if not t then t = {}; byZone[z] = t end
        t[#t + 1] = id
    end
    return byZone
end

-- The zone the player is in, as the API names it: walk up from micro maps / floors to
-- the Zone (or the Dungeon, inside one).
function F:PlayerZone()
    local m = safe(C_Map.GetBestMapForUnit, "player")
    for _ = 1, 6 do
        local mi = m and safe(C_Map.GetMapInfo, m)
        if not mi then return nil end
        if mi.mapType == ZONE_MAP or mi.mapType == DUNGEON_MAP then return mi.name, m end
        if not mi.parentMapID or mi.parentMapID == 0 then return mi.name, m end
        m = mi.parentMapID
    end
end

-- In the Min / Mid / Max tier (Chains.lua grades; Max = everything).
function F:InScope(id)
    local C = VQ.Chains
    return not C or C:InScope(id)
end

-- Eligible quests of a zone, sorted: in log, open (known spot, then level), open but not
-- for you yet ("later"), then done. e.scope: open and in the Min / Mid / Max tier (what
-- the guide picks and the map pins); e.important: starred in the zone window.
local ORDER = { log = 1, open = 2, later = 3, done = 4 }
function F:ZoneList(zone)
    local out = {}
    local C = VQ.Chains
    for _, id in ipairs(Index()[zone] or {}) do
        local r = VQ.ForeverQuests[id]
        if self:Eligible(r) then
            local st = self:Status(id)
            if st == "open" and not self:Available(id) then st = "later" end
            local live = st == "open" or st == "log"
            out[#out + 1] = { id = id, title = r[1], flags = r[6], status = st,
                spot = self:Spot(id), level = self:Level(id),
                scope = st == "open" and self:InScope(id),
                important = live and C and C:Important(id) or false }
        end
    end
    table.sort(out, function(a, b)
        if a.status ~= b.status then return ORDER[a.status] < ORDER[b.status] end
        if (a.spot ~= nil) ~= (b.spot ~= nil) then return a.spot ~= nil end
        if a.level ~= b.level then
            if a.level == 0 or b.level == 0 then return a.level > b.level end
            return a.level < b.level
        end
        return a.title < b.title
    end)
    return out
end

-- The quest book (the user, 2026-11-10: "i dont see an achievements panel like retail to check if i have
-- completed a quest ... i had to look online for other bag quests i can do at 31"): every zone at once,
-- matched by quest title, zone or reward name; bags = quests that reward a bag (ForeverBags.lua, slot
-- counts from Blizzard's item table). Levels are asked for only once the list is short, so typing one
-- letter doesn't request 7,000 quests from the server.
local LEVEL_ASK_MAX = 300
function F:BagOf(r)
    local B = VQ.ForeverBags
    if not (B and r[11] and r[11] ~= "") then return nil end
    local best, bestID
    for tok in r[11]:gmatch("%d+") do
        local b = B[tonumber(tok)]
        if b and (not best or (b[2] == 0 and best[2] ~= 0) or (b[2] == best[2] and b[1] > best[1])) then
            best, bestID = b, tonumber(tok)
        end
    end
    return best, bestID   -- { slots, family }, itemID; normal bags preferred over quivers / pouches
end

function F:Search(text, bagsOnly)
    text = (text or ""):lower()
    local names = VQ.ForeverNames or {}
    local out = {}
    for id, r in pairs(VQ.ForeverQuests or {}) do
        if self:Eligible(r) then
            local bag = self:BagOf(r)
            local ok = not bagsOnly or bag ~= nil
            if ok and text ~= "" then
                local zone = names[r[2]] or names[r[9]] or ""
                ok = r[1]:lower():find(text, 1, true) or zone:lower():find(text, 1, true)
                    or (r[10] or ""):lower():find(text, 1, true)
            end
            if ok then
                out[#out + 1] = { id = id, title = r[1], flags = r[6], zone = names[r[2]] or names[r[9]], bag = bag }
            end
        end
    end
    local ask = #out <= LEVEL_ASK_MAX
    for _, e in ipairs(out) do
        local st = self:Status(e.id)
        if st == "open" and ask then
            -- grey (low-level) quests still count here: an old bag quest is still a bag
            local avail, why = self:Available(e.id)
            if not avail then
                if (why or ""):find("^Low level") then e.low = true else st = "later" end
            end
        end
        e.status = st
        e.spot = self:Spot(e.id)
        e.level = ask and self:Level(e.id) or 0
    end
    table.sort(out, function(a, b)
        if a.status ~= b.status then return ORDER[a.status] < ORDER[b.status] end
        if a.level ~= b.level then
            if a.level == 0 or b.level == 0 then return a.level > b.level end
            return a.level < b.level
        end
        return a.title < b.title
    end)
    return out, ask
end

-- Bags you can buy (VoidGPS's vendor lists): normal bags biggest first, then reagent / special bags.
-- The user, 2026-11-10: "regeant bags also" (no reagent bag is a quest reward in Forever: vendors sell
-- the Apprentice's Herb Pouch / Mining Pack / Skinning Satchel and the Herb Pouch, the rest is crafted).
F.BAG_KIND = { [1] = "quiver", [2] = "ammo pouch", [4] = "soul bag", [8] = "leatherworking bag", [32] = "herb bag",
    [64] = "enchanting bag", [128] = "engineering bag", [512] = "gem bag", [1024] = "mining bag",
    [33554432] = "skinning bag" }
function F:VendorBags()
    local Goods = VoidGPS and VoidGPS.Goods
    if not (Goods and Goods.Get and VQ.ForeverBags) then return {} end
    local out = {}
    local want = VQ.Book and VQ.Book.bagSize   -- a search for a size ("18 slot bag")
    for item, b in pairs(VQ.ForeverBags) do
        local fits = not want or b[1] == want.n or (want.plus and b[1] > want.n)
        local e = fits and Goods:Get(item) or nil
        local v
        for _, x in ipairs(e and e.vendors or {}) do if not x.cost then v = x; break end end
        v = v or (e and e.vendors and e.vendors[1])     -- only for tokens / reputation (Barkskin Satchel): listed with what it takes
        -- "18 slot soul bag": the other words fit its name or what it holds
        local about = v and want and (e.name .. " " .. (F.BAG_KIND[b[2]] or "")):lower()
        for _, w in ipairs(about and want.words or {}) do
            if not about:find(w, 1, true) then v = nil end
        end
        if v then
            out[#out + 1] = { vendor = true, item = item, name = e.name, slots = b[1], family = b[2],
                buy = e.buy, qty = e.qty or 1, v = v, limited = v.limited }
        end
    end
    table.sort(out, function(a, b)
        if (a.family == 0) ~= (b.family == 0) then return a.family == 0 end
        if a.slots ~= b.slots then return a.slots > b.slots end
        return (a.buy or 0) < (b.buy or 0)
    end)
    return out
end

local function VendorTooltip(owner, e)
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    GameTooltip:SetItemByID(e.item)
    local coin = (C_CurrencyInfo and C_CurrencyInfo.GetCoinTextureString) or _G.GetCoinTextureString
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(("Sold by %s%s"):format(e.v.name, e.v.yards and (" (%d yd)"):format(e.v.yards) or ""), 0.6, 1, 0.6)
    if e.buy and e.buy > 0 then GameTooltip:AddLine(coin and coin(e.buy) or GetMoneyString(e.buy), 1, 1, 1) end
    if e.v.note then GameTooltip:AddLine("Costs: " .. e.v.note, 1, 0.82, 0) end
    if e.limited then GameTooltip:AddLine("Limited stock", 1, 0.5, 0.3) end
    GameTooltip:AddLine("Click: the way to the vendor (VoidGPS)", 0.6, 0.6, 0.6)
    GameTooltip:Show()
end

-- Zones with at least one quest this character can do, with done / total.
function F:Zones()
    local out = {}
    for z, ids in pairs(Index()) do
        local total, done = 0, 0
        for _, id in ipairs(ids) do
            if self:Eligible(VQ.ForeverQuests[id]) then
                total = total + 1
                if safe(C_QuestLog.IsQuestFlaggedCompleted, id) then done = done + 1 end
            end
        end
        if total > 0 then out[#out + 1] = { zone = z, total = total, done = done } end
    end
    table.sort(out, function(a, b) return a.zone < b.zone end)
    return out
end

----------------------------------------------------------------------
-- Pin / track one quest
----------------------------------------------------------------------
function F:Go(id)
    local info = self:Info(id)
    if not info then return end
    if self:Status(id) == "log" then
        safe(C_SuperTrack.SetSuperTrackedQuestID, id)
        VQ:Print(("tracking %s (it's in your log)."):format(info.title))
        return
    end
    local s = self:Spot(id)
    if not s then
        VQ:Print(("%s: no known start yet. VoidQuest learns it when any of your characters sees it offered or picks it up."):format(info.title))
        return
    end
    local giver = VQ.Starts and VQ.Starts:Giver(id)
    local ok, why = ns.Route:Go({ map = s.m, x = s.x, y = s.y, name = giver or info.title },
        { say = function(msg) VQ:Print(msg) end })
    if not ok then VQ:Print(("%s: %s"):format(info.title, why or "can't pin there")) end
end

local function Tooltip(owner, id, anchor)
    local info = F:Info(id)
    if not info then return end
    GameTooltip:SetOwner(owner, anchor or "ANCHOR_RIGHT")
    GameTooltip:AddLine(info.title, 1, 0.82, 0)
    local lv = F:Level(id)
    local bits = {}
    if lv > 0 then bits[#bits + 1] = "level " .. lv end
    for c in (info.flags or ""):gmatch(".") do if FLAG_TEXT[c] then bits[#bits + 1] = FLAG_TEXT[c] end end
    if info.group and info.group ~= info.zone then bits[#bits + 1] = info.group end
    if #bits > 0 then GameTooltip:AddLine(table.concat(bits, ", "), 0.7, 0.7, 0.7) end
    if info.zone then GameTooltip:AddLine(info.zone, 0.53, 0.8, 1) end
    local st = F:Status(id)
    local doneLine = "Done"
    if st == "done" and VQ.QuestTime then
        local t, lv = VQ.QuestTime:History(id)
        if t then doneLine = ("Done %s%s"):format(date("%b %d, %Y", t), lv and (" at level %d"):format(lv) or "") end
    end
    GameTooltip:AddLine(st == "done" and doneLine or st == "log" and "In your quest log" or "Not done", 1, 1, 1)
    if st == "open" then
        local ok, why = F:Available(id)
        if not ok then GameTooltip:AddLine(why, 1, 0.5, 0.3, true) end
        -- every earlier quest still to do, with where each starts: the reason names only the first one,
        -- so the list shows when there are more, or when the step has other givers too
        local steps = not ok and F:ChainSteps(id)
        if steps and (#steps > 1 or steps[1]:find("(or: ", 1, true)) then
            GameTooltip:AddLine("Do these first:", 1, 0.82, 0)
            for _, s in ipairs(steps) do GameTooltip:AddLine("  " .. s, 1, 1, 1, true) end
        end
        local seen = VoidQuestDB and VoidQuestDB.offerLevel and VoidQuestDB.offerLevel[id]
        local sd = VQ.ForeverSeed and VQ.ForeverSeed[id]
        if sd and sd.lv and (not seen or sd.lv < seen) then seen = sd.lv end
        if seen then GameTooltip:AddLine(("Offered to a level %d character"):format(seen), 0.7, 0.7, 0.7) end
    end
    if info.xp and info.xp > 0 then GameTooltip:AddLine(("%d XP"):format(info.xp), 1, 1, 1) end
    -- (the quest time comes with VQ.Worth:AddTooltip below; adding it here too doubled it, Codex 11-12)
    if info.money and info.money > 0 then
        -- the global GetCoinTextureString doesn't exist on WoW Forever (C_CurrencyInfo has it)
        local coin = (C_CurrencyInfo and C_CurrencyInfo.GetCoinTextureString) or _G.GetCoinTextureString
        GameTooltip:AddLine(coin and coin(info.money) or GetMoneyString(info.money), 1, 1, 1)
    end
    if info.rewards and info.rewards ~= "" then GameTooltip:AddLine(info.rewards, 0.8, 0.8, 0.8, true) end
    -- a bag says how big it is (the user, 2026-11-10: "the bags dont say slots")
    local bag, bagID = F:BagOf(VQ.ForeverQuests[id])
    if bag then
        local kind = bag[2] ~= 0 and (F.BAG_KIND and F.BAG_KIND[bag[2]] or "special bag") or "bag"
        local name = bagID and safe(C_Item.GetItemNameByID, bagID)
        GameTooltip:AddLine(("Bag: %d-slot %s%s"):format(bag[1], kind, name and (" (" .. name .. ")") or ""), 0.4, 1, 0.4)
    end
    if VQ.Worth then VQ.Worth:AddTooltip(GameTooltip, id) end
    -- companion quests (Companions.lua): "Goes with <your quest>" on an open one, "Take along" on yours
    if VQ.Companions then
        if st == "log" then VQ.Companions:AddTooltip(GameTooltip, id) else VQ.Companions:AddPinLine(GameTooltip, id) end
    end
    -- where it starts: the giver and the zone (the name alone didn't say where, 2026-11-24)
    local from = fromText(id)
    if from then GameTooltip:AddLine("Starts " .. from, 0.6, 1, 0.6, true) end
    local esc = st == "open" and F:EscortNote(id)
    if esc then GameTooltip:AddLine(esc, 1, 0.82, 0, true) end
    GameTooltip:AddLine(" ")
    if st == "log" then
        GameTooltip:AddLine("Click: track it", 0.6, 0.6, 0.6)
    elseif F:Spot(id) then
        GameTooltip:AddLine("Click: pin where it starts", 0.6, 0.6, 0.6)
    else
        GameTooltip:AddLine("Start not known yet (learned when you see it offered or pick it up)", 0.6, 0.6, 0.6, true)
    end
    GameTooltip:Show()
end

F.QuestTooltip = Tooltip   -- the Quest Book uses the same tooltip

----------------------------------------------------------------------
-- Window
----------------------------------------------------------------------
local ROW_H, ROWS = 16, 22
local win

local function Build()
    local f = CreateFrame("Frame", "VoidQuestForeverZone", UIParent, "BackdropTemplate")
    f:Hide()
    f:SetSize(380, 74 + ROW_H * ROWS)
    f:SetPoint("CENTER", 260, 40)
    f:SetFrameStrata("HIGH"); f:SetToplevel(true)
    f:SetMovable(true); f:EnableMouse(true); f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving); f:SetScript("OnDragStop", f.StopMovingOrSizing)
    ns.Move(f, { db = function() return VoidQuestDB end, key = "foreverZone" })   -- drag + kept after a restart (VoidMove.lua)
    f:SetClampedToScreen(true)
    VQ:CreateBackdrop(f)
    tinsert(UISpecialFrames, "VoidQuestForeverZone")   -- Esc closes it

    f.title = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    f.title:SetPoint("TOPLEFT", 10, -9); f.title:SetPoint("RIGHT", -30, 0); f.title:SetJustifyH("LEFT")
    local close = CreateFrame("Button", nil, f, "UIPanelCloseButton"); close:SetPoint("TOPRIGHT", 2, 2)

    f.zoneBtn = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    f.zoneBtn:SetSize(90, 20); f.zoneBtn:SetPoint("TOPLEFT", 8, -28); f.zoneBtn:SetText("Zone...")
    f.zoneBtn:SetScript("OnClick", function(b) F:ZoneMenu(b) end)
    f.hereBtn = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    f.hereBtn:SetSize(70, 20); f.hereBtn:SetPoint("LEFT", f.zoneBtn, "RIGHT", 4, 0); f.hereBtn:SetText("Here")
    f.hereBtn:SetScript("OnClick", function() F.zone = nil; F:Render() end)

    f.hideDone = CreateFrame("CheckButton", nil, f, "UICheckButtonTemplate")
    f.hideDone:SetSize(22, 22); f.hideDone:SetPoint("LEFT", f.hereBtn, "RIGHT", 8, 0)
    f.hideDone.label = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    f.hideDone.label:SetPoint("LEFT", f.hideDone, "RIGHT", 0, 1); f.hideDone.label:SetText("Hide done & later")
    f.hideDone:SetScript("OnClick", function(b) VQ:Set("foreverHideDone", b:GetChecked() and true or false); F:Render() end)

    -- the whole Quest Book (QuestBook.lua): every zone, done / can do, search by reward
    f.bookBtn = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    f.bookBtn:SetSize(50, 20); f.bookBtn:SetPoint("TOPRIGHT", -8, -28); f.bookBtn:SetText("Book")
    f.bookBtn:SetScript("OnClick", function() if VQ.Book then VQ.Book:Toggle() end end)

    f.scroll = CreateFrame("ScrollFrame", nil, f, "FauxScrollFrameTemplate")
    f.scroll:SetPoint("TOPLEFT", 8, -54); f.scroll:SetPoint("BOTTOMRIGHT", -28, 10)
    f.scroll:SetScript("OnVerticalScroll", function(s, off) FauxScrollFrame_OnVerticalScroll(s, off, ROW_H, function() F:Render() end) end)

    f.rows = {}
    for i = 1, ROWS do
        local row = CreateFrame("Button", nil, f)
        row:SetSize(340, ROW_H)
        row:SetPoint("TOPLEFT", 10, -54 - (i - 1) * ROW_H)
        row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
        row.text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.text:SetPoint("LEFT", 2, 0); row.text:SetPoint("RIGHT", -60, 0); row.text:SetJustifyH("LEFT"); row.text:SetWordWrap(false)
        row.right = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        row.right:SetPoint("RIGHT", -2, 0); row.right:SetWidth(58); row.right:SetJustifyH("RIGHT")
        row:SetScript("OnClick", function(s)
            if s.id then F:Go(s.id)
            elseif s.vend and VoidGPS and VoidGPS.Goods then VoidGPS.Goods:GoVendor(s.vend.v, s.vend.name) end
        end)
        row:SetScript("OnEnter", function(s)
            if s.id then Tooltip(s, s.id) elseif s.vend then VendorTooltip(s, s.vend) end
        end)
        row:SetScript("OnLeave", function() GameTooltip:Hide() end)
        f.rows[i] = row
    end
    f:SetScript("OnShow", function() F:Render() end)
    return f
end

function F:Render()
    if not (win and win:IsShown()) then return end
    local zone = self.zone or self:PlayerZone() or "?"
    local all = self:ZoneList(zone)
    local hide = VQ:Get("foreverHideDone") == true
    win.hideDone:SetChecked(hide)
    local list, done, known = {}, 0, 0
    for _, e in ipairs(all) do
        if e.status == "done" then done = done + 1 end
        if e.spot and e.status == "open" then known = known + 1 end
        if not (hide and (e.status == "done" or e.status == "later")) then list[#list + 1] = e end
    end
    win.title:SetText(("%s  |cffaaaaaa%d / %d done, %d starts known|r"):format(zone, done, #all, known))
    FauxScrollFrame_Update(win.scroll, #list, ROWS, ROW_H)
    local off = FauxScrollFrame_GetOffset(win.scroll)
    for i, row in ipairs(win.rows) do
        local e = list[off + i]
        row.id = e and e.id
        row.vend = nil
        if e then
            local lv = e.level > 0 and ("[" .. e.level .. "] ") or ""
            local tag = ""
            for c in e.flags:gmatch("[dwDRP]") do tag = tag .. " |cff88ccff(" .. FLAG_TEXT[c] .. ")|r" end
            local color = (e.status == "done" or e.status == "later") and "|cff777777"
                or e.status == "log" and "|cffffd200" or "|cffffffff"
            local star = e.important and VQ.Chains.STAR or ""
            row.text:SetText(star .. color .. lv .. e.title .. "|r" .. tag)
            row.right:SetText(e.status == "done" and "done" or e.status == "log" and "in log"
                or e.status == "later" and "later" or e.spot and "|cff88ccffpin|r" or "")
            row:Show()
        else
            row:Hide()
        end
    end
end

function F:ZoneMenu(owner)
    if not (MenuUtil and MenuUtil.CreateContextMenu) then return end
    MenuUtil.CreateContextMenu(owner, function(_, root)
        if root.SetScrollMode then root:SetScrollMode(400) end
        for _, z in ipairs(F:Zones()) do
            root:CreateButton(("%s  |cffaaaaaa%d/%d|r"):format(z.zone, z.done, z.total), function()
                F.zone = z.zone; F:Render()
            end)
        end
    end)
end

function F:Toggle()
    if not self:Active() then VQ:Print("the zone quest list is for WoW Forever."); return end
    win = win or Build()
    win:SetShown(not win:IsShown())
end

----------------------------------------------------------------------
-- World map pins: open, eligible quests whose start is known, on the shown map
----------------------------------------------------------------------
VoidQuestForeverPinMixin = CreateFromMixins(MapCanvasPinMixin)

function VoidQuestForeverPinMixin:OnLoad()
    self:SetScalingLimits(1, 0.8, 1.1)
    self:UseFrameLevelType("PIN_FRAME_LEVEL_QUEST_OFFER")
end

-- first: set when an earlier quest has to be done first (a grey "!"; the click routes to it)
-- hand: a quest in your log that's ready, at who takes it (a yellow "?"; F:HandIns)
function VoidQuestForeverPinMixin:OnAcquired(id, x, y, first, hand)
    self.id, self.first, self.hand = id, first, hand
    self:SetPosition(x, y)
    if hand then
        self.comp = nil
        if self.icon then
            self.icon:SetDesaturated(false)
            self.icon:SetTexture("Interface\\GossipFrame\\ActiveQuestIcon")
            self.icon:SetVertexColor(1, 1, 1, 1)
        end
        self:UseFrameLevelType("PIN_FRAME_LEVEL_SUPER_TRACKED_CONTENT")
        if self.ApplyFrameLevel then pcall(self.ApplyFrameLevel, self) end
        self:SetSize(20, 20)
        self:Show()
        return
    end
    -- it goes with a quest in your log (Companions.lua): Blizzard's orange "important quest" bang,
    -- bigger, on a layer above the turn-in "?" (the user's live check 2026-11-15: a plain gold tint on
    -- the yellow "!" was hard to see, and Booty Bay's "?" pins hid Skullsplitter Tusks' "!")
    local comp = not first and VQ.Companions and VQ.Companions:Of(id)
    self.comp = comp and true or nil
    if self.icon then
        self.icon:SetDesaturated(first ~= nil)
        local atlas = "UI-QuestPoiLegendary-QuestBang"
        if comp and C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(atlas) then
            self.icon:SetAtlas(atlas)
            self.icon:SetVertexColor(1, 1, 1, 1)
        else
            self.icon:SetTexture("Interface\\GossipFrame\\AvailableQuestIcon")
            if first then self.icon:SetVertexColor(0.75, 0.75, 0.85, 0.85)
            elseif comp then self.icon:SetVertexColor(1, 0.6, 0.15, 1)
            else self.icon:SetVertexColor(1, 1, 1, 1) end
        end
    end
    self:UseFrameLevelType(comp and "PIN_FRAME_LEVEL_SUPER_TRACKED_CONTENT" or "PIN_FRAME_LEVEL_QUEST_OFFER")
    if self.ApplyFrameLevel then pcall(self.ApplyFrameLevel, self) end
    local size = first and 15 or (comp and 24 or 18)
    self:SetSize(size, size)
    self:Show()
end

function VoidQuestForeverPinMixin:OnMouseEnter()
    if not self.id then return end
    if self.hand then
        local t = F:Info(self.id)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(t and t.title or "Quest", 1, 0.82, 0)
        GameTooltip:AddLine("Turn in" .. (self.hand.who and (" to " .. self.hand.who) or " here"), 0.4, 1, 0.4)
        GameTooltip:AddLine("Click: the way there", 0.6, 0.6, 0.6)
        GameTooltip:Show()
        return
    end
    if self.first then
        local _, why = F:Available(self.id)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        local t = F:Info(self.id)
        GameTooltip:AddLine((t and t.title or "Quest") .. ": not yet", 0.75, 0.75, 0.85)
        GameTooltip:AddLine(((why or ""):gsub("^Needs ", "Go get ")), 1, 0.82, 0, true)
        GameTooltip:AddLine("Click: the way to it", 0.6, 0.6, 0.6)
        GameTooltip:Show()
        return
    end
    Tooltip(self, self.id)
end
function VoidQuestForeverPinMixin:OnMouseLeave() GameTooltip:Hide() end
function VoidQuestForeverPinMixin:OnClick(button)
    local h = self.hand
    if button == "LeftButton" and h then
        local t = F:Info(self.id)
        local to = { map = h.m, x = h.x, y = h.y, name = h.who or (t and t.title) or "turn-in",
                     sub = ((t and t.title) or "Quest") .. " · turn in", npc = h.who ~= nil, goal = self.id }
        -- VoidGPS goes on to the line's next quest by itself (goal); without it, the plain arrow
        if not (VoidGPS and VoidGPS.RouteTo and safe(VoidGPS.RouteTo, VoidGPS, to)) then
            ns.Route:Go(to, { say = function(msg) VQ:Print(msg) end })
        end
        return
    end
    if button == "LeftButton" and self.id then F:Go(self.first or self.id) end
end

VoidQuestForeverProviderMixin = CreateFromMixins(MapCanvasDataProviderMixin)

function VoidQuestForeverProviderMixin:RemoveAllData()
    if self:GetMap() then self:GetMap():RemoveAllPinsByTemplate(PIN_TEMPLATE) end
end

-- Static pins (perf pass 2026-11-24, measured on the user's PC: 36 ms a redraw, up to 134, on every map open / zoom /
-- switch; the user: "static, update less often"). The pins of a map are worked out once and kept; F:Refresh (a quest
-- taken / turned in / loaded, a level, new starts learned) throws them away. Working them out asks the game about
-- each map once, not once per quest (it was ~4,500 GetMapInfo calls a redraw).
F.pinCache = {}
-- Quests in your log that are ready, at who takes them, on this map: { { id, x, y, { m, x, y, who } } }. The game draws
-- its own "?" for most; only the ones it leaves out (the user, 2026-12-19, Kirith: "i also dont see a dot for him in
-- the blasted lands" -- "find out what became of him" counts as done the moment you take it, and nothing marked him).
function F:HandIns(mapID)
    local out, theirs = {}, {}
    if VQ:QuestieDoes("enableMapIcons", "enableTurnins") then return out end
    for _, q in ipairs(safe(C_QuestLog.GetQuestsOnMap, mapID) or {}) do
        local id, x, y = q.questID, q.x, q.y
        if id and x and y and not (issecretvalue and (issecretvalue(id) or issecretvalue(x) or issecretvalue(y))) then
            theirs[id] = { x, y }
        end
    end
    for i = 1, (safe(C_QuestLog.GetNumQuestLogEntries) or 0) do
        local info = safe(C_QuestLog.GetInfo, i)
        local id = info and not info.isHeader and info.questID
        if id and not (issecretvalue and issecretvalue(id)) and safe(C_QuestLog.IsComplete, id) then
            local t = VQ.Starts and VQ.Starts.TurninSpot and VQ.Starts:TurninSpot(id)
            local g = theirs[id]     -- marked by the game close by: left to it (2 to 6 % on 2026-12-20: "A Curious Question" had two, 4 % apart)
            if t and t.m == mapID and not (g and math.abs(g[1] - t.x) < 0.06 and math.abs(g[2] - t.y) < 0.06) then
                out[#out + 1] = { id, t.x, t.y, { m = t.m, x = t.x, y = t.y, who = VQ.Starts:Turnin(id) } }
            end
        end
    end
    return out
end
function VoidQuestForeverProviderMixin:RefreshAllData()
    self:RemoveAllData()
    if InCombatLockdown() or VQ:Get("foreverPins") == false then return end
    local map = self:GetMap()
    local mapID = map and map:GetMapID()
    if not mapID then return end
    -- Questie draws the plain "!" itself: then only ours that it doesn't have (the orange "goes with a quest in
    -- your log" bang, bigger, on top of its "!", and the grey "do an earlier quest first")
    local questieBangs = VQ:QuestieDoes("enableMapIcons", "enableAvailable", "showAvailableQuests")
    local key = ("%d:%s:%s:%d"):format(mapID, tostring(questieBangs), tostring(VQ:Get("foreverPinsLater") ~= false), UnitLevel("player") or 0)
    local pins = F.pinCache[key]
    if not pins then
        pins = self:WorkOutPins(mapID, questieBangs)
        F.pinCache[key] = pins
    end
    for _, p in ipairs(pins) do map:AcquirePin(PIN_TEMPLATE, p[1], p[2], p[3], p[4]) end
    for _, p in ipairs(F:HandIns(mapID)) do map:AcquirePin(PIN_TEMPLATE, p[1], p[2], p[3], nil, p[4]) end
end

function VoidQuestForeverProviderMixin:WorkOutPins(mapID, questieBangs)
    local out = {}
    -- starts are saved on the zone map you stood on; this map or its child zones (asked once per map)
    local onMemo = {}
    local function onThis(m)
        if m == mapID then return true end
        local v = onMemo[m]
        if v == nil then
            local mi = safe(C_Map.GetMapInfo, m)
            v = mi and mi.parentMapID == mapID and mi.mapType ~= ZONE_MAP and true or false
            onMemo[m] = v
        end
        return v
    end
    local waiting = false
    for id, r in pairs(VQ.ForeverQuests or {}) do
        local s = F:Spot(id)
        -- Min / Mid / Max, or a quest that goes with one in your log (Companions.lua: shown whatever the tier)
        local here = s and onThis(s.m) and F:Eligible(r) and F:Status(id) == "open"
            and (F:InScope(id) or (VQ.Companions and VQ.Companions:Of(id)) ~= nil)
        local avail, first
        if here then avail, _, first = F:Available(id) end
        local ok = here and avail
        if ok and not F:LevelSettled(id) then ok = false; waiting = true end   -- no "!" before its level is in
        -- held back only by an earlier quest somewhere else: a grey "!" that says go get it
        -- (the user, 2026-11-11: "a different icon for quests ... not available bec the start
        -- quest is somewhere else and to say go get it")
        local later = here and not avail and first and first ~= id and VQ:Get("foreverPinsLater") ~= false
        if ok and questieBangs and not (VQ.Companions and VQ.Companions:Of(id)) then ok = false end
        if ok or later then
            local x, y = s.x, s.y
            if s.m ~= mapID then
                local cont, wp = safe(C_Map.GetWorldPosFromMapPos, s.m, CreateVector2D(x, y))
                local p
                if cont and wp then p = select(2, safe(C_Map.GetMapPosFromWorldPos, cont, wp, mapID)) end
                if p then x, y = p:GetXY() else x = nil end
            end
            if x then out[#out + 1] = { id, x, y, (not ok) and first or nil } end
        end
    end
    -- levels still loading: draw again once LEVEL_WAIT is up (answers also redraw as they come in)
    if waiting and not self.levelTimer then
        self.levelTimer = true
        C_Timer.After(LEVEL_WAIT + 1, function() self.levelTimer = nil; F:RefreshSoon() end)
    end
    return out
end

----------------------------------------------------------------------
-- Wiring
----------------------------------------------------------------------
local ev = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_LOGIN", "PLAYER_REGEN_ENABLED", "ZONE_CHANGED_NEW_AREA", "QUEST_ACCEPTED",
    "QUEST_TURNED_IN", "QUEST_REMOVED", "QUEST_DATA_LOAD_RESULT",
    "MINIMAP_UPDATE_TRACKING", "CVAR_UPDATE", "PLAYER_LEVEL_UP" }) do   -- Low-Level Quests on / off; quests turn grey
    pcall(ev.RegisterEvent, ev, e)
end
if ev.RegisterUnitEvent then pcall(ev.RegisterUnitEvent, ev, "UNIT_QUEST_LOG_CHANGED", "player") end
-- a quest just became ready (or not any more) while the map is open: its "?" too
local readyKey = ""
local function readyChanged()
    local t = {}
    for i = 1, (safe(C_QuestLog.GetNumQuestLogEntries) or 0) do
        local info = safe(C_QuestLog.GetInfo, i)
        if info and not info.isHeader and info.questID and safe(C_QuestLog.IsComplete, info.questID) then t[#t + 1] = tostring(info.questID) end
    end
    local k = table.concat(t, ",")
    if k == readyKey then return end
    readyKey = k
    if F.provider and WorldMapFrame:IsShown() then F.provider:RefreshAllData() end
end
-- Redraw the window and map pins, once per burst (many QUEST_DATA_LOAD_RESULTs arrive
-- together for levels). Also called by QuestStarts when it learns new starts.
local pending
function F:Refresh()
    F.pinCache = {}   -- something changed: the map's pins are worked out again on its next draw
    if pending or not self:Active() then return end
    pending = true
    C_Timer.After(0.3, function()
        pending = nil
        F:Render()
        if F.provider and WorldMapFrame:IsShown() then F.provider:RefreshAllData() end
    end)
end

-- Background data (quest levels from the server, starts / chains / spots shared by other players) waits for one
-- redraw a minute (the user, 2026-11-24: "static pins, and update every 1 min, just the changes"). What you just
-- did (took, turned in or dropped a quest, a level, a zone, a setting) still redraws at once: F:Refresh.
local soon
function F:RefreshSoon()
    if soon then return end
    soon = C_Timer.NewTimer(60, function() soon = nil; F:Refresh() end)
end

ev:SetScript("OnEvent", function(_, e, arg)
    if not F:Active() then ev:UnregisterAllEvents(); return end
    if e == "CVAR_UPDATE" and arg ~= "trivialQuests" then return end
    if e == "PLAYER_LOGIN" then
        if WorldMapFrame and not F.provider then
            F.provider = CreateFromMixins(VoidQuestForeverProviderMixin)
            WorldMapFrame:AddDataProvider(F.provider)
        end
        return
    end
    if e == "UNIT_QUEST_LOG_CHANGED" then C_Timer.After(0.5, readyChanged) return end
    if e == "QUEST_DATA_LOAD_RESULT" then F:RefreshSoon() return end   -- levels arrive in bursts: once a minute
    F:Refresh()
end)

----------------------------------------------------------------------
-- Hover an NPC: the quests it has for you and the ones you can hand in to it (the user,
-- 2026-11-11: "do the questie basics first"). WoW Forever's own tooltips already show quest
-- progress on mobs ("objective 3/8", the same tooltip data QuestMobs.lua reads), but with no
-- "!" anywhere, a giver says nothing about its quests. Givers and turn-ins by name, from the
-- learned / shared / shipped data (QuestStarts.lua).
----------------------------------------------------------------------
local giverIndex, giverIndexAt = nil, 0
local function GiverIndex()
    -- rebuilt now and then: learned and shared givers come in while you play
    if giverIndex and GetTime() - giverIndexAt < 120 then return giverIndex end
    giverIndex, giverIndexAt = {}, GetTime()
    if not VQ.Starts then return giverIndex end
    for qid in pairs(VQ.ForeverQuests or {}) do
        local g = VQ.Starts:Giver(qid)
        if g then
            local l = giverIndex[g]
            if not l then l = {}; giverIndex[g] = l end
            l[#l + 1] = qid
        end
    end
    return giverIndex
end

local NPC_LINES = 4
local function NpcTooltip(tt)
    if tt ~= GameTooltip or not F:Active() then return end
    -- Questie lists a giver's quests and turn-ins on the same tooltip: once is enough
    if VQ:QuestieDoes("enableTooltips", "showQuestsInNpcTooltip") then return end
    local _, unit = tt:GetUnit()
    if not unit or UnitIsPlayer(unit) or (UnitCanAttack and UnitCanAttack("player", unit)) then return end
    local name = UnitName(unit)
    if not name or Secret(name) then return end
    local hand, offer = {}, {}
    -- turn-ins first: quests in your log this NPC takes
    for i = 1, (safe(C_QuestLog.GetNumQuestLogEntries) or 0) do
        local info = safe(C_QuestLog.GetInfo, i)
        local q = info and not info.isHeader and info.questID
        if q and VQ.Starts and VQ.Starts:Turnin(q) == name then
            local done = safe(C_QuestLog.IsComplete, q)
            hand[#hand + 1] = (done and "|cff55ff55Turn in:|r " or "|cffaaaaaaTurn in later:|r ") .. (info.title or ("quest " .. q))
        end
    end
    for _, q in ipairs(GiverIndex()[name] or {}) do
        if F:Status(q) == "open" and F:Available(q) then
            local info = F:Info(q)
            local lv = F:Level(q)
            local tag = (VQ.Guide and VQ.Guide.LevelTag) and VQ.Guide.LevelTag(q) or ""
            if tag == "" and lv and lv > 0 and VQ:Get("questLevels") ~= false then tag = ("[%d] "):format(lv) end
            offer[#offer + 1] = "|cffffd200Quest:|r " .. tag .. (info and info.title or ("quest " .. q))
        end
    end
    if #hand == 0 and #offer == 0 then return end
    tt:AddLine("|cff00c7ffVoidQuest|r")
    local shown = 0
    for _, l in ipairs(hand) do
        if shown < NPC_LINES then tt:AddLine(l, 1, 1, 1, true); shown = shown + 1 end
    end
    for _, l in ipairs(offer) do
        if shown < NPC_LINES then tt:AddLine(l, 1, 1, 1, true); shown = shown + 1 end
    end
    local more = #hand + #offer - shown
    if more > 0 then tt:AddLine(("and %d more"):format(more), .7, .7, .7) end
    tt:Show()
end
if TooltipDataProcessor and Enum and Enum.TooltipDataType and Enum.TooltipDataType.Unit then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, function(tt) pcall(NpcTooltip, tt) end)
elseif GameTooltip and GameTooltip.HookScript then
    GameTooltip:HookScript("OnTooltipSetUnit", function(tt) pcall(NpcTooltip, tt) end)
end
