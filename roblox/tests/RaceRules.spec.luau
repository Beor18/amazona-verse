local RaceRules = require("../src/shared/RaceRules")

local passed = 0
local failed = 0

local function check(condition: boolean, message: string)
    if not condition then
        error(message, 2)
    end
end

local function equal(actual, expected, message: string)
    check(
        actual == expected,
        string.format("%s: se esperaba %s, se obtuvo %s", message, tostring(expected), tostring(actual))
    )
end

local function close(actual: number, expected: number, message: string)
    check(
        math.abs(actual - expected) < 1e-6,
        string.format("%s: se esperaba %f, se obtuvo %f", message, expected, actual)
    )
end

local function test(name: string, callback: () -> ())
    local ok, message = pcall(callback)
    if ok then
        passed += 1
        print("✓ " .. name)
    else
        failed += 1
        warn("✗ " .. name .. "\n" .. tostring(message))
    end
end

test("permite entrar en Idle y Lobby", function()
    local okIdle = RaceRules.canJoin("Idle", 0, false)
    local okLobby = RaceRules.canJoin("Lobby", 3, false)
    equal(okIdle, true, "Idle")
    equal(okLobby, true, "Lobby")
end)

test("no permite duplicar una inscripción", function()
    local ok, reason = RaceRules.canJoin("Lobby", 2, true)
    equal(ok, false, "duplicado")
    equal(reason, "already_joined", "motivo duplicado")
end)

test("rechaza entradas fuera de Idle y Lobby", function()
    for _, phase in ipairs({ "Countdown", "Racing", "Results" }) do
        local ok, reason = RaceRules.canJoin(phase, 1, false)
        equal(ok, false, phase)
        equal(reason, "race_in_progress", "motivo " .. phase)
    end
end)

test("rechaza el quinto jugador", function()
    local ok, reason = RaceRules.canJoin("Lobby", 4, false)
    equal(ok, false, "carrera llena")
    equal(reason, "race_full", "motivo carrera llena")
end)

test("la cuenta atrás solo abre con dos a cuatro", function()
    equal(RaceRules.shouldBeginCountdown(0), false, "cero")
    equal(RaceRules.shouldBeginCountdown(1), false, "uno")
    equal(RaceRules.shouldBeginCountdown(2), true, "dos")
    equal(RaceRules.shouldBeginCountdown(3), true, "tres")
    equal(RaceRules.shouldBeginCountdown(4), true, "cuatro")
    equal(RaceRules.shouldBeginCountdown(5), false, "cinco")
end)

test("cancela la sala si queda menos de dos", function()
    equal(RaceRules.shouldCancelLobby(0), true, "vacía")
    equal(RaceRules.shouldCancelLobby(1), true, "una")
    equal(RaceRules.shouldCancelLobby(2), false, "dos")
end)

test("termina una carrera que queda por debajo del mínimo", function()
    equal(RaceRules.shouldEndRace(0), true, "sin participantes")
    equal(RaceRules.shouldEndRace(1), true, "un participante")
    equal(RaceRules.shouldEndRace(2), false, "dos participantes")
    equal(RaceRules.shouldEndRace(4), false, "cuatro participantes")
end)

test("acepta únicamente el siguiente banderín dentro del radio", function()
    local current, finished, accepted = RaceRules.advanceCheckpoint(0, 1, 10, 10, 5)
    equal(current, 1, "avance")
    equal(finished, false, "aún no termina")
    equal(accepted, true, "aceptado")
end)

test("rechaza saltarse o repetir banderines", function()
    local _, _, skipped = RaceRules.advanceCheckpoint(0, 2, 0, 10, 5)
    local _, _, repeated = RaceRules.advanceCheckpoint(2, 2, 0, 10, 5)
    equal(skipped, false, "salto")
    equal(repeated, false, "repetición")
end)

test("rechaza un banderín fuera de alcance", function()
    local current, finished, accepted = RaceRules.advanceCheckpoint(0, 1, 10.01, 10, 5)
    equal(current, 0, "sin avance")
    equal(finished, false, "sin final")
    equal(accepted, false, "rechazado")
end)

test("el quinto paso termina la carrera", function()
    local current, finished, accepted = RaceRules.advanceCheckpoint(4, 5, 0, 11, 5)
    equal(current, 5, "meta")
    equal(finished, true, "finalizado")
    equal(accepted, true, "aceptado")
end)

test("asigna puestos consecutivos", function()
    equal(RaceRules.nextPlacement(0), 1, "primero")
    equal(RaceRules.nextPlacement(1), 2, "segundo")
    equal(RaceRules.nextPlacement(3), 4, "cuarto")
end)

test("conserva una dirección válida", function()
    local x, y, z = RaceRules.sanitizeDirection(0.25, -0.5, 0.75)
    close(x, 0.25, "x")
    close(y, -0.5, "y")
    close(z, 0.75, "z")
end)

test("normaliza una dirección excesiva", function()
    local x, y, z = RaceRules.sanitizeDirection(3, 4, 0)
    close(x, 0.6, "x normalizada")
    close(y, 0.8, "y normalizada")
    close(z, 0, "z normalizada")
end)

test("rechaza tipos, NaN e infinito", function()
    local nan = 0 / 0
    local invalidValues = {
        { "0", 0, 0 },
        { 0, nil, 0 },
        { nan, 0, 0 },
        { 0, math.huge, 0 },
        { 0, 0, -math.huge },
    }
    for index, values in ipairs(invalidValues) do
        local x, y, z = RaceRules.sanitizeDirection(values[1], values[2], values[3])
        equal(x, nil, "x inválida " .. index)
        equal(y, nil, "y inválida " .. index)
        equal(z, nil, "z inválida " .. index)
    end
end)

print(string.format("\n%d pruebas superadas; %d fallidas", passed, failed))
if failed > 0 then
    error("Las reglas R1 tienen fallos")
end
