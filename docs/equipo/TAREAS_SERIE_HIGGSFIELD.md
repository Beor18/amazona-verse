# TAREAS · Serie animada de Amazona Verse con Higgsfield

**Encargo de Kelvin (27-nov):** probar una serie animada para YouTube e Instagram, y más adelante quizás vender los derechos a la televisión. Se hace con Higgsfield, a partir de lo que ya tenemos: personajes, mundo e historia. Si hace falta, se crean personajes nuevos.

- **Quién la lleva:** la sesión de Claude web. Es la dueña de esta tarea y coordina sola.
- **Objetivo:** que niños y adultos se queden pegados.
- **Orden:** primero todo lo que salga gratis, luego una prueba.

## Reglas de esta tarea
1. **Créditos de Higgsfield.**
   - Primero mira el saldo y las generaciones gratis (`balance` y `show_plans_and_credits`).
   - Usa solo lo gratis (`use_free_gens`, `max_credits: 0`) hasta que Kelvin apruebe un presupuesto.
   - Antes de cualquier generación con créditos, pásale a Kelvin el precio (`estimate_*_cost`) y espera su «sí».
2. **Canon, historia, arte, dinero y legal son de Kelvin.**
   - Se proponen y él escoge.
   - Los personajes nuevos y los diseños (Iguaca, la Abuela, el Papá) son propuestas hasta que él diga sí. Se anotan en `docs/CANON_REGISTRY.md` como PROVISIONAL.
3. **Vittata no se cambia.** Las referencias salen de `assets/models/vittata.glb` tal cual.
4. **Propiedad intelectual (clave para la televisión).**
   - **Las cotorras son de Kelvin:** él pagó los modelos y las pieles (los 22 .blend, `vittata.glb` y `assets/textures/pieles/`). Están aprobadas para subir a Higgsfield y para la serie (Kelvin, 27-nov).
   - No subas a Higgsfield renders de los templos ni de los árboles de KitBash3D y Archmodels. Tampoco las cotorras cosplay (Mario, Joker…): el modelo es de Kelvin, pero el personaje es de Nintendo y DC. Su licencia comercial no está comprobada (`docs/ASSET_AUDIT.md`, `docs/COMIC_SERIES_BIBLE.md`).
   - Los fondos de la serie se generan nuevos en Higgsfield, inspirados en Puerto Rico y en `docs/img/referencia_mapa_kelvin.jpg`.
5. **Bandera de Puerto Rico:** solo si sale fiel (`docs/BANDERA_PR_GUIA.md`).
6. **Público de todas las edades.** El gancho es la aventura y el humor. Nada de «aprende ciencia» y nada que asuste o sea violento.
7. **No publiques en redes nada.** Ni TikTok, ni Instagram, ni YouTube. Kelvin decide qué sale y cuándo.
8. Si tu sesión tiene el skill `higgsfield-academy-kelvin` o `estudio-kelvin`, úsalo para ahorrar créditos.

## Fuentes (todo en este repo)
| Qué | Dónde |
|---|---|
| Vittata 3D | `assets/models/vittata.glb` |
| Ingeniera, Tuerca, Chispa, Maestro Moon, Constructor, Guardián del vuelo, Máquina del puerto | `assets/models/personajes/*.glb` |
| Retratos ya hechos | `assets/retratos/v18/*.jpg` |
| Pieles de las 36 especies (Iguaca y su familia son *A. vittata*) | `assets/textures/pieles/*.jpg`, `content/comun/especies.js` |
| Ficha de cada personaje (rol, estados, diálogos) | `content/comun/personajes_v18.js` |
| Historia y temporadas | `docs/STORY_BIBLE.md`, `docs/CANON_REGISTRY.md` |
| Guion del cap. 1 y del cómic | `docs/CHAPTER_01_SCRIPT.md`, `docs/COMIC_SERIES_BIBLE.md`, `content/cap1/dialogos_cap1.json` |
| Paleta y letras | `docs/COMIC_SERIES_BIBLE.md` (verde selva, naranja pico, rojo frente, azul río, dorado) |
| Música y efectos (Suno) | `assets/audio/`, `docs/BANDA_SONORA.md` |
| Mapa de referencia (estilo) | `docs/img/referencia_mapa_kelvin.jpg` |

Los .blend originales de Kelvin no están en el repo. Hoy no hacen falta.

## Equipo desde el 25-dic (Kelvin: «llevar esto a monetizar, a crear esas mini series»)
| Quién | Le toca | Espera a |
|---|---|---|
| **Coordinadora** (Claude Code) | Personajes en Higgsfield (hecho), toma de prueba, clips y montaje del piloto | «Sí» de Kelvin a los créditos |
| **Claude web** | Una imagen clave por toma con GPT Image Unlimited en la web (0 créditos), con los personajes nuevos de `HIGGSFIELD_IDS.md`; diseño final de Iguaca, la Abuela y el Papá | Que Kelvin escoja piloto y A, B o C |
| **Grok** | QA-253: Chispa, Moon y el Guardián con la cabeza en los pies en el juego, con su prueba. No publica: avisa a la coordinadora | Que Kelvin lo reactive |
| **Kimi** | Roblox R1 en Studio, y después la tabla de dinero de R2 | PC con Windows y la cuenta de Roblox de Kelvin |

Reglas nuevas para todos:
- **Color: Vibrant Toon**, siempre, en personajes, fondos y tomas.
- Vittata es de **verde intenso**, no lima. Lo que se hizo antes del 25-dic con el elemento viejo (propuestas S4 incluidas) puede tener el verde equivocado: compararlo con `docs/serie/personajes/vittata/hoja.jpg`.
- **Tuerca es un mono**, no una persona.
- El dinero, en `docs/serie/PLAN_MONETIZAR.md`.

## Fases
- [x] **S1 · Paquete de personajes (gratis).** · `abef400` · 8 personajes × 4 vistas desde sus .glb y fichas en `docs/serie/PERSONAJES.md`.
  - Renderiza cada personaje desde su .glb con el Chromium de la sesión (Three.js), sobre fondo neutro: de frente, de lado, de 3/4 y en una pose de acción.
  - Guárdalo en `docs/serie/personajes/<id>/`.
  - Escribe una ficha corta por personaje en `docs/serie/PERSONAJES.md`: aspecto, personalidad, cómo habla y qué quiere.
- [x] **S2 · Subir a Higgsfield (gratis).** · este commit · 8 elementos «completed» en My Elements, 0 créditos (saldo 7,511.8). Ids en `docs/serie/HIGGSFIELD_IDS.md`.
  - Sube esas imágenes (`media_upload` → `media_confirm`).
  - Crea un elemento o personaje por cada uno (`elements_create`), para que salgan iguales en cada toma.
  - Anota los ids en `docs/serie/HIGGSFIELD_IDS.md`. Son ids, no claves.
- [x] **S3 · Biblia de la serie.** · este commit · `docs/serie/BIBLIA_SERIE.md` con 3 pilotos (A épico, B comedia Chispa, C perforadora). **Esperando que Kelvin escoja.**
  - `docs/serie/BIBLIA_SERIE.md`: premisa, tono, el formato (episodios de 60 a 90 s para redes y 11 min para la televisión) y cómo cada episodio termina con gancho.
  - **3 ideas de piloto** para que Kelvin escoja.
  - Parte de la temporada 1 «El mundo roto»: Vittata quiere hacerlo todo sola y aprende a trabajar con Iguaca y los 36.
- [x] **S4 · Personajes que faltan (propuesta).** · este commit · 3 hojas A/B/C (Abuela, Papá, Iguaca) con GPT Image 2.6 Unlimited en la web, 0 créditos. `docs/serie/PROPUESTAS_S4.md`. **Esperando que Kelvin escoja.**
  - Iguaca, la Abuela y el Papá: todos *A. vittata*, pero que se distingan de Vittata por la edad, el porte o un rasgo propio.
  - Haz 2 o 3 propuestas de cada uno con generaciones gratis. Kelvin escoge.
- [ ] **S5 · Prueba (con el «sí» de Kelvin).**
  - Guion gráfico de 6 a 8 tomas de la idea escogida.
  - Pasa el presupuesto a Kelvin y, si dice sí, genera un teaser de 30 a 60 s, con música de Suno del repo.
- [ ] **S6 · Paquete para vender a la televisión (después).**
  - Una página de presentación con la biblia, los personajes, el teaser y el plan de la temporada.
  - Más la lista de licencias que hay que tener limpias.

## Al avanzar
- Marca cada fase con el commit y una línea de resultado.
- Registra la tarea en `REGISTRO_TAREAS.md`.
- Avisa a Kelvin en 3 líneas al cerrar cada fase, sobre todo cuando le toque escoger.
- Commits pequeños, solo de `docs/serie/` y de este archivo. Haz `git pull --rebase` antes de cada push.
- No toques `src/`, `sitio/` ni el juego.

## Bitácora
- 27-nov · La coordinadora (Claude Code) abre la tarea por encargo de Kelvin. El piloto de 60 a 90 s queda propuesto. La llevará Claude web.
- 27-nov · Claude web: S1 a S3 hechas, sin gastar créditos.
  - Los .glb de piezas (Ingeniera, Tuerca, Chispa, Moon, Constructor, Guardián) traen las rotaciones de la animación repetidas en cada pieza y les falta la altura de la cabeza y los hombros. Para las fotos se recolocó, sin tocar los .glb. Posible problema también en el juego: revisarlo aparte.
  - El proxy bloquea `upload.higgsfield.ai`, así que las imágenes se importaron desde las URL públicas de GitHub.
  - Siguiente: S4 (Iguaca, la Abuela y el Papá) con generaciones gratis cuando Kelvin escoja piloto y estilo.
- 27-nov · Claude web: S4 hecha en la web de Higgsfield (Unlimited, saldo sin cambios). Las versiones completas están en la galería de Higgsfield; en el repo solo hay vistas previas, porque el proxy bloquea la CDN.
- 25-dic · Coordinadora: S1 y S2 rehechas. 52 personajes (17 del elenco con sus ropas y 35 cotorras; con Vittata, las 36) fotografiados con el motor del juego en Vibrant Toon y subidos a Higgsfield sin gastar créditos. Los elementos de antes conservan su id.
