local CourseData = {
    IslandSpawns = {
        Vector3.new(-8, 5, 8),
        Vector3.new(8, 5, 8),
        Vector3.new(-8, 5, -8),
        Vector3.new(8, 5, -8),
    },
    RaceStarts = {
        CFrame.lookAt(Vector3.new(-12, 43, -92), Vector3.new(-12, 45, -70)),
        CFrame.lookAt(Vector3.new(-4, 43, -92), Vector3.new(-4, 45, -70)),
        CFrame.lookAt(Vector3.new(4, 43, -92), Vector3.new(4, 45, -70)),
        CFrame.lookAt(Vector3.new(12, 43, -92), Vector3.new(12, 45, -70)),
    },
    Checkpoints = {
        { Name = "Banderín 1", Position = Vector3.new(0, 45, -70), Radius = 10 },
        { Name = "Banderín 2", Position = Vector3.new(75, 58, -10), Radius = 10 },
        { Name = "Banderín 3", Position = Vector3.new(20, 72, 80), Radius = 10 },
        { Name = "Banderín 4", Position = Vector3.new(-75, 60, 25), Radius = 10 },
        { Name = "Meta", Position = Vector3.new(0, 45, -70), Radius = 11 },
    },
    TuercaPosition = Vector3.new(16, 2, -10),
}

return table.freeze(CourseData)
