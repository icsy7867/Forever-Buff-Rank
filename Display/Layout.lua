local _, A = ...
A.Layout={}
local L=A.Layout
local opposite={RIGHT='LEFT',LEFT='RIGHT',TOP='BOTTOM',BOTTOM='TOP'}
local colors={WHITE={1,1,1},GOLD={1,.82,.2},GREEN={.3,1,.45},CYAN={.3,.9,1},RED={1,.32,.32}}
function L.Anchor(host, frame, s)
    local point,relative=opposite[s.anchor],s.anchor
    if s.alignment=='START' or s.alignment=='END' then
        if s.anchor=='LEFT' or s.anchor=='RIGHT' then
            local edge=s.alignment=='START' and 'TOP' or 'BOTTOM'; point=edge..point; relative=edge..relative
        else
            local edge=s.alignment=='START' and 'LEFT' or 'RIGHT'; point=point..edge; relative=relative..edge
        end
    end
    host:ClearAllPoints(); host:SetPoint(point,frame,relative,s.anchor=='LEFT' and -s.x or s.x,s.y)
    host:SetSize(s.size,s.size); host:SetAlpha(s.opacity/100)
end
function L.RawOffset(position,s)
    local sx=s.size+(s.spacingX or s.spacing); local sy=s.size+(s.spacingY or s.spacing)
    -- Fill vertical rows first, then advance columns. TOP grows upward;
    -- LEFT grows leftward. 0 preserves the old wrap layout on upgrade.
    if s.rows and s.rows>0 then
        local row=position%s.rows
        local col=math.floor(position/s.rows)
        return col*sx*(s.anchor=='LEFT' and -1 or 1),row*sy*(s.anchor=='TOP' and 1 or -1)
    end
    local primary,secondary=position,0
    if s.wrap and s.wrap>0 then primary=position%s.wrap; secondary=math.floor(position/s.wrap) end
    if s.anchor=='TOP' then return secondary*sx,primary*sy elseif s.anchor=='BOTTOM' then return secondary*sx,-primary*sy elseif s.anchor=='LEFT' then return -primary*sx,-secondary*sy end
    return primary*sx,-secondary*sy
end
function L.Bounds(slots,s)
    local minX,maxX,minY,maxY=0,0,0,0
    for _,slot in ipairs(slots) do local x,y=L.RawOffset(slot.position,s); minX=math.min(minX,x); maxX=math.max(maxX,x); minY=math.min(minY,y); maxY=math.max(maxY,y) end
    return minX,maxX,minY,maxY
end
function L.PositionOffset(position,s)
    local x,y=L.RawOffset(position,s); return x+(s.alignX or 0),y+(s.alignY or 0)
end
function L.Style(s,slots)
    local style={}; for k,v in pairs(s) do style[k]=v end
    local minX,maxX,minY,maxY=L.Bounds(slots,s)
    local a=s.alignment
    if a and a~='FIRST' then
        if s.anchor=='LEFT' or s.anchor=='RIGHT' then style.alignY=a=='START' and -maxY or a=='END' and -minY or -(minY+maxY)/2
        else style.alignX=a=='START' and -minX or a=='END' and -maxX or -(minX+maxX)/2 end
    end
    return style
end
function L.SlotOffset(rank,s)
    if not s.spread and s.own then return 0,0 end
    return L.PositionOffset(rank-1,s)
end
function L.RankText(text,s,rank)
    text:ClearAllPoints(); text:SetPoint(s.corner,s.rankX or 0,s.rankY or 0); text:SetFont(STANDARD_TEXT_FONT,s.font,s.outline=='NONE' and '' or (s.outline or 'OUTLINE'))
    local c=colors[s.color] or colors.WHITE; text:SetTextColor(c[1],c[2],c[3]); text:SetText(tostring(rank))
end
function L.MakePreview(host,s,slots,missing)
    local f=CreateFrame('Frame',nil,host); f:SetAllPoints(host)
    if f.SetFrameLevel then f:SetFrameLevel(host:GetFrameLevel()+30) end
    local banner=f:CreateFontString(nil,'OVERLAY'); banner:SetPoint('BOTTOM',f,'TOP',0,4); banner:SetFont(STANDARD_TEXT_FONT,12,'OUTLINE'); banner:SetTextColor(1,.82,.2); banner:SetText('PREVIEW')
    local chosen={}
    -- One sample per selected family, use rank 3 if present in the plan.
    for _,slot in ipairs(slots) do
        if not missing or (A.Alerts and A.Alerts.MissingAllowed(s,slot)) then
            if not chosen[slot.spell.key] or slot.rank==3 then chosen[slot.spell.key]=slot end
        end
    end
    for _,slot in pairs(chosen) do
        local iconFrame=CreateFrame('Frame',nil,f); iconFrame:SetSize(s.size,s.size)
        local x,y=L.PositionOffset(slot.position,s); iconFrame:SetPoint('CENTER',f,'CENTER',x,y)
        local bg=iconFrame:CreateTexture(nil,'BACKGROUND'); bg:SetAllPoints(); bg:SetColorTexture(0.07,0.07,0.07,1)
        if missing and A.Alerts then A.Alerts.MissingTile(iconFrame,s,slot.spell) else
            local icon=iconFrame:CreateTexture(nil,'ARTWORK'); icon:SetAllPoints(); icon:SetTexture(A:SpellIcon(slot.spell))
            local text=iconFrame:CreateFontString(nil,'OVERLAY'); L.RankText(text,s,slot.rank)
            if A.Alerts and s.coverBorder then A.Alerts.Cover(iconFrame,s,slot) end
        end
    end
    f:Hide(); return f
end
