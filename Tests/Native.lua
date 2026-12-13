function UnitClass() return 'Druid','DRUID' end
function UnitFullName() return 'Test','Realm' end
-- Mock native widget calls: validates planning/initialization only, not secure WoW behavior.
local A={}; local function load(path) assert(loadfile(path))('ForeverBuffRanks',A) end
local locked=false; function InCombatLockdown() return locked end
STANDARD_TEXT_FONT='mock'; UIParent={}; local containers={}; local created=0
local function frame()
    local f={shown=true,slots={}}
    for _,name in ipairs({'SetFrameStrata','SetAllPoints','SetSize','ClearAllPoints','SetPoint','SetAlpha','SetIcon','SetDurationCooldown','SetHideCountdownNumbers','SetTexture','SetFont','SetTextColor'}) do f[name]=function() end end
    f.SetText=function(self,t) self.text=t end
    f.Hide=function(self) self.shown=false end; f.Show=function(self) self.shown=true end
    f.SetShown=function(self,v) self.shown=v end; f.IsShown=function(self) return self.shown end
    f.SetUnit=function(self,u) self.unit=u end
    f.CreateTexture=function() return frame() end; f.CreateFontString=function() local a=frame(); f.label=a; return a end
    f.AddAuraSlot=function(self,k,filter,opts)
        assert(not locked and not self.slots[k]); local b=frame(); opts.initializeFrame(b)
        self.slots[k]={filter=filter,opts=opts,button=b}
    end
    return f
end
function CreateFrame(kind)
    local f=frame(); created=created+1
    if kind=='AuraContainer' then containers[#containers+1]=f end
    return f
end
load('Core.lua'); load('Data/SpellRanks.lua'); load('Data/Selection.lua'); load('Display/Layout.lua'); load('Engine/NativeSlots.lua')
A:InitDB(true); A.db.spells.regrowth.enabled=false; local target=frame(); local found={[target]={kind='target',frame=target,unit='target'}}
A.Native.Refresh(found); local h=A.Native.hosts[target]; assert(h.valid and h.slotCount==11 and #containers==1)
assert(h.container.slots.rejuvenation_3.button.label.text=='3')
assert(h.container.slots.rejuvenation_3.filter=='HELPFUL|PLAYER')
local before=created; A.Native.Refresh(found); assert(before==created)
A.db.spells.regrowth.enabled=true; A.db.spells.regrowth.source='all'; locked=true; A.Native.Refresh(found); assert(before==created)
locked=false; A.Native.Refresh(found); assert(h.detached and not h.shown and h.container.unit==nil)
h=A.Native.hosts[target]; assert(h.valid and h.slotCount==20 and #containers==2)
assert(h.container.slots.regrowth_3.filter=='HELPFUL' and h.container.slots.regrowth_3.opts.candidateFilters.includeSpellIDs[8939])
assert(h.container.slots.regrowth_9.button.label.text=='9')
A.db.spells.regrowth.enabled=false; A.db.spells.rejuvenation.enabled=false; A.Native.Refresh(found); assert(h.detached and not h.shown)
print('Native mock regression passed')
