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
print('Class defaults, migration and rows tests passed')
