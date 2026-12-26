----------------------------------------------------------------------
-- VoidQuest 1.0: a stub. The quest guide moved into VoidMap (the VoidMap merge, 2026-12-21: "combining = one real
-- addon"). This addon runs no quest code; it only keeps VoidQuest's saved data (VoidQuestDB account-wide,
-- VoidQuestCharDB per character) loadable. VoidMap lists it in OptionalDeps, so it loads first and VoidMap takes the
-- data over while VoidMap loads (VoidMap\Parts.lua): the tables themselves are moved, and the copy here shrinks to a
-- marker so the data isn't saved twice. VoidMap stands its copy down only for VoidQuest versions before 1.
----------------------------------------------------------------------
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function(self)
    self:UnregisterAllEvents()
    local M = _G.VoidMap
    if not (M and M.PART_MOVED and M.PART_MOVED.quest) then
        print("|cff00c7ffVoidQuest|r: the quest guide is part of |cff00c7ffVoidMap|r now (0.5 or newer). Install, update or turn on VoidMap to get it back; your quest data waits here until then.")
    elseif M.questHandedOver then
        C_Timer.After(9, function()
            print("|cff00c7ffVoidQuest|r: your quest data (learned quest givers, settings, legacy goals) is in |cff00c7ffVoidMap|r now; /vq works as before. Log in once on each character that used VoidQuest, then you can remove it.")
        end)
    end
end)
