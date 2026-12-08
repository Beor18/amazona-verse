local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net)

local Remotes = {}

local function remoteEvent(folder: Folder, name: string): RemoteEvent
    local existing = folder:FindFirstChild(name)
    if existing and existing:IsA("RemoteEvent") then
        return existing
    end
    if existing then
        existing:Destroy()
    end

    local remote = Instance.new("RemoteEvent")
    remote.Name = name
    remote.Parent = folder
    return remote
end

function Remotes.ensure()
    local folder = ReplicatedStorage:FindFirstChild(Net.FolderName)
    if folder and not folder:IsA("Folder") then
        folder:Destroy()
        folder = nil
    end
    if not folder then
        folder = Instance.new("Folder")
        folder.Name = Net.FolderName
        folder.Parent = ReplicatedStorage
    end

    return {
        FlightAction = remoteEvent(folder, Net.FlightAction),
        RaceAction = remoteEvent(folder, Net.RaceAction),
        RaceState = remoteEvent(folder, Net.RaceState),
        MissionAction = remoteEvent(folder, Net.MissionAction),
        MissionState = remoteEvent(folder, Net.MissionState),
        NestAction = remoteEvent(folder, Net.NestAction),
        NestState = remoteEvent(folder, Net.NestState),
        FlockAction = remoteEvent(folder, Net.FlockAction),
        FlockState = remoteEvent(folder, Net.FlockState),
        DialogueEvent = remoteEvent(folder, Net.DialogueEvent),
        Notice = remoteEvent(folder, Net.Notice),
    }
end

return Remotes
