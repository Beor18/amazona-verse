local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local AdventureStrings = require(ReplicatedStorage.Shared.AdventureStrings)

local AdventureHud = {}
local COLORS = {
    Panel = Color3.fromRGB(25, 65, 68),
    Ink = Color3.fromRGB(31, 52, 57),
    Green = Color3.fromRGB(75, 181, 104),
    GreenDark = Color3.fromRGB(42, 129, 79),
    Gold = Color3.fromRGB(255, 205, 69),
    Sky = Color3.fromRGB(88, 211, 235),
    White = Color3.fromRGB(250, 252, 242),
    Muted = Color3.fromRGB(199, 222, 211),
    Coral = Color3.fromRGB(235, 107, 83),
    Purple = Color3.fromRGB(180, 112, 205),
}

local function create(className: string, properties, parent: Instance?)
    local instance = Instance.new(className)
    for key, value in pairs(properties) do
        (instance :: any)[key] = value
    end
    instance.Parent = parent
    return instance
end

local function corner(parent: Instance)
    return create("UICorner", { CornerRadius = UDim.new(0, 11) }, parent)
end

local function panel(parent: Instance, name: string, size: UDim2, position: UDim2): Frame
    local frame = create("Frame", {
        Name = name,
        Size = size,
        Position = position,
        BackgroundColor3 = COLORS.Panel,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
    }, parent)
    corner(frame)
    create("UIStroke", { Color = COLORS.Gold, Thickness = 2, Transparency = 0.25 }, frame)
    return frame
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
        TextSize = textSize or 15,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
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
        TextSize = 14,
        TextWrapped = true,
    }, parent)
    corner(control)
    return control
end

local function participantFor(state, userId: number)
    for _, participant in ipairs(state.Participants or {}) do
        if participant.UserId == userId then
            return participant
        end
    end
    return nil
end

function AdventureHud.start(remotes)
    local player = Players.LocalPlayer
    local strings = AdventureStrings.forLocale(player.LocaleId)
    local gui = create("ScreenGui", {
        Name = "AmazonaVerseAdventure",
        DisplayOrder = 19,
        IgnoreGuiInset = true,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, player:WaitForChild("PlayerGui"))

    local adventure = panel(gui, "Aventura", UDim2.fromOffset(334, 250), UDim2.fromOffset(16, 94))
    local missionTab = button(adventure, "TabEncargo", "ENCARGO", UDim2.new(0.5, -18, 0, 32), UDim2.fromOffset(12, 12))
    local flockTab = button(
        adventure,
        "TabBandada",
        "BANDADA",
        UDim2.new(0.5, -18, 0, 32),
        UDim2.new(0.5, 6, 0, 12),
        COLORS.GreenDark
    )

    local missionContent = create("Frame", {
        Name = "Encargo",
        Size = UDim2.new(1, -24, 1, -56),
        Position = UDim2.fromOffset(12, 54),
        BackgroundTransparency = 1,
    }, adventure)
    local missionTitle =
        label(missionContent, "Titulo", strings.missionTitle, UDim2.new(1, 0, 0, 26), UDim2.fromOffset(0, 0), 17)
    missionTitle.Font = Enum.Font.FredokaOne
    missionTitle.TextColor3 = COLORS.Gold
    local missionStatus =
        label(missionContent, "Estado", strings.missionAvailable, UDim2.new(1, 0, 0, 90), UDim2.fromOffset(0, 30), 14)
    missionStatus.TextColor3 = COLORS.Muted
    local missionAction =
        button(missionContent, "Accion", strings.acceptMission, UDim2.new(0.62, -4, 0, 42), UDim2.fromOffset(0, 132))
    local nestButton =
        button(missionContent, "Nido", strings.nest, UDim2.new(0.38, -4, 0, 42), UDim2.new(0.62, 4, 0, 132), COLORS.Sky)
    nestButton.TextColor3 = COLORS.Ink

    local flockContent = create("Frame", {
        Name = "Bandada",
        Size = UDim2.new(1, -24, 1, -56),
        Position = UDim2.fromOffset(12, 54),
        BackgroundTransparency = 1,
        Visible = false,
    }, adventure)
    local flockTitle =
        label(flockContent, "Titulo", strings.flockTitle, UDim2.new(1, 0, 0, 26), UDim2.fromOffset(0, 0), 17)
    flockTitle.Font = Enum.Font.FredokaOne
    flockTitle.TextColor3 = COLORS.Sky
    local flockDescription = label(
        flockContent,
        "Descripcion",
        strings.flockDescription,
        UDim2.new(1, 0, 0, 44),
        UDim2.fromOffset(0, 28),
        12
    )
    flockDescription.TextColor3 = COLORS.Muted
    local flockStatus = label(
        flockContent,
        "Estado",
        string.format(strings.flockWaiting, 0),
        UDim2.new(1, 0, 0, 62),
        UDim2.fromOffset(0, 72),
        14
    )
    local flockJoin =
        button(flockContent, "Unirse", strings.flockJoin, UDim2.new(1, 0, 0, 40), UDim2.fromOffset(0, 136))
    local flockLeave = button(
        flockContent,
        "Salir",
        strings.flockLeave,
        UDim2.new(1, 0, 0, 40),
        UDim2.fromOffset(0, 136),
        COLORS.Coral
    )
    flockLeave.Visible = false

    local nestPanel = panel(gui, "PersonalizarNido", UDim2.fromOffset(420, 344), UDim2.new(0.5, -210, 0.5, -172))
    nestPanel.Visible = false
    nestPanel.ZIndex = 30
    local nestTitle =
        label(nestPanel, "Titulo", strings.nestTitle, UDim2.new(1, -28, 0, 34), UDim2.fromOffset(14, 12), 20)
    nestTitle.Font = Enum.Font.FredokaOne
    nestTitle.TextColor3 = COLORS.Gold
    local nestStatus =
        label(nestPanel, "Estado", strings.nestLocked, UDim2.new(1, -28, 0, 52), UDim2.fromOffset(14, 50), 14)
    nestStatus.TextColor3 = COLORS.Muted
    local nestHint =
        label(nestPanel, "Ayuda", strings.nestHint, UDim2.new(1, -28, 0, 48), UDim2.fromOffset(14, 102), 13)
    nestHint.TextColor3 = COLORS.Muted
    local styleButtons = {}
    local styles = {
        { Id = "Hojas", Text = "Hojas", Color = Color3.fromRGB(86, 181, 99) },
        { Id = "Sol", Text = "Sol", Color = Color3.fromRGB(255, 196, 65) },
        { Id = "Rio", Text = "Río", Color = Color3.fromRGB(72, 190, 222) },
        { Id = "Bandada", Text = "Bandada", Color = COLORS.Purple },
    }
    for index, style in ipairs(styles) do
        local column = (index - 1) % 2
        local row = math.floor((index - 1) / 2)
        local control = button(
            nestPanel,
            style.Id,
            style.Text,
            UDim2.new(0.5, -21, 0, 48),
            UDim2.new(column * 0.5, 14 - column * 7, 0, 158 + row * 58),
            style.Color
        )
        control.ZIndex = 31
        if style.Id ~= "Hojas" then
            control.TextColor3 = COLORS.Ink
        end
        styleButtons[style.Id] = control
        control.Activated:Connect(function()
            remotes.NestAction:FireServer(style.Id)
        end)
    end
    local nestClose =
        button(nestPanel, "Cerrar", strings.close, UDim2.new(1, -28, 0, 38), UDim2.new(0, 14, 1, -48), COLORS.Coral)
    nestClose.ZIndex = 31
    nestClose.Activated:Connect(function()
        nestPanel.Visible = false
    end)
    nestButton.Activated:Connect(function()
        nestPanel.Visible = true
    end)

    local notice = label(gui, "AvisoAventura", "", UDim2.fromOffset(480, 48), UDim2.new(0.5, -240, 1, -146), 15)
    notice.Font = Enum.Font.GothamBold
    notice.TextYAlignment = Enum.TextYAlignment.Center
    notice.TextXAlignment = Enum.TextXAlignment.Center
    notice.BackgroundColor3 = COLORS.Ink
    notice.BackgroundTransparency = 0.1
    notice.Visible = false
    corner(notice)

    local missionState = { Phase = "Available", FoundCount = 0, RequiredCount = 3, Repaired = false }
    local nestState = { Style = "Hojas", MissionCompleted = false, FlockCompleted = false, HasNest = false }
    local flockState = { Phase = "Idle", EndsAt = 0, Step = 1, CheckpointCount = 4, Participants = {}, Ready = 0 }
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

    local function updateMission()
        local phase = missionState.Phase
        if phase == "Available" then
            missionStatus.Text = strings.missionAvailable
        elseif phase == "Collecting" then
            missionStatus.Text = string.format(strings.missionCollecting, missionState.FoundCount or 0)
        elseif phase == "Returning" then
            missionStatus.Text = strings.missionReturning
        else
            missionStatus.Text = strings.missionCompleted
        end
        missionAction.Visible = phase == "Available" or phase == "Returning"
        missionAction.Text = if phase == "Returning" then strings.repairMission else strings.acceptMission
    end

    local function updateNest()
        nestStatus.Text = if nestState.MissionCompleted then strings.missionCompleted else strings.nestLocked
        for id, control in pairs(styleButtons) do
            local unlocked = nestState.MissionCompleted and (id ~= "Bandada" or nestState.FlockCompleted)
            control.Text =
                styles[if id == "Hojas" then 1 elseif id == "Sol" then 2 elseif id == "Rio" then 3 else 4].Text
            if id == "Bandada" and not nestState.FlockCompleted then
                control.Text ..= " · 2–4"
            end
            if nestState.Style == id then
                control.Text = "✓ " .. control.Text
            end
            control.BackgroundTransparency = if unlocked then 0 else 0.45
        end
    end

    local function updateFlock()
        local count = #(flockState.Participants or {})
        local me = participantFor(flockState, player.UserId)
        local remaining = math.max(0, math.ceil((flockState.EndsAt or 0) - Workspace:GetServerTimeNow()))
        if flockState.Phase == "Idle" then
            flockStatus.Text = string.format(strings.flockWaiting, count)
        elseif flockState.Phase == "Lobby" or flockState.Phase == "Countdown" then
            flockStatus.Text = string.format(strings.flockCountdown, remaining)
        elseif flockState.Phase == "Flying" then
            flockStatus.Text = string.format(
                strings.flockStep,
                flockState.TargetName or "",
                flockState.Step or 1,
                flockState.CheckpointCount or 4,
                flockState.Ready or 0,
                count
            )
        elseif flockState.TimedOut then
            flockStatus.Text = strings.flockTimeout
        else
            flockStatus.Text = strings.flockResults
        end
        flockJoin.Visible = (flockState.Phase == "Idle" or flockState.Phase == "Lobby") and me == nil
        flockLeave.Visible = me ~= nil
    end

    missionTab.Activated:Connect(function()
        missionContent.Visible = true
        flockContent.Visible = false
        missionTab.BackgroundColor3 = COLORS.Green
        flockTab.BackgroundColor3 = COLORS.GreenDark
    end)
    flockTab.Activated:Connect(function()
        missionContent.Visible = false
        flockContent.Visible = true
        missionTab.BackgroundColor3 = COLORS.GreenDark
        flockTab.BackgroundColor3 = COLORS.Green
        updateFlock()
    end)
    missionAction.Activated:Connect(function()
        remotes.MissionAction:FireServer(if missionState.Phase == "Returning" then "complete" else "start")
    end)
    flockJoin.Activated:Connect(function()
        remotes.FlockAction:FireServer("join")
    end)
    flockLeave.Activated:Connect(function()
        remotes.FlockAction:FireServer("leave")
    end)

    remotes.MissionState.OnClientEvent:Connect(function(newState)
        if type(newState) == "table" and type(newState.Phase) == "string" then
            missionState = newState
            updateMission()
        end
    end)
    remotes.NestState.OnClientEvent:Connect(function(newState)
        if type(newState) == "table" then
            nestState = newState
            updateNest()
        end
    end)
    remotes.FlockState.OnClientEvent:Connect(function(newState)
        if type(newState) == "table" and type(newState.Phase) == "string" then
            flockState = newState
            flockState.Participants = flockState.Participants or {}
            updateFlock()
        end
    end)

    remotes.Notice.OnClientEvent:Connect(function(reason, argument)
        if reason == "piece_found" and type(argument) == "number" then
            showNotice(string.format(strings.pieceFound, argument))
            return
        end
        local messages = {
            near_tuerca = strings.nearTuerca,
            mission_already = strings.missionAlready,
            mission_incomplete = strings.missionIncomplete,
            upgrade_ready = strings.upgradeReady,
            nest_locked = strings.nestLocked,
            flock_locked = strings.flockUnlock,
            nest_changed = strings.nestChanged,
            flock_joined = strings.flockJoined,
            flock_left = strings.flockLeft,
            flock_cancelled = strings.flockCancelled,
            flock_complete = strings.flockResults,
            flock_timeout = strings.flockTimeout,
            flock_full = strings.flockFull,
            flock_in_progress = strings.flockInProgress,
            flock_already_joined = strings.flockAlreadyJoined,
            flock_not_joined = strings.flockNotJoined,
        }
        if messages[reason] then
            showNotice(messages[reason])
        end
    end)

    local function updateLayout()
        local camera = Workspace.CurrentCamera
        local width = if camera then camera.ViewportSize.X else 1280
        local panelWidth = math.clamp(width - 32, 280, 334)
        adventure.Size = UDim2.fromOffset(panelWidth, 250)
        notice.Size = UDim2.fromOffset(math.clamp(width - 32, 280, 480), 48)
        notice.Position = UDim2.new(0.5, -notice.Size.X.Offset / 2, 1, -146)
        local nestWidth = math.clamp(width - 28, 300, 420)
        nestPanel.Size = UDim2.fromOffset(nestWidth, 344)
        nestPanel.Position = UDim2.new(0.5, -nestWidth / 2, 0.5, -172)
    end
    RunService.RenderStepped:Connect(updateFlock)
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
    updateMission()
    updateNest()
    updateFlock()
    remotes.MissionAction:FireServer("get_state")
    remotes.NestAction:FireServer("get_state")
    remotes.FlockAction:FireServer("get_state")
end

return AdventureHud
