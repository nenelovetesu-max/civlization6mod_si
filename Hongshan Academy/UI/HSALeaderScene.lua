include("LeaderScene")

-- The portrait belongs to the in-game diplomacy scene only; the leader
-- selection screen shares this context, so gate on the game having started.
local function InGameOnly()
    local ok, turn = pcall(function() return Game and Game.GetCurrentGameTurn and Game.GetCurrentGameTurn() end)
    if not ok or type(turn) ~= "number" then return true end
    return turn > 0
end

local generate = GenerateLayers
local portrait
function GenerateLayers(playerID)
    generate(playerID)
    local config = PlayerConfigurations[playerID]
    local show = InGameOnly() and config and config:GetLeaderTypeName() == "LEADER_HONGSHAN_SI"
    if show and not portrait then
        portrait = {}
        ContextPtr:BuildInstanceForControl("Layer", portrait, Controls.LeaderScene)
        portrait.Background_Image:SetTexture("HSA_SI_DIPLO_PORTRAIT.dds")
        portrait.Background_Image:SetAnchor("R,C")
        portrait.Background_Anim:SetToBeginning()
        portrait.Background_Anim:Stop()
    end
    if portrait then
        portrait.Background_Anim:SetHide(not show)
        if show then
            local w,h = UIManager:GetScreenSizeVal()
            local side = math.floor(math.min(w * 0.85,h * 1.350) + 0.5)
            portrait.Background_Image:SetSizeVal(side,side)
            portrait.Background_Image:SetOffsetX(math.floor(w * 0.015))
            portrait.Background_Image:SetOffsetY(math.floor(h * 0.02))
            portrait.Background_Image:ReprocessAnchoring()
        end
    end
end
