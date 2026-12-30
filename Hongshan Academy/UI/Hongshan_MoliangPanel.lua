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
-- A local attack is already known to its issuer, even when map visibility
-- disagrees with the combat result. Never bypass fog for other players.
local function ImpactVisible(x, y, owner)
    local id = Game.GetLocalPlayer()
    if id == nil or id < 0 then return false end
    if owner == id then return true end
    local visibility = PlayersVisibility and PlayersVisibility[id]
    return visibility and visibility:IsVisible(x, y)
end

local impacts = {}
local function UpdateImpacts(dt)
    for i,fx in pairs(impacts) do
        fx.age = fx.age + math.min(dt,0.1)
        local frame = math.floor(fx.age * fx.frames / fx.duration)
        if frame >= fx.frames or not ImpactVisible(fx.x,fx.y,fx.owner) then
            fx.anchor:SetHide(true)
            impacts[i] = nil
        elseif frame ~= fx.frame then
            if frame >= 16 and (fx.frame or -1) < 16 then print("HSA FX frame "..frame) end
            fx.frame = frame
            if fx.ranged then
                local page = math.floor(frame / 20)
                if fx.page ~= page then
                    fx.image:SetTexture("HSA_DragonHD_"..page..".dds")
                    fx.page = page
                end
                local cell = frame % 20
                -- Scale the entire 5x4 sheet, then show one complete cell.
                -- A native 512px texture window would crop the original 768px frame.
                if fx.stride then
                    fx.image:SetOffsetVal(-(cell % 5)*fx.stride, -math.floor(cell/5)*fx.stride)
                else
                    fx.image:SetTextureOffsetVal((cell % 5)*768, math.floor(cell/5)*768)
                end
            else
                fx.image:SetTextureOffsetVal((frame % 8)*256, math.floor(frame/8)*256)
            end
            fx.image:SetAlpha(math.min(1,(fx.frames-frame)*0.32))
        end
    end
    if not next(impacts) then ContextPtr:ClearUpdate() end
end

local function ShowMoliangImpact(x, y, ranged, owner)
    if x == nil or y == nil then return end
    if not ImpactVisible(x,y,owner) then return false end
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
    local dragon = Controls["Dragon"..slot]
    local stride = ranged and clip and dragon and clip:GetSizeX()
    if clip then clip:SetHide(not stride) end
    if stride then
        image:SetHide(true)
        image = dragon
    else
        -- Melee stays at 256. A hot-reloaded UI with 140 XML can still play at 768.
        image:SetTextureOffsetVal(0,0)
        if not ranged then image:SetTexture("HSA_Verdict111.dds") end
        local size = ranged and 768 or 256
        image:SetSizeVal(size,size)
        image:SetOffsetVal(0,ranged and -186 or 0)
        image:SetHide(false)
    end
    impacts[slot] = {anchor=anchor,image=image,stride=stride,ranged=ranged,owner=owner,x=x,y=y,age=0,frames=ranged and 60 or 36,duration=ranged and 1.70 or 1.20}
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
    return true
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
local initialQueue = ExposedMembers and ExposedMembers.HSA_MoliangImpacts
local lastImpact = initialQueue and initialQueue.serial or 0
local function DrainImpacts()
    local q = ExposedMembers and ExposedMembers.HSA_MoliangImpacts
    if not q or q.serial == lastImpact then return end
    local latest = q.serial
    if latest < lastImpact then lastImpact = 0 end
    lastImpact = math.max(lastImpact, latest-32)
    while lastImpact < latest do
        lastImpact = lastImpact+1
        local hit = q[(lastImpact-1)%32+1]
        if hit then
            local ok, shown = pcall(ShowMoliangImpact, hit.x, hit.y, hit.ranged, hit.owner)
            if not ok then
                print("HSA FX render failed #"..lastImpact..": "..tostring(shown))
            elseif not shown then
                print("HSA FX hidden #"..lastImpact.." owner="..tostring(hit.owner))
            end
        end
    end
end
AddEvent("GameCoreEventPlaybackComplete", DrainImpacts)
AddEvent("GameCoreEventPublishComplete", DrainImpacts)
AddEvent("CombatVisBegin", DrainImpacts)
print("HSA FX 141 ready, gameplay relay="..tostring(ExposedMembers and ExposedMembers.HSA_MoliangImpacts ~= nil))

AddEvent("Combat", function(result)
	if ExposedMembers and ExposedMembers.HSA_MoliangImpacts then DrainImpacts() return end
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
	ShowMoliangImpact(location.x, location.y, ranged, attacker.player)
end)

AddEvent("UnitPropertyChanged", function(owner, id, property)
	if property ~= "HSA_AIR_STRIKE_REV" or (ExposedMembers and ExposedMembers.HSA_MoliangImpacts) then return end
	local unit = UnitManager.GetUnit(owner, id)
	if not IsMoliang(unit) then return end
	local index = unit:GetProperty("HSA_AIR_IMPACT")
	local plot = index and Map.GetPlotByIndex(index)
	if plot then ShowMoliangImpact(plot:GetX(), plot:GetY(), true, owner) end
end)
