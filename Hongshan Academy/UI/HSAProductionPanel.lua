for _, file in ipairs({"DL_ProductionPanel", "ProductionPanel_Babylon_Heroes", "ProductionPanel"}) do
    include(file)
    if Initialize then break end
end
include("ToolTipLoader_Hongshan")

-- Project rows use a 40 px icon slot; district rows use a 48 px slot.
-- Align Fireworks to the district column and restore reused instances.
local populate = PopulateGenericItemData
local originalOffsets = setmetatable({}, { __mode = "k" })
if populate then
    function PopulateGenericItemData(instance, item)
        populate(instance, item)
        local icon = instance.Icon
        if item.Type == "PROJECT_HONGSHAN_FIREWORKS" then
            local original = originalOffsets[icon] or icon:GetOffsetX()
            originalOffsets[icon] = original
            icon:SetOffsetX(original + 4)
        elseif originalOffsets[icon] ~= nil then
            icon:SetOffsetX(originalOffsets[icon])
            originalOffsets[icon] = nil
        end
    end
end
