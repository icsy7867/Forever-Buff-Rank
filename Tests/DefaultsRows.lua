-- Offline class defaults, per-character migration and column-major layout tests.
local A={}; local function load(p) assert(loadfile(p))('ForeverBuffRanks',A) end
local class,name='DRUID','DruidOne'
function UnitClass() return 'localized name',class end
function UnitFullName() return name,'Realm' end
load('Core.lua'); load('Data/SpellRanks.lua'); load('Data/Selection.lua'); load('Display/Layout.lua')
A:InitDB(true)
local S,L=A.Selection,A.Layout
assert(A.db.spells.rejuvenation.enabled and A.db.spells.regrowth.enabled)
local s=A.db.target; s.rows=2; local d=s.size+s.spacing
local function offset(pos,x,y) local a,b=L.PositionOffset(pos,s); assert(a==x and b==y) end
offset(0,0,0); offset(1,0,-d); offset(2,d,0); offset(3,d,-d)
s.anchor='LEFT'; offset(2,-d,0); s.anchor='TOP'; offset(1,0,d); offset(2,d,0); s.anchor='BOTTOM'; offset(1,0,-d)
s.rows=1; offset(1,d,0); s.rows=3; offset(2,0,-2*d); offset(3,d,0)
A.db.spells.regrowth.enabled=false
class,name='PRIEST','PriestOne'; A:InitDB(false); assert(A.db.spells.renew.enabled and A.db.spells.shield.enabled and not A.db.spells.rejuvenation.enabled)
local draft=S.Defaults(); draft.renew.enabled=false; S.Commit(A.db,draft)
class,name='SHAMAN','ShamanOne'; A:InitDB(false); assert(A.db.spells.riptide.enabled and not A.db.spells.lightning.enabled)
class,name='MAGE','MageOne'; A:InitDB(false); for _,p in pairs(A.db.spells) do assert(not p.enabled) end
class,name='DRUID','DruidOne'; A:InitDB(false); assert(A.db.spells.rejuvenation.enabled and not A.db.spells.regrowth.enabled)
class,name='PRIEST','PriestOne'; A:InitDB(false); assert(not A.db.spells.renew.enabled and A.db.spells.shield.enabled)
-- Legacy v0.2.0 untouched defaults migrate; customized values survive.
local legacy={}; for _,spell in ipairs(A.catalog) do if spell.key~='riptide' then legacy[spell.key]={enabled=spell.key=='rejuvenation',source='inherit',maximum='show'} end end
class,name='DRUID','DruidOne'; ForeverBuffRanksDB={spells=legacy,target={initialized=true,mode='side',wrap=3,anchor='RIGHT'}}; A:InitDB(false)
assert(A.db.spells.regrowth.enabled and A.db.target.rows==0 and A.db.target.wrap==3)
legacy.regrowth.source='mine'; ForeverBuffRanksDB={spells=legacy}; A:InitDB(false); assert(not A.db.spells.regrowth.enabled and A.db.spells.regrowth.source=='mine')
assert(A:Resolve(1239243)==3)
-- New settings migrate old spacing and support independent axes and centered groups.
ForeverBuffRanksDB={target={initialized=true,mode='side',spacing=7,rows=2}}; A:InitDB(false)
s=A.db.target; assert(s.spacingX==7 and s.spacingY==7)
s.spacingX=10; s.spacingY=2; s.alignment='CENTER'; local plan={{position=0},{position=1},{position=2}}
local style=L.Style(s,plan); local x,y=L.PositionOffset(1,style); assert(x==0 and y==-(s.size+2)/2)
x,y=L.PositionOffset(2,style); assert(x==s.size+10 and y==(s.size+2)/2)
local prior=A.db.focus.mode; A:CopyFrame('target','focus'); assert(A.db.focus.spacingX==10 and A.db.focus.mode==prior)
A:ResetFrame('focus'); assert(A.db.focus.spacingX==3 and A.db.focus.mode=='off')
print('Class defaults, migration and rows tests passed')
