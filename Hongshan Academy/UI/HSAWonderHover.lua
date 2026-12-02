-- Placement and Yuanyuan previews, next to the mouse, for the interface modes where the native
-- plot tooltip does not show them.
include("HSAWonderYields")
local WIDTH, FALLBACK_X, FALLBACK_Y = 304, 18, 135
local POLL_INTERVAL, HOVER_TIME, WONDER_HOVER_TIME = 0.08, 0.24, 0.65
local elapsed, dwell, lastPlot = 0, 0, nil
local shown, shownTitle, shownDetails = false, nil, nil
local panelHeight = 116
local loggedShow = false

-- The native plot tooltip (UI/HSAPlotToolTip.lua) shows the same lines and reports each interface
-- mode it works in; this panel is the fallback for the modes where it does not (v0.6.29).
local PlotSupplement = HSAWonderYields.PlotSupplement
local nativeModes = { wonder = {}, supplement = {} }
pcall(function()
    LuaEvents.HSA_NativeTooltip.Add(function(mode, kind)
        local modes = nativeModes[kind]
        if mode ~= nil and modes and not modes[mode] then
            modes[mode] = true
            print("HSAWonderHover: the plot tooltip shows the details in interface mode " .. tostring(mode))
        end
    end)
end)

local function Hide()
    if shown then Controls.HoverPanel:SetHide(true) end
    shown = false
end

local function PositionPanel()
    local x, y = FALLBACK_X, FALLBACK_Y
    -- The normalized mouse position times the UI size stays right when the UI is scaled.
    local okN, nx, ny = pcall(UIManager.GetNormalizedMousePos, UIManager)
    local okS, sw, sh = pcall(UIManager.GetScreenSizeVal, UIManager)
    if okN and okS and type(nx) == "number" and type(ny) == "number" and type(sw) == "number" and type(sh) == "number"
        and nx >= 0 and nx <= 1 and ny >= 0 and ny <= 1 and sw > WIDTH then
        x = math.max(8, math.min(nx * sw - WIDTH - 18, sw - WIDTH - 8))
        y = math.max(8, math.min(ny * sh - panelHeight - 18, sh - panelHeight - 8))
        Controls.HoverPanel:SetOffsetVal(x, y)
        return x, y
    end
    if UIManager.GetMousePos and UIManager.GetScreenSizeVal then
        local ok, mouseX, mouseY = pcall(UIManager.GetMousePos, UIManager)
        local sizeOK, screenWidth, screenHeight = pcall(UIManager.GetScreenSizeVal, UIManager)
        if ok and sizeOK and type(mouseX) == "number" and type(mouseY) == "number"
            and type(screenWidth) == "number" and type(screenHeight) == "number" then
            x = math.max(8, math.min(mouseX - WIDTH - 18, screenWidth - WIDTH - 8))
            y = math.max(8, math.min(mouseY - panelHeight - 18, screenHeight - panelHeight - 8))
        end
    end
    Controls.HoverPanel:SetOffsetVal(x, y)
    return x, y
end

-- Diagnostics in Lua.log, each line once: what the update callback receives and why a hovered
-- wonder shows nothing.
local logged = {}
local function LogOnce(key, text)
    if logged[key] then return end
    logged[key] = true
    print("HSAWonderHover: " .. text)
end

-- Some setups call the update callback without the frame time: count such a frame as 1/60 s.
local function Update(delta)
    if type(delta) ~= "number" or delta <= 0 then
        LogOnce("nodelta", "update called without frame time (" .. tostring(delta) .. "), counting frames")
        delta = 1 / 60
    else
        LogOnce("delta", "update running, frame time " .. tostring(delta))
    end
    elapsed = elapsed + delta
    if elapsed < POLL_INTERVAL then return end
    local step = elapsed
    elapsed = 0
    local okView, worldView = pcall(function() return ContextPtr:LookUpControl("/InGame/WorldViewControls") end)
    if okView and worldView and worldView:IsHidden() then
        lastPlot, dwell = nil, 0
        Hide()
        return
    end
    local player = Game.GetLocalPlayer()
    local okPlot, plotID = pcall(UI.GetCursorPlotID)
    if not okPlot then
        LogOnce("cursor", "UI.GetCursorPlotID failed: " .. tostring(plotID))
        plotID = nil
    end
    if player == nil or player < 0 or type(plotID) ~= "number" or plotID < 0 then
        lastPlot, dwell = nil, 0
        Hide()
        return
    end
    if plotID ~= lastPlot then
        lastPlot, dwell = plotID, 0
        Hide()
        return
    end
    dwell = dwell + step
    if dwell < HOVER_TIME then return end

    local plot = Map.GetPlotByIndex(plotID)
    local visibility = PlayersVisibility[player]
    if not plot or not visibility or not visibility:IsRevealed(plot:GetX(), plot:GetY()) then
        Hide()
        return
    end
    local title, lines
    local kind = "supplement"
    if plot:GetOwner() == player and HSAWonderYields.IsSi(player) then
        local id = HSAWonderYields.WonderAt(plot)
        if id then
            lines = HSAWonderYields.Details(plot, false, id)
            if lines then
                title = Locale.Lookup(GameInfo.Buildings[id].Name)
                kind = "wonder"
            end
        end
    end
    if kind == "wonder" and dwell < WONDER_HOVER_TIME then
        Hide()
        return
    end
    if not title then title, lines = PlotSupplement(plot, player) end
    local okMode, mode = pcall(UI.GetInterfaceMode)
    if okMode and mode ~= nil and nativeModes[kind][mode] then
        Hide()
        return
    end
    local details = lines and table.concat(lines, "[NEWLINE]") or nil
    if not title then
        Hide()
        return
    end
    if title ~= shownTitle or details ~= shownDetails then
        shownTitle, shownDetails = title, details
        Controls.HoverTitle:SetText(title)
        Controls.HoverDetails:SetText(details)
        local titleHeight = math.max(22, Controls.HoverTitle:GetSizeY())
        Controls.HoverDetails:SetOffsetVal(12, titleHeight + 14)
        panelHeight = titleHeight + 25 + Controls.HoverDetails:GetSizeY()
        Controls.HoverPanel:SetSizeVal(WIDTH, panelHeight)
        Controls.HoverBackground:SetSizeVal(WIDTH, panelHeight)
    end
    local px, py = PositionPanel()
    if not loggedShow then
        loggedShow = true
        print("HSAWonderHover: first panel at " .. tostring(px) .. "," .. tostring(py) .. " for " .. tostring(title))
    end
    if not shown then Controls.HoverPanel:SetHide(false) end
    shown = true
end

-- AddUserInterfaces loads InGame add-in contexts hidden, which suppresses SetUpdate ticks until shown.
local function EnsureActive()
    if ContextPtr and ContextPtr.SetHide and (not ContextPtr.IsHidden or ContextPtr:IsHidden()) then
        ContextPtr:SetHide(false)
    end
end
EnsureActive()
if Events and Events.LoadGameViewStateDone then
    Events.LoadGameViewStateDone.Add(EnsureActive)
end

-- an error inside the callback is logged once instead of silently stopping the panel
ContextPtr:SetUpdate(function(delta)
    local ok, err = pcall(Update, delta)
    if not ok then LogOnce("err" .. tostring(err), "error: " .. tostring(err)) end
end)
print("HSAWonderHover: loaded")
