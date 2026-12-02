-- Load the active tooltip before decorating its GetDetails result. HD keeps its own
-- building filters. The barbarian-clans tooltip files are imported by that mode.
if not GetDetails then
    for _, script in ipairs({
        "DL_PlotToolTip", "PlotToolTip_Expansion2_BarbarianClansMode",
        "PlotToolTip_Expansion2", "PlotToolTip"
    }) do
        pcall(include, script)
        if GetDetails then break end
    end
end

include("HSAWonderYields")
local baseDetails = GetDetails
local loggedError = false

-- the line a supplement goes under: the one that is the name (or "- name", or "name (under
-- construction)"), else one that starts with it; nil when there is none
local function FindAnchor(lines, name)
    if not name or name == "" then return nil end
    local construction = name .. " " .. Locale.Lookup("LOC_TOOLTIP_PLOT_CONSTRUCTION_TEXT")
    for index, line in ipairs(lines) do
        if line == name or line == "- " .. name or line == construction then return index end
    end
    for index, line in ipairs(lines) do
        if type(line) == "string" and (line:sub(1, #name) == name or line:sub(1, #name + 2) == "- " .. name) then
            return index
        end
    end
    return nil
end

local function InsertAfter(lines, name, block)
    local index = FindAnchor(lines, name)
    if index == nil then
        for _, line in ipairs(block) do table.insert(lines, line) end
        return
    end
    for k, line in ipairs(block) do table.insert(lines, index + k, line) end
end

local function Decorate(data, lines, wonderID, wonderLines)
    local plot = Map.GetPlotByIndex(data.Index)
    if not plot then return end
    if wonderLines then
        local name = Locale.Lookup(GameInfo.Buildings[wonderID].Name)
        if not FindAnchor(lines, name) then table.insert(lines, name) end
        InsertAfter(lines, name, wonderLines)
        LuaEvents.HSA_NativeTooltip(UI.GetInterfaceMode(), "wonder")
        return
    end
    -- 缘缘庄 housing and production, and Si's kept tile yields when placing
    local title, extra = HSAWonderYields.PlotSupplement(plot, Game.GetLocalPlayer(), data)
    if title then
        local block = {}
        if plot:GetDistrictType() < 0 then table.insert(block,title) end
        for _, line in ipairs(extra) do table.insert(block, line) end
        local districtRow = nil
        local district = plot:GetDistrictType()
        if type(district) == "number" and district >= 0 then districtRow = GameInfo.Districts[district] end
        InsertAfter(lines, districtRow and Locale.Lookup(districtRow.Name) or nil, block)
        -- the native tooltip shows this in the current interface mode: the hover panel
        -- (UI/HSAWonderHover.lua) need not repeat it
        pcall(function() LuaEvents.HSA_NativeTooltip(UI.GetInterfaceMode(), "supplement") end)
    end
end

local function GetWonderBlock(index, data)
    local plot = Map.GetPlotByIndex(index)
    if not plot or not HSAWonderYields.IsSi(Game.GetLocalPlayer()) then return end
    local id, complete = HSAWonderYields.PlotWonder(plot, data)
    if id then return id, HSAWonderYields.Details(plot, complete, id) end
end

local function LogError(err)
    if loggedError then return end
    print("HSAPlotToolTip: " .. tostring(err))
    loggedError = true
end

function GetDetails(data)
    local stock = data
    local wonderID, wonderLines
    if data and data.Index ~= nil then
        local ok, id, block = pcall(GetWonderBlock, data.Index, data)
        if ok then
            wonderID, wonderLines = id, block
        else
            LogError(id)
        end
    end
    if wonderLines then
        stock = {}
        for key, value in pairs(data) do stock[key] = value end
        stock.Yields, stock.DistrictYields = {}, {}
    elseif data and data.DistrictType and not data.IsCity and data.DistrictID ~= -1 then
        local district = GameInfo.Districts[data.DistrictType]
        if district and not district.InternalOnly and not data.DistrictPillaged then
            stock = {}
            for key,value in pairs(data) do stock[key] = value end
            stock.Yields, stock.DistrictYields = {}, {}
            if district.DistrictType ~= "DISTRICT_HONGSHAN_YUANYUAN" then
                for key,value in pairs(data.DistrictYields or {}) do stock.DistrictYields[key]=value end
                for key,value in pairs(data.Yields or {}) do stock.DistrictYields[key]=(stock.DistrictYields[key] or 0)+value end
            end
        end
    end
    local lines = baseDetails(stock)
    if type(lines) ~= "table" or type(data) ~= "table" or data.Index == nil then return lines end
    local ok, err = pcall(Decorate, data, lines, wonderID, wonderLines)
    if not ok then LogError(err) end
    return lines
end
