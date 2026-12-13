local _, A = ...
local U={}; A.UI=U
local modes={'off','side'}
local anchors={'RIGHT','LEFT','TOP','BOTTOM'}
local corners={'TOPLEFT','TOPRIGHT','BOTTOMLEFT','BOTTOMRIGHT','CENTER'}
local function nextValue(values,v)
    for i,x in ipairs(values) do if x==v then return values[i%#values+1] end end
    return values[1]
end
function U.Open()
    if not U.panel then U.Build() end
    U.Update(); U.panel:Show()
end
function U.Build()
    local p=CreateFrame('Frame','ForeverBuffRanksSettings',UIParent,'BackdropTemplate'); U.panel=p
    p:SetSize(470,665); p:SetPoint('CENTER'); p:SetFrameStrata('FULLSCREEN_DIALOG'); p:SetClampedToScreen(true); p:EnableMouse(true); p:SetMovable(true)
    p:SetBackdrop({bgFile='Interface\\Buttons\\WHITE8X8',edgeFile='Interface\\Tooltips\\UI-Tooltip-Border',edgeSize=14}); p:SetBackdropColor(.06,.08,.10,.97)
    p:RegisterForDrag('LeftButton'); p:SetScript('OnDragStart',p.StartMoving); p:SetScript('OnDragStop',p.StopMovingOrSizing)
    local title=p:CreateFontString(nil,'OVERLAY','GameFontNormalLarge'); title:SetPoint('TOP',0,-16); title:SetText('Forever Buff Ranks '..A.version)
    local close=CreateFrame('Button',nil,p,'UIPanelCloseButton'); close:SetPoint('TOPRIGHT',-3,-3)
    local w=A.Helpers.Window(p,'frames'); U.kind=A.db[w.tab] and w.tab or 'target'; U.controls={}; U.tabs={}; U.inputs={}
    local body=p
    local function button(text,x,y,w,cb)
        local b=CreateFrame('Button',nil,body,'UIPanelButtonTemplate'); b:SetSize(w,24); b:SetPoint('TOPLEFT',x,y); b:SetText(text); b:SetScript('OnClick',cb); return b
    end
    for i,kind in ipairs(A.kinds) do
        local k=kind
        U.tabs[k]=button(k:sub(1,1):upper()..k:sub(2),12+(i-1)*83,-45,81,function() U.kind=k; A.Helpers.SaveTab('frames',k); U.Update() end)
    end
    body=A.Helpers.Scroll(p,4,-79,430,442,650)
    local function text(t,x,y)
        local f=body:CreateFontString(nil,'OVERLAY','GameFontHighlight'); f:SetPoint('TOPLEFT',x,y); f:SetText(t); return f
    end
    local y=0
    local function change(k,v) A:ChangeFrame(U.kind,k,v) end
    local function cycle(k,label,values)
        text(label,16,y-5); U.controls[k]=button('',220,y,200,function() change(k,nextValue(values,A.db[U.kind][k])) end); A.Helpers.Tooltip(U.controls[k],k=='alignment' and 'First: original anchor. Start/End: align the group to the unit-frame edge. Center: center the reserved icon grid.' or label..' — click to cycle.'); y=y-30
    end
    cycle('mode','Rank indicators',modes); cycle('anchor','Frame side',anchors); cycle('corner','Rank text position',corners)
    local function numeric(k,label,min,max,step)
        text(label,16,y-5)
        local val=A.Helpers.Number(body,274,y,92,min,max,function(v) change(k,v) end,label..': '..min..' to '..max..'. Press Enter to apply.'); U.controls[k]=val
        local minus=button('-',220,y,44,function() change(k,math.max(min,A.db[U.kind][k]-step)) end)
        local plus=button('+',376,y,44,function() change(k,math.min(max,A.db[U.kind][k]+step)) end)
        U.inputs[k]={minus,plus}; y=y-27
    end
    cycle('color','Rank text color',{'WHITE','GOLD','GREEN','CYAN','RED'}); cycle('outline','Rank text outline',{'OUTLINE','THICKOUTLINE','NONE'})
    numeric('size','Side icon size',12,64,2); numeric('font','Rank font size',8,36,1); numeric('x','Horizontal offset',-120,120,2); numeric('y','Vertical offset',-120,120,2); numeric('opacity','Opacity (%)',20,100,5); numeric('spacingX','Horizontal spacing',0,20,1); numeric('spacingY','Vertical spacing',0,20,1); cycle('alignment','Group alignment',{'FIRST','START','CENTER','END'}); numeric('rankX','Rank text X offset',-30,30,1); numeric('rankY','Rank text Y offset',-30,30,1); numeric('rows','Icon rows (0 = legacy)',0,20,1); numeric('wrap','Legacy wrap (only rows = 0)',0,20,1)
    local function toggle(k,label,x,yy)
        local b=CreateFrame('CheckButton',nil,body,'UICheckButtonTemplate'); b:SetSize(24,24); b:SetPoint('TOPLEFT',x,yy); text(label,x+26,yy-6); U.controls[k]=b
        b:SetScript('OnClick',function(self) change(k,self:GetChecked() and true or false) end); A.Helpers.Tooltip(b,({own='Default filter: only buffs cast by you. Per-spell overrides are available.',spread='Reserve one position per rank instead of one per own-only spell.',swipe='Show the native duration cooldown swipe.'})[k] or label)
    end
    toggle('own','My buffs default',16,y); toggle('spread','Fixed rank strip',220,y); y=y-26
    toggle('swipe','Cooldown swipe',16,y)
    button('Toggle preview',220,y,200,function() A:TogglePreview(false) end)
    body=p; y=-526
    A.Helpers.CopyControls(p,button,y,function() return U.kind end,U.Update); y=y-28
    U.spellButton=button('Choose tracked spells',16,y,404,function() A.SpellUI.Open() end)
    y=y-30
    button('Visual alerts',16,y,404,function() A.AlertUI.Open(U.kind) end)
    U.note=text('',16,y-30); U.note:SetWidth(405); U.note:SetJustifyH('LEFT')
    p:SetScript('OnHide',function() if A.StopPreview then A:StopPreview() end end)
    p:Hide()
end
function U.Update()
    if not U.panel then return end
    local s=A.db[U.kind]
    for k,c in pairs(U.controls) do
        if k=='mode' then c:SetText(s[k]=='side' and 'Enabled' or 'Disabled')
        elseif type(s[k])=='boolean' then c:SetChecked(s[k]) else c:SetText(tostring(s[k])) end
    end
    for k,b in pairs(U.tabs) do if k==U.kind then b:Disable() else b:Enable() end end
    for _,control in ipairs({U.controls.wrap,U.inputs.wrap[1],U.inputs.wrap[2]}) do if s.rows==0 then control:Enable() else control:Disable() end end
    local total=0; for _,spell in ipairs(A.catalog) do if A.db.spells[spell.key].enabled then total=total+1 end end
    U.spellButton:SetText('Choose tracked spells ('..total..' enabled)')
    U.note:SetText(A:Locked() and 'Combat: changes saved; applied after combat.' or (A.preview and 'Preview on: sample ranks (not real auras).' or 'Rank indicators appear beside enabled unit frames.'))
end
