-- Visibility of generic and feature-specific wonder adjacency rules.
if HSAAdjacency then return end
HSAAdjacency = {}

function HSAAdjacency.LocalIsSi()
    local ok, si = pcall(function()
        local player = Game.GetLocalPlayer()
        if player == nil or player < 0 then return false end
        local config = PlayerConfigurations[player]
        return config ~= nil and config:GetLeaderTypeName() == "LEADER_HONGSHAN_SI"
    end)
    return ok and si == true
end

-- "keep" a row as it is, "hide" it, or "si": a 山河为墨 row, written with its own text
function HSAAdjacency.Classify(id, si)
    if type(id) ~= "string" then return "keep" end
    if id:find("^HSA_NW_X2_") then return si and "keep" or "hide" end
    local adjacencies = GameInfo.Adjacency_YieldChanges
    if si and adjacencies and adjacencies["HSA_NW_X2_" .. id] then return "hide" end
    if id:sub(1, 4) ~= "HSA_" then return "keep" end
    if id:find("^HSA_WBASE_") then return si and "hide" or "keep" end
    if id:find("^HSA_WTOTAL_") or id:find("^HSA_NATIVE_[NW]W_") or id:find("^HSA_NATIVE_YYZ_") then return si and "si" or "hide" end
    return "keep"
end

-- Format the combined adjacency from the active database.
function HSAAdjacency.SiLine(id)
    local bonus = GameInfo.Adjacency_YieldChanges and GameInfo.Adjacency_YieldChanges[id]
    if not bonus or not bonus.Description then return nil end
    local line = Locale.Lookup(bonus.Description, bonus.YieldChange)
    if type(line) ~= "string" or line == "" or line == bonus.Description then return nil end
    return line
end

function HSAAdjacency.FilterRows(source, keep)
    return function()
        local nextRow, state, row = source()
        return function()
            repeat
                row = nextRow(state, row)
            until row == nil or keep(row)
            return row
        end
    end
end

-- Call in the reader's own UI context. Scope the GameInfo view to this call so the
-- layout or sorter can use its usual database access and formatting.
function HSAAdjacency.WithDistrictRows(render, ...)
    local info = GameInfo
    local si = HSAAdjacency.LocalIsSi()
    local rows = HSAAdjacency.FilterRows(info.District_Adjacencies, function(row)
        return HSAAdjacency.Classify(row.YieldChangeId, si) ~= "hide"
    end)
    GameInfo = setmetatable({ District_Adjacencies = rows }, {
        __index = function(_, key) return info[key] end,
    })
    local ok, result = pcall(render, ...)
    GameInfo = info
    if not ok then error(result, 0) end
    return result
end
