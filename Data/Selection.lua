local _, A = ...
local S={}; A.Selection=S
-- Class tokens are locale-independent. Defaults are deliberately limited to
-- persistent ranked healing/absorb auras, not every downrankable cast.
local presets={DRUID={rejuvenation=true,regrowth=true},PRIEST={renew=true,shield=true},SHAMAN={riptide=true}}
local classNames={DRUID='Druid',PRIEST='Priest',SHAMAN='Shaman',PALADIN='Paladin',MAGE='Mage',WARLOCK='Warlock',WARRIOR='Warrior',HUNTER='Hunter',ROGUE='Rogue'}
function S.Class()
    if UnitClass then local _,token=UnitClass('player'); return token end
end
function S.ClassName() return classNames[S.Class()] or 'Druid' end
function S.Defaults()
    local result={}; local preset=presets[S.Class()] or {}
    for _,spell in ipairs(A.catalog) do result[spell.key]={enabled=preset[spell.key]==true,source='inherit',maximum='show',visual=true} end
    return result
end
function S.PvPDefaults()
    local result=S.Defaults()
    local extras={DRUID={'mark','thorns'},PRIEST={'fortitude'},MAGE={'intellect'},PALADIN={'might','wisdom'},WARLOCK={'demonArmor'},SHAMAN={'lightning'}}
    for _,key in ipairs(extras[S.Class()] or {}) do result[key].enabled=true end
    return result
end
local function profileKey()
    local name,realm
    if UnitFullName then name,realm=UnitFullName('player') end
    if not name and UnitName then name,realm=UnitName('player') end
    if not realm or realm=='' then realm=GetRealmName and GetRealmName() end
    if name and realm then return realm..':'..name end
    return nil
end
local function legacyUnchanged(spells)
    -- v0.2.0 only enabled Rejuvenation. Exact old defaults are migrated;
    -- any changed enabled/source/maximum value is preserved.
    for _,spell in ipairs(A.catalog) do
        if spell.key~='riptide' then
            local p=spells[spell.key]
            if type(p)~='table' or p.enabled~=(spell.key=='rejuvenation') or p.source~='inherit' or p.maximum~='show' then return false end
        end
    end
    return true
end
function S.Init(db)
    local key=profileKey()
    local first=type(db.spellProfiles)~='table'
    if first then db.spellProfiles={} end
    local defaults=S.Defaults()
    local old=type(db.spells)=='table' and db.spells or nil
    local chosen=key and db.spellProfiles[key] or nil
    if type(chosen)~='table' then
        if key and S.pendingLegacy and not first then chosen=S.pendingLegacy
        elseif first and old and not legacyUnchanged(old) then chosen=old
        elseif not key and old and not first then chosen=old
        else chosen=defaults end
    end
    for _,spell in ipairs(A.catalog) do
        local p=chosen[spell.key]
        if type(p)~='table' then p={}; chosen[spell.key]=p end
        if type(p.enabled)~='boolean' then p.enabled=defaults[spell.key].enabled end
        if type(p.visual)~='boolean' then p.visual=true end
        if not ({inherit=true,mine=true,all=true})[p.source] then p.source='inherit' end
        if not ({show=true,learned=true,catalog=true})[p.maximum] then p.maximum='show' end
    end
    if not key and first and old and not legacyUnchanged(old) then S.pendingLegacy=chosen end
    if key then S.pendingLegacy=nil end
    S.profileKey=key
    db.spells=chosen
    if key then db.spellProfiles[key]=chosen end
end
function S.Commit(db,spells)
    db.spells=spells
    if S.profileKey then db.spellProfiles[S.profileKey]=spells end
end
function S.Own(p,s)
    if p.source=='mine' then return true elseif p.source=='all' then return false end
    return s.own
end
function S.LearnedMax(spell)
    if A:Locked() then return nil end
    local fn=C_SpellBook and C_SpellBook.IsSpellKnown or IsSpellKnown
    if not fn then return nil end
    for rank=#spell.ids,1,-1 do
        local ok,v=pcall(fn,spell.ids[rank])
        if not ok or not A:Public(v) or type(v)~='boolean' then return nil end
        if v then return rank end
    end
end
function S.Plan(s,spells,learned)
    local slots,base= {},0
    for _,spell in ipairs(A.catalog) do
        local p=spells[spell.key]
        if p and p.enabled then
            local own=S.Own(p,s)
            -- Never infer another caster's learned maximum. Unknown own max fails open.
            local excluded=p.maximum=='catalog' and #spell.ids or (p.maximum=='learned' and own and learned[spell.key] or nil)
            local split=s.spread or not own
            local count=0
            for rank,id in ipairs(spell.ids) do
                if rank~=excluded then
                    slots[#slots+1]={key=spell.key..'_'..rank,spell=spell,id=id,rank=rank,own=own,visual=p.visual~=false,suppressed=excluded~=nil,position=base+(split and count or 0)}
                    count=count+1
                end
            end
            if count>0 then base=base+(split and count or 1) end
        end
    end
    return slots,base
end
function S.Learned(spells)
    local result={}
    for _,spell in ipairs(A.catalog) do
        local p=spells[spell.key]
        if p and p.enabled and p.maximum=='learned' then result[spell.key]=S.LearnedMax(spell) end
    end
    return result
end
function S.Signature(slots)
    local parts={}
    for i,slot in ipairs(slots) do parts[i]=slot.id..'/'..slot.position..'/'..(slot.own and 'm' or 'a')..'/'..(slot.visual and 'v' or '-')..'/'..(slot.suppressed and 's' or '-') end
    return table.concat(parts,',')
end
