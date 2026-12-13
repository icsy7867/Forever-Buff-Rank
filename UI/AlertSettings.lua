local _, A=...
local U={}; A.AlertUI=U
local colors={'RED','GOLD','GREEN','CYAN','WHITE'}
local function cycle(list,v) for i,x in ipairs(list) do if x==v then return list[i%#list+1] end end; return list[1] end
function U.Open(kind)
    if not U.panel then U.Build() end
    if kind and A.db[kind] then U.kind=kind; A.Helpers.SaveTab('alerts',kind) end
    U.Update(); U.panel:Show()
end
function U.Build()
    local p=CreateFrame('Frame','ForeverBuffRanksAlertSettings',UIParent,'BackdropTemplate'); U.panel=p
    p:SetSize(540,660); p:SetPoint('CENTER',50,20); p:SetFrameStrata('FULLSCREEN_DIALOG'); p:SetFrameLevel(120); p:SetClampedToScreen(true); p:EnableMouse(true); p:SetMovable(true)
    p:SetBackdrop({bgFile='Interface\\Buttons\\WHITE8X8',edgeFile='Interface\\Tooltips\\UI-Tooltip-Border',edgeSize=14}); p:SetBackdropColor(.06,.08,.10,.98)
    p:RegisterForDrag('LeftButton'); p:SetScript('OnDragStart',p.StartMoving); p:SetScript('OnDragStop',p.StopMovingOrSizing)
    local close=CreateFrame('Button',nil,p,'UIPanelCloseButton'); close:SetPoint('TOPRIGHT',-3,-3)
    local w=A.Helpers.Window(p,'alerts'); local body=p
    local function text(t,x,y,style)
        local f=body:CreateFontString(nil,'OVERLAY',style or 'GameFontHighlight'); f:SetPoint('TOPLEFT',x,y); f:SetText(t); return f
    end
    local function button(t,x,y,w,cb)
        local b=CreateFrame('Button',nil,body,'UIPanelButtonTemplate'); b:SetSize(w,24); b:SetPoint('TOPLEFT',x,y); b:SetText(t); b:SetScript('OnClick',cb); return b
    end
    text('Visual notifications',18,-16,'GameFontNormalLarge')
    U.kind=A.db[w.tab] and w.tab or 'party'; U.tabs={}; U.controls={}
    for i,kind in ipairs(A.kinds) do local k=kind; U.tabs[k]=button(k:sub(1,1):upper()..k:sub(2),14+(i-1)*96,-43,94,function() U.kind=k; A.Helpers.SaveTab('alerts',k); U.Update() end) end
    body=A.Helpers.Scroll(p,4,-79,500,425,700)
    local y=0
    local function change(k,v) A:ChangeFrame(U.kind,k,v) end
    local function check(k,label)
        local b=CreateFrame('CheckButton',nil,body,'UICheckButtonTemplate'); b:SetSize(24,24); b:SetPoint('TOPLEFT',16,y); text(label,44,y-5); U.controls[k]=b
        b:SetScript('OnClick',function(self) change(k,self:GetChecked() and true or false) end); A.Helpers.Tooltip(b,({missing='Displays absence, not a confirmed dispel.',missingMark='Used by Legacy style; Cross always shows an X.',missingCombatOnly='Only draw absence indicators during combat.',missingRankStrip='Allow separate missing indicators for each rank; can create many icons.',missingSuppressed='Opt in to warnings even when a rank is deliberately hidden.',coverBorder='Highlight active low-rank buffs; does not detect removal.',unitBadge='Use stable unit token labels, not screen order.',lossFlash='Requires public aura data outside combat; not proof of a purge.'})[k] or label); y=y-27
    end
    local function choice(k,label,values)
        text(label,18,y-5); U.controls[k]=button('',300,y,190,function() change(k,cycle(values,A.db[U.kind][k])) end); A.Helpers.Tooltip(U.controls[k],label..' — click to cycle.'); y=y-28
    end
    local function number(k,label,min,max,step)
        text(label,18,y-5); U.controls[k]=A.Helpers.Number(body,350,y,90,min,max,function(v) change(k,v) end,label..': '..min..' to '..max)
        button('-',300,y,42,function() change(k,math.max(min,A.db[U.kind][k]-step)) end)
        button('+',448,y,42,function() change(k,math.min(max,A.db[U.kind][k]+step)) end); y=y-28
    end
    check('missing','Show missing buff icon (including normal expiration)')
    choice('missingStyle','Missing icon style',{'LEGACY','DESATURATED','DIMMED','CROSS','BORDER','TINT'})
    check('missingMark','Show X on missing icon')
    check('missingCombatOnly','Show missing icons only during combat')
    check('missingRankStrip','Allow missing icons in fixed / all-caster rank strips')
    check('missingSuppressed','Allow alerts for hidden maximum ranks')
    choice('missingColor','Missing / early-loss border color',colors)
    number('missingOpacity','Missing icon opacity (%)',10,100,5)
    number('missingBorderOpacity','Missing border opacity (%)',10,100,5)
    number('borderThickness','Border thickness',1,5,1)
    check('coverBorder','Highlight low-ranked active buffs')
    choice('coverColor','Low-rank border color',colors)
    number('coverRank','Highlight ranks up to',1,3,1)
    check('unitBadge','Show unit label (S / T / F / party # / R#)')
    number('badgeSize','Unit label size',8,36,1)
    choice('badgeColor','Unit label color',colors)
    choice('badgePosition','Unit label anchor',{'TOP','BOTTOM','LEFT','RIGHT'})
    number('badgeX','Unit label X offset',-80,80,1)
    number('badgeY','Unit label Y offset',-80,80,1)
    check('lossFlash','Early-loss border (readable auras only; not combat)')
    number('flashSeconds','Early-loss display duration (sec)',1,5,1)
    body=p; y=-514
    A.Helpers.CopyControls(p,button,y,function() return U.kind end,U.Update); y=y-28
    U.note=text('',18,y-3); U.note:SetWidth(475); U.note:SetJustifyH('LEFT'); y=y-48
    U.preview=button('Preview missing buffs',18,y,230,function() A:TogglePreview(true) end)
    button('Frame settings',260,y,230,function() A.UI.Open(); A.UI.kind=U.kind; A.UI.Update() end)
    p:SetScript('OnHide',function() if A.StopPreview then A:StopPreview() end end); p:Hide()
end
function U.Update()
    if not U.panel then return end
    local s=A.db[U.kind]
    for k,c in pairs(U.controls) do if type(s[k])=='boolean' then c:SetChecked(s[k]) else c:SetText(tostring(s[k])) end end
    for k,b in pairs(U.tabs) do if k==U.kind then b:Disable() else b:Enable() end end
    U.note:SetText((A:Locked() and 'Combat: changes apply afterward. ' or '')..(s.mode~='side' and 'Enable rank indicators for this frame first. ' or '')..'Applies to selected spells with Alerts checked. Missing does not mean dispelled.')
    U.preview:SetText(A.alertPreview and 'Stop missing preview' or 'Preview missing buffs')
end
