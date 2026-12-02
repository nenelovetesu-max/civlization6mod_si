for _, file in ipairs({"DL_TechTree", "TechTree_Expansion2", "TechTree"}) do
    include(file)
    if Initialize then break end
end
include("ToolTipLoader_Hongshan")
