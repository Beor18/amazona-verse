local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local CourseData = require(ReplicatedStorage.Shared.CourseData)
local RaceRules = require(ReplicatedStorage.Shared.RaceRules)

local RaceService = {}
local CharacterService
local remotes
local state = {
    Phase = "Idle",
    Participants = {},
    EndsAt = 0,
    RaceStartedAt = 0,
    FinishedCount = 0,
}

local function participantFor(player: Player)
    for _, participant in ipairs(state.Participants) do
        if participant.Player == player then
            return participant
        end
    end
    return nil
end

local function removeParticipant(player: Player)
    for index, participant in ipairs(state.Participants) do
        if participant.Player == player then
            table.remove(state.Participants, index)
            player:SetAttribute("RaceActivity", false)
            return true
        end
    end
    return false
end

local function snapshot()
    local participants = {}
    for index, participant in ipairs(state.Participants) do
        participants[index] = {
            UserId = participant.Player.UserId,
            Name = participant.Player.DisplayName,
            Checkpoint = participant.Checkpoint,
            Place = participant.Place,
            FinishTime = participant.FinishTime,
        }
    end
    return {
        Phase = state.Phase,
        EndsAt = state.EndsAt,
        RaceStartedAt = state.RaceStartedAt,
        ServerTime = Workspace:GetServerTimeNow(),
        CheckpointCount = Config.CheckpointCount,
        Participants = participants,
    }
end

local function broadcast()
    remotes.RaceState:FireAllClients(snapshot())
end

local function clearRace()
    for _, participant in ipairs(state.Participants) do
        participant.Player:SetAttribute("RaceActivity", false)
    end
    state.Phase = "Idle"
    state.Participants = {}
    state.EndsAt = 0
    state.RaceStartedAt = 0
    state.FinishedCount = 0
    broadcast()
end

local function beginLobbyIfReady()
    local count = #state.Participants
    if state.Phase == "Idle" and RaceRules.shouldBeginCountdown(count) then
        state.Phase = "Lobby"
        state.EndsAt = Workspace:GetServerTimeNow() + Config.LobbyCountdownSeconds
        broadcast()
    elseif state.Phase == "Lobby" and RaceRules.shouldCancelLobby(count) then
        state.Phase = "Idle"
        state.EndsAt = 0
        broadcast()
    end
end

function RaceService.requestJoin(player: Player): (boolean, string?)
    if player:GetAttribute("FlockActivity") == true then
        return false, "activity_busy"
    end
    local count = #state.Participants
    local ok, reason = RaceRules.canJoin(state.Phase, count, participantFor(player) ~= nil)
    if not ok then
        return false, reason
    end

    table.insert(state.Participants, {
        Player = player,
        Checkpoint = 0,
        Place = nil,
        FinishTime = nil,
        StartIndex = count + 1,
    })
    player:SetAttribute("RaceActivity", true)
    if state.Phase == "Lobby" and count + 1 == Config.MaxRacePlayers then
        state.EndsAt = math.min(state.EndsAt, Workspace:GetServerTimeNow() + Config.RaceCountdownSeconds)
    end
    beginLobbyIfReady()
    broadcast()
    return true, nil
end

function RaceService.requestLeave(player: Player): (boolean, string?)
    if state.Phase ~= "Idle" and state.Phase ~= "Lobby" then
        return false, "race_in_progress"
    end
    if not removeParticipant(player) then
        return false, "not_joined"
    end
    beginLobbyIfReady()
    broadcast()
    return true, nil
end

local function startCountdown()
    if #state.Participants < Config.MinRacePlayers then
        state.Phase = "Idle"
        state.EndsAt = 0
        broadcast()
        return
    end
    state.Phase = "Countdown"
    state.EndsAt = Workspace:GetServerTimeNow() + Config.RaceCountdownSeconds
    broadcast()
end

local function startRace()
    if #state.Participants < Config.MinRacePlayers then
        clearRace()
        return
    end

    state.Phase = "Racing"
    state.RaceStartedAt = Workspace:GetServerTimeNow()
    state.EndsAt = state.RaceStartedAt + Config.RaceDurationSeconds
    state.FinishedCount = 0

    local validParticipants = {}
    for index, participant in ipairs(state.Participants) do
        local startCFrame = CourseData.RaceStarts[((index - 1) % #CourseData.RaceStarts) + 1]
        local teleported = CharacterService.teleport(participant.Player, startCFrame)
        if teleported and CharacterService.setFlight(participant.Player, true) then
            participant.Checkpoint = 0
            participant.Place = nil
            participant.FinishTime = nil
            table.insert(validParticipants, participant)
        else
            participant.Player:SetAttribute("RaceActivity", false)
            CharacterService.returnToIsland(participant.Player, index)
            remotes.Notice:FireClient(participant.Player, "no_character")
        end
    end
    state.Participants = validParticipants
    if #state.Participants < Config.MinRacePlayers then
        for index, participant in ipairs(state.Participants) do
            CharacterService.returnToIsland(participant.Player, index)
        end
        clearRace()
        return
    end
    broadcast()
end

local function finishRace()
    if state.Phase ~= "Racing" then
        return
    end
    state.Phase = "Results"
    state.EndsAt = Workspace:GetServerTimeNow() + Config.ResultsDurationSeconds
    broadcast()
end

local function updateRacers(now: number)
    local allFinished = #state.Participants > 0
    local changed = false
    for _, participant in ipairs(state.Participants) do
        if not participant.Place then
            allFinished = false
            local character = participant.Player.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            if root and root:IsA("BasePart") then
                local targetIndex = participant.Checkpoint + 1
                local checkpoint = CourseData.Checkpoints[targetIndex]
                if checkpoint then
                    local distance = (root.Position - checkpoint.Position).Magnitude
                    local passed, finished, accepted = RaceRules.advanceCheckpoint(
                        participant.Checkpoint,
                        targetIndex,
                        distance,
                        checkpoint.Radius or Config.CheckpointRadiusStuds,
                        Config.CheckpointCount
                    )
                    if accepted then
                        participant.Checkpoint = passed
                        changed = true
                        if finished then
                            participant.Place = RaceRules.nextPlacement(state.FinishedCount)
                            participant.FinishTime = now - state.RaceStartedAt
                            state.FinishedCount += 1
                            remotes.Notice:FireClient(participant.Player, "finished", participant.Place)
                        end
                    end
                end
            end
        end
    end

    if changed then
        broadcast()
    end
    if allFinished or now >= state.EndsAt then
        finishRace()
    end
end

function RaceService.start(remoteTable, characterService)
    remotes = remoteTable
    CharacterService = characterService

    remotes.RaceAction.OnServerEvent:Connect(function(player, action)
        if action == "join" then
            local ok, reason = RaceService.requestJoin(player)
            remotes.Notice:FireClient(player, if ok then "joined" else reason)
        elseif action == "leave" then
            local ok, reason = RaceService.requestLeave(player)
            local notice = if ok then "left" elseif reason == "race_in_progress" then "leave_in_progress" else reason
            remotes.Notice:FireClient(player, notice)
        end
    end)

    Players.PlayerAdded:Connect(function(player)
        remotes.RaceState:FireClient(player, snapshot())
    end)
    for _, player in ipairs(Players:GetPlayers()) do
        remotes.RaceState:FireClient(player, snapshot())
    end

    Players.PlayerRemoving:Connect(function(player)
        if removeParticipant(player) then
            local count = #state.Participants
            if count == 0 and state.Phase ~= "Idle" then
                clearRace()
            elseif state.Phase == "Racing" and RaceRules.shouldEndRace(count) then
                finishRace()
            elseif state.Phase == "Countdown" and RaceRules.shouldCancelLobby(count) then
                state.Phase = "Idle"
                state.EndsAt = 0
                broadcast()
            else
                beginLobbyIfReady()
                broadcast()
            end
        end
    end)

    RunService.Heartbeat:Connect(function()
        local now = Workspace:GetServerTimeNow()
        if state.Phase == "Lobby" and now >= state.EndsAt then
            startCountdown()
        elseif state.Phase == "Countdown" and now >= state.EndsAt then
            startRace()
        elseif state.Phase == "Racing" then
            updateRacers(now)
        elseif state.Phase == "Results" and now >= state.EndsAt then
            for index, participant in ipairs(state.Participants) do
                if participant.Player.Parent then
                    CharacterService.returnToIsland(participant.Player, index)
                end
            end
            clearRace()
        end
    end)

    broadcast()
end

return RaceService
