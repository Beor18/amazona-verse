local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local CourseData = require(game:GetService("ReplicatedStorage").Shared.CourseData)

local IslandBuilder = {}

local COLORS = {
    Grass = Color3.fromRGB(76, 169, 82),
    GrassLight = Color3.fromRGB(114, 195, 83),
    Sand = Color3.fromRGB(237, 207, 139),
    Rock = Color3.fromRGB(103, 111, 111),
    RockDark = Color3.fromRGB(76, 82, 85),
    Water = Color3.fromRGB(31, 139, 190),
    Wood = Color3.fromRGB(133, 82, 45),
    WoodLight = Color3.fromRGB(183, 126, 65),
    Thatch = Color3.fromRGB(225, 166, 67),
    Leaf = Color3.fromRGB(43, 137, 75),
    LeafLight = Color3.fromRGB(83, 177, 87),
    Sky = Color3.fromRGB(85, 211, 239),
    Gold = Color3.fromRGB(255, 203, 55),
    White = Color3.fromRGB(248, 250, 244),
}

local function basePart(name: string, className: string): BasePart
    local part = Instance.new(className) :: BasePart
    part.Name = name
    part.Anchored = true
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Material = Enum.Material.SmoothPlastic
    return part
end

local function block(parent: Instance, name: string, size: Vector3, cframe: CFrame, color: Color3): BasePart
    local part = basePart(name, "Part")
    part.Size = size
    part.CFrame = cframe
    part.Color = color
    part.Parent = parent
    return part
end

local function ball(parent: Instance, name: string, size: Vector3, cframe: CFrame, color: Color3): BasePart
    local part = block(parent, name, size, cframe, color)
    part.Shape = Enum.PartType.Ball
    return part
end

local function cylinder(parent: Instance, name: string, size: Vector3, cframe: CFrame, color: Color3): BasePart
    local part = block(parent, name, size, cframe, color)
    part.Shape = Enum.PartType.Cylinder
    return part
end

local function uprightCylinder(
    parent: Instance,
    name: string,
    height: number,
    diameter: number,
    position: Vector3,
    color: Color3
): BasePart
    return cylinder(
        parent,
        name,
        Vector3.new(height, diameter, diameter),
        CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90)),
        color
    )
end

local function sign(parent: Instance, name: string, position: Vector3, text: string, color: Color3)
    local post = block(
        parent,
        name .. "Post",
        Vector3.new(0.6, 6, 0.6),
        CFrame.new(position - Vector3.new(0, 1, 0)),
        COLORS.Wood
    )
    local panel = block(parent, name, Vector3.new(12, 5, 0.8), CFrame.new(position + Vector3.new(0, 3, 0)), color)
    local gui = Instance.new("SurfaceGui")
    gui.Name = "Text"
    gui.Face = Enum.NormalId.Back
    gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
    gui.PixelsPerStud = 40
    gui.Parent = panel

    local label = Instance.new("TextLabel")
    label.Name = "Label"
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.FredokaOne
    label.TextScaled = true
    label.TextWrapped = true
    label.TextColor3 = COLORS.White
    label.TextStrokeTransparency = 0.7
    label.Text = text
    label.Parent = gui
    return post, panel
end

local function buildBohio(parent: Instance, position: Vector3, scale: number)
    local model = Instance.new("Model")
    model.Name = "BohioPropio"
    model.Parent = parent

    uprightCylinder(
        model,
        "Paredes",
        7 * scale,
        13 * scale,
        position + Vector3.new(0, 3.5 * scale, 0),
        COLORS.WoodLight
    )
    local roof = ball(
        model,
        "Techo",
        Vector3.new(17, 7, 17) * scale,
        CFrame.new(position + Vector3.new(0, 9 * scale, 0)),
        COLORS.Thatch
    )
    roof.Material = Enum.Material.Grass
    block(
        model,
        "Puerta",
        Vector3.new(3.4, 5.5, 0.8) * scale,
        CFrame.new(position + Vector3.new(0, 2.75 * scale, -6.45 * scale)),
        COLORS.Wood
    )
    block(
        model,
        "Dintel",
        Vector3.new(4.5, 0.6, 1) * scale,
        CFrame.new(position + Vector3.new(0, 5.7 * scale, -6.5 * scale)),
        COLORS.Thatch
    )
end

local function buildTree(parent: Instance, position: Vector3, height: number, variant: number)
    local model = Instance.new("Model")
    model.Name = "ArbolPropio"
    model.Parent = parent
    uprightCylinder(model, "Tronco", height, 1.8, position + Vector3.new(0, height / 2, 0), COLORS.Wood)
    local color = if variant % 2 == 0 then COLORS.Leaf else COLORS.LeafLight
    ball(model, "CopaA", Vector3.new(10, 8, 10), CFrame.new(position + Vector3.new(0, height + 1, 0)), color)
    ball(model, "CopaB", Vector3.new(7, 6, 7), CFrame.new(position + Vector3.new(4, height, 1)), color)
    ball(model, "CopaC", Vector3.new(6, 5, 6), CFrame.new(position + Vector3.new(-3, height + 2, -2)), color)
end

local function buildCloud(parent: Instance, position: Vector3, scale: number)
    local model = Instance.new("Model")
    model.Name = "Nube"
    model.Parent = parent
    for index, offset in ipairs({
        Vector3.new(-4, 0, 0),
        Vector3.new(0, 1, 0),
        Vector3.new(4, 0, 0),
        Vector3.new(1, -1, 3),
    }) do
        local puff = ball(
            model,
            "Puff" .. index,
            Vector3.new(9, 5, 7) * scale,
            CFrame.new(position + offset * scale),
            COLORS.White
        )
        puff.CanCollide = false
        puff.Transparency = 0.12
    end
end

local function buildCloudFlag(
    parent: Instance,
    index: number,
    position: Vector3,
    lookAt: Vector3,
    isFinish: boolean
): Model
    local model = Instance.new("Model")
    model.Name = if isFinish then "Meta" else string.format("Banderin%d", index)
    model:SetAttribute("Checkpoint", index)
    model.Parent = parent

    local color = if isFinish then COLORS.Gold else COLORS.Sky
    local flagCFrame = CFrame.lookAt(position, lookAt)
    local marker = block(model, "Referencia", Vector3.new(0.2, 0.2, 0.2), CFrame.new(position), color)
    marker.Transparency = 1
    marker.CanCollide = false
    marker.CanQuery = false
    model.PrimaryPart = marker

    local pole = uprightCylinder(model, "Asta", 11, 0.45, position, COLORS.White)
    pole.CanCollide = false
    local finial = ball(model, "Remate", Vector3.new(1, 1, 1), CFrame.new(position + Vector3.new(0, 5.8, 0)), color)
    finial.Material = Enum.Material.Neon
    finial.CanCollide = false

    local flag = block(model, "Bandera", Vector3.new(6.4, 3.1, 0.35), flagCFrame * CFrame.new(3.4, 3.7, 0), color)
    flag.CanCollide = false
    local stripe = block(
        model,
        "Franja",
        Vector3.new(5.8, 0.35, 0.39),
        flagCFrame * CFrame.new(3.4, 3.7, 0),
        if isFinish then COLORS.White else COLORS.Gold
    )
    stripe.Material = Enum.Material.Neon
    stripe.CanCollide = false

    for puffIndex, offset in ipairs({
        Vector3.new(-3.5, -5.2, 0),
        Vector3.new(0, -4.5, 0),
        Vector3.new(3.5, -5.2, 0),
        Vector3.new(0.8, -5.4, 2.5),
    }) do
        local puff =
            ball(model, "Nube" .. puffIndex, Vector3.new(7.5, 4.5, 6), CFrame.new(position + offset), COLORS.White)
        puff.CanCollide = false
        puff.Transparency = 0.08
    end

    local gui = Instance.new("BillboardGui")
    gui.Name = "Rotulo"
    gui.Size = UDim2.fromOffset(170, 42)
    gui.StudsOffset = Vector3.new(0, 8, 0)
    gui.AlwaysOnTop = true
    gui.MaxDistance = 300
    gui.Parent = marker
    local text = Instance.new("TextLabel")
    text.Size = UDim2.fromScale(1, 1)
    text.BackgroundColor3 = COLORS.RockDark
    text.BackgroundTransparency = 0.18
    text.TextColor3 = if isFinish then COLORS.Gold else COLORS.White
    text.Font = Enum.Font.FredokaOne
    text.TextScaled = true
    text.Text = if isFinish then "META · 5" else string.format("BANDERÍN · %d", index)
    text.Parent = gui
    local rounded = Instance.new("UICorner")
    rounded.CornerRadius = UDim.new(0, 10)
    rounded.Parent = text

    local sparkles = Instance.new("ParticleEmitter")
    sparkles.Name = "Destellos"
    sparkles.Color = ColorSequence.new(color)
    sparkles.LightEmission = 0.55
    sparkles.Lifetime = NumberRange.new(1.2, 2)
    sparkles.Rate = 5
    sparkles.Size = NumberSequence.new(0.3)
    sparkles.Speed = NumberRange.new(0.4, 0.8)
    sparkles.SpreadAngle = Vector2.new(35, 35)
    sparkles.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.25),
        NumberSequenceKeypoint.new(1, 1),
    })
    sparkles.Parent = marker
    return model
end

local function setupLighting()
    local atmosphere = Lighting:FindFirstChild("AmazonaVerseAtmosphere") or Instance.new("Atmosphere")
    atmosphere.Name = "AmazonaVerseAtmosphere"
    if atmosphere:IsA("Atmosphere") then
        atmosphere.Density = 0.28
        atmosphere.Offset = 0.15
        atmosphere.Color = Color3.fromRGB(199, 225, 239)
        atmosphere.Decay = Color3.fromRGB(104, 133, 155)
        atmosphere.Glare = 0.12
        atmosphere.Haze = 1.4
        atmosphere.Parent = Lighting
    end

    local correction = Lighting:FindFirstChild("AmazonaVerseColor") or Instance.new("ColorCorrectionEffect")
    correction.Name = "AmazonaVerseColor"
    if correction:IsA("ColorCorrectionEffect") then
        correction.Brightness = 0.02
        correction.Contrast = 0.06
        correction.Saturation = 0.12
        correction.TintColor = Color3.fromRGB(255, 249, 236)
        correction.Parent = Lighting
    end
end

function IslandBuilder.build(): Folder
    local previous = Workspace:FindFirstChild("AmazonaVerseR1")
    if previous then
        previous:Destroy()
    end

    local root = Instance.new("Folder")
    root.Name = "AmazonaVerseR1"
    root.Parent = Workspace

    local island = Instance.new("Folder")
    island.Name = "IslaVillaRaiz"
    island.Parent = root
    local course = Instance.new("Folder")
    course.Name = "CarreraDeLasNubes"
    course.Parent = root

    local ocean = block(island, "Mar", Vector3.new(900, 4, 900), CFrame.new(0, -15, 0), COLORS.Water)
    ocean.CanCollide = false
    ocean.Reflectance = 0.08
    uprightCylinder(island, "RocaBase", 18, 210, Vector3.new(0, -8, 0), COLORS.RockDark)
    uprightCylinder(island, "Arena", 4, 202, Vector3.new(0, -0.5, 0), COLORS.Sand)
    uprightCylinder(island, "Cesped", 2, 188, Vector3.new(0, 1, 0), COLORS.Grass)

    for index = 1, 18 do
        local angle = index / 18 * math.pi * 2
        local position = Vector3.new(math.cos(angle) * 91, -4 - (index % 3), math.sin(angle) * 91)
        local rock = ball(
            island,
            "RocaCosta" .. index,
            Vector3.new(14, 18, 12),
            CFrame.new(position) * CFrame.Angles(0, angle, 0),
            if index % 2 == 0 then COLORS.Rock else COLORS.RockDark
        )
        rock.Material = Enum.Material.Slate
    end

    block(island, "SenderoCentral", Vector3.new(12, 0.3, 120), CFrame.new(0, 2.1, 0), COLORS.Sand)
    block(island, "SenderoTransversal", Vector3.new(100, 0.3, 10), CFrame.new(0, 2.12, 12), COLORS.Sand)
    buildBohio(island, Vector3.new(-34, 2, 25), 1)
    buildBohio(island, Vector3.new(36, 2, 30), 0.9)
    buildBohio(island, Vector3.new(-42, 2, -28), 0.85)

    local trees = {
        Vector3.new(-65, 2, 35),
        Vector3.new(-58, 2, 50),
        Vector3.new(-28, 2, 58),
        Vector3.new(18, 2, 63),
        Vector3.new(52, 2, 56),
        Vector3.new(69, 2, 20),
        Vector3.new(62, 2, -35),
        Vector3.new(30, 2, -57),
        Vector3.new(-22, 2, -65),
        Vector3.new(-61, 2, -48),
        Vector3.new(-73, 2, -8),
    }
    for index, position in ipairs(trees) do
        buildTree(island, position, 9 + (index % 4), index)
    end

    for index, position in ipairs(CourseData.IslandSpawns) do
        local spawn = Instance.new("SpawnLocation")
        spawn.Name = "Llegada" .. index
        spawn.Size = Vector3.new(6, 1, 6)
        spawn.CFrame = CFrame.new(position - Vector3.new(0, 3, 0))
        spawn.Color = COLORS.GrassLight
        spawn.Material = Enum.Material.SmoothPlastic
        spawn.Anchored = true
        spawn.Neutral = true
        spawn.Duration = 0
        spawn.TopSurface = Enum.SurfaceType.Smooth
        spawn.BottomSurface = Enum.SurfaceType.Smooth
        spawn.Parent = island
    end

    sign(island, "CartelVilla", Vector3.new(-10, 4, -18), "VILLA RAÍZ", COLORS.Wood)
    sign(island, "CartelCarrera", Vector3.new(24, 4, -18), "CARRERA\n2–4 COTORRAS", COLORS.Sky)
    uprightCylinder(island, "PlazaTuerca", 0.4, 15, CourseData.TuercaPosition - Vector3.new(0, 0.2, 0), COLORS.Gold)

    for index, checkpoint in ipairs(CourseData.Checkpoints) do
        local nextCheckpoint = CourseData.Checkpoints[math.min(index + 1, #CourseData.Checkpoints)]
        buildCloudFlag(course, index, checkpoint.Position, nextCheckpoint.Position, index == #CourseData.Checkpoints)
    end

    buildCloud(course, Vector3.new(0, 38, -92), 1.4)
    buildCloud(course, Vector3.new(82, 51, -12), 1)
    buildCloud(course, Vector3.new(24, 65, 87), 1.2)
    buildCloud(course, Vector3.new(-82, 53, 28), 1)

    setupLighting()
    return root
end

return IslandBuilder
