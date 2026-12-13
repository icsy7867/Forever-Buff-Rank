local _, A = ...
A.Native={hosts={},available=false,created=0,retired=0,slotsCreated=0,retries=0,plansBuilt=0}
local N=A.Native
function N.Load()
    if N.available then return true end
    if C_AddOns and C_AddOns.LoadAddOn then
        local ok,err=pcall(C_AddOns.LoadAddOn,'Blizzard_AuraContainer')
        if not ok then A:Error('load aura module',err) end
    end
    N.available=true -- actual widget creation is feature-tested below
    return true
end
local function signature(s,slots)
    return table.concat({s.size,s.font,s.corner,tostring(s.own),tostring(s.spread),s.spacingX,s.spacingY,s.alignment,s.rankX,s.rankY,tostring(s.swipe),s.anchor,s.color,s.outline,s.wrap,s.rows,A.Selection.Signature(slots),A.Alerts and A.Alerts.Signature(s) or ''},':')
end
local function createSlots(host,s,unit,slots)
    local container=CreateFrame('AuraContainer',nil,host,'CustomAuraContainerTemplate')
    host.container=container
    container:SetAllPoints(host)
    if A.Alerts and s.missing then
        local ok,err=pcall(function() container:SetFrameLevel(host:GetFrameLevel()+5) end)
        host.missingLayerOK=ok
        if not ok then A:Error('missing icon layer',err) end
    end
    container:SetUnit(unit)
    for _,slot in ipairs(slots) do
        local rankNumber,id=slot.rank,slot.id
        local x,y=A.Layout.PositionOffset(slot.position,s)
        container:AddAuraSlot(slot.key,slot.own and 'HELPFUL|PLAYER' or 'HELPFUL',{
            candidateFilters={includeSpellIDs={[id]=true}},
            initializeFrame=function(button)
                -- All configuration is done before the button becomes forbidden.
                button:SetSize(s.size,s.size)
                button:SetPoint('CENTER',container,'CENTER',x,y)
                local icon=button:CreateTexture(nil,'ARTWORK'); icon:SetAllPoints(button)
                button:SetIcon(icon)
                if s.swipe and button.SetDurationCooldown then
                    local cd=CreateFrame('Cooldown',nil,button,'CooldownFrameTemplate'); cd:SetAllPoints(button)
                    if cd.SetHideCountdownNumbers then cd:SetHideCountdownNumbers(true) end
                    button:SetDurationCooldown(cd)
                end
                local label=button:CreateFontString(nil,'OVERLAY',nil,7)
                A.Layout.RankText(label,s,rankNumber)
                if A.Alerts and s.coverBorder then A:Try('low-rank border',A.Alerts.Cover,button,s,slot) end
            end,
        })
    end
end
local function stop(host)
    if host.container and not host.detached then pcall(host.container.SetUnit,host.container,nil) end
    host.detached=true; host.previewActive=false; host.alertPreviewActive=false; host:Hide(); if host.preview then host.preview:Hide() end; if host.missingPreview then host.missingPreview:Hide() end
    if A.Alerts then A.Alerts.Clear(host) end
end
function N.Plans()
    -- Only planning-relevant values enter the cache key. The learned rank cache is
    -- invalidated by spellbook changes or explicit refresh.
    local parts={}
    for _,spell in ipairs(A.catalog) do local p=A.db.spells[spell.key]; parts[#parts+1]=table.concat({spell.key,tostring(p.enabled),p.source,p.maximum,tostring(p.visual)},'/') end
    for _,kind in ipairs(A.kinds) do local s=A.db[kind]; parts[#parts+1]=kind..tostring(s.own)..tostring(s.spread) end
    local key=table.concat(parts,':')
    if key~=N.planKey or not N.learned then
        N.learned=A.Selection.Learned(A.db.spells); N.plans={}; N.plansBuilt=N.plansBuilt+1
        for _,kind in ipairs(A.kinds) do N.plans[kind]=A.Selection.Plan(A.db[kind],A.db.spells,N.learned) end
        N.planKey=key
    end
    return N.plans
end
function N.CancelPreviews()
    for _,h in pairs(N.hosts) do
        if h.preview then h.preview:Hide() end
        if h.missingPreview then h.missingPreview:Hide() end
        h.previewActive=false; h.alertPreviewActive=false
    end
end
function N.Retry()
    for _,h in pairs(N.hosts) do if not h.valid then h.attempts=0; h.retryAt=0 end end
    N.planKey=nil; N.learned=nil
end
function N.Refresh(found)
    if A:Locked() then return end
    N.Load()
    local plans=N.Plans()
    local now=GetTime and GetTime() or 0
    for frame,host in pairs(N.hosts) do
        local d=found[frame]
        if not host.detached and (not d or not A:HasSide(A.db[d.kind]) or #plans[d.kind]==0) then stop(host) end
    end
    for frame,d in pairs(found) do
        local s=A.db[d.kind]
        local slots=plans[d.kind]
        if A:HasSide(s) and #slots>0 then
            local sig=signature(s,slots)
            local host=N.hosts[frame]
            local attempts=0
            if host and host.signature~=sig then stop(host); N.retired=N.retired+1; N.hosts[frame]=nil; host=nil end
            if host and not host.valid and (host.attempts or 1)<3 and now>=(host.retryAt or math.huge) then
                attempts=host.attempts or 1; stop(host); N.retired=N.retired+1; N.retries=N.retries+1; N.hosts[frame]=nil; host=nil
            end
            if not host then
                host=CreateFrame('Frame',nil,UIParent); host:SetFrameStrata('HIGH'); host:Hide()
                host.signature=sig; host.slotCount=#slots; N.hosts[frame]=host
                N.created=N.created+1; host.attempts=attempts+1; host.retryAt=now+5*host.attempts
                local style=A.Layout.Style(s,slots); host.style=style; host.slots=slots
                local ok,err=pcall(createSlots,host,style,d.unit,slots)
                host.valid=ok
                if ok then
                    N.slotsCreated=N.slotsCreated+#slots; host.boundUnit=d.unit
                    if A.Alerts then A:Try('visual alert setup',A.Alerts.Build,host,style,slots,d.unit) end
                end
                if not ok then A:Error('native slot creation',err); stop(host); if host.container then pcall(host.container.Hide,host.container) end end
            end
            if host.valid then
                local ok,err=pcall(function()
                    local geometry=table.concat({s.anchor,s.x,s.y,s.size,s.opacity,s.alignment},':')
                    if host.geometry~=geometry then A.Layout.Anchor(host,frame,s); host.geometry=geometry end
                    if host.valid and (host.boundUnit~=d.unit or host.detached) then host.container:SetUnit(d.unit); host.boundUnit=d.unit; host.detached=false; if A.Alerts then A.Alerts.Bind(host,d.unit) end end
                    host.kind=d.kind; host.fallback=d.fallback; host:Show()
                    local preview=A.preview==true
                    local alertPreview=A.alertPreview==true and host.alerts~=nil and host.alerts.hasMissing==true
                    if preview and not host.preview then host.preview=A.Layout.MakePreview(host,host.style,host.slots) end
                    if alertPreview and not host.missingPreview then host.missingPreview=A.Layout.MakePreview(host,host.style,host.slots,true) end
                    if host.preview and host.previewActive~=preview then host.preview:SetShown(preview and not alertPreview) end
                    if host.missingPreview and host.alertPreviewActive~=alertPreview then host.missingPreview:SetShown(alertPreview) end
                    host.previewActive=preview; host.alertPreviewActive=alertPreview
                end)
                if not ok then A:Error('native slot bind',err); host.valid=false; host.retryAt=now+5; stop(host) end
            else host:Hide() end
        end
    end
end
function N.CheckBindings()
    -- Only ordinary host visibility is changed during combat, never native slots.
    for frame,host in pairs(N.hosts) do
        if host.valid and not host.detached and host.boundUnit then
            local fallback=host.fallback
            local current=A.Frames.Unit(frame,fallback)
            local visible=current==host.boundUnit and A.Frames.Visible(frame) and A:HasSide(A.db[host.kind])
            if visible and not host:IsShown() then host:Show()
            elseif not visible and host:IsShown() then host:Hide(); if A.Alerts then A.Alerts.Clear(host) end end
        end
    end
end
