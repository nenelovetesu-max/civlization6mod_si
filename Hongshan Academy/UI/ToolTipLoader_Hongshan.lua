-- The stock district generator calls this helper. HD uses its own sorter, which
-- is hooked in Hongshan_UnitPanel.lua where HD_Utils is loaded.
include("HSAAdjacency")
if not ToolTipHelper or not ToolTipHelper.GetAdjacencyBonuses or ToolTipHelper.HSASplitAdjacency then return end
ToolTipHelper.HSASplitAdjacency = true
local original = ToolTipHelper.GetAdjacencyBonuses

function ToolTipHelper.GetAdjacencyBonuses(source, field, key)
    if field ~= "DistrictType" then return original(source, field, key) end
    local district = GameInfo.Districts[key]
    key = district and district.DistrictType or key
    local si = HSAAdjacency.LocalIsSi()
    local descriptions = {}
    local rows = HSAAdjacency.FilterRows(source, function(row)
        if row.DistrictType ~= key then return false end
        local visibility = HSAAdjacency.Classify(row.YieldChangeId, si)
        if visibility == "hide" then return false end
        local line = visibility == "si" and HSAAdjacency.SiLine(row.YieldChangeId)
        if line then table.insert(descriptions, line) end
        return not line
    end)
    local lines = original(rows, field, key)
    for _, line in ipairs(descriptions) do table.insert(lines, line) end
    return lines
end
