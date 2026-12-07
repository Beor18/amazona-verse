local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharacterService = require(script.Parent.CharacterService)
local IslandBuilder = require(script.Parent.IslandBuilder)
local NpcService = require(script.Parent.NpcService)
local RaceService = require(script.Parent.RaceService)
local Remotes = require(script.Parent.Remotes)

local remotes = Remotes.ensure()
local world = IslandBuilder.build()
CharacterService.start(remotes)
RaceService.start(remotes, CharacterService)
NpcService.start(remotes, world)

print(
    "[Amazona Verse R1] Villa Raíz, vuelo, carrera 2–4 y Tuerca inicializados. Lugar privado; sin publicación automática."
)
