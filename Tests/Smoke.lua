function UnitClass() return 'Druid','DRUID' end
function UnitFullName() return 'Test','Realm' end
-- Run from addon root: texlua Tests/Smoke.lua (or lua Tests/Smoke.lua).
local A={}; local function load(path) assert(loadfile(path))('ForeverBuffRanks',A) end
load('Core.lua'); load('Data/SpellRanks.lua'); load('Data/Selection.lua'); load('Display/Layout.lua')
A:InitDB(true)
assert(#A.spellIDs==11 and A:Resolve(774)==1 and A:Resolve(25299)==11)
assert(A:Resolve(417057)==nil and A:Resolve(nil)==nil)
assert(A.db.target.mode=='side' and A.db.party.mode=='side' and A.db.raid.mode=='side' and A.db.player.mode=='off')
assert(A.db.raid.size==18)
local s=A.db.target; assert(A:HasSide(s) and not A:HasSide(A.db.player))
s.mode='both'; s.x=42; A.db.focus.mode='overlay'; A.db.party.mode='off'; A:InitDB(false)
assert(s.mode=='side' and s.x==42 and A.db.focus.mode=='side' and A.db.party.mode=='off')
local x,y=A.Layout.SlotOffset(5,s); assert(x==0 and y==0)
s.own=false; x,y=A.Layout.SlotOffset(5,s); assert(x==4*(s.size+s.spacing) and y==0)
s.anchor='LEFT'; x,y=A.Layout.SlotOffset(2,s); assert(x==-(s.size+s.spacing) and y==0)
s.size=999; A:InitDB(false); assert(A.db.target.size==64)
print('Smoke tests passed')
