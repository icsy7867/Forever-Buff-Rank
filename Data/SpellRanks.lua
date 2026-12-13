local _, A = ...
-- Ordinary rank chains from ForeverDB. Each index is a rank, never a character level.
-- Add only verified applied aura IDs; cast IDs may differ for some spells.
A.catalog = {
    {key='rejuvenation',class='Druid',name='Rejuvenation',ids={774,1058,1430,2090,2091,3627,8910,9839,9840,9841,25299}},
    {key='regrowth',class='Druid',name='Regrowth',ids={8936,8938,8939,8940,8941,9750,9856,9857,9858}},
    {key='mark',class='Druid',name='Mark of the Wild',ids={1126,5232,6756,5234,8907,9884,9885}},
    {key='thorns',class='Druid',name='Thorns',ids={467,782,1075,8914,9756,9910}},
    {key='renew',class='Priest',name='Renew',ids={139,6074,6075,6076,6077,6078,10927,10928,10929,25315}},
    {key='shield',class='Priest',name='Power Word: Shield',ids={17,592,600,3747,6065,6066,10898,10899,10900,10901}},
    {key='fortitude',class='Priest',name='Power Word: Fortitude',ids={1243,1244,1245,2791,10937,10938}},
    {key='might',class='Paladin',name='Blessing of Might',ids={19740,19834,19835,19836,19837,19838,25291}},
    {key='wisdom',class='Paladin',name='Blessing of Wisdom',ids={19742,19850,19852,19853,19854,25290}},
    {key='riptide',class='Shaman',name='Riptide',ids={408521,1239242,1239243}},
    {key='lightning',class='Shaman',name='Lightning Shield',ids={324,325,905,945,8134,10431,10432}},
    {key='intellect',class='Mage',name='Arcane Intellect',ids={1459,1460,1461,10156,10157}},
    {key='manaShield',class='Mage',name='Mana Shield',ids={1463,8494,8495,10191,10192,10193}},
    {key='demonArmor',class='Warlock',name='Demon Armor',ids={706,1086,11733,11734,11735}},
    {key='battleShout',class='Warrior',name='Battle Shout',ids={6673,5242,6192,11549,11550,11551,25289}},
    {key='hawk',class='Hunter',name='Aspect of the Hawk',ids={13165,14318,14319,14320,14321,14322,25296}},
    {key='slice',class='Rogue',name='Slice and Dice',ids={5171,6774}},
}
local selfOnly={lightning=true,manaShield=true,demonArmor=true,hawk=true,slice=true}
for _,spell in ipairs(A.catalog) do spell.selfOnly=selfOnly[spell.key]==true end
A.classes={'Druid','Priest','Paladin','Shaman','Mage','Warlock','Warrior','Hunter','Rogue'}
A.byKey={}; A.ranks={}; A.familyByID={}
for _,spell in ipairs(A.catalog) do
    A.byKey[spell.key]=spell
    for rank,id in ipairs(spell.ids) do A.ranks[id]=rank; A.familyByID[id]=spell end
end
A.spellIDs=A.catalog[1].ids -- legacy alias for smoke tests / integrations
A.fallbackIcon='Interface\\Icons\\Spell_Nature_Rejuvenation'
function A:Resolve(id)
    if self:Public(id) and type(id)=='number' then return self.ranks[id],self.familyByID[id] end
end
local icons={}
function A:SpellIcon(spell)
    if icons[spell.key] then return icons[spell.key] end
    if C_Spell and C_Spell.GetSpellTexture then
        local ok,icon=pcall(C_Spell.GetSpellTexture,spell.ids[1])
        if ok and self:Public(icon) and (type(icon)=='number' or type(icon)=='string') then icons[spell.key]=icon; return icon end
    end
    return spell.key=='rejuvenation' and self.fallbackIcon or 134400
end
