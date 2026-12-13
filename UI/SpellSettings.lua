local _, A=...
local U={}; A.SpellUI=U
local sources={'inherit','mine','all'}
local maximums={'show','learned','catalog'}
local sourceText={inherit='Frame default',mine='My buffs',all='All casters'}
local maximumText={show='Show all ranks',learned='Hide learned max*',catalog='Hide catalog max'}
local function cycle(list,value)
    for i,v in ipairs(list) do if v==value then return list[i%#list+1] end end
    return list[1]
end
local function clone()
    local result={}
    for _,spell in ipairs(A.catalog) do
        local p=A.db.spells[spell.key]
        result[spell.key]={enabled=p.enabled,source=p.source,maximum=p.maximum,visual=p.visual~=false}
    end
    return result
end
function U.Open()
    if not U.panel then U.Build() end
    if not U.panel:IsShown() then U.draft=clone() end
    U.Update(); U.panel:Show()
end
function U.Build()
    local p=CreateFrame('Frame','ForeverBuffRanksSpellSettings',UIParent,'BackdropTemplate'); U.panel=p
    p:SetSize(730,390); p:SetPoint('CENTER',0,40); p:SetFrameStrata('FULLSCREEN_DIALOG'); p:SetFrameLevel(100); p:SetClampedToScreen(true); p:EnableMouse(true); p:SetMovable(true)
    p:SetBackdrop({bgFile='Interface\\Buttons\\WHITE8X8',edgeFile='Interface\\Tooltips\\UI-Tooltip-Border',edgeSize=14}); p:SetBackdropColor(.06,.08,.10,.98)
    p:RegisterForDrag('LeftButton'); p:SetScript('OnDragStart',p.StartMoving); p:SetScript('OnDragStop',p.StopMovingOrSizing)
    local w=A.Helpers.Window(p,'spells'); local body=p
    local function text(t,x,y,style)
        local f=body:CreateFontString(nil,'OVERLAY',style or 'GameFontHighlight'); f:SetPoint('TOPLEFT',x,y); f:SetText(t); return f
    end
    local function button(t,x,y,w,cb)
        local b=CreateFrame('Button',nil,body,'UIPanelButtonTemplate'); b:SetSize(w,24); b:SetPoint('TOPLEFT',x,y); b:SetText(t); b:SetScript('OnClick',cb); return b
    end
    text('Tracked buffs',18,-16,'GameFontNormalLarge')
    local close=CreateFrame('Button',nil,p,'UIPanelCloseButton'); close:SetPoint('TOPRIGHT',-3,-3)
    U.class=w.tab or A.Selection.ClassName(); U.tabs={}; U.rows={}
    for i,class in ipairs(A.classes) do
        local key=class
        U.tabs[class]=button(class,14+(i-1)*70,-44,69,function() U.class=key; A.Helpers.SaveTab('spells',key); if U.scroll then U.scroll:SetVerticalScroll(0) end; U.Update() end)
    end
    text('Spell / rank count',49,-80,'GameFontNormal'); text('Caster filter',300,-80,'GameFontNormal'); text('Maximum rank',465,-80,'GameFontNormal'); text('Alerts',662,-80,'GameFontNormal')
    local maxRows=4; local counts={}
    for _,spell in ipairs(A.catalog) do counts[spell.class]=(counts[spell.class] or 0)+1; maxRows=math.max(maxRows,counts[spell.class]) end
    body,U.scroll=A.Helpers.Scroll(p,0,-100,705,138,maxRows*34)
    for i=1,maxRows do
        local row={}; U.rows[i]=row
        local y=-(i-1)*34
        row.enabled=CreateFrame('CheckButton',nil,body,'UICheckButtonTemplate'); row.enabled:SetSize(24,24); row.enabled:SetPoint('TOPLEFT',15,y)
        row.icon=body:CreateTexture(nil,'ARTWORK'); row.icon:SetSize(23,23); row.icon:SetPoint('TOPLEFT',43,y)
        row.name=text('',72,y-5); row.name:SetWidth(216); row.name:SetJustifyH('LEFT')
        row.source=button('',290,y,155,function() if row.key then local v=U.draft[row.key]; v.source=cycle(sources,v.source); U.Update() end end)
        row.maximum=button('',450,y,193,function() if row.key then local v=U.draft[row.key]; v.maximum=cycle(maximums,v.maximum); U.Update() end end)
        row.visual=CreateFrame('CheckButton',nil,body,'UICheckButtonTemplate'); row.visual:SetSize(24,24); row.visual:SetPoint('TOPLEFT',670,y)
        row.visual:SetScript('OnClick',function(self) if row.key then U.draft[row.key].visual=self:GetChecked() and true or false; U.Update() end end)
        row.enabled:SetScript('OnClick',function(self) if row.key then U.draft[row.key].enabled=self:GetChecked() and true or false; U.Update() end end)
    end
    body=p
    U.note=text('',18,-242); U.note:SetWidth(620); U.note:SetJustifyH('LEFT')
    local tip=text('* Learned max applies only to your own buffs when the spellbook confirms a rank.\nAll casters: use catalog max to suppress the highest listed rank. Selection is per character. Alerts checkbox opts each spell into configured visual alerts.',18,-266)
    tip:SetWidth(625); tip:SetJustifyH('LEFT')
    button('Apply',480,-350,115,function()
        A.Selection.Commit(A.db,U.draft); U.draft=nil; p:Hide(); A:RequestRefresh(true); A:SyncSettings(); A:Print('Spell selection saved'..(A:Locked() and '; will apply after combat.' or '.'))
    end)
    button('Cancel',605,-350,115,function() p:Hide() end)
    button('Clear this class',18,-350,145,function() for _,spell in ipairs(A.catalog) do if spell.class==U.class then U.draft[spell.key].enabled=false end end; U.Update() end)
    button('My class defaults',170,-350,145,function() U.draft=A.Selection.Defaults(); U.class=A.Selection.ClassName(); U.Update() end)
    button('PvP defaults',320,-350,150,function() U.draft=A.Selection.PvPDefaults(); U.class=A.Selection.ClassName(); U.Update() end)
    p:SetScript('OnHide',function() U.draft=nil end)
    p:Hide()
end
function U.Update()
    if not U.panel or not U.draft then return end
    local list,total={},0
    for _,spell in ipairs(A.catalog) do
        if U.draft[spell.key].enabled then total=total+1 end
        if spell.class==U.class then list[#list+1]=spell end
    end
    for class,b in pairs(U.tabs) do if class==U.class then b:Disable() else b:Enable() end end
    for i,row in ipairs(U.rows) do
        local spell=list[i]; row.key=spell and spell.key or nil
        for _,control in ipairs({row.enabled,row.icon,row.name,row.source,row.maximum,row.visual}) do control:SetShown(spell~=nil) end
        if spell then
            local p=U.draft[spell.key]
            row.enabled:SetChecked(p.enabled); row.visual:SetChecked(p.visual~=false); row.icon:SetTexture(A:SpellIcon(spell)); row.name:SetText(spell.name..' ('..#spell.ids..')')
            row.source:SetText(sourceText[p.source]); row.maximum:SetText(maximumText[p.maximum])
        end
    end
    U.note:SetText(total..' / '..#A.catalog..' spells selected. '..(A:Locked() and 'Combat: Apply saves changes for later.' or 'Apply to rebuild indicators.'))
end
