local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local CourseData = require(ReplicatedStorage.Shared.CourseData)
local RaceRules = require(ReplicatedStorage.Shared.RaceRules)

local CharacterService = {}
local flights = {}
local lastPackets = {}
local remotes

local function destroyFlight(player: Player)
    local flight = flights[player]
    if not flight then
        return
    end
    flights[player] = nil
    for _, instance in ipairs(flight.Instances) do
        instance:Destroy()
    end
end

local function hideDefaultAvatar(character: Model)
    for _, descendant in ipairs(character:GetDescendants()) do
        if descendant:IsA("BasePart") and descendant.Name ~= "HumanoidRootPart" then
            descendant.Transparency = 1
            descendant.LocalTransparencyModifier = 1
        elseif descendant:IsA("Decal") then
            descendant.Transparency = 1
        end
    end
end

local function applyVittata(player: Player, character: Model)
    local assets = ReplicatedStorage:FindFirstChild("Assets")
    local template = assets and assets:FindFirstChild("Vittata")
    if not template or not template:IsA("Model") then
        character:SetAttribute("VittataAssetMissing", true)
        warn("[Amazona Verse R1] Falta ReplicatedStorage.Assets.Vittata; no se sustituye por un modelo inventado.")
        if remotes then
            remotes.Notice:FireClient(player, "assetMissing")
        end
        return false
    end

    local visual = template:Clone()
    visual.Name = "VittataVisual"
    for _, descendant in ipairs(visual:GetDescendants()) do
        if descendant:IsA("Humanoid") or descendant:IsA("Animator") or descendant:IsA("BaseScript") then
            descendant:Destroy()
        end
    end

    local _, bounds = visual:GetBoundingBox()
    if bounds.Y > 0 then
        local scale = Config.CharacterHeightStuds / bounds.Y
        pcall(function()
            visual:ScaleTo(scale)
        end)
    end

    local root = character:WaitForChild("HumanoidRootPart", 10) :: BasePart?
    if not root then
        visual:Destroy()
        return false
    end

    visual:PivotTo(root.CFrame * CFrame.new(0, -1.35, 0) * CFrame.Angles(0, math.pi, 0))
    for _, descendant in ipairs(visual:GetDescendants()) do
        if descendant:IsA("BasePart") then
            descendant.Anchored = false
            descendant.CanCollide = false
            descendant.CanTouch = false
            descendant.Massless = true
            local weld = Instance.new("WeldConstraint")
            weld.Name = "VittataToRoot"
            weld.Part0 = root
            weld.Part1 = descendant
            weld.Parent = descendant
        end
    end

    hideDefaultAvatar(character)
    visual.Parent = character
    character:SetAttribute("VittataAssetMissing", false)
    character:SetAttribute("VittataApplied", true)
    return true
end

local function onCharacterAdded(player: Player, character: Model)
    destroyFlight(player)
    local humanoid = character:WaitForChild("Humanoid", 10) :: Humanoid?
    local root = character:WaitForChild("HumanoidRootPart", 10) :: BasePart?
    if not humanoid or not root then
        return
    end
    humanoid.WalkSpeed = 18
    humanoid.JumpPower = 42
    humanoid.AutoRotate = true
    applyVittata(player, character)
end

function CharacterService.teleport(player: Player, cframe: CFrame): boolean
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not character or not root or not root:IsA("BasePart") then
        return false
    end
    character:PivotTo(cframe)
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
    return true
end

function CharacterService.setFlight(player: Player, enabled: boolean): boolean
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not character or not humanoid or not root or not root:IsA("BasePart") or humanoid.Health <= 0 then
        return false
    end

    if not enabled then
        destroyFlight(player)
        humanoid.PlatformStand = false
        humanoid.AutoRotate = true
        pcall(function()
            root:SetNetworkOwnerAuto()
        end)
        humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
        character:SetAttribute("Flying", false)
        return true
    end
    if flights[player] then
        return true
    end

    local attachment = Instance.new("Attachment")
    attachment.Name = "VittataFlightAttachment"
    attachment.Parent = root

    local velocity = Instance.new("LinearVelocity")
    velocity.Name = "VittataFlightVelocity"
    velocity.Attachment0 = attachment
    velocity.RelativeTo = Enum.ActuatorRelativeTo.World
    velocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
    velocity.VectorVelocity = Vector3.zero
    velocity.MaxForce = 180000
    velocity.Parent = root

    local orientation = Instance.new("AlignOrientation")
    orientation.Name = "VittataFlightOrientation"
    orientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
    orientation.Attachment0 = attachment
    orientation.MaxTorque = 120000
    orientation.Responsiveness = 35
    orientation.CFrame = root.CFrame.Rotation
    orientation.Parent = root

    flights[player] = {
        Character = character,
        Humanoid = humanoid,
        Root = root,
        Direction = Vector3.zero,
        Boost = false,
        LastInput = os.clock(),
        Instances = { attachment, velocity, orientation },
        Velocity = velocity,
        Orientation = orientation,
    }
    humanoid.PlatformStand = true
    humanoid.AutoRotate = false
    pcall(function()
        root:SetNetworkOwner(nil)
    end)
    character:SetAttribute("Flying", true)
    return true
end

function CharacterService.land(player: Player): (boolean, string?)
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not character or not humanoid or not root or not root:IsA("BasePart") then
        return false, "no_character"
    end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { character }
    local result = Workspace:Raycast(root.Position, Vector3.new(0, -Config.LandRayDistanceStuds, 0), params)
    if not result or result.Normal.Y < 0.45 then
        return false, "no_ground"
    end

    CharacterService.setFlight(player, false)
    local offset = math.max(3, humanoid.HipHeight + 2.5)
    character:PivotTo(CFrame.new(result.Position + Vector3.new(0, offset, 0)) * root.CFrame.Rotation)
    root.AssemblyLinearVelocity = Vector3.zero
    humanoid:ChangeState(Enum.HumanoidStateType.Running)
    return true, nil
end

function CharacterService.returnToIsland(player: Player, index: number?)
    CharacterService.setFlight(player, false)
    local spawnIndex = ((index or 1) - 1) % #CourseData.IslandSpawns + 1
    local position = CourseData.IslandSpawns[spawnIndex]
    CharacterService.teleport(player, CFrame.new(position, position + Vector3.new(0, 0, -10)))
end

function CharacterService.isFlying(player: Player): boolean
    return flights[player] ~= nil
end

local function onFlightAction(player: Player, action: string, a: any, b: any, c: any, d: any)
    if type(action) ~= "string" then
        return
    end
    local now = os.clock()
    if lastPackets[player] and now - lastPackets[player] < 0.025 then
        return
    end
    lastPackets[player] = now

    if action == "set_flight" then
        if type(a) == "boolean" then
            CharacterService.setFlight(player, a)
        end
    elseif action == "land" then
        local ok, reason = CharacterService.land(player)
        if not ok and reason == "no_ground" then
            remotes.Notice:FireClient(player, "noGround")
        end
    elseif action == "direction" then
        local flight = flights[player]
        if not flight then
            return
        end
        local x, y, z = RaceRules.sanitizeDirection(a, b, c)
        if not x or not y or not z then
            return
        end
        flight.Direction = Vector3.new(x, y, z)
        flight.Boost = d == true
        flight.LastInput = now
    end
end

function CharacterService.start(remoteTable)
    remotes = remoteTable
    remotes.FlightAction.OnServerEvent:Connect(onFlightAction)

    Players.PlayerAdded:Connect(function(player)
        player.CharacterAdded:Connect(function(character)
            task.spawn(onCharacterAdded, player, character)
        end)
        if player.Character then
            task.spawn(onCharacterAdded, player, player.Character)
        end
    end)
    Players.PlayerRemoving:Connect(function(player)
        destroyFlight(player)
        lastPackets[player] = nil
    end)

    RunService.Heartbeat:Connect(function()
        for player, flight in pairs(flights) do
            if not player.Parent or flight.Character ~= player.Character or not flight.Root.Parent then
                destroyFlight(player)
                continue
            end
            if flight.Root.Position.Y < -60 then
                flight.Humanoid.Health = 0
                destroyFlight(player)
                continue
            end

            local elapsed = os.clock() - flight.LastInput
            local direction = if elapsed > Config.FlightInputTimeoutSeconds then Vector3.zero else flight.Direction
            local speed = if flight.Boost then Config.FlightBoostStudsPerSecond else Config.FlightSpeedStudsPerSecond
            local horizontal = Vector3.new(direction.X, 0, direction.Z)
            if horizontal.Magnitude > 1 then
                horizontal = horizontal.Unit
            end
            local targetVelocity = horizontal * speed
                + Vector3.new(0, direction.Y * Config.FlightVerticalSpeedStudsPerSecond, 0)
            flight.Velocity.VectorVelocity = targetVelocity

            if horizontal.Magnitude > 0.08 then
                local target = CFrame.lookAt(Vector3.zero, horizontal.Unit)
                flight.Orientation.CFrame = target
            end
        end
    end)
end

return CharacterService
