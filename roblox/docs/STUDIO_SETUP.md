# R1 y expansión social en Roblox Studio

Esta guía se ejecuta en la PC Windows, con la sesión de Roblox de Kelvin. No pegues cookies, claves ni tokens en archivos, comandos o mensajes.

## 1. Sincronizar el código

1. Haz `git pull --rebase` en la raíz del repositorio y comprueba que están los GLB originales.
2. Abre Studio en un lugar vacío destinado a R1. No uses ningún archivo del juego web.
3. En una terminal:

   ```powershell
   cd roblox
   rokit install
   rojo serve
   ```

4. Instala el plugin compatible con Rojo 7.7 (`rojo plugin install`) si aún no está, abre **Plugins → Rojo** en Studio y pulsa **Connect**.
5. Comprueba en el árbol de Studio:
   - `ReplicatedStorage.Shared`
   - `ReplicatedStorage.Assets`
   - `ServerScriptService.Server`
   - `StarterPlayer.StarterPlayerScripts.Client`

Al iniciar el servidor se crea únicamente `Workspace.AmazonaVerseR1`; no se borran otros objetos del lugar.

## 2. Convertir los modelos originales

Desde la **raíz del repo**, con Blender 4.x en `PATH`:

```powershell
blender --background --python roblox/tools/convert_models.py
```

Orígenes, sin cambios de malla ni de piel:

- Vittata: `assets/models/vittata.glb`.
- Tuerca: `assets/models/personajes/tuerca.glb`.

Salidas generadas e ignoradas por git:

- `roblox/assets/imports/Vittata.fbx`
- `roblox/assets/imports/Tuerca.fbx`
- `roblox/assets/imports/Vittata_textures/00_cuerpo_Base_color_mejorada.jpg`: piel original, sin recomprimir.

El script reimporta cada FBX en una escena limpia y falla si cambian los vértices de superficie, polígonos o armaduras, si desaparecen todas las animaciones o si no puede leer la piel. También sustituye rutas absolutas por rutas relativas portables. Mantén `Vittata.fbx` y la carpeta `Vittata_textures/` juntos al copiarlos a Windows.

El script no retocha los GLB, no inventa personajes y no añade huesos. Vittata conserva su rig de 60 huesos y sus cinco acciones; Tuerca no trae armadura y se conserva como modelo rígido animado por nodos. Si algún archivo falta o el rig necesita revisión, detén la importación y resuélvelo sobre una copia de trabajo; nunca reemplaces a Vittata por otro modelo.

## 3. Importar en Studio

Para cada FBX:

1. Abre el **Importador 3D** de Studio y selecciona el archivo.
2. Revisa la vista previa, la escala, las texturas y el rig detectado. Aplica la actualización de articulaciones que ofrezca Studio cuando corresponda al rig importado.
3. Importa como modelo con sus texturas. Si el importador crea varias piezas raíz, agrúpalas bajo un único `Model`, sin cambiar su forma.
4. Coloca el modelo bajo `ReplicatedStorage.Assets` y nombra la raíz exactamente:
   - `Vittata`
   - `Tuerca`
5. No los dejes dentro de `Workspace`; el servidor los clona donde corresponde. No vuelvas a sincronizar un árbol que sustituya `Assets`: su configuración conserva estas instancias manuales.

El código ajusta solamente la escala general de instancia para Roblox (3,6 studs de alto en Vittata y 3,2 en Tuerca), sin editar su geometría o textura. El avatar predeterminado se oculta cuando Vittata se aplica correctamente.

**Diagnóstico:** si falta un modelo, la salida muestra un aviso. Tuerca tendrá el rótulo «Modelo pendiente de importar» y el avatar de Vittata no se sustituirá por uno inventado. Ese estado sirve para diagnosticar, pero no cumple R1.

## 4. Prueba multijugador obligatoria

En Studio usa **Test → Clients and Servers**. Repite con 2, 3 y 4 jugadores; añade una prueba con 5 para confirmar el rechazo del quinto inscrito.

### Controles

- **WASD / stick:** caminar o dirigir el vuelo respecto a la cámara.
- **F / botón Volar:** activar o detener el vuelo.
- **Espacio / Subir:** ascender mientras vuelas.
- **Ctrl / Bajar:** descender.
- **Shift / Impulso:** acelerar; no es una ventaja de pago.
- **X / Posarse:** buscar suelo cercano y aterrizar.

### Lista de comprobación

- [ ] Los cuatro modelos de jugador visibles son la Vittata original, sin cambios de piel o geometría.
- [ ] Cada jugador camina, despega, sube, baja, acelera y se posa sin atravesar el suelo.
- [ ] Un jugador solo no inicia la carrera; el segundo abre la cuenta atrás de la sala.
- [ ] Se admiten 2, 3 y 4 inscritos; el quinto recibe «carrera llena».
- [ ] No se puede entrar durante Countdown/Racing ni salir de la lista durante la carrera.
- [ ] Al comenzar, todos aparecen en la salida y el vuelo se activa.
- [ ] Solo cuenta el siguiente banderín; saltarse uno no avanza el marcador.
- [ ] Después del cuarto banderín, la guía señala el regreso a la meta.
- [ ] Los puestos y tiempos se asignan una sola vez y aparecen en resultados.
- [ ] Al terminar el tiempo o los participantes, todos regresan a Villa Raíz y la sala se reinicia.
- [ ] La salida de un jugador no bloquea la siguiente carrera.
- [ ] El ProximityPrompt de Tuerca muestra sus dos diálogos originales en ES/EN y permite inscribirse.
- [ ] Los botones táctiles funcionan en emulación móvil y no tapan el diálogo o la carrera.
- [ ] La consola no muestra errores de scripts ni avisos de modelos ausentes.

La carrera no otorga monedas, premios aleatorios ni ventajas. El temporizador es de juego, nunca una presión de compra.

### Encargo de Tuerca, reparación y nidos

- [ ] Al hablar con Tuerca, el segundo ProximityPrompt permite aceptar el encargo; el botón del HUD exige estar cerca.
- [ ] Las tres piezas aparecen en la isla y solo se pueden recuperar dentro de su alcance.
- [ ] Una pieza recuperada desaparece para todos y no vuelve a contarse.
- [ ] Tras reunir las tres, el HUD pide volver con Tuerca; la reparación no se completa a distancia.
- [ ] Al reparar, desaparecen las flores secas, aparecen agua y flores de colores y las aspas giran.
- [ ] Cada jugador tiene un nido con su nombre y puede cambiar Hojas, Sol y Río después del encargo.
- [ ] El cambio se ve en el nido correcto, no modifica a Vittata y no ofrece ninguna compra.
- [ ] Un jugador que entra después de la reparación recibe el estado completado y también puede personalizar su nido.

### Bandada de las nubes

Repite con 2, 3 y 4 clientes y prueba una quinta inscripción.

- [ ] Un jugador solo no inicia; el segundo abre la sala y el quinto recibe «bandada llena».
- [ ] Al comenzar, todos aparecen en la salida de bandada con vuelo activo.
- [ ] La nube compartida no avanza hasta que todas las integrantes la atraviesan volando.
- [ ] Una integrante no puede marcar nubes futuras ni completar la actividad por todo el equipo.
- [ ] Al terminar las cuatro nubes, todas regresan y desbloquean el color Bandada en sus propios nidos.
- [ ] Si alguien sale y quedan dos o tres, la actividad continúa y reevalúa la nube actual.
- [ ] Si queda una sola integrante, la bandada se cancela, regresa a la isla y permite reintentar.
- [ ] Al agotarse el tiempo no se desbloquea el color y la actividad se reinicia.
- [ ] Quien esté inscrito en la carrera no puede entrar a la bandada, y viceversa.
- [ ] Los botones de encargo, nido y bandada funcionan con ratón y emulación táctil sin tapar los controles de vuelo.

El encargo, el estilo del nido y el desbloqueo de Bandada son **solo de la sesión**. En un servidor nuevo deben poder completarse otra vez; no hay DataStore, monedas, compras ni premios aleatorios.

## 5. Capturas para Kelvin

Captura como mínimo:

1. Vista general de Villa Raíz con sus edificios y árboles procedurales propios.
2. Vittata caminando y volando, con la piel original reconocible.
3. Tuerca hablando.
4. Una carrera con 2–4 clientes visible, incluyendo banderines y resultados.
5. El riego antes y después de la reparación, con las flores y las aspas visibles.
6. Un nido personalizado y una bandada con la espera de todas las integrantes en una nube.

Puedes entregar capturas PNG o un video corto. No uses imágenes de otro proyecto como si fueran esta prueba. Guarda las evidencias finales en `roblox/docs/capturas/` si se decide incluirlas en el repo; no incluyas datos de cuentas, cookies o identificadores privados en las imágenes.

## 6. Guardar el lugar privado

1. Kelvin inicia sesión personalmente en Studio.
2. Guarda el lugar en la cuenta de Kelvin, seleccionando como propietario el grupo **Amazona Verse**. Si el grupo o el lugar aún no existen, Kelvin los crea desde su propia cuenta.
3. En la configuración del lugar, deja los permisos en **Private / Privado**. Invita solo a las cuentas autorizadas para probar.
4. Verifica desde el Creator Hub que el propietario y la privacidad sean correctos.
5. No pulses la opción para hacerlo público y no configures precios. Ambos pasos requieren una decisión posterior de Kelvin.

## 7. Criterio para cerrar R1

Solo puede marcarse R1 cuando se hayan importado ambos modelos originales, superado la lista multijugador, entregado capturas/video y confirmado el lugar privado en la cuenta/grupo correctos. Las pruebas de Lune y el build de Rojo, por sí solos, no cierran la fase.

La expansión social tampoco se considera validada en Studio hasta superar sus propias listas con 2, 3 y 4 clientes, el rechazo del quinto, las desconexiones y las capturas correspondientes. Esto no abre R2, R3 ni la publicación.
