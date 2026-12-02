-- Keep the native placement icons and tooltips; the stock Neighborhood branch
-- only knows about appeal, so supply the complete Yuanyuan preview there.
if not GetAdjacentYieldBonusString then include("DistrictPlotIconManager") end
include("HSAWonderYields")

local baseBonus = GetAdjacentYieldBonusString
local manor = GameInfo.Districts["DISTRICT_HONGSHAN_YUANYUAN"]

function GetAdjacentYieldBonusString(district, city, plot)
    local icons, details, requirements = baseBonus(district, city, plot)
    if not manor or district ~= manor.Index or not city or not plot then
        return icons, details, requirements
    end

    local _, lines, housing = HSAWonderYields.YuanyuanDetails(plot, city:GetOwner(), city, false)
    if housing == nil then return icons, details, requirements end
    return "[ICON_Housing]+" .. housing, table.concat(lines,"[NEWLINE]"), requirements
end
