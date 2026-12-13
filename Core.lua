local _, A = ...
A.version = '0.3.1'
A.kinds = {'target','party','raid','player','focus'}
A.errors = {}
A.debug = false
A.ready = false
function A:Print(msg) print('|cff8bd680FBR|r: '..tostring(msg)) end
function A:Public(v) return not (issecretvalue and issecretvalue(v)) end
function A:Locked() return InCombatLockdown() end
function A:Restricted()
    if self:Locked() then return true end
    if C_Secrets and C_Secrets.ShouldAurasBeSecret then
        local ok, v = pcall(C_Secrets.ShouldAurasBeSecret)
        return not ok or not self:Public(v) or v == true
    end
    return false
end
function A:Error(where, err)
    local msg = self:Public(err) and type(err)=='string' and err or 'API call failed'
    if not self.errors[where] then self:Print(where..': '..msg) end
    self.errors[where] = msg
end
function A:Try(where, fn, ...)
    local ok, a, b = pcall(fn, ...)
    if not ok then self:Error(where,a); return nil end
    return a,b
end
local defaults = {mode='off', anchor='RIGHT', x=6, y=0, size=26, font=16, opacity=100, corner='TOPLEFT', own=true, spread=false, spacing=3, swipe=true, color='WHITE', outline='OUTLINE', wrap=0, rows=1, missing=false, missingOpacity=45, missingColor='RED', missingMark=true, missingRankStrip=false, missingCombatOnly=false, coverBorder=false, coverColor='GOLD', coverRank=1, unitBadge=false, lossFlash=false, flashSeconds=2, spacingX=3, spacingY=3, alignment='FIRST', rankX=0, rankY=0, borderThickness=2, missingStyle='LEGACY', missingBorderOpacity=100, missingSuppressed=false, badgeSize=16, badgeColor='GOLD', badgePosition='TOP', badgeX=0, badgeY=2}
A.defaults = defaults
function A:InitDB(reset)
    if reset then
        local profiles=type(ForeverBuffRanksDB)=='table' and ForeverBuffRanksDB.spellProfiles
        if type(profiles)=='table' then
            if self.Selection and self.Selection.profileKey then profiles[self.Selection.profileKey]=nil end
            ForeverBuffRanksDB={spellProfiles=profiles}
        else ForeverBuffRanksDB={} end
        if self.Selection then self.Selection.pendingLegacy=nil end
    elseif type(ForeverBuffRanksDB) ~= 'table' then ForeverBuffRanksDB = {} end
    self.db = ForeverBuffRanksDB
    for _, kind in ipairs(self.kinds) do
        if type(self.db[kind]) ~= 'table' then self.db[kind] = {} end
        local s = self.db[kind]
        local oldLayout=s.initialized and s.rows==nil
        if s.spacingX==nil then s.spacingX=s.spacing end
        if s.spacingY==nil then s.spacingY=s.spacing end
        if s.badgeSize==nil then s.badgeSize=s.font end
        for k,v in pairs(defaults) do if type(s[k]) ~= type(v) then s[k]=v end end
        if oldLayout then s.rows=(s.wrap>0 or s.anchor=='TOP' or s.anchor=='BOTTOM') and 0 or 1 end
        if not s.initialized then
            s.mode = (kind=='target' or kind=='party' or kind=='raid') and 'side' or 'off'
            if kind=='raid' then s.size=18; s.font=12; s.badgeSize=12 end
            s.initialized=true
        end
        -- Migrate both legacy overlay modes to the working side indicators.
        if s.mode=='overlay' or s.mode=='both' then s.mode='side' end
        if s.mode~='off' and s.mode~='side' then s.mode='off' end
        if not ({RIGHT=true,LEFT=true,TOP=true,BOTTOM=true})[s.anchor] then s.anchor='RIGHT' end
        if not ({TOPLEFT=true,TOPRIGHT=true,BOTTOMLEFT=true,BOTTOMRIGHT=true,CENTER=true})[s.corner] then s.corner='TOPLEFT' end
        if not ({WHITE=true,GOLD=true,GREEN=true,CYAN=true,RED=true})[s.color] then s.color='WHITE' end
        if not ({OUTLINE=true,THICKOUTLINE=true,NONE=true})[s.outline] then s.outline='OUTLINE' end
        for _,k in ipairs({'missingColor','coverColor','badgeColor'}) do if not ({WHITE=true,GOLD=true,GREEN=true,CYAN=true,RED=true})[s[k]] then s[k]=defaults[k] end end
        if not ({FIRST=true,START=true,CENTER=true,END=true})[s.alignment] then s.alignment='FIRST' end
        if not ({LEGACY=true,DESATURATED=true,DIMMED=true,CROSS=true,BORDER=true,TINT=true})[s.missingStyle] then s.missingStyle='LEGACY' end
        if not ({TOP=true,BOTTOM=true,LEFT=true,RIGHT=true})[s.badgePosition] then s.badgePosition='TOP' end
        for k,r in pairs({spacingX={0,20},spacingY={0,20},rankX={-30,30},rankY={-30,30},borderThickness={1,5},missingBorderOpacity={10,100},badgeSize={8,36},badgeX={-80,80},badgeY={-80,80},missingOpacity={10,100},coverRank={1,3},flashSeconds={1,5},size={12,64},font={8,36},opacity={20,100},x={-120,120},y={-120,120},spacing={0,20},wrap={0,20},rows={0,20}}) do
            local n=s[k]; if n~=n then n=defaults[k] end; s[k]=math.max(r[1],math.min(r[2],math.floor(n)))
        end
    end
    if self.Selection then self.Selection.Init(self.db) end
    if self.Native then self.Native.planKey=nil; self.Native.learned=nil end
end
function A:HasSide(s) return s.mode=='side' end

-- Copy only documented frame settings; preserve enablement by default.
function A:CopyFrame(from,to)
    if not self.db[from] or not self.db[to] or from==to then return end
    for k in pairs(self.defaults) do if k~='mode' then self.db[to][k]=self.db[from][k] end end
end
function A:ResetFrame(kind)
    if not self.db[kind] then return end
    self.db[kind]={}; self:InitDB(false)
end
function A:SyncSettings()
    if self.UI then self.UI.Update() end
    if self.AlertUI then self.AlertUI.Update() end
end
function A:ChangeFrame(kind,key,value)
    local s=self.db[kind]; if s[key]==value then return end
    s[key]=value; self:RequestRefresh(true); self:SyncSettings()
end
