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
