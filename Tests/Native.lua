function UnitClass() return 'Druid','DRUID' end
function UnitFullName() return 'Test','Realm' end
-- Mock native widget calls: validates planning/initialization only, not secure WoW behavior.
local A={}; local function load(path) assert(loadfile(path))('ForeverBuffRanks',A) end
local locked=false; function InCombatLockdown() return locked end
STANDARD_TEXT_FONT='mock'; UIParent={}; local containers={}; local created=0
local function frame()
    local f={shown=true,slots={}}
    for _,name in ipairs({'SetFrameStrata','SetColorTexture','SetAllPoints','SetSize','ClearAllPoints','SetPoint','SetAlpha','SetIcon','SetDurationCooldown','SetHideCountdownNumbers','SetTexture','SetFont','SetTextColor'}) do f[name]=function() end end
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
-- Restore a correctly bound non-target frame in combat without rebuilding or changing its native unit.
A.db.spells.rejuvenation.enabled=true; A.db.focus.mode='side'
local focus=frame(); local token='focus'; local visible=true
A.Frames={Unit=function() return token end,Visible=function() return visible end}
local focusFound={[focus]={frame=focus,kind='focus',unit='focus'}}
A.Native.Refresh(focusFound); local fh=A.Native.hosts[focus]; assert(fh.valid and not fh.preview)
local count=created; local planCount=A.Native.plansBuilt; A.Native.Refresh(focusFound); assert(created==count and A.Native.plansBuilt==planCount)
locked=true; visible=false; A.Native.CheckBindings(); assert(not fh.shown)
visible=true; A.Native.CheckBindings(); assert(fh.shown and created==count)
token='party1'; A.Native.CheckBindings(); assert(not fh.shown); token='focus'; A.Native.CheckBindings(); assert(fh.shown)
locked=false; A.preview=true; A.Native.Refresh(focusFound); assert(fh.preview.shown and fh.container.shown)
locked=true; A.preview=false; A.Native.CancelPreviews(); assert(not fh.preview.shown and fh.container.shown)
locked=false
-- Bound retries for temporary initialization failure, and explicit recovery.
local clock=100; function GetTime() return clock end
local original=CreateFrame; local failures=0
function CreateFrame(kind,...) if kind=='AuraContainer' and failures<3 then failures=failures+1; error('mock creation failure') end return original(kind,...) end
local failed=frame(); local fd={[failed]={frame=failed,kind='target',unit='target'}}
A.Print=function() end; A.Native.Refresh(fd); assert(not A.Native.hosts[failed].valid and failures==1)
clock=104; A.Native.Refresh(fd); assert(failures==1)
clock=105; A.Native.Refresh(fd); assert(failures==2)
clock=115; A.Native.Refresh(fd); assert(failures==3)
clock=200; A.Native.Refresh(fd); assert(not A.Native.hosts[failed].valid)
A.Native.Retry(); A.Native.Refresh(fd); assert(A.Native.hosts[failed].valid)
print('Native mock regression passed')
