# Arquitectura de ejecución

## Exhibición, salto y cámara

La exhibición usa `Bout.step` con dos canales de entrada. Tras una apertura preparada, dos instancias de la CPU resuelven el asalto. La rotación avanza 17 posiciones en el plantel y 13 en las sedes. El botón para jugar inicia un encuentro normal con la misma pareja, la misma plaza y medidores a cero. Se puede entrar con `?exhibicion` o `?exhibicion=correa-moreno-zocalo`.

La versión 3 de las reglas admite defensa aérea explícita y paso de puño aéreo a patada si conectó el golpe. El diario conserva las reglas 1 y 2. La presentación de las 23 definitivas regionales usa secuencias de inicio, contacto y recuperación sobre las hojas aportadas. El primer contacto se alinea con cada golpe simulado.

`Tour.paint` genera los escenarios 24 a 69 con figuras geométricas en capas, paleta local y movimiento. Utiliza la misma función en la miniatura del selector y en la partida. La cámara y la animación ambiental quedan fuera del estado de red. Los primeros 24 escenarios conservan sus texturas.

## Sedes, radio y copas

Los índices de las seis primeras sedes siguen siendo compatibles con las salas privadas. Arena define el catálogo, la correspondencia de pistas y los cambios de ronda de las 70 sedes. La radio y las voces son parte de la presentación. La música y la atenuación temporal quedan fuera de los datos de repetición. El archivo de voces incluye huellas de los 21 WAV y la forma de onda se genera con `tools/voice_clip.py`.

Torneo y Supervivencia guardan por separado el participante, la sede inicial, el índice del duelo, el nivel inicial y la modalidad de energía. Al reanudar se vuelve a construir el mismo orden de rivales. Abandonar un duelo permite volver al inicio de ese combate. Los tres cuartos y la semifinal ajenos al jugador se resuelven en la misma simulación con dos CPU y una semilla por cruce. El cuadro guarda los marcadores.

## Un paso de combate

1. [Godot](../src/platform/boot.gd) o [el navegador](../web/runtime.js) lee teclado, ejes, botones y contactos. Cada jugador produce una máscara de 15 bits. [Touch](../src/input/touch.gd) mantiene un propietario por dedo y conserva toques que empiezan y terminan entre dos lecturas.
2. [App](../src/app.gd) coordina pantallas, lecciones, pausa, CPU y entrenamiento. En combate ordinario guarda las entradas justo antes de avanzar la partida. La [CPU](../src/ai/cpu.gd) emplea una semilla explícita y las mismas órdenes públicas que el jugador.
3. [Commands](../src/input/commands.gd) detecta flancos, orientación, comandos, asistencia, doble pulsación y escape de agarre. [Bout](../src/combat/bout.gd) aplica estados, movimiento, separación, contactos, proyectiles, temporizador y fin de ronda. Las coordenadas y velocidades se expresan en cuartos de píxel. La física de nodos y el reloj del sistema quedan fuera del cálculo.
4. La simulación emite eventos. [Arena](../src/view/arena.gd) dibuja el escenario, los luchadores, los efectos y el marcador con retratos fijos. [Screens](../src/ui/screens.gd) compone menús, navegación y paneles. [Cues](../src/audio/cues.gd) traduce los eventos a una muestra y porcentajes de velocidad, nivel y posición estéreo que comparten el reproductor de Godot, Web Audio y el vídeo. Los adaptadores implementan las primitivas gráficas, las fuentes y la reproducción del audio.
5. [Training](../src/combat/training.gd) controla la frecuencia de avance del laboratorio y registra los contactos. Con el panel abierto conserva 120 instantáneas que incluyen CPU, entradas lógicas, efectos, cámara, indicadores y simulación. Al retroceder descarta los contactos físicos actuales y los cuadros posteriores. No guarda sonido, datos personales ni la propia lista dentro de cada instantánea. [Journal](../src/playback/journal.gd) codifica repeticiones por tramos de entradas y semilla. Comprueba versión, duración y resumen del desenlace. Solo se guardan las tres repeticiones más recientes, con límites de 36.000 pasos y 8.192 tramos.
6. [Drill](../src/combat/drill.gd) conserva el duelo pausado y prepara un estado nuevo para el ejemplo y el intento del jugador. Ambos pasan por el mismo simulador. La condición de éxito comprueba el evento, quién lo causó y la técnica concreta. Los antiaéreos requieren que la energía rival esté en el aire. La salida restaura el duelo. El progreso se registra con cinco bits por participante.

El reloj fijo de [project.godot](../project.godot) avanza a 60 Hz. El navegador acumula el tiempo entre cuadros con un límite de 125 ms y hasta ocho pasos por llamada. La pérdida de foco limpia contactos y órdenes, pausa una pelea y detiene la repetición. La animación ambiental y el reloj visual no causan daño ni cambian la semilla.

## Datos y preferencias

- [roster.json](../data/roster.json) es el catálogo editorial. [league.json](../data/league.json) define los 25 conjuntos jugables. [atlas.json](../data/atlas.json) delimita el encuadre de rostros y dibujos de energía. Tras un cambio de arte, ejecutar [el medidor](../tools/measure_atlas.cjs) y revisar los recortes antes de actualizar las coordenadas.
- [Preferences](../src/platform/preferences.gd) acepta los campos conocidos de la versión 1, valida rangos, distribuciones táctiles y registros de hasta 32 resultados. En Godot se escribe primero un archivo temporal junto a `user://preferences-v1.json`. El navegador guarda `politifighter.1` en almacenamiento local. No hay cuentas, telemetría de jugadores ni envíos de partidas al servidor.
- `App.fit` calcula la posición y la escala uniforme de la zona segura. El navegador mide los márgenes CSS y Godot consulta el rectángulo del sistema operativo. El área adicional se usa para extender la plaza bajo los bordes de la pantalla. La transformación inversa lleva los contactos a coordenadas lógicas.
- Las cajas de impacto y vulnerabilidad usan las medidas del luchador y el alcance del ataque. Cambiar el tamaño de un retrato, la calidad gráfica, el ancho de pantalla o un efecto no modifica las colisiones.

## Dos destinos de ejecución

La escena [boot.tscn](../scenes/boot.tscn) carga GDScript directamente. El destino web nativo de Godot también está en las exportaciones. La PWA de Pages usa el adaptador Canvas 2D y [portable.py](../tools/portable.py), que transforma durante la compilación un subconjunto explícito de GDScript en JavaScript. Las primitivas nuevas necesitan implementación y pruebas en los dos adaptadores. Las estructuras incompatibles con el traductor deben hacer fallar la compilación.

[build_web.py](../tools/build_web.py) genera el HTML autónomo, la PWA relativa y el manifiesto de comprobación. Con `PF_WEBP=1` se comprueban los píxeles al codificar y se publica una sola versión por imagen. El trabajador de servicio comprueba las descargas, reutiliza contenido conocido y ofrece la actualización desde el menú. El vídeo y la evidencia visual de CI quedan fuera del precargado.

La ruta `jugar/` ofrece el programa integrado en la página para salir de instalaciones que conservan código antiguo en la raíz. El trabajador de servicio intenta revalidar esa entrada por red. Si no recibe una respuesta válida, abre el HTML instalado con la base relativa del proyecto para reutilizar los scripts y las ilustraciones verificados. Los enlaces `?duelo=bucaram-mayo` y `?combate=milei-quito` eligen modo, luchador y plaza. Los enlaces antiguos siguen eligiendo los mismos lados.

El renderizador lee el punto de contacto de la postura activa desde `data/actors.json`. Esa información se genera desde las hojas de dibujo y solo interviene en la presentación. Los eventos de la simulación conservan sus coordenadas y las entradas de las repeticiones mantienen su formato.

## Límites de determinismo

Godot escribe `builds/logs/states.ndjson` cada segundo de simulación, en cada evento y al cambiar de fase. [La comparación](../tests/parity.cjs) vuelve a ejecutar cada duelo con el destino portátil. Coteja las dos órdenes, el estado de ambas CPU, temporizadores, entradas en espera, eventos, proyectiles y demás campos, además del resultado de los 16 cruces. [Rollback](../src/net/rollback.gd) conserva una copia del estado confirmado y predice como máximo ocho pasos. Solo repite dirección, agachado o guardia. Una orden remota corrige la vista desde la copia confirmada. Cada actualización entrega en orden los estados que acaban de quedar confirmados. Audio, impactos, registro y resultado consumen cada uno una sola vez. Si se agota la ventana se conserva la primera pulsación ofensiva con su dirección. El bit de valor 4 en las repeticiones indica que J2 eligió la asistencia opuesta a J1. Las grabaciones previas siguen siendo legibles.

## Texturas en móvil

[El módulo de texturas](../web/textures.js) se incorpora al adaptador web al compilar. En la portada se decodifican primero la plaza, dos hojas de ambiente, los dos atlas de luchador y el logotipo. La previa de un reto prescinde de este último. La selección se habilita al completar las ilustraciones y las dos plazas. Se congelan las entradas y el reloj hasta que estén disponibles todos los recursos de combate.

Para calidad baja se usa la mitad del ancho y alto de cada textura si la implementación de [createImageBitmap](https://developer.mozilla.org/en-US/docs/Web/API/Window/createImageBitmap) lo permite. El nivel medio conserva a tamaño completo las técnicas, los ataques definitivos y los dos fondos. Alto y ultra conservan todos los originales. Cada recorte aplica por separado las dos razones de escala, incluida la altura impar de los escenarios. Los cambios se procesan en serie. El adaptador [libera la superficie sustituida](https://developer.mozilla.org/en-US/docs/Web/API/ImageBitmap/close) después de obtener la nueva y conserva el original si el navegador no admite el ajuste. Los archivos en el servidor conservan su resolución.

## Sesiones compartidas

[Las salas privadas](ROOMS.md) vinculan dos dispositivos mediante un enlace de un uso. El servicio HTTPS incorpora a J2 y entrega una ventana numerada de órdenes. Si ambos navegadores negocian WebRTC, un canal de datos acelera la entrega. Ambos transportes comparten secuencia. La sesión GDScript conserva las reglas, verifica los comandos y comprueba los resultados. El historial se reproduce sin red.

## Agarres

La dirección relativa se guarda al detectar el acorde. El agarre normal y el inverso tienen cuatro pasos de preparación, dos activos y 22 de recuperación. Los perfiles de fuerza horizontal y elevación de cada kit intervienen después de un acierto. La inversión guarda los dos extremos legales y recorre una curva cúbica simétrica con coordenadas enteras durante 16 pasos, con pausa durante la congelación del impacto. Se restablece la separación al terminar el cruce. Un escape o una interrupción no dejan una ruta activa.

El formato de repetición 2 identifica esta revisión de las reglas. [El reproductor](../src/playback/journal.gd) acepta también el formato 1 y restaura su trayectoria anterior. El progreso de ensayos usa ocho bits por luchador. Los primeros cinco corresponden a los cuatro especiales y al ataque definitivo. Los siguientes corresponden a agarre, inversión y escape.

## Mezcla y sonido de las plazas

Las voces de reproducción comparten cinco posiciones entre −50 % y +50 % del campo estéreo. El contacto se ubica con respecto a la cámara. El arranque y el primer paso activo de una técnica producen señales distintas. La escena sigue el mismo reloj que las fotos, las aves y el repartidor. La pausa del impacto corta el avance de ese reloj. Se puede bajar el ambiente por separado y desactivar el movimiento decorativo.

Godot mantiene doce reproductores y cuatro buses con [AudioEffectPanner](https://docs.godotengine.org/en/4.4/classes/class_audioeffectpanner.html) alrededor del canal central. Web Audio reutiliza cinco rutas con [createStereoPanner](https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/createStereoPanner) o entrega directamente a la salida cuando falta esa función. El empaquetador convierte las muestras sin signo de ocho bits a PCM16 y conserva los dieciséis bits de los archivos nuevos. La herramienta de vídeo mezcla a 44.100 Hz con dos canales. El volumen, la calidad, los panoramas y la caché de audio se excluyen del estado replicado.

## Historia

[Campaign](../src/modes/campaign.gd) selecciona rival, plaza, texto y poder opcional. Una biografía y una etapa identifican cada ruta. El luchador se guarda en `hero` por separado. La técnica requerida para el sello y la pose proceden del luchador elegido. El índice de etapa mantiene el progreso de las partidas anteriores. Se guardan el número de capítulos ganados en orden y tres bits de sellos por ruta. Solo se sella una victoria en la que el especial del primer jugador alcanzó la fase activa. La repetición se ejecuta sin volver a acreditar progreso. Los adaptadores abren la hoja de portadas al entrar en la biblioteca y la liberan al salir. Si no se puede decodificar, el libro conserva el retrato y las decisiones.

Cada biografía tiene dos rutas. Los ocho recorridos iniciales conservan las posiciones 0 a 7. La primera etapa de los personajes 4 a 24 conserva los índices 8 a 28. Sus segundas etapas ocupan los índices 29 a 49. Se validan los límites antes de resolver el índice. Al abrir un guardado de 8 o 29 filas se completan las 50 posiciones con filas independientes de ceros.

El enlace `?historia=mujica-2` abre la etapa solicitada en el último capítulo alcanzado. Durante la previa, `Cast.demonstrate` recorre los fotogramas de combate con el inicio, actividad y recuperación del poder elegido. La ráfaga solo aparece en la ventana activa. La vista carga el cuerpo y el efecto del jugador, conserva el nombre del protagonista si es otro y respeta el movimiento reducido. La demostración no genera entradas, eventos de combate ni sellos.

Las cinco parejas de Arcade son simétricas. El encuentro inicial de cada uno de los diez personajes asociados lo decide `Campaign.opponent`. El objetivo observa los eventos publicados por Bout del lado izquierdo. Los contadores se reinician al comenzar y nunca participan en el cálculo de daño, la repetición o la red.

## Dibujo de luchadores

[Actors](../src/view/actors.gd) traduce el estado de cada luchador y la fase de cada acción a una pose. Bucaram y Milei tienen 90 dibujos cada uno. Los pies y el alcance de los ataques se anclan a la simulación. El [empaquetador](../tools/pack_fighters.cjs) separa los dibujos por componentes conexas y escribe [las coordenadas](../data/actors.json). Arena añade los primeros planos de cuatro fotogramas al iniciar un súper propio si se permite el movimiento completo. El modo reducido conserva el coste y los tiempos. Las colisiones se calculan sin consultar los píxeles.

Los otros 23 usan una hoja PNG por personaje en `assets/fighters/<roster_id>/combate.png`. Las 20 celdas de 416 × 336 se ordenan en cuatro columnas y cinco filas. Comparten el apoyo (178, 296) en coordenadas de origen. [El medidor](../tools/measure_motion.cjs) escribe en [motions.json](../data/motions.json) el extremo de cada pose y el dibujo activo de cada especial. Al conectar un golpe normal, el dibujo avanza hasta el alcance calculado por Bout. El lado opuesto refleja el apoyo y el punto de contacto. El reloj de simulación controla la preparación, el contacto, la recuperación, el agarre y el final de ronda. En Moreno, las celdas de pierna y salto representan movimientos de la silla.

`pick` identifica la técnica y los parámetros de combate de cada lado. `players` registra la elección visual para los poderes invitados. La previa, las repeticiones y el marcador comparten la resolución de `Actors.cast`. Cambiar quién muestra la técnica no altera la simulación ni su semilla.

## Audio de archivo

[La grabación de Bucaram](../references/voice.json) se oye al confirmar el comienzo de la definitiva. El efecto se activa 24 pasos después. La voz conserva la velocidad y un nivel independiente de los otros efectos. Los ensayos se abren con una acción de usuario cuando un enlace directo incluye la voz. Web Audio necesita esa interacción antes de reproducir. Se descartan las voces de las predicciones que no se han confirmado en red.

El [manifiesto de voces](../references/voice.json) registra quién habla, el intervalo, el responsable de la grabación y las condiciones de cada corte. `python3 tools/voice_clip.py --folder DIRECTORIO --id milei` toma el archivo indicado por la ficha y regenera el WAV junto con el [índice de picos](../data/recordings.json). La opción `--ffmpeg` permite indicar el ejecutable. Si se omite el directorio, solo se comprueba la integridad. Galería y Créditos comparten el mismo reproductor. Cada registro dispone de acceso al ensayo. La voz se escucha a velocidad normal y el volumen se atenúa para las otras capas del ataque, con independencia de los parámetros de simulación.

## Ampliación sudamericana

Cada entrada mantiene su `roster_id` original. Los primeros cuatro índices conservan el orden de la versión anterior. El resto agrupa 21 participantes con su propia movilidad, decisiones de CPU, efectos, sonidos y ajustes de contacto. Los golpes sucesivos consumen partes del daño del movimiento. Los campos de agarre, alcance y contragolpe los lee la simulación a 60 Hz. La configuración y las repeticiones se revalidan con la longitud real de la plantilla.

Ambos motores consultan `Screens.extra_art` antes de dibujar. El selector añade seis láminas de retratos y solicita la hoja de movimientos del luchador resaltado. En web la carga deja libre la selección y libera hojas que ya no están a la vista. En combate se liberan las figuras de la selección y se conservan las caras del marcador, los dos atlas de los luchadores y las descargas de los dos puestos. Compartir una lámina no duplica memoria. El navegador bloquea el avance mientras llega un recurso necesario y restablece la entrada al atravesar ese límite. Las láminas originales quedan intactas. Los recortes de rostro y cuerpo se guardan en coordenadas de origen y se adaptan proporcionalmente al destino.

El [archivo de investigación](../tools/portraits.py) prepara dos ediciones a partir del mismo inventario. La pública contiene los enlaces y usa las ilustraciones del juego. Se comprueba en el manifiesto de Pages. La local usa los binarios de consulta verificados por su huella. Su ZIP se crea fuera de `builds/web` y no entra en la PWA ni en Godot.

## Dos formas de presentar el combate

`presidents` se conserva en historial, repetición y práctica. Las repeticiones antiguas siguen leyendo `players` y el crédito del poder prestado. El combate animado es la presentación inicial en las 625 parejas. El campo `energy` conserva la elección en cada repetición. Si falta en una grabación antigua de presidentes se recupera la presentación que correspondía a esa pareja. En el duelo de energía, `Arena.delegates` mantiene los apoyos en sus puestos y utiliza los fotogramas de ataque, salto, guardia, impacto, caída y victoria de cada luchador. `Arena.field` presenta la energía que mueve cada jugador. Su núcleo, altura y borde de guardia se derivan de la misma posición y cajas que consulta `Bout`. Los tiempos, daños y comandos permanecen compartidos. Las salas transmiten los mismos índices. Cada prueba a ciegas de cuerpo reúne a la figura de la galería y su rival. La vista solicita una hoja a la vez. Los ensayos aíslan al personaje y restauran la modalidad anterior al volver.

### Lanzamiento y último golpe

`B.motion_tick` indica cuándo avanza la presentación. Al perder la última vida se guardan el ataque, el instante de contacto y la orientación antes de cancelar las acciones. El cierre mantiene los 116 ticks anteriores para reproducir las mismas entradas. Durante los primeros 54 ticks se mantiene la congelación del contacto y luego solo se aplica gravedad a un tick de cada tres. Las voces continúan en tiempo real. El movimiento reducido evita los rayos, la elevación suplementaria del agarre y el rebote del anuncio.

Los gestos 81 a 89 se comparten entre agarre normal, cambio de lado y K.O. El reloj del lanzador guía ambos cuerpos. Las curvas de movimiento complementan las poses dibujadas solo mientras el rival es inmune. La posición de los pies vuelve a coincidir con el suelo al caer. La estela se disipa detrás de los jugadores durante 28 ticks en los especiales y 50 en los definitivos después de la ventana activa y cuatro ticks de transición. No puede dañar ni bloquear.

## Frases consecutivas

`Cues.queue_quote` usa el mismo reloj para la grabación y su cita. Cada elemento conserva el personaje, la posición estéreo del lanzamiento, la duración del corte y la espera restante. Una edad negativa reserva el turno siguiente. Los impactos conservan los tiempos de combate. La segunda voz espera hasta tres fotogramas después del final de la primera.

El reloj avanza una vez por actualización de presentación incluso cuando se consumen varios cuadros de red o de repetición. En entrenamiento sigue los pasos del laboratorio. La cola pertenece a los efectos visuales guardados para poder retroceder. Los comandos y la simulación de daño son independientes del sonido.

## Idioma de cada jugador

El catálogo de `ui/words.gd` se carga antes de `view/arena.gd` en el destino web. El tutorial adapta sus indicaciones al idioma, al perfil táctil y a las teclas asignadas. Las voces y las citas conservan el idioma de la fuente. En Historia se traducen los botones y los objetivos. Las crónicas se conservan en español.

La sala consulta ese mismo catálogo al abrirse y al cambiar de estado. Cada extremo compone sus avisos y la identificación del puesto en su idioma local. Las reglas, el enlace y los paquetes que sincronizan la simulación siguen siendo independientes del idioma.

## Menú, escenarios y música

Los seis modos reutilizan la cuadrícula de 25 y los mismos puntos de entrada táctil. La sala muestra el retrato recortado del atlas del jugador y su técnica definitiva. Solo **Prestar poderes** sustituye el repertorio. Los índices 0 y 1 de las arenas se mantienen para las repeticiones. Los índices 2 a 5 corresponden a Guayaquil, Obelisco, Lima y Brasilia. El selector necesita las cuatro texturas adicionales. El combate libera las que deja de usar.

`App.track` selecciona la música de la sede y la ronda confirmada. El repertorio de 97 pistas incluye portada, menú, vals y celebración. `App.score_gain` atenúa la música en pausa, durante las citas y al cerrar el asalto. Los archivos entran en la caché y el HTML local.

`App.cinema_rate` espacia los pasos de presentación del golpe final sin cambiar el registro de comandos. Las salas privadas conservan el reloj de red. La lente de K.O. actúa sobre el mundo, y el marcador y los controles permanecen anclados. La carga de cada poder sigue el ancla corporal, la descarga usa el alcance real y las estelas se desactivan con movimiento reducido.

El acceso **Ver K.O.** conserva hasta cinco estados de la ronda actual en memoria, separados por 45 pasos de simulación. En sala solo usa estados confirmados. Al pulsar el botón se recupera el estado más antiguo del tramo, se coloca el cursor en el registro de entradas y se reproduce el desenlace real. La verificación del marcador, las opciones de velocidad y el movimiento reducido funcionan igual que en la pelea completa. Los estados se liberan al cambiar de partida y quedan fuera del guardado.
