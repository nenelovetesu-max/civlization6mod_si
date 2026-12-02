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
-- （原版跳过过场时也用这个事件，只停领袖台词，不停音乐）。
-- 祀自己的语音跟着屏幕上的台词走：用原版同样的查法（ExtractStatement + DiplomacyManager.FindTextKey）
-- 算出这句话实际显示的文本键，是祀自己的键（LOC_DIPLO_<词干>_LEADER_HONGSHAN_SI_<心情>）才播；
-- 回落到通用句时不播。隐藏议程的称赞/警告，祀的句子在理由文本里，所以理由键也查一遍。
-- 交易回应只在「从交易界面回来」时显示（原版 MakeDeal_ApplyStatement 的同一条件），语音也只在那时播。
-- 播新语音前、换到别的领袖、关掉外交界面时发 HSA_SI_STOP（停掉祀的全部语音，淡出 0.3 秒）。
local SI_VOICE = {  -- 文本键词干 -> Hongshan_Music.bnk 里的事件
    FIRST_MEET = "HSA_SI_FIRST_MEET",                             -- 初次相见
    GREETING = "HSA_SI_GREETING",                                 -- 再次问候（每次打开和她的外交界面）
    KUDO_EXIT = "HSA_SI_KUDO", KUDO = "HSA_SI_KUDO",              -- 称赞（KUDO 是隐藏议程的理由键）
    WARNING_EXIT = "HSA_SI_WARNING", WARNING = "HSA_SI_WARNING",  -- 警告
    DECLARE_WAR_FROM_HUMAN = "HSA_SI_WAR_FROM_HUMAN",             -- 你向她宣战：「呆货。」
    DECLARE_WAR_FROM_AI = "HSA_SI_WAR_FROM_AI",                   -- 她向你宣战：「全力施为吧……」
    DEFEAT_FROM_HUMAN = "HSA_SI_DEFEAT", DEFEAT_FROM_AI = "HSA_SI_DEFEAT",  -- 战败
    MAKE_DEAL_AI_ACCEPT_DEAL = "HSA_SI_GIFT_RECV",                -- 赠礼：你提出交易（含白送她东西）、她接受
    MAKE_ALLIANCE_FROM_AI = "HSA_SI_ALLIANCE_INVITE",             -- 主动邀请结盟
    ACCEPT_MAKE_ALLIANCE_FROM_AI = "HSA_SI_ALLIANCE_ACCEPT",      -- 结盟成立
    ACCEPT_DECLARE_FRIEND_FROM_HUMAN = "HSA_SI_FRIEND_ACCEPT",    -- 被宣友
    DENOUNCE_FROM_AI = "HSA_SI_DENOUNCE",                         -- 谴责
    MAKE_PEACE_FROM_AI = "HSA_SI_PEACE",                          -- 和平提议
    ACCEPT_DECLARE_FRIEND_FROM_AI = "HSA_SI_FRIEND_OFFER_ACCEPTED",  -- 她提议宣友，你接受（si_B012）
    REJECT_DECLARE_FRIEND_FROM_AI = "HSA_SI_FRIEND_OFFER_REJECTED",  -- 她提议宣友，你拒绝（si_B203）
    ACCEPT_MAKE_DEAL_FROM_AI = "HSA_SI_DEAL_OFFER_ACCEPTED",         -- 她提出交易，你接受（si_B140 后半段）
    REJECT_MAKE_ALLIANCE_FROM_AI = "HSA_SI_WAR_FROM_HUMAN",          -- 结盟没谈成：「呆货。」，与你宣战同一段
}
local DEAL_RESPONSES = { HUMAN_ACCEPT_DEAL = true, HUMAN_REFUSE_DEAL = true, AI_ACCEPT_DEAL = true, AI_REFUSE_DEAL = true }
local voiced = {}
local voicePlaying = false
local function siStem(key)
    if type(key) ~= "string" then return nil end
    return key:match("^LOC_DIPLO_(.-)_LEADER_HONGSHAN_SI_")
end
local function stopSiVoice()
    if not voicePlaying then return end
    voicePlaying = false
    UI.PlaySound("HSA_SI_STOP")
end
local statement = OnDiplomacyStatement
function OnDiplomacyStatement(fromPlayer, toPlayer, kVariants)
    statement(fromPlayer, toPlayer, kVariants)
    local ok, err = pcall(function()
        local localPlayer = Game.GetLocalPlayer()
        if toPlayer ~= localPlayer and fromPlayer ~= localPlayer then return end
        local speaker = kVariants.FromPlayer
        if speaker == nil or speaker == localPlayer then return end
        local config = PlayerConfigurations[speaker]
        if not config or config:GetLeaderTypeName() ~= "LEADER_HONGSHAN_SI" then return end
        if ms_ActiveSessionID == nil then return end  -- 原版判定会话无效、已关掉，什么都没显示
        local typeName = DiplomacyManager.GetKeyName(kVariants.StatementType)
        if typeName == nil then return end
        local subName = DiplomacyManager.GetKeyName(kVariants.StatementSubType)
        if typeName == "MAKE_DEAL" and not (DEAL_RESPONSES[subName or ""]
                and kVariants.RespondingToDealAction ~= DealProposalAction.EQUALIZE
                and kVariants.RespondingToDealAction ~= DealProposalAction.INSPECT) then
            return  -- 交易界面里的提议和自动估价不在对话框显示台词，不播
        end
        local handler = GetStatementHandler(typeName)
        local mood = GetStatementMood(speaker, kVariants.FromPlayerMood)
        local parsed = handler.ExtractStatement(handler, typeName, subName, speaker, mood, kVariants.Initiator)
        local key = parsed.StatementText and DiplomacyManager.FindTextKey(parsed.StatementText, speaker, kVariants.FromMood, toPlayer)
        local stem = siStem(key)
        if not (stem and SI_VOICE[stem]) and parsed.ReasonText then
            local reasonKey = DiplomacyManager.FindReasonTextKey(parsed.ReasonText, speaker, kVariants.AiReason, kVariants.AiModifier)
            local reasonStem = siStem(reasonKey)
            if reasonStem and SI_VOICE[reasonStem] then key, stem = reasonKey, reasonStem end
        end
        local event = stem and SI_VOICE[stem]
        local tag = typeName .. "/" .. tostring(subName) .. " " .. tostring(key)
        if not event then
            print("HSA voice: " .. tag .. " (no voice)")
            return
        end
        local once = tostring(kVariants.SessionID) .. "/" .. stem
        if voiced[once] then return end
        voiced[once] = true
        stopSiVoice()
        UI.PlaySound("Stop_Leader_Speech")
        UI.PlaySound(event)
        voicePlaying = true
        print("HSA voice: " .. tag .. " -> " .. event)
    end)
    if not ok then print("HSA voice error: " .. tostring(err)) end
end
local hushLogged = false
ContextPtr:SetUpdate(function()
    if not siSelected then
        hushLogged = false
        stopSiVoice()  -- 换到别的领袖
        return
    end
    UI.PlaySound("Stop_Leader_Speech")
    if not hushLogged then hushLogged = true; print("HSA voice: Si on screen, muting stand-in leader speech") end
end)
-- 原版在 Initialize()（加载时）就把隐藏处理器注册成了原来的 OnHide，所以这里包装后要重新注册一次。
local hide = OnHide
function OnHide(...)
    stopSiVoice()
    hide(...)
end
if GameCapabilities.HasCapability("CAPABILITY_DIPLOMACY") then
    ContextPtr:SetHideHandler(OnHide)
end
