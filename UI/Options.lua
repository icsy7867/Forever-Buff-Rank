local _, A=...
local O={}; A.Options=O
function O.Register()
    if O.category or A:Locked() then return end
    if not Settings or type(Settings.RegisterCanvasLayoutCategory)~='function' or type(Settings.RegisterAddOnCategory)~='function' then return end
    local p=CreateFrame('Frame',nil,UIParent); p:Hide()
    local function text(t,y,style)
        local f=p:CreateFontString(nil,'ARTWORK',style or 'GameFontHighlight'); f:SetPoint('TOPLEFT',16,y); f:SetPoint('TOPRIGHT',-16,y); f:SetJustifyH('LEFT'); f:SetText(t); return f
    end
    local function button(t,y,cb)
        local b=CreateFrame('Button',nil,p,'UIPanelButtonTemplate'); b:SetSize(240,28); b:SetPoint('TOPLEFT',16,y); b:SetText(t); b:SetScript('OnClick',cb)
    end
    text('Forever Buff Ranks '..A.version,-18,'GameFontNormalLarge')
    text('Configure rank indicators and optional visual notifications. The movable editors allow you to position and preview indicators on your actual unit frames.',-54)
    button('Frame appearance and layout',-115,function() A.UI.Open() end)
    button('Tracked spells and PvP presets',-155,function() A.SpellUI.Open() end)
    button('Visual notifications',-195,function() A.AlertUI.Open() end)
    text('Slash commands: /fbr, /fbr spells, /fbr alerts.\nVisual missing indicators show absence, not confirmed dispels. Changes to native aura slots apply outside combat.',-247)
    O.panel=p
    local category=Settings.RegisterCanvasLayoutCategory(p,'Forever Buff Ranks')
    Settings.RegisterAddOnCategory(category); O.category=category
end
