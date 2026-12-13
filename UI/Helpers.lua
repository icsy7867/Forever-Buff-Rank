local _,A=...
local H={}; A.Helpers=H
function H.Tooltip(widget,description)
    if not GameTooltip then return end
    widget:SetScript('OnEnter',function(self) GameTooltip:SetOwner(self,'ANCHOR_RIGHT'); GameTooltip:SetText(description,1,1,1,true); GameTooltip:Show() end)
    widget:SetScript('OnLeave',function() GameTooltip:Hide() end)
end
function H.Window(p,key)
    local db=A.db; if type(db.windows)~='table' then db.windows={} end; local w=type(db.windows[key])=='table' and db.windows[key] or {}; db.windows[key]=w
    if type(w.x)=='number' and type(w.y)=='number' then p:ClearAllPoints(); p:SetPoint('CENTER',UIParent,'CENTER',w.x,w.y) end
    p:SetScript('OnDragStop',function(self)
        self:StopMovingOrSizing()
        local x,y=self:GetCenter(); local ux,uy=UIParent:GetCenter()
        if x and y and ux and uy then A.db.windows=A.db.windows or {}; A.db.windows[key]=A.db.windows[key] or {}; A.db.windows[key].x=x-ux; A.db.windows[key].y=y-uy end
    end)
    if UISpecialFrames and p:GetName() then table.insert(UISpecialFrames,p:GetName()) end
    return w
end
function H.SaveTab(key,tab)
    A.db.windows=A.db.windows or {}; A.db.windows[key]=A.db.windows[key] or {}; A.db.windows[key].tab=tab
end
function H.Scroll(parent,x,y,width,height,contentHeight)
    local scroll=CreateFrame('ScrollFrame',nil,parent,'UIPanelScrollFrameTemplate'); scroll:SetPoint('TOPLEFT',x,y); scroll:SetSize(width,height)
    local content=CreateFrame('Frame',nil,scroll); content:SetSize(width-5,contentHeight); scroll:SetScrollChild(content)
    return content,scroll
end
function H.Number(parent,x,y,width,min,max,change,description)
    local edit=CreateFrame('EditBox',nil,parent,'InputBoxTemplate'); edit:SetSize(width,23); edit:SetPoint('TOPLEFT',x,y); edit:SetAutoFocus(false); edit:SetMaxLetters(5)
    local function apply(self) local n=tonumber(self:GetText()); if n and n==n then change(math.max(min,math.min(max,math.floor(n)))) end; A:SyncSettings(); self:ClearFocus() end
    edit:SetScript('OnEnterPressed',apply); edit:SetScript('OnEscapePressed',function(self) A:SyncSettings(); self:ClearFocus() end)
    H.Tooltip(edit,description or 'Type a number and press Enter.'); return edit
end
function H.CopyControls(parent,button,y,kind,update)
    local source='target'
    local choose
    choose=button('From: target',16,y,128,function()
        local index=1; for i,k in ipairs(A.kinds) do if k==source then index=i end end
        source=A.kinds[index%#A.kinds+1]; choose:SetText('From: '..source)
    end)
    button('Copy',150,y,74,function() A:CopyFrame(source,kind()); A:RequestRefresh(true); A:SyncSettings() end)
    button('Copy to all',230,y,100,function() for _,k in ipairs(A.kinds) do A:CopyFrame(kind(),k) end; A:RequestRefresh(true); A:SyncSettings() end)
    button('Reset frame',336,y,90,function() A:ResetFrame(kind()); A:RequestRefresh(true); A:SyncSettings() end)
    H.Tooltip(choose,'Copies appearance and alerts; destination enablement is preserved. Reset frame restores its defaults.')
end
