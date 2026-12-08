local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local WorldData = require(ReplicatedStorage.Shared.WorldData)

local VillageUpgrade = {}
local repaired = false
local rotor: Model?
local rotorBase: CFrame?
local rotorAngle = 0
local statusLabel: TextLabel?

local COLORS = {
    Wood = Color3.fromRGB(133, 82, 45),
    Metal = Color3.fromRGB(111, 128, 127),
    Dark = Color3.fromRGB(54, 73, 70),
    Water = Color3.fromRGB(64, 192, 224),
    Leaf = Color3.fromRGB(64, 158, 79),
    Dry = Color3.fromRGB(142, 132, 91),
    Gold = Color3.fromRGB(255, 203, 55),
    White = Color3.fromRGB(248, 250, 244),
}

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

local function ball(parent: Instance, name: string, size: Vector3, position: Vector3, color: Color3): BasePart
    local part = block(parent, name, size, CFrame.new(position), color)
    part.Shape = Enum.PartType.Ball
    return part
end

local function cylinder(
    parent: Instance,
    name: string,
    height: number,
    diameter: number,
    position: Vector3,
    color: Color3
)
    local part = block(
        parent,
        name,
        Vector3.new(height, diameter, diameter),
        CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90)),
        color
    )
    part.Shape = Enum.PartType.Cylinder
    return part
end

local function flower(parent: Instance, position: Vector3, color: Color3, living: boolean)
    local stem = cylinder(
        parent,
        "Tallo",
        1.8,
        0.18,
        position + Vector3.new(0, 0.9, 0),
        if living then COLORS.Leaf else COLORS.Dry
    )
    stem.CanCollide = false
    for index = 1, 5 do
        local angle = index / 5 * math.pi * 2
        local petal = ball(
            parent,
            "Petal" .. index,
            Vector3.new(0.65, 0.35, 0.65),
            position + Vector3.new(math.cos(angle) * 0.45, 1.9, math.sin(angle) * 0.45),
            if living then color else COLORS.Dry
        )
        petal.CanCollide = false
    end
    ball(parent, "Centro", Vector3.new(0.55, 0.4, 0.55), position + Vector3.new(0, 1.95, 0), COLORS.Gold)
end

function VillageUpgrade.build(parent: Instance)
    local root = Instance.new("Model")
    root.Name = "RiegoDeVillaRaiz"
    root:SetAttribute("Repaired", false)
    root.Parent = parent

    local before = Instance.new("Folder")
    before.Name = "Antes"
    before.Parent = root
    local after = Instance.new("Folder")
    after.Name = "Despues"
    after.Parent = root

    local origin = WorldData.UpgradePosition
    cylinder(root, "Base", 0.5, 16, origin + Vector3.new(0, 0.25, 0), COLORS.Dark)
    cylinder(root, "Torre", 10, 1.4, origin + Vector3.new(0, 5, 0), COLORS.Metal)
    local axle = block(root, "Eje", Vector3.new(1.2, 1.2, 2), CFrame.new(origin + Vector3.new(0, 10, 0)), COLORS.Gold)
    axle.CanCollide = false

    local rotorModel = Instance.new("Model")
    rotorModel.Name = "Aspas"
    rotorModel.Parent = root
    for index = 1, 4 do
        local angle = (index - 1) * math.pi / 2
        local blade = block(
            rotorModel,
            "Aspa" .. index,
            Vector3.new(1.1, 6.5, 0.35),
            CFrame.new(origin + Vector3.new(0, 10, -1.2)) * CFrame.Angles(0, 0, angle) * CFrame.new(0, 3.2, 0),
            COLORS.White
        )
        blade.CanCollide = false
    end
    local hub = ball(rotorModel, "Centro", Vector3.new(1.8, 1.8, 1.8), origin + Vector3.new(0, 10, -1.2), COLORS.Gold)
    hub.CanCollide = false
    rotor = rotorModel
    rotorBase = rotorModel:GetPivot()

    for index = 1, 8 do
        local angle = index / 8 * math.pi * 2
        local position = origin + Vector3.new(math.cos(angle) * 6, 0.5, math.sin(angle) * 6)
        flower(before, position, COLORS.Dry, false)
        flower(after, position, if index % 2 == 0 then COLORS.Gold else COLORS.Water, true)
    end

    local channel =
        block(after, "CanalDeAgua", Vector3.new(2, 0.35, 22), CFrame.new(origin + Vector3.new(0, 0.6, 8)), COLORS.Water)
    channel.Material = Enum.Material.Glass
    channel.Transparency = 0.12
    channel.CanCollide = false
    for _, x in ipairs({ -4, 4 }) do
        block(before, "TuberiaRota", Vector3.new(3, 0.8, 0.8), CFrame.new(origin + Vector3.new(x, 1, 0)), COLORS.Metal)
        block(
            after,
            "TuberiaReparada",
            Vector3.new(3, 0.8, 0.8),
            CFrame.new(origin + Vector3.new(x, 1, 0)),
            COLORS.Water
        )
    end

    local marker = Instance.new("Part")
    marker.Name = "EstadoDelRiego"
    marker.Size = Vector3.new(0.2, 0.2, 0.2)
    marker.Position = origin + Vector3.new(0, 14, 0)
    marker.Transparency = 1
    marker.Anchored = true
    marker.CanCollide = false
    marker.CanQuery = false
    marker.Parent = root
    local gui = Instance.new("BillboardGui")
    gui.Size = UDim2.fromOffset(210, 46)
    gui.AlwaysOnTop = true
    gui.MaxDistance = 180
    gui.Parent = marker
    statusLabel = Instance.new("TextLabel")
    statusLabel.Size = UDim2.fromScale(1, 1)
    statusLabel.BackgroundColor3 = COLORS.Dark
    statusLabel.BackgroundTransparency = 0.15
    statusLabel.Font = Enum.Font.FredokaOne
    statusLabel.TextScaled = true
    statusLabel.TextColor3 = COLORS.White
    statusLabel.Text = "RIEGO · FALTAN 3 PIEZAS"
    statusLabel.Parent = gui
    local rounded = Instance.new("UICorner")
    rounded.CornerRadius = UDim.new(0, 10)
    rounded.Parent = statusLabel

    VillageUpgrade.setRepaired(false)
    RunService.Heartbeat:Connect(function(deltaTime)
        if repaired and rotor and rotor.Parent and rotorBase then
            rotorAngle += deltaTime * 1.2
            rotor:PivotTo(rotorBase * CFrame.Angles(0, 0, rotorAngle))
        end
    end)
    return root
end

function VillageUpgrade.setRepaired(value: boolean)
    repaired = value
    local root = rotor and rotor.Parent
    if not root then
        return
    end
    local before = root:FindFirstChild("Antes")
    local after = root:FindFirstChild("Despues")
    if before then
        for _, item in ipairs(before:GetDescendants()) do
            if item:IsA("BasePart") then
                item.Transparency = if repaired then 1 else 0
            end
        end
    end
    if after then
        for _, item in ipairs(after:GetDescendants()) do
            if item:IsA("BasePart") then
                item.Transparency = if repaired then (if item.Name == "CanalDeAgua" then 0.12 else 0) else 1
            end
        end
    end
    root:SetAttribute("Repaired", repaired)
    if statusLabel then
        statusLabel.Text = if repaired then "RIEGO · VILLA FLORECE" else "RIEGO · FALTAN 3 PIEZAS"
        statusLabel.TextColor3 = if repaired then COLORS.Gold else COLORS.White
    end
end

return VillageUpgrade
