local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AdventureRules = require(ReplicatedStorage.Shared.AdventureRules)
local Config = require(ReplicatedStorage.Shared.Config)
local WorldData = require(ReplicatedStorage.Shared.WorldData)
local VillageUpgrade = require(script.Parent.VillageUpgrade)

local MissionService = {}
local remotes
local nestService
local phase = "Available"
local found: { [string]: boolean } = {}
local records = {}
local missionPrompt: ProximityPrompt?
local interactionPart: BasePart?

local function foundCount(): number
    local count = 0
    for _ in pairs(found) do
        count += 1
    end
    return count
end

local function snapshot()
    return {
        Phase = phase,
        FoundCount = foundCount(),
        RequiredCount = #WorldData.MissionPieces,
        Repaired = phase == "Completed",
    }
end

local function setRecordVisible(record, visible: boolean)
    record.Part.Transparency = if visible then 0 else 1
    record.Prompt.Enabled = visible
    record.Label.Enabled = visible
    record.Sparkles.Enabled = visible
end

local function broadcast()
    if missionPrompt then
        missionPrompt.ActionText = if phase == "Returning" then "Reparar" else "Ayudar"
        missionPrompt.Enabled = phase ~= "Collecting" and phase ~= "Completed"
    end
    remotes.MissionState:FireAllClients(snapshot())
end

local function nearTuerca(player: Player): boolean
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    return root ~= nil
        and root:IsA("BasePart")
        and interactionPart ~= nil
        and (root.Position - interactionPart.Position).Magnitude <= Config.MaxDialogueDistanceStuds
end

local function completeMission(player: Player)
    if not nearTuerca(player) then
        remotes.Notice:FireClient(player, "near_tuerca")
        return
    end
    if not AdventureRules.canCompleteMission(phase, foundCount(), #WorldData.MissionPieces) then
        remotes.Notice:FireClient(player, if phase == "Completed" then "mission_already" else "mission_incomplete")
        return
    end

    phase = "Completed"
    VillageUpgrade.setRepaired(true)
    if nestService then
        nestService.setMissionCompleted(true)
    end
    remotes.Notice:FireAllClients("upgrade_ready")
    broadcast()
end

local function startMission(player: Player)
    if not nearTuerca(player) then
        remotes.Notice:FireClient(player, "near_tuerca")
        return
    end
    if not AdventureRules.canStartMission(phase) then
        remotes.Notice:FireClient(player, if phase == "Completed" then "mission_already" else "mission_incomplete")
        return
    end

    phase = "Collecting"
    for _, record in ipairs(records) do
        setRecordVisible(record, found[record.Id] == nil)
    end
    broadcast()
end

local function collectPiece(player: Player, record)
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root or not root:IsA("BasePart") or (root.Position - record.Part.Position).Magnitude > 14 then
        return
    end
    if not AdventureRules.canCollectPiece(phase, found, record.Id) then
        return
    end

    found[record.Id] = true
    setRecordVisible(record, false)
    phase = AdventureRules.missionPhaseAfterCollection(foundCount(), #WorldData.MissionPieces)
    remotes.Notice:FireAllClients("piece_found", foundCount())
    if phase == "Returning" and missionPrompt then
        missionPrompt.Enabled = true
    end
    broadcast()
end

local function buildPieces(parent: Instance)
    local folder = Instance.new("Folder")
    folder.Name = "EncargoDeTuerca"
    folder.Parent = parent

    for _, piece in ipairs(WorldData.MissionPieces) do
        local part = Instance.new("Part")
        part.Name = piece.Id
        part.Shape = Enum.PartType.Cylinder
        part.Size = Vector3.new(0.8, 2.2, 2.2)
        part.CFrame = CFrame.new(piece.Position) * CFrame.Angles(0, 0, math.rad(90))
        part.Color = Color3.fromRGB(255, 198, 62)
        part.Material = Enum.Material.Metal
        part.Anchored = true
        part.CanCollide = false
        part.Parent = folder

        local prompt = Instance.new("ProximityPrompt")
        prompt.Name = "Recoger"
        prompt.ActionText = "Recuperar"
        prompt.ObjectText = piece.Name
        prompt.HoldDuration = 0.25
        prompt.MaxActivationDistance = 12
        prompt.RequiresLineOfSight = false
        prompt.Parent = part

        local gui = Instance.new("BillboardGui")
        gui.Name = "Rotulo"
        gui.Size = UDim2.fromOffset(150, 40)
        gui.StudsOffset = Vector3.new(0, 3, 0)
        gui.AlwaysOnTop = true
        gui.MaxDistance = 220
        gui.Parent = part
        local text = Instance.new("TextLabel")
        text.Size = UDim2.fromScale(1, 1)
        text.BackgroundColor3 = Color3.fromRGB(38, 68, 66)
        text.BackgroundTransparency = 0.12
        text.TextColor3 = Color3.fromRGB(255, 218, 92)
        text.Font = Enum.Font.GothamBold
        text.TextSize = 16
        text.Text = "PIEZA · " .. string.upper(piece.Name)
        text.Parent = gui
        local rounded = Instance.new("UICorner")
        rounded.CornerRadius = UDim.new(0, 9)
        rounded.Parent = text

        local sparkles = Instance.new("ParticleEmitter")
        sparkles.Color = ColorSequence.new(Color3.fromRGB(255, 218, 92))
        sparkles.Lifetime = NumberRange.new(0.8, 1.4)
        sparkles.Rate = 7
        sparkles.Size = NumberSequence.new(0.22)
        sparkles.Speed = NumberRange.new(0.5, 1)
        sparkles.Parent = part

        local record = { Id = piece.Id, Part = part, Prompt = prompt, Label = gui, Sparkles = sparkles }
        table.insert(records, record)
        setRecordVisible(record, false)
        prompt.Triggered:Connect(function(player)
            collectPiece(player, record)
        end)
    end
end

function MissionService.start(remoteTable, world: Folder, nestServiceModule)
    remotes = remoteTable
    nestService = nestServiceModule
    VillageUpgrade.build(world)
    buildPieces(world)

    local npc = world:FindFirstChild("TuercaNPC")
    local part = npc and npc:FindFirstChild("TuercaInteraction")
    if part and part:IsA("BasePart") then
        interactionPart = part
        local prompt = Instance.new("ProximityPrompt")
        prompt.Name = "EncargoDeTuerca"
        prompt.ActionText = "Ayudar"
        prompt.ObjectText = "Riego de Villa Raíz"
        prompt.HoldDuration = 0
        prompt.MaxActivationDistance = 14
        prompt.RequiresLineOfSight = false
        prompt.Parent = part
        missionPrompt = prompt
        prompt.Triggered:Connect(function(player)
            if phase == "Available" then
                startMission(player)
            elseif phase == "Returning" then
                completeMission(player)
            end
        end)
    else
        warn("[Amazona Verse] No se encontró el punto de interacción de Tuerca para el encargo.")
    end

    remotes.MissionAction.OnServerEvent:Connect(function(player, action)
        if action == "get_state" then
            remotes.MissionState:FireClient(player, snapshot())
        elseif action == "start" then
            startMission(player)
        elseif action == "complete" then
            completeMission(player)
        end
    end)
    Players.PlayerAdded:Connect(function(player)
        remotes.MissionState:FireClient(player, snapshot())
    end)
    for _, player in ipairs(Players:GetPlayers()) do
        remotes.MissionState:FireClient(player, snapshot())
    end
    broadcast()
end

return MissionService
