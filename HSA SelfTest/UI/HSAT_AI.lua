-- 宏山科学院 自检 · 祀作为 AI（仅测试用）  selftest-ai-6
-- 输出以 "HSATEST: [UI]" 开头写入 Lua.log；组名带「AI·」前缀，与 HSAT_UI 的组区分。
--   AI·外交文本   祀的外交 key（数量见日志）都有译文且格式正常；宣战两条没写反；命名模式与原版领袖对照
--   AI·宣战倾向   Hongshan_AI_War.sql 的三张表是否写进数据库
--   AI·生产偏好   Hongshan_AI_Moliang.sql：祀训练单位时偏好墨魉（Units 名单，Value 20）是否写进数据库
--   AI·议程       AGENDA_HONGSHAN_CHILDLIKE 的绑定链
--   AI·领袖登场   数据库绑定 + 本局是否有 AI 祀
--   AI·宣战观察   （仅本局有 AI 祀）祀主动宣战只记 WARN，不判 FAIL
--   AI·行动观察   （仅本局有 AI 祀）每 10 回合：第 10 回合起应已建城（判定）；墨魉个数（其中自己训练的）与次数、
--                 累计加速次数、完工落款 / 闲置落款次数、连续闲置回合（只记 INFO，AI 何时用由局势决定）；
--                 AI 祀每训练 / 购买一个单位记一行 INFO，每 10 回合汇总一次并列出各城在造什么（ai-6）
-- 与 HSAT_UI 互不依赖：不读看板、不发 EXECUTE_SCRIPT。无论玩家扮演谁都会跑。

local VERSION = "selftest-ai-6"
-- 引擎的 print 会把消息当 printf 格式串：「1% x 3」里的「% x」被吃成十六进制乱码，「70% =」丢掉「% 」。所以 % 先写成 %%。
local function log(s) print((("HSATEST: [UI] " .. tostring(s)):gsub("%%", "%%%%"))) end
local function S(fn, fb) local ok, r = pcall(fn); if ok and r ~= nil then return r end; return fb end
local function Num(v) return tonumber(v) or 0 end
local function Truthy(v) return v == true or v == 1 end
local function Trim(s) s = tostring(s or ""); s = s:gsub("^%s+", ""); s = s:gsub("%s+$", ""); return s end

-- 计数与分组 ----------------------------------------------------------------
local total = { PASS = 0, FAIL = 0, SKIP = 0, WARN = 0 }
local groups, ORDER = {}, {}
local function G(name)
	local g = groups[name]
	if not g then g = { state = "未运行", PASS = 0, FAIL = 0, SKIP = 0, WARN = 0 }; groups[name] = g; ORDER[#ORDER + 1] = name end
	return g
end
local cur = "未分组"
local function Record(kind, name, detail)
	local g = G(cur)
	g[kind] = g[kind] + 1; total[kind] = total[kind] + 1
	log(kind .. " [" .. cur .. "] " .. tostring(name) .. (detail ~= nil and (" | " .. tostring(detail)) or ""))
end
local function check(name, cond, detail) Record(cond and "PASS" or "FAIL", name, detail); return cond and true or false end
local function skip(name, why) Record("SKIP", name, why) end
local function warn(name, detail) Record("WARN", name, detail) end
local function RunGroup(name, fn, ...)
	local prev = cur; cur = name
	local g = G(name); if g.state == "未运行" then g.state = "进行中" end
	local ok, err = pcall(fn, ...)
	if not ok then Record("FAIL", "脚本出错", err) end
	if g.state == "进行中" then g.state = "已运行" end
	cur = prev
end
local function Status(tag)
	local parts = {}
	for _, n in ipairs(ORDER) do
		local g = groups[n]
		parts[#parts + 1] = string.format("%s=%s(P%d F%d S%d W%d)", n, g.state, g.PASS, g.FAIL, g.SKIP, g.WARN)
	end
	log(string.format("STATUS 界面端·AI %s | PASS %d FAIL %d SKIP %d WARN %d | %s", tag or "", total.PASS, total.FAIL, total.SKIP, total.WARN, table.concat(parts, "  ")))
end
for _, n in ipairs({ "AI·外交文本", "AI·宣战倾向", "AI·生产偏好", "AI·议程", "AI·领袖登场", "AI·宣战观察", "AI·行动观察" }) do G(n) end

-- 常量与工具 ----------------------------------------------------------------
local LEADER       = "LEADER_HONGSHAN_SI"
local CIV          = "CIVILIZATION_HONGSHAN_ACADEMY"
local TRAIT_LEADER = "TRAIT_LEADER_HONGSHAN_SI"
local AGENDA       = "AGENDA_HONGSHAN_CHILDLIKE"
local AGENDA_TRAIT = "TRAIT_AGENDA_HONGSHAN_CHILDLIKE"
local WAR_LIST     = "HSA_SI_WAR_LIMITS"
local WAR_ITEMS    = { "DIPLOACTION_DECLARE_SURPRISE_WAR", "DIPLOACTION_DECLARE_FORMAL_WAR", "DIPLOACTION_DECLARE_WAR_MINOR_CIV" }
local UNIT_LIST    = "HSA_SI_MOLIANG_UNITS"
local MOLIANG      = "UNIT_HONGSHAN_MOLIANG"
local UNIT_VALUE   = 20

local function Rows(tbl, pred)
	local ok, t = pcall(function() return GameInfo[tbl] end)
	if not ok or t == nil then return nil, "GameInfo 里没有表 " .. tbl end
	local out = {}
	local ok2, err = pcall(function() for r in t() do if pred == nil or pred(r) then out[#out + 1] = r end end end)
	if not ok2 then return nil, "遍历 " .. tbl .. " 出错: " .. tostring(err) end
	return out
end
local function Row(tbl, key) return S(function() return GameInfo[tbl][key] end) end
-- 2026-12-02：游戏里的 Lua 用 "[\228-\233]" 这类高位字节区间匹配不到汉字（上一局中文台词全被判成「不是中文」），改成逐字节比较
local function HasCJK(s)
	if type(s) ~= "string" then return false end
	for i = 1, #s - 2 do
		local a, b, c = s:byte(i, i + 2)
		if a >= 228 and a <= 233 and b >= 128 and b <= 191 and c >= 128 and c <= 191 then return true end
	end
	return false
end
local function Translated(k) local s = Locale.Lookup(k); return s ~= k and s ~= "", s end
local function BadText(s)
	if type(s) ~= "string" or s == "" then return "空" end
	if s:find("LOC_", 1, true) then return "含未翻译键" end
	if s:find("{%d+_") or s:find("{%d+}") then return "含未替换参数" end
	if s:find("%[ICON_[^%]]*$") then return "图标标记未闭合" end
	return nil
end

-- 1. 外交文本 ----------------------------------------------------------------
local DIPLO = {
	{ "FIRST_MEET", "ANY" }, { "GREETING", "ANY" },
	{ "KUDO", "REASON_ANY" }, { "WARNING", "REASON_ANY" },
	{ "DECLARE_WAR_FROM_AI", "ANY" }, { "DECLARE_WAR_FROM_HUMAN", "ANY" },
	{ "DEFEAT_FROM_HUMAN", "ANY" },
	{ "MAKE_DEAL_AI_ACCEPT_DEAL", "ANY" }, { "ACCEPT_MAKE_ALLIANCE_FROM_HUMAN", "ANY" },
	{ "ACCEPT_DECLARE_FRIEND_FROM_HUMAN", "ANY" },
	{ "DENOUNCE_FROM_AI", "ANY" }, { "MAKE_PEACE_FROM_AI", "ANY" }, { "MAKE_ALLIANCE_FROM_AI", "ANY" },
	-- 2026-12-02 补：通用版是空文本，祀没有专属键时界面一片空白（礼物 / 警告的离场句），或用通用台词（战败）
	{ "KUDO_EXIT", "ANY" }, { "WARNING_EXIT", "ANY" }, { "DEFEAT_FROM_AI", "ANY" },
	-- 结盟成立时游戏读的是 FROM_AI 这个键（上面的 FROM_HUMAN 没有语句用到）
	{ "ACCEPT_MAKE_ALLIANCE_FROM_AI", "ANY" },
	-- 2026-12-02 用户给的：她提议宣友你接受 / 拒绝、她提交易你接受、结盟没谈成（呆货）
	{ "ACCEPT_DECLARE_FRIEND_FROM_AI", "ANY" }, { "REJECT_DECLARE_FRIEND_FROM_AI", "ANY" },
	{ "ACCEPT_MAKE_DEAL_FROM_AI", "ANY" }, { "REJECT_MAKE_ALLIANCE_FROM_AI", "ANY" },
	-- 2026-12-02 第 2 批：其余原来显示通用句的键（台词取自 si.list）
	{ "DELEGATION_FROM_AI", "ANY" }, { "ACCEPT_DELEGATION_FROM_AI", "ANY" },
	{ "REJECT_DELEGATION_FROM_AI", "ANY" }, { "ACCEPT_DELEGATION_FROM_HUMAN", "ANY" },
	{ "REJECT_DELEGATION_FROM_HUMAN", "ANY" }, { "EMBASSY_FROM_AI", "ANY" },
	{ "ACCEPT_EMBASSY_FROM_AI", "ANY" }, { "REJECT_EMBASSY_FROM_AI", "ANY" },
	{ "ACCEPT_EMBASSY_FROM_HUMAN", "ANY" }, { "REJECT_EMBASSY_FROM_HUMAN", "ANY" },
	{ "OPEN_BORDERS_FROM_AI", "ANY" }, { "ACCEPT_OPEN_BORDERS_FROM_AI", "ANY" },
	{ "REJECT_OPEN_BORDERS_FROM_AI", "ANY" }, { "ACCEPT_OPEN_BORDERS_FROM_HUMAN", "ANY" },
	{ "REJECT_OPEN_BORDERS_FROM_HUMAN", "ANY" }, { "DECLARE_FRIEND_FROM_AI", "ANY" },
	{ "REJECT_DECLARE_FRIEND_FROM_HUMAN", "ANY" }, { "DENOUNCE_FROM_HUMAN", "ANY" },
	{ "ACCEPT_MAKE_PEACE_FROM_AI", "ANY" }, { "REJECT_MAKE_PEACE_FROM_AI", "ANY" },
	{ "MAKE_PEACE_AI_ACCEPT_DEAL", "ANY" }, { "MAKE_PEACE_AI_REFUSE_DEAL", "ANY" },
	{ "REJECT_MAKE_DEAL_FROM_AI", "ANY" }, { "MAKE_DEAL_AI_REFUSE_DEAL", "ANY" },
	{ "MAKE_DEAL_AI_ADJUST_DEAL", "ANY" }, { "HUMAN_ACCEPT_DEMAND_FROM_AI", "ANY" },
	{ "HUMAN_REFUSE_DEMAND_FROM_AI", "ANY" }, { "AI_ACCEPT_DEMAND", "ANY" },
	{ "AI_REFUSE_DEMAND", "ANY" }, { "FIRST_MEET_NEAR_INITIATOR_POSITIVE", "ANY" },
	{ "FIRST_MEET_NO_MANS_INFO_EXCHANGE", "ANY" }, { "FIRST_MEET_VISIT_RECIPIENT", "ANY" },
	{ "WARNING_TOO_MANY_TROOPS_NEAR_ME", "ANY" }, { "WARNING_TOO_MANY_TROOPS_NEAR_ME_HUMAN_RESPONSE_POSITIVE", "ANY" },
	{ "WARNING_TOO_MANY_TROOPS_NEAR_ME_AI_RESPONSE_POSITIVE", "ANY" }, { "WARNING_TOO_MANY_TROOPS_NEAR_ME_AI_RESPONSE_NEGATIVE", "ANY" },
	{ "WARNING_DONT_SETTLE_NEAR_ME_AI", "ANY" }, { "WARNING_DONT_SETTLE_NEAR_ME_HUMAN_RESPONSE_POSITIVE", "ANY" },
	{ "WARNING_DONT_SETTLE_NEAR_ME_HUMAN_RESPONSE_NEGATIVE", "ANY" }, { "WARNING_DONT_SETTLE_NEAR_ME_AI_RESPONSE_POSITIVE", "ANY" },
	{ "WARNING_DONT_SETTLE_NEAR_ME_AI_RESPONSE_NEGATIVE", "ANY" }, { "WARNING_STOP_SPYING_ON_ME_AI_RESPONSE_POSITIVE", "ANY" },
	{ "WARNING_STOP_SPYING_ON_ME_AI_RESPONSE_NEGATIVE", "ANY" }, { "WARNING_STOP_SPYING_ON_ME_HUMAN_RESPONSE_POSITIVE", "ANY" },
	{ "WARNING_STOP_SPYING_ON_ME_HUMAN_RESPONSE_NEGATIVE", "ANY" }, { "WARNING_STOP_DIGGING_UP_ARTIFACTS_AI_RESPONSE_POSITIVE", "ANY" },
	{ "WARNING_STOP_DIGGING_UP_ARTIFACTS_AI_RESPONSE_NEGATIVE", "ANY" }, { "WARNING_STOP_DIGGING_UP_ARTIFACTS_HUMAN_RESPONSE_POSITIVE", "ANY" },
	{ "WARNING_STOP_DIGGING_UP_ARTIFACTS_HUMAN_RESPONSE_NEGATIVE", "ANY" }, { "WARNING_STOP_CONVERTING_MY_CITIES_AI_RESPONSE_POSITIVE", "ANY" },
	{ "WARNING_STOP_CONVERTING_MY_CITIES_AI_RESPONSE_NEGATIVE", "ANY" }, { "WARNING_STOP_CONVERTING_MY_CITIES_HUMAN_RESPONSE_POSITIVE", "ANY" },
	{ "WARNING_STOP_CONVERTING_MY_CITIES_HUMAN_RESPONSE_NEGATIVE", "ANY" },
}
local function DiploKey(stmt, leader, sel) return "LOC_DIPLO_" .. stmt .. "_" .. leader .. "_" .. sel end
-- FROM_AI   = 祀（AI）向玩家宣战时祀说的话
-- FROM_HUMAN = 玩家向祀宣战时祀的反应
local EXPECT = {
	zh = { ai = "全力施为吧，管理员。战胜我，证明自己有向前走的资格。", human = "呆货。" },
	en = { ai = nil, human = nil },
}

local function DiploChecks()
	local tag = S(function() local l = Locale.GetCurrentLanguage(); return l and (l.Type or tostring(l)) end, "读不到")
	-- 先看引擎报的语言；读不到时才用金币名称里有没有汉字来猜（某些 mod 会把它改成纯图标）
	local lang = (tostring(tag):find("^zh") and "zh") or (HasCJK(Locale.Lookup("LOC_YIELD_GOLD_NAME")) and "zh" or "en")
	log("INFO 当前语言判定 " .. lang .. "（Locale.GetCurrentLanguage=" .. tostring(tag) .. "）")

	local bad, texts, notCJK = {}, {}, {}
	for _, d in ipairs(DIPLO) do
		local k = DiploKey(d[1], LEADER, d[2])
		local s = Locale.Lookup(k)
		texts[d[1]] = s
		local why = (s == k) and "无译文" or BadText(s)
		if why then bad[#bad + 1] = k .. "(" .. why .. ")" end
		if lang == "zh" and s ~= k and not HasCJK(s) then notCJK[#notCJK + 1] = d[1] end
		log("DIPLO " .. d[1] .. " | " .. tostring(s))
	end
	check("当前语言下 " .. #DIPLO .. " 个外交文本 key 都有译文且格式正常", #bad == 0, table.concat(bad, "; "))
	if lang == "zh" then check("中文环境下外交文本都是中文（没被英文文件覆盖）", #notCJK == 0, table.concat(notCJK, ",")) end

	local ai, hu = Trim(texts.DECLARE_WAR_FROM_AI), Trim(texts.DECLARE_WAR_FROM_HUMAN)
	check("宣战 FROM_AI 与 FROM_HUMAN 文本不同", ai ~= hu, ai .. " / " .. hu)
	local e = EXPECT[lang] or {}
	if e.ai then check("DECLARE_WAR_FROM_AI（祀向你宣战）=「" .. e.ai .. "」", ai == e.ai, ai)
	else skip("DECLARE_WAR_FROM_AI 精确比对", "未填 " .. lang .. " 期望原文") end
	if e.human then check("DECLARE_WAR_FROM_HUMAN（你向祀宣战）=「" .. e.human .. "」", hu == e.human, hu)
	else skip("DECLARE_WAR_FROM_HUMAN 精确比对", "未填 " .. lang .. " 期望原文") end
	if lang == "zh" then
		check("宣战两条没写反（呆货 不在 FROM_AI，管理员 不在 FROM_HUMAN）",
			not ai:find("呆货", 1, true) and not hu:find("管理员", 1, true), "AI=" .. ai .. " / HUMAN=" .. hu)
	else
		check("宣战两条没写反（结构判断：FROM_HUMAN 是短句）", #hu < #ai, "AI " .. #ai .. " 字节 / HUMAN " .. #hu .. " 字节")
	end

	local bases, why = Rows("Leaders", function(r) return r.InheritFrom == "LEADER_DEFAULT" and r.LeaderType ~= LEADER end)
	if not bases or #bases == 0 then skip("外交 key 命名模式对照", why or "没有原版领袖"); return end
	for _, d in ipairs(DIPLO) do
		local n, sample = 0, nil
		for _, b in ipairs(bases) do
			local k = DiploKey(d[1], b.LeaderType, d[2])
			if Locale.Lookup(k) ~= k then n = n + 1; sample = sample or k end
		end
		-- 原版通用键可把领袖位置写成 LEADER_ANY 或 ANY。
		local generic = DiploKey(d[1], "LEADER_ANY", d[2])
		if Locale.Lookup(generic) == generic then generic = DiploKey(d[1], "ANY", d[2]) end
		if n == 0 and Locale.Lookup(generic) ~= generic then
			log("INFO 命名模式 " .. d[1] .. "/" .. d[2] .. " 原版领袖没有单独写，但有通用版 " .. generic .. "，祀的专属 key 应可生效")
		elseif n == 0 then warn("命名模式 LOC_DIPLO_" .. d[1] .. "_<领袖>_" .. d[2], "没有任何原版领袖用这个格式，也没有通用版，引擎可能不读，需进外交界面实测")
		else log("INFO 命名模式 " .. d[1] .. "/" .. d[2] .. " 有 " .. n .. " 位原版领袖使用，如 " .. sample) end
	end
end

-- 2. 宣战倾向 SQL ------------------------------------------------------------
local function AIWarChecks()
	local types, why = Rows("AiListTypes", function(r) return r.ListType == WAR_LIST end)
	if types == nil then skip("AI 名单表可读", why .. "（需实测）"); return end
	check("AiListTypes 有 " .. WAR_LIST, #types == 1, #types .. " 行")

	local lists = Rows("AiLists", function(r) return r.ListType == WAR_LIST end) or {}
	local l = lists[1]
	check("AiLists: " .. WAR_LIST .. " -> " .. TRAIT_LEADER .. " / DiplomaticActions",
		#lists == 1 and l.LeaderType == TRAIT_LEADER and l.System == "DiplomaticActions",
		l and (tostring(l.LeaderType) .. " / " .. tostring(l.System) .. "，共 " .. #lists .. " 行") or "无行")

	local lt = Rows("LeaderTraits", function(r) return r.LeaderType == LEADER and r.TraitType == TRAIT_LEADER end)
	if lt then check("LeaderTraits: " .. LEADER .. " 拥有 " .. TRAIT_LEADER .. "（否则名单挂不到祀身上）", #lt == 1, #lt .. " 行")
	else skip("LeaderTraits 绑定", "读不到 LeaderTraits") end

	local items, why2 = Rows("AiFavoredItems", function(r) return r.ListType == WAR_LIST end)
	if items == nil then skip("AiFavoredItems", why2 .. "（需实测）"); return end
	local got = {}
	for _, r in ipairs(items) do got[r.Item] = r end
	local hasDA = Rows("DiplomaticActions", function() return false end) ~= nil
	for _, it in ipairs(WAR_ITEMS) do
		local r = got[it]
		check("AiFavoredItems " .. it .. " Favored=0 Value=0",
			r ~= nil and not Truthy(r.Favored) and Num(r.Value) == 0,
			r and ("Favored=" .. tostring(r.Favored) .. " Value=" .. tostring(r.Value)) or "无行")
		if hasDA then check("Item 是真实存在的外交行动 " .. it, Row("DiplomaticActions", it) ~= nil)
		else skip("Item 存在性 " .. it, "读不到 DiplomaticActions 表") end
	end
	check(WAR_LIST .. " 没有多余条目", #items == #WAR_ITEMS, #items .. " 行")

	local others = Rows("AiLists", function(r) return r.LeaderType == TRAIT_LEADER and r.ListType ~= WAR_LIST end) or {}
	local t = {}
	for _, r in ipairs(others) do t[#t + 1] = tostring(r.ListType) .. "/" .. tostring(r.System) end
	log("INFO 祀特性上的其它 AI 名单: " .. (#t > 0 and table.concat(t, ", ") or "无"))
end

-- 2b. 生产偏好 SQL（2026-12-03）------------------------------------------------
local function AIUnitChecks()
	local types, why = Rows("AiListTypes", function(r) return r.ListType == UNIT_LIST end)
	if types == nil then skip("AI 名单表可读", why .. "（需实测）"); return end
	check("AiListTypes 有 " .. UNIT_LIST, #types == 1, #types .. " 行")

	local lists = Rows("AiLists", function(r) return r.ListType == UNIT_LIST end) or {}
	local l = lists[1]
	check("AiLists: " .. UNIT_LIST .. " -> " .. TRAIT_LEADER .. " / Units",
		#lists == 1 and l.LeaderType == TRAIT_LEADER and l.System == "Units",
		l and (tostring(l.LeaderType) .. " / " .. tostring(l.System) .. "，共 " .. #lists .. " 行") or "无行")

	local items, why2 = Rows("AiFavoredItems", function(r) return r.ListType == UNIT_LIST end)
	if items == nil then skip("AiFavoredItems", why2 .. "（需实测）"); return end
	local r = items[1]
	check("AiFavoredItems " .. MOLIANG .. " Favored=1 Value=" .. UNIT_VALUE,
		#items == 1 and r.Item == MOLIANG and Truthy(r.Favored) and Num(r.Value) == UNIT_VALUE,
		r and (tostring(r.Item) .. " Favored=" .. tostring(r.Favored) .. " Value=" .. tostring(r.Value) .. "，共 " .. #items .. " 行") or "无行")
	check("Item 是真实存在的单位 " .. MOLIANG, Row("Units", MOLIANG) ~= nil)
end

-- 3. 议程 --------------------------------------------------------------------
local function AgendaChecks()
	local a = Row("Agendas", AGENDA)
	if not check("Agendas 有 " .. AGENDA, a ~= nil) then return end
	local okN = Translated(a.Name); local okD = Translated(a.Description)
	check("议程名称/描述有译文", okN and okD, tostring(a.Name) .. " / " .. tostring(a.Description))

	local ha = Rows("HistoricalAgendas", function(r) return r.LeaderType == LEADER end)
	if ha then
		local names = {}
		for _, r in ipairs(ha) do names[#names + 1] = r.AgendaType end
		check("HistoricalAgendas: " .. LEADER .. " -> " .. AGENDA .. "（唯一）", #ha == 1 and ha[1].AgendaType == AGENDA, table.concat(names, ","))
	else skip("HistoricalAgendas", "读不到表") end

	local at = Rows("AgendaTraits", function(r) return r.AgendaType == AGENDA end)
	if at then
		local hit = false
		for _, r in ipairs(at) do if r.TraitType == AGENDA_TRAIT then hit = true end end
		check("AgendaTraits: " .. AGENDA .. " -> " .. AGENDA_TRAIT, hit, #at .. " 行")
	else skip("AgendaTraits", "读不到表") end

	check("Traits 有 " .. AGENDA_TRAIT, Row("Traits", AGENDA_TRAIT) ~= nil)
	local tm = Rows("TraitModifiers", function(r) return r.TraitType == AGENDA_TRAIT end) or {}
	local missing, noText, descriptions = {}, {}, {}
	local arguments = Rows("ModifierArguments", function(row) return row.Name == "SimpleModifierDescription" end) or {}
	for _, row in ipairs(arguments) do descriptions[row.ModifierId] = row.Value end
	for _, r in ipairs(tm) do
		if Row("Modifiers", r.ModifierId) == nil then missing[#missing + 1] = r.ModifierId end
		local key = descriptions[r.ModifierId]
		if not key or not Translated(key) then noText[#noText + 1] = r.ModifierId end
	end
	check("议程特性挂了修正器且都存在", #tm > 0 and #missing == 0, #tm .. " 个，缺 [" .. table.concat(missing, ",") .. "]")
	check("议程修正器的外交提示均有译文", #tm > 0 and #noText == 0, table.concat(noText, ","))
end

-- 4. 领袖登场 ----------------------------------------------------------------
local siAI = nil
local function LeaderChecks()
	local l = Row("Leaders", LEADER)
	if not check("Leaders 有 " .. LEADER, l ~= nil) then return end
	check(LEADER .. " 继承 LEADER_DEFAULT（AI 可用的普通领袖）", l.InheritFrom == "LEADER_DEFAULT", l.InheritFrom)
	local cl = Rows("CivilizationLeaders", function(r) return r.LeaderType == LEADER end) or {}
	check("CivilizationLeaders: " .. CIV .. " / " .. LEADER, #cl == 1 and cl[1].CivilizationType == CIV, #cl .. " 行")
	local c = Row("Civilizations", CIV)
	check(CIV .. " 是完整文明", c ~= nil and c.StartingCivilizationLevelType == "CIVILIZATION_LEVEL_FULL_CIV", c and c.StartingCivilizationLevelType)

	local found, human = nil, nil
	for _, pid in ipairs(S(function() return PlayerManager.GetAliveMajorIDs() end, {})) do
		local cfg = PlayerConfigurations[pid]
		if cfg and cfg:GetLeaderTypeName() == LEADER then found = pid; human = S(function() return Players[pid]:IsHuman() end, false) end
	end
	if found == nil then skip("本局 AI 祀", "本局没有祀，宣战观察不启用"); return end
	if human then skip("本局 AI 祀", "本局祀是玩家，AI 组不适用"); return end
	siAI = found
	check("本局祀作为 AI 存活", true, "玩家 " .. found .. " 文明 " .. tostring(PlayerConfigurations[found]:GetCivilizationTypeName()))
	local ok, agendas = pcall(function() return Players[found]:GetAgendaTypes() end)
	if ok and type(agendas) == "table" then
		local names, hit = {}, false
		for _, t in ipairs(agendas) do
			local r = GameInfo.Agendas[t]; names[#names + 1] = r and r.AgendaType or tostring(t)
			if r and r.AgendaType == AGENDA then hit = true end
		end
		check("AI 祀运行时带着 " .. AGENDA, hit, table.concat(names, ","))
	else
		skip("AI 祀运行时议程", "GetAgendaTypes 不可用（需实测）")
	end
end

-- 5. 宣战观察 ----------------------------------------------------------------
local warCount = 0
local function OnDeclareWar(a, b)
	if siAI == nil or (a ~= siAI and b ~= siAI) then return end
	log("INFO DiplomacyDeclareWar 原始参数 " .. tostring(a) .. ", " .. tostring(b))
	if a ~= siAI then return end
	warCount = warCount + 1
	local prev = cur; cur = "AI·宣战观察"
	warn("AI 祀主动宣战 第 " .. warCount .. " 次", "对象 " .. tostring(b) .. "，回合 " .. Game.GetCurrentGameTurn())
	cur = prev
end
local function WarSnapshot()
	if siAI == nil then return end
	local at = {}
	for _, pid in ipairs(S(function() return PlayerManager.GetAliveMajorIDs() end, {})) do
		if pid ~= siAI and S(function() return Players[siAI]:GetDiplomacy():IsAtWarWith(pid) end, false) then at[#at + 1] = pid end
	end
	log("INFO 回合 " .. Game.GetCurrentGameTurn() .. " AI 祀交战对象: " .. (#at > 0 and table.concat(at, ",") or "无") .. "，累计主动宣战 " .. warCount)
end

-- 6. 行动观察 ----------------------------------------------------------------
-- 计数来自 Hongshan_Gameplay.lua 写在 AI 玩家上的属性：HSA_AI_RUSH_CHARGES（AIRush）、
-- HSA_AI_SIGNOFFS_FINISH / HSA_AI_SIGNOFFS_IDLE / HSA_AI_IDLE_TURNS（AI 落款）
local settleChecked = false
local function ActionSnapshot()
	local p = Players[siAI]
	local t = Game.GetCurrentGameTurn()
	if p == nil or not S(function() return p:IsAlive() end, false) then skip("AI 祀行动", "AI 祀已不在场"); return end
	local cities = Num(S(function() return p:GetCities():GetCount() end))
	if not settleChecked and t >= 10 then
		settleChecked = true
		check("AI 祀第 10 回合前已建城", cities > 0, "回合 " .. t .. " 城市 " .. cities)
	end
	local ut = GameInfo.Units["UNIT_HONGSHAN_MOLIANG"]
	local charges, ready, trained = {}, 0, 0
	if ut then
		for _, u in p:GetUnits():Members() do
			if S(function() return u:GetUnitType() end) == ut.Index then
				local count = Num(u:GetProperty("HSA_CHARGES"))
				charges[#charges + 1] = count
				-- 开局送的、自然奇观送的、写意生成的、点睛重生的都带 HSA_FREE；没带的是 AI 自己训练或购买的
				if u:GetProperty("HSA_FREE") ~= 1 then trained = trained + 1 end
				if count > 0 and u:GetProperty("HSA_SIGNOFF_USED") ~= 1 then
					local owner = S(function() return Map.GetPlot(u:GetX(), u:GetY()):GetOwner() end)
					if owner == siAI then ready = ready + 1 end
				end
			end
		end
	end
	local function P(k) return Num(S(function() return p:GetProperty(k) end)) end
	log("INFO 回合 " .. t .. " AI 祀城市 " .. cities .. "，墨魉 " .. #charges .. " 个（自己训练 " .. trained .. " 个；次数 " .. (#charges > 0 and table.concat(charges, ",") or "-")
		.. "，境内可落款 " .. ready .. " 个"
		.. "），累计加速 " .. P("HSA_AI_RUSH_CHARGES") .. " 次，完工落款 " .. P("HSA_AI_SIGNOFFS_FINISH") .. " 次，闲置落款 "
		.. P("HSA_AI_SIGNOFFS_IDLE") .. " 次，连续闲置 " .. P("HSA_AI_IDLE_TURNS") .. " 回合")
end

-- 7. 生产观察（ai-6，2026-12-03）------------------------------------------------
-- 第 150–160 回合 AI 祀一个墨魉都没造。这里记下它训练或购买的每个单位，以及各城当时在造什么，
-- 用来分辨是这段时间根本不造单位，还是造了别的单位。
local madeUnits, madeOrder = {}, {}
local function CountUnitMade(pid, unitRef, how)
	if siAI == nil or pid ~= siAI then return end
	local row = S(function() return GameInfo.Units[unitRef] end)
	local name = row and row.UnitType or tostring(unitRef)
	if madeUnits[name] == nil then madeOrder[#madeOrder + 1] = name end
	madeUnits[name] = (madeUnits[name] or 0) + 1
	log("INFO 回合 " .. Game.GetCurrentGameTurn() .. " AI 祀" .. how .. " " .. name)
end
local function OnProductionCompleted(pid, cityID, orderType, objType, canceled)
	if orderType == 0 and canceled ~= true then CountUnitMade(pid, objType, "训练了") end
end
local function OnPurchase(pid, cityID, x, y, purchaseType, objType)
	if EventSubTypes ~= nil and purchaseType ~= EventSubTypes.UNIT then return end
	CountUnitMade(pid, objType, "购买了")
end
local function ProductionSnapshot()
	local made, building = {}, {}
	for _, n in ipairs(madeOrder) do made[#made + 1] = n .. "×" .. madeUnits[n] end
	for _, c in Players[siAI]:GetCities():Members() do
		building[#building + 1] = tostring(S(function() return c:GetBuildQueue():CurrentlyBuilding() end, "?"))
	end
	log("INFO 回合 " .. Game.GetCurrentGameTurn() .. " AI 祀上次汇总以来训练/购买的单位: "
		.. (#made > 0 and table.concat(made, ", ") or "无") .. "；各城在造: " .. (#building > 0 and table.concat(building, ", ") or "无"))
	madeUnits, madeOrder = {}, {}
end

-- 挂载 ----------------------------------------------------------------------
local ran = false
local function RunAll()
	if ran then return end
	ran = true
	RunGroup("AI·外交文本", DiploChecks)
	RunGroup("AI·宣战倾向", AIWarChecks)
	RunGroup("AI·生产偏好", AIUnitChecks)
	RunGroup("AI·议程", AgendaChecks)
	RunGroup("AI·领袖登场", LeaderChecks)
	if siAI then
		if Events.DiplomacyDeclareWar then Events.DiplomacyDeclareWar.Add(OnDeclareWar); G("AI·宣战观察").state = "观察中"
		else cur = "AI·宣战观察"; skip("宣战观察", "没有 Events.DiplomacyDeclareWar（需实测）"); cur = "未分组" end
		if Events.CityProductionCompleted then Events.CityProductionCompleted.Add(OnProductionCompleted) end
		if Events.CityMadePurchase then Events.CityMadePurchase.Add(OnPurchase) end
	end
	Status("载入")
end
if Events.LoadScreenClose then Events.LoadScreenClose.Add(RunAll) else RunAll() end
if Events.LocalPlayerTurnBegin then
	Events.LocalPlayerTurnBegin.Add(function()
		local t = Game.GetCurrentGameTurn()
		if siAI and t % 10 == 0 then
			WarSnapshot(); RunGroup("AI·行动观察", ActionSnapshot); RunGroup("AI·行动观察", ProductionSnapshot); Status("回合 " .. t)
		end
	end)
end
log("loaded " .. VERSION)
