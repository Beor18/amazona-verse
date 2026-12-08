local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net)
local AdventureHud = require(script.Parent.AdventureHud)
local Hud = require(script.Parent.Hud)
local FlightController = require(script.Parent.FlightController)

local remotesFolder = ReplicatedStorage:WaitForChild(Net.FolderName)
local remotes = {
    FlightAction = remotesFolder:WaitForChild(Net.FlightAction),
    RaceAction = remotesFolder:WaitForChild(Net.RaceAction),
    RaceState = remotesFolder:WaitForChild(Net.RaceState),
    MissionAction = remotesFolder:WaitForChild(Net.MissionAction),
    MissionState = remotesFolder:WaitForChild(Net.MissionState),
    NestAction = remotesFolder:WaitForChild(Net.NestAction),
    NestState = remotesFolder:WaitForChild(Net.NestState),
    FlockAction = remotesFolder:WaitForChild(Net.FlockAction),
    FlockState = remotesFolder:WaitForChild(Net.FlockState),
    DialogueEvent = remotesFolder:WaitForChild(Net.DialogueEvent),
    Notice = remotesFolder:WaitForChild(Net.Notice),
}

local hud = Hud.start(remotes)
AdventureHud.start(remotes)
FlightController.start(remotes, hud)
