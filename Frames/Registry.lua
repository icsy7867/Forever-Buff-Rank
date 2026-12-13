local _, A = ...
A.Frames = {}
local R=A.Frames
function R.Unit(f, fallback)
    if not f then return end
    local u=f.displayedUnit
    if not A:Public(u) then return end
    if not u then u=f.unit end
    if not A:Public(u) then return end
    if not u then u=fallback end
    if A:Public(u) and type(u)=='string' and (u=='target' or u=='player' or u=='focus' or u:match('^party[1-4]$') or u:match('^raid%d+$')) then return u end
end
function R.Visible(f)
    if not f then return false end
    local ok,v=pcall(f.IsVisible,f)
    return ok and A:Public(v) and v==true
end
function R.Collect()
    local found={}
    local raid=IsInRaid()
    local function add(f,kind,fallback)
        if not f or not A:Public(f) or not R.Visible(f) then return end
        local u=R.Unit(f,fallback)
        if u then found[f]={unit=u,kind=kind,frame=f,fallback=fallback} end
    end
    add(TargetFrame,'target','target'); add(PlayerFrame,'player','player'); add(FocusFrame,'focus','focus')
    if not raid then
        for i=1,4 do
            local f=PartyFrame and (PartyFrame['MemberFrame'..i] or (PartyFrame.GetPartyMemberFrame and PartyFrame:GetPartyMemberFrame(i)))
            add(f or _G['PartyMemberFrame'..i],'party','party'..i)
        end
        for i=1,5 do add(_G['CompactPartyFrameMember'..i],'party') end
    end
    local kind=raid and 'raid' or 'party'
    for i=1,40 do add(_G['CompactRaidFrame'..i],kind) end
    for g=1,8 do for i=1,5 do add(_G['CompactRaidGroup'..g..'Member'..i],kind) end end
    -- Some builds use pooled frames: inspect only the group container tree.
    local function walk(f,depth)
        if not f or depth<0 or not R.Visible(f) then return end
        local u=R.Unit(f)
        if u and (u=='player' or u:match('^party') or u:match('^raid')) then
            local name=f.GetName and f:GetName()
            if A:Public(name) and type(name)=='string' and name:match('^Compact') and not name:find('Pet') then add(f,kind); return end
        end
        if depth>0 and f.GetChildren then for _,child in ipairs({f:GetChildren()}) do walk(child,depth-1) end end
    end
    walk(CompactRaidFrameContainer,3); walk(CompactPartyFrame,2)
    return found
end
