local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharacterService = require(script.Parent.CharacterService)
local FlockService = require(script.Parent.FlockService)
local IslandBuilder = require(script.Parent.IslandBuilder)
local MissionService = require(script.Parent.MissionService)
local NestService = require(script.Parent.NestService)
local NpcService = require(script.Parent.NpcService)
local RaceService = require(script.Parent.RaceService)
local Remotes = require(script.Parent.Remotes)

local remotes = Remotes.ensure()
local world = IslandBuilder.build()
CharacterService.start(remotes)
RaceService.start(remotes, CharacterService)
NpcService.start(remotes, world)
NestService.start(remotes, world)
MissionService.start(remotes, world, NestService)
FlockService.start(remotes, CharacterService, NestService, world)

print(
    "[Amazona Verse] Villa Raíz, carrera, encargo, nidos y bandada inicializados. Sesión privada; sin guardado, compras ni publicación automática."
)
