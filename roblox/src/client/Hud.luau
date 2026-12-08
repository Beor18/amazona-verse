local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local CourseData = require(ReplicatedStorage.Shared.CourseData)
local Strings = require(ReplicatedStorage.Shared.Strings)

local Hud = {}

local COLORS = {
    Ink = Color3.fromRGB(31, 52, 57),
    Panel = Color3.fromRGB(25, 65, 68),
    Green = Color3.fromRGB(75, 181, 104),
    GreenDark = Color3.fromRGB(42, 129, 79),
    Gold = Color3.fromRGB(255, 205, 69),
    Sky = Color3.fromRGB(88, 211, 235),
    White = Color3.fromRGB(250, 252, 242),
    Muted = Color3.fromRGB(199, 222, 211),
    Coral = Color3.fromRGB(235, 107, 83),
}

local function create(className: string, properties, parent: Instance?)
    local instance = Instance.new(className)
    for key, value in pairs(properties) do
        (instance :: any)[key] = value
    end
    instance.Parent = parent
    return instance
end

local function corner(parent: Instance, radius: number?)
    return create("UICorner", { CornerRadius = UDim.new(0, radius or 12) }, parent)
end

local function stroke(parent: Instance, color: Color3?, transparency: number?)
    return create("UIStroke", {
        Color = color or COLORS.Gold,
        Thickness = 2,
        Transparency = transparency or 0.2,
    }, parent)
end

local function label(parent: Instance, name: string, text: string, size: UDim2, position: UDim2, textSize: number?)
    return create("TextLabel", {
        Name = name,
        Size = size,
        Position = position,
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Text = text,
        TextColor3 = COLORS.White,
        TextSize = textSize or 16,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
    }, parent)
end

local function button(parent: Instance, name: string, text: string, size: UDim2, position: UDim2, color: Color3?)
    local control = create("TextButton", {
        Name = name,
        Size = size,
        Position = position,
        AutoButtonColor = true,
        BackgroundColor3 = color or COLORS.Green,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamBold,
        Text = text,
        TextColor3 = COLORS.White,
        TextSize = 15,
        TextWrapped = true,
    }, parent)
    corner(control, 10)
    stroke(control, COLORS.White, 0.8)
    return control
end

local function panel(parent: Instance, name: string, size: UDim2, position: UDim2)
    local frame = create("Frame", {
        Name = name,
        Size = size,
        Position = position,
        BackgroundColor3 = COLORS.Panel,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
    }, parent)
    corner(frame)
    stroke(frame)
    return frame
end

local function participantFor(state, userId: number)
    for _, participant in ipairs(state.Participants or {}) do
        if participant.UserId == userId then
            return participant
        end
    end
    return nil
end

function Hud.start(remotes)
    local player = Players.LocalPlayer
    local strings = Strings.forLocale(player.LocaleId)
    local gui = create("ScreenGui", {
        Name = "AmazonaVerseR1",
        DisplayOrder = 20,
        IgnoreGuiInset = true,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, player:WaitForChild("PlayerGui"))

    local titlePanel = panel(gui, "Titulo", UDim2.fromOffset(280, 70), UDim2.fromOffset(16, 16))
    local title = label(titlePanel, "Nombre", strings.title, UDim2.new(1, -24, 0, 28), UDim2.fromOffset(12, 8), 18)
    title.Font = Enum.Font.FredokaOne
    title.TextColor3 = COLORS.Gold
    label(titlePanel, "Lugar", strings.subtitle, UDim2.new(1, -24, 0, 22), UDim2.fromOffset(12, 38), 15)

    local racePanel = panel(gui, "Carrera", UDim2.fromOffset(334, 304), UDim2.new(1, -350, 0, 16))
    local raceTitle = label(racePanel, "Titulo", strings.racing, UDim2.new(1, -24, 0, 28), UDim2.fromOffset(12, 8), 18)
    raceTitle.Font = Enum.Font.FredokaOne
    raceTitle.TextColor3 = COLORS.Sky
    local status = label(racePanel, "Estado", strings.lobbyHint, UDim2.new(1, -24, 0, 42), UDim2.fromOffset(12, 39), 14)
    status.TextColor3 = COLORS.Muted
    local racers = label(
        racePanel,
        "Cotorras",
        string.format(strings.racers, 0),
        UDim2.new(1, -24, 0, 22),
        UDim2.fromOffset(12, 80),
        14
    )
    racers.Font = Enum.Font.GothamBold

    local joinButton = button(racePanel, "Unirse", strings.join, UDim2.new(1, -24, 0, 40), UDim2.fromOffset(12, 106))
    local leaveButton =
        button(racePanel, "Salir", strings.leave, UDim2.new(1, -24, 0, 40), UDim2.fromOffset(12, 106), COLORS.Coral)
    leaveButton.Visible = false

    local participantLines = {}
    for index = 1, Config.MaxRacePlayers do
        participantLines[index] = label(
            racePanel,
            "Cotorra" .. index,
            "",
            UDim2.new(1, -24, 0, 21),
            UDim2.fromOffset(12, 151 + (index - 1) * 22),
            13
        )
    end
    local checkpoint = label(racePanel, "Paso", "", UDim2.new(1, -62, 0, 24), UDim2.fromOffset(12, 244), 14)
    checkpoint.Font = Enum.Font.GothamBold
    checkpoint.TextColor3 = COLORS.Gold
    local distance = label(racePanel, "Distancia", "", UDim2.new(1, -62, 0, 22), UDim2.fromOffset(12, 271), 13)
    local arrow = label(racePanel, "Flecha", "▲", UDim2.fromOffset(38, 48), UDim2.new(1, -48, 0, 246), 30)
    arrow.Font = Enum.Font.GothamBold
    arrow.TextColor3 = COLORS.Gold
    arrow.TextXAlignment = Enum.TextXAlignment.Center
    arrow.Visible = false

    local countdown = label(gui, "CuentaAtras", "", UDim2.fromOffset(420, 100), UDim2.new(0.5, -210, 0.28, 0), 42)
    countdown.Font = Enum.Font.FredokaOne
    countdown.TextColor3 = COLORS.Gold
    countdown.TextStrokeTransparency = 0.5
    countdown.TextXAlignment = Enum.TextXAlignment.Center
    countdown.Visible = false

    local notice = label(gui, "Aviso", "", UDim2.fromOffset(520, 52), UDim2.new(0.5, -260, 0, 96), 16)
    notice.Font = Enum.Font.GothamBold
    notice.BackgroundColor3 = COLORS.Ink
    notice.BackgroundTransparency = 0.12
    notice.TextXAlignment = Enum.TextXAlignment.Center
    notice.Visible = false
    corner(notice)
    stroke(notice, COLORS.Sky)

    local dialogue = panel(gui, "Dialogo", UDim2.fromOffset(570, 254), UDim2.new(0.5, -285, 1, -278))
    dialogue.Visible = false
    local speaker = label(dialogue, "Nombre", strings.npcName, UDim2.new(1, -24, 0, 28), UDim2.fromOffset(12, 8), 20)
    speaker.Font = Enum.Font.FredokaOne
    speaker.TextColor3 = COLORS.Gold
    local dialogueText = label(dialogue, "Texto", "", UDim2.new(1, -28, 0, 146), UDim2.fromOffset(14, 40), 16)
    dialogueText.TextYAlignment = Enum.TextYAlignment.Top
    local dialogueJoin = button(dialogue, "Unirse", strings.join, UDim2.new(1, -160, 0, 42), UDim2.new(0, 14, 1, -56))
    local dialogueClose =
        button(dialogue, "Cerrar", strings.close, UDim2.fromOffset(120, 42), UDim2.new(1, -134, 1, -56), COLORS.Coral)
    dialogueClose.Activated:Connect(function()
        dialogue.Visible = false
    end)

    local flyButton = button(gui, "Volar", strings.fly .. " [F]", UDim2.fromOffset(138, 50), UDim2.new(0, 16, 1, -70))
    local landButton = button(
        gui,
        "Posarse",
        strings.land .. " [X]",
        UDim2.fromOffset(138, 50),
        UDim2.new(0, 164, 1, -70),
        COLORS.GreenDark
    )
    local riseButton =
        button(gui, "Subir", strings.rise, UDim2.fromOffset(104, 52), UDim2.new(1, -124, 1, -216), COLORS.Sky)
    riseButton.TextColor3 = COLORS.Ink
    local descendButton =
        button(gui, "Bajar", strings.descend, UDim2.fromOffset(104, 52), UDim2.new(1, -124, 1, -154), COLORS.GreenDark)
    local boostButton =
        button(gui, "Impulso", strings.boost, UDim2.fromOffset(104, 52), UDim2.new(1, -124, 1, -92), COLORS.Gold)
    boostButton.TextColor3 = COLORS.Ink

    local controlsHint =
        label(gui, "Controles", strings.controls, UDim2.fromOffset(680, 28), UDim2.new(0.5, -340, 1, -34), 12)
    controlsHint.TextXAlignment = Enum.TextXAlignment.Center
    controlsHint.TextColor3 = COLORS.White
    controlsHint.TextStrokeTransparency = 0.6

    local state = { Phase = "Idle", EndsAt = 0, RaceStartedAt = 0, Participants = {} }
    local noticeVersion = 0

    local function showNotice(message: string)
        noticeVersion += 1
        local version = noticeVersion
        notice.Text = message
        notice.Visible = true
        task.delay(4, function()
            if noticeVersion == version then
                notice.Visible = false
            end
        end)
    end

    local function updateLayout()
        local camera = Workspace.CurrentCamera
        local width = if camera then camera.ViewportSize.X else 1280
        local compact = width < 760
        racePanel.Size = UDim2.fromOffset(if compact then 286 else 334, 304)
        racePanel.Position = if compact
            then UDim2.new(1, -302, 0, if width < 620 then 352 else 94)
            else UDim2.new(1, -350, 0, 16)
        titlePanel.Size = UDim2.fromOffset(if compact then 250 else 280, 70)
        notice.Size = UDim2.fromOffset(math.clamp(width - 32, 280, 520), 52)
        notice.Position = UDim2.new(0.5, -notice.Size.X.Offset / 2, 0, if compact then 16 else 96)
        dialogue.Size = UDim2.fromOffset(math.clamp(width - 28, 300, 570), 254)
        dialogue.Position = UDim2.new(0.5, -dialogue.Size.X.Offset / 2, 1, -278)
        controlsHint.Visible = UserInputService.KeyboardEnabled and not compact
        local touch = UserInputService.TouchEnabled
        riseButton.Visible = touch
        descendButton.Visible = touch
        boostButton.Visible = touch
    end

    local function updateRace()
        local me = participantFor(state, player.UserId)
        local count = #(state.Participants or {})
        local remaining = math.max(0, math.ceil((state.EndsAt or 0) - Workspace:GetServerTimeNow()))
        racers.Text = string.format(strings.racers, count)
        countdown.Visible = false
        arrow.Visible = false
        checkpoint.Text = ""
        distance.Text = ""

        if state.Phase == "Idle" then
            status.Text = if me then strings.needPlayers else strings.lobbyHint
        elseif state.Phase == "Lobby" then
            status.Text = string.format(strings.countdown, remaining)
        elseif state.Phase == "Countdown" then
            status.Text = string.format(strings.countdown, remaining)
            countdown.Text = if remaining > 0 then tostring(remaining) else strings.go
            countdown.Visible = true
        elseif state.Phase == "Racing" then
            status.Text = strings.racing
            if me and not me.Place then
                local targetIndex = (me.Checkpoint or 0) + 1
                local target = CourseData.Checkpoints[targetIndex]
                if target then
                    checkpoint.Text =
                        string.format(strings.checkpoint, targetIndex, Config.CheckpointCount, target.Name)
                    local character = player.Character
                    local root = character and character:FindFirstChild("HumanoidRootPart")
                    local camera = Workspace.CurrentCamera
                    if root and root:IsA("BasePart") then
                        local studs = (root.Position - target.Position).Magnitude
                        distance.Text = string.format(strings.distance, math.floor(studs + 0.5))
                    end
                    if camera then
                        local relative = camera.CFrame:PointToObjectSpace(target.Position)
                        arrow.Rotation = math.deg(math.atan2(relative.X, -relative.Z))
                        arrow.Visible = true
                    end
                end
            elseif me and me.Place then
                status.Text = string.format(strings.finished, me.Place)
            else
                status.Text = strings.inProgress
            end
        elseif state.Phase == "Results" then
            status.Text = strings.results .. " · " .. string.format(strings.nextRace, remaining)
        end

        local canChangeList = state.Phase == "Idle" or state.Phase == "Lobby"
        joinButton.Visible = canChangeList and me == nil
        leaveButton.Visible = canChangeList and me ~= nil
        for index, line in ipairs(participantLines) do
            local participant = state.Participants[index]
            if participant then
                if state.Phase == "Results" then
                    local place = if participant.Place then string.format(strings.place, participant.Place) else "—"
                    local finishTime = if participant.FinishTime
                        then string.format(" · %.1f s", participant.FinishTime)
                        else ""
                    line.Text = string.format("%s · %s%s", place, participant.Name, finishTime)
                else
                    line.Text = string.format(
                        "%s · %d/%d",
                        participant.Name,
                        participant.Checkpoint or 0,
                        Config.CheckpointCount
                    )
                end
            else
                line.Text = ""
            end
        end
    end

    joinButton.Activated:Connect(function()
        remotes.RaceAction:FireServer("join")
    end)
    leaveButton.Activated:Connect(function()
        remotes.RaceAction:FireServer("leave")
    end)
    dialogueJoin.Activated:Connect(function()
        remotes.RaceAction:FireServer("join")
        dialogue.Visible = false
    end)

    remotes.RaceState.OnClientEvent:Connect(function(newState)
        if type(newState) ~= "table" or type(newState.Phase) ~= "string" then
            return
        end
        local previousState = state
        local previousMe = participantFor(previousState, player.UserId)
        state = newState
        state.Participants = state.Participants or {}
        if previousState.Phase == "Racing" and state.Phase == "Results" and previousMe and not previousMe.Place then
            showNotice(strings.timeout)
        end
        updateRace()
    end)

    remotes.DialogueEvent.OnClientEvent:Connect(function(dialogueData)
        if type(dialogueData) ~= "table" then
            return
        end
        speaker.Text = if type(dialogueData.Name) == "string" then dialogueData.Name else strings.npcName
        local language = if string.sub(string.lower(player.LocaleId), 1, 2) == "es" then "es" else "en"
        local lines = dialogueData[language] or dialogueData.en
        if type(lines) ~= "table" then
            return
        end
        dialogueText.Text = table.concat(lines, "\n\n")
        dialogue.Visible = true
    end)

    local noticeKeys = {
        joined = "joined",
        left = "left",
        race_full = "full",
        race_in_progress = "inProgress",
        leave_in_progress = "raceInProgress",
        activity_busy = "activityBusy",
        already_joined = "alreadyJoined",
        not_joined = "notJoined",
        no_character = "noCharacter",
        noGround = "noGround",
        assetMissing = "assetMissing",
    }
    remotes.Notice.OnClientEvent:Connect(function(reason, argument)
        if reason == "finished" and type(argument) == "number" then
            showNotice(string.format(strings.finished, argument))
            return
        end
        local key = noticeKeys[reason]
        if key then
            showNotice(strings[key])
        end
    end)

    RunService.RenderStepped:Connect(updateRace)
    local camera = Workspace.CurrentCamera
    if camera then
        camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateLayout)
    end
    Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
        updateLayout()
        local current = Workspace.CurrentCamera
        if current then
            current:GetPropertyChangedSignal("ViewportSize"):Connect(updateLayout)
        end
    end)
    updateLayout()
    updateRace()

    return {
        Fly = flyButton,
        Land = landButton,
        Rise = riseButton,
        Descend = descendButton,
        Boost = boostButton,
        SetFlying = function(flying: boolean)
            flyButton.Text = if flying then strings.stopFly .. " [F]" else strings.fly .. " [F]"
            flyButton.BackgroundColor3 = if flying then COLORS.Coral else COLORS.Green
        end,
    }
end

return Hud
