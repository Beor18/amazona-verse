local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local CourseData = require(ReplicatedStorage.Shared.CourseData)

local NpcService = {}
local lastDialogue = {}

local DIALOGUE = {
    Name = "Chispa",
    es = {
        "¡Hola, plumitas! Soy Chispa, la más veloz de los Portales. ¿Una carrerita?",
        "¡Cuatro banderines y de vuelta aquí! Podemos volar 2, 3 o 4 cotorras.",
        "Cuando estés lista, pulsa «Unirme a la carrera». Sin premios sorpresa: solo volar y pasarlo bien.",
    },
    en = {
        "Hi, feathers! I'm Chispa, the fastest parrot in the Portals. Fancy a race?",
        "Four flags and back here! We can fly with 2, 3 or 4 parrots.",
        "When you are ready, press ‘Join the race’. No surprise prizes: just fly and have fun.",
    },
}

local function interactionPart(parent: Instance): BasePart
    local part = Instance.new("Part")
    part.Name = "ChispaInteraction"
    part.Size = Vector3.new(4, 5, 4)
    part.CFrame = CFrame.new(CourseData.ChispaPosition + Vector3.new(0, 2.5, 0))
    part.Transparency = 1
    part.Anchored = true
    part.CanCollide = false
    part.CanQuery = false
    part.Parent = parent
    return part
end

local function addImportedModel(parent: Instance): boolean
    local assets = ReplicatedStorage:FindFirstChild("Assets")
    local template = assets and assets:FindFirstChild("Chispa")
    if not template or not template:IsA("Model") then
        warn(
            "[Amazona Verse R1] Falta ReplicatedStorage.Assets.Chispa; el NPC queda marcado como pendiente de importación."
        )
        return false
    end

    local model = template:Clone()
    model.Name = "Chispa"
    for _, descendant in ipairs(model:GetDescendants()) do
        if descendant:IsA("BaseScript") then
            descendant:Destroy()
        elseif descendant:IsA("BasePart") then
            descendant.Anchored = true
            descendant.CanCollide = false
        end
    end
    local _, bounds = model:GetBoundingBox()
    if bounds.Y > 0 then
        pcall(function()
            model:ScaleTo(3.2 / bounds.Y)
        end)
    end
    model:PivotTo(CFrame.lookAt(CourseData.ChispaPosition, CourseData.ChispaPosition + Vector3.new(0, 0, -10)))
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
    label.Text = "Chispa\nModelo pendiente de importar"
    label.Parent = gui
end

function NpcService.start(remoteTable, root: Folder)
    local model = Instance.new("Model")
    model.Name = "ChispaNPC"
    model.Parent = root

    local part = interactionPart(model)
    local imported = addImportedModel(model)
    if not imported then
        addMissingModelLabel(part)
    end

    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "HablarConChispa"
    prompt.ActionText = "Hablar"
    prompt.ObjectText = "Chispa"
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
