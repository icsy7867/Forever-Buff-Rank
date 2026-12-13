function UnitClass() return 'Druid','DRUID' end
function UnitFullName() return 'Test','Realm' end
-- Pure selection, layout and migration regression tests.
local A={}; local function load(path) assert(loadfile(path))('ForeverBuffRanks',A) end
local locked=false; function InCombatLockdown() return locked end
load('Core.lua'); load('Data/SpellRanks.lua'); load('Data/Selection.lua'); load('Display/Layout.lua')
A:InitDB(true)
local seen,n={},0
for _,spell in ipairs(A.catalog) do
    assert(#spell.ids>1)
    for rank,id in ipairs(spell.ids) do
        assert(not seen[id]); seen[id]=true; n=n+1
        local r,f=A:Resolve(id); assert(r==rank and f==spell)
    end
end
assert(#A.catalog==17 and #A.classes==9)
local s=A.db.target; local p=A.db.spells; local S=A.Selection
assert(p.rejuvenation.enabled and p.regrowth.enabled); p.regrowth.enabled=false
local slots,positions=S.Plan(s,p,{})
assert(#slots==11 and positions==1 and slots[11].rank==11 and slots[11].position==0)
p.regrowth.enabled=true; slots,positions=S.Plan(s,p,{})
assert(#slots==20 and positions==2 and slots[12].position==1 and slots[12].rank==1)
p.regrowth.source='all'; slots,positions=S.Plan(s,p,{})
assert(#slots==20 and positions==10 and slots[12].position==1 and not slots[12].own and slots[20].position==9)
p.regrowth.maximum='catalog'; slots,positions=S.Plan(s,p,{})
assert(#slots==19 and positions==9 and slots[19].rank==8)
p.regrowth.maximum='learned'; slots=S.Plan(s,p,{regrowth=4}); assert(#slots==20) -- all caster: never use player's max
p.rejuvenation.maximum='learned'; slots=S.Plan(s,p,{rejuvenation=4}); assert(#slots==19 and slots[4].rank==5)
slots=S.Plan(s,p,{}); assert(#slots==20) -- no known rank: fail open
C_SpellBook={IsSpellKnown=function(id) return id==774 or id==1430 end}
assert(S.LearnedMax(A.catalog[1])==3)
locked=true; assert(S.LearnedMax(A.catalog[1])==nil); locked=false
C_SpellBook.IsSpellKnown=function() error('API failure') end; assert(S.LearnedMax(A.catalog[1])==nil)
p.rejuvenation.enabled=false; p.regrowth.enabled=false; slots,positions=S.Plan(s,p,{}); assert(#slots==0 and positions==0)
s.rows=0; s.wrap=3; s.anchor='RIGHT'; local x,y=A.Layout.PositionOffset(4,s); assert(x==s.size+s.spacing and y==-(s.size+s.spacing))
s.x=42; s.mode='side'; p.regrowth.enabled=true; p.regrowth.source='mine'; A:InitDB(false)
assert(s.x==42 and p.regrowth.enabled and p.regrowth.source=='mine' and not p.rejuvenation.enabled)
A:InitDB(true); assert(A.db.spells.rejuvenation.enabled and A.db.spells.regrowth.enabled)
print('Selection tests passed: '..#A.catalog..' families, '..n..' unique rank IDs')
