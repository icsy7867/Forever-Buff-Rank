local name,A=...
local f=CreateFrame('Frame')
A.found={}; A.pending=true
function A:RequestRefresh(debounce)
    self.pending=true
    if debounce then self.debounceRemaining=.6 else self.debounceRemaining=0 end
end
function A:StopPreview()
    if not self.preview and not self.alertPreview then return end
    self.preview=false; self.alertPreview=false; self.previewRemaining=nil
    if self.Native.CancelPreviews then self.Native.CancelPreviews() end
    self:SyncSettings(); self:RequestRefresh()
end
function A:TogglePreview(missing)
    if self:Locked() then self:Print('Preview is unavailable during combat.'); return end
    local active=missing and self.alertPreview or (not missing and self.preview)
    self:StopPreview()
    if not active then self.preview=not missing; self.alertPreview=missing; self.previewRemaining=30 end
    self:RequestRefresh(); self:SyncSettings()
end
function A:Perf()
    local n=self.Native; local active,slots,detached=0,0,0
    for _,h in pairs(n.hosts) do if h.valid and not h.detached then active=active+1; slots=slots+(h.slotCount or 0) elseif h.detached then detached=detached+1 end end
    self:Print(('active=%d; configured slots=%d; created=%d; retired=%d; detached cached=%d; successful slots created=%d; retries=%d; plan builds=%d; pending=%s'):format(active,slots,n.created or 0,n.retired or 0,detached,n.slotsCreated or 0,n.retries or 0,n.plansBuilt or 0,tostring(self.pending)))
end
function A:Refresh()
    if not self.ready or self:Locked() then return end
    local ok,found=pcall(self.Frames.Collect)
    if not ok then self:Error('frame discovery',found); return end
    self.found=found
    self:Try('native refresh',self.Native.Refresh,found)
    self.pending=false
end
function A:Status()
    self:Print('version '..self.version..'; combat='..tostring(self:Locked())..'; restricted='..tostring(self:Restricted())..'; preview='..tostring(self.preview==true))
    local n=0; for _,d in pairs(self.found) do n=n+1; local h=self.Native.hosts[d.frame]; self:Print(d.kind..' '..d.unit..' | '..self.db[d.kind].mode..' | native '..(h and h.valid and not h.detached and ('created ('..(h.slotCount or 0)..' slots)') or 'not active')) end
    self:Print('discovered frames='..n); self:Perf()
    if self.Options then self:Print('AddOns settings category='..(self.Options.category and 'registered' or 'unavailable')) end
    if self.Alerts then local count=0; for _,h in pairs(self.Native.hosts) do if h.valid and not h.detached and h.alerts and h.alerts.hasMissing then count=count+1 end end; self:Print('frames with missing icon backing='..count) end
    if self.catalog then
        local list={}; for _,spell in ipairs(self.catalog) do if self.db.spells[spell.key].enabled then list[#list+1]=spell.name end end
        self:Print('selected spells: '..(#list>0 and table.concat(list,', ') or 'none'))
    end
    for _,kind in ipairs(self.kinds) do local s=self.db[kind]; self:Print(kind..' mode='..s.mode..'; missing='..tostring(s.missing)..'; early loss='..tostring(s.lossFlash)) end
    for where,err in pairs(self.errors) do self:Print(where..': '..err) end
end
function A:Slash(msg)
    msg=(msg or ''):lower():match('^%s*(.-)%s*$')
    if msg=='' then self.UI.Open()
    elseif msg=='alerts' and self.AlertUI then self.AlertUI.Open()
    elseif msg=='alerttest' and self.Alerts then self:TogglePreview(true)
    elseif msg=='spells' and self.SpellUI then self.SpellUI.Open()
    elseif msg:match('^probe%s+%d+$') and self.ProbeSpell then self:ProbeSpell(tonumber(msg:match('%d+$')))
    elseif msg=='probe' and self.ProbeSpell then self:ProbeSpell(nil)
    elseif msg=='status' then self:Status()
    elseif msg=='test' then self:TogglePreview(false)
    elseif msg=='perf' then self:Perf()
    elseif msg=='errors' then if not next(self.errors) then self:Print('No recorded errors.') else for where,err in pairs(self.errors) do self:Print(where..': '..err) end end
    elseif msg=='refresh' then if self.Native.Retry then self.Native.Retry() end; self:RequestRefresh(); self:Print('Refresh requested')
    elseif msg=='debug' then self.debug=not self.debug; self:Print('Debug '..(self.debug and 'on' or 'off'))
    elseif msg=='reset' and StaticPopup_Show and not self.confirmReset then StaticPopup_Show('FBR_RESET_CONFIRM')
    elseif msg=='reset' then self.confirmReset=nil; self:StopPreview(); if self.SpellUI and self.SpellUI.panel then self.SpellUI.panel:Hide() end; self:InitDB(true); self.preview=false; self.alertPreview=false; self:RequestRefresh(); self.UI.Update(); if self.AlertUI then self.AlertUI.Update() end; self:Print('Settings reset')
    elseif msg=='targetonly' then for _,kind in ipairs(self.kinds) do self.db[kind].mode=kind=='target' and 'side' or 'off' end; self:RequestRefresh(); self:SyncSettings(); self:Print('Target-only side indicators enabled')
    else
        local kind,mode=msg:match('^(%a+)%s+(%a+)$')
        if kind and self.db[kind] and ({off=true,side=true})[mode] then self.db[kind].mode=mode; self:RequestRefresh(); self:SyncSettings(); self:Print(kind..' = '..mode)
        else self:Print('/fbr [spells|alerts|alerttest|probe <id>|status|perf|errors|test|refresh|debug|reset|targetonly|target/party/raid/player/focus off/side]') end
    end
end
if StaticPopupDialogs then StaticPopupDialogs.FBR_RESET_CONFIRM={text='Reset Forever Buff Ranks settings for this character and all shared frame preferences?',button1='Reset',button2='Cancel',OnAccept=function() A.confirmReset=true; A:Slash('reset') end,timeout=0,whileDead=true,hideOnEscape=true} end
f:RegisterEvent('ADDON_LOADED'); f:RegisterEvent('PLAYER_LOGIN'); f:RegisterEvent('PLAYER_ENTERING_WORLD'); f:RegisterEvent('PLAYER_REGEN_DISABLED'); f:RegisterEvent('PLAYER_REGEN_ENABLED'); f:RegisterEvent('PLAYER_TARGET_CHANGED'); f:RegisterEvent('PLAYER_FOCUS_CHANGED'); f:RegisterEvent('GROUP_ROSTER_UPDATE'); f:RegisterEvent('CVAR_UPDATE'); f:RegisterEvent('SPELLS_CHANGED')
f:SetScript('OnEvent',function(_,event,arg)
    if event=='ADDON_LOADED' and arg==name then
        A:InitDB(); SLASH_FOREVERBUFFRANKS1='/fbr'; SlashCmdList.FOREVERBUFFRANKS=function(msg) A:Slash(msg) end
    elseif event=='PLAYER_LOGIN' then
        if not A.Selection.profileKey then A.Selection.Init(A.db) end
        A.ready=true; if A.Options then A:Try('settings registration',A.Options.Register) end; A:RequestRefresh(); A:Print('Loaded. /fbr for settings; /fbr status for diagnostics.')
    elseif not A.ready then return
    elseif event=='PLAYER_REGEN_DISABLED' then A:StopPreview(); if A.Alerts then for _,h in pairs(A.Native.hosts) do A.Alerts.Clear(h) end end; A.UI.Update(); if A.AlertUI then A.AlertUI.Update() end; if A.SpellUI then A.SpellUI.Update() end
    elseif event=='PLAYER_REGEN_ENABLED' then if A.Options then A:Try('settings registration',A.Options.Register) end; A:RequestRefresh(); A.UI.Update(); if A.AlertUI then A.AlertUI.Update() end; if A.SpellUI then A.SpellUI.Update() end
    else
        if event=='SPELLS_CHANGED' or event=='PLAYER_ENTERING_WORLD' then A.Native.learned=nil end
        if A.Alerts and (event=='PLAYER_TARGET_CHANGED' or event=='PLAYER_FOCUS_CHANGED' or event=='GROUP_ROSTER_UPDATE' or event=='PLAYER_ENTERING_WORLD') then
            for _,h in pairs(A.Native.hosts) do
                if event=='PLAYER_ENTERING_WORLD' or (event=='PLAYER_TARGET_CHANGED' and h.kind=='target') or (event=='PLAYER_FOCUS_CHANGED' and h.kind=='focus') or (event=='GROUP_ROSTER_UPDATE' and (h.kind=='party' or h.kind=='raid')) then A.Alerts.Clear(h) end
            end
        end
        A:RequestRefresh()
    end
end)
local elapsed,full=0,0
f:SetScript('OnUpdate',function(_,dt)
    if not A.ready then return end
    elapsed=elapsed+dt; full=full+dt
    A.debounceRemaining=math.max(0,(A.debounceRemaining or 0)-dt)
    if A.previewRemaining then A.previewRemaining=A.previewRemaining-dt; if A.previewRemaining<=0 then A:StopPreview() end end
    if elapsed<.25 then return end; elapsed=0
    A:Try('binding visibility',A.Native.CheckBindings)
    if A.Alerts then for _,h in pairs(A.Native.hosts) do if h.alerts and h.valid and not h.detached then A:Try('visual alert update',A.Alerts.Update,h) end end end
    if A:Locked() then return end
    if (A.pending and A.debounceRemaining<=0) or (not A.pending and full>=5) then
        full=0; A:Refresh()
        if A.debug then A:Print('Frame refresh') end
    end
end)
