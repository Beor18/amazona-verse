local WorldData = {
    MissionPieces = {
        { Id = "PiezaRueda", Name = "Rueda", Position = Vector3.new(-26, 6, 12) },
        { Id = "PiezaValvula", Name = "Válvula", Position = Vector3.new(42, 7, 14) },
        { Id = "PiezaTubo", Name = "Tubo", Position = Vector3.new(-12, 7, 48) },
    },
    UpgradePosition = Vector3.new(3, 2, -25),
    NestPositions = {
        Vector3.new(-18, 2, -38),
        Vector3.new(0, 2, -44),
        Vector3.new(18, 2, -40),
        Vector3.new(42, 2, -20),
        Vector3.new(-50, 2, 5),
        Vector3.new(-28, 2, 45),
        Vector3.new(10, 2, 50),
        Vector3.new(48, 2, 45),
    },
    NestStyles = {
        Hojas = Color3.fromRGB(86, 181, 99),
        Sol = Color3.fromRGB(255, 196, 65),
        Rio = Color3.fromRGB(72, 190, 222),
        Bandada = Color3.fromRGB(207, 126, 235),
    },
    FlockStarts = {
        CFrame.lookAt(Vector3.new(-12, 38, 45), Vector3.new(35, 48, 55)),
        CFrame.lookAt(Vector3.new(-4, 38, 45), Vector3.new(35, 48, 55)),
        CFrame.lookAt(Vector3.new(4, 38, 45), Vector3.new(35, 48, 55)),
        CFrame.lookAt(Vector3.new(12, 38, 45), Vector3.new(35, 48, 55)),
    },
    FlockCheckpoints = {
        { Name = "Nube del bosque", Position = Vector3.new(35, 48, 55), Radius = 13 },
        { Name = "Nube del este", Position = Vector3.new(70, 60, 0), Radius = 13 },
        { Name = "Nube alta", Position = Vector3.new(15, 68, -60), Radius = 13 },
        { Name = "Regreso en bandada", Position = Vector3.new(-45, 50, 15), Radius = 14 },
    },
}

return table.freeze(WorldData)
