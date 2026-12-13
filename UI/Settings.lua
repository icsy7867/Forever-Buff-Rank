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
    p:SetSize(440,635); p:SetPoint('CENTER'); p:SetFrameStrata('FULLSCREEN_DIALOG'); p:SetClampedToScreen(true); p:EnableMouse(true); p:SetMovable(true)
    p:SetBackdrop({bgFile='Interface\\Buttons\\WHITE8X8',edgeFile='Interface\\Tooltips\\UI-Tooltip-Border',edgeSize=14}); p:SetBackdropColor(.06,.08,.10,.97)
    p:RegisterForDrag('LeftButton'); p:SetScript('OnDragStart',p.StartMoving); p:SetScript('OnDragStop',p.StopMovingOrSizing)
    local title=p:CreateFontString(nil,'OVERLAY','GameFontNormalLarge'); title:SetPoint('TOP',0,-16); title:SetText('Forever Buff Ranks '..A.version)
    local close=CreateFrame('Button',nil,p,'UIPanelCloseButton'); close:SetPoint('TOPRIGHT',-3,-3)
    U.kind='target'; U.controls={}; U.tabs={}
    local function button(text,x,y,w,cb)
        local b=CreateFrame('Button',nil,p,'UIPanelButtonTemplate'); b:SetSize(w,24); b:SetPoint('TOPLEFT',x,y); b:SetText(text); b:SetScript('OnClick',cb); return b
    end
    for i,kind in ipairs(A.kinds) do
        local k=kind
        U.tabs[k]=button(k:sub(1,1):upper()..k:sub(2),12+(i-1)*83,-45,81,function() U.kind=k; U.Update() end)
    end
    local function text(t,x,y)
        local f=p:CreateFontString(nil,'OVERLAY','GameFontHighlight'); f:SetPoint('TOPLEFT',x,y); f:SetText(t); return f
    end
    local y=-84
    local function change(k,v) A.db[U.kind][k]=v; A:RequestRefresh(); U.Update() end
    local function cycle(k,label,values)
        text(label,16,y-5); U.controls[k]=button('',220,y,200,function() change(k,nextValue(values,A.db[U.kind][k])) end); y=y-30
    end
    cycle('mode','Rank indicators',modes); cycle('anchor','Frame side',anchors); cycle('corner','Rank text position',corners)
    local function numeric(k,label,min,max,step)
        text(label,16,y-5)
        local val=text('',280,y-5); U.controls[k]=val
        button('-',220,y,44,function() change(k,math.max(min,A.db[U.kind][k]-step)) end)
        button('+',376,y,44,function() change(k,math.min(max,A.db[U.kind][k]+step)) end)
        y=y-27
    end
    cycle('color','Rank text color',{'WHITE','GOLD','GREEN','CYAN','RED'}); cycle('outline','Rank text outline',{'OUTLINE','THICKOUTLINE','NONE'})
    numeric('size','Side icon size',12,64,2); numeric('font','Rank font size',8,36,1); numeric('x','Horizontal offset',-120,120,2); numeric('y','Vertical offset',-120,120,2); numeric('opacity','Opacity (%)',20,100,5); numeric('spacing','Icon spacing',0,20,1); numeric('rows','Icon rows (0 = legacy)',0,20,1); numeric('wrap','Legacy wrap (only rows = 0)',0,20,1)
    local function toggle(k,label,x,yy)
        local b=CreateFrame('CheckButton',nil,p,'UICheckButtonTemplate'); b:SetSize(24,24); b:SetPoint('TOPLEFT',x,yy); text(label,x+26,yy-6); U.controls[k]=b
        b:SetScript('OnClick',function(self) change(k,self:GetChecked() and true or false) end)
    end
    toggle('own','My buffs default',16,y); toggle('spread','Fixed rank strip',220,y); y=y-26
    toggle('swipe','Cooldown swipe',16,y)
    button('Toggle preview',220,y,200,function() A.alertPreview=false; A.preview=not A.preview; A:RequestRefresh(); U.Update() end)
    y=y-32
    U.spellButton=button('Choose tracked spells',16,y,404,function() A.SpellUI.Open() end)
    y=y-30
    button('Visual alerts',16,y,404,function() A.AlertUI.Open(U.kind) end)
    U.note=text('',16,y-30); U.note:SetWidth(405); U.note:SetJustifyH('LEFT')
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
    local total=0; for _,spell in ipairs(A.catalog) do if A.db.spells[spell.key].enabled then total=total+1 end end
    U.spellButton:SetText('Choose tracked spells ('..total..' enabled)')
    U.note:SetText(A:Locked() and 'Combat: changes saved; applied after combat.' or (A.preview and 'Preview on: sample ranks (not real auras).' or 'Rank indicators appear beside enabled unit frames.'))
end
