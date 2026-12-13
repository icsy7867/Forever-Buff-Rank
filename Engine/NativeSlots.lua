local _, A = ...
A.Native={hosts={},available=false}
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
    return table.concat({s.size,s.font,s.corner,tostring(s.own),tostring(s.spread),s.spacing,tostring(s.swipe),s.anchor,s.color,s.outline,s.wrap,s.rows,A.Selection.Signature(slots),A.Alerts and A.Alerts.Signature(s) or ''},':')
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
    host.detached=true; host:Hide()
    if A.Alerts then A.Alerts.Clear(host) end
end
function N.Refresh(found)
    if A:Locked() then return end
    N.Load()
    local plans={}
    local learned=A.Selection.Learned(A.db.spells)
    for _,kind in ipairs(A.kinds) do plans[kind]=A.Selection.Plan(A.db[kind],A.db.spells,learned) end
    for frame,host in pairs(N.hosts) do
        local d=found[frame]
        if not d or not A:HasSide(A.db[d.kind]) or #plans[d.kind]==0 then stop(host) end
    end
    for frame,d in pairs(found) do
        local s=A.db[d.kind]
        local slots=plans[d.kind]
        if A:HasSide(s) and #slots>0 then
            local sig=signature(s,slots)
            local host=N.hosts[frame]
            if host and host.signature~=sig then stop(host); N.hosts[frame]=nil; host=nil end
            if not host then
                host=CreateFrame('Frame',nil,UIParent); host:SetFrameStrata('HIGH'); host:Hide()
                host.signature=sig; host.slotCount=#slots; N.hosts[frame]=host
                host.preview=A.Layout.MakePreview(host,s,slots)
                local style={}; for k,v in pairs(s) do style[k]=v end
                local ok,err=pcall(createSlots,host,style,d.unit,slots)
                host.valid=ok
                if ok then
                    host.boundUnit=d.unit
                    if A.Alerts then A:Try('visual alert setup',A.Alerts.Build,host,style,slots,d.unit) end
                end
                if not ok then A:Error('native slot creation',err); stop(host); if host.container then pcall(host.container.Hide,host.container) end end
            end
            if host.valid or A.preview then
                local ok,err=pcall(function()
                    local geometry=table.concat({s.anchor,s.x,s.y,s.size,s.opacity},':')
                    if host.geometry~=geometry then A.Layout.Anchor(host,frame,s); host.geometry=geometry end
                    if host.valid and (host.boundUnit~=d.unit or host.detached) then host.container:SetUnit(d.unit); host.boundUnit=d.unit; host.detached=false; if A.Alerts then A.Alerts.Bind(host,d.unit) end end
                    host.kind=d.kind; host:Show()
                    local preview=A.preview==true
                    local alertPreview=A.alertPreview==true and host.alerts~=nil and host.alerts.hasMissing==true
                    if host.previewActive~=preview or host.alertPreviewActive~=alertPreview then
                        host.preview:SetShown(preview and not alertPreview)
                        if host.valid then host.container:SetShown(not preview and not alertPreview) end
                        host.previewActive=preview; host.alertPreviewActive=alertPreview
                    end
                end)
                if not ok then A:Error('native slot bind',err); stop(host) end
            else host:Hide() end
        end
    end
end
function N.CheckBindings()
    -- Do not inspect any aura widgets. Only check ordinary unit frame metadata.
    for frame,host in pairs(N.hosts) do
        if host.valid and host.boundUnit and host:IsShown() then
            local current=A.Frames.Unit(frame,host.boundUnit)
            if current~=host.boundUnit or not A.Frames.Visible(frame) then host:Hide() end
        elseif host.valid and host.boundUnit and A:Locked() and not host.detached and host.kind=='target' and A.Frames.Visible(frame) and A:HasSide(A.db.target) then
            -- Target token is stable even when the actual target changes.
            host:Show()
        end
    end
end
