-- Keep the music lifecycle in the separate InGame context.
-- music ---------------------------------------------------------------------
local MUSIC_STOP_EVENTS = { "Stop_Music_HONGSHAN_ACADEMY", "Stop_Leader_Music_HONGSHAN_ACADEMY" }

local function StopOurMusic()
	for _, e in ipairs(MUSIC_STOP_EVENTS) do
		pcall(function() UI.PlaySound(e) end)
	end
end

local function OnLocalPlayerDefeat(playerID)
	if playerID == Game.GetLocalPlayer() then StopOurMusic() end
end

local function AddEvent(name, fn)
	if Events[name] ~= nil then Events[name].Add(fn) end
end

AddEvent("LeaveGameComplete", StopOurMusic)
AddEvent("ExitToMainMenu", StopOurMusic)
AddEvent("TeamVictory", StopOurMusic)
AddEvent("PlayerDefeat", OnLocalPlayerDefeat)

-- Combat LOCATION is the impact tile, even if the defender died or was a city.
-- Air strikes use the target plot committed by the gameplay script.
-- Frame sheets rendered from the 3D target animations. Keep the anchors in map space.
-- Each 5x4 dragon sheet stores 768 px frames. The clip shows one 256 UI-unit cell.
-- Use the legacy 8x8 path for melee and for UI contexts still using the old XML.
local impacts = {}
local function UpdateImpacts(dt)
    for i,fx in pairs(impacts) do
        fx.age = fx.age + math.min(dt,0.1)
        local frame = math.floor(fx.age * fx.frames / fx.duration)
        local id = Game.GetLocalPlayer()
        if frame >= fx.frames or id < 0 or not PlayersVisibility[id]:IsVisible(fx.x,fx.y) then
            fx.anchor:SetHide(true)
            impacts[i] = nil
        elseif frame ~= fx.frame then
            if frame >= 16 and (fx.frame or -1) < 16 then print("HSA FX frame "..frame) end
            fx.frame = frame
            if fx.hd then
                local page = math.floor(frame / 20)
                if fx.page ~= page then
                    fx.image:SetTexture("HSA_DragonHD_"..page..".dds")
                    fx.page = page
                end
                local cell = frame % 20
                fx.image:SetOffsetVal(-(cell % 5)*256, -math.floor(cell/5)*256)
            else
                fx.image:SetTextureOffsetVal((frame % 8)*256, math.floor(frame/8)*256)
            end
            fx.image:SetAlpha(math.min(1,(fx.frames-frame)*0.32))
        end
    end
    if not next(impacts) then ContextPtr:ClearUpdate() end
end

local function ShowMoliangImpact(x, y, ranged)
    if x == nil or y == nil then return end
    local id = Game.GetLocalPlayer()
    if id < 0 or not PlayersVisibility[id] or not PlayersVisibility[id]:IsVisible(x,y) then return end
    local slot = 1
    print("HSA FX visible "..(ranged and "combo" or "execution").." at "..x..","..y)
    for i=1,4 do
        if not impacts[i] then slot=i break end
        if impacts[i].age > impacts[slot].age then slot=i end
    end
    local anchor = Controls["Impact"..slot]
    local image = Controls["Burst"..slot]
    local wx,wy,wz = UI.GridToWorld(x,y)
    anchor:SetWorldPositionVal(wx,wy,(wz or 0)+10)
    local clip = Controls["DragonClip"..slot]
    local hd = clip ~= nil and not not ranged
    if clip then clip:SetHide(not hd) end
    image:SetHide(hd)
    if hd then
        image = Controls["Dragon"..slot]
    else
        image:SetTexture(ranged and "HSA_Dragon111.dds" or "HSA_Verdict111.dds")
        image:SetOffsetVal(0,ranged and -62 or 0)
    end
    impacts[slot] = {anchor=anchor,image=image,hd=hd,x=x,y=y,age=0,frames=ranged and 60 or 36,duration=ranged and 1.70 or 1.20}
    ContextPtr:SetHide(false)
    anchor:SetHide(false)
    ContextPtr:SetUpdate(UpdateImpacts)
    UpdateImpacts(0)
    -- Only play an event when the corresponding sound bank has registered its name.
    local key = ranged and "HSA_MOLIANG_COMBO_SFX" or "HSA_MOLIANG_EXECUTION_SFX"
    local sound = GameInfo.GlobalParameters and GameInfo.GlobalParameters[key]
    if sound and type(sound.Value) == "string" and sound.Value ~= "" then
        local ok,err = pcall(UI.PlaySound,sound.Value)
        print("HSA FX sound "..sound.Value.." "..(ok and "posted" or tostring(err)))
    end
end


local function IsMoliang(unit)
	local moliang = GameInfo.Units["UNIT_HONGSHAN_MOLIANG"]
	return unit and moliang and unit:GetType() == moliang.Index
end

-- Movement notifications in gameplay can precede the engine's attack refill.
-- At UI playback the two counters have settled. Some mods add moves instead of
-- calling RestoreMovement, so also watch for a rise after a previous attack.
do
    local previous = {}
    local function observe(owner, id, restored)
        if owner ~= Game.GetLocalPlayer() or owner < 0 then return end
        local unit = UnitManager.GetUnit(owner, id)
        if not IsMoliang(unit) then return end
        local turn = Game.GetCurrentGameTurn()
        local moves = unit:GetMovesRemaining()
        local prior = previous[id]
        previous[id] = moves
        if moves <= 0 or (not restored and (not prior or moves <= prior)) then return end
        if unit:GetProperty("HSA_ATTACK_TURN") ~= turn or not Players[owner]:IsTurnActive() then return end
        UI.RequestPlayerOperation(owner, PlayerOperations.EXECUTE_SCRIPT, {
            OnStart = "HSA_MoliangRestored", UnitID = id, Turn = turn,
            Moves = moves, Used = unit:GetProperty("HSA_ATTACKS_USED") or 0
        })
    end
    AddEvent("UnitMovementPointsChanged", function(owner, id) observe(owner, id, false) end)
    AddEvent("UnitMovementPointsRestored", function(owner, id) observe(owner, id, true) end)
    AddEvent("LocalPlayerTurnEnd", function() previous = {} end)
end

-- Drain the gameplay relay even in quick combat, when CombatVisBegin can be skipped.
-- The serial number also prevents duplicate playback across UI notifications.
local lastImpact = 0
local function DrainImpacts()
    local q = ExposedMembers and ExposedMembers.HSA_MoliangImpacts
    if not q or q.serial == lastImpact then return end
    local latest = q.serial
    lastImpact = math.max(lastImpact, latest-32)
    while lastImpact < latest do
        lastImpact = lastImpact+1
        local hit = q[(lastImpact-1)%32+1]
        if hit then
            local ok, err = pcall(ShowMoliangImpact, hit.x, hit.y, hit.ranged)
            if not ok then print("HSA FX render failed: "..tostring(err)) end
        end
    end
end
AddEvent("GameCoreEventPlaybackComplete", DrainImpacts)
AddEvent("GameCoreEventPublishComplete", DrainImpacts)
AddEvent("CombatVisBegin", DrainImpacts)
print("HSA FX 138 ready, gameplay relay="..tostring(ExposedMembers and ExposedMembers.HSA_MoliangImpacts ~= nil))


AddEvent("Combat", function(result)
	if ExposedMembers and ExposedMembers.HSA_MoliangImpacts then return end
	local keys = CombatResultParameters
	if not result or not keys then return end
	local side = result[keys.ATTACKER]
	local attacker = side and side[keys.ID]
	local defender = result[keys.DEFENDER]
	local location = result[keys.LOCATION] or (defender and defender[keys.LOCATION])
	if not attacker or (attacker.type and attacker.type ~= ComponentType.UNIT) or not location then return end
	local unit = UnitManager.GetUnit(attacker.player, attacker.id)
	if not IsMoliang(unit) then return end
	local kind = result[keys.COMBAT_TYPE]
	local ranged = kind == 784649805 or (kind ~= nil and CombatTypes and
		(kind == CombatTypes.RANGED or kind == CombatTypes.BOMBARD))
	if kind == nil and location.x and location.y then
		ranged = Map.GetPlotDistance(unit:GetX(), unit:GetY(), location.x, location.y) > 1
	end
	ShowMoliangImpact(location.x, location.y, ranged)
end)

AddEvent("UnitPropertyChanged", function(owner, id, property)
	if property ~= "HSA_AIR_STRIKE_REV" or (ExposedMembers and ExposedMembers.HSA_MoliangImpacts) then return end
	local unit = UnitManager.GetUnit(owner, id)
	if not IsMoliang(unit) then return end
	local index = unit:GetProperty("HSA_AIR_IMPACT")
	local plot = index and Map.GetPlotByIndex(index)
	if plot then ShowMoliangImpact(plot:GetX(), plot:GetY(), true) end
end)
