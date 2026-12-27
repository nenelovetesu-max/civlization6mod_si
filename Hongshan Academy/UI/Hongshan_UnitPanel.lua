-- Extend the unit panel. The game lays out all command buttons.
-- 和而不同 (Harmony in Diversity) replaces this panel with its own DL_UnitPanel.lua; when that
-- file is present, build on it so both mods keep their buttons. Otherwise use the Gathering
-- Storm panel. (This file loads last, see the modinfo LoadOrder.)
if GetUnitActionsTable == nil then pcall(include, "DL_UnitPanel") end
if GetUnitActionsTable == nil then include("UnitPanel_Expansion2") end

-- HD_Utils exports this sorter from UnitPanel. The production and tree tooltips
-- and the Civilopedia all call the shared export, even from other UI contexts.
local utils = ExposedMembers.DLHD and ExposedMembers.DLHD.Utils
if utils and type(utils.GetSortedAdjacencyBonuses) == "function" then
    include("HSAAdjacency")
    local sortAdjacencies = utils.GetSortedAdjacencyBonuses
    function utils.GetSortedAdjacencyBonuses(kind, objectType)
        if kind ~= "DistrictType" then return sortAdjacencies(kind, objectType) end
        return HSAAdjacency.WithDistrictRows(sortAdjacencies, kind, objectType)
    end
end

-- the wonder on a tile, finished ones included (shared with the plot tooltip)
include("HSAWonderYields")
include("HSAMoliangAir")

-- Manual wonder production for the selected Moliang.
local moliang = GameInfo.Units["UNIT_HONGSHAN_MOLIANG"]
-- The mod's own GlobalParameters row is read from GameInfo; the GlobalParameters.NAME
-- shortcut only holds the base game's values.
local function ModParameter(name, default)
    local value
    pcall(function()
        local row = GameInfo.GlobalParameters[name]
        if row then value = tonumber(row.Value) end
    end)
    if value == nil then
        pcall(function() value = tonumber(GlobalParameters[name]) end)
    end
    return value or default
end
local percent = ModParameter("HSA_MOLIANG_RUSH_PERCENT", 5)
-- 落款 (same numbers as Scripts/Hongshan_Gameplay.lua)
local SIGNOFF_PCT = ModParameter("HSA_MOLIANG_SIGNOFF_PERCENT", 10)
local SIGNOFF_REFUND_PCT = 1

-- The plot index of a wonder's construction site from the build queue, or nil.
-- Accepts a plot index or a plot object; tries the index first, then the hash.
local function ConstructionSite(queue, row)
    for _, key in ipairs({ row.Index, row.Hash }) do
        local ok, site = pcall(function() return queue:GetConstructionPlot(key) end)
        if ok and site ~= nil then
            if type(site) ~= "number" then
                local okIndex, index = pcall(function() return site:GetIndex() end)
                site = okIndex and index or nil
            end
            if type(site) == "number" and site >= 0 then return site end
        end
    end
    return nil
end

local function SelectedMoliang()
    local unit = UI.GetHeadSelectedUnit()
    if unit and moliang and unit:GetUnitType() == moliang.Index and unit:GetOwner() == Game.GetLocalPlayer() then
        return unit
    end
end

-- 加速 and 落款 reach every wonder on the unit's tile or the six tiles around it
-- (HSAWonderYields.WonderSites; modinfo 83 added adjacent Mountains, modinfo 87 every adjacent
-- tile). Both build a list of targets, each with the tile (PlotID), the wonder's name and the
-- request (Params). One target is served straight from the button; with several the button asks
-- for a tile on the map (see 选格 below).
local function RushTargets(unit, charges)
    local targets = {}
    for _, plot in ipairs(HSAWonderYields.WonderSites(unit)) do
        local city = Cities.GetPlotPurchaseCity(plot)
        if city and plot:GetOwner() == unit:GetOwner() and city:GetOwner() == unit:GetOwner() then
            local queue = city:GetBuildQueue()
            local row = GameInfo.Buildings[queue:GetCurrentProductionTypeHash()]
            if row and (row.IsWonder == true or row.IsWonder == 1) and not city:GetBuildings():HasBuilding(row.Index) then
                local site = ConstructionSite(queue, row)
                if site == plot:GetIndex() or (site == nil and HSAWonderYields.WonderAt(plot, city) == row.Index) then
                    local cost, progress = queue:GetBuildingCost(row.Index), queue:GetBuildingProgress(row.Index)
                    if cost > progress and progress >= 0 then
                        targets[#targets + 1] = {
                            PlotID = plot:GetIndex(), Name = Locale.Lookup(row.Name),
                            Amount = math.min(math.floor(cost * percent / 100 + 0.5), cost - progress),
                            Params = {
                                OnStart = "HSA_MoliangRush", UnitID = unit:GetID(), Charges = charges,
                                Turn = Game.GetCurrentGameTurn(), CityID = city:GetID(), PlotID = plot:GetIndex(),
                                WonderID = row.Index, Cost = cost, Progress = progress,
                                Revision = city:GetProperty("HSA_RUSH_REVISION") or 0
                            },
                        }
                    end
                end
            end
        end
    end
    return targets
end

-- The wonders the unit can hurry now (nil when there are none) and the button's tooltip.
local function RushState(unit, charges)
    if charges <= 0 then return nil, Locale.Lookup("LOC_HSA_UI_RUSH_NO_CHARGES_TT") end
    if not Players[unit:GetOwner()]:IsTurnActive() then return nil, Locale.Lookup("LOC_HSA_UI_RUSH_WAIT_TT") end
    local targets = RushTargets(unit, charges)
    if #targets == 0 then return nil, Locale.Lookup("LOC_HSA_UI_RUSH_NOT_HERE_TT") end
    if #targets == 1 then
        return targets, Locale.Lookup("LOC_HSA_UI_RUSH_TT", targets[1].Name, targets[1].Amount, charges)
    end
    local tip = { Locale.Lookup("LOC_HSA_UI_PICK_TT", #targets) }
    for _, target in ipairs(targets) do
        tip[#tip + 1] = Locale.Lookup("LOC_HSA_UI_PICK_RUSH_LINE", target.Name, target.Amount)
    end
    tip[#tip + 1] = Locale.Lookup("LOC_HSA_UI_PICK_RUSH_COST", charges)
    return targets, table.concat(tip, "[NEWLINE]")
end

local wonderCommand = GameInfo.UnitCommands["UNITCOMMAND_WONDER_PRODUCTION"]

local retireCommand = GameInfo.UnitCommands["UNITCOMMAND_ACTIVATE_GREAT_PERSON"]
local signoffCommand = {
    CategoryInUI = retireCommand and retireCommand.CategoryInUI or "SPECIFIC",
    Icon = "ICON_HSA_MOLIANG_SIGNOFF",
    Sound = retireCommand and retireCommand.Sound,
    HotkeyId = retireCommand and retireCommand.HotkeyId,
}
local signoffTag = DB.MakeHash("HSA_MoliangSignoff")
local signoffButton

-- A finished wonder can no longer be built, so the build queue may report no cost for it.
-- Use the wonder's cost on this game speed then, as the gameplay script does for the AI.
local function WonderCost(queue, row)
    local ok, cost = pcall(function() return queue:GetBuildingCost(row.Index) end)
    if ok and type(cost) == "number" and cost > 0 then return cost end
    local mult = 1
    local okSpeed, speed = pcall(function() return GameInfo.GameSpeeds[GameConfiguration.GetGameSpeedType()] end)
    if okSpeed and speed and tonumber(speed.CostMultiplier) then mult = tonumber(speed.CostMultiplier) / 100 end
    local base = math.floor((tonumber(row.Cost) or 0) * mult + 0.5)
    if base > 0 then return base end
    return nil
end
-- The wonders a 墨魉 can sign off on, finished or under construction, in the same reach as 加速
-- (its own tile first). Each entry has the wonder's tile, its city and build queue, the wonder
-- row and whether it stands.
local function SignoffSites(unit, owner)
    local sites = {}
    for _, plot in ipairs(HSAWonderYields.WonderSites(unit)) do
        local city = Cities.GetPlotPurchaseCity(plot)
        if city and plot:GetOwner() == owner and city:GetOwner() == owner then
            local queue = city:GetBuildQueue()
            -- v0.6.29: the wonder is found on the tile even when the tile's own marker is missing (some
            -- mod sets), so a finished wonder offers Sign Off with every charge as overflow
            local here = HSAWonderYields.WonderAt(plot, city)
            local finished = here ~= nil and HSAWonderYields.IsCompletedWonder(plot, here, city)
            local production = not finished and queue and queue:GetCurrentProductionTypeHash() or nil
            local row = (finished or production ~= nil) and GameInfo.Buildings[finished and here or production] or nil
            if row and (row.IsWonder == true or row.IsWonder == 1) then
                local site = not finished and ConstructionSite(queue, row) or nil
                if finished or site == plot:GetIndex() or (site == nil and here == row.Index) then
                    sites[#sites + 1] = { plot = plot, city = city, queue = queue, row = row, finished = finished }
                end
            end
        end
    end
    return sites
end

-- What signing off on one site would do with all the unit's charges, or nil without a cost.
local function SignoffPreview(site, charges)
    local cost = WonderCost(site.queue, site.row)
    if not cost then return nil end
    local per = cost * SIGNOFF_PCT / 100
    local progress = site.finished and 0 or site.queue:GetBuildingProgress(site.row.Index)
    local spent, overflow, applied, excess = 0, charges, 0, 0
    local remaining = cost - progress
    if not site.finished and remaining > 0 then
        local needed = math.max(1, math.ceil((remaining - 0.5) / per - 1e-9))
        spent = math.min(charges, needed)
        local amount = math.floor(per * spent + 0.5)
        applied = math.min(amount, remaining)
        excess = math.max(0, amount - remaining)
        overflow = amount >= remaining and (charges - spent) or 0
    end
    local refund = overflow > 0 and (excess + math.floor(cost * overflow * SIGNOFF_REFUND_PCT / 100 + 0.5)) or 0
    return { cost = cost, progress = progress, spent = spent, overflow = overflow, applied = applied, refund = refund }
end

-- The wonders the unit can sign off on now (nil when there are none) and the button's tooltip.
local function SignoffState(unit)
    local charges = unit:GetProperty("HSA_CHARGES") or 0
    local owner = unit:GetOwner()
    if not Players[owner]:IsTurnActive() then return nil, Locale.Lookup("LOC_HSA_UI_RUSH_WAIT_TT") end
    local sites = SignoffSites(unit, owner)
    if #sites == 0 then return nil, Locale.Lookup("LOC_HSA_SIGNOFF_SITE") end
    if charges <= 0 then
        local title = Locale.Lookup("LOC_HSA_SIGNOFF_NAME") .. " · " .. Locale.Lookup(sites[1].row.Name)
        return nil, title .. "[NEWLINE]" .. Locale.Lookup("LOC_HSA_UI_RUSH_NO_CHARGES_TT")
    end
    local targets = {}
    for _, site in ipairs(sites) do
        local preview = SignoffPreview(site, charges)
        if preview then
            targets[#targets + 1] = {
                PlotID = site.plot:GetIndex(), Name = Locale.Lookup(site.row.Name),
                Finished = site.finished, Preview = preview,
                Params = {
                    OnStart = "HSA_MoliangSignoff", UnitID = unit:GetID(), Charges = charges,
                    Turn = Game.GetCurrentGameTurn(), CityID = site.city:GetID(), PlotID = site.plot:GetIndex(),
                    WonderID = site.row.Index, Cost = preview.cost, Progress = preview.progress,
                    Finished = site.finished and 1 or 0, Revision = site.city:GetProperty("HSA_RUSH_REVISION") or 0
                },
            }
        end
    end
    if #targets == 0 then return nil, Locale.Lookup("LOC_HSA_SIGNOFF_SITE") end
    if #targets == 1 then
        local target, p = targets[1], targets[1].Preview
        local tip = {
            Locale.Lookup("LOC_HSA_SIGNOFF_NAME") .. " · " .. target.Name,
            Locale.Lookup("LOC_HSA_SIGNOFF_CHARGE_PREVIEW", p.spent, p.overflow),
            Locale.Lookup("LOC_HSA_SIGNOFF_BUILD", p.applied),
        }
        if p.overflow > 0 then
            table.insert(tip, Locale.Lookup(target.Finished and "LOC_HSA_FINISHED_ODDS" or "LOC_HSA_SIGNOFF_PREVIEW_ODDS"))
        end
        table.insert(tip, Locale.Lookup("LOC_HSA_SIGNOFF_PREVIEW_REFUND", p.refund))
        return targets, table.concat(tip, "[NEWLINE]")
    end
    local tip = { Locale.Lookup("LOC_HSA_SIGNOFF_NAME"), Locale.Lookup("LOC_HSA_UI_PICK_TT", #targets) }
    for _, target in ipairs(targets) do
        local p = target.Preview
        if target.Finished then
            tip[#tip + 1] = Locale.Lookup("LOC_HSA_UI_PICK_SIGNOFF_DONE_LINE", target.Name, p.overflow, p.refund)
        else
            tip[#tip + 1] = Locale.Lookup("LOC_HSA_UI_PICK_SIGNOFF_LINE", target.Name, p.applied, p.spent, p.overflow, p.refund)
        end
    end
    return targets, table.concat(tip, "[NEWLINE]")
end

local rushButton

local function CommandState(unit, charges)
    local params, detail = RushState(unit, charges)
    return params, Locale.Lookup("LOC_HSA_UI_RUSH") .. "[NEWLINE]" .. detail
end

-- Add the charge row to the same list the stock panel uses for range and movement.
local originalStats = FilterUnitStatsFromUnitData
if originalStats then
    function FilterUnitStatsFromUnitData(data, ignore)
        local rows = originalStats(data, ignore)
        if data and moliang and data.UnitType == moliang.Index then
            local unit = Players[data.Owner] and Players[data.Owner]:GetUnits():FindID(data.UnitID)
            if unit then
                local strength = 0
                for _, id in ipairs(unit:GetAbility():GetAbilities() or {}) do
                    local ability = GameInfo.UnitAbilities[id]
                    local name = ability and ability.UnitAbilityType or id
                    if name == "ABILITY_HSA_QIBI" then
                        strength = strength + 2
                    elseif name == "ABILITY_HSA_ZIZAI" then
                        strength = strength + 5
                    elseif type(name) == "string" then
                        local era = name:match("^ABILITY_HONGSHAN_MOLIANG_ERA_(%d+)$")
                        if era then
                            local args = GameInfo.ModifierArguments
                            for arg in args() do
                                if arg.ModifierId == "HSA_MOLIANG_ERA_CS_" .. era and arg.Name == "Amount" then
                                    strength = strength + tonumber(arg.Value)
                                    break
                                end
                            end
                        else
                            local growth = name:match("^ABILITY_HONGSHAN_MOLIANG_GROWTH_(%d+)$")
                            if growth then
                                local args = GameInfo.ModifierArguments
                                for arg in args() do
                                    if arg.ModifierId == "HSA_MOLIANG_GROWTH_CS_" .. growth and arg.Name == "Amount" then
                                        strength = strength + tonumber(arg.Value)
                                        break
                                    end
                                end
                            end
                        end
                    end
                end
                local hasRange = false
                for _, row in ipairs(rows) do
                    if row.Type == "BaseMoves" then
                        row.Value = unit:GetMaxMoves()
                    elseif ignore == nil and (row.Label == "LOC_HUD_UNIT_PANEL_STRENGTH" or row.Label == "LOC_HUD_UNIT_PANEL_RANGED_STRENGTH") then
                        row.Value = row.Value + strength
                    end
                    if row.Label == "LOC_HUD_UNIT_PANEL_ATTACK_RANGE" then hasRange = true end
                end
                if not hasRange then
                    table.insert(rows,{Value=data.Range or moliang.Range or 0,Label="LOC_HUD_UNIT_PANEL_ATTACK_RANGE",FontIcon="[ICON_Range_Large]",IconName="ICON_RANGE"})
                end
                table.insert(rows,{Value=unit:GetProperty("HSA_CHARGES") or 0,Label="LOC_HSA_UNIT_STAT_BUILD_CHARGES",FontIcon="[ICON_Charges_Large]",IconName="ICON_BUILD_CHARGES"})
            end
        end
        return rows
    end
end

-- Some unit panels discard the ranged command for a melee-class unit. Ask the
-- engine for legal targets and open the native targeting mode with its operation ID.
local function RangedAction(unit, actions)
    local op = GameInfo.UnitOperations and GameInfo.UnitOperations["UNITOPERATION_RANGE_ATTACK"]
    if not op or not UnitManager.GetOperationTargets then return end
    local ok, results = pcall(UnitManager.GetOperationTargets, unit, op.Hash)
    if not ok or type(results) ~= "table" then return end
    local legal = false
    local modifiers = results[UnitOperationResults.MODIFIERS]
    if modifiers ~= nil and type(modifiers) ~= "table" then return end
    for _, flag in ipairs(modifiers or {}) do
        if flag == UnitOperationResults.MODIFIER_IS_TARGET then legal=true; break end
    end
    local function canAim(u)
        if u:GetMovesRemaining() <= 0 then return false end
        local ok, remaining = pcall(function() return u:GetAttacksRemaining() end)
        return not ok or type(remaining) ~= "number" or remaining > 0
    end
    legal = legal and canAim(unit)
    local function aim()
        local selected = SelectedMoliang()
        if selected and selected:GetID() == unit:GetID() and canAim(selected) then
            UI.SetInterfaceMode(InterfaceModeTypes.RANGE_ATTACK,{[UnitOperationTypes.PARAM_OPERATION_TYPE]=op.Hash})
        end
    end
    local group = actions[op.CategoryInUI] or actions.SPECIFIC
    for _, action in ipairs(group) do
        if action.userTag == op.Hash then
            action.Disabled = not legal
            if legal then
                action.CallbackFunc = aim
            end
            return
        end
    end
    AddActionToTable(actions,op,not legal,Locale.Lookup(op.Description),op.Hash,aim)
end

-- Harmony in Diversity skips detailed results for individual build actions.
-- Ask for the stock preview without changing the action or its callback.
local function RestoreImprovementPreviews(unit, actions)
    for _, action in ipairs(actions.BUILD or {}) do
        local operation = action.userTag
        if not action.Disabled and IsBuildingImprovement(operation) and action.CallbackVoid1 then
            local improvement = GameInfo.Improvements[action.CallbackVoid1]
            if improvement then
                local parameters = GetBuildImprovementParameters(operation, unit)
                parameters[UnitOperationTypes.PARAM_IMPROVEMENT_TYPE] = improvement.Index
                local _, results = UnitManager.CanStartOperation(unit, operation, nil, parameters, true)
                local descriptions = results and results[UnitOperationResults.ADDITIONAL_DESCRIPTION]
                for _, description in ipairs(descriptions or {}) do
                    local line = Locale.Lookup(description)
                    local tooltip = "[NEWLINE]" .. action.helpString .. "[NEWLINE]"
                    if line ~= "" and not tooltip:find("[NEWLINE]" .. line .. "[NEWLINE]", 1, true) then
                        action.helpString = action.helpString .. "[NEWLINE]" .. line
                    end
                end
            end
        end
    end
end

-- 选格 (modinfo 87): with several wonders in reach, 加速 / 落款 asks for a tile on the map, as the
-- Military Engineer's tunnel does (WorldInput_Expansion2.lua): the target tiles get the same
-- green placement marker and the cursor turns into the targeting cursor. Contexts declared after
-- WorldInput in InGame.xml see mouse input first, and a handler that returns true keeps it from
-- the map (MinimapPanel.lua takes its own clicks that way), so a left click on a marked tile is
-- taken here; any other click goes on to the map as usual. Right click, Esc, another selection,
-- another interface mode or the end of the turn leaves the pick. The request for the clicked
-- tile is rebuilt from the live state, never from the snapshot taken when the pick opened.
local PICK_OVERLAY = "PlacementValidOverlay"
local pick -- { kind = "rush" | "signoff", owner, unitID, plots = { [plotID] = true }, pressed }

local airTag = DB.MakeHash("HSA_MoliangAirStrike")
local airCommand = GameInfo.UnitOperations and GameInfo.UnitOperations["UNITOPERATION_RANGE_ATTACK"]
local function AirTargets(unit)
    local owner = unit:GetOwner()
    local visibility = PlayersVisibility and PlayersVisibility[owner]
    if not visibility or not HSAMoliangAir.CanFire(unit) or not Players[owner]:IsTurnActive() then return end
    local diplomacy = Players[owner]:GetDiplomacy()
    local candidates = {}
    for _, other in ipairs(PlayerManager.GetAlive()) do
        if other:GetID() ~= owner and diplomacy:IsAtWarWith(other:GetID()) then
            for _, target in other:GetUnits():Members() do
                local plot = HSAMoliangAir.TargetPlot(unit, target, diplomacy, visibility)
                if plot then
                    local plotID = plot:GetIndex()
                    local hp = target:GetMaxDamage() - target:GetDamage()
                    local previous = candidates[plotID]
                    if not previous or hp < previous.hp or (hp == previous.hp and target:GetID() < previous.id) then
                        candidates[plotID] = { hp = hp, id = target:GetID(), PlotID = plotID,
                            Params = { OnStart = "HSA_MoliangAirStrike", UnitID = unit:GetID(),
                                TargetOwner = target:GetOwner(), TargetID = target:GetID(), PlotID = plotID,
                                Moves = unit:GetMovesRemaining(), Turn = Game.GetCurrentGameTurn(),
                                Revision = unit:GetProperty("HSA_AIR_STRIKE_REV") or 0 } }
                    end
                end
            end
        end
    end
    local targets = {}
    for _, candidate in pairs(candidates) do targets[#targets + 1] = candidate end
    table.sort(targets, function(a, b) return a.PlotID < b.PlotID end)
    return targets
end

local function PickTargets(unit, kind)
    if kind == "rush" then return RushState(unit, unit:GetProperty("HSA_CHARGES") or 0) end
    if kind == "air" then return AirTargets(unit) end
    return SignoffState(unit)
end

local function PickOverlay()
    local ok, overlay = pcall(UILens.GetOverlay, PICK_OVERLAY)
    if ok then return overlay end
end

local function ShowPickPlots(targets)
    local plots, list = {}, {}
    for _, target in ipairs(targets) do
        plots[target.PlotID] = true
        list[#list + 1] = target.PlotID
    end
    pick.plots = plots
    -- the panel refreshes on many events; redraw the markers only when the tiles change
    local key = table.concat(list, ",")
    if pick.key == key then return end
    pick.key = key
    local overlay = PickOverlay()
    if overlay then
        pcall(function()
            overlay:ClearAll()
            overlay:CreateSprites(list, "Placement_Valid", 0)
        end)
    end
end

local function EndPick()
    if not pick then return end
    pick = nil
    local overlay = PickOverlay()
    -- the tunnel mode owns the overlay while it is active
    if overlay and UI.GetInterfaceMode() ~= InterfaceModeTypes.BUILD_IMPROVEMENT_ADJACENT then
        pcall(function() overlay:ClearAll() end)
    end
    pcall(function() UIManager:SetUICursor(CursorTypes.NORMAL) end)
end

-- The pick's unit, while it is still the selected 墨魉.
local function PickUnit()
    local unit = pick and SelectedMoliang()
    if unit and unit:GetID() == pick.unitID and unit:GetOwner() == pick.owner then return unit end
end

-- The action buttons: a single target is served at once; several open the pick, and a second
-- click on the same button closes it.
local function ActivateTarget(unit, kind)
    if pick and pick.kind == kind and pick.unitID == unit:GetID() then
        EndPick()
        return
    end
    EndPick()
    local targets = PickTargets(unit, kind)
    if not targets or #targets == 0 then return end
    if #targets == 1 then
        UI.RequestPlayerOperation(unit:GetOwner(), PlayerOperations.EXECUTE_SCRIPT, targets[1].Params)
        return
    end
    if UI.GetInterfaceMode() ~= InterfaceModeTypes.SELECTION then
        UI.SetInterfaceMode(InterfaceModeTypes.SELECTION)
    end
    pick = { kind = kind, owner = unit:GetOwner(), unitID = unit:GetID() }
    ShowPickPlots(targets)
    pcall(function() UIManager:SetUICursor(CursorTypes.RANGE_ATTACK) end)
end

-- Keep the marked tiles in step with the live targets while the pick is open.
local function RefreshPick()
    if not pick then return end
    local unit = PickUnit()
    local targets = unit and PickTargets(unit, pick.kind)
    if targets and #targets > 0 then ShowPickPlots(targets) else EndPick() end
end

-- True when the pick takes the input. A press on a marked tile is kept from the map until the
-- button is released (the map would start dragging otherwise); a release on a live target sends
-- its request, a release elsewhere keeps the pick open.
local function PickInput(input)
    local msg = input:GetMessageType()
    if msg == MouseEvents.LButtonDown then
        pick.pressed = pick.plots[UI.GetCursorPlotID()] == true
        return pick.pressed
    elseif msg == MouseEvents.MouseMove then
        if pick.pressed and not input:IsLButtonDown() then pick.pressed = false end
        return pick.pressed == true
    elseif msg == MouseEvents.LButtonUp then
        if not pick.pressed then return false end
        pick.pressed = false
        local plotID = UI.GetCursorPlotID()
        local unit = PickUnit()
        local targets = unit and PickTargets(unit, pick.kind)
        for _, target in ipairs(targets or {}) do
            if target.PlotID == plotID then
                local owner = pick.owner
                EndPick()
                UI.RequestPlayerOperation(owner, PlayerOperations.EXECUTE_SCRIPT, target.Params)
                return true
            end
        end
        if targets and #targets > 0 then ShowPickPlots(targets) else EndPick() end
        return true
    elseif msg == MouseEvents.RButtonDown then
        return true
    elseif msg == MouseEvents.RButtonUp then
        EndPick()
        return true
    elseif msg == KeyEvents.KeyUp and input:GetKey() == Keys.VK_ESCAPE then
        EndPick()
        return true
    end
    return false
end

-- The stock panel registered its handler while it loaded; take the global name as well, in case
-- anything registers OnInputHandler again later.
local baseInputHandler = OnInputHandler
function OnInputHandler(input)
    if pick then
        local ok, taken = pcall(PickInput, input)
        if not ok then
            print("Hongshan target selection: " .. tostring(taken))
            EndPick()
        elseif taken then
            return true
        end
    end
    if baseInputHandler then return baseInputHandler(input) end
    return false
end
ContextPtr:SetInputHandler(OnInputHandler, true)

if Events.UnitSelectionChanged then
    Events.UnitSelectionChanged.Add(function() if pick and not PickUnit() then EndPick() end end)
end
if Events.InterfaceModeChanged then
    Events.InterfaceModeChanged.Add(function(_, newMode)
        if pick and newMode ~= InterfaceModeTypes.SELECTION then EndPick() end
    end)
end
for _, name in ipairs({ "UnitMoveComplete", "UnitRemovedFromMap" }) do
    if Events[name] then
        Events[name].Add(function(playerID, unitID)
            if pick and playerID == pick.owner and unitID == pick.unitID then EndPick() end
        end)
    end
end
if Events.LocalPlayerTurnEnd then Events.LocalPlayerTurnEnd.Add(EndPick) end

local practiceTag = DB.MakeHash("HSA_MoliangPractice")
local promoteCommand = GameInfo.UnitCommands["UNITCOMMAND_PROMOTE"]
local pointing = GameInfo.UnitPromotions and GameInfo.UnitPromotions["PROMOTION_HSA_DIANJING"]
local shownPractice
local function AddPracticeAction(unit, actions)
    if not pointing or not promoteCommand or not unit:GetExperience():HasPromotion(pointing.Index) then
        shownPractice = nil
        return
    end
    local owner, id = unit:GetOwner(), unit:GetID()
    local rank = unit:GetProperty("HSA_PRACTICE_RANK") or 0
    local progress = unit:GetProperty("HSA_PRACTICE_XP") or 0
    shownPractice = { owner = owner, id = id, rank = rank, progress = progress }
    local cost = (5 + rank) * ModParameter("HSA_MOLIANG_PRACTICE_STEP", 15)
    local title = Locale.Lookup("LOC_HSA_MOLIANG_PRACTICE_NAME")
    local tip = title .. "[NEWLINE]" .. Locale.Lookup("LOC_HSA_MOLIANG_PRACTICE_TT", progress, cost)
    AddActionToTable(actions, promoteCommand, progress < cost or not Players[owner]:IsTurnActive(), tip, practiceTag, function()
        local selected = SelectedMoliang()
        if selected and selected:GetOwner() == owner and selected:GetID() == id then
            UI.RequestPlayerOperation(owner, PlayerOperations.EXECUTE_SCRIPT, {
                OnStart = "HSA_MoliangPractice", UnitID = id, Rank = rank, Turn = Game.GetCurrentGameTurn(),
            })
        end
    end)
end

local baseActions = GetUnitActionsTable
function GetUnitActionsTable(unit)
    local actions = baseActions(unit)
    if actions and unit and GameInfo.HD_Improvement_Classification then
        RestoreImprovementPreviews(unit, actions)
    end
    if not actions or not unit or not moliang or unit:GetUnitType() ~= moliang.Index
       or unit:GetOwner() ~= Game.GetLocalPlayer() then return actions end
    local charges = unit:GetProperty("HSA_CHARGES") or 0
    RangedAction(unit, actions)
    AddPracticeAction(unit, actions)
    local air = airCommand and AirTargets(unit)
    if air and #air > 0 then
        AddActionToTable(actions, airCommand, false, Locale.Lookup("LOC_HSA_MOLIANG_AIR_STRIKE"), airTag, function()
            local selected = SelectedMoliang()
            if selected and selected:GetOwner() == unit:GetOwner() and selected:GetID() == unit:GetID() then
                ActivateTarget(selected, "air")
            end
        end)
    end
    local targets, tip = CommandState(unit, charges)
    local owner, id = unit:GetOwner(), unit:GetID()
    local function click()
        local selected = SelectedMoliang()
        if not selected or selected:GetOwner() ~= owner or selected:GetID() ~= id then return end
        ActivateTarget(selected, "rush")
    end
    -- Use the same category and icon as Qin's builder, with the Moliang's own
    -- validated action. Never hand a military unit to the builder charge command.
    if wonderCommand then
        AddActionToTable(actions, wonderCommand, targets == nil, tip, wonderCommand.Hash, click)
        local category = actions[wonderCommand.CategoryInUI] or actions.SPECIFIC
        category[#category].HongshanRush = true
    end
    local signoff, detail = SignoffState(unit)
    local function retire()
        local selected = SelectedMoliang()
        if not selected or selected:GetOwner() ~= owner or selected:GetID() ~= id then return end
        ActivateTarget(selected, "signoff")
    end
    AddActionToTable(actions, signoffCommand, signoff == nil, detail, signoffTag, retire)
    local category = actions[signoffCommand.CategoryInUI] or actions.SPECIFIC
    category[#category].HongshanSignoff = true
    return actions
end

-- The stock panel pools button instances. Drop our reference as soon as the
-- stock renderer assigns that instance to a different action.
local baseButton = AddActionButton
function AddActionButton(instance, action, ...)
    if action.HongshanSignoff then
        signoffButton = instance.UnitActionButton
    elseif signoffButton == instance.UnitActionButton then
        signoffButton = nil
    end
    if action.HongshanRush then
        rushButton = instance.UnitActionButton
    elseif rushButton == instance.UnitActionButton then
        rushButton = nil
    end
    return baseButton(instance, action, ...)
end

local function RefreshRush()
    local unit = SelectedMoliang()
    RefreshPick()

    if unit and signoffButton then
        local params, detail = SignoffState(unit)
        signoffButton:SetToolTipString(detail)
        signoffButton:SetDisabled(params == nil)
        signoffButton:SetAlpha(params and 1 or 0.7)
    end
    if not unit or not rushButton then return end
    local params, tip = CommandState(unit, unit:GetProperty("HSA_CHARGES") or 0)
    rushButton:SetToolTipString(tip)
    rushButton:SetDisabled(params == nil)
    rushButton:SetAlpha(params and 1 or 0.7)
end

for _, name in ipairs({
    "LoadScreenClose", "UnitSelectionChanged", "UnitPromoted", "UnitMoveComplete",
    "UnitPropertyChanged", "CityProductionChanged", "CityProductionUpdated",
    "LocalPlayerChanged", "LocalPlayerTurnBegin", "LocalPlayerTurnEnd", "GameCoreEventPlaybackComplete",
    "UnitRemovedFromMap", "UnitFormCorps", "UnitFormArmy"
}) do
    if Events[name] then Events[name].Add(RefreshRush) end
end
RefreshRush()

if Refresh then
    local function RefreshSelectedMoliang(owner, id)
        local unit = SelectedMoliang()
        if unit and unit:GetOwner() == owner and unit:GetID() == id then Refresh(owner, id) end
    end

    if Events.UnitPropertyChanged then
        Events.UnitPropertyChanged.Add(function(owner, id, name)
            if name == "HSA_CHARGES" or name == "HSA_PRACTICE_RANK" or name == "HSA_PRACTICE_XP"
                or name == "HSA_AIR_STRIKE_REV" or name == "HSA_ATTACKS_USED" or name == "HSA_ATTACK_TURN" then
                RefreshSelectedMoliang(owner, id)
            end
        end)
    end

    -- The native promotion redraw can run before the movement/range state is synchronized.
    local promotedOwner, promotedUnit
    if Events.UnitPromoted then
        Events.UnitPromoted.Add(function(owner, id)
            local unit = SelectedMoliang()
            if unit and unit:GetOwner() == owner and unit:GetID() == id then
                promotedOwner, promotedUnit = owner, id
            end
        end)
    end
    if Events.GameCoreEventPlaybackComplete then
        Events.GameCoreEventPlaybackComplete.Add(function()
            local owner, id = promotedOwner, promotedUnit
            promotedOwner, promotedUnit = nil, nil
            local unit = SelectedMoliang()
            if not unit then return end
            local selectedOwner, selectedID = unit:GetOwner(), unit:GetID()
            local shown = shownPractice
            -- A synced property can reach the UI without a UnitPropertyChanged notification.
            local changed = shown and shown.owner == selectedOwner and shown.id == selectedID
                and (shown.rank ~= (unit:GetProperty("HSA_PRACTICE_RANK") or 0)
                    or shown.progress ~= (unit:GetProperty("HSA_PRACTICE_XP") or 0))
            if changed or (owner == selectedOwner and id == selectedID) then
                Refresh(selectedOwner, selectedID)
            end
        end)
    end
end
