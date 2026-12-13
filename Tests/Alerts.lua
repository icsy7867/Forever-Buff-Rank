-- Mock rendering/reading and saved preferences, not secure client rendering.
local A={}; local function load(p) assert(loadfile(p))('ForeverBuffRanks',A) end
local locked=false; function InCombatLockdown() return locked end
function UnitClass() return 'Druid','DRUID' end
function UnitFullName() return 'Test','Realm' end
local guid='A'; function UnitGUID() return guid end
local friendly=true; function UnitExists() return true end; function UnitCanAssist() return friendly end; function UnitIsDeadOrGhost() return false end
local now=10; function GetTime() return now end
local secret={}; function issecretvalue(v) return v==secret end
local auras={}; local reads=0
C_UnitAuras={GetAuraDataByIndex=function(_,i) reads=reads+1; return auras[i] end}
STANDARD_TEXT_FONT='mock'; UIParent={}
local function widget()
    local f={shown=true,level=1,children={}}
    for _,k in ipairs({'SetSize','SetPoint','SetAllPoints','SetAlpha','SetColorTexture','SetHeight','SetWidth','SetTexture','SetDesaturated','ClearAllPoints','SetFont','SetTextColor','SetFrameStrata','SetIcon','SetDurationCooldown','SetHideCountdownNumbers'}) do f[k]=function() end end
    f.SetText=function(self,t) self.text=t end; f.SetFrameLevel=function(self,l) self.level=l end; f.GetFrameLevel=function(self) return self.level end
    f.Show=function(self) self.shown=true end; f.Hide=function(self) self.shown=false end; f.SetShown=function(self,v) self.shown=v end; f.IsShown=function(self) return self.shown end
    f.CreateTexture=function() return widget() end; f.CreateFontString=function() return widget() end
    f.SetUnit=function(self,u) self.unit=u end
    f.AddAuraSlot=function(self,key,filter,opts) assert(not locked); local b=widget(); opts.initializeFrame(b); self.children[key]=b end
    return f
end
function CreateFrame() return widget() end
load('Core.lua'); load('Data/SpellRanks.lua'); load('Data/Selection.lua'); load('Display/Layout.lua'); load('Display/Alerts.lua'); load('Engine/NativeSlots.lua')
A:InitDB(true); local V=A.Alerts; local s=A.db.target; assert(not s.missing and not s.lossFlash and not s.coverBorder)
assert(A.Selection.PvPDefaults().mark.enabled and A.Selection.PvPDefaults().thorns.enabled)
assert(not A.db.spells.mark.enabled); s.missing=true; s.lossFlash=true; s.coverBorder=true; s.unitBadge=true; s.rows=2
local slots=A.Selection.Plan(s,A.db.spells,{}); local p=V.Positions(slots); assert(p[0].ids[774] and p[0].ids[25299] and p[1].ids[8936] and not p[2])
A.db.spells.regrowth.visual=false; slots=A.Selection.Plan(s,A.db.spells,{}); assert(not V.Positions(slots)[1]); A.db.spells.regrowth.visual=true
local frame=widget(); A.Native.Refresh({[frame]={frame=frame,kind='target',unit='target'}})
local h=A.Native.hosts[frame]; assert(h.valid and h.slotCount==20 and h.alerts and h.alerts.badge.text=='T'); local v=h.alerts
assert(h.container.level>v.back.level and v.flash.level>h.container.level)
assert(V.UnitLabel('player')=='S' and V.UnitLabel('focus')=='F' and V.UnitLabel('party4')=='4' and V.UnitLabel('raid12')=='R12')
local function aura(id,expires,mine) return {spellId=id,expirationTime=expires,isFromPlayerOrPlayerPet=mine} end
auras={aura(774,25,true),aura(8936,24,false)}; V.Update(h); assert(v.back.shown and v.previous[0]==25 and not v.previous[1]); assert(not v.loss[0].shown)
auras={}; now=12; V.Update(h); assert(v.loss[0].shown and v.deadlines[0]==14)
now=15; V.Update(h); assert(not v.loss[0].shown)
-- Natural expiration, rank replacement, unknown aura values, and target change do not flash.
auras={aura(774,16,true)}; V.Update(h); now=16; auras={}; V.Update(h); assert(not v.loss[0].shown)
auras={aura(774,30,true)}; V.Update(h); auras={aura(1058,35,true)}; V.Update(h); assert(not v.loss[0].shown)
auras={aura(secret,35,true)}; V.Update(h); assert(not v.previous and not v.loss[0].shown)
auras={aura(774,30,true)}; V.Update(h); guid='B'; auras={}; V.Update(h); assert(not v.loss[0].shown)
-- Combat leaves missing backing visible without reading aura data; early-loss state is cleared.
auras={aura(774,35,true)}; V.Update(h); locked=true; local old=reads; auras={}; V.Update(h); assert(reads==old and v.back.shown and not v.loss[0].shown and not v.previous)
friendly=false; V.Update(h); assert(not v.back.shown and not v.flash.shown)
locked=false; friendly=true; V.Update(h); assert(not v.loss[0].shown)
-- Per-spell preferences migrate, and changing alert options changes slot signature.
A.db.spells.rejuvenation.visual=false; A:InitDB(false); assert(not A.db.spells.rejuvenation.visual)
-- Hidden maximums must not produce misleading missing warnings by default.
A.db.spells.rejuvenation.visual=true; A.db.spells.rejuvenation.maximum='catalog'
local planned=A.Selection.Plan(s,A.db.spells,{}); assert(planned[1].suppressed and not V.MissingAllowed(s,planned[1]))
s.missingSuppressed=true; assert(V.MissingAllowed(s,planned[1])); s.missingSuppressed=false
-- A self-only own-caster aura has no meaningful missing marker on another player.
A.db.spells.manaShield.enabled=true; A.Native.Refresh({[frame]={frame=frame,kind='target',unit='target'}})
h=A.Native.hosts[frame]; v=h.alerts; local manaPos
for pos,entry in pairs(v.positions) do if entry.slot.spell.key=='manaShield' then manaPos=pos end end
assert(manaPos and v.missingTiles[manaPos]); function UnitIsUnit() return false end; V.Update(h); assert(not v.missingTiles[manaPos].shown)
function UnitIsUnit() return true end; V.Update(h); assert(v.missingTiles[manaPos].shown)
print('Visual alert regression passed (mock UI, no secure combat reads)')
