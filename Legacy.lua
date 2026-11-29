----------------------------------------------------------------------
-- VoidQuest Legacy (WoW Forever): your Legacy points, perks and challenges, and the quickest way to the perks you want.
--
-- The user, 2026-11-28: "lets remake the legacy points window, mainly cause i need to know the quickest way to get to
-- things, so we need to build suggestions into it, for example my intent right now is to get to reagent economy while
-- also getting for great honor, i need to know the quickest and easiest way".
--
-- Read live from the game (the calls VoidDev/LegacyDump.lua measured on 2026-11-08):
--   * trees 1187 Professions, 1188 Adventure, 1189 Progression (one config, one point pool): every perk with its ranks,
--     the perk(s) it leads to, and its gate (C_Traits condition spentAmountRequired = points still to spend in that tree)
--   * points: earned = the Legacy Track renown level (faction 2802), the per-character cap (16), unspent (currency 4225)
--   * challenges: the achievements worth Legacy points, with their criteria (have / need)
-- On top of that:
--   * Plan(goals): the points and buy order to reach the perks you picked (a perk needs the one leading to it fully
--     ranked, and its tree gate met)
--   * Suggest(): the open challenges, easiest first, each with why (levels left on your alt, skill left, the dungeons
--     still missing with their levels and group size (never "solo": not measured), Field of Honor weeks left, rank,
--     reputation left) and
--     the way there when we know the spot. Effort is a rough guide, said so in the page.
----------------------------------------------------------------------
if (select(4, GetBuildInfo()) or 0) >= 100000 then return end   -- WoW Forever only
local _, ns = ...
local VQ = VoidQuest
local Legacy = {}
VQ.Legacy = Legacy

local TREES = { { id = 1187, name = "Professions" }, { id = 1188, name = "Adventure" }, { id = 1189, name = "Progression" } }
local POINTS = 4225
local TRACK = 2802
local CAP_FALLBACK = 16

local function pass(ok, ...) if ok then return ... end end
local function try(f, ...) if not f then return nil end return pass(pcall(f, ...)) end
local function secret(v) return issecretvalue and issecretvalue(v) end
local function plain(s) if type(s) ~= "string" or secret(s) then return nil end return s end
local function num(v) if type(v) ~= "number" or secret(v) then return nil end return v end

function Legacy.Available()
    return C_Traits and C_Traits.GetConfigIDByTreeID and try(C_Traits.GetConfigIDByTreeID, TREES[1].id) ~= nil or false
end

----------------------------------------------------------------------
-- the trees and points
----------------------------------------------------------------------
local function readTree(tree)
    local configID = try(C_Traits.GetConfigIDByTreeID, tree.id)
    local t = { id = tree.id, name = tree.name, nodes = {}, byId = {}, spent = 0, configID = configID }
    if not configID then return t end
    for _, nodeID in ipairs(try(C_Traits.GetTreeNodes, tree.id) or {}) do
        local n = try(C_Traits.GetNodeInfo, configID, nodeID)
        if n and n.ID and n.ID ~= 0 then
            local name, desc
            for _, entryID in ipairs(n.entryIDs or {}) do
                local e = try(C_Traits.GetEntryInfo, configID, entryID)
                local def = e and e.definitionID and try(C_Traits.GetDefinitionInfo, e.definitionID)
                if def then
                    name = plain(def.overrideName) or (def.spellID and plain(try(C_Spell.GetSpellName, def.spellID)))
                    desc = plain(def.overrideDescription) or (def.spellID and plain(try(C_Spell.GetSpellDescription, def.spellID)))
                end
            end
            -- two hidden placeholder nodes per tree ("Unknown", spell 1317256) can't be bought: left out
            if name and not name:find("^Unknown") then
                local rec = { id = nodeID, name = name, desc = desc, tree = tree.id, treeName = tree.name,
                    rank = num(n.ranksPurchased) or 0, max = num(n.maxRanks) or 1, next = {}, gate = 0, canBuy = n.canPurchaseRank }
                for _, e in ipairs(n.visibleEdges or {}) do rec.next[#rec.next + 1] = e.targetNode end
                for _, cid in ipairs(n.conditionIDs or {}) do
                    local c = try(C_Traits.GetConditionInfo, configID, cid)
                    -- spentAmountRequired = what's still to spend in this tree (measured: For Great Honor's 5 read 0
                    -- after 6 were spent, Reagent Economy's 10 read 4)
                    if c and num(c.spentAmountRequired) and not c.isMet then rec.gate = math.max(rec.gate, c.spentAmountRequired) end
                end
                t.nodes[#t.nodes + 1] = rec
                t.byId[nodeID] = rec
                t.spent = t.spent + rec.rank
            end
        end
    end
    -- who leads to whom (a perk needs the one before it fully ranked)
    for _, rec in ipairs(t.nodes) do
        for _, to in ipairs(rec.next) do
            local target = t.byId[to]
            if target then target.after = rec.id end
        end
    end
    table.sort(t.nodes, function(a, b) return a.name < b.name end)
    return t
end

function Legacy.State()
    local s = { trees = {}, nodes = {} }
    for _, tr in ipairs(TREES) do
        local t = readTree(tr)
        s.trees[#s.trees + 1] = t
        for id, rec in pairs(t.byId) do s.nodes[id] = rec end
    end
    s.earned = num(try(C_MajorFactions and C_MajorFactions.GetCurrentRenownLevel, TRACK)) or 0
    s.cap = num(try(C_Traits.GetMaxAvailableTraitCurrency, POINTS, true)) or CAP_FALLBACK
    s.accountMax = num(try(C_Traits.GetMaxAvailableTraitCurrency, POINTS, false)) or 65
    s.spent, s.unspent = 0, 0
    for _, t in ipairs(s.trees) do s.spent = s.spent + t.spent end
    local first = s.trees[1]
    local cur = first and first.configID and try(C_Traits.GetTreeCurrencyInfo, first.configID, first.id, false)
    for _, c in ipairs(cur or {}) do
        if c.traitCurrencyID == POINTS then s.unspent = num(c.quantity) or 0 end
    end
    return s
end

----------------------------------------------------------------------
-- your goal: the perks you want, saved per character
----------------------------------------------------------------------
local function goals()
    VoidQuestCharDB = VoidQuestCharDB or {}
    VoidQuestCharDB.legacyGoals = VoidQuestCharDB.legacyGoals or {}
    return VoidQuestCharDB.legacyGoals
end
function Legacy.IsGoal(nodeID) return goals()[nodeID] == true end
function Legacy.ToggleGoal(nodeID)
    local g = goals()
    g[nodeID] = (not g[nodeID]) or nil
    if Legacy.OnChange then Legacy.OnChange() end
end

-- Plan(state, goalSet): the points to buy and in what order.
-- { steps = { { node, from, to, why } ... }, filler = { [treeID] = n }, need = total points, have = unspent,
--   earnMore = points still to earn, overCap = true if the character would pass its cap }
function Legacy.Plan(s, goalSet)
    s = s or Legacy.State()
    goalSet = goalSet or goals()
    local want = {}   -- nodeID -> target rank
    local function need(id, rank)
        local n = s.nodes[id]
        if not n then return end
        if (want[id] or 0) < rank then want[id] = rank end
        -- what leads to it must be fully ranked first
        if n.after then need(n.after, (s.nodes[n.after] or {}).max or 1) end
    end
    for id in pairs(goalSet) do
        local n = s.nodes[id]
        if n then need(id, n.max) end
    end
    local plan = { steps = {}, filler = {}, need = 0, have = s.unspent }
    for _, t in ipairs(s.trees) do
        -- buy order in a tree: ungated first (cheapest gate first), what leads to a perk before it
        local list = {}
        for _, n in ipairs(t.nodes) do
            local target = want[n.id]
            if target and target > n.rank then list[#list + 1] = n end
        end
        local function depth(n) local d = 0; local c = n; while c and c.after do d = d + 1; c = s.nodes[c.after] end return d end
        table.sort(list, function(a, b)
            if a.gate ~= b.gate then return a.gate < b.gate end
            if depth(a) ~= depth(b) then return depth(a) < depth(b) end
            return a.name < b.name
        end)
        local added = 0
        for _, n in ipairs(list) do
            local short = n.gate - added   -- still to spend in this tree before this perk opens
            if short > 0 then
                plan.filler[t.id] = (plan.filler[t.id] or 0) + short
                plan.steps[#plan.steps + 1] = { filler = true, tree = t.name, count = short,
                    why = ("%s needs %d more spent in %s first"):format(n.name, short, t.name) }
                added = added + short
            end
            local buy = want[n.id] - n.rank
            plan.steps[#plan.steps + 1] = { node = n, from = n.rank, to = want[n.id], count = buy }
            added = added + buy
        end
        plan.need = plan.need + added
    end
    plan.earnMore = math.max(0, plan.need - s.unspent)
    plan.overCap = (s.spent + plan.need) > s.cap
    return plan
end

----------------------------------------------------------------------
-- your characters (for the class challenges): name, class and level, kept account-wide as you log in
----------------------------------------------------------------------
local function roster()
    VoidQuestDB = VoidQuestDB or {}
    VoidQuestDB.legacyChars = VoidQuestDB.legacyChars or {}
    return VoidQuestDB.legacyChars
end
local function noteMe()
    local name = UnitName("player")
    local _, class = UnitClass("player")
    local level = UnitLevel("player")
    -- keyed by GUID: names repeat across realms, and Forever's realm name is blank (Codex 2026-11-28)
    local guid = UnitGUID and UnitGUID("player")
    local key = (type(guid) == "string" and not secret(guid)) and guid or name
    if key and class and level and not secret(level) then
        roster()[key] = { name = name, class = class, level = level, at = time() }
    end
end

----------------------------------------------------------------------
-- the challenges and how far each one is
----------------------------------------------------------------------
-- Legacy's own achievement categories (VoidDev dump 2026-11-28: classes 15577-15585 under 15568, professions
-- 15587-15592 under 15586, Dungeons 15593, Raids 15594, Adventure 15596, Ranks / Reputations / Season Journey under
-- 15595). Only those are scanned; if none is found there (the game moved them), every category once.
local function legacyCat(id, parent)
    return (id and id >= 15560 and id <= 15700) or (parent and parent >= 15560 and parent <= 15700)
end
local challengeIds   -- found once per session
local function scan(all)
    local out = {}
    for _, catID in ipairs(try(GetCategoryList) or {}) do
        local _, parent = try(GetCategoryInfo, catID)
        if all or legacyCat(catID, parent) then
            for i = 1, (try(GetCategoryNumAchievements, catID, true) or 0) do
                local id = try(GetAchievementInfo, catID, i)
                if id and (try(C_Traits.GetTraitCurrencyForAchievement, POINTS, id) or 0) > 0 then
                    out[#out + 1] = { id = id, cat = catID }
                end
            end
        end
    end
    return out
end
local function findChallenges()
    if challengeIds then return challengeIds end
    challengeIds = scan(false)
    if #challengeIds == 0 then challengeIds = scan(true) end
    return challengeIds
end

function Legacy.Challenges()
    local out = {}
    for _, c in ipairs(findChallenges()) do
        local id, name, _, done, _, _, _, desc = try(GetAchievementInfo, c.id)
        if id then
            local catName = plain(try(GetCategoryInfo, c.cat))
            local a = { id = id, name = plain(name) or "?", desc = plain(desc) or "", done = done and true or false,
                cat = catName or "", points = try(C_Traits.GetTraitCurrencyForAchievement, POINTS, id) or 1, criteria = {} }
            for k = 1, (try(GetAchievementNumCriteria, id) or 0) do
                local txt, _, cdone, have, needv = try(GetAchievementCriteriaInfo, id, k)
                a.criteria[#a.criteria + 1] = { text = plain(txt) or "", done = cdone and true or false, have = num(have) or 0, need = num(needv) or 0 }
            end
            out[#out + 1] = a
        end
    end
    return out
end

----------------------------------------------------------------------
-- effort: a rough guide in hours (said so on the page), from your own state
----------------------------------------------------------------------
local function levelHours(from, to)
    local h = 0
    for l = math.max(1, from), to - 1 do
        h = h + (l < 10 and 0.2 or l < 20 and 0.5 or l < 30 and 0.8 or l < 40 and 1.1 or l < 50 and 1.5 or 2.0)
    end
    return h
end
local CLASS_NAMES = { DRUID = "Druid", HUNTER = "Hunter", MAGE = "Mage", PALADIN = "Paladin", PRIEST = "Priest",
    ROGUE = "Rogue", SHAMAN = "Shaman", WARLOCK = "Warlock", WARRIOR = "Warrior" }
local CLASS_BY_NAME = {}
for k, v in pairs(CLASS_NAMES) do CLASS_BY_NAME[v] = k end

-- the challenge text names some dungeons differently from the dungeon list ("Dire Maul: North" / "Dire Maul (North)")
local function dungeonInfo(text)
    local D = VQ.LegacyDungeons or {}
    if D[text] then return D[text], text end
    local a = text:gsub(": (%a+)$", " (%1)")
    if D[a] then return D[a], a end
    local b = text:gsub(":.*$", "")
    if D[b] then return D[b], b end
    for k, v in pairs(D) do if k:gsub("^The ", "") == text:gsub("^The ", "") then return v, k end end
    return nil
end

local FOH_FIRST = 96912      -- Field of Honor: Week 1 .. (Week n = 96911 + n), Wizzik Dustfizz, Gadgetzan
local WIZZIK = { map = 1446, x = 0.5190, y = 0.2722, name = "Wizzik Dustfizz", zone = "Tanaris" }   -- captured 2026-11-27

-- the primary professions (a character has at most two) and this character's two
-- (by skill line, not by name: the game gives names in the client's language, Sol)
local PRIMARY = { Alchemy = 171, Blacksmithing = 164, Enchanting = 333, Engineering = 202, Leatherworking = 165,
    Tailoring = 197, Herbalism = 182, Mining = 186, Skinning = 393, Jewelcrafting = 755, Inscription = 773 }
-- { { name, line }, ... } of this character's two primary professions
local function myPrimaries()
    local out = {}
    if not (GetProfessions and GetProfessionInfo) then return out end
    local p1, p2 = try(GetProfessions)
    for _, idx in ipairs({ p1, p2 }) do
        if idx then
            local name, _, _, _, _, _, line = try(GetProfessionInfo, idx)
            if name then out[#out + 1] = { name = name, line = line } end
        end
    end
    return out
end

local function label(h)
    if h < 1.5 then return "short" elseif h < 4 then return "an evening" elseif h < 12 then return "a few evenings" end
    return "long"
end

-- one open challenge -> { hours, why, tags, go } or nil (nothing we can say)
local function effort(a, me)
    local lvl, myClass = me.level, me.class
    -- class levels: Novice 25 / Experienced 45 / Master 60 "for the first time on a <Class>"
    local tier, cls = a.name:match("^(%a+) (%a+)$")
    local target = ({ Novice = 25, Experienced = 45, Master = 60 })[tier or ""]
    if target and CLASS_BY_NAME[cls or ""] then
        local token, best, who = CLASS_BY_NAME[cls], 0, nil
        for key, c in pairs(roster()) do
            if c.class == token and (c.level or 0) > best then best, who = c.level, c.name or key end
        end
        if best == 0 then
            return { hours = levelHours(1, target), why = ("no %s yet: a new one to %d"):format(cls, target), tags = "alt" }
        end
        return { hours = levelHours(best, target), why = ("%s is %d: %d levels to %d"):format(who, best, target - best, target), tags = "alt" }
    end
    -- professions: "Reach 150 skill in Alchemy for the first time"
    local skill = a.desc:match("Reach (%d+) skill in")
    if skill and a.criteria[1] then
        local c = a.criteria[1]
        local left = math.max(0, c.need - c.have)
        -- what to craft, step by step, is VoidProf's (its tab plans through the next rank, 2026-11-28)
        local prof = a.desc:match("Reach %d+ skill in ([%a ]-) for") or a.desc:match("Reach %d+ skill in ([%a ]+)")
        local where = _G.VoidProf and _G.VoidProf.Planner and prof and ("VoidProf's " .. prof .. " tab lists what to craft") or "buy the materials"
        -- about 50 points an hour with the materials bought (80 called 0 -> 300 "an evening", seen 2026-11-29)
        local hours = left / 50
        -- a primary profession this character can't take (two already, neither this one): it's for another character
        -- (the page offered Enchanting / Tailoring / Alchemy / Leatherworking to a Blacksmith-Engineer, 2026-11-29)
        if prof and PRIMARY[prof] then
            local mine, line = myPrimaries(), PRIMARY[prof]
            local function same(m) return m.line == line or (m.line == nil and m.name == prof) end
            if #mine >= 2 and not same(mine[1]) and not same(mine[2]) then
                return { hours = hours + 3, why = ("on a character with %s (this one has %s and %s); skill %d -> %d")
                    :format(prof, mine[1].name, mine[2].name, c.have, c.need), tags = "alt, craft" }
            end
        end
        return { hours = hours, why = ("skill %d -> %d (%d to go; %s)"):format(c.have, c.need, left, where), tags = "craft" }
    end
    -- Field of Honor: Week N
    local week = tonumber((a.name:match("Field of Honor: Week (%d+)")))
    if week then
        local last = 0
        for w = 1, week do if try(C_QuestLog.IsQuestFlaggedCompleted, FOH_FIRST + w - 1) then last = w end end
        local left = week - last
        return { hours = left * 1.5, why = ("weeks %d-%d at Wizzik Dustfizz, Gadgetzan (if each week is out)"):format(last + 1, week),
            tags = "PvP", go = WIZZIK }
    end
    -- PvP ranks
    local rank = tonumber((a.name:match("^Rank (%d+)$")))
    if rank then
        local cur = 0
        local idx = try(UnitPVPRank, "player")
        if idx and idx > 0 and GetPVPRankInfo then cur = select(2, try(GetPVPRankInfo, idx)) or 0 end
        local left = math.max(1, rank - cur)
        return { hours = left * 10, why = ("rank %d -> %d (rank moves at the weekly reset)"):format(cur, rank), tags = "PvP, weeks" }
    end
    -- exalted reputations
    if a.name:find("^Master of ") and a.criteria[1] and a.criteria[1].need > 0 then
        local c = a.criteria[1]
        local left = math.max(0, c.need - c.have)
        return { hours = left / 1500, why = ("%d reputation to exalted"):format(left), tags = "PvP" }
    end
    -- these have no measurable steps of ours: a fixed rough guide
    if a.name == "Explorer" then return { hours = 20, why = "every zone's areas discovered (VoidQuest's Explore view shows what's left)", tags = "travel" } end
    if a.name:find("Valthalak") then return { hours = 20, why = "the dungeon-set questline from An Earnest Proposition", tags = "group" } end
    -- raids: the bosses still to kill (a raid group either way)
    if a.cat == "Raids" or a.desc:find("^Defeat") then
        local left = 0
        for _, c in ipairs(a.criteria) do if not c.done then left = left + 1 end end
        local where = a.desc:match("encounters in (.-)%.$") or a.desc:match("^Defeat (.-)%.$") or "the raid"
        return { hours = 6, why = (left > 0 and ("%d bosses left in %s"):format(left, where) or ("kill %s"):format(where)), tags = "raid" }
    end
    -- dungeon sets (Spelunker): the dungeons still missing; only for dungeon challenges (Codex 2026-11-28: any other
    -- unrecognized criteria would have become "dungeons")
    if not (a.cat == "Dungeons" or a.desc:find("dungeons")) then return nil end
    local missing, hours, raid, go = {}, 0, false, nil
    for _, c in ipairs(a.criteria) do
        if not c.done and c.text ~= "" then
            local d, dname = dungeonInfo(c.text)
            -- Never say "solo" from a level rule: the user, in game 2026-11-28, Krol'dok Stronghold (40-45) is "not
            -- solo even at 60" (a 12-levels-below rule had called it solo). Only what the data says: levels and size.
            if d and d.size > 10 then
                raid = true; hours = hours + 4
                missing[#missing + 1] = c.text .. (" (%d-player raid)"):format(d.size)
            else
                hours = hours + 1.5
                missing[#missing + 1] = c.text .. (d and (" (%d-%d, %d-player)"):format(d.min, d.max, d.size) or "")
            end
            if not go and d and d.m then go = { map = d.m, x = d.x, y = d.y, name = dname or c.text } end
        end
    end
    if #missing > 0 then
        return { hours = hours, why = table.concat(missing, ", "), go = go, tags = raid and "group, raid" or "group" }
    end
    return nil
end

-- Suggest(): the open challenges, easiest first
function Legacy.Suggest(list)
    list = list or Legacy.Challenges()
    local _, class = UnitClass("player")
    local me = { level = UnitLevel("player") or 60, class = class }
    local out = {}
    for _, a in ipairs(list) do
        if not a.done then
            local e = effort(a, me)
            if e then
                e.a = a
                e.label = label(e.hours)
                out[#out + 1] = e
            end
        end
    end
    table.sort(out, function(x, y) if x.hours ~= y.hours then return x.hours < y.hours end return x.a.name < y.a.name end)
    return out
end

function Legacy.Go(e)
    if not (e and e.go and ns.Route) then return false end
    local g = e.go
    local zone = g.zone or (C_Map and C_Map.GetMapInfo and (C_Map.GetMapInfo(g.map) or {}).name) or ""
    return ns.Route:Go({ map = g.map, x = g.x, y = g.y, name = g.name, zone = zone }, { arrive = 10 })
end

----------------------------------------------------------------------
-- events: note this character; tell the page when points, perks or challenges change
----------------------------------------------------------------------
local ev = CreateFrame("Frame")
-- (no CRITERIA_UPDATE: it fires for every achievement in the game, Codex 2026-11-28; the page re-reads progress
-- whenever it opens, and on these)
for _, e in ipairs({ "PLAYER_LOGIN", "PLAYER_LEVEL_UP", "TRAIT_CONFIG_UPDATED", "TRAIT_NODE_CHANGED", "ACHIEVEMENT_EARNED",
    "MAJOR_FACTION_RENOWN_LEVEL_CHANGED" }) do
    pcall(ev.RegisterEvent, ev, e)
end
local queued = false
ev:SetScript("OnEvent", function(_, e)
    if e == "PLAYER_LOGIN" or e == "PLAYER_LEVEL_UP" then noteMe() end
    if Legacy.OnChange and not queued then
        queued = true
        C_Timer.After(1, function() queued = false; if Legacy.OnChange then Legacy.OnChange() end end)
    end
end)
Legacy._test = { noteMe = noteMe, roster = roster, dungeonInfo = dungeonInfo, effort = effort, reset = function() challengeIds = nil end }
