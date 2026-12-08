# TAREAS_KIMI_ROBLOX · Amazona Verse en Roblox

**Encargo de Kelvin (7-dic):**
- Adaptar Amazona Verse a Roblox para que **genere dinero**.
- Lo arma **Kimi** en las PC con Windows, donde corre Roblox Studio.
- La coordinadora (Claude Code) deja aquí de dónde sacar todo.
- Kelvin aprueba instalar Roblox Studio, Rojo y Blender en esas PC para esta tarea.

## Reglas (siempre)
- **Cuenta:**
  - Todo va en la cuenta de Roblox de **Kelvin** y en un **grupo de Roblox de Kelvin** (Amazona Verse). Así el dinero y los derechos quedan a su nombre.
  - Nada en cuentas personales de agentes.
  - Las claves y las cookies no van en el repo ni en mensajes.
- **Vittata no cambia.** Se convierte el mismo modelo y la misma piel. Solo se le añade lo que Roblox necesita (esqueleto y animaciones) sin cambiar su forma.
- **Para niños.**
  - Nada de cajas sorpresa, ruletas ni compras al azar.
  - Nada de presión para comprar: ni contadores, ni «última oportunidad», ni ventaja pagada en los duelos.
  - Lo que se vende se ve antes de comprarlo.
- **Licencias:**
  - Se puede usar todo lo de Kelvin: las cotorras (tus .blend, `vittata.glb`, las pieles), los personajes, la música de Suno de su plan y la historia.
  - **No subas** los templos ni los árboles de KitBash3D y Archmodels hasta que Kelvin confirme que la licencia permite usarlos en Roblox (`docs/ASSET_AUDIT.md`).
  - Tampoco las cotorras cosplay (Mario, Joker…).
  - Los edificios del mapa se rehacen low-poly en estilo vibrant toon.
- **Bandera de Puerto Rico** fiel (`docs/BANDERA_PR_GUIA.md`). Datos educativos con fuente.
- **Decisiones de Kelvin:** los precios en Robux, publicar el juego como público y cualquier gasto, incluidos los anuncios en Roblox. Kimi propone y Kelvin dice sí.

## De dónde sacar todo (repo Beor18/amazona-verse)
| Qué | Dónde | Cómo pasarlo a Roblox |
|---|---|---|
| Vittata | `assets/models/vittata.glb` (y `vittata_base_lod1.glb`, más liviano) | En Blender: importar el .glb, revisar el rig, exportar FBX y subir con el importador 3D de Studio |
| Pieles de las 36 especies (Iguaca, la Abuela y el Papá son *A. vittata*) | `assets/textures/pieles/*.jpg`; datos en `content/comun/especies.js` | SurfaceAppearance o textura por especie, reduciendo al tamaño máximo de Roblox |
| Personajes (Ingeniera, Tuerca, Chispa, Maestro Moon, Constructor, Guardián del vuelo, Máquina del puerto) | `assets/models/personajes/*.glb`; fichas en `content/comun/personajes_v18.js`; retratos en `assets/retratos/v18/` | Igual que Vittata (NPC con animación de reposo y de hablar) |
| Ropa y accesorios | `assets/models/ropa/*.glb` | Accesorios de la cotorra (para vender, ver «Dinero») |
| Entorno (sin KitBash ni Archmodels) | `assets/models/entorno/`, `assets/models/mapa/` | Revisar uno por uno y aligerar |
| Historia, misiones y diálogos (ES y EN) | `docs/STORY_BIBLE.md`, `docs/CANON_REGISTRY.md`, `content/cap1/*.js`, `content/cap1/dialogos_cap1.json` | Se copian como tablas Luau (ModuleScripts) |
| Reglas de los minijuegos | `src/game/` (Carrera de las nubes, Duelo, Pesca, Construir, Escondite, Minigolf…) | Leer la lógica JS y reescribirla en Luau, multijugador |
| Música y efectos | `assets/audio/`, `assets/audio/sfx/sonidos.json`, `docs/BANDA_SONORA.md` | Subir como Audio de Roblox (verificar que el plan de Suno lo permite) |
| Estilo del mapa | `docs/img/referencia_mapa_kelvin.jpg`, `docs/equipo/MAPA_REFERENCIA.md` | Guía para rehacer Villa Raíz |
| Logo | `web/` (logo actual), `docs/img/referencia_logo_antes.jpg` | Icono y miniaturas del juego |
| Serie (personajes de Higgsfield, si ya están) | `docs/serie/` | Mismas caras y fichas, para que juego y serie se vean iguales |

**Código:**
- En el repo, carpeta nueva `roblox/` con un proyecto **Rojo**: `default.project.json` y `src/` en Luau.
- Así el código queda en git y no solo dentro de Studio.
- Kimi trabaja solo en `roblox/` y en este archivo. No toques `src/`, `sitio/` ni el juego web.

## Fases
- [ ] **R1 · Prueba jugable (vertical slice).**
  - Una isla de Villa Raíz.
  - Vittata como personaje del jugador: caminar, volar y posarse.
  - Un minijuego **para 2 a 4 jugadores**: la Carrera de las nubes.
  - Un NPC con diálogo (Iguaca o Tuerca).
  - Acabado: video corto o capturas para Kelvin, y el lugar en **privado**.
- [ ] **R2 · Dinero, con una propuesta para que Kelvin la apruebe.**
  - **Pases de juego cosméticos:** plumajes de las 36 especies, ropa de `assets/models/ropa/` y estelas de vuelo. Solo se ven, no dan ventaja.
  - **Premium Payouts:** Roblox paga según el tiempo que juegan los miembros Premium. Es la vía principal: un juego que engancha gana sin vender nada.
  - **Servidores privados** de pago, para jugar en familia o con la escuela.
  - **Accesorios UGC de Vittata para el avatar**, más adelante; requiere ser creador UGC.
  - **DevEx:** cambiar Robux por dólares. Verifica los requisitos actuales en la página oficial de Roblox y anótalos.
  - Entrega una tabla con cada producto, su precio propuesto en Robux y por qué no presiona a los niños.
- [ ] **R3 · Juego base.**
  - Los minijuegos multijugador más fuertes: Duelo, Construir, Escondite y Pesca.
  - Mis cotorras con las 36 especies, y el capítulo 1 de la historia.
  - Guardado con DataStore.
- [ ] **R4 · Lanzamiento, con el «sí» de Kelvin.**
  - Cuestionario de madurez (para todas las edades) y chat seguro.
  - Icono, miniaturas, descripción en ES y EN, y página del grupo.
  - Pasar a público solo cuando Kelvin lo apruebe.

## Al avanzar
- Commits pequeños solo de `roblox/` y de este archivo, con `git pull --rebase` antes de cada push.
- Registra el trabajo en `docs/equipo/REGISTRO_TAREAS.md`.
- Al cerrar cada fase:
  - marca la casilla con el commit y una línea de resultado;
  - avisa a Kelvin en 3 líneas, sobre todo cuando le toque decidir: precios, publicar o licencias.

## Bitácora
- 7-dic · La coordinadora abre la tarea por encargo de Kelvin. Empieza por R1.
- 7-dic · Kimi deja en `roblox/` el proyecto Rojo con la isla procedural propia de Villa Raíz, vuelo/aterrizaje de Vittata, carrera validada por servidor para 2–4 jugadores, diálogo ES/EN de Chispa, controles de teclado/táctiles y HUD. Se añaden conversión Blender de los GLB originales y guía de Studio; no se incluyen assets de KitBash3D/Archmodels, compras ni publicación automática.
- 7-dic · Validación local superada: 14 pruebas de reglas con Lune, revisión de sintaxis/formato con StyLua y `rojo build` correcto. **R1 sigue abierta:** faltan importar Vittata y Chispa en Studio, probar con 2–4 clientes, obtener capturas/video y confirmar el lugar privado en la cuenta/grupo de Kelvin.
- 7-dic · Corrección de la primera iteración: el NPC de R1 ahora es **Tuerca**, con el GLB original, apariencia `inventor` y sus dos diálogos ES/EN existentes; se eliminaron los anillos de vuelo y los cinco pasos de carrera usan nubes, banderas y destellos. Los nombres, avisos, HUD y guía de Studio quedaron alineados.
- 7-dic · Blender 4.2.9 generó y reimportó los FBX reales: Vittata conserva 15.278 vértices usados, 28.268 polígonos, 60 huesos, 5 acciones y su piel legible a 1024×1024; Tuerca conserva 17 mallas, 7.571 vértices usados, 14.686 polígonos y animación rígida por nodos. Las rutas de textura son relativas y los GLB originales permanecen intactos. StyLua, 14/14 pruebas Lune y `rojo build` vuelven a pasar tras estos cambios.
- 7-dic · La batería general **no se contabiliza como verde**: dos intentos de `tools/build/build.sh` se detuvieron antes de generar el sitio porque `git archive` no pudo recuperar blobs del remoto promisor (`File too large` y fallo TLS, también con HTTP/1.1); `test.sh --extra` no llegó a ejecutarse. Es un bloqueo de descarga del clon parcial, no un resultado rojo de las baterías. **R1 sigue abierta:** faltan Studio en Windows, importación, pruebas reales con 2–4 clientes y rechazo del quinto, capturas/video y lugar privado en la cuenta/grupo de Kelvin.
- 7-dic · Revalidación sobre una copia limpia de `main`: 15/15 pruebas Lune, StyLua y `rojo build` correctos, con XML de 75.109 bytes. La carrera ahora termina si una desconexión la deja por debajo del mínimo, cancela una cuenta atrás incompleta y solo admite en la salida a quien pueda teleportarse y activar el vuelo. La guía crea `build/` antes de compilar para funcionar desde un clon limpio. No se repitió Blender ni la batería general; **R1 sigue abierta** a la espera de las pruebas y evidencias reales de Studio.
- 8-dic · A solicitud de Kelvin, se implementa una expansión social de prototipo sin abrir R2/R3: encargo compartido de Tuerca con tres piezas y regreso, reparación visible del riego con agua/flores/aspas, nidos individuales con colores desbloqueados jugando y Bandada de las nubes para 2–4 donde cada nube espera a todas las integrantes. Carrera y bandada se excluyen mutuamente; hay recuperación de estado para entradas tardías, salidas y desconexiones, HUD ES/EN y controles activables por tacto. El progreso es solo de sesión, sin DataStore, compras ni publicación. Validación: 28/28 pruebas Lune (15 R1 + 13 expansión), StyLua, `git diff --check` y Rojo correctos; XML de 140.240 bytes y 32 instancias. Código `41f9216f3379a5928ed00aa8a1daaa84063a8c19`. **R1 y la expansión siguen pendientes de prueba real en Studio, capturas/video y lugar privado.**
