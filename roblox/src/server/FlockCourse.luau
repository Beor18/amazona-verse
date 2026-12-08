local ReplicatedStorage = game:GetService("ReplicatedStorage")

local WorldData = require(ReplicatedStorage.Shared.WorldData)

local FlockCourse = {}
local COLORS = {
    Sky = Color3.fromRGB(85, 211, 239),
    Gold = Color3.fromRGB(255, 203, 55),
    Green = Color3.fromRGB(94, 205, 124),
    White = Color3.fromRGB(248, 250, 244),
    Ink = Color3.fromRGB(44, 57, 65),
}

local function block(parent: Instance, name: string, size: Vector3, cframe: CFrame, color: Color3): BasePart
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.CFrame = cframe
    part.Color = color
    part.Anchored = true
    part.CanCollide = false
    part.Material = Enum.Material.SmoothPlastic
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = parent
    return part
end

function FlockCourse.build(parent: Instance): Folder
    local course = Instance.new("Folder")
    course.Name = "BandadaDeLasNubes"
    course.Parent = parent

    for index, checkpoint in ipairs(WorldData.FlockCheckpoints) do
        local nextCheckpoint = WorldData.FlockCheckpoints[math.min(index + 1, #WorldData.FlockCheckpoints)]
        local model = Instance.new("Model")
        model.Name = "NubeBandada" .. index
        model:SetAttribute("Step", index)
        model.Parent = course

        local reference =
            block(model, "Referencia", Vector3.new(0.2, 0.2, 0.2), CFrame.new(checkpoint.Position), COLORS.Sky)
        reference.Transparency = 1
        reference.CanQuery = false
        model.PrimaryPart = reference

        local facing = CFrame.lookAt(checkpoint.Position, nextCheckpoint.Position)
        block(model, "Asta", Vector3.new(0.45, 11, 0.45), CFrame.new(checkpoint.Position), COLORS.White)
        local finial = block(
            model,
            "Remate",
            Vector3.new(1.2, 1.2, 1.2),
            CFrame.new(checkpoint.Position + Vector3.new(0, 5.8, 0)),
            COLORS.Sky
        )
        finial.Shape = Enum.PartType.Ball
        finial.Material = Enum.Material.Neon
        block(model, "Bandera", Vector3.new(7, 3.2, 0.35), facing * CFrame.new(3.7, 3.5, 0), COLORS.Sky)
        local stripe = block(model, "Franja", Vector3.new(6.5, 0.4, 0.4), facing * CFrame.new(3.7, 3.5, 0), COLORS.Gold)
        stripe.Material = Enum.Material.Neon

        for puffIndex, offset in ipairs({
            Vector3.new(-4, -5.2, 0),
            Vector3.new(0, -4.5, 0),
            Vector3.new(4, -5.2, 0),
            Vector3.new(1, -5.4, 2.5),
        }) do
            local puff = block(
                model,
                "Nube" .. puffIndex,
                Vector3.new(8, 4.8, 6.5),
                CFrame.new(checkpoint.Position + offset),
                COLORS.White
            )
            puff.Shape = Enum.PartType.Ball
            puff.Transparency = 0.08
        end

        local gui = Instance.new("BillboardGui")
        gui.Name = "Rotulo"
        gui.Size = UDim2.fromOffset(190, 44)
        gui.StudsOffset = Vector3.new(0, 8, 0)
        gui.AlwaysOnTop = true
        gui.MaxDistance = 320
        gui.Parent = reference
        local text = Instance.new("TextLabel")
        text.Name = "Texto"
        text.Size = UDim2.fromScale(1, 1)
        text.BackgroundColor3 = COLORS.Ink
        text.BackgroundTransparency = 0.16
        text.TextColor3 = COLORS.White
        text.Font = Enum.Font.FredokaOne
        text.TextScaled = true
        text.Text = string.format("BANDADA · %d", index)
        text.Parent = gui
        local rounded = Instance.new("UICorner")
        rounded.CornerRadius = UDim.new(0, 10)
        rounded.Parent = text
    end
    return course
end

function FlockCourse.setActiveStep(course: Folder, step: number, phase: string)
    for _, marker in ipairs(course:GetChildren()) do
        local markerStep = marker:GetAttribute("Step")
        if type(markerStep) ~= "number" then
            continue
        end
        local color = COLORS.Sky
        if phase == "Results" or markerStep < step then
            color = COLORS.Green
        elseif markerStep == step and phase == "Flying" then
            color = COLORS.Gold
        end
        for _, name in ipairs({ "Bandera", "Remate" }) do
            local part = marker:FindFirstChild(name)
            if part and part:IsA("BasePart") then
                part.Color = color
            end
        end
    end
end

return FlockCourse
