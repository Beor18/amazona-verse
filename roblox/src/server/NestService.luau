local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AdventureRules = require(ReplicatedStorage.Shared.AdventureRules)
local WorldData = require(ReplicatedStorage.Shared.WorldData)

local NestService = {}
local remotes
local rootFolder: Folder?
local nests = {}
local usedSlots = {}
local missionCompleted = false
local flockCompleted = {}
local lastChanges = {}

local function block(parent: Instance, name: string, size: Vector3, cframe: CFrame, color: Color3): BasePart
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.CFrame = cframe
    part.Color = color
    part.Anchored = true
    part.Material = Enum.Material.SmoothPlastic
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = parent
    return part
end

local function fireState(player: Player)
    local nest = nests[player]
    remotes.NestState:FireClient(player, {
        Style = if nest then nest.Style else "Hojas",
        MissionCompleted = missionCompleted,
        FlockCompleted = flockCompleted[player] == true,
        HasNest = nest ~= nil,
    })
end

local function applyStyle(player: Player)
    local nest = nests[player]
    if not nest then
        return
    end
    local color = if missionCompleted then WorldData.NestStyles[nest.Style] else Color3.fromRGB(132, 139, 116)
    nest.Banner.Color = color or WorldData.NestStyles.Hojas
    nest.Banner.Material = if nest.Style == "Bandada" and flockCompleted[player]
        then Enum.Material.Neon
        else Enum.Material.SmoothPlastic
    nest.Model:SetAttribute("Style", nest.Style)
    nest.Model:SetAttribute("Customized", missionCompleted)
end

local function firstFreeSlot(): number?
    for index = 1, #WorldData.NestPositions do
        if not usedSlots[index] then
            return index
        end
    end
    return nil
end

local function createNest(player: Player)
    if nests[player] or not rootFolder then
        return
    end
    local slot = firstFreeSlot()
    if not slot then
        warn("[Amazona Verse] No queda un espacio de nido libre para " .. player.Name)
        fireState(player)
        return
    end
    usedSlots[slot] = player

    local position = WorldData.NestPositions[slot]
    local model = Instance.new("Model")
    model.Name = "Nido_" .. player.Name
    model:SetAttribute("OwnerUserId", player.UserId)
    model:SetAttribute("SessionOnly", true)
    model.Parent = rootFolder

    local base = block(
        model,
        "Base",
        Vector3.new(8, 0.8, 8),
        CFrame.new(position + Vector3.new(0, 0.4, 0)),
        Color3.fromRGB(105, 75, 44)
    )
    base.Shape = Enum.PartType.Cylinder
    base.CFrame = CFrame.new(position + Vector3.new(0, 0.4, 0)) * CFrame.Angles(0, 0, math.rad(90))
    base.Size = Vector3.new(0.8, 8, 8)
    for index = 1, 10 do
        local angle = index / 10 * math.pi * 2
        local branch = block(
            model,
            "Rama" .. index,
            Vector3.new(2.6, 0.55, 0.7),
            CFrame.new(position + Vector3.new(math.cos(angle) * 3.2, 1.1, math.sin(angle) * 3.2))
                * CFrame.Angles(0, -angle, 0),
            Color3.fromRGB(155, 104, 54)
        )
        branch.CanCollide = false
    end
    block(
        model,
        "Percha",
        Vector3.new(7, 0.55, 0.55),
        CFrame.new(position + Vector3.new(0, 3, 0)),
        Color3.fromRGB(133, 82, 45)
    )
    block(
        model,
        "Poste",
        Vector3.new(0.5, 4, 0.5),
        CFrame.new(position + Vector3.new(0, 2, 2.8)),
        Color3.fromRGB(133, 82, 45)
    )
    local banner = block(
        model,
        "StyleBanner",
        Vector3.new(3.5, 2, 0.3),
        CFrame.new(position + Vector3.new(1.7, 3.5, 2.8)),
        WorldData.NestStyles.Hojas
    )
    banner.CanCollide = false

    local marker = Instance.new("Part")
    marker.Name = "Rotulo"
    marker.Size = Vector3.new(0.2, 0.2, 0.2)
    marker.Position = position + Vector3.new(0, 6, 0)
    marker.Transparency = 1
    marker.Anchored = true
    marker.CanCollide = false
    marker.CanQuery = false
    marker.Parent = model
    local gui = Instance.new("BillboardGui")
    gui.Size = UDim2.fromOffset(170, 40)
    gui.AlwaysOnTop = true
    gui.MaxDistance = 130
    gui.Parent = marker
    local text = Instance.new("TextLabel")
    text.Size = UDim2.fromScale(1, 1)
    text.BackgroundColor3 = Color3.fromRGB(35, 67, 62)
    text.BackgroundTransparency = 0.15
    text.TextColor3 = Color3.fromRGB(250, 230, 140)
    text.Font = Enum.Font.GothamBold
    text.TextSize = 16
    text.Text = "NIDO · " .. string.upper(player.DisplayName)
    text.Parent = gui
    local rounded = Instance.new("UICorner")
    rounded.CornerRadius = UDim.new(0, 9)
    rounded.Parent = text

    nests[player] = { Model = model, Slot = slot, Style = "Hojas", Banner = banner }
    applyStyle(player)
    fireState(player)
end

function NestService.setMissionCompleted(value: boolean)
    missionCompleted = value
    for _, player in ipairs(Players:GetPlayers()) do
        applyStyle(player)
        fireState(player)
    end
end

function NestService.setFlockCompleted(players: { Player })
    for _, player in ipairs(players) do
        if player.Parent then
            flockCompleted[player] = true
            applyStyle(player)
            fireState(player)
        end
    end
end

function NestService.start(remoteTable, world: Folder)
    remotes = remoteTable
    rootFolder = Instance.new("Folder")
    rootFolder.Name = "NidosDeJugadores"
    rootFolder.Parent = world

    remotes.NestAction.OnServerEvent:Connect(function(player, styleId)
        if styleId == "get_state" then
            fireState(player)
            return
        end
        local now = os.clock()
        if lastChanges[player] and now - lastChanges[player] < 0.25 then
            return
        end
        lastChanges[player] = now
        if not nests[player] then
            return
        end
        if not AdventureRules.nestStyleUnlocked(styleId, missionCompleted, flockCompleted[player] == true) then
            remotes.Notice:FireClient(player, if styleId == "Bandada" then "flock_locked" else "nest_locked")
            return
        end
        nests[player].Style = styleId
        applyStyle(player)
        fireState(player)
        remotes.Notice:FireClient(player, "nest_changed")
    end)

    Players.PlayerAdded:Connect(function(player)
        createNest(player)
    end)
    for _, player in ipairs(Players:GetPlayers()) do
        createNest(player)
    end
    Players.PlayerRemoving:Connect(function(player)
        local nest = nests[player]
        if nest then
            usedSlots[nest.Slot] = nil
            nest.Model:Destroy()
            nests[player] = nil
        end
        flockCompleted[player] = nil
        lastChanges[player] = nil
    end)
end

return NestService
