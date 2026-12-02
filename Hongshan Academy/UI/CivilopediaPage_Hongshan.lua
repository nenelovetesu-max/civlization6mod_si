include("HSAAdjacency")
if type(Initialize) ~= "function" or HSAAdjacency.PediaWrapped then return end
HSAAdjacency.PediaWrapped = true

-- CivilopediaScreen calls Initialize after scanning all CivilopediaPage_ files.
-- Hook the final district layout once the stock or HD page has registered it.
local initialize = Initialize
function Initialize(...)
    local districtLayout = PageLayouts.District
    if type(districtLayout) == "function" then
        PageLayouts.District = function(page)
            -- The stock page reads here. HD's sorter filters in UnitPanel.
            return HSAAdjacency.WithDistrictRows(districtLayout, page)
        end
    end
    return initialize(...)
end
