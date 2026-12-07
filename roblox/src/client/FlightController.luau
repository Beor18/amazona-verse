local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)

local FlightController = {}
local ACTION_PREFIX = "AmazonaVerseR1_"

local function isButtonInput(input: InputObject): boolean
    return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function bindHold(button: GuiButton, setter: (boolean) -> ())
    button.InputBegan:Connect(function(input)
        if isButtonInput(input) then
            setter(true)
        end
    end)
    button.InputEnded:Connect(function(input)
        if isButtonInput(input) then
            setter(false)
        end
    end)
end

function FlightController.start(remotes, hud)
    local player = Players.LocalPlayer
    local playerModule = require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule"))
    local controls = playerModule:GetControls()
    local flying = false
    local rising = false
    local descending = false
    local boosting = false
    local lastSent = 0

    local function setFlying(value: boolean)
        flying = value
        hud.SetFlying(value)
        if not value then
            rising = false
            descending = false
            boosting = false
        end
    end

    local function watchCharacter(character: Model)
        setFlying(character:GetAttribute("Flying") == true)
        character:GetAttributeChangedSignal("Flying"):Connect(function()
            setFlying(character:GetAttribute("Flying") == true)
        end)
    end

    player.CharacterAdded:Connect(watchCharacter)
    if player.Character then
        watchCharacter(player.Character)
    end

    local function toggleFlight()
        remotes.FlightAction:FireServer("set_flight", not flying)
    end

    local function land()
        if flying then
            remotes.FlightAction:FireServer("land")
        end
    end

    hud.Fly.Activated:Connect(toggleFlight)
    hud.Land.Activated:Connect(land)
    bindHold(hud.Rise, function(held)
        rising = held
    end)
    bindHold(hud.Descend, function(held)
        descending = held
    end)
    bindHold(hud.Boost, function(held)
        boosting = held
    end)

    ContextActionService:BindAction(ACTION_PREFIX .. "ToggleFlight", function(_, inputState)
        if inputState == Enum.UserInputState.Begin then
            toggleFlight()
            return Enum.ContextActionResult.Sink
        end
        return Enum.ContextActionResult.Pass
    end, false, Enum.KeyCode.F)

    ContextActionService:BindAction(ACTION_PREFIX .. "Land", function(_, inputState)
        if inputState == Enum.UserInputState.Begin then
            land()
            return Enum.ContextActionResult.Sink
        end
        return Enum.ContextActionResult.Pass
    end, false, Enum.KeyCode.X)

    ContextActionService:BindAction(ACTION_PREFIX .. "Rise", function(_, inputState)
        if not flying then
            return Enum.ContextActionResult.Pass
        end
        rising = inputState == Enum.UserInputState.Begin
        if inputState == Enum.UserInputState.End or inputState == Enum.UserInputState.Cancel then
            rising = false
        end
        return Enum.ContextActionResult.Sink
    end, false, Enum.KeyCode.Space)

    ContextActionService:BindAction(ACTION_PREFIX .. "Descend", function(_, inputState)
        if not flying then
            return Enum.ContextActionResult.Pass
        end
        descending = inputState == Enum.UserInputState.Begin
        if inputState == Enum.UserInputState.End or inputState == Enum.UserInputState.Cancel then
            descending = false
        end
        return Enum.ContextActionResult.Sink
    end, false, Enum.KeyCode.LeftControl, Enum.KeyCode.RightControl)

    ContextActionService:BindAction(ACTION_PREFIX .. "Boost", function(_, inputState)
        if not flying then
            return Enum.ContextActionResult.Pass
        end
        boosting = inputState == Enum.UserInputState.Begin
        if inputState == Enum.UserInputState.End or inputState == Enum.UserInputState.Cancel then
            boosting = false
        end
        return Enum.ContextActionResult.Sink
    end, false, Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift)

    RunService.RenderStepped:Connect(function()
        if not flying then
            return
        end
        local now = os.clock()
        if now - lastSent < Config.FlightInputIntervalSeconds then
            return
        end
        lastSent = now

        local direction = Vector3.zero
        local camera = Workspace.CurrentCamera
        if camera then
            local move = controls:GetMoveVector()
            direction = camera.CFrame:VectorToWorldSpace(Vector3.new(move.X, 0, move.Z))
            direction = Vector3.new(direction.X, 0, direction.Z)
            if direction.Magnitude > 1 then
                direction = direction.Unit
            end
        end
        local vertical = (if rising then 1 else 0) - (if descending then 1 else 0)
        direction += Vector3.new(0, vertical, 0)
        remotes.FlightAction:FireServer("direction", direction.X, direction.Y, direction.Z, boosting)
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.KeyCode == Enum.KeyCode.Space then
            rising = false
        elseif input.KeyCode == Enum.KeyCode.LeftControl or input.KeyCode == Enum.KeyCode.RightControl then
            descending = false
        elseif input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
            boosting = false
        end
    end)
end

return FlightController
