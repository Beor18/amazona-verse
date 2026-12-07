local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net)
local Hud = require(script.Parent.Hud)
local FlightController = require(script.Parent.FlightController)

local remotesFolder = ReplicatedStorage:WaitForChild(Net.FolderName)
local remotes = {
    FlightAction = remotesFolder:WaitForChild(Net.FlightAction),
    RaceAction = remotesFolder:WaitForChild(Net.RaceAction),
    RaceState = remotesFolder:WaitForChild(Net.RaceState),
    DialogueEvent = remotesFolder:WaitForChild(Net.DialogueEvent),
    Notice = remotesFolder:WaitForChild(Net.Notice),
}

local hud = Hud.start(remotes)
FlightController.start(remotes, hud)
