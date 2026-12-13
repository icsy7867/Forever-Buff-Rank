function UnitClass() return 'Druid','DRUID' end
function UnitFullName() return 'Test','Realm' end
-- Mock panel construction, draft/apply/cancel flow, tab and visual changes.
local A={}; local function load(path) assert(loadfile(path))('ForeverBuffRanks',A) end
function InCombatLockdown() return false end
UIParent={}; local frames={}
local function widget()
    local f={shown=true,scripts={}}
    for _,k in ipairs({'SetSize','SetPoint','SetScrollChild','SetVerticalScroll','SetAutoFocus','SetMaxLetters','ClearFocus','ClearAllPoints','SetFrameStrata','SetFrameLevel','SetClampedToScreen','EnableMouse','SetMovable','SetBackdrop','SetBackdropColor','RegisterForDrag','StartMoving','StopMovingOrSizing','SetWidth','SetJustifyH','SetTexture','Disable','Enable'}) do f[k]=function() end end
    f.SetScript=function(self,k,cb) self.scripts[k]=cb end
    f.SetText=function(self,v) self.text=v end; f.GetText=function(self) return self.text end; f.SetChecked=function(self,v) self.checked=v end; f.GetChecked=function(self) return self.checked end
    f.Hide=function(self) self.shown=false; if self.scripts.OnHide then self.scripts.OnHide(self) end end
    f.Show=function(self) self.shown=true end; f.IsShown=function(self) return self.shown end
    f.SetShown=function(self,v) if v then self:Show() else self:Hide() end end
    f.CreateFontString=function() return widget() end; f.CreateTexture=function() return widget() end
    return f
end
function CreateFrame() local f=widget(); frames[#frames+1]=f; return f end
load('Core.lua'); load('Data/SpellRanks.lua'); load('Data/Selection.lua'); load('UI/Helpers.lua'); load('UI/SpellSettings.lua'); load('UI/Settings.lua'); load('UI/AlertSettings.lua')
A:InitDB(true); A.db.spells.regrowth.enabled=false; A.Print=function() end; local updates=0; A.RequestRefresh=function() updates=updates+1 end
A.UI.Open(); assert(A.UI.panel.shown and A.UI.spellButton.text:find('1 enabled'))
local function click(label)
    for _,f in ipairs(frames) do if f.text==label and f.scripts.OnClick then f.scripts.OnClick(f); return end end
    error('Button not found: '..label)
end
click('Choose tracked spells (1 enabled)'); local u=A.SpellUI; assert(u.panel.shown and u.draft.rejuvenation.enabled)
u.rows[2].enabled.checked=true; u.rows[2].enabled.scripts.OnClick(u.rows[2].enabled)
assert(u.draft.regrowth.enabled and not A.db.spells.regrowth.enabled)
click('Cancel'); assert(not u.panel.shown and not u.draft and not A.db.spells.regrowth.enabled)
A.SpellUI.Open(); u.rows[2].enabled.checked=true; u.rows[2].enabled.scripts.OnClick(u.rows[2].enabled)
u.rows[2].source.scripts.OnClick(); assert(u.draft.regrowth.source=='mine')
click('Apply'); assert(A.db.spells.regrowth.enabled and A.db.spells.regrowth.source=='mine' and updates==1)
assert(A.UI.spellButton.text:find('2 enabled'))
A.SpellUI.Open(); u.tabs.Priest.scripts.OnClick(); assert(u.rows[1].key=='renew' and not u.rows[4].key)
click('Cancel'); click('WHITE'); assert(A.db.target.color=='GOLD' and updates==2)
A.AlertUI.Open('party'); local au=A.AlertUI; assert(au.panel.shown and au.kind=='party'); au.controls.missing.checked=true; au.controls.missing.scripts.OnClick(au.controls.missing); assert(A.db.party.missing and not A.db.target.missing); au.tabs.focus.scripts.OnClick(); assert(au.kind=='focus' and not au.controls.missing.checked); A.SpellUI.Open(); u.tabs.Druid.scripts.OnClick(); u.rows[1].visual.checked=false; u.rows[1].visual.scripts.OnClick(u.rows[1].visual); click('Apply'); assert(A.db.spells.rejuvenation.visual==false); A.UI.controls.spacingX:SetText('17'); A.UI.controls.spacingX.scripts.OnEnterPressed(A.UI.controls.spacingX); assert(A.db.target.spacingX==17)
A.UI.tabs.party.scripts.OnClick(); click('Copy'); assert(A.db.party.spacingX==17)
click('Copy to all'); assert(A.db.focus.spacingX==17 and A.db.focus.mode=='off')
click('Reset frame'); assert(A.db.party.spacingX==3 and A.db.party.mode=='side')
print('UI mock regression passed')
