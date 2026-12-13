local _, A=...
-- Diagnostic of static spell metadata, not an aura scan. No automatic enrollment.
local function read(fn,id,expected)
    if type(fn)~='function' then return 'unavailable' end
    local ok,v=pcall(fn,id)
    if not ok or not A:Public(v) then return 'unreadable' end
    if type(v)~=expected or v=='' then return 'none' end
    return tostring(v)
end
function A:ProbeSpell(id)
    if self:Locked() then self:Print('Spell probe is available outside combat.'); return end
    if not id or id<1 or id>2147483647 or id~=math.floor(id) then self:Print('Usage: /fbr probe <spell ID>'); return end
    local rank,spell=self:Resolve(id)
    self:Print('Spell '..id..': catalog='..(spell and (spell.name..' rank '..rank) or 'not listed'))
    local api=C_Spell or {}
    self:Print('Client name='..read(api.GetSpellName,id,'string')..'; subtext='..read(api.GetSpellSubtext,id,'string')..'; skill-line rank='..read(api.GetSpellSkillLineAbilityRank,id,'number'))
    local known=C_SpellBook and C_SpellBook.IsSpellKnown or IsSpellKnown
    self:Print('Known='..read(known,id,'boolean')..'. Metadata alone cannot confirm that a cast ID is the applied buff ID.')
end
