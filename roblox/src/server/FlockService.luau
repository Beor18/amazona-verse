local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local AdventureRules = require(ReplicatedStorage.Shared.AdventureRules)
local Config = require(ReplicatedStorage.Shared.Config)
local WorldData = require(ReplicatedStorage.Shared.WorldData)
local FlockCourse = require(script.Parent.FlockCourse)

local FlockService = {}
local CharacterService
local NestService
local remotes
local course: Folder?
local state = {
    Phase = "Idle",
    Participants = {},
    EndsAt = 0,
    StartedAt = 0,
    Step = 1,
    TimedOut = false,
}

local function participantFor(player: Player)
    for _, participant in ipairs(state.Participants) do
        if participant.Player == player then
            return participant
        end
    end
    return nil
end

local function snapshot()
    local participants = {}
    local ready = 0
    for index, participant in ipairs(state.Participants) do
        participants[index] = {
            UserId = participant.Player.UserId,
            Name = participant.Player.DisplayName,
            Checkpoint = participant.Checkpoint,
        }
        if participant.Checkpoint >= state.Step then
            ready += 1
        end
    end
    local target = WorldData.FlockCheckpoints[state.Step]
    return {
        Phase = state.Phase,
        EndsAt = state.EndsAt,
        StartedAt = state.StartedAt,
        Step = state.Step,
        CheckpointCount = #WorldData.FlockCheckpoints,
        TargetName = if target then target.Name else "",
        Ready = ready,
        TimedOut = state.TimedOut,
        ServerTime = Workspace:GetServerTimeNow(),
        Participants = participants,
    }
end

local function broadcast()
    if course then
        FlockCourse.setActiveStep(course, state.Step, state.Phase)
    end
    remotes.FlockState:FireAllClients(snapshot())
end

local function clearFlight()
    for _, participant in ipairs(state.Participants) do
        participant.Player:SetAttribute("FlockActivity", false)
    end
    state.Phase = "Idle"
    state.Participants = {}
    state.EndsAt = 0
    state.StartedAt = 0
    state.Step = 1
    state.TimedOut = false
    broadcast()
end

local function returnAll()
    for index, participant in ipairs(state.Participants) do
        if participant.Player.Parent then
            CharacterService.returnToIsland(participant.Player, index)
        end
    end
end

local function finishFlight(success: boolean)
    if state.Phase ~= "Flying" then
        return
    end
    state.Phase = "Results"
    state.EndsAt = Workspace:GetServerTimeNow() + Config.FlockResultsSeconds
    state.TimedOut = not success
    local players = {}
    for _, participant in ipairs(state.Participants) do
        table.insert(players, participant.Player)
    end
    if success then
        NestService.setFlockCompleted(players)
    end
    returnAll()
    for _, player in ipairs(players) do
        remotes.Notice:FireClient(player, if success then "flock_complete" else "flock_timeout")
    end
    broadcast()
end

local function checkTeamAdvance()
    if state.Phase ~= "Flying" or not AdventureRules.teamReady(state.Participants, state.Step) then
        return false
    end
    if state.Step >= #WorldData.FlockCheckpoints then
        finishFlight(true)
    else
        state.Step += 1
        broadcast()
    end
    return true
end

local function removeParticipant(player: Player): boolean
    for index, participant in ipairs(state.Participants) do
        if participant.Player == player then
            table.remove(state.Participants, index)
            player:SetAttribute("FlockActivity", false)
            return true
        end
    end
    return false
end

local function cancelForTooFew()
    returnAll()
    for _, participant in ipairs(state.Participants) do
        if participant.Player.Parent then
            remotes.Notice:FireClient(participant.Player, "flock_cancelled")
        end
    end
    clearFlight()
end

local function beginLobbyIfReady()
    local count = #state.Participants
    if state.Phase == "Idle" and AdventureRules.shouldBeginFlock(count) then
        state.Phase = "Lobby"
        state.EndsAt = Workspace:GetServerTimeNow() + Config.FlockLobbySeconds
        broadcast()
    elseif (state.Phase == "Lobby" or state.Phase == "Countdown") and AdventureRules.shouldCancelFlock(count) then
        state.Phase = "Idle"
        state.EndsAt = 0
        broadcast()
    end
end

function FlockService.requestJoin(player: Player): (boolean, string?)
    if player:GetAttribute("RaceActivity") == true then
        return false, "activity_busy"
    end
    local count = #state.Participants
    local ok, reason = AdventureRules.canJoinFlock(state.Phase, count, participantFor(player) ~= nil)
    if not ok then
        return false, reason
    end

    table.insert(state.Participants, { Player = player, Checkpoint = 0 })
    player:SetAttribute("FlockActivity", true)
    if state.Phase == "Lobby" and count + 1 == 4 then
        state.EndsAt = math.min(state.EndsAt, Workspace:GetServerTimeNow() + Config.FlockCountdownSeconds)
    end
    beginLobbyIfReady()
    broadcast()
    return true, nil
end

function FlockService.requestLeave(player: Player): (boolean, string?)
    if not removeParticipant(player) then
        return false, "flock_not_joined"
    end
    if (state.Phase == "Countdown" or state.Phase == "Flying") and #state.Participants < 2 then
        cancelForTooFew()
    else
        beginLobbyIfReady()
        if not checkTeamAdvance() then
            broadcast()
        end
    end
    return true, nil
end

local function startFlight()
    if #state.Participants < 2 then
        clearFlight()
        return
    end

    state.Phase = "Flying"
    state.StartedAt = Workspace:GetServerTimeNow()
    state.EndsAt = state.StartedAt + Config.FlockDurationSeconds
    state.Step = 1
    state.TimedOut = false

    local validParticipants = {}
    for index, participant in ipairs(state.Participants) do
        local startCFrame = WorldData.FlockStarts[((index - 1) % #WorldData.FlockStarts) + 1]
        local teleported = CharacterService.teleport(participant.Player, startCFrame)
        if teleported and CharacterService.setFlight(participant.Player, true) then
            participant.Checkpoint = 0
            table.insert(validParticipants, participant)
        else
            participant.Player:SetAttribute("FlockActivity", false)
            CharacterService.returnToIsland(participant.Player, index)
            remotes.Notice:FireClient(participant.Player, "no_character")
        end
    end
    state.Participants = validParticipants
    if #state.Participants < 2 then
        returnAll()
        clearFlight()
        return
    end
    broadcast()
end

local function updateParticipants(now: number)
    local target = WorldData.FlockCheckpoints[state.Step]
    if not target then
        finishFlight(true)
        return
    end

    local changed = false
    for _, participant in ipairs(state.Participants) do
        if participant.Checkpoint < state.Step then
            local character = participant.Player.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            if root and root:IsA("BasePart") then
                local distance = (root.Position - target.Position).Magnitude
                local passed, _, accepted = AdventureRules.advanceMemberCheckpoint(
                    participant.Checkpoint,
                    state.Step,
                    distance,
                    target.Radius,
                    #WorldData.FlockCheckpoints,
                    CharacterService.isFlying(participant.Player)
                )
                if accepted then
                    participant.Checkpoint = passed
                    changed = true
                end
            end
        end
    end

    if not checkTeamAdvance() and changed then
        broadcast()
    end
    if state.Phase == "Flying" and now >= state.EndsAt then
        finishFlight(false)
    end
end

function FlockService.start(remoteTable, characterService, nestServiceModule, world: Folder)
    remotes = remoteTable
    CharacterService = characterService
    NestService = nestServiceModule
    course = FlockCourse.build(world)

    remotes.FlockAction.OnServerEvent:Connect(function(player, action)
        if action == "get_state" then
            remotes.FlockState:FireClient(player, snapshot())
        elseif action == "join" then
            local ok, reason = FlockService.requestJoin(player)
            remotes.Notice:FireClient(player, if ok then "flock_joined" else reason)
        elseif action == "leave" then
            local ok, reason = FlockService.requestLeave(player)
            remotes.Notice:FireClient(player, if ok then "flock_left" else reason)
        end
    end)

    Players.PlayerAdded:Connect(function(player)
        remotes.FlockState:FireClient(player, snapshot())
    end)
    for _, player in ipairs(Players:GetPlayers()) do
        remotes.FlockState:FireClient(player, snapshot())
    end
    Players.PlayerRemoving:Connect(function(player)
        if removeParticipant(player) then
            if (state.Phase == "Countdown" or state.Phase == "Flying") and #state.Participants < 2 then
                cancelForTooFew()
            elseif state.Phase == "Results" and #state.Participants == 0 then
                clearFlight()
            else
                beginLobbyIfReady()
                if not checkTeamAdvance() then
                    broadcast()
                end
            end
        end
    end)

    RunService.Heartbeat:Connect(function()
        local now = Workspace:GetServerTimeNow()
        if state.Phase == "Lobby" and now >= state.EndsAt then
            state.Phase = "Countdown"
            state.EndsAt = now + Config.FlockCountdownSeconds
            broadcast()
        elseif state.Phase == "Countdown" and now >= state.EndsAt then
            startFlight()
        elseif state.Phase == "Flying" then
            updateParticipants(now)
        elseif state.Phase == "Results" and now >= state.EndsAt then
            clearFlight()
        end
    end)
    broadcast()
end

return FlockService
