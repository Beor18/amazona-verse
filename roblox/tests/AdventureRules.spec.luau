local AdventureRules = require("../src/shared/AdventureRules")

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

test("el encargo solo puede comenzar disponible", function()
    equal(AdventureRules.canStartMission("Available"), true, "disponible")
    equal(AdventureRules.canStartMission("Collecting"), false, "en curso")
    equal(AdventureRules.canStartMission("Completed"), false, "terminado")
end)

test("acepta una pieza nueva durante la recolección", function()
    equal(AdventureRules.canCollectPiece("Collecting", {}, "PiezaRueda"), true, "nueva")
end)

test("rechaza piezas duplicadas, inválidas o fuera de fase", function()
    equal(AdventureRules.canCollectPiece("Collecting", { PiezaRueda = true }, "PiezaRueda"), false, "duplicada")
    equal(AdventureRules.canCollectPiece("Collecting", {}, 4), false, "tipo inválido")
    equal(AdventureRules.canCollectPiece("Available", {}, "PiezaRueda"), false, "fase inválida")
end)

test("la tercera pieza pide volver con Tuerca", function()
    equal(AdventureRules.missionPhaseAfterCollection(1, 3), "Collecting", "una")
    equal(AdventureRules.missionPhaseAfterCollection(2, 3), "Collecting", "dos")
    equal(AdventureRules.missionPhaseAfterCollection(3, 3), "Returning", "tres")
end)

test("la reparación exige regreso y las tres piezas", function()
    equal(AdventureRules.canCompleteMission("Returning", 3, 3), true, "completa")
    equal(AdventureRules.canCompleteMission("Collecting", 3, 3), false, "sin regreso")
    equal(AdventureRules.canCompleteMission("Returning", 2, 3), false, "incompleta")
end)

test("la bandada admite de dos a cuatro y rechaza el quinto", function()
    equal(AdventureRules.shouldBeginFlock(1), false, "una")
    equal(AdventureRules.shouldBeginFlock(2), true, "dos")
    equal(AdventureRules.shouldBeginFlock(4), true, "cuatro")
    local ok, reason = AdventureRules.canJoinFlock("Lobby", 4, false)
    equal(ok, false, "quinta")
    equal(reason, "flock_full", "motivo")
end)

test("la bandada rechaza duplicados y entradas en curso", function()
    local duplicate, duplicateReason = AdventureRules.canJoinFlock("Lobby", 2, true)
    equal(duplicate, false, "duplicado")
    equal(duplicateReason, "flock_already_joined", "motivo duplicado")
    local active = AdventureRules.canJoinFlock("Flying", 2, false)
    equal(active, false, "en curso")
end)

test("una desconexión que deja una cotorra cancela la bandada", function()
    equal(AdventureRules.shouldCancelFlock(1), true, "una")
    equal(AdventureRules.shouldCancelFlock(2), false, "dos")
end)

test("cada integrante debe volar y entrar en la nube siguiente", function()
    local current, finished, accepted = AdventureRules.advanceMemberCheckpoint(0, 1, 8, 13, 4, true)
    equal(current, 1, "avance")
    equal(finished, false, "no final")
    equal(accepted, true, "aceptada")
end)

test("rechaza saltos, repeticiones, distancia y caminar", function()
    local _, _, skipped = AdventureRules.advanceMemberCheckpoint(0, 2, 0, 13, 4, true)
    local _, _, repeated = AdventureRules.advanceMemberCheckpoint(1, 1, 0, 13, 4, true)
    local _, _, distant = AdventureRules.advanceMemberCheckpoint(0, 1, 14, 13, 4, true)
    local _, _, walking = AdventureRules.advanceMemberCheckpoint(0, 1, 0, 13, 4, false)
    equal(skipped, false, "salto")
    equal(repeated, false, "repetición")
    equal(distant, false, "lejos")
    equal(walking, false, "sin volar")
end)

test("la nube compartida espera a todas las integrantes", function()
    local participants = { { Checkpoint = 1 }, { Checkpoint = 0 } }
    equal(AdventureRules.teamReady(participants, 1), false, "falta una")
    participants[2].Checkpoint = 1
    equal(AdventureRules.teamReady(participants, 1), true, "todas")
    equal(AdventureRules.teamReady({ participants[1] }, 1), false, "menos de dos")
end)

test("la última nube completa el vuelo cooperativo", function()
    local current, finished, accepted = AdventureRules.advanceMemberCheckpoint(3, 4, 0, 14, 4, true)
    equal(current, 4, "cuarta")
    equal(finished, true, "final")
    equal(accepted, true, "aceptada")
end)

test("los colores se desbloquean por jugar y nunca por pagar", function()
    equal(AdventureRules.nestStyleUnlocked("Hojas", false, false), false, "bloqueado")
    equal(AdventureRules.nestStyleUnlocked("Sol", true, false), true, "encargo")
    equal(AdventureRules.nestStyleUnlocked("Bandada", true, false), false, "sin bandada")
    equal(AdventureRules.nestStyleUnlocked("Bandada", true, true), true, "con bandada")
    equal(AdventureRules.nestStyleUnlocked("Inventado", true, true), false, "inválido")
end)

print(string.format("\n%d pruebas superadas; %d fallidas", passed, failed))
if failed > 0 then
    error("Las reglas de la expansión tienen fallos")
end
