-- 宏山科学院 自检 · 游戏端脚本（仅测试用）  selftest-8
-- 输出以 "HSATEST: " 开头写入 Lua.log。
-- 与界面端 UI/HSAT_UI.lua 的交接：界面端用 EXECUTE_SCRIPT 发请求（OnStart = HSAT_*，带 Seq），
-- 本脚本处理后把结果写在首都市中心地块的属性上（下称「看板」）：先写 HSAT_RESULT，再写 HSAT_ACK = Seq。
-- 每组检查单独捕获错误（出错记 FAIL）；不满足前提的用例记 SKIP 并写明原因，不会空过。
-- 回合检查在原 mod 完成本回合处理之后进行；原 mod 没处理时只记时序失败，不拿旧状态做精确断言。
-- 载入画面关闭后查宏山主脚本是否跑到了末尾（ExposedMembers.HSA_GAMEPLAY_LOADED）。2026-12-03 主脚本
-- 因寄存器超限整个没载入，自检却全是 PASS，所以加了这一组。

local VERSION = "selftest-13"
-- 引擎的 print 会把消息当 printf 格式串：「1% x 3」里的「% x」被吃成十六进制乱码，「70% =」丢掉「% 」。所以 % 先写成 %%。
local function log(s) print((("HSATEST: " .. tostring(s)):gsub("%%", "%%%%"))) end
local function S(fn, fb) local ok, r = pcall(fn); if ok and r ~= nil then return r end; return fb end
local function idx(tbl, t) local r = GameInfo[tbl] and GameInfo[tbl][t]; return r and r.Index end
local function Num(v) return tonumber(v) or 0 end

-- 计数与分组 ----------------------------------------------------------------
local total = { PASS = 0, FAIL = 0, SKIP = 0, WARN = 0 }
local groups, ORDER = {}, {}
local function G(name)
	local g = groups[name]
	if not g then
		g = { state = "未运行", PASS = 0, FAIL = 0, SKIP = 0, WARN = 0 }
		groups[name] = g; ORDER[#ORDER + 1] = name
	end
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
	return ok
end
local function Status(tag)
	local parts = {}
	for _, n in ipairs(ORDER) do
		local g = groups[n]
		parts[#parts + 1] = string.format("%s=%s(P%d F%d S%d W%d)", n, g.state, g.PASS, g.FAIL, g.SKIP, g.WARN)
	end
	log(string.format("STATUS 游戏端 %s | PASS %d FAIL %d SKIP %d WARN %d | %s", tag or "",
		total.PASS, total.FAIL, total.SKIP, total.WARN, table.concat(parts, "  ")))
end
for _, n in ipairs({ "数据库", "主脚本载入", "场景搭建", "回合时序", "开局换墨魉", "晋升与建造次数", "缘缘庄", "城市脚本收益",
		"奇观抵扣", "奇观尤里卡鼓舞", "金字塔次数", "造价记账", "界面请求" }) do G(n) end

-- 常量与工具 ----------------------------------------------------------------
local CIV = "CIVILIZATION_HONGSHAN_ACADEMY"
local UNIT_ML = idx("Units", "UNIT_HONGSHAN_MOLIANG")
local ML_HASH = GameInfo.Units["UNIT_HONGSHAN_MOLIANG"] and GameInfo.Units["UNIT_HONGSHAN_MOLIANG"].Hash
local UNIT_WARRIOR = idx("Units", "UNIT_WARRIOR")
local YYZ = idx("Districts", "DISTRICT_HONGSHAN_YUANYUAN")
local WONDER_DISTRICT = idx("Districts", "DISTRICT_WONDER")
local PYRAMIDS = idx("Buildings", "BUILDING_PYRAMIDS")
local FEUDALISM = idx("Civics", "CIVIC_FEUDALISM")
local URBANIZATION = idx("Civics", "CIVIC_URBANIZATION")
local YIELDS = {}
for _, y in ipairs({ { "FOOD", "HSA_Y_FOOD" }, { "PRODUCTION", "HSA_Y_PROD" }, { "GOLD", "HSA_Y_GOLD" },
		{ "SCIENCE", "HSA_Y_SCI" }, { "CULTURE", "HSA_Y_CULT" }, { "FAITH", "HSA_Y_FAITH" } }) do
	local i = idx("Yields", "YIELD_" .. y[1])
	if i then YIELDS[#YIELDS + 1] = { key = y[1], index = i, prefix = y[2] } end
end
local function YieldIndex(key) for _, y in ipairs(YIELDS) do if y.key == key then return y.index end end end
local SPEED = 1
pcall(function() SPEED = GameInfo.GameSpeeds[GameConfiguration.GetGameSpeedType()].CostMultiplier / 100 end)

local function IsHS(pid)
	if type(pid) ~= "number" or pid < 0 then return false end
	local c = PlayerConfigurations[pid]
	return c ~= nil and c:GetCivilizationTypeName() == CIV
end
local function IsHumanHS(pid) return IsHS(pid) and Players[pid] ~= nil and S(function() return Players[pid]:IsHuman() end, false) == true end
local function IsSi(pid)
	local c = PlayerConfigurations[pid]
	return c ~= nil and c:GetLeaderTypeName() == "LEADER_HONGSHAN_SI"
end
local function Bits(obj, prefix, n)
	local v = 0
	for b = 0, n - 1 do
		if Num(obj:GetProperty(prefix .. "_B" .. b)) >= 1 then v = v + 2 ^ b end
	end
	return v
end
local function CityName(c) return S(function() return Locale.Lookup(c:GetName()) end, tostring(c:GetName())) end
local function Capital(player) return S(function() return player:GetCities():GetCapitalCity() end) end
local function Board(player)
	local cap = Capital(player)
	return cap and Map.GetPlot(cap:GetX(), cap:GetY()), cap
end
local function SetBoard(player, key, value) local b = Board(player); if b then b:SetProperty(key, value) end end
local function GetBoard(player, key) local b = Board(player); return b and b:GetProperty(key) end
local function EraLevel()
	local e = S(function() return Game.GetEras():GetCurrentEra() end, 0)
	if e < 0 then e = 0 end
	return e + 1
end
local function Alive(u) return u ~= nil and not S(function() return u:IsDelayedDeath() end, false) end
local function FindUnit(pid, id)
	if type(id) ~= "number" or id < 0 then return nil end
	local u = S(function() return Players[pid]:GetUnits():FindID(id) end)
	if Alive(u) then return u end
end
local function UnitsOn(plot)
	local list = {}
	local ok = pcall(function()
		local units = Map.GetUnitsAt(plot)
		if units then
			for u in units:Units() do if Alive(u) then list[#list + 1] = u end end
		end
	end)
	if not ok or #list == 0 then
		pcall(function() for _, u in ipairs(Units.GetUnitsInPlot(plot)) do if Alive(u) then list[#list + 1] = u end end end)
	end
	return list
end
local function IsMilitary(u)
	local row = GameInfo.Units[u:GetType()]
	return row ~= nil and (Num(row.Combat) > 0 or Num(row.RangedCombat) > 0 or Num(row.Bombard) > 0)
end
local function Dist(x1, y1, x2, y2) return Map.GetPlotDistance(x1, y1, x2, y2) end
local function IsOpen(p)   -- 平地、无地貌：不挡视线
	return p ~= nil and not p:IsWater() and not p:IsMountain() and not S(function() return p:IsHills() end, true)
		and S(function() return p:GetFeatureType() end, 0) < 0 and not p:IsNaturalWonder()
end
local function IsFree(p)   -- 可以放单位的空陆地
	return p ~= nil and not p:IsWater() and not p:IsMountain() and not p:IsNaturalWonder()
		and S(function() return p:GetDistrictType() end, 0) < 0 and S(function() return p:GetWonderType() end, -1) < 0
		and #UnitsOn(p) == 0
end
-- 在 (cx,cy) 周围 radius 内找满足 pred 的空地；满足 strict 的优先，同级里平地无地貌优先
local function Pick(cx, cy, radius, pred, avoid, strict)
	local tiers = { {}, {}, {}, {} }
	for dx = -radius, radius do
		for dy = -radius, radius do
			local p = Map.GetPlot(cx + dx, cy + dy)
			if p and not (avoid and avoid[p:GetIndex()]) and IsFree(p) and pred(p) then
				local s = strict ~= nil and strict(p)
				local tier = (s and IsOpen(p)) and 1 or (s and 2) or (IsOpen(p) and 3) or 4
				local t = tiers[tier]; t[#t + 1] = p
			end
		end
	end
	for _, t in ipairs(tiers) do if t[1] then return t[1] end end
end
local function HasPromo(u, key)
	local i = idx("UnitPromotions", "PROMOTION_HSA_" .. key)
	return i ~= nil and S(function() return u:GetExperience():HasPromotion(i) end, false) == true
end
local function AbilityCount(u, a) return Num(S(function() return u:GetAbility():GetAbilityCount(a) end, 0)) end
local function Moliangs(player)
	local t = {}
	if not player then return t end
	local units = S(function() return player:GetUnits() end)
	if not units then return t end
	pcall(function()
		for _, u in units:Members() do
			if u:GetType() == UNIT_ML and Alive(u) then t[#t + 1] = u end
		end
	end)
	return t
end
local function IsDistrictComplete(d) local v = S(function() return d:IsComplete() end, false); return v == true or v == 1 end
local function IsDistrictPillaged(d) return S(function() return d:IsPillaged() end, false) == true end
local function CityPlots(city)
	local list = {}
	local ok, plots = pcall(function() return city:GetOwnedPlots() end)
	if ok and type(plots) == "table" then
		for _, p in pairs(plots) do
			if type(p) == "number" then p = Map.GetPlotByIndex(p) end
			if p then list[#list + 1] = p end
		end
	end
	if #list == 0 then
		pcall(function() for _, i in ipairs(Map.GetCityPlots():GetPurchasedPlots(city)) do list[#list + 1] = Map.GetPlotByIndex(i) end end)
	end
	return list
end
-- 与原 mod 相同的三级区域枚举回退（和而不同下 CityDistricts:Members() 可能出错）
local function DistrictsOf(city)
	local list = {}
	if pcall(function() for _, d in city:GetDistricts():Members() do list[#list + 1] = d end end) then return list, "城市区域" end
	list = {}
	local cid, owner = city:GetID(), Players[city:GetOwner()]
	if owner and pcall(function()
		for _, d in owner:GetDistricts():Members() do
			local c = Cities.GetPlotPurchaseCity(Map.GetPlot(d:GetX(), d:GetY()))
			if c and c:GetID() == cid then list[#list + 1] = d end
		end
	end) then return list, "玩家区域" end
	list = {}
	for _, p in ipairs(CityPlots(city)) do
		if S(function() return p:GetDistrictType() end, -1) >= 0 then
			local d = S(function() return CityManager.GetDistrictAt(p) end)
			if d then list[#list + 1] = d end
		end
	end
	return list, "逐格"
end
-- 缘缘庄的魅力基础住房（读数据库，与原 mod 同口径）
local YYZ_BASE_HOUSING, YYZ_BANDS = 0, {}
pcall(function()
	YYZ_BASE_HOUSING = Num(GameInfo.Districts["DISTRICT_HONGSHAN_YUANYUAN"].Housing)
	for r in GameInfo.AppealHousingChanges() do
		if r.DistrictType == "DISTRICT_HONGSHAN_YUANYUAN" then
			YYZ_BANDS[#YYZ_BANDS + 1] = { min = Num(r.MinimumValue), h = YYZ_BASE_HOUSING + Num(r.AppealChange) }
		end
	end
	table.sort(YYZ_BANDS, function(a, b) return a.min > b.min end)
end)
local function AppealHousing(appeal)
	for _, b in ipairs(YYZ_BANDS) do if appeal >= b.min then return b.h end end
	if #YYZ_BANDS > 0 then return YYZ_BASE_HOUSING end
	local h = 2
	for _, t in ipairs({ -3, -1, 2, 4 }) do if appeal >= t then h = h + 1 end end
	return h
end
local function ManorBaseYield(h) return math.max(1, math.floor(h / 4 + 0.5)) end
local ARGS = {}
for r in GameInfo.ModifierArguments() do ARGS[r.ModifierId] = ARGS[r.ModifierId] or {}; ARGS[r.ModifierId][r.Name] = r.Value end
local function ArgValue(modId, name) return ARGS[modId] and ARGS[modId][name] end
local function SetOf(list) local t = {}; for _, v in ipairs(list) do t[v] = true end; return t end
local function Keys(t) local l = {}; for k in pairs(t) do l[#l + 1] = tostring(k) end; table.sort(l); return l end
local function WonderBaseCost(queue, row)   -- 与原 mod 相同
	local c = S(function() return queue:GetBuildingCost(row.Index) end)
	if type(c) == "number" and c > 0 then return c end
	return math.floor(Num(row.Cost) * SPEED)
end
local function IsWonderRow(row) return row ~= nil and (row.IsWonder == true or row.IsWonder == 1) end

-- A. 数据库 ---------------------------------------------------------------
local function TemplateProject(tbl)
	for _, t in ipairs({ "PROJECT_ENHANCE_DISTRICT_THEATER", "PROJECT_ENHANCE_DISTRICT_CAMPUS",
			"PROJECT_ENHANCE_DISTRICT_COMMERCIAL_HUB", "PROJECT_ENHANCE_DISTRICT_HOLY_SITE" }) do
		if tbl == "Projects" then
			if GameInfo.Projects[t] then return GameInfo.Projects[t] end
		else
			for r in GameInfo.Project_GreatPersonPoints() do if r.ProjectType == t then return r end end
		end
	end
end

local function DBChecks()
	local u, w = GameInfo.Units["UNIT_HONGSHAN_MOLIANG"], GameInfo.Units["UNIT_WARRIOR"]
	if not check("墨魉单位存在", u ~= nil) then return end
	check("墨魉造价100", u.Cost == 100, u.Cost)
	check("墨魉每个+240（PREVIOUS_COPIES）", u.CostProgressionModel == "COST_PROGRESSION_PREVIOUS_COPIES" and u.CostProgressionParam1 == 240,
		tostring(u.CostProgressionModel) .. "/" .. tostring(u.CostProgressionParam1))
	check("墨魉近战20", u.Combat == 20, u.Combat)
	check("墨魉远程10", u.RangedCombat == 10, u.RangedCombat)
	check("墨魉射程2", u.Range == 2, u.Range)
	check("墨魉维护费5", u.Maintenance == 5, u.Maintenance)
	check("墨魉移动力=勇士+1", w ~= nil and u.BaseMoves == w.BaseMoves + 1, u.BaseMoves)
	check("墨魉需砌砖", u.PrereqTech == "TECH_MASONRY", u.PrereqTech)
	check("墨魉用自己的晋升树", u.PromotionClass == "PROMOTION_CLASS_HSA_MOLIANG", u.PromotionClass)
	local teleport = false
	pcall(function()
		for r in GameInfo.TypeProperties() do
			if r.Type == "UNIT_HONGSHAN_MOLIANG" and r.Name == "CAN_TELEPORT_TO_CITY" and Num(r.Value) == 1 then teleport = true end
		end
	end)
	check("墨魉可像伟人一样转移到另一座城市（CAN_TELEPORT_TO_CITY）", teleport)

	-- modinfo 82: 逍遥 第2级、涤尘 第3级（左列对调）；每一级都可接在下一级的任意一侧之后
	local wantEdges = SetOf({ "PROMOTION_HSA_XIAOYAO<-PROMOTION_HSA_ZIZAI", "PROMOTION_HSA_XIAOYAO<-PROMOTION_HSA_YANMO",
		"PROMOTION_HSA_QIBI<-PROMOTION_HSA_YANMO", "PROMOTION_HSA_QIBI<-PROMOTION_HSA_ZIZAI",
		"PROMOTION_HSA_DICHEN<-PROMOTION_HSA_XIAOYAO", "PROMOTION_HSA_DICHEN<-PROMOTION_HSA_QIBI",
		"PROMOTION_HSA_BAIMIAO<-PROMOTION_HSA_QIBI", "PROMOTION_HSA_BAIMIAO<-PROMOTION_HSA_XIAOYAO",
		"PROMOTION_HSA_DIANJING<-PROMOTION_HSA_DICHEN", "PROMOTION_HSA_DIANJING<-PROMOTION_HSA_BAIMIAO" })
	local got, extra, missing = {}, {}, {}
	for r in GameInfo.UnitPromotionPrereqs() do
		if r.UnitPromotion:find("^PROMOTION_HSA_") then
			local k = r.UnitPromotion .. "<-" .. r.PrereqUnitPromotion
			got[k] = true
			if not wantEdges[k] then extra[#extra + 1] = k end
		end
	end
	for k in pairs(wantEdges) do if not got[k] then missing[#missing + 1] = k end end
	check("晋升前置关系与设计完全一致", #missing == 0 and #extra == 0, "缺[" .. table.concat(missing, ",") .. "] 多[" .. table.concat(extra, ",") .. "]")
	local place = {}
	for _, t in ipairs({ { "ZIZAI", 1, 1 }, { "YANMO", 1, 3 }, { "XIAOYAO", 2, 1 }, { "QIBI", 2, 3 }, { "DICHEN", 3, 1 }, { "BAIMIAO", 3, 3 }, { "DIANJING", 4, 2 } }) do
		local r = GameInfo.UnitPromotions["PROMOTION_HSA_" .. t[1]]
		if not r or r.Level ~= t[2] or r.Column ~= t[3] then place[#place + 1] = t[1] .. "=" .. tostring(r and r.Level) .. "/" .. tostring(r and r.Column) end
	end
	check("晋升位置：逍遥第2级、涤尘第3级（左列），其余不变", #place == 0, table.concat(place, ","))

	local promoMods = {}
	for r in GameInfo.UnitPromotionModifiers() do
		promoMods[r.UnitPromotionType] = promoMods[r.UnitPromotionType] or {}
		promoMods[r.UnitPromotionType][r.ModifierId] = true
	end
	local sight = {}
	for p, mods in pairs(promoMods) do if p:find("^PROMOTION_HSA_") and mods["SPYGLASS_BONUS_SIGHT"] then sight[#sight + 1] = p end end
	table.sort(sight)
	check("视野+1 只挂在写意", table.concat(sight, ",") == "PROMOTION_HSA_BAIMIAO", table.concat(sight, ","))
	local sentryMissing = {}
	for m in pairs(promoMods["PROMOTION_SENTRY"] or {}) do
		if not (promoMods["PROMOTION_HSA_BAIMIAO"] or {})[m] then sentryMissing[#sentryMissing + 1] = m end
	end
	check("写意 复制了哨兵的看穿树林/雨林效果", promoMods["PROMOTION_SENTRY"] ~= nil and #sentryMissing == 0, "缺 " .. table.concat(sentryMissing, ","))
	for _, t in ipairs({ { "PROMOTION_HSA_QIBI", "HSA_PROMO_QIBI_MOVE" },
			{ "PROMOTION_HSA_XIAOYAO", "HSA_PROMO_XIAOYAO_MOVE" }, { "PROMOTION_HSA_XIAOYAO", "HSA_PROMO_XIAOYAO_RANGE" },
			{ "PROMOTION_HSA_DIANJING", "HSA_DIANJING_EXTRA_ATTACKS" } }) do
		check("晋升挂载 " .. t[1] .. " -> " .. t[2], (promoMods[t[1]] or {})[t[2]] == true)
	end
	check("点睛不再挂载移动力+1或射程+1", not (promoMods["PROMOTION_HSA_DIANJING"] or {})["HSA_PROMO_DIANJING_MOVE"]
		and not (promoMods["PROMOTION_HSA_DIANJING"] or {})["HSA_PROMO_DIANJING_RANGE"])
	check("涤尘不再自带移动力+1（改由光环给，含自身），旧效果数值为0", not (promoMods["PROMOTION_HSA_DICHEN"] or {})["HSA_PROMO_DICHEN_MOVE"]
		and Num(ArgValue("HSA_PROMO_DICHEN_MOVE", "Amount")) == 0, ArgValue("HSA_PROMO_DICHEN_MOVE", "Amount"))

	local abMods = {}
	for r in GameInfo.UnitAbilityModifiers() do
		abMods[r.UnitAbilityType] = abMods[r.UnitAbilityType] or {}
		abMods[r.UnitAbilityType][r.ModifierId] = true
	end
	for _, a in ipairs({ "ABILITY_HONGSHAN_MOLIANG_TERRAIN", "ABILITY_HSA_MOLIANG_RIVERS", "ABILITY_HONGSHAN_MOLIANG_WONDER", "ABILITY_HONGSHAN_MOLIANG_SIGNOFF",
			"ABILITY_HSA_ZIZAI", "ABILITY_HSA_QIBI", "ABILITY_HSA_MOLIANG_MOUNTAIN", "ABILITY_HSA_BAIMIAO_VIEW",
			"ABILITY_HSA_MOLIANG_LEGACY_RANGE", "ABILITY_HSA_MOLIANG_LEGACY_DICHEN_MOVE", "ABILITY_HSA_MOLIANG_LEGACY_DIANJING_ATTACKS" }) do
		check("能力存在 " .. a, GameInfo.UnitAbilities[a] ~= nil)
	end
	check("旧档兼容能力数值：涤尘扣回1移动、点睛补+97攻击", tostring(ArgValue("HSA_MOLIANG_LEGACY_DICHEN_MOVE", "Amount")) == "-1"
		and tostring(ArgValue("HSA_MOLIANG_LEGACY_DIANJING_ATTACKS", "Amount")) == "97")
	-- modinfo 88：过河不额外消耗移动力（隐藏能力，原 mod 脚本为每个墨魉开启，下面逐个单位再查）
	do
		local m = GameInfo.Modifiers["HSA_MOLIANG_RIVERS"]
		check("过河能力挂「忽略河流」（Ignore=1）", (abMods["ABILITY_HSA_MOLIANG_RIVERS"] or {})["HSA_MOLIANG_RIVERS"] == true and m ~= nil
			and m.ModifierType == "MODIFIER_PLAYER_UNIT_ADJUST_IGNORE_RIVERS" and tostring(ArgValue("HSA_MOLIANG_RIVERS", "Ignore")) == "1",
			ArgValue("HSA_MOLIANG_RIVERS", "Ignore"))
	end
	-- modinfo 89：不改近战晋升类、不吃近战生产卡，同时全时期大将军（载体 + 时代需求集 + 主动/DLC 能力）均覆盖墨魉
	do
		local tagsOf = {}
		for r in GameInfo.TypeTags() do
			tagsOf[r.Type] = tagsOf[r.Type] or {}
			tagsOf[r.Type][r.Tag] = true
		end
		local mTags = tagsOf["UNIT_HONGSHAN_MOLIANG"] or {}
		check("墨魉保留 CLASS_MELEE 与 CLASS_HONGSHAN_MOLIANG 标签", mTags["CLASS_MELEE"] == true and mTags["CLASS_HONGSHAN_MOLIANG"] == true)
		local moliangProdCard, meleeProdCards = 0, 0
		for m in GameInfo.Modifiers() do
			if m.ModifierType == "MODIFIER_PLAYER_CITIES_ADJUST_UNIT_TAG_ERA_PRODUCTION" then
				local pcls = ArgValue(m.ModifierId, "UnitPromotionClass")
				if pcls == "PROMOTION_CLASS_HSA_MOLIANG" then moliangProdCard = moliangProdCard + 1 end
				if pcls == "PROMOTION_CLASS_MELEE" then meleeProdCards = meleeProdCards + 1 end
			end
		end
		check("近战生产政策卡不覆盖 PROMOTION_CLASS_HSA_MOLIANG", meleeProdCards >= 4 and moliangProdCard == 0,
			meleeProdCards .. " / " .. moliangProdCard)
		local ggSrc = GameInfo.UnitAbilities["ABILITY_HSA_GENERAL_SOURCE"]
		local ggUnitTags = tagsOf["UNIT_GREAT_GENERAL"] or {}
		local sTags, mTagsGG = tagsOf["ABILITY_GREAT_GENERAL_STRENGTH"] or {}, tagsOf["ABILITY_GREAT_GENERAL_MOVEMENT"] or {}
		local srcMods = abMods["ABILITY_HSA_GENERAL_SOURCE"] or {}
		check("大将军单位自带光环载体 ABILITY_HSA_GENERAL_SOURCE 并覆盖墨魉",
			ggSrc ~= nil and (ggSrc.Inactive == false or ggSrc.Inactive == 0)
			and ggUnitTags["CLASS_HSA_GENERAL_SOURCE"] == true
			and srcMods["HSA_GRANT_ABILITY_GREAT_GENERAL_STRENGTH"] == true
			and srcMods["HSA_GRANT_ABILITY_GREAT_GENERAL_MOVEMENT"] == true
			and sTags["CLASS_HONGSHAN_MOLIANG"] == true and mTagsGG["CLASS_HONGSHAN_MOLIANG"] == true)
		local reqType, rsType = {}, {}
		for r in GameInfo.Requirements() do reqType[r.RequirementId] = r.RequirementType end
		for r in GameInfo.RequirementSets() do rsType[r.RequirementSetId] = r.RequirementSetType end
		local aoeEra, aoeOpen, seaGuard = {}, {}, false
		for r in GameInfo.RequirementSetRequirements() do
			if r.RequirementSetId == "AOE_CLASSICAL_SEA_REQUIREMENTS" and r.RequirementId == "AOE_REQUIRES_SEA_DOMAIN" then seaGuard = true end
			if r.RequirementSetId:find("^AOE_.*_REQUIREMENTS$") and rsType[r.RequirementSetId] == "REQUIREMENTSET_TEST_ANY" then
				if reqType[r.RequirementId] == "REQUIREMENT_UNIT_ERA_TYPE_MATCHES" then aoeEra[r.RequirementSetId] = true end
				if r.RequirementId == "HSA_GG_TARGET" then aoeOpen[r.RequirementSetId] = true end
			end
		end
		local nEra, missingAoe = 0, {}
		for k in pairs(aoeEra) do
			nEra = nEra + 1
			if not aoeOpen[k] then missingAoe[#missingAoe + 1] = k end
		end
		check("全时期大将军 AOE 时代需求集（" .. nEra .. " 组）向墨魉开放（海军保留域限制）",
			nEra >= 7 and #missingAoe == 0 and seaGuard, table.concat(missingAoe, ","))
		local missingExtra = {}
		for _, ab in ipairs({ "ABILITY_TIMUR_BONUS_EXPERIENCE", "ABILITY_JOHN_MONASH_BONUS_EXPERIENCE",
				"ABILITY_GEORGY_ZHUKOV_FLANKING_BONUS", "ABILITY_VIJAYA_WIMALARATNE_BONUS_EXPERIENCE",
				"ABILITY_COMANDANTE_AOE_STRENGTH", "ABILITY_COMANDANTE_AOE_MOVEMENT", "ABILITY_COMMANDANTE_MELEE_ANTICAV_BUFF" }) do
			if GameInfo.UnitAbilities[ab] and not (tagsOf[ab] or {})["CLASS_HONGSHAN_MOLIANG"] then
				missingExtra[#missingExtra + 1] = ab
			end
		end
		check("现存 DLC/特殊大将军能力补充 CLASS_HONGSHAN_MOLIANG 标签", #missingExtra == 0, table.concat(missingExtra, ","))
	end
	-- modinfo 83：上山能力停用（实机：引擎不让陆地单位进山）。只保留定义（上面已查）好让 modinfo 82 的存档能载入；
	-- 山脉上的奇观改为站在相邻格加速、落款，离线测试 12b 覆盖。
	local view = abMods["ABILITY_HSA_BAIMIAO_VIEW"] or {}
	check("写意视野能力：视野+1（晋升另+1）、视线穿过地貌和地形", view["HSA_BAIMIAO_SIGHT"] == true and view["HSA_BAIMIAO_SEE_FEATURES"] == true
		and view["HSA_BAIMIAO_SEE_TERRAIN"] == true and Num(ArgValue("HSA_BAIMIAO_SIGHT", "Amount")) == 1)
	check("自在 +5 挂在能力 ABILITY_HSA_ZIZAI", (abMods["ABILITY_HSA_ZIZAI"] or {})["HSA_PROMO_ZIZAI_CS"] == true and tostring(ArgValue("HSA_PROMO_ZIZAI_CS", "Amount")) == "5",
		ArgValue("HSA_PROMO_ZIZAI_CS", "Amount"))
	check("起笔 +2 挂在能力 ABILITY_HSA_QIBI", (abMods["ABILITY_HSA_QIBI"] or {})["HSA_PROMO_QIBI_CS"] == true and tostring(ArgValue("HSA_PROMO_QIBI_CS", "Amount")) == "2",
		ArgValue("HSA_PROMO_QIBI_CS", "Amount"))
	if GameInfo.Modifiers["COSSACK_MOVE_AND_ATTACK"] then
		check("逍遥挂载「攻击后可移动」且墨魉不再自带", (promoMods["PROMOTION_HSA_XIAOYAO"] or {})["COSSACK_MOVE_AND_ATTACK"] == true
			and not (abMods["ABILITY_HONGSHAN_MOLIANG_TERRAIN"] or {})["COSSACK_MOVE_AND_ATTACK"])
	else
		skip("逍遥挂载「攻击后可移动」", "数据库里没有 COSSACK_MOVE_AND_ATTACK")
	end
	local eraBad = {}
	for k = 1, 9 do
		if GameInfo.UnitAbilities["ABILITY_HONGSHAN_MOLIANG_ERA_" .. k] == nil or tostring(ArgValue("HSA_MOLIANG_ERA_CS_" .. k, "Amount")) ~= tostring(k) then
			eraBad[#eraBad + 1] = k
		end
	end
	check("点睛 时代战斗力 1..9 = +k（每时代+1）", #eraBad == 0, "有误: " .. table.concat(eraBad, ","))
	local growthBad = {}
	for k = 1, 8 do
		local ab = GameInfo.UnitAbilities["ABILITY_HONGSHAN_MOLIANG_GROWTH_" .. k]
		if ab == nil or ab.Name ~= nil or ab.Description ~= nil or tostring(ArgValue("HSA_MOLIANG_GROWTH_CS_" .. k, "Amount")) ~= tostring(2 * k) then
			growthBad[#growthBad + 1] = k
		end
	end
	check("墨魉隐藏固有时代成长 1..8 = +2k", #growthBad == 0, "有误: " .. table.concat(growthBad, ","))
	local dustBad = {}
	for _, n in ipairs({ 1, 2, 4, 8, 16, 32, 64, 128 }) do
		if GameInfo.UnitAbilities["ABILITY_HSA_DUST_" .. n] == nil or tostring(ArgValue("HSA_DUST_CS_" .. n, "Amount")) ~= tostring(2 * n) then dustBad[#dustBad + 1] = n end
	end
	check("涤尘光环计数能力 1..128 (每源+2力)", #dustBad == 0, "有误: " .. table.concat(dustBad, ","))
	local moveBad = {}
	for _, n in ipairs({ 1, 2, 4, 8, 16, 32, 64, 128 }) do
		if GameInfo.UnitAbilities["ABILITY_HSA_DUST_MOVE_" .. n] == nil or tostring(ArgValue("HSA_DUST_MOVE_" .. n, "Amount")) ~= tostring(n) then moveBad[#moveBad + 1] = n end
	end
	check("涤尘光环移动力计数能力 1..128 (每源+1移动力)", #moveBad == 0, "有误: " .. table.concat(moveBad, ","))
	check("逍遥 移动力+2、射程+1；点睛 额外攻击不设上限（99，只受移动力限制）", tostring(ArgValue("HSA_PROMO_XIAOYAO_MOVE", "Amount")) == "2"
		and tostring(ArgValue("HSA_PROMO_XIAOYAO_RANGE", "Amount")) == "1"
		and tostring(ArgValue("HSA_DIANJING_EXTRA_ATTACKS", "Amount")) == "99")

	-- 缘缘庄
	local d, nb = GameInfo.Districts["DISTRICT_HONGSHAN_YUANYUAN"], GameInfo.Districts["DISTRICT_NEIGHBORHOOD"]
	if check("缘缘庄存在", d ~= nil) and nb then
		check("缘缘庄造价=社区", d.Cost == nb.Cost, d.Cost .. " / 社区 " .. nb.Cost)
		check("缘缘庄需封建主义市政", d.PrereqCivic == "CIVIC_FEUDALISM" and d.PrereqTech == nil, tostring(d.PrereqCivic) .. "/" .. tostring(d.PrereqTech))
		local rep = false
		for r in GameInfo.DistrictReplaces() do if r.CivUniqueDistrictType == "DISTRICT_HONGSHAN_YUANYUAN" and r.ReplacesDistrictType == "DISTRICT_NEIGHBORHOOD" then rep = true end end
		check("缘缘庄取代社区", rep)
	end

	-- 烟火生缘（与 SQL 相同的模板选取）
	local p = GameInfo.Projects["PROJECT_HONGSHAN_FIREWORKS"]
	if check("烟火生缘存在", p ~= nil) then
		local t = TemplateProject("Projects")
		check("烟火生缘造价=模板项目x4，增长方式相同", t ~= nil and p.Cost == t.Cost * 4 and p.CostProgressionModel == t.CostProgressionModel
			and p.CostProgressionParam1 == t.CostProgressionParam1, t and (p.Cost .. " / 模板 " .. t.ProjectType .. " " .. t.Cost))
		check("烟火生缘需缘缘庄", p.PrereqDistrict == "DISTRICT_HONGSHAN_YUANYUAN", p.PrereqDistrict)
		local conv = {}
		for r in GameInfo.Project_YieldConversions() do if r.ProjectType == p.ProjectType then conv[#conv + 1] = r.YieldType .. "=" .. r.PercentOfProductionRate end end
		check("烟火生缘 只把50%生产力转为金币（粮食由脚本给）", table.concat(conv, ",") == "YIELD_GOLD=50", table.concat(conv, ","))
		local gp = 0
		for r in GameInfo.Project_GreatPersonPoints() do
			if r.ProjectType == p.ProjectType then gp = gp + 1 end
		end
		check("烟火生缘使用共享池，项目无独立类别奖励", gp == 0, gp)
	end

	-- 壤流不息
	local traitOf, mods = {}, {}
	for r in GameInfo.TraitModifiers() do traitOf[r.ModifierId] = r.TraitType end
	for r in GameInfo.Modifiers() do mods[r.ModifierId] = r end
	check("壤流不息 科技+10%", traitOf["HSA_CIV_SCIENCE"] == "TRAIT_CIVILIZATION_HONGSHAN_ACADEMY" and Num(ArgValue("HSA_CIV_SCIENCE", "Amount")) == 10
		and ArgValue("HSA_CIV_SCIENCE", "YieldType") == "YIELD_SCIENCE")
	check("壤流不息 生产力+10%", traitOf["HSA_CIV_PRODUCTION"] == "TRAIT_CIVILIZATION_HONGSHAN_ACADEMY"
		and Num(ArgValue("HSA_CIV_PRODUCTION", "Amount")) == 10
		and ArgValue("HSA_CIV_PRODUCTION", "YieldType") == "YIELD_PRODUCTION")
	check("壤流不息 粮食+10%（脚本挂到玩家，不在特性表）", mods["HSA_ATT_CIV_FOOD"] ~= nil and traitOf["HSA_ATT_CIV_FOOD"] == nil
		and Num(ArgValue("HSA_ATT_CIV_FOOD", "Amount")) == 10 and ArgValue("HSA_ATT_CIV_FOOD", "YieldType") == "YIELD_FOOD")
	-- 每种区域（特色区域并入它取代的区域，市中心不计）和每座世界奇观：粮、产、科各+2%
	local groupsWanted, perBad, nDist, nWonder = {}, {}, 0, 0
	for r in GameInfo.Districts() do groupsWanted[r.DistrictType] = true end
	groupsWanted["DISTRICT_CITY_CENTER"], groupsWanted["DISTRICT_WONDER"] = nil, nil
	for r in GameInfo.DistrictReplaces() do groupsWanted[r.CivUniqueDistrictType] = nil end
	local function PerItem(id)
		if not mods[id] or traitOf[id] ~= nil or ArgValue(id, "YieldType") ~= "YIELD_FOOD, YIELD_PRODUCTION, YIELD_SCIENCE"
			or ArgValue(id, "Amount") ~= "2, 2, 2" then perBad[#perBad + 1] = id end
	end
	for g in pairs(groupsWanted) do nDist = nDist + 1; PerItem("HSA_ATT_CIV_DISTRICT_" .. g) end
	for b in GameInfo.Buildings() do if IsWonderRow(b) then nWonder = nWonder + 1; PerItem("HSA_ATT_CIV_WONDER_" .. b.BuildingType) end end
	check("壤流不息 每种区域（" .. nDist .. " 种）和每座世界奇观（" .. nWonder .. " 座）+2% 粮/产/科", nDist > 0 and #perBad == 0, table.concat(perBad, ","))
	local gppBad, nGpp = {}, 0
	for r in GameInfo.District_GreatPersonPoints() do
		if Num(r.PointsPerTurn) > 0 and GameInfo.Districts[r.DistrictType] then
			nGpp = nGpp + 1
			local id = "HSA_ATT_GPP_" .. r.DistrictType .. "_" .. r.GreatPersonClassType
			if not mods[id] or traitOf[id] ~= nil or ArgValue(id, "GreatPersonClassType") ~= r.GreatPersonClassType
				or Num(ArgValue(id, "Amount")) ~= Num(r.PointsPerTurn) then gppBad[#gppBad + 1] = id end
		end
	end
	check("壤流不息 区域伟人点数+100%（" .. nGpp .. " 项，每项再给同额）", nGpp > 0 and #gppBad == 0, table.concat(gppBad, ","))
	local yyzBad = {}
	for _, y in ipairs({ "FOOD", "GOLD", "TOURISM" }) do
		for b = 0, 5 do
			local id = "HSA_ATT_YYZ_" .. y .. "_B" .. b
			if not mods[id] or traitOf[id] ~= nil or Num(ArgValue(id, "Amount")) ~= 2 ^ b then yyzBad[#yyzBad + 1] = id end
		end
	end
	check("缘缘庄 粮/金/旅游按每座自身住房25%（6 位脚本位值）", #yyzBad == 0, table.concat(yyzBad, ","))
	-- 旧版效果只保留定义（旧存档里的实例归零）：建筑+1%、奇观+1全产出、专业区域减速、缘缘庄魅力档产出
	local legacyBad, nLegacy = {}, 0
	for id in pairs(mods) do
		if id:find("^HSA_SCI_MOD_") or id:find("^HSA_PRD_MOD_") or id:find("^HSA_SI_WONDER_YIELD_") or id:find("^HSA_SI_DISTRICT_PRODUCTION_")
			or id:find("^HSA_YYZ_FOOD_") or id:find("^HSA_YYZ_GOLD_") or id:find("^HSA_YYZ_TOURISM_") then
			nLegacy = nLegacy + 1
			if traitOf[id] ~= nil or Num(ArgValue(id, "Amount")) ~= 0 then legacyBad[#legacyBad + 1] = id end
		end
	end
	check("旧版效果只保留定义：数值为0、不在特性表（" .. nLegacy .. " 个）", nLegacy > 0 and #legacyBad == 0, table.concat(legacyBad, ","))

	-- 修饰符完整性
	local dyn, rs, reqs = {}, {}, {}
	for r in GameInfo.DynamicModifiers() do dyn[r.ModifierType] = true end
	for r in GameInfo.RequirementSets() do rs[r.RequirementSetId] = true end
	for r in GameInfo.Requirements() do reqs[r.RequirementId] = true end
	local nMods, broken = 0, {}
	for id, r in pairs(mods) do
		if id:find("^HSA") then
			nMods = nMods + 1
			if not dyn[r.ModifierType] then broken[#broken + 1] = id .. "(类型)" end
			if r.SubjectRequirementSetId and not rs[r.SubjectRequirementSetId] then broken[#broken + 1] = id .. "(主体需求集)" end
			if r.OwnerRequirementSetId and not rs[r.OwnerRequirementSetId] then broken[#broken + 1] = id .. "(拥有者需求集)" end
			local target = ArgValue(id, "ModifierId")
			if target and not mods[target] then broken[#broken + 1] = id .. "->" .. tostring(target) end
		end
	end
	for r in GameInfo.RequirementSetRequirements() do
		if r.RequirementSetId:find("^HSA") and not reqs[r.RequirementId] then broken[#broken + 1] = r.RequirementSetId .. "->" .. r.RequirementId end
	end
	for _, tbl in ipairs({ "TraitModifiers", "UnitPromotionModifiers", "UnitAbilityModifiers", "BuildingModifiers", "DistrictModifiers", "ImprovementModifiers" }) do
		if GameInfo[tbl] then
			for r in GameInfo[tbl]() do
				if r.ModifierId and r.ModifierId:find("^HSA") and not mods[r.ModifierId] then broken[#broken + 1] = tbl .. ":" .. r.ModifierId end
			end
		end
	end
	check("修饰符完整性（" .. nMods .. " 个 HSA 修饰符）", #broken == 0, #broken .. " 处: " .. table.concat(broken, "; ", 1, math.min(#broken, 30)))
end

-- B. 测试场景 -------------------------------------------------------------
local function FreeIDs(player)
	local t = {}
	for _, u in ipairs(Moliangs(player)) do if u:GetProperty("HSA_FREE") == 1 then t[#t + 1] = u:GetID() end end
	return t
end
local function Promote(u, keys)
	local exp, done, failed = u:GetExperience(), {}, {}
	for _, k in ipairs(keys) do
		local pi = idx("UnitPromotions", "PROMOTION_HSA_" .. k)
		local ok, err = pcall(function() exp:SetPromotion(pi) end)
		if ok and HasPromo(u, k) then done[#done + 1] = k else failed[#failed + 1] = k .. "(" .. tostring(err) .. ")" end
	end
	u:SetProperty("HSAT_PROMOS", table.concat(done, ","))
	return done, failed
end
local function PlaceAt(pid, unitType, p)
	local u = S(function() return UnitManager.InitUnit(pid, unitType, p:GetX(), p:GetY()) end)
	if u and (u:GetX() ~= p:GetX() or u:GetY() ~= p:GetY()) then pcall(function() UnitManager.PlaceUnit(u, p:GetX(), p:GetY()) end) end
	return u
end

local function Setup(pid, player, cap, board)
	local turn = Game.GetCurrentGameTurn()
	log("==== 搭建测试场景 (玩家 " .. pid .. ", 回合 " .. turn .. ", " .. VERSION .. ") ====")
	local techs, civics = player:GetTechs(), player:GetCulture()
	for _, t in ipairs({ "TECH_MASONRY", "TECH_MINING", "TECH_POTTERY", "TECH_WRITING", "TECH_BRONZE_WORKING" }) do pcall(function() techs:SetTech(idx("Technologies", t), true) end) end
	for _, c in ipairs({ "CIVIC_CODE_OF_LAWS", "CIVIC_FEUDALISM", "CIVIC_URBANIZATION" }) do pcall(function() civics:SetCivic(idx("Civics", c), true) end) end
	check("已获得砌砖", S(function() return techs:HasTech(idx("Technologies", "TECH_MASONRY")) end, false))
	check("已获得封建主义", S(function() return civics:HasCivic(FEUDALISM) end, false))
	check("已获得城市化", S(function() return civics:HasCivic(URBANIZATION) end, false))
	pcall(function() player:GetTreasury():ChangeGoldBalance(3000) end)
	pcall(function() cap:ChangePopulation(4) end)

	-- 晋升前先记下免费墨魉和「发现自然奇观」标记，供写意赠送判定
	board:SetProperty("HSAT_FREE_BASE", table.concat(FreeIDs(player), ","))
	board:SetProperty("HSAT_DISC_BASE", Num(player:GetProperty("HSA_DISCOVERY_MOLIANG")))

	local used = {}
	local pa = Pick(cap:GetX(), cap:GetY(), 1, function(q) return Dist(cap:GetX(), cap:GetY(), q:GetX(), q:GetY()) == 1 end, used)
	local A, B
	if pa then
		used[pa:GetIndex()] = true
		A = PlaceAt(pid, "UNIT_HONGSHAN_MOLIANG", pa)
		local pb = Pick(pa:GetX(), pa:GetY(), 1, function(q)
			return Dist(pa:GetX(), pa:GetY(), q:GetX(), q:GetY()) == 1 and not (q:GetX() == cap:GetX() and q:GetY() == cap:GetY())
		end, used)
		if pb then B = PlaceAt(pid, "UNIT_HONGSHAN_MOLIANG", pb) end
	end
	if check("创建测试墨魉 A/B（相邻）", A ~= nil and B ~= nil and Dist(A:GetX(), A:GetY(), B:GetX(), B:GetY()) == 1) then
		A:SetProperty("HSAT_ROLE", "A"); B:SetProperty("HSAT_ROLE", "B")
		board:SetProperty("HSAT_UNIT_A", A:GetID()); board:SetProperty("HSAT_UNIT_B", B:GetID())
		local da, fa = Promote(A, { "ZIZAI", "XIAOYAO", "DICHEN", "DIANJING" })
		local db, fb = Promote(B, { "YANMO", "QIBI", "BAIMIAO" })
		local okA = check("A 获得 自在/逍遥/涤尘/点睛（SetPromotion）", #fa == 0, "成功 " .. table.concat(da, ",") .. " 失败 " .. table.concat(fa, ","))
		local okB = check("B 获得 研墨/起笔/写意（SetPromotion）", #fb == 0, "成功 " .. table.concat(db, ",") .. " 失败 " .. table.concat(fb, ","))
		board:SetProperty("HSAT_PROMO_FAIL", (okA and okB) and 0 or 1)
	end

	-- 缘缘庄：选首都旁的空地（优先邻山、临河），直接放一座完工的
	if YYZ then
		local best, bestScore
		for dir = 0, 5 do
			local p = Map.GetAdjacentPlot(cap:GetX(), cap:GetY(), dir)
			if p and p:GetOwner() == pid and not p:IsWater() and not p:IsMountain() and not p:IsNaturalWonder()
				and S(function() return p:GetDistrictType() end, 0) < 0 and S(function() return p:GetWonderType() end, -1) < 0
				and S(function() return p:GetResourceType() end, 0) < 0 then
				local score = S(function() return p:IsRiver() end, false) and 1 or 0
				for d2 = 0, 5 do local a = Map.GetAdjacentPlot(p:GetX(), p:GetY(), d2); if a and a:IsMountain() then score = score + 1 end end
				if not bestScore or score > bestScore then best, bestScore = p, score end
			end
		end
		if best then
			local ok, err = pcall(function() cap:GetBuildQueue():CreateIncompleteDistrict(YYZ, best:GetIndex(), 100) end)
			board:SetProperty("HSAT_YYZ_PLOT", best:GetIndex())
			log("INFO 放置缘缘庄 @" .. best:GetX() .. "," .. best:GetY() .. (ok and "（已调用，之后两回合内核对是否完工）" or (" 调用失败: " .. tostring(err))))
		else
			skip("自动放置缘缘庄", "首都旁没有合适的空地，请手动建造一座（可用作弊菜单秒完成）")
		end
	end
end

-- C. 回合检查（在原 mod 本回合处理之后） -----------------------------------
local boostState = {}      -- pid -> { snap = {...}, built = { wonderIndex, ... } }
local BOOST_TECH, BOOST_CIVIC = {}, {}
for b in GameInfo.Boosts() do
	if b.TechnologyType then BOOST_TECH[b.TechnologyType] = true end
	if b.CivicType then BOOST_CIVIC[b.CivicType] = true end
end
local function BoostSets(player)
	local t, c, candT, candC = {}, {}, 0, 0
	local techs, culture = player:GetTechs(), player:GetCulture()
	for r in GameInfo.Technologies() do
		if S(function() return techs:HasBoostBeenTriggered(r.Index) end, false) then t[r.Index] = true
		elseif BOOST_TECH[r.TechnologyType] and not S(function() return techs:HasTech(r.Index) end, false) then candT = candT + 1 end
	end
	for r in GameInfo.Civics() do
		if S(function() return culture:HasBoostBeenTriggered(r.Index) end, false) then c[r.Index] = true
		elseif BOOST_CIVIC[r.CivicType] and not S(function() return culture:HasCivic(r.Index) end, false) then candC = candC + 1 end
	end
	return { t = t, c = c, candT = candT, candC = candC }
end

local function CheckStartSwap(pid, player, turn)
	local start = S(function() return GameConfiguration.GetStartTurn() end, 1)
	if turn > start + 1 then skip("开局勇士已换成墨魉", "自检不是在开局（第 " .. start .. "~" .. (start + 1) .. " 回合）开始的"); return end
	local warriors = 0
	for _, u in player:GetUnits():Members() do if u:GetType() == UNIT_WARRIOR and Alive(u) then warriors = warriors + 1 end end
	local disc = Num(player:GetProperty("HSA_DISCOVERY_MOLIANG"))
	check("开局勇士已换成免维护墨魉", player:GetProperty("HSA_START_SWAP") == 1 and warriors == 0 and #FreeIDs(player) >= 1 + disc,
		"HSA_START_SWAP=" .. tostring(player:GetProperty("HSA_START_SWAP")) .. " 勇士=" .. warriors .. " 免费墨魉=" .. #FreeIDs(player) .. "（其中发现自然奇观赠送 " .. disc .. "）")
end

local function CheckCharges(pid, player)
	if Num(GetBoard(player, "HSAT_PROMO_FAIL")) == 1 then
		skip("A/B 建造次数与能力", "场景搭建时创建或晋升失败，见「场景搭建」组")
		return
	end
	local A, B = FindUnit(pid, GetBoard(player, "HSAT_UNIT_A")), FindUnit(pid, GetBoard(player, "HSAT_UNIT_B"))
	if not (A and B) then skip("A/B 建造次数与能力", "测试墨魉 A/B 已不存在"); return end
	local era = EraLevel()
	local pyr = false
	if PYRAMIDS then for _, c in player:GetCities():Members() do if S(function() return c:GetBuildings():HasBuilding(PYRAMIDS) end, false) then pyr = true end end end
	local wa, wb = 1 + 1 + 1 + 1 + 0 + 2 * era + (pyr and 2 or 0), 1 + 3 + 3 + 3 + (pyr and 2 or 0)
	check("A(自在1 涤尘1 逍遥1 点睛0+2x" .. era .. "时代" .. (pyr and " 金字塔2" or "") .. ") 建造次数=" .. wa, Num(A:GetProperty("HSA_CHARGES")) == wa, A:GetProperty("HSA_CHARGES"))
	check("A 点睛晋升不固定发放次数", Num(A:GetProperty("HSA_G_DIANJING")) == 0, A:GetProperty("HSA_G_DIANJING"))
	check("B(研墨3 起笔3 写意3" .. (pyr and " 金字塔2" or "") .. ") 建造次数=" .. wb, Num(B:GetProperty("HSA_CHARGES")) == wb, B:GetProperty("HSA_CHARGES"))
	check("A 自在能力生效", AbilityCount(A, "ABILITY_HSA_ZIZAI") == 1)
	check("B 未获得自在能力", AbilityCount(B, "ABILITY_HSA_ZIZAI") == 0)
	check("B 起笔能力生效", AbilityCount(B, "ABILITY_HSA_QIBI") == 1)
	local lvl = math.min(era, 9)
	local eraOn = {}
	for k = 1, 9 do if AbilityCount(A, "ABILITY_HONGSHAN_MOLIANG_ERA_" .. k) > 0 then eraOn[#eraOn + 1] = k end end
	check("A 点睛时代能力只开第 " .. lvl .. " 档", #eraOn == 1 and eraOn[1] == lvl, table.concat(eraOn, ","))
	local growthLvl = math.min(math.max(0, era - 1), 8)
	local gA, gB = {}, {}
	for k = 1, 8 do
		if AbilityCount(A, "ABILITY_HONGSHAN_MOLIANG_GROWTH_" .. k) > 0 then gA[#gA + 1] = k end
		if AbilityCount(B, "ABILITY_HONGSHAN_MOLIANG_GROWTH_" .. k) > 0 then gB[#gB + 1] = k end
	end
	local wantGrowth = growthLvl == 0 and "" or tostring(growthLvl)
	check("A/B 隐藏固有时代成长只开第 " .. growthLvl .. " 档", table.concat(gA, ",") == wantGrowth and table.concat(gB, ",") == wantGrowth,
		"A=" .. table.concat(gA, ",") .. " B=" .. table.concat(gB, ","))
	local sources = 0
	for _, u in ipairs(Moliangs(player)) do
		if u:GetID() ~= B:GetID() and HasPromo(u, "DICHEN") and Dist(u:GetX(), u:GetY(), B:GetX(), B:GetY()) == 1 then sources = sources + 1 end
	end
	if sources == 0 then
		skip("涤尘光环", "B 旁边没有带涤尘的墨魉（单位被移动过）")
	else
		local bitsOn, moveOn = 0, 0
		for _, n in ipairs({ 1, 2, 4, 8, 16, 32, 64, 128 }) do
			if AbilityCount(B, "ABILITY_HSA_DUST_" .. n) > 0 then bitsOn = bitsOn + n end
			if AbilityCount(B, "ABILITY_HSA_DUST_MOVE_" .. n) > 0 then moveOn = moveOn + n end
		end
		check("涤尘光环: B 相邻 " .. sources .. " 个来源，获得 +" .. (2 * sources) .. " 战斗力、+" .. sources .. " 移动力",
			Num(B:GetProperty("HSA_DUST_COUNT")) == sources and bitsOn == sources and moveOn == sources,
			"计数属性 " .. tostring(B:GetProperty("HSA_DUST_COUNT")) .. " 战斗力合计 " .. (2 * bitsOn) .. " 移动力合计 " .. moveOn)
	end
	if HasPromo(A, "DICHEN") then
		local own = 1   -- modinfo 82：涤尘墨魉把自己也算作 1 个来源
		for _, u in ipairs(Moliangs(player)) do
			if u:GetID() ~= A:GetID() and HasPromo(u, "DICHEN") and Dist(u:GetX(), u:GetY(), A:GetX(), A:GetY()) == 1 then own = own + 1 end
		end
		check("涤尘光环对自身生效：A 计 " .. own .. " 个来源（含自身）", Num(A:GetProperty("HSA_DUST_COUNT")) == own, A:GetProperty("HSA_DUST_COUNT"))
	end
	check("A/B 没有上山能力（modinfo 83 停用，旧档单位也已关掉）", AbilityCount(A, "ABILITY_HSA_MOLIANG_MOUNTAIN") == 0 and AbilityCount(B, "ABILITY_HSA_MOLIANG_MOUNTAIN") == 0)
	-- modinfo 84/86：旧档涤尘/点睛兼容。搭建时 A 先晋升、后被原 mod 脚本看到，所以没有「新晋升」标记。
	-- 涤尘按最大移动力判定一次：新开的测试局里 A 不是旧档单位，不扣；旧测试档里的 A 扣回 1。
	-- 扣得对不对由界面端「A 最大移动力 = 基础+3」核对。点睛没有标记就补攻击次数。B 没有这两项晋升。
	local legacyMove = AbilityCount(A, "ABILITY_HSA_MOLIANG_LEGACY_DICHEN_MOVE")
	local judged = not HasPromo(A, "DICHEN") or A:GetProperty("HSA_NEW_DICHEN") == 1 or A:GetProperty("HSA_LEGACY_DICHEN_CHECKED") == 1
	local wantLegacyAtk = (HasPromo(A, "DIANJING") and A:GetProperty("HSA_NEW_DIANJING") ~= 1) and 1 or 0
	check("旧档兼容：A 的涤尘已判定（扣回 " .. legacyMove .. " 点移动力），点睛按标记补攻击；B 都没有",
		judged and legacyMove <= 1
		and AbilityCount(A, "ABILITY_HSA_MOLIANG_LEGACY_DIANJING_ATTACKS") == wantLegacyAtk
		and AbilityCount(B, "ABILITY_HSA_MOLIANG_LEGACY_DICHEN_MOVE") == 0
		and AbilityCount(B, "ABILITY_HSA_MOLIANG_LEGACY_DIANJING_ATTACKS") == 0)
	check("写意视野能力只在 B（写意）身上", AbilityCount(B, "ABILITY_HSA_BAIMIAO_VIEW") > 0 and AbilityCount(A, "ABILITY_HSA_BAIMIAO_VIEW") == 0)
	local base = {}
	for id in tostring(GetBoard(player, "HSAT_FREE_BASE") or ""):gmatch("%d+") do base[tonumber(id)] = true end
	local new = {}
	for _, id in ipairs(FreeIDs(player)) do if not base[id] then new[#new + 1] = id end end
	local discNow = Num(player:GetProperty("HSA_DISCOVERY_MOLIANG"))
	local discovered = math.max(0, discNow - Num(GetBoard(player, "HSAT_DISC_BASE")))
	local want = 1 + discovered
	check("写意 在首都送1个免维护墨魉" .. (discovered > 0 and "（含期间发现自然奇观赠送，共应 " .. want .. " 个）" or ""), #new == want, "新增免费墨魉 " .. #new .. " 个")
	for _, u in ipairs(Moliangs(player)) do
		if u:GetProperty("HSA_INIT") ~= 1 then
			warn("墨魉#" .. u:GetID() .. " 自带地形/过河/奇观加速/落款能力", "尚未完成原 mod 初始化（HSA_INIT ~= 1），跳过以免与刚生成事件竞态")
		else
			check("墨魉#" .. u:GetID() .. " 自带地形/过河/奇观加速/落款能力",
				AbilityCount(u, "ABILITY_HONGSHAN_MOLIANG_TERRAIN") > 0 and AbilityCount(u, "ABILITY_HSA_MOLIANG_RIVERS") > 0
				and AbilityCount(u, "ABILITY_HONGSHAN_MOLIANG_WONDER") > 0 and AbilityCount(u, "ABILITY_HONGSHAN_MOLIANG_SIGNOFF") > 0)
		end
	end
end

-- 相邻格上「已完工的世界奇观」：读不出时返回 nil
local function CompletedWonderTile(a)
	if S(function() return a:GetDistrictType() end, -1) ~= WONDER_DISTRICT then return false end
	if S(function() return a:IsWonderComplete() end, false) == true then return true end
	if a:GetProperty("HSA_FINISHED_WONDER") ~= nil then return true end
	local w = S(function() return a:GetWonderType() end, -1)
	local c = S(function() return Cities.GetPlotPurchaseCity(a) end)
	if w and w >= 0 and c then return S(function() return c:GetBuildings():HasBuilding(w) end, false) == true end
	return nil
end

local function CheckManor(pid, player, setupTurn, turn)
	local yyzPlot = GetBoard(player, "HSAT_YYZ_PLOT")
	local pendingPlacement = setupTurn and yyzPlot and GetBoard(player, "HSAT_YYZ_VERIFIED") == nil
	local found = false
	local capID = S(function() return Capital(player):GetID() end, -1)
	for _, city in player:GetCities():Members() do
		local cp = Map.GetPlot(city:GetX(), city:GetY())
		local complete, adj, unsure, baseYield = 0, 0, false, 0   -- baseYield: Manor production (25% of its own housing)
		local list, how = DistrictsOf(city)
		for _, d in ipairs(list) do
			if d:GetType() == YYZ then
				local p = Map.GetPlot(d:GetX(), d:GetY())
				if pendingPlacement and p:GetIndex() == yyzPlot and IsDistrictComplete(d) and city:GetID() == capID then found = true end
				if IsDistrictComplete(d) then
					complete = complete + 1
					local h, sure = S(function() return p:IsRiver() end, false) and 1 or 0, true
					for dir = 0, 5 do
						local a = Map.GetAdjacentPlot(p:GetX(), p:GetY(), dir)
						if a then
							if a:IsMountain() then h = h + 1 end
							if a:IsNaturalWonder() then h = h + 2
							else
								local done = CompletedWonderTile(a)
								if done == true then h = h + 2 elseif done == nil then unsure, sure = true, false end
							end
						end
					end
					adj = adj + h
					-- modinfo 82：四项产出按缘缘庄自身住房（魅力 + 相邻山脉/奇观/河流）的25%
					local y = IsDistrictPillaged(d) and 0 or ManorBaseYield(AppealHousing(S(function() return p:GetAppeal() end, 0)) + h)
					baseYield = baseYield + y
					if sure then
						check("缘缘庄@" .. p:GetX() .. "," .. p:GetY() .. " 粮/金/旅游位值 = 自身住房25% = " .. y, Bits(p, "HSA_YYZ_Y", 6) == y, Bits(p, "HSA_YYZ_Y", 6))
					end
				end
			end
		end
		if complete > 0 then
			local house = Bits(cp, "HSA_HOUSE", 6)
			check(CityName(city) .. " 缘缘庄宜居度 = 已完工数 " .. complete, Bits(cp, "HSA_YYZ_AMENITY", 6) == complete, Bits(cp, "HSA_YYZ_AMENITY", 6))
			if unsure then
				check(CityName(city) .. " 缘缘庄相邻住房 >= 山+河+2x自然奇观+2x已完工奇观 = " .. adj .. "（有奇观格读不出完工状态）", house >= adj, house)
			else
				check(CityName(city) .. " 缘缘庄相邻住房 = 山+河+2x自然奇观+2x已完工奇观 = " .. adj, house == adj, house)
			end
			check(CityName(city) .. " 缘缘庄资源人口增长已关闭", Bits(cp, "HSA_GROW", 5) == 0)
		end
		cp:SetProperty("HSAT_MANOR_BASE_YIELD", baseYield)
		if #list == 0 and how == "逐格" then warn(CityName(city) .. " 区域枚举", "三种方式都没读到区域（城市可能确实没有区域）") end
	end
	if pendingPlacement then
		if found then
			check("自动放置的缘缘庄已在首都完工", true); SetBoard(player, "HSAT_YYZ_VERIFIED", turn)
		elseif turn >= setupTurn + 2 then
			check("自动放置的缘缘庄已在首都完工", false, "两回合内没看到完工的缘缘庄：CreateIncompleteDistrict 可能未生效，请手动建一座（可用作弊菜单秒完成）")
			SetBoard(player, "HSAT_YYZ_VERIFIED", -turn)
		end
	end
end

local function CheckCityBits(pid, player)
	for _, city in player:GetCities():Members() do
		local cp = Map.GetPlot(city:GetX(), city:GetY())
		local prod = Bits(cp, "HSA_Y_PROD", 20)
		local manor = Num(cp:GetProperty("HSAT_MANOR_BASE_YIELD"))
		-- modinfo 82：壤流不息不再把10%科技值转为粮食、金币和生产力
		check(CityName(city) .. " 壤流不息: 科技10%折算已取消（HSA_CONV_PART 已清除）", cp:GetProperty("HSA_CONV_PART") == nil, cp:GetProperty("HSA_CONV_PART"))
		check(CityName(city) .. " 缘缘庄: 脚本生产力 ≥ 缘缘庄产出 " .. manor, prod >= manor, string.format("产 %d，缘缘庄 %d", prod, manor))
	end
end

-- modinfo 82：HSA_ATT_* 效果（壤流不息、缘缘庄产出）由原 mod 脚本给每个玩家挂一次
local function CheckAttached(pid, player)
	local missing, n = {}, 0
	for r in GameInfo.Modifiers() do
		if r.ModifierId:sub(1, 8) == "HSA_ATT_" then
			n = n + 1
			if player:GetProperty("HSA_ATTACHED_" .. r.ModifierId) ~= 1 then missing[#missing + 1] = r.ModifierId end
		end
	end
	check("脚本效果已挂到玩家（共 " .. n .. " 个）", n > 0 and #missing == 0, "未挂 " .. #missing .. " 个: " .. table.concat(missing, ",", 1, math.min(#missing, 8)))
end

-- 首座奇观：独立记录本局第一次看到的己方在建奇观（此前没有己方已建成奇观）
local function OwnWonderCount(player)
	local n = 0
	for _, c in player:GetCities():Members() do
		for r in GameInfo.Buildings() do if IsWonderRow(r) and S(function() return c:GetBuildings():HasBuilding(r.Index) end, false) then n = n + 1 end end
	end
	return n
end
local function CheckDiscount(pid, player)
	if not IsSi(pid) then skip("奇观抵扣", "领袖不是祀"); return end
	local reserved = player:GetProperty("HSA_FIRST_WONDER_PROJECT")
	if type(reserved) == "string" then reserved = reserved:match(":(.+)$") or reserved; if reserved == "" then reserved = nil end else reserved = nil end
	local firstSeen = GetBoard(player, "HSAT_FIRST_SEEN")
	local any = false
	for _, city in player:GetCities():Members() do
		local q = city:GetBuildQueue()
		local curB = S(function() return q:CurrentlyBuilding() end)
		local row = curB and GameInfo.Buildings[curB]
		if IsWonderRow(row) then
			any = true
			if firstSeen == nil and OwnWonderCount(player) == 0 and player:GetProperty("HSA_FIRST_WONDER_DONE") ~= 1 then
				firstSeen = row.BuildingType
				SetBoard(player, "HSAT_FIRST_SEEN", firstSeen)
				log("INFO 本局第一座在建世界奇观: " .. firstSeen)
			end
			local first = firstSeen == row.BuildingType
			check(row.BuildingType .. (first and " 是首座奇观，原 mod 应为它保留额外 50%" or " 不是首座奇观"), (reserved == row.BuildingType) == first,
				"原 mod 保留项 " .. tostring(reserved) .. "，自检记录的首座 " .. tostring(firstSeen) .. "（首座被别国抢建时保留会顺延，属正常）")
			local base = WonderBaseCost(q, row)
			local mine = reserved == row.BuildingType
			local want = math.min(base - 1, math.floor(base * (mine and 0.70 or 0.20) + 0.5))
			local got = city:GetProperty("HSA_WONDER_DISCOUNT_" .. row.BuildingType)
			check(CityName(city) .. " " .. row.BuildingType .. " 抵扣 " .. (mine and "首座70%" or "20%") .. " = " .. want, got == want, "实际 " .. tostring(got) .. "，造价 " .. base)
		end
	end
	if not any then skip("奇观抵扣", "本回合没有城市在建世界奇观") end
end

local function CheckBoosts(pid, player)
	local st = boostState[pid] or { built = {} }
	boostState[pid] = st
	local now = BoostSets(player)
	if #st.built > 0 then
		local n = #st.built
		for _, w in ipairs(st.built) do
			local row = GameInfo.Buildings[w]
			check(row.BuildingType .. " 建成后已走尤里卡+鼓舞流程（HSA_W 标记）", player:GetProperty("HSA_W_" .. w) == 1, player:GetProperty("HSA_W_" .. w))
		end
		if st.snap then
			local newT, newC = {}, {}
			for i in pairs(now.t) do if not st.snap.t[i] then newT[#newT + 1] = GameInfo.Technologies[i].TechnologyType end end
			for i in pairs(now.c) do if not st.snap.c[i] then newC[#newC + 1] = GameInfo.Civics[i].CivicType end end
			local wantT, wantC = math.min(n, st.snap.candT), math.min(n, st.snap.candC)
			check(n .. " 座奇观建成后新增尤里卡 >= " .. wantT .. "（候选 " .. st.snap.candT .. "；请与 Lua.log 里原 mod 的 wonder Eureka 行对照）", #newT >= wantT, table.concat(newT, ","))
			check(n .. " 座奇观建成后新增鼓舞 >= " .. wantC .. "（候选 " .. st.snap.candC .. "；请与 wonder Inspiration 行对照）", #newC >= wantC, table.concat(newC, ","))
		else
			skip("奇观建成后的尤里卡与鼓舞数量", "没有建成前的快照（读档后第一次检查）")
		end
		st.built = {}
	end
	st.snap = now
end

local function CheckPyramids(pid, player)
	local has = false
	if PYRAMIDS then for _, c in player:GetCities():Members() do if S(function() return c:GetBuildings():HasBuilding(PYRAMIDS) end, false) then has = true end end end
	if not has then skip("金字塔使每个墨魉+2", "没有金字塔"); return end
	local n = 0
	for _, u in ipairs(Moliangs(player)) do
		n = n + 1; check("墨魉#" .. u:GetID() .. " 金字塔 额外2次", Num(u:GetProperty("HSA_G_PYRAMIDS")) == 2, u:GetProperty("HSA_G_PYRAMIDS"))
	end
	if n == 0 then skip("金字塔使每个墨魉+2", "没有墨魉") end
end

local trainEvents = false
local function Bookkeeping(pid, player)
	if not trainEvents then skip("训练/购买记账", "没有训练或购买完成事件，界面端只做成对造价检查"); return end
	SetBoard(player, "HSAT_TRAIN_EVENTS", 1)
	log("INFO 训练/购买的墨魉累计 " .. Num(GetBoard(player, "HSAT_TRAINED_N")) .. " 个")
end

local pending = {}
local function TurnChecks(pid, processed)
	local player = Players[pid]
	local turn = Game.GetCurrentGameTurn()
	log("==== 回合 " .. turn .. " 检查 (玩家 " .. pid .. ") ====")
	RunGroup("回合时序", function()
		check("原 mod 已先完成本回合处理（HSA_LAST_TURN = " .. turn .. "）", processed,
			not processed and "等了 30 次事件回放仍未见原 mod 处理本回合（原 mod 脚本可能没加载）" or nil)
	end)
	if not processed then
		for _, n in ipairs({ "开局换墨魉", "晋升与建造次数", "缘缘庄", "城市脚本收益", "奇观抵扣", "奇观尤里卡鼓舞", "金字塔次数" }) do
			RunGroup(n, function() skip("本回合检查", "原 mod 未处理本回合，不用旧状态做断言") end)
		end
		Status("回合 " .. turn)
		return
	end
	local board = Board(player)
	if not board or board:GetProperty("HSAT_SWAP_CHECKED") == nil then
		if board then board:SetProperty("HSAT_SWAP_CHECKED", turn) end
		RunGroup("开局换墨魉", CheckStartSwap, pid, player, turn)
	end
	local setupTurn = GetBoard(player, "HSAT_SETUP_TURN")
	if setupTurn and turn >= setupTurn + 1 and GetBoard(player, "HSAT_CHARGES_DONE") == nil then
		RunGroup("晋升与建造次数", CheckCharges, pid, player)
		SetBoard(player, "HSAT_CHARGES_DONE", turn)
	end
	RunGroup("缘缘庄", CheckManor, pid, player, setupTurn, turn)
	RunGroup("城市脚本收益", CheckCityBits, pid, player)
	RunGroup("脚本挂载效果", CheckAttached, pid, player)
	RunGroup("奇观抵扣", CheckDiscount, pid, player)
	RunGroup("奇观尤里卡鼓舞", CheckBoosts, pid, player)
	RunGroup("金字塔次数", CheckPyramids, pid, player)
	RunGroup("造价记账", Bookkeeping, pid, player)
	Status("回合 " .. turn)
end
local function TryRun(pid, force)
	local p = pending[pid]
	if not p then return end
	local processed = Players[pid]:GetProperty("HSA_LAST_TURN") == p.turn
	if not processed and not force then return end
	pending[pid] = nil
	TurnChecks(pid, processed)
end

-- D. 界面端请求 -------------------------------------------------------------
local function Handler(name, fn)
	local ev = GameEvents and GameEvents[name]
	if not ev then log("ERROR 无法挂载请求 " .. name); return end
	ev.Add(function(pid, params)
		if type(params) ~= "table" or not IsHumanHS(pid) then return end
		local player = Players[pid]
		local prev = cur; cur = "界面请求"
		local ok, err = pcall(fn, pid, player, params)
		if not ok then Record("FAIL", name .. " 出错", err) end
		SetBoard(player, "HSAT_RESULT", ok and "ok" or ("error: " .. tostring(err)))
		SetBoard(player, "HSAT_ACK", params.Seq)
		cur = prev
	end)
end
local function EnemyPlayer()
	for i = 0, 63 do
		local p = Players[i]
		if p and S(function() return p:IsBarbarian() end, false) then return i, "蛮族" end
	end
	for i = 0, 63 do
		local c = PlayerConfigurations[i]
		if Players[i] and c and S(function() return c:GetCivilizationLevelTypeName() end) == "CIVILIZATION_LEVEL_FREE_CITIES" then return i, "自由城邦" end
	end
end
local function KillTagged(player)
	local toKill = {}
	for i = 0, 63 do
		local p = Players[i]
		local units = p and S(function() return p:GetUnits() end)
		if units then
			for _, u in units:Members() do
				if u:GetProperty("HSAT_TARGET") == 1 then toKill[#toKill + 1] = u end
			end
		end
	end
	for _, u in ipairs(Moliangs(player)) do
		local role = u:GetProperty("HSAT_ROLE")
		if role == "C" or role == "D" or role == "C_RESPAWN" then toKill[#toKill + 1] = u end
	end
	for _, u in ipairs(toKill) do pcall(function() UnitManager.Kill(u, false) end) end
end
local function MoveAway(pid, x, y)
	local site = Map.GetPlot(x, y)
	if not site then return end
	local seen, list = {}, {}
	local function add(u)
		if Alive(u) and not seen[u:GetID()] then seen[u:GetID()] = true; list[#list + 1] = u end
	end
	for _, u in ipairs(UnitsOn(site)) do add(u) end
	local units = Players[pid] and S(function() return Players[pid]:GetUnits() end)
	if units then
		for _, u in units:Members() do
			if u:GetX() == x and u:GetY() == y then add(u) end
		end
	end
	local avoid = { [site:GetIndex()] = true }
	local function fallbackPlot()
		for r = 1, 5 do
			for dx = -r, r do
				for dy = -r, r do
					local q = Map.GetPlot(x + dx, y + dy)
					if q and not avoid[q:GetIndex()] and not q:IsWater() and not q:IsMountain() and not q:IsNaturalWonder() then
						local hasMil = false
						for _, other in ipairs(UnitsOn(q)) do if IsMilitary(other) then hasMil = true; break end end
						if not hasMil then return q end
					end
				end
			end
		end
	end
	for _, u in ipairs(list) do
		if u:GetOwner() == pid and IsMilitary(u) then
			local q = Pick(x, y, 2, function() return true end, avoid) or Pick(x, y, 5, function() return true end, avoid) or fallbackPlot()
			if q then pcall(function() UnitManager.PlaceUnit(u, q:GetX(), q:GetY()) end) end
		end
	end
end

Handler("HSAT_Ping", function() end)

-- 2026-12-02：按 A、B 的位置预排 T1/T2/T3/C 的落点，条件与下面刷靶子时完全相同，只是不放单位。
-- 上一局 A@52,17 周围没有空地，T1、T3 都没刷出，整个攻击测试没法做。
local function PlanTargets(ax, ay, bx, by)
	local used, plan = {}, {}
	local function d(q, x, y) return Dist(x, y, q:GetX(), q:GetY()) end
	local function take(key, q) if q then used[q:GetIndex()] = true; plan[key] = q end; return q end
	local function clearBetween(q)
		for dir = 0, 5 do
			local m = Map.GetAdjacentPlot(ax, ay, dir)
			if m and d(q, m:GetX(), m:GetY()) == 1 and IsOpen(m) then return true end
		end
		return false
	end
	take("T1", Pick(ax, ay, 1, function(q) return d(q, ax, ay) == 1 and d(q, bx, by) >= 2 end, used))
	local q2 = take("T2", Pick(bx, by, 1, function(q) return d(q, bx, by) == 1 and d(q, ax, ay) >= 2 end, used))
	take("T3", Pick(ax, ay, 2, function(q) return d(q, ax, ay) == 2 and d(q, bx, by) >= 2 and clearBetween(q) end, used,
		function(q) return d(q, bx, by) == 2 end))
	if q2 then
		take("C", Pick(q2:GetX(), q2:GetY(), 1, function(q) return d(q, q2:GetX(), q2:GetY()) == 1 and d(q, ax, ay) >= 2 end, used))
	end
	plan.full = plan.T1 ~= nil and plan.T2 ~= nil and plan.T3 ~= nil and plan.C ~= nil
	plan.strict = plan.T3 ~= nil and d(plan.T3, bx, by) == 2   -- 「射程1：B 打不到两格外」要用
	return plan
end
-- 首都 2–8 格内找一对相邻空地 a、b，使 PlanTargets 排得下全部靶子。
-- 优先级：a 是首都自己的地块（后面「不在施工格的加速」要 A 站在同城另一格）> T3 恰好距 B 两格 > 离首都近。
local function FindArena(player)
	local cap = Capital(player)
	if not cap then return nil end
	local cx, cy = cap:GetX(), cap:GetY()
	local cands = {}
	for dx = -8, 8 do
		for dy = -8, 8 do
			local a = Map.GetPlot(cx + dx, cy + dy)
			local r = a and Dist(cx, cy, a:GetX(), a:GetY())
			if a and r >= 2 and r <= 8 and IsFree(a) then
				local owner = S(function() return Cities.GetPlotPurchaseCity(a) end)
				local own = owner ~= nil and owner:GetOwner() == cap:GetOwner() and owner:GetID() == cap:GetID()
				cands[#cands + 1] = { a = a, r = r, own = own }
			end
		end
	end
	table.sort(cands, function(x, y)
		if x.own ~= y.own then return x.own end
		if x.r ~= y.r then return x.r < y.r end
		return x.a:GetIndex() < y.a:GetIndex()
	end)
	local best, bestScore
	for _, c in ipairs(cands) do
		for dir = 0, 5 do
			local b = Map.GetAdjacentPlot(c.a:GetX(), c.a:GetY(), dir)
			if b and IsFree(b) then
				local plan = PlanTargets(c.a:GetX(), c.a:GetY(), b:GetX(), b:GetY())
				if plan.full then
					local score = (c.own and 0 or 2) + (plan.strict and 0 or 1)
					if score == 0 then return c.a, b, c.own, plan.strict end
					if bestScore == nil or score < bestScore then best, bestScore = { c.a, b, c.own, plan.strict }, score end
				end
			end
		end
	end
	if best then return best[1], best[2], best[3], best[4] end
end

Handler("HSAT_SpawnTargets", function(pid, player, p)
	KillTagged(player)
	for _, k in ipairs({ "T1", "T2", "T3", "C" }) do SetBoard(player, "HSAT_" .. k, -1) end
	SetBoard(player, "HSAT_T3_CLEAR", 0)
	local A, B = FindUnit(pid, GetBoard(player, "HSAT_UNIT_A")), FindUnit(pid, GetBoard(player, "HSAT_UNIT_B"))
	if not (A and B) then error("测试墨魉 A/B 不存在") end
	local enemy, kind = EnemyPlayer()
	SetBoard(player, "HSAT_ENEMY", enemy or -1)
	if not enemy then log("WARN 刷靶子: 没有蛮族或自由城邦玩家，无法测试攻击"); return end
	if not PlanTargets(A:GetX(), A:GetY(), B:GetX(), B:GetY()).full then
		local ox, oy = A:GetX(), A:GetY()
		local a, b, own, strict = FindArena(player)
		if a then
			pcall(function() UnitManager.PlaceUnit(A, a:GetX(), a:GetY()) end)
			pcall(function() UnitManager.PlaceUnit(B, b:GetX(), b:GetY()) end)
			local moved = A:GetX() == a:GetX() and A:GetY() == a:GetY() and B:GetX() == b:GetX() and B:GetY() == b:GetY()
			log(string.format("%s 刷靶子: A@%d,%d 周围放不下全部靶子，A/B 挪到 %d,%d / %d,%d（%s，%s）%s", moved and "INFO" or "WARN",
				ox, oy, a:GetX(), a:GetY(), b:GetX(), b:GetY(), own and "首都地块" or "不是首都地块", strict and "T3 距 B 两格" or "T3 距 B 不是两格",
				moved and "" or "，但 PlaceUnit 没挪成"))
		else
			log(string.format("WARN 刷靶子: A@%d,%d 周围放不下全部靶子，首都 8 格内也没找到够用的场地，按原位置尽量刷", ox, oy))
		end
	end
	for _, u in ipairs({ A, B }) do
		pcall(function() u:SetDamage(0) end)
		pcall(function() UnitManager.RestoreMovement(u) end)
		pcall(function() UnitManager.RestoreUnitAttacks(u) end)
	end
	local ax, ay, bx, by = A:GetX(), A:GetY(), B:GetX(), B:GetY()
	local used = {}
	local function d(q, x, y) return Dist(x, y, q:GetX(), q:GetY()) end
	local function spawn(key, cx, cy, radius, pred, strict)
		local q = Pick(cx, cy, radius, pred, used, strict)
		if not q then return nil end
		used[q:GetIndex()] = true
		local unitType = GameInfo.Units["UNIT_PIKEMAN"] and "UNIT_PIKEMAN" or "UNIT_SPEARMAN"
		local u = PlaceAt(enemy, unitType, q)
		if u then u:SetProperty("HSAT_TARGET", 1); SetBoard(player, "HSAT_" .. key, u:GetID()) end
		return u, q
	end
	spawn("T1", ax, ay, 1, function(q) return d(q, ax, ay) == 1 and d(q, bx, by) >= 2 end)
	local t2 = spawn("T2", bx, by, 1, function(q) return d(q, bx, by) == 1 and d(q, ax, ay) >= 2 end)
	-- T3：距 A 恰好 2 格、距 B 至少 2 格（最好恰好 2 格），且 A 与它之间有一格平地无地貌（不挡视线）
	local function clearBetween(q)
		for dir = 0, 5 do
			local m = Map.GetAdjacentPlot(ax, ay, dir)
			if m and d(q, m:GetX(), m:GetY()) == 1 and IsOpen(m) then return true end
		end
		return false
	end
	local t3, q3 = spawn("T3", ax, ay, 2, function(q) return d(q, ax, ay) == 2 and d(q, bx, by) >= 2 and clearBetween(q) end,
		function(q) return d(q, bx, by) == 2 end)
	SetBoard(player, "HSAT_T3_CLEAR", (t3 and q3 and clearBetween(q3)) and 1 or 0)
	if t2 then
		local qc = Pick(t2:GetX(), t2:GetY(), 1, function(q) return d(q, t2:GetX(), t2:GetY()) == 1 and d(q, ax, ay) >= 2 end, used)
		if qc then
			local C = PlaceAt(pid, "UNIT_HONGSHAN_MOLIANG", qc)
			if C then
				C:SetProperty("HSAT_ROLE", "C")
				pcall(function() UnitManager.RestoreMovement(C) end)
				SetBoard(player, "HSAT_C", C:GetID())
			end
		end
	end
	log(string.format("INFO 靶子(%s): A@%d,%d B@%d,%d T1=%s T2=%s T3=%s C=%s", kind, ax, ay, bx, by,
		tostring(GetBoard(player, "HSAT_T1")), tostring(GetBoard(player, "HSAT_T2")), tostring(GetBoard(player, "HSAT_T3")), tostring(GetBoard(player, "HSAT_C"))))
end)

Handler("HSAT_SetMoves", function(pid, player, p)
	local u = FindUnit(pid, p.UnitID)
	if not u then error("单位不存在") end
	if Num(p.Moves) == 0 then UnitManager.FinishMoves(u) else UnitManager.RestoreMovement(u) end
end)

-- 点睛阵亡原地重生（2026-12-02 改为跨两回合）：同回合 InitUnit 刷出、SetPromotion 晋升点睛、直接塞进
-- 靶子控制区的墨魉，两局里近战请求都没打起来（上一局的 C、这一局的 D），而第 1 回合建好的 A 在本回合
-- 挪位、再在它旁边刷靶子后近战正常。所以第 N 回合只在首都附近刷 DJ 并晋升点睛；第 N+1 回合按 A 的
-- 顺序：先把 DJ 挪到空地，再在相邻格刷强敌，由界面端发起近战送死。
local DJ_ENEMY_TYPES = { "UNIT_MECHANIZED_INFANTRY", "UNIT_INFANTRY" }   -- 战斗力 95 / 75：满血墨魉一击必死
local function LandSpot(p)   -- 能站陆地单位：非水、非山、非自然奇观、无区域与奇观、不是不可通行地貌
	return p ~= nil and not p:IsWater() and not p:IsMountain() and not p:IsNaturalWonder()
		and S(function() return p:GetDistrictType() end, 0) < 0 and S(function() return p:GetWonderType() end, -1) < 0
		and not S(function() return p:IsImpassable() end, false)
end
local function OnlyUnit(p, except)   -- p 上没有单位，或者只有 except
	for _, u in ipairs(UnitsOn(p)) do
		if not (except and u:GetOwner() == except:GetOwner() and u:GetID() == except:GetID()) then return false end
	end
	return true
end
-- p 能当送死场地时返回给强敌的相邻空地（平地无地貌优先）：2 格内除 except 外没有任何单位
local function DJEnemyPlot(p, except)
	if not LandSpot(p) then return nil end
	for dx = -2, 2 do
		for dy = -2, 2 do
			local q = Map.GetPlot(p:GetX() + dx, p:GetY() + dy)
			if q and Dist(p:GetX(), p:GetY(), q:GetX(), q:GetY()) <= 2 and not OnlyUnit(q, except) then return nil end
		end
	end
	local fallback
	for dir = 0, 5 do
		local q = Map.GetAdjacentPlot(p:GetX(), p:GetY(), dir)
		if q and LandSpot(q) and #UnitsOn(q) == 0 then
			if IsOpen(q) then return q end
			fallback = fallback or q
		end
	end
	return fallback
end
-- 送死场地：DJ 现在的格子合适就不挪，否则取首都 3–6 格内最近的一处
local function FindDJArena(player, unit)
	if unit then
		local here = Map.GetPlot(unit:GetX(), unit:GetY())
		local q = DJEnemyPlot(here, unit)
		if q then return here, q end
	end
	local cap = Capital(player)
	if not cap then return nil end
	local cx, cy = cap:GetX(), cap:GetY()
	local best, bestQ, bestR
	for dx = -6, 6 do
		for dy = -6, 6 do
			local p = Map.GetPlot(cx + dx, cy + dy)
			local r = p and Dist(cx, cy, p:GetX(), p:GetY())
			if r and r >= 3 and r <= 6 and (bestR == nil or r < bestR) then
				local q = DJEnemyPlot(p, unit)
				if q then best, bestQ, bestR = p, q, r end
			end
		end
	end
	return best, bestQ
end
local function KillDJ(player)
	for _, u in ipairs(Moliangs(player)) do
		if u:GetProperty("HSAT_ROLE") == "DJ" then pcall(function() UnitManager.Kill(u, false) end) end
	end
end

Handler("HSAT_DJPrep", function(pid, player, p)
	SetBoard(player, "HSAT_DJ", -1)
	local enemy = EnemyPlayer()
	SetBoard(player, "HSAT_ENEMY", enemy or -1)
	if not enemy then log("WARN 点睛阵亡: 没有蛮族或自由城邦玩家，无法测试"); return end
	KillDJ(player)
	local site = FindDJArena(player, nil)
	if not site then error("首都 3–6 格内找不到 2 格内没有单位、旁边还有空地的地方") end
	local u = PlaceAt(pid, "UNIT_HONGSHAN_MOLIANG", site)
	if not u then error("InitUnit 创建点睛墨魉失败") end
	if u:GetX() ~= site:GetX() or u:GetY() ~= site:GetY() then
		pcall(function() UnitManager.Kill(u, false) end)
		error("点睛墨魉落到了 " .. u:GetX() .. "," .. u:GetY() .. "，不是 " .. site:GetX() .. "," .. site:GetY())
	end
	u:SetProperty("HSAT_ROLE", "DJ")
	local _, fail = Promote(u, { "DIANJING" })
	if #fail > 0 then
		pcall(function() UnitManager.Kill(u, false) end)
		error("晋升点睛失败: " .. table.concat(fail, ","))
	end
	pcall(function() UnitManager.FinishMoves(u) end)   -- 本回合不动它，也不用玩家给它下命令
	SetBoard(player, "HSAT_DJ", u:GetID())
	SetBoard(player, "HSAT_DJ_TURN", Game.GetCurrentGameTurn())
	log(string.format("INFO 点睛阵亡：第 %d 回合在 %d,%d 刷出点睛墨魉 %d，下回合送死", Game.GetCurrentGameTurn(), u:GetX(), u:GetY(), u:GetID()))
end)

Handler("HSAT_DJArena", function(pid, player, p)
	for _, k in ipairs({ "HSAT_DJ_E", "HSAT_DJ_X", "HSAT_DJ_Y" }) do SetBoard(player, k, -1) end
	local u = FindUnit(pid, p.UnitID)
	if not u then error("点睛墨魉 " .. tostring(p.UnitID) .. " 不在了") end
	local enemy = EnemyPlayer()
	SetBoard(player, "HSAT_ENEMY", enemy or -1)
	if not enemy then log("WARN 点睛阵亡: 没有蛮族或自由城邦玩家，无法测试"); return end
	local site, q = FindDJArena(player, u)
	if not site then error("首都 3–6 格内找不到 2 格内没有其他单位、旁边还有空地的地方") end
	if u:GetX() ~= site:GetX() or u:GetY() ~= site:GetY() then
		pcall(function() UnitManager.PlaceUnit(u, site:GetX(), site:GetY()) end)
		if u:GetX() ~= site:GetX() or u:GetY() ~= site:GetY() then
			error("PlaceUnit 没把点睛墨魉挪到 " .. site:GetX() .. "," .. site:GetY())
		end
	end
	-- 与刷靶子时对 A、B 的处理相同
	pcall(function() u:SetDamage(0) end)
	pcall(function() UnitManager.RestoreMovement(u) end)
	pcall(function() UnitManager.RestoreUnitAttacks(u) end)
	local unitType
	for _, t in ipairs(DJ_ENEMY_TYPES) do if GameInfo.Units[t] then unitType = t; break end end
	if not unitType then
		unitType = GameInfo.Units["UNIT_PIKEMAN"] and "UNIT_PIKEMAN" or "UNIT_SPEARMAN"
		pcall(function() u:SetDamage(90) end)   -- 只有长枪兵时压到 10 血，保证一击必死
	end
	local e = PlaceAt(enemy, unitType, q)
	if not e then error("刷强敌 " .. unitType .. " 失败") end
	e:SetProperty("HSAT_TARGET", 1)
	if e:GetX() ~= q:GetX() or e:GetY() ~= q:GetY() then
		pcall(function() UnitManager.Kill(e, false) end)
		error("强敌落到了 " .. e:GetX() .. "," .. e:GetY() .. "，不是 " .. q:GetX() .. "," .. q:GetY())
	end
	SetBoard(player, "HSAT_DJ_E", e:GetID())
	SetBoard(player, "HSAT_DJ_X", site:GetX())
	SetBoard(player, "HSAT_DJ_Y", site:GetY())
	local known = {}
	for _, m in ipairs(Moliangs(player)) do known[#known + 1] = m:GetID() end
	SetBoard(player, "HSAT_KNOWN_ML", table.concat(known, ","))
	local cap = Capital(player)
	local cost = cap and S(function() return cap:GetBuildQueue():GetUnitCost(UNIT_ML) end) or nil
	SetBoard(player, "HSAT_RESPAWN_COST0", cost or -1)
	log(string.format("INFO 点睛阵亡场地：墨魉 %d @%d,%d（第 %s 回合刷出），强敌 %s %d @%d,%d", u:GetID(), site:GetX(), site:GetY(),
		tostring(GetBoard(player, "HSAT_DJ_TURN")), unitType, e:GetID(), q:GetX(), q:GetY()))
end)

Handler("HSAT_DJCleanup", function(pid, player, p)
	KillTagged(player)   -- 强敌（HSAT_TARGET）与已标记的重生墨魉（C_RESPAWN）
	if Num(p.Done) == 1 then
		KillDJ(player)
		SetBoard(player, "HSAT_DJ_DONE", Game.GetCurrentGameTurn())
	end
end)

Handler("HSAT_TagRespawn", function(pid, player, p)
	local u = FindUnit(pid, p.UnitID)
	if u then u:SetProperty("HSAT_ROLE", "C_RESPAWN") end
end)

Handler("HSAT_ClearTile", function(pid, player, p) MoveAway(pid, p.X, p.Y) end)

Handler("HSAT_PlaceMoliang", function(pid, player, p)
	SetBoard(player, "HSAT_PLACED", -1)
	local site = Map.GetPlot(p.X, p.Y)
	if not site then error("地块不存在") end
	MoveAway(pid, p.X, p.Y)   -- 同格不能叠两个军事单位
	local u = PlaceAt(pid, "UNIT_HONGSHAN_MOLIANG", site)
	if not u then error("InitUnit 失败") end
	if u:GetX() ~= p.X or u:GetY() ~= p.Y then
		pcall(function() UnitManager.Kill(u, false) end)
		local blockers = {}
		for _, b in ipairs(UnitsOn(site)) do
			blockers[#blockers + 1] = string.format("owner=%s,type=%s", tostring(b:GetOwner()), tostring(b:GetType()))
		end
		error("InitUnit 回退到 " .. u:GetX() .. "," .. u:GetY() .. "（目标 " .. p.X .. "," .. p.Y .. " 占用: " .. (#blockers > 0 and table.concat(blockers, ";") or "无") .. "）")
	end
	u:SetProperty("HSAT_ROLE", p.Role or "TEST")
	SetBoard(player, "HSAT_PLACED", u:GetID())
end)

Handler("HSAT_SetCharges", function(pid, player, p)
	local u = FindUnit(pid, p.UnitID)
	if not u then error("单位不存在") end
	u:SetProperty("HSA_CHARGES", Num(p.Charges))
end)

Handler("HSAT_CostProbe", function(pid, player, p)
	local city = player:GetCities():FindID(p.CityID)
	local row = GameInfo.Buildings[p.WonderID]
	if not (city and row) then error("城市或奇观不存在") end
	SetBoard(player, "HSAT_COST_G", WonderBaseCost(city:GetBuildQueue(), row))
end)

Handler("HSAT_Cleanup", function(pid, player, p)
	KillTagged(player)
	if Num(p.Done) == 1 then SetBoard(player, "HSAT_ATTACK_DONE", Game.GetCurrentGameTurn()) end
end)

Handler("HSAT_Mark", function(pid, player, p)
	for _, kv in ipairs({ { p.Key, p.Value }, { p.K2, p.V2 }, { p.K3, p.V3 }, { p.K4, p.V4 }, { p.K5, p.V5 } }) do
		if type(kv[1]) == "string" and kv[1]:find("^HSAT_") then SetBoard(player, kv[1], kv[2]) end
	end
end)

-- E. 事件挂载 -------------------------------------------------------------
RunGroup("数据库", DBChecks)
Status("数据库检查后")

local function OnCityAdded(pid)
	if not IsHumanHS(pid) then return end
	local player = Players[pid]
	local board, cap = Board(player)
	if not board or board:GetProperty("HSAT_SETUP_TURN") ~= nil then return end
	if board:GetProperty("HSAT_SETUP_STARTED") ~= nil then
		-- 上次搭建中途中断：不重复发资源和单位，按现状收尾
		RunGroup("场景搭建", function() check("场景搭建上次已完成", false, "上次搭建中途中断，按现有单位继续，缺的部分会在相应检查里记为 SKIP") end)
	else
		board:SetProperty("HSAT_SETUP_STARTED", Game.GetCurrentGameTurn())
		RunGroup("场景搭建", Setup, pid, player, cap, board)
	end
	if not (FindUnit(pid, board:GetProperty("HSAT_UNIT_A")) and FindUnit(pid, board:GetProperty("HSAT_UNIT_B"))) then board:SetProperty("HSAT_PROMO_FAIL", 1) end
	if board:GetProperty("HSAT_PROMO_FAIL") == nil then board:SetProperty("HSAT_PROMO_FAIL", 1) end
	board:SetProperty("HSAT_SETUP_TURN", Game.GetCurrentGameTurn())
	Status("搭建后")
end
local function OnBuilt(pid, cityID, buildingID, plotID, original)
	if not IsHumanHS(pid) or original == false or original == 0 then return end
	local row = GameInfo.Buildings[buildingID]
	if IsWonderRow(row) then
		boostState[pid] = boostState[pid] or { built = {} }
		table.insert(boostState[pid].built, row.Index)
	end
end
local function CountTrained(pid)
	if not IsHumanHS(pid) then return end
	local player = Players[pid]
	SetBoard(player, "HSAT_TRAINED_N", Num(GetBoard(player, "HSAT_TRAINED_N")) + 1)
	log("INFO 记账: 训练或购买了 1 个墨魉，累计 " .. Num(GetBoard(player, "HSAT_TRAINED_N")))
end

if Events.CityAddedToMap then Events.CityAddedToMap.Add(OnCityAdded) else log("ERROR 没有 Events.CityAddedToMap，场景不会搭建") end
if GameEvents.BuildingConstructed then GameEvents.BuildingConstructed.Add(OnBuilt) else log("ERROR 没有 GameEvents.BuildingConstructed") end
if Events.CityProductionCompleted and Events.CityMadePurchase then
	trainEvents = true
	Events.CityProductionCompleted.Add(function(pid, cityID, orderType, unitType, canceled)
		if orderType == 0 and unitType == UNIT_ML and canceled ~= true then CountTrained(pid) end
	end)
	Events.CityMadePurchase.Add(function(pid, cityID, x, y, purchaseType, objectType)
		local isUnit = EventSubTypes == nil or purchaseType == EventSubTypes.UNIT
		if isUnit and (objectType == UNIT_ML or (ML_HASH ~= nil and objectType == ML_HASH)) then CountTrained(pid) end
	end)
else
	log("WARN 没有训练/购买完成事件，造价只做成对检查")
end
if Events.PlayerTurnActivated then
	Events.PlayerTurnActivated.Add(function(pid, first)
		if not (first and IsHumanHS(pid)) then return end
		local old = pending[pid]
		if old and old.turn ~= Game.GetCurrentGameTurn() then
			local prev = cur; cur = "回合时序"
			check("回合 " .. old.turn .. " 原 mod 已处理", false, "整个回合都没等到原 mod 处理，也没有足够的事件回放来超时")
			cur = prev
		end
		pending[pid] = { n = 0, turn = Game.GetCurrentGameTurn() }
		TryRun(pid, Events.GameCoreEventPlaybackComplete == nil)
	end)
else
	log("ERROR 没有 Events.PlayerTurnActivated，回合检查不会运行")
end
if Events.GameCoreEventPlaybackComplete then
	Events.GameCoreEventPlaybackComplete.Add(function()
		for pid, p in pairs(pending) do p.n = p.n + 1; TryRun(pid, p.n > 30) end
	end)
else
	log("WARN 没有 Events.GameCoreEventPlaybackComplete：原 mod 晚于本脚本时只记时序失败")
end
-- 主脚本最后一行写入 HSA_GAMEPLAY_LOADED。查完清掉，这样同一进程里再读档时，看到的只会是那次载入写的值
if Events.LoadScreenClose then
	Events.LoadScreenClose.Add(function()
		RunGroup("主脚本载入", function()
			local v = ExposedMembers and ExposedMembers.HSA_GAMEPLAY_LOADED
			check("Hongshan_Gameplay.lua 已载入并跑到末尾", v ~= nil,
				v or "没有标记：到 Lua.log 里找 Hongshan_Gameplay.lua 的 Syntax Error 或 Error loading file")
			if ExposedMembers then ExposedMembers.HSA_GAMEPLAY_LOADED = nil end
		end)
		Status("载入画面关闭后")
	end)
else
	log("ERROR 没有 Events.LoadScreenClose，不会检查主脚本是否载入")
end
log("loaded " .. VERSION)
