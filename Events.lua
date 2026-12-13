local name,A=...
local f=CreateFrame('Frame')
A.found={}; A.pending=true
function A:RequestRefresh() self.pending=true end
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
    self:Print('discovered frames='..n)
    if self.catalog then
        local list={}; for _,spell in ipairs(self.catalog) do if self.db.spells[spell.key].enabled then list[#list+1]=spell.name end end
        self:Print('selected spells: '..(#list>0 and table.concat(list,', ') or 'none'))
    end
    for _,kind in ipairs(self.kinds) do self:Print(kind..' mode='..self.db[kind].mode) end
    for where,err in pairs(self.errors) do self:Print(where..': '..err) end
end
function A:Slash(msg)
    msg=(msg or ''):lower():match('^%s*(.-)%s*$')
    if msg=='' then self.UI.Open()
    elseif msg=='spells' and self.SpellUI then self.SpellUI.Open()
    elseif msg:match('^probe%s+%d+$') and self.ProbeSpell then self:ProbeSpell(tonumber(msg:match('%d+$')))
    elseif msg=='probe' and self.ProbeSpell then self:ProbeSpell(nil)
    elseif msg=='status' then self:Status()
    elseif msg=='test' then self.preview=not self.preview; self:Print('Preview '..(self.preview and 'on (sample ranks)' or 'off')); self:RequestRefresh()
    elseif msg=='refresh' then self:RequestRefresh(); self:Print('Refresh requested')
    elseif msg=='debug' then self.debug=not self.debug; self:Print('Debug '..(self.debug and 'on' or 'off'))
    elseif msg=='reset' then if self.SpellUI and self.SpellUI.panel then self.SpellUI.panel:Hide() end; self:InitDB(true); self.preview=false; self:RequestRefresh(); self.UI.Update(); self:Print('Settings reset')
    elseif msg=='targetonly' then for _,kind in ipairs(self.kinds) do self.db[kind].mode=kind=='target' and 'side' or 'off' end; self:RequestRefresh(); self.UI.Update(); self:Print('Target-only side indicators enabled')
    else
        local kind,mode=msg:match('^(%a+)%s+(%a+)$')
        if kind and self.db[kind] and ({off=true,side=true})[mode] then self.db[kind].mode=mode; self:RequestRefresh(); self.UI.Update(); self:Print(kind..' = '..mode)
        else self:Print('/fbr [spells|probe <id>|status|test|refresh|debug|reset|targetonly|target/party/raid/player/focus off/side]') end
    end
end
f:RegisterEvent('ADDON_LOADED'); f:RegisterEvent('PLAYER_LOGIN'); f:RegisterEvent('PLAYER_ENTERING_WORLD'); f:RegisterEvent('PLAYER_REGEN_DISABLED'); f:RegisterEvent('PLAYER_REGEN_ENABLED'); f:RegisterEvent('PLAYER_TARGET_CHANGED'); f:RegisterEvent('PLAYER_FOCUS_CHANGED'); f:RegisterEvent('GROUP_ROSTER_UPDATE'); f:RegisterEvent('CVAR_UPDATE'); f:RegisterEvent('SPELLS_CHANGED')
f:SetScript('OnEvent',function(_,event,arg)
    if event=='ADDON_LOADED' and arg==name then
        A:InitDB(); SLASH_FOREVERBUFFRANKS1='/fbr'; SlashCmdList.FOREVERBUFFRANKS=function(msg) A:Slash(msg) end
    elseif event=='PLAYER_LOGIN' then
        if not A.Selection.profileKey then A.Selection.Init(A.db) end
        A.ready=true; A:RequestRefresh(); A:Print('Loaded. /fbr for settings; /fbr status for diagnostics.')
    elseif not A.ready then return
    elseif event=='PLAYER_REGEN_DISABLED' then A.UI.Update(); if A.SpellUI then A.SpellUI.Update() end
    elseif event=='PLAYER_REGEN_ENABLED' then A:RequestRefresh(); A.UI.Update(); if A.SpellUI then A.SpellUI.Update() end
    else A:RequestRefresh() end
end)
local elapsed,full=0,0
f:SetScript('OnUpdate',function(_,dt)
    if not A.ready then return end
    elapsed=elapsed+dt; full=full+dt
    if elapsed<.25 then return end; elapsed=0
    A:Try('binding visibility',A.Native.CheckBindings)
    if A:Locked() then return end
    if A.pending or full>=1.5 then
        full=0; A:Refresh()
        if A.debug then A:Print('Frame refresh') end
    end
end)
