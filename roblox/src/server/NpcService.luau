local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local CourseData = require(ReplicatedStorage.Shared.CourseData)

local NpcService = {}
local lastDialogue = {}

-- Textos originales de Tuerca, estado inventor: content/comun/personajes_v18.js (filas 81–104).
-- Traducciones oficiales: content/cap1/en.js; no se inventan nuevas líneas de canon.
local DIALOGUE = {
    Name = "Tuerca",
    es = {
        "Toda máquina merece una segunda vida. La mía ahora riega flores.",
        "La próxima obra la miramos primero, ¿vale? Incluso las mías.",
    },
    en = {
        "Every machine deserves a second life. Mine now waters flowers.",
        "Next time we look before we build, okay? Even my inventions.",
    },
}

local HIDDEN_INVENTOR_MESHES = {
    Capuchon = true,
    Chaleco = true,
}

local function interactionPart(parent: Instance): BasePart
    local part = Instance.new("Part")
    part.Name = "TuercaInteraction"
    part.Size = Vector3.new(4, 5, 4)
    part.CFrame = CFrame.new(CourseData.TuercaPosition + Vector3.new(0, 2.5, 0))
    part.Transparency = 1
    part.Anchored = true
    part.CanCollide = false
    part.CanQuery = false
    part.Parent = parent
    return part
end

local function addImportedModel(parent: Instance): boolean
    local assets = ReplicatedStorage:FindFirstChild("Assets")
    local template = assets and assets:FindFirstChild("Tuerca")
    if not template or not template:IsA("Model") then
        warn(
            "[Amazona Verse R1] Falta ReplicatedStorage.Assets.Tuerca; el NPC queda marcado como pendiente de importación."
        )
        return false
    end

    local model = template:Clone()
    model.Name = "Tuerca"
    model:SetAttribute("SourceAsset", "assets/models/personajes/tuerca.glb")
    model:SetAttribute("Appearance", "inventor")
    for _, descendant in ipairs(model:GetDescendants()) do
        if descendant:IsA("BaseScript") then
            descendant:Destroy()
        elseif descendant:IsA("BasePart") then
            descendant.Anchored = true
            descendant.CanCollide = false
            if HIDDEN_INVENTOR_MESHES[descendant.Name] then
                descendant.Transparency = 1
            end
        end
    end
    local _, bounds = model:GetBoundingBox()
    if bounds.Y > 0 then
        pcall(function()
            model:ScaleTo(3.2 / bounds.Y)
        end)
    end
    model:PivotTo(CFrame.lookAt(CourseData.TuercaPosition, CourseData.TuercaPosition + Vector3.new(0, 0, -10)))
    model.Parent = parent
    return true
end

local function addMissingModelLabel(part: BasePart)
    local gui = Instance.new("BillboardGui")
    gui.Name = "ImportRequired"
    gui.Size = UDim2.fromOffset(220, 70)
    gui.StudsOffset = Vector3.new(0, 3, 0)
    gui.AlwaysOnTop = true
    gui.Parent = part

    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundColor3 = Color3.fromRGB(44, 57, 65)
    label.BackgroundTransparency = 0.15
    label.TextColor3 = Color3.fromRGB(255, 230, 120)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 16
    label.Text = "Tuerca\nModelo pendiente de importar"
    label.Parent = gui
end

function NpcService.start(remoteTable, root: Folder)
    local model = Instance.new("Model")
    model.Name = "TuercaNPC"
    model.Parent = root

    local part = interactionPart(model)
    local imported = addImportedModel(model)
    if not imported then
        addMissingModelLabel(part)
    end

    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "HablarConTuerca"
    prompt.ActionText = "Hablar"
    prompt.ObjectText = "Tuerca"
    prompt.HoldDuration = 0
    prompt.MaxActivationDistance = 14
    prompt.RequiresLineOfSight = false
    prompt.Parent = part

    prompt.Triggered:Connect(function(player)
        local now = os.clock()
        if lastDialogue[player] and now - lastDialogue[player] < 1 then
            return
        end
        lastDialogue[player] = now

        local character = player.Character
        local rootPart = character and character:FindFirstChild("HumanoidRootPart")
        if not rootPart or not rootPart:IsA("BasePart") then
            return
        end
        if (rootPart.Position - part.Position).Magnitude > Config.MaxDialogueDistanceStuds then
            return
        end
        remoteTable.DialogueEvent:FireClient(player, DIALOGUE)
    end)
end

return NpcService
