local _, A=...
local V={}; A.Alerts=V
local colors={WHITE={1,1,1},GOLD={1,.82,.2},GREEN={.3,1,.45},CYAN={.3,.9,1},RED={1,.25,.25}}
local function rgb(key) local c=colors[key] or colors.RED; return c[1],c[2],c[3] end
-- Draw inside the icon bounds so the opaque active icon completely covers a missing marker.
function V.Border(frame, color, layer, thickness)
    local t=thickness or 2
    local r,g,b=rgb(color)
    for _,side in ipairs({'TOP','BOTTOM','LEFT','RIGHT'}) do
        local tex=frame:CreateTexture(nil,layer or 'OVERLAY'); tex:SetColorTexture(r,g,b,1)
        if side=='TOP' or side=='BOTTOM' then
            tex:SetPoint(side..'LEFT',frame,side..'LEFT'); tex:SetPoint(side..'RIGHT',frame,side..'RIGHT'); tex:SetHeight(t)
        else
            tex:SetPoint('TOP'..side,frame,'TOP'..side); tex:SetPoint('BOTTOM'..side,frame,'BOTTOM'..side); tex:SetWidth(t)
        end
    end
end
function V.Signature(s)
    return table.concat({tostring(s.missing),s.missingOpacity,s.missingColor,tostring(s.missingMark),tostring(s.missingRankStrip),tostring(s.missingCombatOnly),tostring(s.coverBorder),s.coverColor,s.coverRank,tostring(s.unitBadge),tostring(s.lossFlash),s.flashSeconds},':')
end
function V.Positions(slots)
    local result={}
    for _,slot in ipairs(slots) do
        if slot.visual and not result[slot.position] then result[slot.position]={slot=slot,ids={}} end
        if slot.visual then local p=result[slot.position]; p.ids[slot.id]=true end
    end
    return result
end
function V.UnitLabel(unit)
    if unit=='player' then return 'S' elseif unit=='focus' then return 'F' elseif unit=='target' then return 'T' end
    local party=unit:match('^party(%d+)$'); if party then return party end
    local raid=unit:match('^raid(%d+)$'); if raid then return 'R'..raid end
    return '?'
end
local function publicCall(fn,...)
    if type(fn)~='function' then return nil end
    local ok,v=pcall(fn,...); if ok and A:Public(v) then return v end
end
function V.Eligible(unit)
    -- Fail closed if the client withholds unit eligibility; no secret comparisons.
    return publicCall(UnitExists,unit)==true and publicCall(UnitCanAssist,'player',unit)==true and publicCall(UnitIsDeadOrGhost,unit)==false
end
function V.Build(host,s,slots,unit)
    if not (s.missing or s.unitBadge or s.lossFlash) then return end
    local back=CreateFrame('Frame',nil,host); back:SetAllPoints(host); back:SetFrameLevel(host:GetFrameLevel()+1); back:Hide()
    local flash=CreateFrame('Frame',nil,host); flash:SetAllPoints(host); flash:SetFrameLevel(host:GetFrameLevel()+20); flash:Hide()
    local v={back=back,flash=flash,positions=V.Positions(slots),loss={},deadlines={},style=s}; host.alerts=v
    for pos,p in pairs(v.positions) do
        local x,y=A.Layout.PositionOffset(pos,s)
        if s.missing and host.missingLayerOK~=false and (s.missingRankStrip or (p.slot.own and not s.spread)) then
            v.hasMissing=true
            local tile=CreateFrame('Frame',nil,back); tile:SetSize(s.size,s.size); tile:SetPoint('CENTER',back,'CENTER',x,y); tile:SetAlpha(s.missingOpacity/100)
            local icon=tile:CreateTexture(nil,'ARTWORK'); icon:SetAllPoints(); icon:SetTexture(A:SpellIcon(p.slot.spell)); icon:SetDesaturated(true)
            V.Border(tile,s.missingColor,'OVERLAY')
            if s.missingMark then local mark=tile:CreateFontString(nil,'OVERLAY'); A.Layout.RankText(mark,s,'X'); mark:SetTextColor(rgb(s.missingColor)) end
        end
        if s.lossFlash then
            local tile=CreateFrame('Frame',nil,flash); tile:SetSize(s.size,s.size); tile:SetPoint('CENTER',flash,'CENTER',x,y)
            V.Border(tile,s.missingColor,'OVERLAY',3); tile:Hide(); v.loss[pos]=tile
        end
    end
    if s.unitBadge then
        local badge=flash:CreateFontString(nil,'OVERLAY'); badge:SetPoint('BOTTOM',flash,'TOP',0,2)
        badge:SetFont(STANDARD_TEXT_FONT,s.font,'OUTLINE'); badge:SetTextColor(1,.85,.3); badge:SetText(V.UnitLabel(unit)); v.badge=badge
    end
end
function V.Clear(host)
    local v=host.alerts; if not v then return end
    v.previous=nil; v.guid=nil; v.deadlines={}
    for _,tile in pairs(v.loss) do tile:Hide() end
end
function V.Bind(host,unit)
    local v=host.alerts; if not v then return end
    V.Clear(host); if v.badge then v.badge:SetText(V.UnitLabel(unit)) end
end
function V.Cover(button,s,slot)
    if s.coverBorder and slot.visual and slot.rank<=s.coverRank then V.Border(button,s.coverColor,'OVERLAY') end
end
-- Snapshot ONLY explicitly public aura fields outside restricted contexts.
-- A single unreadable field invalidates the sample, rather than guessing absence.
function V.Read(unit,positions)
    if A:Restricted() or not C_UnitAuras or not C_UnitAuras.GetAuraDataByIndex then return nil end
    local byID={}; for pos,p in pairs(positions) do for id in pairs(p.ids) do byID[id]={pos=pos,own=p.slot.own} end end
    local found={}
    for i=1,255 do
        local ok,aura=pcall(C_UnitAuras.GetAuraDataByIndex,unit,i,'HELPFUL')
        if not ok or not A:Public(aura) then return nil end
        if aura==nil then return found end
        if type(aura)~='table' then return nil end
        local id=aura.spellId; if not A:Public(id) or type(id)~='number' then return nil end
        local p=byID[id]
        if p then
            local mine=aura.isFromPlayerOrPlayerPet
            if p.own and (not A:Public(mine) or type(mine)~='boolean') then return nil end
            if not p.own or mine then
                local expiration=aura.expirationTime
                if not A:Public(expiration) or type(expiration)~='number' then return nil end
                found[p.pos]=math.max(found[p.pos] or 0,expiration)
            end
        end
    end
    return nil -- truncated scan is not evidence of removal
end
function V.EarlyLoss(previous,current,now)
    local result={}
    for pos,expiration in pairs(previous or {}) do
        if not current[pos] and expiration>0 and expiration-now>1 then result[pos]=true end
    end
    return result
end
function V.Update(host)
    local v=host.alerts; if not v then return end
    local unit=host.boundUnit
    local eligible=host.valid and not host.detached and host:IsShown() and unit and V.Eligible(unit)
    local preview=host.alertPreviewActive==true
    v.back:SetShown(eligible and v.hasMissing and (preview or (not host.previewActive and (not v.style.missingCombatOnly or A:Locked()))) or false)
    v.flash:SetShown(eligible and (preview or not host.previewActive) or false)
    if not eligible or host.previewActive or preview or not v.style.lossFlash or A:Restricted() then V.Clear(host); return end
    local guid=publicCall(UnitGUID,unit)
    if type(guid)~='string' then V.Clear(host); return end
    local ok,current=pcall(V.Read,unit,v.positions)
    if not ok or not current then V.Clear(host); return end
    local now=GetTime()
    if guid~=v.guid then V.Clear(host) end
    for pos in pairs(V.EarlyLoss(v.previous,current,now)) do v.deadlines[pos]=now+v.style.flashSeconds end
    v.previous=current; v.guid=guid
    for pos,tile in pairs(v.loss) do
        if current[pos] then v.deadlines[pos]=nil end
        local deadline=v.deadlines[pos]; tile:SetShown(deadline~=nil and deadline>now)
        if deadline and deadline<=now then v.deadlines[pos]=nil end
    end
end
