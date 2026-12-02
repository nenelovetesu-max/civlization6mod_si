include("DiplomacyActionView_Expansion2")
-- Keep the original screen-loaded event and diplomacy session lifecycle.
-- Move only Si's 3D actor outside the viewport. LeaderScene draws her static portrait.
local siSelected = false
local function positionPortrait()
    if not siSelected then return end
    local anchor = Controls.LeaderAnchor
    local previous = anchor:GetOffsetX()
    local width = UIManager:GetScreenSizeVal()
    anchor:SetOffsetX(width * 4)
    anchor:ReprocessAnchoring()
    UI.SetLeaderPosition(anchor:GetScreenOffset())
    anchor:SetOffsetX(previous)
    anchor:ReprocessAnchoring()
    Controls.FallbackLeaderImage:SetHide(true)
end
local show = ShowLeader
function ShowLeader(player)
    local previous = siSelected
    siSelected = PlayerConfigurations[player:GetID()]:GetLeaderTypeName() == "LEADER_HONGSHAN_SI"
    if previous and not siSelected then UI.SetLeaderPosition(Controls.LeaderAnchor:GetScreenOffset()) end
    show(player)
    positionPortrait()
end
local selectPlayer = SelectPlayer
function SelectPlayer(...)
    selectPlayer(...)
    positionPortrait()
end
local loaded = OnLeaderLoaded
function OnLeaderLoaded(...)
    loaded(...)
    positionPortrait()
end
local cinema = ShowCinemaMode
function ShowCinemaMode(...)
    cinema(...)
    positionPortrait()
end
