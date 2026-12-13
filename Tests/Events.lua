function UnitClass() return 'Druid','DRUID' end
function UnitFullName() return 'Test','Realm' end
-- Offline event/command regression; no client API or secure rendering validation.
local A, registered, scripts = {}, {}, {}
local locked, refreshes, checks = false, 0, 0
function InCombatLockdown() return locked end
function CreateFrame()
    return {RegisterEvent=function(_,e) registered[e]=true end,
        SetScript=function(_,e,fn) scripts[e]=fn end}
end
SlashCmdList={}
assert(loadfile('Core.lua'))('ForeverBuffRanks',A)
assert(loadfile('Data/SpellRanks.lua'))('ForeverBuffRanks',A)
assert(loadfile('Data/Selection.lua'))('ForeverBuffRanks',A)
A.Frames={Collect=function() return {} end}
A.Native={hosts={},Refresh=function() refreshes=refreshes+1 end,
    CheckBindings=function() checks=checks+1 end}
A.UI={Open=function() end,Update=function() end}
A.Print=function() end
assert(loadfile('Events.lua'))('ForeverBuffRanks',A)
scripts.OnEvent(nil,'ADDON_LOADED','ForeverBuffRanks')
scripts.OnEvent(nil,'PLAYER_LOGIN')
assert(not registered.UNIT_AURA)
scripts.OnUpdate(nil,.25); assert(refreshes==1 and checks==1)
A:Slash('target off'); assert(A.db.target.mode=='off')
A:Slash('target overlay'); assert(A.db.target.mode=='off')
A:Slash('target both'); assert(A.db.target.mode=='off')
A:Slash('target side'); assert(A.db.target.mode=='side')
A:Slash('targetonly'); assert(A.db.target.mode=='side' and A.db.party.mode=='off' and A.db.raid.mode=='off')
A:Slash('test'); assert(A.preview); A:Slash('test'); assert(not A.preview)
locked=true; scripts.OnEvent(nil,'PLAYER_REGEN_DISABLED'); scripts.OnUpdate(nil,.25); assert(refreshes==1 and checks==2)
locked=false; scripts.OnEvent(nil,'PLAYER_REGEN_ENABLED'); scripts.OnUpdate(nil,.25); assert(refreshes==2)
A:Slash('test'); assert(A.preview); locked=true; scripts.OnEvent(nil,'PLAYER_REGEN_DISABLED'); assert(not A.preview); A:Slash('test'); assert(not A.preview); locked=false
A:Slash('test'); scripts.OnUpdate(nil,31); assert(not A.preview)
A:RequestRefresh(true); local old=refreshes; scripts.OnUpdate(nil,.25); assert(refreshes==old); scripts.OnUpdate(nil,.4); assert(refreshes==old+1)
A:Slash('status'); A:Slash('reset'); assert(A.db.party.mode=='side')
print('Event and command tests passed')
