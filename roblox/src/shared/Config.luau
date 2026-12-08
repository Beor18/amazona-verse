--!strict

local Config = {
    GameName = "Amazona Verse · R1",
    MinRacePlayers = 2,
    MaxRacePlayers = 4,
    LobbyCountdownSeconds = 20,
    RaceCountdownSeconds = 5,
    RaceDurationSeconds = 150,
    ResultsDurationSeconds = 12,
    FlockLobbySeconds = 8,
    FlockCountdownSeconds = 4,
    FlockDurationSeconds = 150,
    FlockResultsSeconds = 10,
    CheckpointRadiusStuds = 10,
    CheckpointCount = 5, -- Cuatro banderines y el regreso a la meta.
    FlightSpeedStudsPerSecond = 42,
    FlightBoostStudsPerSecond = 62,
    FlightVerticalSpeedStudsPerSecond = 32,
    FlightInputIntervalSeconds = 0.05,
    FlightInputTimeoutSeconds = 1.5,
    LandRayDistanceStuds = 28,
    CharacterHeightStuds = 3.6,
    MaxDialogueDistanceStuds = 18,
}

return table.freeze(Config)
