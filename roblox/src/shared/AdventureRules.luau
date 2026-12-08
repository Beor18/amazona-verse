--!strict

local AdventureRules = {}

function AdventureRules.canStartMission(phase: string): boolean
    return phase == "Available"
end

function AdventureRules.canCollectPiece(phase: string, found: { [string]: boolean }, pieceId: any): boolean
    return phase == "Collecting" and type(pieceId) == "string" and found[pieceId] == nil
end

function AdventureRules.missionPhaseAfterCollection(foundCount: number, requiredCount: number): string
    if foundCount >= requiredCount then
        return "Returning"
    end
    return "Collecting"
end

function AdventureRules.canCompleteMission(phase: string, foundCount: number, requiredCount: number): boolean
    return phase == "Returning" and foundCount >= requiredCount
end

function AdventureRules.canJoinFlock(phase: string, count: number, alreadyJoined: boolean): (boolean, string?)
    if alreadyJoined then
        return false, "flock_already_joined"
    end
    if phase ~= "Idle" and phase ~= "Lobby" then
        return false, "flock_in_progress"
    end
    if count >= 4 then
        return false, "flock_full"
    end
    return true, nil
end

function AdventureRules.shouldBeginFlock(count: number): boolean
    return count >= 2 and count <= 4
end

function AdventureRules.shouldCancelFlock(count: number): boolean
    return count < 2
end

function AdventureRules.advanceMemberCheckpoint(
    current: number,
    targetIndex: number,
    distance: number,
    radius: number,
    checkpointCount: number,
    flying: boolean
): (number, boolean, boolean)
    if not flying or targetIndex ~= current + 1 or distance > radius then
        return current, false, false
    end
    local passed = current + 1
    return passed, passed == checkpointCount, true
end

function AdventureRules.teamReady(participants: { { Checkpoint: number } }, step: number): boolean
    if #participants < 2 then
        return false
    end
    for _, participant in ipairs(participants) do
        if participant.Checkpoint < step then
            return false
        end
    end
    return true
end

function AdventureRules.nestStyleUnlocked(styleId: any, missionCompleted: boolean, flockCompleted: boolean): boolean
    if styleId == "Hojas" or styleId == "Sol" or styleId == "Rio" then
        return missionCompleted
    end
    if styleId == "Bandada" then
        return missionCompleted and flockCompleted
    end
    return false
end

return table.freeze(AdventureRules)
