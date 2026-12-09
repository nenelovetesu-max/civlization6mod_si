-- Use Quick Deals' diplomacy layer when enabled. It suppresses background quotes and
-- yields the screen to real diplomatic events before they reach the leader view.
if Modding.IsModActive("5aceed03-8639-4a81-8cbf-03f54d543502") then
    pcall(include, "diplomacyactionview_qd")
end
if OnDiplomacyStatement == nil then include("DiplomacyActionView_Expansion2") end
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
-- 回落到通用句时不播。称赞/警告的主句是 KUDO_EXIT / WARNING_EXIT；主句不是祀的键时，再查一遍理由键。
-- 交易 / 索取的回应只在「从交易界面回来」时显示（原版 MakeDeal / MakeDemand_ApplyStatement 的同一条件），语音也只在那时播。
-- 播新语音前、换到别的领袖、关掉外交界面时发 HSA_SI_STOP（停掉祀的全部语音，淡出 0.3 秒）。
local SI_VOICE = {  -- 文本键词干 -> Hongshan_Music.bnk 里的事件
    FIRST_MEET = "HSA_SI_FIRST_MEET",                             -- 初次相见
    GREETING = "HSA_SI_GREETING",                                 -- 再次问候（每次打开和她的外交界面）
    KUDO_EXIT = "HSA_SI_KUDO", KUDO = "HSA_SI_KUDO",              -- 称赞（KUDO 是议程理由键，只作后备）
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
    -- 2026-12-02 第 2 批：其余原来显示通用句的键，台词和语音都取自 si.list / si 文件夹（同一编号）
    DELEGATION_FROM_AI = "HSA_SI_B164",  -- 她想派外交团来
    ACCEPT_DELEGATION_FROM_AI = "HSA_SI_B268",  -- 你接受她的外交团
    REJECT_DELEGATION_FROM_AI = "HSA_SI_B096",  -- 你拒绝她的外交团
    ACCEPT_DELEGATION_FROM_HUMAN = "HSA_SI_A080",  -- 你派外交团，她接受
    REJECT_DELEGATION_FROM_HUMAN = "HSA_SI_B114",  -- 你派外交团，她拒绝
    EMBASSY_FROM_AI = "HSA_SI_B038",  -- 她想在你首都建大使馆
    ACCEPT_EMBASSY_FROM_AI = "HSA_SI_B046",  -- 你同意她建大使馆
    REJECT_EMBASSY_FROM_AI = "HSA_SI_B089",  -- 你拒绝她建大使馆
    ACCEPT_EMBASSY_FROM_HUMAN = "HSA_SI_A104",  -- 你想在她首都建大使馆，她同意
    REJECT_EMBASSY_FROM_HUMAN = "HSA_SI_B022",  -- 你想在她首都建大使馆，她拒绝
    OPEN_BORDERS_FROM_AI = "HSA_SI_A286",  -- 她请求你开放边境
    ACCEPT_OPEN_BORDERS_FROM_AI = "HSA_SI_A288",  -- 你同意开放边境
    REJECT_OPEN_BORDERS_FROM_AI = "HSA_SI_A281",  -- 你拒绝开放边境
    ACCEPT_OPEN_BORDERS_FROM_HUMAN = "HSA_SI_B138",  -- 你请求开放边境，她同意
    REJECT_OPEN_BORDERS_FROM_HUMAN = "HSA_SI_A142",  -- 你请求开放边境，她拒绝
    DECLARE_FRIEND_FROM_AI = "HSA_SI_A164",  -- 她提议宣布友好
    REJECT_DECLARE_FRIEND_FROM_HUMAN = "HSA_SI_A083",  -- 你提议宣布友好，她拒绝
    DENOUNCE_FROM_HUMAN = "HSA_SI_A134",  -- 你谴责她
    ACCEPT_MAKE_PEACE_FROM_AI = "HSA_SI_A050",  -- 她求和，你接受
    REJECT_MAKE_PEACE_FROM_AI = "HSA_SI_A209",  -- 她求和，你拒绝
    MAKE_PEACE_AI_ACCEPT_DEAL = "HSA_SI_A207",  -- 你求和，她接受
    MAKE_PEACE_AI_REFUSE_DEAL = "HSA_SI_B094",  -- 你求和，她拒绝
    REJECT_MAKE_DEAL_FROM_AI = "HSA_SI_A049",  -- 你拒绝她的交易
    MAKE_DEAL_AI_REFUSE_DEAL = "HSA_SI_A097",  -- 你提出交易，她拒绝
    HUMAN_ACCEPT_DEMAND_FROM_AI = "HSA_SI_B177",  -- 她向你索取，你答应
    HUMAN_REFUSE_DEMAND_FROM_AI = "HSA_SI_A165",  -- 她向你索取，你拒绝
    AI_ACCEPT_DEMAND = "HSA_SI_B097",  -- 你向她索取，她答应
    AI_REFUSE_DEMAND = "HSA_SI_B054",  -- 你向她索取，她拒绝
    FIRST_MEET_NEAR_INITIATOR_POSITIVE = "HSA_SI_A013",  -- 初次见面你友好回应后
    FIRST_MEET_NO_MANS_INFO_EXCHANGE = "HSA_SI_A139",  -- 两国不相邻，她提议互标首都
    FIRST_MEET_VISIT_RECIPIENT = "HSA_SI_A132",  -- 她邀请你去她附近的城市
    WARNING_TOO_MANY_TROOPS_NEAR_ME = "HSA_SI_A018",  -- 她警告你边境驻军太多
    WARNING_TOO_MANY_TROOPS_NEAR_ME_HUMAN_RESPONSE_POSITIVE = "HSA_SI_A160",  -- 你答应撤军
    WARNING_TOO_MANY_TROOPS_NEAR_ME_AI_RESPONSE_POSITIVE = "HSA_SI_B066",  -- 你警告她驻军，她道歉
    WARNING_TOO_MANY_TROOPS_NEAR_ME_AI_RESPONSE_NEGATIVE = "HSA_SI_A107",  -- 你警告她驻军，她顶回来
    WARNING_DONT_SETTLE_NEAR_ME_AI = "HSA_SI_A148",  -- 她警告你别在她附近建城
    WARNING_DONT_SETTLE_NEAR_ME_HUMAN_RESPONSE_POSITIVE = "HSA_SI_A186",  -- 你答应不在她附近建城
    WARNING_DONT_SETTLE_NEAR_ME_HUMAN_RESPONSE_NEGATIVE = "HSA_SI_A110",  -- 你拒绝
    WARNING_DONT_SETTLE_NEAR_ME_AI_RESPONSE_POSITIVE = "HSA_SI_B220",  -- 你警告她别在你附近建城，她退让
    WARNING_DONT_SETTLE_NEAR_ME_AI_RESPONSE_NEGATIVE = "HSA_SI_B122",  -- 你警告她别在你附近建城，她顶回来
    WARNING_STOP_SPYING_ON_ME_AI_RESPONSE_POSITIVE = "HSA_SI_A058",  -- 你警告她别派间谍，她道歉
    WARNING_STOP_SPYING_ON_ME_AI_RESPONSE_NEGATIVE = "HSA_SI_B106",  -- 你警告她别派间谍，她顶回来
    WARNING_STOP_SPYING_ON_ME_HUMAN_RESPONSE_POSITIVE = "HSA_SI_A035",  -- 她警告你别派间谍，你答应
    WARNING_STOP_SPYING_ON_ME_HUMAN_RESPONSE_NEGATIVE = "HSA_SI_B155",  -- 她警告你别派间谍，你拒绝
    WARNING_STOP_DIGGING_UP_ARTIFACTS_AI_RESPONSE_POSITIVE = "HSA_SI_A285",  -- 你警告她别挖文物，她道歉
    WARNING_STOP_DIGGING_UP_ARTIFACTS_AI_RESPONSE_NEGATIVE = "HSA_SI_A028",  -- 你警告她别挖文物，她顶回来
    WARNING_STOP_DIGGING_UP_ARTIFACTS_HUMAN_RESPONSE_POSITIVE = "HSA_SI_A087",  -- 她警告你别挖文物，你答应
    WARNING_STOP_DIGGING_UP_ARTIFACTS_HUMAN_RESPONSE_NEGATIVE = "HSA_SI_A342",  -- 她警告你别挖文物，你拒绝
    WARNING_STOP_CONVERTING_MY_CITIES_AI_RESPONSE_POSITIVE = "HSA_SI_A273",  -- 你警告她别传教，她答应
    WARNING_STOP_CONVERTING_MY_CITIES_AI_RESPONSE_NEGATIVE = "HSA_SI_A116",  -- 你警告她别传教，她顶回来
    WARNING_STOP_CONVERTING_MY_CITIES_HUMAN_RESPONSE_POSITIVE = "HSA_SI_B147",  -- 她警告你别传教，你答应
    WARNING_STOP_CONVERTING_MY_CITIES_HUMAN_RESPONSE_NEGATIVE = "HSA_SI_A252",  -- 她警告你别传教，你拒绝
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
local function playSiVoice(event)
    stopSiVoice()
    UI.PlaySound("Stop_Leader_Speech")
    UI.PlaySound(event)
    voicePlaying = true
end

-- Opening the leader overview from a portrait does not emit a statement.
local openOverview = OnOpenDiplomacyActionView
function OnOpenDiplomacyActionView(playerID)
    openOverview(playerID)
    local config = playerID and PlayerConfigurations[playerID]
    if config and playerID ~= Game.GetLocalPlayer() and ms_SelectedPlayerID == playerID
            and config:GetLeaderTypeName() == "LEADER_HONGSHAN_SI" then
        playSiVoice(SI_VOICE.GREETING)
        print("HSA voice: portrait -> " .. SI_VOICE.GREETING)
    end
end

-- The engine reuses session IDs, including zero, for consecutive proposals.
local closeSession = OnDiplomacySessionClosed
function OnDiplomacySessionClosed(sessionID)
    voiced[sessionID] = nil
    closeSession(sessionID)
end

local statement = QD_BASE_OnDiplomacyStatement or OnDiplomacyStatement
local function OnHongshanDiplomacyStatement(fromPlayer, toPlayer, kVariants)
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
        if (typeName == "MAKE_DEAL" or typeName == "MAKE_DEMAND") and not (DEAL_RESPONSES[subName or ""]
                and (typeName == "MAKE_DEMAND"
                    or (kVariants.RespondingToDealAction ~= DealProposalAction.EQUALIZE
                        and kVariants.RespondingToDealAction ~= DealProposalAction.INSPECT))) then
            return  -- 交易 / 索取界面里的提议和自动估价不在对话框显示台词，不播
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
        local session = kVariants.SessionID
        if session ~= nil then
            if voiced[session] == stem then return end
            voiced[session] = stem
        end
        playSiVoice(event)
        print("HSA voice: " .. tag .. " -> " .. event)
    end)
    if not ok then print("HSA voice error: " .. tostring(err)) end
end
if QD_BASE_OnDiplomacyStatement and QD_BASE_LateInitialize then
    QD_BASE_OnDiplomacyStatement = OnHongshanDiplomacyStatement
    local baseLateInitialize = QD_BASE_LateInitialize
    function QD_BASE_LateInitialize(...)
        -- The base initializer registers the current global handler. Give Quick Deals
        -- the same handler it will remove before it installs its own dispatcher.
        local dispatcher = OnDiplomacyStatement
        OnDiplomacyStatement = OnHongshanDiplomacyStatement
        baseLateInitialize(...)
        OnDiplomacyStatement = dispatcher
    end
else
    OnDiplomacyStatement = OnHongshanDiplomacyStatement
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
    voiced = {}
    stopSiVoice()
    hide(...)
end
if GameCapabilities.HasCapability("CAPABILITY_DIPLOMACY") then
    ContextPtr:SetHideHandler(OnHide)
end
