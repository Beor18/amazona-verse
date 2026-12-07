# Amazona Verse · Roblox R1

Prueba jugable privada de **Villa Raíz**: Vittata puede caminar, volar y posarse; Tuerca habla con sus diálogos originales y la **Carrera de las nubes** admite 2–4 jugadores. El servidor valida las inscripciones, los cinco pasos ordenados (cuatro banderines y la meta) y los puestos de llegada. Los banderines son nubes con banderas, **sin anillos de vuelo**.

## Estado

- Implementados en código: isla procedural propia, vuelo de servidor, controles de teclado y tactiles, carrera 2–4, resultados, diálogo ES/EN y avisos.
- Validado fuera de Studio: 15 pruebas de reglas, formato/sintaxis con StyLua y compilación con Rojo.
- Convertidos y reimportados con Blender 4.2.9: Vittata conserva 15.278 vértices usados, 28.268 polígonos, 60 huesos y 5 acciones; Tuerca conserva 17 mallas y sus animaciones. La piel se lee a 1024×1024 mediante una ruta relativa portable.
- **R1 no está cerrada todavía.** Faltan importar los modelos originales en Studio, comprobar el juego con 2–4 clientes, obtener capturas/video y guardar el lugar privado en la cuenta/grupo de Kelvin.

No contiene compras, Robux, cajas sorpresa, premios aleatorios ni publicación automática. No usa templos o árboles de KitBash3D/Archmodels ni cotorras cosplay.

## Herramientas

En una PC Windows con Roblox Studio y Blender 4.x:

```powershell
cd roblox
rokit install
rojo plugin install
```

`rokit.toml` fija Rojo 7.7.1, Lune 0.11.2 y StyLua 2.6.0. Si no se usa Rokit, instala esas mismas versiones con tus herramientas habituales.

## Validación local

Desde `roblox/`:

```powershell
lune run tests/RaceRules.spec.luau
stylua --check src tests
New-Item -ItemType Directory -Force build | Out-Null
rojo build default.project.json --output build/AmazonaVerseR1.rbxlx
```

El archivo de `build/` es generado y no se commitea. Para conservar los modelos importados manualmente, usa sincronización con Studio en vez de reconstruir el lugar después de importarlos.

## Abrir en Studio

1. Abre un lugar vacío de prueba, no el juego web.
2. Desde `roblox/`, ejecuta `rojo serve`.
3. En Studio, abre el plugin Rojo y pulsa **Connect**.
4. Sigue `docs/STUDIO_SETUP.md` para importar Vittata y Tuerca, hacer la prueba multijugador y guardar el lugar privado.

## Estructura

```text
roblox/
├── default.project.json       # Árbol DataModel de Rojo
├── src/
│   ├── client/                # Controles, HUD, diálogo y guía de carrera
│   ├── server/                # Isla, vuelo, carrera, NPC y remotes
│   └── shared/                # Configuración, reglas, recorrido y textos
├── tests/                     # Reglas puras ejecutables con Lune
├── tools/convert_models.py    # GLB original -> FBX, sin alterar el origen
└── docs/STUDIO_SETUP.md       # Importación, pruebas, capturas y privacidad
```

`ReplicatedStorage.Assets` conserva instancias desconocidas para que Rojo no borre los modelos importados desde Studio. Los nombres exigidos son `Vittata` y `Tuerca`, ambos de clase `Model`.

## Seguridad y alcance

- Solo se modifican `roblox/`, `docs/equipo/TAREAS_KIMI_ROBLOX.md` y `docs/equipo/REGISTRO_TAREAS.md`; el juego web queda intacto.
- Las cookies, claves y tokens no se escriben en este proyecto ni en mensajes. Kelvin inicia sesión personalmente en Studio.
- El lugar debe pertenecer a la cuenta de Kelvin y al grupo **Amazona Verse**, y permanecer **privado**.
- Guardar un lugar privado no autoriza hacerlo público. La publicación, los precios y cualquier gasto necesitan aprobación expresa de Kelvin.
