local _, A=...
local U={}; A.AlertUI=U
local colors={'RED','GOLD','GREEN','CYAN','WHITE'}
local function cycle(list,v) for i,x in ipairs(list) do if x==v then return list[i%#list+1] end end; return list[1] end
function U.Open(kind)
    if not U.panel then U.Build() end
    if kind and A.db[kind] then U.kind=kind end
    U.Update(); U.panel:Show()
end
function U.Build()
    local p=CreateFrame('Frame','ForeverBuffRanksAlertSettings',UIParent,'BackdropTemplate'); U.panel=p
    p:SetSize(510,535); p:SetPoint('CENTER',50,20); p:SetFrameStrata('FULLSCREEN_DIALOG'); p:SetFrameLevel(120); p:SetClampedToScreen(true); p:EnableMouse(true); p:SetMovable(true)
    p:SetBackdrop({bgFile='Interface\\Buttons\\WHITE8X8',edgeFile='Interface\\Tooltips\\UI-Tooltip-Border',edgeSize=14}); p:SetBackdropColor(.06,.08,.10,.98)
    p:RegisterForDrag('LeftButton'); p:SetScript('OnDragStart',p.StartMoving); p:SetScript('OnDragStop',p.StopMovingOrSizing)
    local close=CreateFrame('Button',nil,p,'UIPanelCloseButton'); close:SetPoint('TOPRIGHT',-3,-3)
    local function text(t,x,y,style)
        local f=p:CreateFontString(nil,'OVERLAY',style or 'GameFontHighlight'); f:SetPoint('TOPLEFT',x,y); f:SetText(t); return f
    end
    local function button(t,x,y,w,cb)
        local b=CreateFrame('Button',nil,p,'UIPanelButtonTemplate'); b:SetSize(w,24); b:SetPoint('TOPLEFT',x,y); b:SetText(t); b:SetScript('OnClick',cb); return b
    end
    text('Visual notifications',18,-16,'GameFontNormalLarge')
    U.kind='party'; U.tabs={}; U.controls={}
    for i,kind in ipairs(A.kinds) do local k=kind; U.tabs[k]=button(k:sub(1,1):upper()..k:sub(2),14+(i-1)*96,-43,94,function() U.kind=k; U.Update() end) end
    local y=-79
    local function change(k,v) A.db[U.kind][k]=v; A:RequestRefresh(); U.Update() end
    local function check(k,label)
        local b=CreateFrame('CheckButton',nil,p,'UICheckButtonTemplate'); b:SetSize(24,24); b:SetPoint('TOPLEFT',16,y); text(label,44,y-5); U.controls[k]=b
        b:SetScript('OnClick',function(self) change(k,self:GetChecked() and true or false) end); y=y-27
    end
    local function choice(k,label,values)
        text(label,18,y-5); U.controls[k]=button('',300,y,190,function() change(k,cycle(values,A.db[U.kind][k])) end); y=y-28
    end
    local function number(k,label,min,max,step)
        text(label,18,y-5); U.controls[k]=text('',370,y-5)
        button('-',300,y,42,function() change(k,math.max(min,A.db[U.kind][k]-step)) end)
        button('+',448,y,42,function() change(k,math.min(max,A.db[U.kind][k]+step)) end); y=y-28
    end
    check('missing','Show missing buff icon (including normal expiration)')
    check('missingMark','Show X on missing icon')
    check('missingCombatOnly','Show missing icons only during combat')
    check('missingRankStrip','Allow missing icons in fixed / all-caster rank strips')
    choice('missingColor','Missing / early-loss border color',colors)
    number('missingOpacity','Missing icon opacity (%)',10,100,5)
    check('coverBorder','Highlight low-ranked active buffs')
    choice('coverColor','Low-rank border color',colors)
    number('coverRank','Highlight ranks up to',1,3,1)
    check('unitBadge','Show unit label (S / T / F / party # / R#)')
    check('lossFlash','Early-loss border (readable auras only; not combat)')
    number('flashSeconds','Early-loss display duration (sec)',1,5,1)
    U.note=text('',18,y-3); U.note:SetWidth(475); U.note:SetJustifyH('LEFT'); y=y-48
    U.preview=button('Preview missing buffs',18,y,230,function() A.preview=false; A.alertPreview=not A.alertPreview; A:RequestRefresh(); U.Update() end)
    button('Frame settings',260,y,230,function() A.UI.Open(); A.UI.kind=U.kind; A.UI.Update() end)
    p:Hide()
end
function U.Update()
    if not U.panel then return end
    local s=A.db[U.kind]
    for k,c in pairs(U.controls) do if type(s[k])=='boolean' then c:SetChecked(s[k]) else c:SetText(tostring(s[k])) end end
    for k,b in pairs(U.tabs) do if k==U.kind then b:Disable() else b:Enable() end end
    U.note:SetText((A:Locked() and 'Combat: changes apply afterward. ' or '')..(s.mode~='side' and 'Enable rank indicators for this frame first. ' or '')..'Applies to selected spells with Alerts checked. Missing does not mean dispelled.')
    U.preview:SetText(A.alertPreview and 'Stop missing preview' or 'Preview missing buffs')
end
