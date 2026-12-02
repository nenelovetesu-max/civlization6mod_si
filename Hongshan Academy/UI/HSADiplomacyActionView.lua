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

-- 2026-12-02 祀的外交语音 ------------------------------------------------------
-- 祀没有自己的 3D 领袖，引擎用一个替身演员（上面已挪出画面）。替身播动画时会说它原本领袖的台词，
-- 用户听到的「默认文明语音」就是它。祀在场时每帧发一次 Stop_Leader_Speech 压掉替身的台词
-- （原版跳过过场时也用这个事件，只停领袖台词，不停音乐）；
-- 祀（AI）主动发起下列语句时，再播她自己的语音（Hongshan_Music.bnk 里的 HSA_SI_*）。
-- 只认祀发给本地玩家的初始语句（SubType 为 NONE）：玩家发起的、对玩家提议的回应都不播。
-- 银行里没有对应的 Stop 事件，关掉外交界面后长句会继续播完。
local SI_VOICE = {
    DIPLOMATIC_KUDO = "HSA_SI_KUDO", DIPLOMATIC_HIDDEN_AGENDA_KUDO = "HSA_SI_KUDO",
    DIPLOMATIC_WARNING = "HSA_SI_WARNING", DIPLOMATIC_HIDDEN_AGENDA_WARNING = "HSA_SI_WARNING",
    DENOUNCE = "HSA_SI_DENOUNCE",
    MAKE_PEACE = "HSA_SI_PEACE",
    MAKE_ALLIANCE = "HSA_SI_ALLIANCE_INVITE",
    DEFEAT = "HSA_SI_DEFEAT",
}
local voiced = {}
local statement = OnDiplomacyStatement
function OnDiplomacyStatement(fromPlayer, toPlayer, kVariants)
    statement(fromPlayer, toPlayer, kVariants)
    local ok, err = pcall(function()
        if toPlayer ~= Game.GetLocalPlayer() then return end
        local config = PlayerConfigurations[fromPlayer]
        if not config or config:GetLeaderTypeName() ~= "LEADER_HONGSHAN_SI" then return end
        local typeName = DiplomacyManager.GetKeyName(kVariants.StatementType)
        local subName = DiplomacyManager.GetKeyName(kVariants.StatementSubType)
        local event = typeName and SI_VOICE[typeName]
        if not event or (subName ~= nil and subName ~= "NONE") then return end
        local key = tostring(kVariants.SessionID) .. "/" .. typeName
        if voiced[key] then return end
        voiced[key] = true
        UI.PlaySound("Stop_Leader_Speech")
        UI.PlaySound(event)
        print("HSA voice: " .. typeName .. " -> " .. event)
    end)
    if not ok then print("HSA voice error: " .. tostring(err)) end
end
local hushLogged = false
ContextPtr:SetUpdate(function()
    if not siSelected then hushLogged = false; return end
    UI.PlaySound("Stop_Leader_Speech")
    if not hushLogged then hushLogged = true; print("HSA voice: Si on screen, muting stand-in leader speech") end
end)
