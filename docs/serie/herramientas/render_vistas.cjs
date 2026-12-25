// Fotos de todos los personajes para la serie, con el motor del juego. Uso: node render_vistas.cjs <carpeta> [ids separados por coma]
// Salida: <carpeta>/<id>/<vista>.png. Después: python3 hojas.py <carpeta> docs/serie/personajes
const path = require('path'), { abrir, guardar } = require('./servidor.cjs');
const out = path.resolve(process.argv[2]), solo = process.argv[3] && !/^\d/.test(process.argv[3]) ? process.argv[3].split(',') : null;
const [parte, partes] = /^\d+\/\d+$/.test(process.argv[3] || '') ? process.argv[3].split('/').map(Number) : [0, 1]; // «0/4»: una de cada cuatro, para repartir
const GIRO = { frente: 0, tres_cuartos_izq: 42, lado_izq: 90, tres_cuartos_atras_izq: 138, espalda: 180, tres_cuartos_atras_der: -138, lado_der: -90, tres_cuartos_der: -42 };
const giro = Object.entries(GIRO).map(([n, ang]) => [n, { ang }]);
const alt = [['desde_arriba', { ang: 32, alto: 38 }], ['desde_abajo', { ang: 32, alto: -16 }]];
const caras = c => [['cara_frente', { ang: 0, zona: 'cara', cara: c }], ['cara_tres_cuartos', { ang: 40, zona: 'cara', cara: c }], ['cara_lado', { ang: 90, zona: 'cara', cara: c, aire: 1.22 }]];
const V34 = { ang: 32 }, CARA = { ang: 22, zona: 'cara', cara: 0.47 };
const AVE_BASE = [[{}, [...giro, ...alt, ...caras(0.47)]]];
const AVE_POSES = [
  [{ clip: 'Celebrate' }, [['accion_celebra', V34]]], [{ clip: 'Welcome' }, [['accion_saluda', V34]]], [{ clip: 'Walk', t: 0.35, speed: 3 }, [['accion_camina', { ang: 60 }]]],
  [{ aire: 1, modo: 'glide', alas: [1, 1], t: 2 }, [['vuelo_frente', { ang: 0, alto: 6 }], ['vuelo_tres_cuartos', { ang: 38, alto: 12 }], ['vuelo_lado', { ang: 90 }], ['vuelo_espalda', { ang: 155, alto: 28 }]]],
  ...[['feliz', 'happy', 0.25], ['sorprendida', 'surprised', 0.35], ['triste', 'sad', 0], ['curiosa', 'curious', 0], ['enojada', 'angry', 0], ['asustada', 'scared', 0.6], ['dormida', 'sleep', 0], ['hablando', 'neutral', 0.7]]
    .map(([n, expresion, pico]) => [{ expresion, pico, t: 1.6 }, [['expresion_' + n, CARA]]]),
];
const ESPECIE = [[{}, [...giro, ...caras(0.47)]], [{ clip: 'Celebrate' }, [['accion_celebra', V34]]], [{ aire: 1, modo: 'glide', alas: [1, 1], t: 2 }, [['vuelo_tres_cuartos', { ang: 38, alto: 12 }], ['vuelo_espalda', { ang: 155, alto: 28 }]]]];
const NPC = poses => [['neutral', [...giro, ...alt, ...caras(0.6)]], ...poses.map(p => [p, [['accion_' + p, V34]]])];
const ROPA = [['neutral', giro.concat(caras(0.6))], ['explicar', [['accion_explicar', V34]]]];
const T = ['celebrar', 'explicar', 'pensar'];
const LISTA = [
  ['vittata', 'ave', 'vittata', {}, [...AVE_BASE, ...AVE_POSES]],
  ['vittata_aventurera', 'ave', 'vittata', { neck: { id: 'panuelo', color: '#f2a03d' }, eyes: { id: 'gafas', color: '#5a3a22' } }, ESPECIE],
  ['ingeniera', 'npc', 'ingeniera', 'responsable', NPC(T)], ['constructor', 'npc', 'constructor', 'supervisor', NPC(T)], ['tuerca', 'npc', 'tuerca', 'operador', NPC(T)],
  ['chispa', 'npc', 'chispa', 'piloto', NPC([...T, 'correr'])], ['maestro_moon', 'npc', 'maestromoon', 'mentor', NPC(T)], ['guardian_vuelo', 'npc', 'guardian', 'piloto', NPC(T)],
  ['ingeniera_aprendiz', 'npc', 'ingeniera', 'aprendiz', ROPA], ['ingeniera_rescate', 'npc', 'ingeniera', 'rescate', ROPA], ['ingeniera_jefa_obra', 'npc', 'ingeniera', 'jefa_obra', ROPA],
  ['constructor_reparador', 'npc', 'constructor', 'reparador', ROPA], ['constructor_vecino', 'npc', 'constructor', 'vecino', ROPA], ['constructor_maestro_obra', 'npc', 'constructor', 'maestro_obra', ROPA],
  ['tuerca_inventor', 'npc', 'tuerca', 'inventor', ROPA], ['tuerca_aliado', 'npc', 'tuerca', 'aliado', ROPA],
  ['maquina_puerto', 'maq', 'Bloqueando', '', [['', [...giro, ...alt]]]], ['maquina_puerto_reconvertida', 'maq', 'Reconvertida', '', [['', [...giro, ...alt]]]],
];
(async () => {
  const { g, cerrar } = await abrir();
  for (const e of await g.evaluate(() => { const E = AV_ESPECIES; return [...E.especies, ...(Array.isArray(E.extintas) ? E.extintas : Object.values(E.extintas))].map(x => x.id); })) if (e !== 'vittata') LISTA.push(['especies/' + e, 'ave', e, {}, ESPECIE]);
  for (const [k, [id, tipo, a, b, tandas]] of LISTA.entries()) {
    if (k % partes !== parte) continue;
    if (solo && !solo.includes(id)) continue;
    if (tipo === 'ave') await g.evaluate(([a, b]) => ESTUDIO.cotorra(a, b), [a, b]); else if (tipo === 'npc') await g.evaluate(([a, b]) => ESTUDIO.personaje(a, b), [a, b]); else await g.evaluate(a => ESTUDIO.maquina(a), a);
    let n = 0;
    for (const [pose, vs] of tandas) {
      const fs = await g.evaluate(([t, p, v]) => t ? ESTUDIO.fotosCotorra(p, v) : ESTUDIO.fotosNpc(p, v), [tipo === 'ave', pose, vs.map(x => x[1])]);
      fs.forEach((d, i) => { guardar(d, path.join(out, id, vs[i][0] + '.png')); n++; });
    }
    console.log(id, n);
  }
  await cerrar();
})().catch(e => { console.error(e); process.exit(1); });
