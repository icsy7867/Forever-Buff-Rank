local A={}; local function load(p) assert(loadfile(p))('ForeverBuffRanks',A) end
local locked=false; function InCombatLockdown() return locked end
local widgets={}; UIParent={}
function CreateFrame()
    local f={}; widgets[#widgets+1]=f
    for _,k in ipairs({'Hide','SetPoint','SetJustifyH','SetSize'}) do f[k]=function() end end
    f.SetText=function(self,v) self.text=v end; f.SetScript=function(self,k,v) self[k]=v end; f.CreateFontString=function() return CreateFrame() end
    return f
end
local n=0; local category={}; Settings={RegisterCanvasLayoutCategory=function(_,name) assert(name=='Forever Buff Ranks'); return category end,RegisterAddOnCategory=function(c) assert(c==category); n=n+1 end}
load('Core.lua'); load('UI/Options.lua')
local opened=''; A.UI={Open=function() opened='frames' end}; A.SpellUI={Open=function() opened='spells' end}; A.AlertUI={Open=function() opened='alerts' end}
locked=true; A.Options.Register(); assert(n==0); locked=false; A.Options.Register(); A.Options.Register(); assert(n==1)
for _,w in ipairs(widgets) do if w.text=='Visual notifications' then w.OnClick(); assert(opened=='alerts') end end
assert(opened=='alerts'); print('Native Settings registration passed')
