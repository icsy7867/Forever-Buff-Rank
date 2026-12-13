local _, A = ...
A.Layout={}
local L=A.Layout
local opposite={RIGHT='LEFT',LEFT='RIGHT',TOP='BOTTOM',BOTTOM='TOP'}
local colors={WHITE={1,1,1},GOLD={1,.82,.2},GREEN={.3,1,.45},CYAN={.3,.9,1},RED={1,.32,.32}}
function L.Anchor(host, frame, s)
    host:ClearAllPoints(); host:SetPoint(opposite[s.anchor],frame,s.anchor,s.anchor=='LEFT' and -s.x or s.x,s.y)
    host:SetSize(s.size,s.size); host:SetAlpha(s.opacity/100)
end
function L.PositionOffset(position,s)
    local stride=s.size+s.spacing
    -- Fill vertical rows first, then advance columns. TOP grows upward;
    -- LEFT grows leftward. 0 preserves the old wrap layout on upgrade.
    if s.rows and s.rows>0 then
        local row=position%s.rows
        local col=math.floor(position/s.rows)
        return col*stride*(s.anchor=='LEFT' and -1 or 1),row*stride*(s.anchor=='TOP' and 1 or -1)
    end
    local primary,secondary=position,0
    if s.wrap and s.wrap>0 then primary=position%s.wrap; secondary=math.floor(position/s.wrap) end
    local d,c=primary*stride,secondary*stride
    if s.anchor=='TOP' then return c,d elseif s.anchor=='BOTTOM' then return c,-d elseif s.anchor=='LEFT' then return -d,-c end
    return d,-c
end
function L.SlotOffset(rank,s)
    if not s.spread and s.own then return 0,0 end
    return L.PositionOffset(rank-1,s)
end
function L.RankText(text,s,rank)
    text:ClearAllPoints(); text:SetPoint(s.corner,0,0); text:SetFont(STANDARD_TEXT_FONT,s.font,s.outline=='NONE' and '' or (s.outline or 'OUTLINE'))
    local c=colors[s.color] or colors.WHITE; text:SetTextColor(c[1],c[2],c[3]); text:SetText(tostring(rank))
end
function L.MakePreview(host,s,slots)
    local f=CreateFrame('Frame',nil,host); f:SetAllPoints(host)
    local chosen={}
    -- One sample per selected family, use rank 3 if present in the plan.
    for _,slot in ipairs(slots) do
        if not chosen[slot.spell.key] or slot.rank==3 then chosen[slot.spell.key]=slot end
    end
    for _,slot in pairs(chosen) do
        local iconFrame=CreateFrame('Frame',nil,f); iconFrame:SetSize(s.size,s.size)
        local x,y=L.PositionOffset(slot.position,s); iconFrame:SetPoint('CENTER',f,'CENTER',x,y)
        local icon=iconFrame:CreateTexture(nil,'ARTWORK'); icon:SetAllPoints(); icon:SetTexture(A:SpellIcon(slot.spell))
        local text=iconFrame:CreateFontString(nil,'OVERLAY'); L.RankText(text,s,slot.rank)
    end
    f:Hide(); return f
end
