-- 宏山科学院 自检 · 界面端（仅测试用）  selftest-7
-- 输出以 "HSATEST: [UI]" 开头写入 Lua.log。
--   文本格式      mod 文本里的所有键套示例参数，查未翻译、未替换参数、nil、nan/inf、长小数
--   收益排版      调 mod 自己的奇观/缘缘庄提示函数，查格式，并按公式核对奇观每项总量
--   单位属性      A/B 的最大移动力、射程
--   奇观进度抵扣  抵扣已计入建造进度（必要条件）
--   墨魉造价      用金币实买一个：造价应 +60×速度；脚本创建（与赠送同法）的不涨价
--   专业区域惩罚  专业区域实际进度 ≈ 城市产能 20%，缘缘庄不受影响
--   攻击机制      刷蛮族长枪兵当靶子，真实发起远程/近战攻击并量移动力
--   点睛重生      第 N 回合刷点睛墨魉，第 N+1 回合在它旁边刷强敌、近战送死，核对原地重生（跨两回合）
--   加速与施工中落款、已完工落款  走与单位面板完全相同的 EXECUTE_SCRIPT 请求
-- 与游戏端 Scripts/HSA_SelfTest.lua 通过首都市中心地块属性交接（HSAT_ACK / HSAT_RESULT 等）。

local VERSION = "selftest-7"
-- 引擎的 print 会把消息当 printf 格式串：「1% x 3」里的「% x」被吃成十六进制乱码，「70% =」丢掉「% 」。所以 % 先写成 %%。
local function log(s) print((("HSATEST: [UI] " .. tostring(s)):gsub("%%", "%%%%"))) end
local function S(fn, fb) local ok, r = pcall(fn); if ok and r ~= nil then return r end; return fb end
local function Num(v) return tonumber(v) or 0 end
local includeOK, includeErr = pcall(include, "HSAWonderYields")

-- 2026-12-02 按 Hongshan_Text.xml 与 HSAWonderHover_Text.xml 的全部 Tag 重新生成（去掉已废弃的 FIRST_GREETING 键）
local KEYS = {"LOC_ABILITY_HONGSHAN_MOLIANG_ERA_1_DESCRIPTION","LOC_ABILITY_HONGSHAN_MOLIANG_ERA_2_DESCRIPTION","LOC_ABILITY_HONGSHAN_MOLIANG_ERA_3_DESCRIPTION","LOC_ABILITY_HONGSHAN_MOLIANG_ERA_4_DESCRIPTION","LOC_ABILITY_HONGSHAN_MOLIANG_ERA_5_DESCRIPTION","LOC_ABILITY_HONGSHAN_MOLIANG_ERA_6_DESCRIPTION","LOC_ABILITY_HONGSHAN_MOLIANG_ERA_7_DESCRIPTION","LOC_ABILITY_HONGSHAN_MOLIANG_ERA_8_DESCRIPTION","LOC_ABILITY_HONGSHAN_MOLIANG_ERA_9_DESCRIPTION","LOC_ABILITY_HONGSHAN_MOLIANG_ERA_NAME","LOC_ABILITY_HONGSHAN_MOLIANG_SIGNOFF_DESCRIPTION","LOC_ABILITY_HONGSHAN_MOLIANG_TERRAIN_DESCRIPTION","LOC_ABILITY_HONGSHAN_MOLIANG_TERRAIN_NAME","LOC_ABILITY_HONGSHAN_MOLIANG_WONDER_DESCRIPTION","LOC_AGENDA_HONGSHAN_CHILDLIKE_DESCRIPTION","LOC_AGENDA_HONGSHAN_CHILDLIKE_NAME","LOC_CITY_NAME_HONGSHAN_ACADEMY_1","LOC_CITY_NAME_HONGSHAN_ACADEMY_10","LOC_CITY_NAME_HONGSHAN_ACADEMY_11","LOC_CITY_NAME_HONGSHAN_ACADEMY_12","LOC_CITY_NAME_HONGSHAN_ACADEMY_13","LOC_CITY_NAME_HONGSHAN_ACADEMY_14","LOC_CITY_NAME_HONGSHAN_ACADEMY_15","LOC_CITY_NAME_HONGSHAN_ACADEMY_16","LOC_CITY_NAME_HONGSHAN_ACADEMY_17","LOC_CITY_NAME_HONGSHAN_ACADEMY_18","LOC_CITY_NAME_HONGSHAN_ACADEMY_19","LOC_CITY_NAME_HONGSHAN_ACADEMY_2","LOC_CITY_NAME_HONGSHAN_ACADEMY_20","LOC_CITY_NAME_HONGSHAN_ACADEMY_21","LOC_CITY_NAME_HONGSHAN_ACADEMY_3","LOC_CITY_NAME_HONGSHAN_ACADEMY_4","LOC_CITY_NAME_HONGSHAN_ACADEMY_5","LOC_CITY_NAME_HONGSHAN_ACADEMY_6","LOC_CITY_NAME_HONGSHAN_ACADEMY_7","LOC_CITY_NAME_HONGSHAN_ACADEMY_8","LOC_CITY_NAME_HONGSHAN_ACADEMY_9","LOC_CIVILIZATION_HONGSHAN_ACADEMY_ADJECTIVE","LOC_CIVILIZATION_HONGSHAN_ACADEMY_DESCRIPTION","LOC_CIVILIZATION_HONGSHAN_ACADEMY_NAME","LOC_CIVINFO_HONGSHAN_ACADEMY_CAPITAL","LOC_CIVINFO_HONGSHAN_ACADEMY_LOCATION","LOC_DIPLO_ACCEPT_DECLARE_FRIEND_FROM_AI_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_ACCEPT_DECLARE_FRIEND_FROM_HUMAN_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_ACCEPT_DELEGATION_FROM_AI_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_ACCEPT_DELEGATION_FROM_HUMAN_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_ACCEPT_EMBASSY_FROM_AI_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_ACCEPT_EMBASSY_FROM_HUMAN_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_ACCEPT_MAKE_ALLIANCE_FROM_AI_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_ACCEPT_MAKE_ALLIANCE_FROM_HUMAN_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_ACCEPT_MAKE_DEAL_FROM_AI_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_ACCEPT_MAKE_PEACE_FROM_AI_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_ACCEPT_OPEN_BORDERS_FROM_AI_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_ACCEPT_OPEN_BORDERS_FROM_HUMAN_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_AI_ACCEPT_DEMAND_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_AI_REFUSE_DEMAND_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_DECLARE_FRIEND_FROM_AI_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_DECLARE_WAR_FROM_AI_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_DECLARE_WAR_FROM_HUMAN_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_DEFEAT_FROM_AI_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_DEFEAT_FROM_HUMAN_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_DELEGATION_FROM_AI_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_DENOUNCE_FROM_AI_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_DENOUNCE_FROM_HUMAN_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_EMBASSY_FROM_AI_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_FIRST_MEET_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_FIRST_MEET_NEAR_INITIATOR_POSITIVE_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_FIRST_MEET_NO_MANS_INFO_EXCHANGE_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_FIRST_MEET_VISIT_RECIPIENT_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_GREETING_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_HUMAN_ACCEPT_DEMAND_FROM_AI_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_HUMAN_REFUSE_DEMAND_FROM_AI_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_KUDO_EXIT_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_KUDO_LEADER_HONGSHAN_SI_REASON_ANY","LOC_DIPLO_MAKE_ALLIANCE_FROM_AI_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_MAKE_DEAL_AI_ACCEPT_DEAL_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_MAKE_DEAL_AI_ADJUST_DEAL_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_MAKE_DEAL_AI_REFUSE_DEAL_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_MAKE_PEACE_AI_ACCEPT_DEAL_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_MAKE_PEACE_AI_REFUSE_DEAL_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_MAKE_PEACE_FROM_AI_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_MODIFIER_HSA_CHILDLIKE_HIGH_CULTURE","LOC_DIPLO_MODIFIER_HSA_CHILDLIKE_HIGH_TOURISM","LOC_DIPLO_MODIFIER_HSA_CHILDLIKE_LOW_CULTURE","LOC_DIPLO_MODIFIER_HSA_CHILDLIKE_LOW_TOURISM","LOC_DIPLO_MODIFIER_HSA_CHILDLIKE_WONDER","LOC_DIPLO_OPEN_BORDERS_FROM_AI_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_REJECT_DECLARE_FRIEND_FROM_AI_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_REJECT_DECLARE_FRIEND_FROM_HUMAN_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_REJECT_DELEGATION_FROM_AI_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_REJECT_DELEGATION_FROM_HUMAN_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_REJECT_EMBASSY_FROM_AI_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_REJECT_EMBASSY_FROM_HUMAN_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_REJECT_MAKE_ALLIANCE_FROM_AI_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_REJECT_MAKE_DEAL_FROM_AI_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_REJECT_MAKE_PEACE_FROM_AI_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_REJECT_OPEN_BORDERS_FROM_AI_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_REJECT_OPEN_BORDERS_FROM_HUMAN_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_WARNING_DONT_SETTLE_NEAR_ME_AI_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_WARNING_DONT_SETTLE_NEAR_ME_AI_RESPONSE_NEGATIVE_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_WARNING_DONT_SETTLE_NEAR_ME_AI_RESPONSE_POSITIVE_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_WARNING_DONT_SETTLE_NEAR_ME_HUMAN_RESPONSE_NEGATIVE_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_WARNING_DONT_SETTLE_NEAR_ME_HUMAN_RESPONSE_POSITIVE_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_WARNING_EXIT_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_WARNING_LEADER_HONGSHAN_SI_REASON_ANY","LOC_DIPLO_WARNING_STOP_CONVERTING_MY_CITIES_AI_RESPONSE_NEGATIVE_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_WARNING_STOP_CONVERTING_MY_CITIES_AI_RESPONSE_POSITIVE_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_WARNING_STOP_CONVERTING_MY_CITIES_HUMAN_RESPONSE_NEGATIVE_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_WARNING_STOP_CONVERTING_MY_CITIES_HUMAN_RESPONSE_POSITIVE_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_WARNING_STOP_DIGGING_UP_ARTIFACTS_AI_RESPONSE_NEGATIVE_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_WARNING_STOP_DIGGING_UP_ARTIFACTS_AI_RESPONSE_POSITIVE_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_WARNING_STOP_DIGGING_UP_ARTIFACTS_HUMAN_RESPONSE_NEGATIVE_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_WARNING_STOP_DIGGING_UP_ARTIFACTS_HUMAN_RESPONSE_POSITIVE_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_WARNING_STOP_SPYING_ON_ME_AI_RESPONSE_NEGATIVE_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_WARNING_STOP_SPYING_ON_ME_AI_RESPONSE_POSITIVE_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_WARNING_STOP_SPYING_ON_ME_HUMAN_RESPONSE_NEGATIVE_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_WARNING_STOP_SPYING_ON_ME_HUMAN_RESPONSE_POSITIVE_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_WARNING_TOO_MANY_TROOPS_NEAR_ME_AI_RESPONSE_NEGATIVE_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_WARNING_TOO_MANY_TROOPS_NEAR_ME_AI_RESPONSE_POSITIVE_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_WARNING_TOO_MANY_TROOPS_NEAR_ME_HUMAN_RESPONSE_POSITIVE_LEADER_HONGSHAN_SI_ANY","LOC_DIPLO_WARNING_TOO_MANY_TROOPS_NEAR_ME_LEADER_HONGSHAN_SI_ANY","LOC_DISTRICT_HONGSHAN_YUANYUAN_DESCRIPTION","LOC_DISTRICT_HONGSHAN_YUANYUAN_NAME","LOC_HONGSHAN_MOLIANG_ERA_1_PREVIEW","LOC_HONGSHAN_MOLIANG_ERA_2_PREVIEW","LOC_HONGSHAN_MOLIANG_ERA_3_PREVIEW","LOC_HONGSHAN_MOLIANG_ERA_4_PREVIEW","LOC_HONGSHAN_MOLIANG_ERA_5_PREVIEW","LOC_HONGSHAN_MOLIANG_ERA_6_PREVIEW","LOC_HONGSHAN_MOLIANG_ERA_7_PREVIEW","LOC_HONGSHAN_MOLIANG_ERA_8_PREVIEW","LOC_HONGSHAN_MOLIANG_ERA_9_PREVIEW","LOC_HONGSHAN_MOLIANG_GROWTH_1_PREVIEW","LOC_HONGSHAN_MOLIANG_GROWTH_2_PREVIEW","LOC_HONGSHAN_MOLIANG_GROWTH_3_PREVIEW","LOC_HONGSHAN_MOLIANG_GROWTH_4_PREVIEW","LOC_HONGSHAN_MOLIANG_GROWTH_5_PREVIEW","LOC_HONGSHAN_MOLIANG_GROWTH_6_PREVIEW","LOC_HONGSHAN_MOLIANG_GROWTH_7_PREVIEW","LOC_HONGSHAN_MOLIANG_GROWTH_8_PREVIEW","LOC_HSA_EFFECTIVE_WONDER_COST","LOC_HSA_FINISHED_ODDS","LOC_HSA_FLOAT_RUSH","LOC_HSA_GG_SOURCE","LOC_HSA_HOUSE_FROM_APPEAL","LOC_HSA_HOUSE_FROM_MOUNTAINS","LOC_HSA_HOUSE_FROM_RIVER","LOC_HSA_HOUSE_FROM_WONDERS","LOC_HSA_HOVER_BASE","LOC_HSA_HOVER_NO_RETAINED","LOC_HSA_HOVER_NO_YIELDS","LOC_HSA_HOVER_PLANNED_TITLE","LOC_HSA_HOVER_PLANNED_TOTAL","LOC_HSA_HOVER_POINTS","LOC_HSA_HOVER_RETAINED","LOC_HSA_HOVER_SI","LOC_HSA_HOVER_SIGNOFF","LOC_HSA_HOVER_TITLE","LOC_HSA_HOVER_TOTAL","LOC_HSA_HOVER_WONDER_TITLE","LOC_HSA_HOVER_YIELDS","LOC_HSA_NW_ADJACENCY_YIELD_CULTURE","LOC_HSA_NW_ADJACENCY_YIELD_FAITH","LOC_HSA_NW_ADJACENCY_YIELD_FOOD","LOC_HSA_NW_ADJACENCY_YIELD_GOLD","LOC_HSA_NW_ADJACENCY_YIELD_PRODUCTION","LOC_HSA_NW_ADJACENCY_YIELD_SCIENCE","LOC_HSA_NW_COMBAT_DESCRIPTION","LOC_HSA_NW_COMBAT_NAME","LOC_HSA_PROMO_DICHEN_AURA_PREVIEW","LOC_HSA_PROMO_QIBI_PREVIEW","LOC_HSA_PROMO_ZIZAI_PREVIEW","LOC_HSA_RETAINED_SITE_YIELDS","LOC_HSA_SIGNOFF_BUILD","LOC_HSA_SIGNOFF_CHARGE_PREVIEW","LOC_HSA_SIGNOFF_CONSUME","LOC_HSA_SIGNOFF_FINISH","LOC_HSA_SIGNOFF_LEDGER","LOC_HSA_SIGNOFF_LEDGER_EMPTY","LOC_HSA_SIGNOFF_NAME","LOC_HSA_SIGNOFF_PAID","LOC_HSA_SIGNOFF_PART_YIELD","LOC_HSA_SIGNOFF_PREVIEW_ODDS","LOC_HSA_SIGNOFF_PREVIEW_REFUND","LOC_HSA_SIGNOFF_RANDOM_RESULT","LOC_HSA_SIGNOFF_RESULT","LOC_HSA_SIGNOFF_SITE","LOC_HSA_STAT_AMENITIES","LOC_HSA_STAT_HOUSING","LOC_HSA_STAT_TOURISM","LOC_HSA_UI_CHARGES","LOC_HSA_UI_NEED_YANMO_TT","LOC_HSA_UI_RUSH","LOC_HSA_UI_RUSH_NOT_HERE_TT","LOC_HSA_UI_RUSH_NO_CHARGES_TT","LOC_HSA_UI_RUSH_TT","LOC_HSA_UI_RUSH_WAIT_TT","LOC_HSA_UNIT_STAT_BUILD_CHARGES","LOC_HSA_WONDER_POINTS_TOTAL","LOC_HSA_WONDER_TOTAL","LOC_HSA_WONDER_TOTAL_NW_YIELD_CULTURE","LOC_HSA_WONDER_TOTAL_NW_YIELD_FAITH","LOC_HSA_WONDER_TOTAL_NW_YIELD_FOOD","LOC_HSA_WONDER_TOTAL_NW_YIELD_GOLD","LOC_HSA_WONDER_TOTAL_NW_YIELD_PRODUCTION","LOC_HSA_WONDER_TOTAL_NW_YIELD_SCIENCE","LOC_HSA_WONDER_TOTAL_WW_YIELD_CULTURE","LOC_HSA_WONDER_TOTAL_WW_YIELD_FAITH","LOC_HSA_WONDER_TOTAL_WW_YIELD_FOOD","LOC_HSA_WONDER_TOTAL_WW_YIELD_GOLD","LOC_HSA_WONDER_TOTAL_WW_YIELD_PRODUCTION","LOC_HSA_WONDER_TOTAL_WW_YIELD_SCIENCE","LOC_HSA_WW_ADJACENCY_YIELD_CULTURE","LOC_HSA_WW_ADJACENCY_YIELD_FAITH","LOC_HSA_WW_ADJACENCY_YIELD_FOOD","LOC_HSA_WW_ADJACENCY_YIELD_GOLD","LOC_HSA_WW_ADJACENCY_YIELD_PRODUCTION","LOC_HSA_WW_ADJACENCY_YIELD_SCIENCE","LOC_HSA_YYZ_PREVIEW_ADJ","LOC_HSA_YYZ_PREVIEW_BASE","LOC_HSA_YYZ_PREVIEW_BUILDING","LOC_HSA_YYZ_PREVIEW_PRODUCTION","LOC_HSA_YYZ_PREVIEW_TITLE","LOC_HSA_YYZ_PREVIEW_TOTAL","LOC_HSA_YYZ_SITE_TITLE","LOC_LEADER_HONGSHAN_SI_NAME","LOC_LOADING_INFO_LEADER_HONGSHAN_SI","LOC_PEDIA_CIVILIZATIONS_PAGE_CIVILIZATION_HONGSHAN_ACADEMY_CHAPTER_HISTORY_PARA_1","LOC_PEDIA_LEADERS_PAGE_LEADER_HONGSHAN_SI_CHAPTER_HISTORY_PARA_1","LOC_PROJECT_GRANT_RESOURCE_YUANSHI_HD_DESCRIPTION","LOC_PROJECT_GRANT_RESOURCE_YUANSHI_HD_NAME","LOC_PROJECT_GRANT_RESOURCE_YUANSHI_HD_SHORT_NAME","LOC_PROJECT_HONGSHAN_FIREWORKS_DESCRIPTION","LOC_PROJECT_HONGSHAN_FIREWORKS_NAME","LOC_PROJECT_HONGSHAN_FIREWORKS_SHORT_NAME","LOC_PROMOTION_CLASS_HSA_MOLIANG_NAME","LOC_PROMOTION_HSA_BAIMIAO_DESCRIPTION","LOC_PROMOTION_HSA_BAIMIAO_NAME","LOC_PROMOTION_HSA_DIANJING_DESCRIPTION","LOC_PROMOTION_HSA_DIANJING_NAME","LOC_PROMOTION_HSA_DICHEN_DESCRIPTION","LOC_PROMOTION_HSA_DICHEN_NAME","LOC_PROMOTION_HSA_QIBI_DESCRIPTION","LOC_PROMOTION_HSA_QIBI_NAME","LOC_PROMOTION_HSA_XIAOYAO_DESCRIPTION","LOC_PROMOTION_HSA_XIAOYAO_NAME","LOC_PROMOTION_HSA_YANMO_DESCRIPTION","LOC_PROMOTION_HSA_YANMO_NAME","LOC_PROMOTION_HSA_ZIZAI_DESCRIPTION","LOC_PROMOTION_HSA_ZIZAI_NAME","LOC_TRAIT_CIVILIZATION_HONGSHAN_ACADEMY_DESCRIPTION","LOC_TRAIT_CIVILIZATION_HONGSHAN_ACADEMY_NAME","LOC_TRAIT_LEADER_HONGSHAN_SI_DESCRIPTION","LOC_TRAIT_LEADER_HONGSHAN_SI_NAME","LOC_UNIT_HONGSHAN_MOLIANG_DESCRIPTION","LOC_UNIT_HONGSHAN_MOLIANG_NAME"}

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
	log(string.format("STATUS 界面端 %s | PASS %d FAIL %d SKIP %d WARN %d | %s", tag or "", total.PASS, total.FAIL, total.SKIP, total.WARN, table.concat(parts, "  ")))
end
for _, n in ipairs({ "载入", "文本格式", "收益排版", "单位属性", "奇观进度抵扣", "墨魉造价", "专业区域惩罚", "攻击机制", "点睛重生", "加速与施工中落款", "已完工落款" }) do G(n) end
RunGroup("载入", function()
	check("载入 mod 的收益模块 HSAWonderYields", includeOK and HSAWonderYields ~= nil, includeOK and "模块为空" or tostring(includeErr))
end)
local HAS_HWY = includeOK and HSAWonderYields ~= nil

-- 常量与工具 ----------------------------------------------------------------
local ML = GameInfo.Units["UNIT_HONGSHAN_MOLIANG"]
local YYZ = GameInfo.Districts["DISTRICT_HONGSHAN_YUANYUAN"]
local YIELDS = {}
for _, y in ipairs({ { "FOOD", "HSA_Y_FOOD", "[ICON_Food]" }, { "PRODUCTION", "HSA_Y_PROD", "[ICON_Production]" }, { "GOLD", "HSA_Y_GOLD", "[ICON_Gold]" },
		{ "SCIENCE", "HSA_Y_SCI", "[ICON_Science]" }, { "CULTURE", "HSA_Y_CULT", "[ICON_Culture]" }, { "FAITH", "HSA_Y_FAITH", "[ICON_Faith]" } }) do
	local row = GameInfo.Yields["YIELD_" .. y[1]]
	if row then YIELDS[#YIELDS + 1] = { key = y[1], index = row.Index, prefix = y[2], icon = y[3] } end
end
local SPEED = 1
pcall(function() SPEED = GameInfo.GameSpeeds[GameConfiguration.GetGameSpeedType()].CostMultiplier / 100 end)
local function ModParameter(name, default)
	local v
	pcall(function() local row = GameInfo.GlobalParameters[name]; if row then v = tonumber(row.Value) end end)
	if v == nil then pcall(function() v = tonumber(GlobalParameters[name]) end) end
	return v or default
end
local RUSH_PCT = ModParameter("HSA_MOLIANG_RUSH_PERCENT", 5)

local function LocalPlayer() local pid = Game.GetLocalPlayer(); return pid, (pid ~= nil and pid >= 0) and Players[pid] or nil end
local function IsHSLocal()
	local pid = Game.GetLocalPlayer()
	local c = pid and pid >= 0 and PlayerConfigurations[pid]
	return c and c:GetCivilizationTypeName() == "CIVILIZATION_HONGSHAN_ACADEMY"
end
local function IsSiLocal()
	local pid = Game.GetLocalPlayer()
	local c = pid and pid >= 0 and PlayerConfigurations[pid]
	return c and c:GetLeaderTypeName() == "LEADER_HONGSHAN_SI"
end
local function Board()
	local _, p = LocalPlayer()
	local cap = p and S(function() return p:GetCities():GetCapitalCity() end)
	return cap and Map.GetPlot(cap:GetX(), cap:GetY()), cap
end
local function BP(key) local b = Board(); return b and b:GetProperty(key) end
local function Bits(obj, prefix, n)
	local v = 0
	for b = 0, n - 1 do if Num(obj:GetProperty(prefix .. "_B" .. b)) >= 1 then v = v + 2 ^ b end end
	return v
end
local function CityName(c) return S(function() return Locale.Lookup(c:GetName()) end, "城市") end
local function Alive(u) return u ~= nil and not S(function() return u:IsDelayedDeath() end, false) end
local function GetUnitOf(owner, id)
	if type(owner) ~= "number" or owner < 0 or type(id) ~= "number" or id < 0 then return nil end
	local u = S(function() return UnitManager.GetUnit(owner, id) end)
	-- 2026-12-01：新单位会沿用刚死单位的槽位（589829=0x90005 → 655365=0xA0005），界面缓存没更新时
	-- GetUnit 可能还给出旧单位（已完工落款因此拿测试单位 C 在 10,18 当成新放的墨魉）。ID 对得上才算。
	if Alive(u) and S(function() return u:GetID() end) == id then return u end
end
local function MyUnit(id) return GetUnitOf(Game.GetLocalPlayer(), id) end
local function Moves(u) return S(function() return u:GetMovesRemaining() end) end
local function Damage(u) return S(function() return u:GetDamage() end) end
local function Dist(a, b) return Map.GetPlotDistance(a:GetX(), a:GetY(), b:GetX(), b:GetY()) end
local function Plots(city)
	local list = {}
	pcall(function() for _, i in ipairs(Map.GetCityPlots():GetPurchasedPlots(city)) do list[#list + 1] = Map.GetPlotByIndex(i) end end)
	return list
end
local function UnitCost()
	local _, cap = Board()
	return cap and ML and S(function() return cap:GetBuildQueue():GetUnitCost(ML.Index) end)
end
local function MoliangIDs()
	local _, player = LocalPlayer()
	local t = {}
	for _, u in player:GetUnits():Members() do if ML and u:GetUnitType() == ML.Index and Alive(u) then t[u:GetID()] = true end end
	return t
end

-- 请求游戏端 ------------------------------------------------------------------
local lastSeq = 0
local function Request(name, params)
	local stale, seq = BP("HSAT_ACK"), nil
	repeat seq = Game.GetCurrentGameTurn() * 1000000 + math.random(1, 999999) until seq ~= lastSeq and seq ~= stale
	lastSeq = seq
	local t = { OnStart = name, Seq = seq }
	for k, v in pairs(params or {}) do t[k] = v end
	UI.RequestPlayerOperation(Game.GetLocalPlayer(), PlayerOperations.EXECUTE_SCRIPT, t)
	return seq
end
local function Acked(seq) return BP("HSAT_ACK") == seq end
local function SendMod(onStart, params)
	local t = { OnStart = onStart }
	for k, v in pairs(params) do t[k] = v end
	UI.RequestPlayerOperation(Game.GetLocalPlayer(), PlayerOperations.EXECUTE_SCRIPT, t)
end

-- 步骤执行器 -------------------------------------------------------------------
-- 一组用例按步执行；步骤可设置等待（帧数 / 条件，带超时）。中止后执行清理；
-- 「待重试」的组在下回合重新排队。跨回合或不在自己回合时整组作废并待重试。
local suiteQueue, active, W = {}, nil, nil
local queued = {}
local function Wait(n) W = { frames = n } end
local function WaitFor(pred, timeout, label) W = { pred = pred, timeout = timeout or 600, label = label } end
local function WaitSoft(pred, timeout, label) W = { pred = pred, timeout = timeout or 300, label = label, soft = true } end
local function Abort(kind, name, why, retry)
	if kind == "FAIL" then check(name, false, why) elseif kind == "SKIP" then skip(name, why) end
	if active then active.aborted = true; if retry then active.retry = true end end
end
local function EnsureVisible()
	if ContextPtr and ContextPtr.SetHide and (not ContextPtr.IsHidden or ContextPtr:IsHidden()) then
		ContextPtr:SetHide(false)
	end
end
local function QueueSuite(key, name, builder)
	EnsureVisible()
	queued[key] = true
	suiteQueue[#suiteQueue + 1] = { key = key, name = name, builder = builder }
end
local function FinishSuite()
	local a = active
	active, W = nil, nil
	cur = a.name
	if a.cleanup then
		local ok, err = pcall(a.cleanup, a.aborted, a.retry)
		if not ok then check("清理", false, err) end
	end
	G(a.name).state = a.aborted and (a.retry and "待重试" or "中止") or "完成"
	if a.retry then queued[a.key] = nil end
	Status(a.name .. " 结束")
end
local updateStarted = false
local function OnUpdate()
	if not updateStarted then
		updateStarted = true
		log("INFO 界面端帧更新已启动")
	end
	if not active then
		if #suiteQueue == 0 then return end
		local s = table.remove(suiteQueue, 1)
		cur = s.name
		G(s.name).state = "进行中"
		local ok, steps, cleanup = pcall(s.builder)
		if not ok or type(steps) ~= "table" then
			check("构建步骤", false, steps); G(s.name).state = "中止"; return
		end
		active = { key = s.key, name = s.name, steps = steps, cleanup = cleanup, i = 0, aborted = false, turn = Game.GetCurrentGameTurn() }
		log("==== 开始: " .. s.name .. " ====")
		return
	end
	cur = active.name
	if active.aborted then FinishSuite(); return end
	local pid = Game.GetLocalPlayer()
	if Game.GetCurrentGameTurn() ~= active.turn or not S(function() return Players[pid]:IsTurnActive() end, false) then
		Abort("SKIP", "本组用例", "回合已结束或不是你的回合，下回合重试", true)
		FinishSuite(); return
	end
	if W then
		if W.frames then
			W.frames = W.frames - 1
			if W.frames > 0 then return end
			W = nil
		else
			local ok, done = pcall(W.pred)
			if ok and done then W = nil
			else
				W.timeout = W.timeout - 1
				if W.timeout > 0 then return end
				local w = W; W = nil
				if w.soft then warn(tostring(w.label) .. " 超时", "继续执行")
				else Abort("FAIL", tostring(w.label) .. " 超时", ok and "条件一直未满足" or ("判定出错: " .. tostring(done))); return end
			end
		end
	end
	active.i = active.i + 1
	local fn = active.steps[active.i]
	if not fn then FinishSuite(); return end
	local ok, err = pcall(fn)
	if not ok then check("第" .. active.i .. "步", false, "脚本出错: " .. tostring(err)); active.aborted = true end
end

-- 1. 文本格式 ---------------------------------------------------------------
local function Word(s, w) return s:find("%f[%w]" .. w .. "%f[%W]") ~= nil end
local function BadText(s)
	if type(s) ~= "string" or s == "" then return "空" end
	if s:find("LOC_", 1, true) then return "含未翻译键" end
	if s:find("{%d+_") or s:find("{%d+}") then return "含未替换参数" end
	if Word(s, "nil") then return "含 nil" end
	if Word(s, "nan") or Word(s, "inf") or s:find("#IND", 1, true) or s:find("#INF", 1, true) or s:find("#QNAN", 1, true) then return "含 nan/inf" end
	if s:find("%d%.%d%d%d") then return "小数位过长" end
	if s:find("%de[%+%-]%d") then return "科学计数法" end
	if s:find("%[ICON_[^%]]*$") then return "图标标记未闭合" end
	return nil
end
local function TextChecks()
	local bad = {}
	for _, k in ipairs(KEYS) do
		local s = Locale.Lookup(k, 12, 3, 4, 5)
		local why = (s == k) and "无译文" or BadText(s)
		if why then bad[#bad + 1] = k .. "(" .. why .. ")" end
	end
	check("当前语言下 mod 的 " .. #KEYS .. " 个文本键格式正常", #bad == 0, table.concat(bad, "; "))
end

-- 2. 收益排版 ---------------------------------------------------------------
local BASE = {}
for r in GameInfo.Building_YieldChanges() do
	local b = GameInfo.Buildings[r.BuildingType]
	if b and (b.IsWonder == true or b.IsWonder == 1) and Num(r.YieldChange) ~= 0 then
		local y = GameInfo.Yields[r.YieldType]
		if y then BASE[b.Index] = BASE[b.Index] or {}; BASE[b.Index][y.Index] = (BASE[b.Index][y.Index] or 0) + Num(r.YieldChange) end
	end
end
local function SignoffOf(plot, yi)
	local v = Num(plot:GetProperty("HSA_SIGNOFF_HY_" .. yi)) / 2 + Num(plot:GetProperty("HSA_FINISHED_TY_" .. yi)) / 10
	if plot:GetProperty("HSA_SIGNOFF_BONUS_YIELD") == yi then v = v + Num(plot:GetProperty("HSA_SIGNOFF_BONUS_AMOUNT")) end
	return v
end
local function Retained(plot)
	local t, any = {}, false
	for _, y in ipairs(YIELDS) do
		local v = plot:GetProperty("HSA_WRET_" .. y.index)
		if type(v) == "number" then t[y.index] = v; any = true end
	end
	if any then return t end
	return S(function() return HSAWonderYields.TileRetained(plot) end, {}) or {}
end
local function ParseLines(lines)
	local t = {}
	for _, l in ipairs(lines or {}) do
		local num, icon = tostring(l):match("^(%-?[%d%.]+) (%[ICON_[%a_]+%])")
		for _, y in ipairs(YIELDS) do if icon == y.icon then t[y.index] = tonumber(num) end end
	end
	return t
end
local function WonderTotalsExpected(plot, w, complete)
	local signed = complete and plot:GetProperty("HSA_SIGNOFF_WONDER") == w
	local kept = Retained(plot)
	local t = {}
	for _, y in ipairs(YIELDS) do
		t[y.index] = 2 * ((BASE[w] or {})[y.index] or 0) + 1 + (signed and SignoffOf(plot, y.index) or 0) + (kept[y.index] or 0)
	end
	return t
end
local function LinesOK(label, title, lines)
	local bad = {}
	if title ~= nil and BadText(title) then bad[#bad + 1] = "标题:" .. BadText(title) end
	for i, l in ipairs(lines or {}) do local why = BadText(l); if why then bad[#bad + 1] = "第" .. i .. "行:" .. why end end
	log("LAYOUT " .. label .. " | " .. tostring(title or "") .. " | " .. table.concat(lines or {}, " / "))
	return check("提示框格式 " .. label, lines ~= nil and #lines > 0 and #bad == 0, (lines == nil or #lines == 0) and "没有任何行" or table.concat(bad, ","))
end
local function LayoutChecks()
	if not HAS_HWY then skip("收益排版", "收益模块没载入，见「载入」组"); return end
	local pid, player = LocalPlayer()
	local seen = 0
	for _, city in player:GetCities():Members() do
		for _, plot in ipairs(Plots(city)) do
			local okW, w = pcall(function() return HSAWonderYields.WonderAt(plot, city) end)
			if not okW then check("识别奇观@" .. plot:GetX() .. "," .. plot:GetY(), false, tostring(w)) end
			if okW and w and w >= 0 then
				seen = seen + 1
				local complete = HSAWonderYields.IsCompletedWonder(plot, w, city)
				local label = Locale.Lookup(GameInfo.Buildings[w].Name) .. "@" .. plot:GetX() .. "," .. plot:GetY() .. (complete and "" or "(施工中)")
				local lines = S(function() return HSAWonderYields.Details(plot, nil, w) end)
				if LinesOK(label, nil, lines) and complete then
					local got, want, diff = ParseLines(lines), WonderTotalsExpected(plot, w, complete), {}
					for _, y in ipairs(YIELDS) do
						local g, e = got[y.index] or 0, want[y.index]
						if math.abs(g - e) > 1e-6 then diff[#diff + 1] = y.key .. " 显示" .. g .. " 应为" .. e end
					end
					check("奇观提示总量 = 自身产出x2 + 1 + 落款 + 保留地块 " .. label, #diff == 0, table.concat(diff, "; "))
				end
			end
			if YYZ and plot:GetDistrictType() == YYZ.Index then
				local d = S(function() return CityManager.GetDistrictAt(plot) end)
				local done = d and S(function() return d:IsComplete() end, false)
				if done == true or done == 1 then
					seen = seen + 1
					local ok, title, lines = pcall(function() return HSAWonderYields.PlotSupplement(plot, pid, nil) end)
					if not ok then check("缘缘庄提示@" .. plot:GetX() .. "," .. plot:GetY(), false, "出错: " .. tostring(title))
					elseif title == nil then check("缘缘庄提示@" .. plot:GetX() .. "," .. plot:GetY(), false, "已完工的缘缘庄没有返回提示")
					elseif LinesOK("缘缘庄@" .. plot:GetX() .. "," .. plot:GetY(), title, lines) then
						local got = ParseLines(lines)
						local fi, pi, gi = GameInfo.Yields["YIELD_FOOD"].Index, GameInfo.Yields["YIELD_PRODUCTION"].Index, GameInfo.Yields["YIELD_GOLD"].Index
						check("缘缘庄四项产出转化比一致（均按25%）", got[fi] ~= nil and got[fi] == got[pi] and got[fi] == got[gi],
							string.format("粮=%s 产=%s 金=%s", tostring(got[fi]), tostring(got[pi]), tostring(got[gi])))
					end
				end
			end
		end
	end
	if seen == 0 then skip("收益排版", "还没有己方世界奇观或已完工的缘缘庄") end
end

-- 3. 单位属性 ---------------------------------------------------------------
local statsDone = false
local function UnitStats()
	statsDone = true
	if Num(BP("HSAT_PROMO_FAIL")) == 1 then skip("A/B 移动力与射程", "场景搭建时晋升失败"); return end
	local A, B = MyUnit(BP("HSAT_UNIT_A")), MyUnit(BP("HSAT_UNIT_B"))
	if not (A and B) then skip("A/B 移动力与射程", "测试墨魉 A/B 不存在"); return end
	local base = Num(ML.BaseMoves)
	local function n(fn) return S(fn) end
	local am, ar, bm, br = n(function() return A:GetMaxMoves() end), n(function() return A:GetRange() end), n(function() return B:GetMaxMoves() end), n(function() return B:GetRange() end)
	if am == nil or ar == nil or bm == nil or br == nil then skip("A/B 移动力与射程", "读不到单位属性"); return end
	check("A(涤尘/逍遥/点睛) 最大移动力 = " .. base .. "+3", am == base + 3, am)
	check("A(逍遥) 射程 = 2", ar == 2, ar)
	check("B(起笔) 最大移动力 = " .. base .. "+1", bm == base + 1, bm)
	check("B 射程 = 1", br == 1, br)
end

-- 4. 奇观进度抵扣 ------------------------------------------------------------
local function ConstructionSite(queue, row)
	for _, key in ipairs({ row.Index, row.Hash }) do
		local ok, site = pcall(function() return queue:GetConstructionPlot(key) end)
		if ok and site ~= nil then
			if type(site) ~= "number" then local ok2, i = pcall(function() return site:GetIndex() end); site = ok2 and i or nil end
			if type(site) == "number" and site >= 0 then return site end
		end
	end
end
local function WonderInProduction()
	local _, player = LocalPlayer()
	for _, city in player:GetCities():Members() do
		local q = city:GetBuildQueue()
		local h = S(function() return q:GetCurrentProductionTypeHash() end, 0)
		local row = h ~= 0 and GameInfo.Buildings[h] or nil
		if row and (row.IsWonder == true or row.IsWonder == 1) and not S(function() return city:GetBuildings():HasBuilding(row.Index) end, false) then
			local site = ConstructionSite(q, row)
			if site == nil and HAS_HWY then
				for _, p in ipairs(Plots(city)) do
					if S(function() return HSAWonderYields.WonderAt(p, city) end) == row.Index then site = p:GetIndex() end
				end
			end
			if site then return city, row, site end
		end
	end
end
local function DiscountProgress()
	local _, player = LocalPlayer()
	local any = false
	for _, city in player:GetCities():Members() do
		local q = city:GetBuildQueue()
		local h = S(function() return q:GetCurrentProductionTypeHash() end, 0)
		local row = h ~= 0 and GameInfo.Buildings[h] or nil
		if row and (row.IsWonder == true or row.IsWonder == 1) then
			local disc = city:GetProperty("HSA_WONDER_DISCOUNT_" .. row.BuildingType)
			local prog = S(function() return q:GetBuildingProgress(row.Index) end)
			if disc ~= nil and type(prog) == "number" then
				any = true
				check(CityName(city) .. " " .. row.BuildingType .. " 抵扣 " .. disc .. " 已计入建造进度（必要条件）", prog >= disc, "进度 " .. prog .. " / 造价 " .. tostring(S(function() return q:GetBuildingCost(row.Index) end)))
			end
		end
	end
	if not any then skip("奇观进度抵扣", "没有城市在建带抵扣记录的世界奇观") end
end

-- 5. 墨魉造价（每回合核对公式；另有一次实买的成对样本） ------------------------
local pendingPurchaseCost
local function CheckPendingPurchaseCost(turn)
	local p = pendingPurchaseCost
	if not p or turn <= p.buyTurn then return end
	local c1 = UnitCost()
	if c1 ~= nil and p.c0 ~= nil and c1 == p.c0 and turn < p.buyTurn + 2 then
		log("INFO 回合 " .. turn .. " 初 GetUnitCost 仍缓存为 " .. tostring(c1) .. "，延后至下回合初复核成对造价")
		return
	end
	pendingPurchaseCost = nil
	local dn = (Num(BP("HSAT_TRAIN_EVENTS")) == 1) and math.max(1, Num(BP("HSAT_TRAINED_N")) - p.n0) or 1
	local wantDelta = dn * 60 * SPEED
	check("用金币买 " .. dn .. " 个墨魉后，下一个造价 +" .. wantDelta .. "（跨回合刷新）",
		c1 ~= nil and p.c0 ~= nil and math.abs((c1 - p.c0) - wantDelta) <= 1,
		tostring(p.c0) .. " -> " .. tostring(c1))
end
local function CostCheck()
	CheckPendingPurchaseCost(Game.GetCurrentGameTurn())
	local c = UnitCost()
	if c == nil then skip("墨魉造价公式", "读不到造价"); return end
	if Num(BP("HSAT_TRAIN_EVENTS")) ~= 1 then skip("墨魉造价公式", "游戏端没有训练/购买事件可记账"); return end
	local n = Num(BP("HSAT_TRAINED_N"))
	local want = (200 + 60 * n) * SPEED
	if pendingPurchaseCost ~= nil and math.abs(c - want) > 1 then
		skip("墨魉造价公式", "等待购买后的 UI 造价缓存刷新（当前 " .. tostring(c) .. "）")
		return
	end
	check("墨魉造价 = (200 + 60x" .. n .. "（训练/购买数）) x " .. SPEED .. " = " .. want, math.abs(c - want) <= 1, c)
end
local function PurchaseSteps()
	local ctx, steps = {}, {}
	local function add(fn) steps[#steps + 1] = fn end
	add(function()
		local b, cap = Board()
		if not cap then Abort("SKIP", "实买墨魉", "没有首都", true); return end
		ctx.cap = cap
		WaitFor(function() return BP("HSAT_CHARGES_DONE") ~= nil end, 600, "等待回合端完成晋升与建造次数检查")
	end)
	add(function()
		local cap = ctx.cap
		ctx.seq = Request("HSAT_ClearTile", { X = cap:GetX(), Y = cap:GetY() })
		WaitFor(function() return Acked(ctx.seq) end, 300, "清空首都格")
	end)
	add(function()
		local cap = ctx.cap
		local params = {}
		params[CityCommandTypes.PARAM_UNIT_TYPE] = ML.Hash
		params[CityCommandTypes.PARAM_MILITARY_FORMATION_TYPE] = MilitaryFormationTypes.STANDARD_MILITARY_FORMATION
		params[CityCommandTypes.PARAM_YIELD_TYPE] = GameInfo.Yields["YIELD_GOLD"].Index
		local ok, can, res = pcall(function() return CityManager.CanStartCommand(cap, CityCommandTypes.PURCHASE, false, params, true) end)
		if not ok or not can then
			local why = ok and "" or tostring(can)
			if ok and type(res) == "table" and CityCommandResults and res[CityCommandResults.FAILURE_REASONS] then
				for _, v in ipairs(res[CityCommandResults.FAILURE_REASONS]) do why = why .. Locale.Lookup(v) .. ";" end
			end
			Abort("SKIP", "实买墨魉的成对造价检查", "现在不能用金币买墨魉：" .. why, false); return
		end
		ctx.c0, ctx.before, ctx.n0 = UnitCost(), MoliangIDs(), Num(BP("HSAT_TRAINED_N"))
		CityManager.RequestCommand(cap, CityCommandTypes.PURCHASE, params)
		WaitFor(function()
			for id in pairs(MoliangIDs()) do if not ctx.before[id] then ctx.newID = id; return true end end
			return false
		end, 600, "买到墨魉")
	end)
	add(function()
		WaitSoft(function()
			local c, u = UnitCost(), MyUnit(ctx.newID)
			return c ~= nil and c ~= ctx.c0 and u ~= nil and u:GetProperty("HSA_INIT") == 1
		end, 300, "等待墨魉造价与单位初始化刷新")
	end)
	add(function()
		local c1 = UnitCost()
		if c1 ~= nil and ctx.c0 ~= nil and c1 == ctx.c0 then
			pendingPurchaseCost = { c0 = ctx.c0, n0 = ctx.n0, buyTurn = Game.GetCurrentGameTurn() }
			log("INFO 购买后当回合 GetUnitCost 仍缓存为 " .. tostring(c1) .. "，延后至下回合初复核成对造价")
		else
			check("用金币买 1 个墨魉后，下一个造价 +60x速度", c1 ~= nil and ctx.c0 ~= nil and math.abs((c1 - ctx.c0) - 60 * SPEED) <= 1, tostring(ctx.c0) .. " -> " .. tostring(c1))
		end
		local u = MyUnit(ctx.newID)
		local free = u and u:GetProperty("HSA_FREE")
		check("买来的墨魉不算免费单位（正常付维护费）", u ~= nil and free ~= 1, u and tostring(free))
	end)
	return steps
end

-- 6. 专业区域惩罚 -------------------------------------------------------------
local DISTRICT_POLICY = {}
pcall(function()
	for r in GameInfo.PolicyModifiers() do
		local m = GameInfo.Modifiers[r.ModifierId]
		local dm = m and GameInfo.DynamicModifiers[m.ModifierType]
		if dm and tostring(dm.EffectType):find("DISTRICT_PRODUCTION") then DISTRICT_POLICY[r.PolicyType] = true end
	end
end)
local function ActiveDistrictPolicy(player)
	local culture = player:GetCulture()
	for i = 0, Num(S(function() return culture:GetNumPolicySlots() end, 0)) - 1 do
		local pol = S(function() return culture:GetSlotPolicy(i) end, -1)
		local row = pol and pol >= 0 and GameInfo.Policies[pol]
		if row and DISTRICT_POLICY[row.PolicyType] then return row.PolicyType end
	end
end
local districtSnap = {}
local function RecordDistrict()
	local _, player = LocalPlayer()
	districtSnap = {}
	local policy = ActiveDistrictPolicy(player)
	for _, city in player:GetCities():Members() do
		local q = city:GetBuildQueue()
		local h = S(function() return q:GetCurrentProductionTypeHash() end, 0)
		local d = h ~= 0 and GameInfo.Districts[h] or nil
		if d then
			districtSnap[city:GetID()] = { type = d.DistrictType, index = d.Index, prog = S(function() return q:GetDistrictProgress(d.Index) end),
				rate = S(function() return city:GetYield(GameInfo.Yields["YIELD_PRODUCTION"].Index) end), turn = Game.GetCurrentGameTurn(), policy = policy,
				credit = Num(city:GetProperty("HSA_SIGNOFF_PRODUCTION")) }
		end
	end
end
local function EvaluateDistrict()
	local _, player = LocalPlayer()
	local any = false
	for _, city in player:GetCities():Members() do
		local s = districtSnap[city:GetID()]
		if s and s.turn == Game.GetCurrentGameTurn() - 1 then
			local q = city:GetBuildQueue()
			local h = S(function() return q:GetCurrentProductionTypeHash() end, 0)
			local d = h ~= 0 and GameInfo.Districts[h] or nil
			if d and d.DistrictType == s.type then
				any = true
				local prog = S(function() return q:GetDistrictProgress(d.Index) end)
				local label = CityName(city) .. " " .. d.DistrictType .. " 产能比例"
				if type(prog) ~= "number" or type(s.prog) ~= "number" or type(s.rate) ~= "number" then
					skip(label, "读不到区域进度或城市产能")
				elseif s.rate < 5 then
					skip(label, "上回合产能不足 5，比例误差太大")
				elseif s.policy then
					skip(label, "上回合装备了影响区域产能的政策 " .. s.policy)
				elseif s.credit > 0 then
					skip(label, "本回合开始时投入了落款返还 " .. s.credit .. "，进度不只来自产能")
				elseif s.prog <= 0 then
					-- 2026-12-02：上回合结束时进度为 0 说明区域刚开工，首回合还会收到上一项的溢出生产力（实测 0 -> 6.0，比例 0.34）
					skip(label, "区域刚开工（上回合结束时进度为 0），首回合含上一项溢出的生产力")
				else
					local ratio = (prog - s.prog) / s.rate
					local cost = S(function() return q:GetDistrictCost(d.Index) end)
					local left = S(function() return q:GetTurnsLeft(d.DistrictType) end)
					local detail = string.format("进度 %.1f -> %.1f（造价 %s，剩余 %s 回合），上回合产能 %.1f，比例 %.2f（伐木、伟人等额外进度会抬高比例）",
						s.prog, prog, tostring(cost), tostring(left), s.rate, ratio)
					local special = (d.RequiresPopulation == true or d.RequiresPopulation == 1) and d.DistrictType ~= "DISTRICT_HONGSHAN_YUANYUAN"
					if special then
						check(CityName(city) .. " 专业区域 " .. d.DistrictType .. " 只得到约 20% 产能", ratio > 0.1 and ratio < 0.3, detail)
					else
						check(CityName(city) .. " 非专业区域 " .. d.DistrictType .. " 不受 -80% 影响", ratio > 0.8, detail)
					end
				end
			end
		end
	end
	if not any then skip("专业区域产能比例", "上回合结束与本回合开始没有同一个区域在建") end
end

-- 7. 攻击机制 ---------------------------------------------------------------
local opDone = {}
if Events.UnitOperationDeactivated then
	Events.UnitOperationDeactivated.Add(function(owner, unitID)
		if owner == Game.GetLocalPlayer() and type(unitID) == "number" then opDone[unitID] = (opDone[unitID] or 0) + 1 end
	end)
end
local function AtParams(x, y, mods)
	local t = {}
	t[UnitOperationTypes.PARAM_X] = x; t[UnitOperationTypes.PARAM_Y] = y
	if mods then t[UnitOperationTypes.PARAM_MODIFIERS] = mods end
	return t
end
local MELEE_MODS = UnitOperationMoveModifiers and (UnitOperationMoveModifiers.ATTACK + UnitOperationMoveModifiers.MOVE_IGNORE_UNEXPLORED_DESTINATION) or nil
local OPS = {
	ranged = { op = UnitOperationTypes.RANGE_ATTACK, mods = nil },
	melee = { op = UnitOperationTypes.MOVE_TO, mods = MELEE_MODS },
}
-- 返回 "yes" / "no" / "error"，以及失败原因
local function CanOp(u, kind, target)
	if not (u and target) then return "error", "单位缺失" end
	local o = OPS[kind]
	local ok, can, results = pcall(function() return UnitManager.CanStartOperation(u, o.op, nil, AtParams(target:GetX(), target:GetY(), o.mods), true) end)
	if not ok then return "error", tostring(can) end
	local why = ""
	if type(results) == "table" and UnitOperationResults and results[UnitOperationResults.FAILURE_REASONS] then
		local r = {}
		for _, v in ipairs(results[UnitOperationResults.FAILURE_REASONS]) do r[#r + 1] = Locale.Lookup(v) end
		why = table.concat(r, ";")
	end
	return can and "yes" or "no", why
end
local function CanMoveTo(u, p)
	local ok, can = pcall(function() return UnitManager.CanStartOperation(u, UnitOperationTypes.MOVE_TO, nil, AtParams(p:GetX(), p:GetY()), false) end)
	return ok and can == true
end
local function Stable(getter, frames)
	local last, count = nil, 0
	return function()
		local v = getter()
		if v == last then count = count + 1 else last, count = v, 0 end
		return count >= frames
	end
end
local function Preview(att, def, ranged, label, expectKeys, expectBase)
	if not (att and def) then skip("战斗预览 " .. label, "单位缺失"); return end
	local ok, res = pcall(function() return CombatManager.SimulateAttackVersus(att:GetComponentID(), def:GetComponentID(), ranged and CombatTypes.RANGED or nil) end)
	if not ok or type(res) ~= "table" then check("战斗预览 " .. label, false, "SimulateAttackVersus 出错: " .. tostring(res)); return end
	local a = res[CombatResultParameters.ATTACKER]
	if type(a) ~= "table" then check("战斗预览 " .. label, false, "结果里没有攻方数据"); return end
	local texts = {}
	for _, key in ipairs({ "PREVIEW_TEXT_MODIFIER", "PREVIEW_TEXT_PROMOTION", "PREVIEW_TEXT_ASSIST", "PREVIEW_TEXT_OPPONENT",
			"PREVIEW_TEXT_TERRAIN", "PREVIEW_TEXT_HEALTH", "PREVIEW_TEXT_DEFENSES", "PREVIEW_TEXT_RESOURCES" }) do
		local list = CombatResultParameters[key] and a[CombatResultParameters[key]]
		if type(list) == "table" then for _, item in ipairs(list) do texts[#texts + 1] = Locale.Lookup(item) end end
	end
	local all = table.concat(texts, " ; ")
	local base = a[CombatResultParameters.COMBAT_STRENGTH]
	log("PREVIEW " .. label .. " 基础=" .. tostring(base) .. " 加成=" .. tostring(a[CombatResultParameters.STRENGTH_MODIFIER]) .. " | " .. all)
	if expectBase then check(label .. " 基础战斗力 = " .. expectBase, base == expectBase, base) end
	for _, k in ipairs(expectKeys) do
		local want = type(k) == "table" and Locale.Lookup(k[1], k[2]) or Locale.Lookup(k)
		check(label .. " 攻方加成含「" .. want .. "」", all:find(want, 1, true) ~= nil, all)
	end
end

local function AttackSteps()
	local ctx, ids, steps = {}, {}, {}
	local function add(fn) steps[#steps + 1] = fn end
	local function U(key) if key == "A" or key == "B" or key == "C" or key == "D" then return MyUnit(ids[key]) end; return GetUnitOf(ids.enemy, ids[key]) end
	-- 一次攻击：发起 -> 等命中 -> 等操作结束（软等待）-> 等移动力稳定 -> 量消耗；确认命中才计数
	local function attack(attKey, defKey, kind, label, exact, counter)
		add(function()
			ctx.go = false
			local u, t = U(attKey), U(defKey)
			if not (u and t) then skip(label, "攻方或靶子已不在（靶子可能已被击杀）"); return end
			local m = Moves(u)
			if type(m) ~= "number" then skip(label, "读不到攻方移动力"); return end
			if m < 1 then skip(label, "攻方没有移动力"); return end
			local can, why = CanOp(u, kind, t)
			if not check(label .. " 可以发起", can == "yes", can .. " " .. why) then return end
			ctx.go = true
			ctx.m0, ctx.d0, ctx.ops0, ctx.uid = m, Damage(t), opDone[u:GetID()] or 0, u:GetID()
			UnitManager.RequestOperation(u, OPS[kind].op, AtParams(t:GetX(), t:GetY(), OPS[kind].mods))
			WaitFor(function() local tt = U(defKey); return tt == nil or Damage(tt) ~= ctx.d0 end, 900, label .. " 命中")
		end)
		add(function() if ctx.go then WaitSoft(function() return (opDone[ctx.uid] or 0) > ctx.ops0 end, 300, label .. " 操作结束事件") end end)
		add(function() if ctx.go then WaitFor(Stable(function() local u = MyUnit(ctx.uid); return u and Moves(u) or "gone" end, 45), 400, label .. " 移动力稳定") end end)
		add(function()
			if not ctx.go then return end
			local u = MyUnit(ctx.uid)
			if not u then check(label .. " 攻击后攻方仍在", false, "攻方消失"); return end
			local m1 = Moves(u)
			ctx[counter] = (ctx[counter] or 0) + 1
			local cost = ctx.m0 - Num(m1)
			if exact then check(label .. " 只消耗 1 移动力", cost == 1, ctx.m0 .. " -> " .. tostring(m1))
			else check(label .. " 至少消耗 1 移动力", cost >= 1, ctx.m0 .. " -> " .. tostring(m1)) end
		end)
	end

	add(function()
		ids.A, ids.B = BP("HSAT_UNIT_A"), BP("HSAT_UNIT_B")
		if Num(BP("HSAT_PROMO_FAIL")) == 1 then Abort("SKIP", "攻击测试", "场景搭建时晋升失败"); return end
		if not (MyUnit(ids.A) and MyUnit(ids.B)) then Abort("SKIP", "攻击测试", "测试墨魉 A/B 不存在"); return end
		ctx.seq = Request("HSAT_SpawnTargets")
		WaitFor(function() return Acked(ctx.seq) end, 600, "刷靶子")
	end)
	add(function()
		if BP("HSAT_RESULT") ~= "ok" then Abort("FAIL", "刷靶子", tostring(BP("HSAT_RESULT"))); return end
		ids.enemy = BP("HSAT_ENEMY")
		ids.T1, ids.T2, ids.T3, ids.C = BP("HSAT_T1"), BP("HSAT_T2"), BP("HSAT_T3"), BP("HSAT_C")
		if Num(ids.enemy) < 0 then Abort("SKIP", "攻击测试", "没有蛮族或自由城邦玩家（请开启蛮族）"); return end
		if type(ids.T1) ~= "number" or ids.T1 < 0 or type(ids.T2) ~= "number" or ids.T2 < 0 then
			Abort("FAIL", "刷出靶子 T1/T2", "游戏端没刷出靶子"); return
		end
		WaitFor(function()
			return U("T1") ~= nil and U("T2") ~= nil
				and (type(ids.T3) ~= "number" or ids.T3 < 0 or U("T3") ~= nil)
				and (type(ids.C) ~= "number" or ids.C < 0 or U("C") ~= nil)
		end, 600, "看板看到刷出的靶子")
	end)
	add(function()
		if not (U("T1") and U("T2")) then Abort("FAIL", "刷出靶子 T1/T2", "看板上看不到刷出的靶子"); return end
		check("靶子已刷出", true, string.format("T1=%s T2=%s T3=%s C=%s", tostring(ids.T1), tostring(ids.T2), tostring(ids.T3), tostring(ids.C)))
		local eraIdx = math.max(0, Num(S(function() return Game.GetEras():GetCurrentEra() end, 0)))
		local era = eraIdx + 1
		local eraKey = "LOC_HONGSHAN_MOLIANG_ERA_" .. math.min(era, 9) .. "_PREVIEW"
		local growthKey = eraIdx >= 1 and ("LOC_HONGSHAN_MOLIANG_GROWTH_" .. math.min(eraIdx, 8) .. "_PREVIEW") or nil
		local aKeys = { "LOC_HSA_PROMO_ZIZAI_PREVIEW", eraKey }
		if growthKey then aKeys[#aKeys + 1] = growthKey end
		Preview(U("A"), U("T1"), true, "A远程", aKeys, Num(ML.RangedCombat))
		Preview(U("A"), U("T1"), false, "A近战", aKeys, Num(ML.Combat))
		local bKeys = { "LOC_HSA_PROMO_QIBI_PREVIEW" }
		if growthKey then bKeys[#bKeys + 1] = growthKey end
		if Dist(U("A"), U("B")) == 1 then bKeys[#bKeys + 1] = { "LOC_HSA_PROMO_DICHEN_AURA_PREVIEW", 2 } else skip("B 的涤尘光环预览", "A 与 B 已不相邻") end
		Preview(U("B"), U("T2"), true, "B远程", bKeys, Num(ML.RangedCombat))
	end)
	add(function()   -- 射程
		local A, B, T3 = U("A"), U("B"), U("T3")
		if not (A and B) then skip("射程检查", "A 或 B 已不在"); return end
		if T3 and Num(BP("HSAT_T3_CLEAR")) == 1 and Dist(A, T3) == 2 then
			local can, why = CanOp(A, "ranged", T3)
			ctx.t3ok = check("逍遥射程+1：A 能打 2 格外的靶子", can == "yes", can .. " " .. why)
		else
			skip("逍遥射程+1", "没找到距 A 两格且视线不受阻的空地")
		end
		if T3 and Dist(B, T3) == 2 then
			local can, why = CanOp(B, "ranged", T3)
			check("射程1：B 打不到 2 格外的靶子", can == "no", can .. " " .. why)
		else
			skip("射程1 打不到两格外", "没有恰好距 B 两格的靶子")
		end
	end)
	add(function()   -- 移动力为 0 不能攻击：先证明 C 两种攻击都能发起，再清零
		local C, T2 = U("C"), U("T2")
		ctx.noC = true
		if not (C and T2) then skip("移动力为0时不能攻击", "没刷出测试墨魉 C"); return end
		if Num(Moves(C)) < 1 then skip("移动力为0时不能攻击", "C 刚创建时就没有移动力"); return end
		local r1, w1 = CanOp(C, "ranged", T2)
		local r2, w2 = CanOp(C, "melee", T2)
		local ok1 = check("前提：C 有移动力时可以远程攻击", r1 == "yes", r1 .. " " .. w1)
		local ok2 = check("前提：C 有移动力时可以近战攻击", r2 == "yes", r2 .. " " .. w2)
		if not (ok1 and ok2) then return end
		ctx.noC = false
		ctx.seq = Request("HSAT_SetMoves", { UnitID = C:GetID(), Moves = 0 })
		WaitFor(function() local c = U("C"); return Acked(ctx.seq) and c ~= nil and Moves(c) == 0 end, 300, "C 移动力清零")
	end)
	add(function()
		if ctx.noC then return end
		local C, T2 = U("C"), U("T2")
		if not (C and T2) then skip("移动力为0时不能远程攻击", "C 或 T2 不存在"); ctx.noC = true; return end
		ctx.cDmg0, ctx.cX, ctx.cY = Damage(T2), C:GetX(), C:GetY()
		UnitManager.RequestOperation(C, OPS.ranged.op, AtParams(T2:GetX(), T2:GetY(), OPS.ranged.mods))
		Wait(60)
	end)
	add(function()
		if ctx.noC then return end
		local C, T2 = U("C"), U("T2")
		check("移动力为0时不能远程攻击（实际发起未命中）", T2 ~= nil and Damage(T2) == ctx.cDmg0 and C ~= nil and Num(Moves(C)) == 0,
			"T2 伤害 " .. tostring(ctx.cDmg0) .. " -> " .. tostring(T2 and Damage(T2)) .. "，C 移动力 " .. tostring(C and Moves(C)))
		if not (C and T2) then skip("移动力为0时不能近战攻击", "C 或 T2 不存在"); return end
		ctx.cDmg0 = Damage(T2)
		UnitManager.RequestOperation(C, OPS.melee.op, AtParams(T2:GetX(), T2:GetY(), OPS.melee.mods))
		Wait(60)
	end)
	add(function()
		if ctx.noC then return end
		local C, T2 = U("C"), U("T2")
		check("移动力为0时不能近战攻击（实际发起未命中）", T2 ~= nil and Damage(T2) == ctx.cDmg0 and C ~= nil and C:GetX() == ctx.cX and C:GetY() == ctx.cY,
			"T2 伤害 " .. tostring(ctx.cDmg0) .. " -> " .. tostring(T2 and Damage(T2)) .. "，C 位置 " .. tostring(C and C:GetX()) .. "," .. tostring(C and C:GetY()))
	end)
	-- A（逍遥 + 点睛）在 T1 控制区内：远程、远程、近战，每次只扣 1；之后可移动且第 4 次不可用
	add(function()
		local A = U("A")
		ctx.aLegal = {}
		if A then
			for dir = 0, 5 do
				local p = Map.GetAdjacentPlot(A:GetX(), A:GetY(), dir)
				if p and CanMoveTo(A, p) then ctx.aLegal[#ctx.aLegal + 1] = p:GetIndex() end
			end
		end
	end)
	attack("A", "T1", "ranged", "A(点睛,控制区内) 第1次远程", true, "aHits")
	attack("A", "T1", "ranged", "A(点睛,控制区内) 第2次远程", true, "aHits")
	attack("A", "T1", "melee", "A(点睛,控制区内) 第3次近战", true, "aHits")
	add(function()
		local A = U("A")
		if Num(ctx.aHits) ~= 3 then skip("点睛：每回合至多额外攻击2次", "前三次攻击没有全部完成（完成 " .. Num(ctx.aHits) .. " 次）"); return end
		if not A or Num(Moves(A)) < 1 then skip("点睛：每回合至多额外攻击2次", "A 已没有移动力，无法区分是次数用完还是移动力用完"); return end
		local tgt = U("T1") or (ctx.t3ok and U("T3")) or nil
		if not tgt then skip("点睛：每回合至多额外攻击2次", "没有存活且已确认可攻击的靶子"); return end
		local r, w = CanOp(A, "ranged", tgt)
		check("点睛：第4次攻击不可用（每回合共3次）", r == "no", r .. " " .. w .. "，剩余移动 " .. tostring(Moves(A)))
		if #ctx.aLegal == 0 then skip("逍遥：攻击后可移动", "攻击前就没有可走的相邻格")
		else
			local any = false
			for _, i in ipairs(ctx.aLegal) do if CanMoveTo(A, Map.GetPlotByIndex(i)) then any = true; break end end
			check("逍遥：攻击后仍可移动", any, "攻击前可走 " .. #ctx.aLegal .. " 格，剩余移动 " .. tostring(Moves(A)))
		end
	end)
	-- B（无逍遥、无点睛）在 T2 控制区内：攻击后不能再攻击，也不能再移动
	add(function()
		local B = U("B")
		ctx.legal = {}
		if B then
			for dir = 0, 5 do
				local p = Map.GetAdjacentPlot(B:GetX(), B:GetY(), dir)
				if p and CanMoveTo(B, p) then ctx.legal[#ctx.legal + 1] = p:GetIndex() end
			end
		end
	end)
	attack("B", "T2", "ranged", "B(无点睛,控制区内) 远程", false, "bHits")
	add(function()
		local B, T2 = U("B"), U("T2")
		if Num(ctx.bHits) ~= 1 then skip("B 攻击后的限制", "B 的攻击没有完成"); return end
		if not B then check("B 攻击后仍在", false, "B 消失"); return end
		if T2 and Num(Moves(B)) >= 1 then
			local r, w = CanOp(B, "ranged", T2)
			check("无点睛：每回合只能攻击1次", r == "no", r .. " " .. w)
		else
			skip("无点睛：每回合只能攻击1次", T2 and "攻击后移动力已为 0" or "T2 已不在")
		end
		if #ctx.legal == 0 then skip("无逍遥：攻击后不可移动", "攻击前就没有可走的相邻格")
		else
			local any = false
			if Num(Moves(B)) > 0 then
				for _, i in ipairs(ctx.legal) do if CanMoveTo(B, Map.GetPlotByIndex(i)) then any = true; break end end
			end
			check("无逍遥：攻击后不可移动", not any, "攻击前可走 " .. #ctx.legal .. " 格，剩余移动 " .. tostring(Moves(B)))
		end
	end)
	-- 点睛阵亡原地重生改由下面的「点睛重生」组跨两回合核对（2026-12-02）
	local function cleanup(aborted, retry)
		Request("HSAT_Cleanup", { Done = retry and 0 or 1 })
	end
	return steps, cleanup
end

-- 7b. 点睛阵亡原地重生 -------------------------------------------------------
-- 2026-12-02：原先在攻击机制末尾当回合刷墨魉、晋升点睛、塞进 T2 控制区后近战送死，两局都超时
-- （上一局用 C、这一局新刷的 D：近战请求发出后没有任何战斗）；而第 1 回合建好的 A 在本回合挪位、
-- 再在它旁边刷靶子后近战正常。现改为跨两回合，送死那回合的条件与 A 一致：
--   第 N 回合：游戏端在首都附近刷点睛墨魉 DJ，本回合不动它（本组记「待重试」）
--   第 N+1 回合：先把 DJ 挪到 2 格内没有其他单位的空地，再在相邻格刷强敌（机械化步兵），
--   DJ 满血近战送死；核对原地生成带 1 次晋升、免维护、不涨价的新墨魉
local function DianjingSteps()
	local ctx, steps = {}, {}
	local function add(fn) steps[#steps + 1] = fn end
	local function Defer(why)
		log("INFO " .. why)
		if active then active.aborted = true; active.retry = true end
	end
	-- 送死前后的单位状态，判不过时写进 FAIL 详情
	local function Diag(d, e)
		if not d then return "墨魉已不在" end
		local parts = {
			"墨魉@" .. tostring(d:GetX()) .. "," .. tostring(d:GetY()),
			"移动 " .. tostring(Moves(d)) .. "/" .. tostring(S(function() return d:GetMaxMoves() end)),
			"剩余攻击 " .. tostring(S(function() return d:GetAttacksRemaining() end)),
			"伤害 " .. tostring(Damage(d)),
			"已进控制区 " .. tostring(S(function() return d:HasMovedIntoZOC() end)),
			"已结束操作 " .. tostring(opDone[d:GetID()] or 0),
		}
		if e then
			local idx = S(function() return Map.GetPlot(e:GetX(), e:GetY()):GetIndex() end)
			local reach = S(function()
				for _, i in ipairs(UnitManager.GetReachableTargets(d) or {}) do if i == idx then return "是" end end
				return "否"
			end, "读不到")
			parts[#parts + 1] = "强敌@" .. tostring(e:GetX()) .. "," .. tostring(e:GetY()) .. " 伤害 " .. tostring(Damage(e))
			parts[#parts + 1] = "可近战目标含强敌 " .. reach
		end
		return table.concat(parts, "，")
	end
	add(function()
		ctx.dj = BP("HSAT_DJ")
		local d = type(ctx.dj) == "number" and MyUnit(ctx.dj) or nil
		local prepTurn = BP("HSAT_DJ_TURN")
		if d and type(prepTurn) == "number" then
			if prepTurn < Game.GetCurrentGameTurn() then ctx.ready = true
			else Defer("点睛阵亡：点睛墨魉 " .. tostring(ctx.dj) .. " 本回合刚刷出，留到下回合送死") end
			return
		end
		ctx.seq = Request("HSAT_DJPrep")
		WaitFor(function() return Acked(ctx.seq) end, 300, "刷点睛墨魉")
	end)
	add(function()
		if ctx.ready then return end
		if BP("HSAT_RESULT") ~= "ok" then Abort("FAIL", "刷点睛墨魉", tostring(BP("HSAT_RESULT"))); return end
		if Num(BP("HSAT_DJ")) < 0 then Abort("SKIP", "点睛阵亡原地重生", "没有蛮族或自由城邦玩家（请开启蛮族）"); return end
		Defer("点睛阵亡：已在首都附近刷出点睛墨魉 " .. tostring(BP("HSAT_DJ")) .. "，下回合挪到空地、在旁边刷强敌后近战送死")
	end)
	add(function()
		ctx.seq = Request("HSAT_DJArena", { UnitID = ctx.dj })
		WaitFor(function() return Acked(ctx.seq) end, 300, "点睛阵亡场地")
	end)
	add(function()
		if BP("HSAT_RESULT") ~= "ok" then Abort("FAIL", "点睛阵亡场地", tostring(BP("HSAT_RESULT"))); return end
		ctx.enemy = BP("HSAT_ENEMY")
		if Num(ctx.enemy) < 0 then Abort("SKIP", "点睛阵亡原地重生", "没有蛮族或自由城邦玩家（请开启蛮族）"); return end
		ctx.e, ctx.x, ctx.y = BP("HSAT_DJ_E"), BP("HSAT_DJ_X"), BP("HSAT_DJ_Y")
		WaitFor(function()
			local d, e = MyUnit(ctx.dj), GetUnitOf(ctx.enemy, ctx.e)
			return d ~= nil and e ~= nil and d:GetX() == ctx.x and d:GetY() == ctx.y and Num(Moves(d)) >= 1
		end, 600, "界面看到挪好的点睛墨魉与相邻强敌")
	end)
	add(function()   -- 等挪位、刷强敌的事件回放完，移动力与伤害不再变
		WaitFor(Stable(function()
			local d = MyUnit(ctx.dj)
			return d and (tostring(Moves(d)) .. "/" .. tostring(Damage(d))) or "gone"
		end, 30), 300, "点睛墨魉状态稳定")
	end)
	add(function()
		local d, e = MyUnit(ctx.dj), GetUnitOf(ctx.enemy, ctx.e)
		if not (d and e) then Abort("FAIL", "点睛阵亡前提", "墨魉或强敌不在：" .. Diag(d, e)); return end
		log("INFO 点睛送死前：" .. Diag(d, e))
		local can, why = CanOp(d, "melee", e)
		if not check("点睛墨魉可以近战相邻强敌", can == "yes", can .. " " .. why .. "；" .. Diag(d, e)) then return end
		ctx.go, ctx.e0, ctx.frames = true, Damage(e), 0
		UnitManager.RequestOperation(d, OPS.melee.op, AtParams(e:GetX(), e:GetY(), OPS.melee.mods))
		-- 自己数帧：到点不在这里判超时，下一步带着单位状态再判
		WaitFor(function() ctx.frames = ctx.frames + 1; return MyUnit(ctx.dj) == nil or ctx.frames >= 900 end, 1000, "点睛墨魉战斗阵亡")
	end)
	add(function()
		if not ctx.go then return end
		local d, e = MyUnit(ctx.dj), GetUnitOf(ctx.enemy, ctx.e)
		ctx.died = d == nil
		local hit = "强敌伤害 " .. tostring(ctx.e0) .. " -> " .. tostring(e and Damage(e) or "已不在")
		check("点睛墨魉近战强敌后战斗阵亡", ctx.died,
			ctx.died and ("第 " .. ctx.frames .. " 帧消失，" .. hit) or (ctx.frames .. " 帧后仍在：" .. Diag(d, e) .. "，" .. hit))
	end)
	add(function()
		if not ctx.died then return end
		local known = {}
		for id in tostring(BP("HSAT_KNOWN_ML") or ""):gmatch("%d+") do known[tonumber(id)] = true end
		ctx.newborn = function(needInit)
			local _, player = LocalPlayer()
			for _, u in player:GetUnits():Members() do
				if ML and u:GetUnitType() == ML.Index and Alive(u) and not known[u:GetID()]
					and (not needInit or u:GetProperty("HSA_INIT") == 1) then return u end
			end
		end
		WaitFor(function() return ctx.newborn(true) ~= nil end, 300, "点睛原地重生墨魉完成初始化")
	end)
	add(function()
		if not ctx.died then return end
		local u = ctx.newborn(false)
		if not check("点睛阵亡后生成新墨魉", u ~= nil, u and ("#" .. u:GetID()) or "没找到") then return end
		check("点睛重生在原格(" .. ctx.x .. "," .. ctx.y .. ")", u:GetX() == ctx.x and u:GetY() == ctx.y, u:GetX() .. "," .. u:GetY())
		local exp = S(function() return u:GetExperience() end)
		local hasPromo = exp ~= nil and (Num(S(function() return exp:GetStoredPromotions() end, 0)) >= 1
			or Num(S(function() return exp:GetExperiencePoints() end, 0)) >= Num(S(function() return exp:GetExperienceForNextLevel() end, 1)))
		check("点睛重生自带初始1次晋升且免维护", u:GetProperty("HSA_FREE") == 1 and hasPromo,
			"HSA_FREE=" .. tostring(u:GetProperty("HSA_FREE")) .. " promo=" .. tostring(hasPromo))
		local cost0, cost1 = Num(BP("HSAT_RESPAWN_COST0")), UnitCost()
		if cost0 > 0 and cost1 then check("点睛重生不计入已生产单位造价递增", cost1 == cost0, cost0 .. " -> " .. cost1) end
		ctx.tagSeq = Request("HSAT_TagRespawn", { UnitID = u:GetID() })
		WaitFor(function() return Acked(ctx.tagSeq) end, 150, "标记重生单位")
	end)
	local function cleanup(aborted, retry)
		Request("HSAT_DJCleanup", { Done = retry and 0 or 1 })
	end
	return steps, cleanup
end

-- 8. 加速 / 落款 -------------------------------------------------------------
local function NetCost(base, city, row)
	if not IsSiLocal() then return base end
	local disc = city:GetProperty("HSA_WONDER_DISCOUNT_" .. row.BuildingType)
	return math.max(1, base - (disc or math.floor(base * 0.20 + 0.5)))
end
local function PanelCost(q, row)   -- 与单位面板 WonderCost 相同
	local c = S(function() return q:GetBuildingCost(row.Index) end)
	if type(c) == "number" and c > 0 then return c end
	return math.floor(Num(row.Cost) * SPEED + 0.5)
end
local function RushParams(u, city, row, site, override)
	local q = city:GetBuildQueue()
	local t = { UnitID = u:GetID(), Charges = Num(u:GetProperty("HSA_CHARGES")), Turn = Game.GetCurrentGameTurn(), CityID = city:GetID(), PlotID = site,
		WonderID = row.Index, Cost = q:GetBuildingCost(row.Index), Progress = q:GetBuildingProgress(row.Index), Revision = city:GetProperty("HSA_RUSH_REVISION") or 0 }
	for k, v in pairs(override or {}) do t[k] = v end
	return t
end
local function SignoffParams(u, city, row, site, finished)
	local q = city:GetBuildQueue()
	return { UnitID = u:GetID(), Charges = Num(u:GetProperty("HSA_CHARGES")), Turn = Game.GetCurrentGameTurn(), CityID = city:GetID(), PlotID = site,
		WonderID = row.Index, Cost = PanelCost(q, row), Progress = finished and 0 or q:GetBuildingProgress(row.Index),
		Finished = finished and 1 or 0, Revision = city:GetProperty("HSA_RUSH_REVISION") or 0 }
end
local function SumProp(plot, prefix) local n = 0; for _, y in ipairs(YIELDS) do n = n + Num(plot:GetProperty(prefix .. y.index)) end; return n end
-- 与原 mod UpdateCityYields 相同的落款发放：按城市汇总四分位/十分位后取整
local function SignoffPayout(city)
	local turn = Game.GetCurrentGameTurn()
	local q, t = {}, {}
	for _, p in ipairs(Plots(city)) do
		local w = S(function() return HSAWonderYields.WonderAt(p, city) end)
		if w and w >= 0 and HSAWonderYields.IsCompletedWonder(p, w, city) and p:GetProperty("HSA_SIGNOFF_WONDER") == w then
			for _, y in ipairs(YIELDS) do
				t[y.index] = (t[y.index] or 0) + Num(p:GetProperty("HSA_FINISHED_TY_" .. y.index))
				q[y.index] = (q[y.index] or 0) + 2 * Num(p:GetProperty("HSA_SIGNOFF_HY_" .. y.index))
			end
		end
	end
	local out = {}
	for _, y in ipairs(YIELDS) do
		out[y.index] = math.floor(((q[y.index] or 0) + turn % 4) / 4) + math.floor(((t[y.index] or 0) + turn % 10) / 10)
	end
	return out
end
local function CityBits(city)
	local cp = Map.GetPlot(city:GetX(), city:GetY())
	local t = {}
	for _, y in ipairs(YIELDS) do t[y.index] = Bits(cp, y.prefix, 20) end
	return t
end
local function Snapshot(city, site)
	local p = Map.GetPlotByIndex(site)
	local w = S(function() return HSAWonderYields.WonderAt(p, city) end)
	local tyBy = {}
	for _, y in ipairs(YIELDS) do tyBy[y.index] = Num(p:GetProperty("HSA_FINISHED_TY_" .. y.index)) end
	local cp = Map.GetPlot(city:GetX(), city:GetY())
	return {
		conv = Num(cp and cp:GetProperty("HSA_CONV_PART")),   -- 壤流不息：本城科技 10% 转粮/金/锤，取整前
		hy = SumProp(p, "HSA_SIGNOFF_HY_"), ty = SumProp(p, "HSA_FINISHED_TY_"), rolls = Num(p:GetProperty("HSA_FINISHED_ROLLS")),
		sy = Num(p:GetProperty("HSA_SIGNOFF_YIELDS")), credit = Num(city:GetProperty("HSA_SIGNOFF_PRODUCTION")),
		bits = CityBits(city), pay = SignoffPayout(city), complete = w ~= nil and HSAWonderYields.IsCompletedWonder(p, w, city),
		tyBy = tyBy, lines = w and S(function() return HSAWonderYields.Details(p, nil, w) end) or nil,
	}
end
-- 已确认的顺序屏障：等一个空请求回来，前面发出的请求必已处理
local function Barrier(ctx, label)
	ctx.bseq = Request("HSAT_Ping")
	WaitFor(function() return Acked(ctx.bseq) end, 300, label .. "（等请求处理完）")
end
local function PlaceMoliang(ctx, site, role)
	local p = Map.GetPlotByIndex(site)
	ctx.cost0 = UnitCost()
	ctx.seq = Request("HSAT_PlaceMoliang", { X = p:GetX(), Y = p:GetY(), Role = role })
	WaitFor(function() return Acked(ctx.seq) end, 600, "在施工格放置墨魉")
end
local function AddAfterPlace(add, ctx, site)
	add(function()
		if BP("HSAT_RESULT") ~= "ok" then Abort("FAIL", "在施工格放置墨魉", tostring(BP("HSAT_RESULT"))); return end
		ctx.uid = BP("HSAT_PLACED")
		WaitFor(function()
			local uu = MyUnit(ctx.uid)
			return uu ~= nil and uu:GetProperty("HSA_INIT") == 1 and Num(uu:GetProperty("HSA_G_BASE")) == 1
		end, 600, "原 mod 初始化新墨魉（HSA_INIT / HSA_G_BASE）")
	end)
	add(function()
		local u = MyUnit(ctx.uid)
		local p = Map.GetPlotByIndex(site)
		if not u then Abort("FAIL", "在施工格放置墨魉", "看板上没有新单位"); return end
		if not check("墨魉站在施工格上", u:GetX() == p:GetX() and u:GetY() == p:GetY(), u:GetX() .. "," .. u:GetY() .. " 应为 " .. p:GetX() .. "," .. p:GetY()) then Abort(nil); return end
	end)
end
local function SetCharges(ctx, n)
	ctx.seq = Request("HSAT_SetCharges", { UnitID = ctx.uid, Charges = n })
	WaitFor(function() local u = MyUnit(ctx.uid); return Acked(ctx.seq) and u ~= nil and Num(u:GetProperty("HSA_CHARGES")) == n end, 300, "设置建造次数为 " .. n)
end
local function CostProbe(ctx, city, row)
	ctx.seq = Request("HSAT_CostProbe", { CityID = city:GetID(), WonderID = row.Index })
	WaitFor(function() return Acked(ctx.seq) end, 300, "读取结算用造价")
end
local function Unchanged(ctx, city, row, label, extra)
	local q = city:GetBuildQueue()
	local p1, r1 = q:GetBuildingProgress(row.Index), city:GetProperty("HSA_RUSH_REVISION") or 0
	check(label, p1 == ctx.p0 and r1 == ctx.r0 and (extra == nil or extra()), "进度 " .. ctx.p0 .. " -> " .. p1 .. "，修订号 " .. ctx.r0 .. " -> " .. r1)
end
local function WonderState(city, row, site)
	local p = Map.GetPlotByIndex(site)
	if S(function() return city:GetBuildings():HasBuilding(row.Index) end, false) or (HAS_HWY and HSAWonderYields.IsCompletedWonder(p, row.Index, city)) then return "complete" end
	local q = city:GetBuildQueue()
	local cost, prog = S(function() return q:GetBuildingCost(row.Index) end), S(function() return q:GetBuildingProgress(row.Index) end)
	if type(cost) ~= "number" or type(prog) ~= "number" then return "unknown" end
	if prog >= cost then return "paid" end
	return "unpaid"
end

local function E12Steps()
	local ctx, steps = {}, {}
	local function add(fn) steps[#steps + 1] = fn end
	local okSel, city, row, site = pcall(WonderInProduction)
	local function q() return city:GetBuildQueue() end
	local function mark() ctx.p0, ctx.r0 = q():GetBuildingProgress(row.Index), city:GetProperty("HSA_RUSH_REVISION") or 0 end
	add(function()
		if not okSel then Abort("FAIL", "查找在建奇观", tostring(city)); return end
		if not city then Abort("SKIP", "加速与落款", "没有城市在建已放置的世界奇观", true); return end
		if not HAS_HWY then Abort("SKIP", "加速与落款", "收益模块没载入"); return end
		log("INFO 测试奇观 " .. row.BuildingType .. " @" .. Map.GetPlotByIndex(site):GetX() .. "," .. Map.GetPlotByIndex(site):GetY() .. " 城市 " .. CityName(city))
		CostProbe(ctx, city, row)
	end)
	add(function()
		if BP("HSAT_RESULT") ~= "ok" then Abort("FAIL", "读取结算用造价", tostring(BP("HSAT_RESULT"))); return end
		ctx.costG = BP("HSAT_COST_G")
		local costUI = q():GetBuildingCost(row.Index)
		if ctx.costG ~= costUI then warn("面板用的造价与结算用的造价不同", "面板 " .. tostring(costUI) .. " / 结算 " .. tostring(ctx.costG)) end
		PlaceMoliang(ctx, site, "RUSH")
	end)
	AddAfterPlace(add, ctx, site)
	add(function()
		local u = MyUnit(ctx.uid)
		ctx.ch = Num(u:GetProperty("HSA_CHARGES"))
		check("新墨魉自带 1 次建造次数", ctx.ch == 1, ctx.ch)
		local c1 = UnitCost()
		if ctx.cost0 and c1 then check("脚本创建（与赠送同法）的墨魉不使造价上涨", c1 == ctx.cost0, ctx.cost0 .. " -> " .. c1) end
		ctx.state0 = WonderState(city, row, site)
		if ctx.state0 ~= "unpaid" then
			skip("加速的正反用例", "奇观当前状态为「" .. ctx.state0 .. "」，加速只在尚欠生产力时可用")
			ctx.skipRush = true; return
		end
		if ctx.ch < 1 then Abort("FAIL", "加速测试前提", "新墨魉没有建造次数"); return end
		mark()
		SendMod("HSA_MoliangRush", RushParams(u, city, row, site, { Charges = ctx.ch + 5 }))
		Barrier(ctx, "次数不符的加速请求")
	end)
	add(function()
		if ctx.skipRush then return end
		Unchanged(ctx, city, row, "惩罚：次数与面板不符的加速请求被拒")
		-- 不在施工格：用 A，且 A 必须站在同一城市的另一格上
		local A = MyUnit(BP("HSAT_UNIT_A"))
		local pa = A and Map.GetPlot(A:GetX(), A:GetY())
		local ca = pa and Cities.GetPlotPurchaseCity(pa)
		if A and pa:GetIndex() ~= site and ca and ca:GetID() == city:GetID() and Num(A:GetProperty("HSA_CHARGES")) > 0 then
			ctx.aCh = Num(A:GetProperty("HSA_CHARGES"))
			mark()
			SendMod("HSA_MoliangRush", RushParams(A, city, row, pa:GetIndex()))
			ctx.offsite = true
			Barrier(ctx, "不在施工格的加速请求")
		else
			skip("惩罚：不在施工格时加速被拒", "A 不在同一城市的其他格上，或没有次数")
		end
	end)
	add(function()
		if ctx.skipRush then return end
		if ctx.offsite then
			local A = MyUnit(BP("HSAT_UNIT_A"))
			Unchanged(ctx, city, row, "惩罚：不在施工格的加速请求被拒", function() return A ~= nil and Num(A:GetProperty("HSA_CHARGES")) == ctx.aCh end)
		end
		SetCharges(ctx, 0)
	end)
	add(function()
		if ctx.skipRush then return end
		mark()
		SendMod("HSA_MoliangRush", RushParams(MyUnit(ctx.uid), city, row, site))
		Barrier(ctx, "0 次的加速请求")
	end)
	add(function()
		if ctx.skipRush then return end
		Unchanged(ctx, city, row, "惩罚：建造次数为 0 时加速被拒")
		SetCharges(ctx, ctx.ch)
	end)
	add(function()   -- 正常加速
		if ctx.skipRush then return end
		if WonderState(city, row, site) ~= "unpaid" then skip("正常加速", "奇观已不再欠生产力"); ctx.skipRush = true; return end
		mark()
		local cost = q():GetBuildingCost(row.Index)
		ctx.net = NetCost(cost, city, row)
		ctx.want = math.min(math.floor(ctx.net * RUSH_PCT / 100 + 0.5), cost - ctx.p0)
		if ctx.want <= 0 then skip("正常加速", "按公式本次加速量为 0"); ctx.skipRush = true; return end
		SendMod("HSA_MoliangRush", RushParams(MyUnit(ctx.uid), city, row, site))
		WaitFor(function() return (city:GetProperty("HSA_RUSH_REVISION") or 0) ~= ctx.r0 end, 300, "加速生效（修订号变化）")
	end)
	add(function() if not ctx.skipRush then Wait(20) end end)
	add(function()
		if not ctx.skipRush then
			local st = WonderState(city, row, site)
			if st == "complete" then
				skip("加速量", "加速让奇观当场建成，按完工状态核对，不比较已出队建筑的进度")
			else
				local d = q():GetBuildingProgress(row.Index) - ctx.p0
				check("加速 = 折后造价 " .. RUSH_PCT .. "% = " .. ctx.want, d == ctx.want, "实际 +" .. d .. "（折后造价 " .. ctx.net .. "）")
			end
			local u = MyUnit(ctx.uid)
			check("加速消耗 1 次", u ~= nil and Num(u:GetProperty("HSA_CHARGES")) == ctx.ch - 1, u and u:GetProperty("HSA_CHARGES"))
		end
		-- 施工中落款：按结算用造价算需要的次数，再多给 3 次溢出
		ctx.st = WonderState(city, row, site)
		if ctx.st == "complete" or ctx.st == "unknown" then
			skip("施工中落款", "奇观状态为「" .. ctx.st .. "」，改由「已完工落款」测试")
			ctx.skipSign = true; return
		end
		local prog = q():GetBuildingProgress(row.Index)
		ctx.cost = Num(ctx.costG)
		ctx.remaining = ctx.cost - prog
		ctx.per = NetCost(ctx.cost, city, row) * 7.5 / 100
		if ctx.remaining > 0 then
			ctx.needed = math.max(1, math.ceil((ctx.remaining - 0.5) / ctx.per - 1e-9))
			ctx.K = ctx.needed + 3
		else
			ctx.needed, ctx.K = 0, 3
		end
		SetCharges(ctx, ctx.K)
	end)
	add(function()
		if ctx.skipSign then return end
		ctx.before = Snapshot(city, site)
		log(string.format("INFO 施工中落款：结算造价 %d，剩余 %d，每次 %.2f，需要 %d 次，给 %d 次", ctx.cost, ctx.remaining, ctx.per, ctx.needed, ctx.K))
		SendMod("HSA_MoliangSignoff", SignoffParams(MyUnit(ctx.uid), city, row, site, false))
		WaitFor(function()
			local p = Map.GetPlotByIndex(site)
			return MyUnit(ctx.uid) == nil and (SumProp(p, "HSA_SIGNOFF_HY_") ~= ctx.before.hy or Num(city:GetProperty("HSA_SIGNOFF_PRODUCTION")) ~= ctx.before.credit)
		end, 3600, "施工中落款结算")
	end)
	add(function() if not ctx.skipSign then Wait(30) end end)
	add(function()
		local credit = 0
		if not ctx.skipSign then
			local after = Snapshot(city, site)
			check("落款后墨魉隐退", MyUnit(ctx.uid) == nil and not MoliangIDs()[ctx.uid], "单位#" .. tostring(ctx.uid))
			check("溢出 3 次 -> 3 份 +0.5", after.hy - ctx.before.hy == 3, after.hy - ctx.before.hy)
			check("施工中落款不增加六项固定产出", after.sy == ctx.before.sy, after.sy - ctx.before.sy)
			local refund
			if ctx.remaining > 0 then
				local doneNow = after.complete or q():GetBuildingProgress(row.Index) >= ctx.cost or S(function() return city:GetBuildings():HasBuilding(row.Index) end, false)
				check("落款补足造价", doneNow, "进度 " .. tostring(S(function() return q():GetBuildingProgress(row.Index) end)) .. "/" .. ctx.cost)
				refund = math.max(0, math.floor(ctx.per * ctx.needed + 0.5) - ctx.remaining) + math.floor(ctx.cost * 3 / 100 + 0.5)
			else
				refund = math.floor(ctx.cost * 3 / 100 + 0.5)
			end
			credit = after.credit - ctx.before.credit
			check("返还 = 多出的生产力 + 原造价 1% x 3 = " .. refund, credit == refund, credit)
			if after.complete and not ctx.before.complete then
				local p, diff = Map.GetPlotByIndex(site), {}
				for _, y in ipairs(YIELDS) do
					if y.key ~= "FOOD" and y.key ~= "PRODUCTION" then
						local kept = Num(p:GetProperty("HSA_WRET_" .. y.index))
						local want = (after.pay[y.index] - ctx.before.pay[y.index]) + kept
						local note = ""
						if y.key == "GOLD" then
							-- 2026-12-02：奇观建成让本城科技 +2%，10% 转化的金取整后可能多 1（实测 GOLD +3 应 +2）
							local dc = math.floor(after.conv + 0.5) - math.floor(ctx.before.conv + 0.5)
							want = want + dc
							note = string.format("（科技转金 %.2f -> %.2f，取整差 %d）", ctx.before.conv, after.conv, dc)
						end
						local got = after.bits[y.index] - ctx.before.bits[y.index]
						if got ~= want then diff[#diff + 1] = y.key .. " +" .. got .. " 应 +" .. want .. note end
					end
				end
				check("落款当场的城市脚本收益与溢出、地块继承之和一致（金/科/文/信）", #diff == 0, table.concat(diff, "; "))
			else
				skip("落款当场的城市收益", "奇观要到回合结束才建成，收益改由「已完工落款」核对")
			end
		end
		ctx.seq = Request("HSAT_Mark", { Key = "HSAT_E12_DONE", Value = Game.GetCurrentGameTurn(), K2 = "HSAT_SIGN_WONDER", V2 = row.Index,
			K3 = "HSAT_SIGN_CITY", V3 = city:GetID(), K4 = "HSAT_E12_CREDIT", V4 = credit })
		WaitFor(function() return Acked(ctx.seq) end, 300, "记录完成")
	end)
	return steps
end

local turnBeginProduction = {}
local function CompletedWonderTarget()
	local _, player = LocalPlayer()
	local wantW, wantC = BP("HSAT_SIGN_WONDER"), BP("HSAT_SIGN_CITY")
	for _, city in player:GetCities():Members() do
		for _, p in ipairs(Plots(city)) do
			local w = S(function() return HSAWonderYields.WonderAt(p, city) end)
			if w and w >= 0 and HSAWonderYields.IsCompletedWonder(p, w, city) and (wantW == nil or (w == wantW and city:GetID() == wantC)) then
				return city, GameInfo.Buildings[w], p:GetIndex()
			end
		end
	end
end
local function CurrentItemProgress(q)
	local h = S(function() return q:GetCurrentProductionTypeHash() end, 0)
	if not h or h == 0 then return nil end
	local b, u, d, pr = GameInfo.Buildings[h], GameInfo.Units[h], GameInfo.Districts[h], GameInfo.Projects[h]
	if b then return S(function() return q:GetBuildingProgress(b.Index) end) end
	if u then return S(function() return q:GetUnitProgress(u.Index) end) end
	if d then return S(function() return q:GetDistrictProgress(d.Index) end) end
	if pr then return S(function() return q:GetProjectProgress(pr.Index) end) end
end
local function E3Steps()
	local ctx, steps = {}, {}
	local function add(fn) steps[#steps + 1] = fn end
	local K = 30   -- 30 次溢出：必有一项收益至少 5 次（10 个十分位），当期发放必有变化
	local okSel, city, row, site = pcall(CompletedWonderTarget)
	add(function()
		if not okSel then Abort("FAIL", "查找已完工奇观", tostring(city)); return end
		if not city then Abort("SKIP", "已完工落款", "还没有可用的己方已建成世界奇观", true); return end
		log("INFO 已完工落款：" .. row.BuildingType .. " 城市 " .. CityName(city))
		-- 2026-12-02：先等一个空请求回来再读返还记录。上一局游戏端已投入 +12（Lua.log 有 Sign Off refund），
		-- 界面端紧接着读到的城市属性还是旧值，判成了 FAIL。
		Barrier(ctx, "已完工落款：读返还记录前同步")
	end)
	add(function()
		-- 上回合施工中落款的返还：本回合开始时有生产项目就应投入，没有就应原样保留
		local e12 = BP("HSAT_E12_DONE")
		local e12credit = Num(BP("HSAT_E12_CREDIT"))
		if e12 and BP("HSAT_SIGN_CITY") == city:GetID() and e12credit > 0 then
			if Game.GetCurrentGameTurn() ~= e12 + 1 then
				skip("上回合落款返还的去向", "不是施工中落款后的下一回合")
			else
				-- 2026-12-01：以游戏端 ApplySignoffProduction 记下的投入为准。界面端回合开始的快照可能晚于它：
				-- 返还已把当时的项目直接补完、队列已空，快照就会误判成「没有生产项目」（上一局：余额 0 记了 FAIL）。
				local credit = Num(city:GetProperty("HSA_SIGNOFF_PRODUCTION"))
				local appliedTurn = Num(city:GetProperty("HSA_SIGNOFF_APPLIED_TURN"))
				local applied = Num(city:GetProperty("HSA_SIGNOFF_APPLIED_AMOUNT"))
				local tb = turnBeginProduction[city:GetID()]
				if appliedTurn == Game.GetCurrentGameTurn() then
					check("上回合落款返还 " .. e12credit .. " 已在本回合开始投入当时的生产项目", credit == 0 and applied == e12credit,
						"投入 " .. applied .. "，余额 " .. credit .. "，界面端快照" .. (tb and tb.has and ("有项目，进度 " .. tostring(tb.prog)) or "没有项目"))
				elseif tb and tb.has then
					check("本回合开始时有生产项目：返还 " .. e12credit .. " 应已投入", false, "游戏端本回合没有投入，余额 " .. credit)
				elseif tb then
					check("本回合开始时没有生产项目：返还 " .. e12credit .. " 应原样保留", credit == e12credit, "余额 " .. credit)
				end
			end
		end
		CostProbe(ctx, city, row)
	end)
	add(function()
		if BP("HSAT_RESULT") ~= "ok" then Abort("FAIL", "读取结算用造价", tostring(BP("HSAT_RESULT"))); return end
		ctx.costG = Num(BP("HSAT_COST_G"))
		PlaceMoliang(ctx, site, "FSIGN")
	end)
	AddAfterPlace(add, ctx, site)
	add(function()
		local c1 = UnitCost()
		if ctx.cost0 and c1 then check("脚本创建（与赠送同法）的墨魉不使造价上涨", c1 == ctx.cost0, ctx.cost0 .. " -> " .. c1) end
		SetCharges(ctx, K)
	end)
	add(function()
		ctx.before = Snapshot(city, site)
		SendMod("HSA_MoliangSignoff", SignoffParams(MyUnit(ctx.uid), city, row, site, true))
		WaitFor(function()
			return MyUnit(ctx.uid) == nil and SumProp(Map.GetPlotByIndex(site), "HSA_FINISHED_TY_") ~= ctx.before.ty
		end, 600, "已完工落款结算")
	end)
	add(function() Wait(30) end)
	add(function()
		local after = Snapshot(city, site)
		check("已完工落款后墨魉隐退", MyUnit(ctx.uid) == nil and not MoliangIDs()[ctx.uid], "单位#" .. tostring(ctx.uid))
		check("已完工落款 " .. K .. " 次 -> 每次 +0.2，共 " .. (2 * K) .. " 个十分位", after.ty - ctx.before.ty == 2 * K, after.ty - ctx.before.ty)
		check("已完工落款计 " .. K .. " 次溢出", after.rolls - ctx.before.rolls == K, after.rolls - ctx.before.rolls)
		local wantRefund = math.floor(ctx.costG * K / 100 + 0.5)
		check("已完工落款返还 = 原造价 1% x " .. K .. " = " .. wantRefund, after.credit - ctx.before.credit == wantRefund, after.credit - ctx.before.credit)
		local diff, moved = {}, 0
		for _, y in ipairs(YIELDS) do
			local want = after.pay[y.index] - ctx.before.pay[y.index]
			local got = after.bits[y.index] - ctx.before.bits[y.index]
			moved = moved + got
			if got ~= want then diff[#diff + 1] = y.key .. " +" .. got .. " 应 +" .. want end
		end
		check("城市脚本收益的变化 = 按十分位相位本回合应发的量（六项）", #diff == 0, table.concat(diff, "; "))
		check("落款当期确实发放了收益（至少一项增加）", moved > 0, "六项合计 +" .. moved)
		local g0, g1, d2 = ParseLines(ctx.before.lines), ParseLines(after.lines), {}
		for _, y in ipairs(YIELDS) do
			local want = (after.tyBy[y.index] - ctx.before.tyBy[y.index]) / 10
			local got = (g1[y.index] or 0) - (g0[y.index] or 0)
			if math.abs(got - want) > 1e-6 then d2[#d2 + 1] = y.key .. " 提示+" .. got .. " 应+" .. want end
		end
		check("奇观提示框的数字随落款同步增加", #d2 == 0 and after.lines ~= nil, table.concat(d2, "; "))
		ctx.seq = Request("HSAT_Mark", { Key = "HSAT_E3_DONE", Value = Game.GetCurrentGameTurn() })
		WaitFor(function() return Acked(ctx.seq) end, 300, "记录完成")
	end)
	return steps
end

-- 回合挂载 -------------------------------------------------------------------
local function OnTurnBegin()
	if not IsHSLocal() then return end
	local ok, err = pcall(function()
		local _, player = LocalPlayer()
		local turn = Game.GetCurrentGameTurn()
		turnBeginProduction = {}
		for _, city in player:GetCities():Members() do
			local q = city:GetBuildQueue()
			local h = S(function() return q:GetCurrentProductionTypeHash() end, 0)
			turnBeginProduction[city:GetID()] = { has = h ~= nil and h ~= 0, prog = CurrentItemProgress(q) }
		end
		RunGroup("收益排版", LayoutChecks)
		local setup = BP("HSAT_SETUP_TURN")
		if setup and turn >= setup + 1 and not statsDone then RunGroup("单位属性", UnitStats) end
		RunGroup("奇观进度抵扣", DiscountProgress)
		RunGroup("墨魉造价", CostCheck)
		if not Events.PlayerTurnActivated then RunGroup("专业区域惩罚", EvaluateDistrict) end
		if setup and turn >= setup + 1 and not queued.buy then QueueSuite("buy", "墨魉造价", PurchaseSteps) end
		if setup and turn >= setup + 2 and BP("HSAT_ATTACK_DONE") == nil and not queued.attack then QueueSuite("attack", "攻击机制", AttackSteps) end
		if setup and turn >= setup + 2 and BP("HSAT_DJ_DONE") == nil and not queued.dj then QueueSuite("dj", "点睛重生", DianjingSteps) end
		local okW, wcity = pcall(WonderInProduction)
		if not okW then cur = "加速与施工中落款"; check("查找在建奇观", false, tostring(wcity)) end
		if setup and BP("HSAT_E12_DONE") == nil and not queued.e12 and okW and wcity then QueueSuite("e12", "加速与施工中落款", E12Steps) end
		local e12 = BP("HSAT_E12_DONE")
		local e12Pending = e12 == nil and okW and wcity ~= nil
		local okC, ccity = pcall(CompletedWonderTarget)
		if not okC then cur = "已完工落款"; check("查找已完工奇观", false, tostring(ccity)) end
		if setup and BP("HSAT_E3_DONE") == nil and not queued.e3 and not e12Pending and (e12 == nil or turn > e12) and okC and ccity then
			QueueSuite("e3", "已完工落款", E3Steps)
		end
	end)
	if not ok then cur = "未分组"; check("回合开始调度", false, err) end
	Status("回合 " .. Game.GetCurrentGameTurn() .. " 开始")
end

local distEvalTurn = -1
local function OnTurnActivated(playerID, isFirstTimeThisTurn)
	if playerID ~= Game.GetLocalPlayer() or not isFirstTimeThisTurn then return end
	if not IsHSLocal() then return end
	local turn = Game.GetCurrentGameTurn()
	if distEvalTurn == turn then return end
	distEvalTurn = turn
	EnsureVisible()
	RunGroup("专业区域惩罚", EvaluateDistrict)
	Status("回合 " .. turn .. " 激活")
end

if Events.LoadScreenClose then Events.LoadScreenClose.Add(function() EnsureVisible(); if IsHSLocal() then RunGroup("文本格式", TextChecks) end end) end
if Events.LoadGameViewStateDone then Events.LoadGameViewStateDone.Add(EnsureVisible) end
if Events.LocalPlayerTurnBegin then Events.LocalPlayerTurnBegin.Add(function() EnsureVisible(); OnTurnBegin() end) else log("ERROR 没有 Events.LocalPlayerTurnBegin") end
if Events.PlayerTurnActivated then Events.PlayerTurnActivated.Add(OnTurnActivated) else log("WARN 没有 Events.PlayerTurnActivated，专业区域惩罚将退回 LocalPlayerTurnBegin") end
if Events.LocalPlayerTurnEnd then
	Events.LocalPlayerTurnEnd.Add(function() if IsHSLocal() then RunGroup("专业区域惩罚", RecordDistrict) end end)
end
EnsureVisible()
ContextPtr:SetUpdate(OnUpdate)
log("loaded " .. VERSION)
