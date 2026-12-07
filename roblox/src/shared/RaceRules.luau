--!strict

-- La ruta relativa permite ejecutar las mismas reglas en Studio y en las pruebas con Lune.
local Config = if script then require(script.Parent.Config) else require("./Config")

local RaceRules = {}

function RaceRules.canJoin(phase: string, participantCount: number, alreadyJoined: boolean): (boolean, string?)
    if alreadyJoined then
        return false, "already_joined"
    end
    if phase ~= "Idle" and phase ~= "Lobby" then
        return false, "race_in_progress"
    end
    if participantCount >= Config.MaxRacePlayers then
        return false, "race_full"
    end
    return true, nil
end

function RaceRules.shouldBeginCountdown(participantCount: number): boolean
    return participantCount >= Config.MinRacePlayers and participantCount <= Config.MaxRacePlayers
end

function RaceRules.shouldCancelLobby(participantCount: number): boolean
    return participantCount < Config.MinRacePlayers
end

function RaceRules.shouldEndRace(participantCount: number): boolean
    return participantCount < Config.MinRacePlayers
end

function RaceRules.advanceCheckpoint(
    currentCheckpoint: number,
    targetCheckpoint: number,
    distanceStuds: number,
    radiusStuds: number,
    checkpointCount: number
): (number, boolean, boolean)
    if targetCheckpoint ~= currentCheckpoint + 1 then
        return currentCheckpoint, false, false
    end
    if distanceStuds > radiusStuds then
        return currentCheckpoint, false, false
    end

    local passed = currentCheckpoint + 1
    return passed, passed >= checkpointCount, true
end

function RaceRules.nextPlacement(finishedCount: number): number
    return finishedCount + 1
end

function RaceRules.sanitizeDirection(x: any, y: any, z: any): (number?, number?, number?)
    if type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number" then
        return nil, nil, nil
    end
    if x ~= x or y ~= y or z ~= z then
        return nil, nil, nil
    end
    if math.abs(x) == math.huge or math.abs(y) == math.huge or math.abs(z) == math.huge then
        return nil, nil, nil
    end

    local magnitude = math.sqrt(x * x + y * y + z * z)
    if magnitude > 1 then
        return x / magnitude, y / magnitude, z / magnitude
    end
    return x, y, z
end

return table.freeze(RaceRules)
