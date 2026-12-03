----------------------------------------------------------------------
-- VoidQuest — the quest sword over mobs your quests need, on RETAIL.
-- The user, 2026-12-02, leveling a warrior on retail: "the sword above the mobs ... i dont see the swords above
-- them". QuestMobs.lua draws it on WoW Forever only (it also learns spawn spots from WoW Forever's own data).
-- On retail only the icon is wanted: the game's own tooltip for the mob says whether it counts for one of YOUR
-- unfinished objectives (QuestObjective lines under your QuestTitle; in a group only your QuestPlayer lines).
-- Gold sword = counts for your quest, pale blue = a rare. Same switch as WoW Forever's (/vq dots, "mobDots").
-- Midnight hides some unit data from addons (secret values): when a mob's tooltip can't be read, its icon stays as
-- it was instead of flickering. Questie's own nameplate icon wins over ours, like on WoW Forever.
----------------------------------------------------------------------
if (select(4, GetBuildInfo()) or 0) < 100000 then return end   -- retail only (WoW Forever: QuestMobs.lua)
local VQ = VoidQuest
if not VQ then return end

local LT = Enum and Enum.TooltipDataLineType or {}
local L_OBJ, L_TITLE, L_PLAYER = LT.QuestObjective or 8, LT.QuestTitle or 17, LT.QuestPlayer or 18

local function secret(v) return issecretvalue ~= nil and issecretvalue(v) end
local function safe(fn, ...)
    if not fn then return nil end
    local ok, a, b = pcall(fn, ...)
    if ok then return a, b end
end
local function Enabled() return VQ:Get("mobDots") ~= false end

-- true = counts for one of your unfinished objectives, false = doesn't, nil = can't tell (secret / no data)
local function ForMyQuest(unit)
    local data = C_TooltipInfo and safe(C_TooltipInfo.GetUnit, unit)
    if not (data and data.lines) then return nil end
    local me = UnitName("player")
    local title, mine = nil, true
    for _, ln in ipairs(data.lines) do
        local t, txt = ln.type, ln.leftText
        if secret(t) or secret(txt) or secret(ln.completed) then return nil end
        if t == L_TITLE then
            title, mine = txt, true
        elseif t == L_PLAYER then
            mine = (txt == me)
        elseif t == L_OBJ and mine and title and not ln.completed then
            return true
        end
    end
    return false
end

local function Rare(unit)
    local cls = UnitClassification(unit)
    if cls == nil or secret(cls) then return nil end
    return cls == "rare" or cls == "rareelite" or cls == "worldboss"
end

local function Mark(unit)
    local plate = C_NamePlate.GetNamePlateForUnit(unit)
    if not plate or (plate.IsForbidden and plate:IsForbidden()) then return end
    local icon = plate.voidQuestMark
    if not Enabled() then if icon then icon:Hide() end return end
    local isPlayer = UnitIsPlayer(unit)
    if isPlayer == nil or secret(isPlayer) or isPlayer then if icon then icon:Hide() end return end
    local quest, rare = ForMyQuest(unit), Rare(unit)
    if quest == nil and rare == nil then return end   -- can't read it now: leave the icon as it was
    -- the tooltip can't be read now but the rare check can: a quest sword already up stays as it is (Sol 12-03: it
    -- was hidden or turned blue for a moment)
    if quest == nil and icon and icon.isQuest and icon:IsShown() then return end
    if quest or rare then
        if not icon then
            icon = plate:CreateTexture(nil, "OVERLAY")
            icon:SetSize(18, 18)
            icon:SetPoint("BOTTOM", plate, "TOP", 0, -6)
            icon:SetTexture("Interface\\Cursor\\Attack")   -- a sword, never the quest giver's "!" (2026-11-14)
            plate.voidQuestMark = icon
        end
        if quest then icon:SetVertexColor(1, 0.85, 0.2, 1) else icon:SetVertexColor(0.6, 0.8, 1, 1) end
        icon.isQuest = quest and true or false
        local questie = quest and VQ.QuestieDoes and VQ:QuestieDoes("nameplateEnabled") and not IsInInstance()
        icon:SetShown(not questie)
    elseif icon then
        icon:Hide()
    end
end

local function Unmark(unit)
    local plate = C_NamePlate.GetNamePlateForUnit(unit)
    if plate and plate.voidQuestMark then plate.voidQuestMark:Hide() end
end

-- every plate in view again, at most once per 0.4 s (quest progress changed: a finished objective's mobs lose it)
local queued = false
local function RemarkAll()
    if queued then return end
    queued = true
    C_Timer.After(0.4, function()
        queued = false
        for _, plate in ipairs(C_NamePlate.GetNamePlates() or {}) do
            local unit = plate.namePlateUnitToken or (plate.UnitFrame and plate.UnitFrame.unit)
            if unit then Mark(unit) end
        end
    end)
end
VQ.RetailQuestMarks = { RemarkAll = RemarkAll }

local ev = CreateFrame("Frame")
for _, e in ipairs({ "NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED", "QUEST_LOG_UPDATE", "UNIT_QUEST_LOG_CHANGED" }) do
    pcall(ev.RegisterEvent, ev, e)
end
ev:SetScript("OnEvent", function(_, e, unit)
    if e == "NAME_PLATE_UNIT_ADDED" then Mark(unit)
    elseif e == "NAME_PLATE_UNIT_REMOVED" then Unmark(unit)
    else RemarkAll() end
end)
-- A plate that came up before the game had the mob's quest lines gets no icon from one look (seen on WoW Forever:
-- 1 of 5 marked): look at the plates in view again every 2 s while any are up.
C_Timer.NewTicker(2, function()
    if Enabled() and next(C_NamePlate.GetNamePlates() or {}) then RemarkAll() end
end)
