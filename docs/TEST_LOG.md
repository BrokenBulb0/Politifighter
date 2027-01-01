# Registro de pruebas

## 1 de enero de 2027 · Definitivas consecutivas y recorrido completo

- En la segunda etapa de Mujica, dos definitivas se activaron con diez fotogramas de diferencia. La captura posterior registró sus dos voces separadas por 109 fotogramas. La primera grabación dura algo menos de 106. Se comprobaron las 441 parejas ordenadas de voces, incluidos los espejos, la duración de cada WAV, el orden, el panorama estéreo y los subtítulos con las voces en silencio.
- La prueba de retroceso detectó que el cero negativo del panorama en JavaScript cambiaba al guardar por JSON. El canal central se guarda con cero normalizado.
- Tras compilar la versión web, `node tools/campaign.cjs` recorrió los 150 capítulos y obtuvo los 150 sellos en cada dificultad. El jugador automático usa entradas de combate y vuelve a abrir el progreso entre capítulos. La prueba acepta uno o varios niveles, por ejemplo `node tools/campaign.cjs 0 1`.

| Dificultad | Combates incluidos los reintentos | Pasos de simulación | Finales completos |
|---|---:|---:|---:|
| Suave | 151 | 268 218 | 50 |
| Media | 177 | 415 129 | 50 |
| Intensa | 576 | 1 468 102 | 50 |

El jugador automático busca el sello incluso si el movimiento es arriesgado. En Intensa necesitó 120 intentos en el segundo capítulo de la primera etapa de Milei contra Boric. Las cifras describen la progresión del jugador automático. La dificultad para personas requiere pruebas con jugadores.

## 1 de enero de 2027 · Cinco idiomas

- Las siete lecciones se comprobaron en español, inglés, portugués, francés y neerlandés con botones casuales, clásicos y una tecla reasignada.
- Se probaron cuatro salas de dos participantes en el servidor local de pruebas. J1 usa uno de los idiomas adicionales y J2 usa español. Se comprobó el aviso de privacidad, la invitación, el rechazo al tercer participante, el nombre de cada puesto, la confirmación y la pausa.
- La prueba de carga detectó que el marcador accedía al catálogo de traducciones antes de su inicialización. Tras ordenar los módulos, pasaron 151 pruebas web y Godot terminó sin fallos. Los resultados coincidieron en 10 695 puntos de control a lo largo de 136 024 pasos.

## 1 de enero de 2027 · Campañas y técnicas

- Se recorrieron las dos etapas de cada biografía y se comprobó la restauración de guardados de 8, 29 y 50 filas. Se revisaron los límites de los textos y las tres victorias con sello por recorrido.
- Los 125 poderes muestran los fotogramas del luchador seleccionado en una biografía distinta. Se comprueban inicio y fin del efecto, movimiento reducido y ausencia de premios por ver la demostración.
- Se comprobó la apertura directa de la primera etapa de Bucaram y la segunda de Mujica, incluida la carga de los cuerpos y su movimiento. Se revisaron seis vistas del juego con diferentes parejas de luchador y protagonista.

## 1 de enero de 2027 · Movimiento, combate y nuevas sedes

- La prueba de exhibición recorre las 25 aperturas, comprueba que la técnica conecta, mide la variedad de fotogramas y verifica qué voz corresponde a cada ataque. En el primer pase del video, los botones tapaban las dos líneas de subtítulos. Tras moverlos se comprueba el espacio disponible con los perfiles casual y clásico, en ambas orientaciones de los controles.
- `node tools/balance.cjs 8 3100` simuló 14 400 partidas entre las 600 parejas sin espejo en ambos órdenes y tres dificultades. De 35 775 asaltos, 29 fueron empates y ninguno llegó al límite de tiempo. El intervalo de victorias por personaje fue de 40,8 % a 58,0 %. La muestra corresponde a CPU contra CPU.
- Se decodificaron las 97 pistas y los 21 WAV de voz. Duración de los bucles entre 11,62 y 31,16 segundos. Pausa continua más larga de 350 ms por debajo de −60 dBFS en ventanas de 50 ms. Se comprobó la huella de cada voz con el inventario.

- Godot local 4.8 y destino web. Los 62 cruces coinciden en 10 695 puntos de control a lo largo de 136 024 pasos. Se mantienen los formatos de repetición 1 y 2.
- Pruebas de defensa y bloqueo preciso en el aire, encadenamiento al impactar, fallo a distancia y bloqueo sin continuación. Exhibición con pausa, rotación y paso al control de J1.
- Verificación de los 70 índices de escenario en las salas locales, las 97 pistas, las dos sedes por país, la última página incompleta, los límites de las miniaturas y el movimiento reducido.
- Se revisaron las entradas y los empalmes de las 46 pistas nuevas. Se ajustaron tres finales con silencio. Duraciones superiores a diez segundos y comprobación de las muestras decodificadas.
- Registro de seis combates en la versión de movimiento, 900 fotogramas en 30 segundos con sonido de los eventos del motor. Sigue pendiente la prueba en dispositivos físicos.

## 31 de diciembre de 2026 · Copas y música regional

- Se validaron 21 grabaciones, sus huellas, duraciones y formas de onda. El pasaje de Lula se cotejó con la transcripción y los niveles del audio oficial. Se escucharon los 21 cortes seguidos y se volvieron a probar las salidas de Morales, Bolsonaro, Uribe y García tras recortar la sílaba siguiente o el ruido final. Sigue pendiente la escucha en teléfonos físicos.
- Las 135 pruebas de Node pasaron. Se probó el guardado del idioma de navegación y la conservación de la cita de Bucaram en los cinco idiomas. Se comprobaron las 24 grabaciones de apertura distintas y los volúmenes de canales independientes. Incluyen las 24 sedes por página, el país de cada pista, la radio, el silencio, navegación con teclado y reanudación de las dos competiciones. Las pruebas de progresión fuerzan el resultado de los duelos.
- Godot 4.8 en modo sin pantalla pasó las pruebas nativas y la comparación con el destino web de 62 cruces, 10 621 puntos de control y 135 443 pasos. Se verificaron el catálogo, las 21 ilustraciones estáticas y los 112 cuadros de efectos.
- En 18 000 duelos CPU contra CPU, el intervalo de victorias por luchador fue de 40,9 a 57,5 % frente al 17,5 a 78,1 % anterior. Se usaron ambas orientaciones, tres niveles y diez semillas, sin duelos espejo. Es una medición de los agentes automáticos.
- [La ejecución de GitHub Actions de la primera entrega](https://github.com/BrokenBulb0/Politifighter/actions/runs/53069297829) validó Chromium, WebKit, Godot y el emulador de Android 14. GitHub Pages verificó la revisión 591faab y sus recursos. Las pruebas de la ampliación musical y de idioma se reportan en la ejecución del commit correspondiente. Sigue pendiente la validación en teléfonos reales y la prueba de salas con dos redes externas.

## 26 de diciembre de 2026 · núcleo inicial

- `python3 tools/check_roster.py` comprobó 35 códigos, 71 IDs y tres fichas de Ecuador. La comprobación es estructural.
- Primera ejecución de `node --test tests/combat.cjs` sobre los dos autómatas iniciales. Nueve de once pruebas correctas. En el salto, la separación volvía a 208 cuartos de píxel sin cambiar de lado. En la esquina, el retroceso de un bloqueo preciso empujaba hasta 2922, fuera del límite de 2920.
- Se ajustaron el desplazamiento aéreo y el límite tras el bloqueo. Las once pruebas pasaron en la segunda ejecución, incluidos doce duelos entre CPU. Ejecución portátil en Node, sin certificar todavía el motor nativo.

## Interfaz y empaquetado local

- `python3 tools/feedback.py` creó 15 señales PCM mono de 22.050 Hz. Las dos pistas pedidas a Sound no se han podido transferir al proyecto.
- `python3 tools/build_web.py` generó el HTML autocontenido y el directorio relativo con manifiesto y caché. `node --test tests/application.cjs` pasó seis pruebas, incluidas las siete lecciones con los cuatro estilos y tres perfiles.
- `tools/render.swift` ejecutó la presentación portátil en JavaScriptCore y dibujó sus operaciones en CoreGraphics. Se corrigieron la superposición de la marca con los luchadores, la unión del fondo en formato ancho y el encabezado del súper. Estas imágenes no acreditan el navegador ni la exportación de Godot.
- `bash tools/macos.sh` produjo un binario x86_64 y arm64. La comprobación en el Mac Intel ejecutó 2747 pasos y registró 1–2. Pasaron `codesign --verify --deep --strict` y `unzip -t`. Firma ad hoc, sin notarización. Pendiente prueba con ventana.

## Entradas, iOS y CI

- Las dos pruebas del adaptador con DOM simulado cubren teclado, gamepad, controles táctiles, persistencia y reanudación. La primera ejecución reveló que un toque al recuperar el foco podía preceder al render de la pausa. Se hizo inmediato y pasaron los tamaños 568×320, 667×375, 844×390, 932×430, 1024×768 y 1920×1080.
- `node --test tests/*.test.cjs tests/combat.cjs tests/application.cjs` pasó 19 de 19. No equivale a una prueba física ni de un navegador completo.
- `bash tools/ios.sh` validó dos ZIP con SDK 16.2 y destino 15.0. Simulador x86_64/arm64 y binario arm64 para dispositivo sin firma de distribución. El servicio CoreSimulator rechazó la conexión. No se abrió la aplicación en el simulador.
- `tests/browser.cjs` se interrumpió en `listen EPERM 127.0.0.1` en este entorno. Chromium no inició y Firefox no produjo PNG. Se incluye ejecución en CI con Chromium y WebKit. Los trabajos de Actions, Godot y Pages requieren un repositorio habilitado y no tienen resultados remotos todavía.

## Segunda pasada de animación

- Se midieron sin modificar los PNG las 128 poses de los cuatro autómatas y las 16 poses ambientales. El render de la cámara ancha y los cuatro ataques definitivos se completó tras integrar las nuevas hojas. Revisión visual de Quito, Buenos Aires y los cuatro definitivos. El haz de Fanfarria todavía muestra un inicio demasiado recto y falta un remate más visible al suspender al rival.
- Se corrigió el resto entre decimales en el dibujado para mantener operadores enteros de GDScript. 19 de 19 pruebas portátiles pasaron otra vez, sin ejecución de Godot.

## Ejecución nativa y primeras exportaciones

- Se pudieron descargar el editor oficial 4.4.1 estable y sus plantillas. Se verificó SHA-512 de ambos archivos. La verificación de confianza de la firma de la aplicación del editor no pudo completarse en el entorno restringido de macOS. El motor indicó la versión 4.4.1.stable.official.49a5bc7b6.
- La primera importación encontró un error de tipo en los argumentos de las acciones. Se permitió Variant explícitamente. La segunda ejecución nativa terminó con cero fallos. Coincidieron duración, resultado, marcador y vida de 16 emparejamientos entre el motor y la versión web. También arrancó la escena con `--headless --quit-after 100`.
- La sesión sin ventana informa de que no accede a los certificados del sistema. El validador conserva ese diagnóstico concreto como advertencia y falla ante los demás errores del motor.
- Se generaron paquetes de Windows x86_64, Linux x86_64 y Web de un hilo. El primer intento universal macOS pidió activar ETC2/ASTC, se habilitó y se exportó el ZIP. Falta validar el render gráfico en las plataformas físicas.
- Android APK con Java 17, plataforma y herramientas 34. La firma de depuración pasó apksigner v1, v2 y v3. El manifiesto incluye vibración y las arquitecturas arm64-v8a y armeabi-v7a. No hay dispositivo accesible por ADB.

## Primer despliegue y cambio de presentación

- La ejecución 51956831834 encontró seis diferencias de contenedor WAV entre versiones de Python. Todas las duraciones divergentes correspondían a cantidades impares de muestras de 8 bits. Se cambió la comparación por la verificación de todo el PCM, canales, frecuencia y longitud. Los 15 archivos pasaron localmente.
- Se retiraron los autómatas y se revisaron la pantalla inicial, la selección con cuatro retratos y el duelo de Ecuador en el render portátil. Se validaron 21 pruebas, captura aérea con descarga y agarre desfasado incluidos. Se repitió la comparación nativa de las 16 partidas con éxito.
- La aplicación universal exportada por Godot pasó la comprobación de firma local. Al lanzarla sin ventana la sesión restringida de macOS abortó en el registro del proceso de AppKit. Sí se ejecutaron el editor de Godot en modo headless y las reglas compartidas dentro de JavaScriptCore.

- El segundo trabajo web, 51958190705, superó compilación y PCM. La instalación de Playwright 1.56.1 falló porque `ubuntu-latest` proporcionó Ubuntu 26.04. Se fijó Ubuntu 24.04. El adaptador web conserva las entradas al soltar teclas modificadoras y respeta dispositivos sin permiso de Gamepad API.

## Publicación y verificación adicional

- [Ejecución 51958297515](https://github.com/BrokenBulb0/Politifighter/actions/runs/51958297515) del commit `9a4f197`. El trabajo web verificó los 15 PCM, 21 pruebas y Chromium y WebKit en 844×390, 667×375 y 1280×720. El trabajo de Godot terminó correctamente. Pages desplegó el juego y se contrastaron index, bundle y manifiesto públicos con la compilación local. El trabajo de Apple seguía en cola al preparar el siguiente cambio.
- El primer AAB por Gradle falló por DNS al descargar Gradle 8.2. Con las herramientas de Android 34 y bundletool 1.18.3 se generó y validó un AAB de pruebas sin firmar. Se reconstruyó un APK universal a partir de ese AAB y se verificó su firma de depuración v1, v2 y v3, el ID y las dos arquitecturas. El paquete no se ha instalado en hardware.
- En `node tools/balance.cjs 96 9` la primera calibración de 3456 duelos ganó un 61,5 % de veces el estilo de presión y un 39,6 % el psíquico. Tras ajustar inicios y recuperaciones, el intervalo fue de 48,6 % a 51,9 %. En una serie independiente de 3456 duelos con `96 500`, se registraron 893 victorias de Bucaram, 866 de Milei, 894 de Correa y 803 de Moreno en 1728 duelos de cada uno. Ningún duelo agotó el reloj. Esto mide el comportamiento de la CPU.
- Se ampliaron a 24 las pruebas del destino portátil, con 120 combinaciones de controles de poderes para diestros y zurdos, deshacer colocaciones inválidas o interrumpidas y conservación de cada distribución. En Godot se probaron menús, dibujo mediante un adaptador de verificación, selección, práctica, pausa, guardado de ajustes en memoria y siete lecciones con cada político. El registro nativo dio cero fallos y la paridad de 16 combates volvió a pasar.

## Galería y poderes

- [Ejecución 51959481494](https://github.com/BrokenBulb0/Politifighter/actions/runs/51959481494) de `624dcb7`. Terminaron correctamente el trabajo web, la ejecución de Linux y exportaciones Godot con APK y AAB, los paquetes de macOS y simulador iOS, y la verificación de archivos de Pages.
- Se revisaron las capturas de los cuatro retratos, las dos plazas y las cuatro siluetas de poder. La prueba portátil alcanzó 25 de 25 y comprobó las 24 permutaciones de retratos, el ocultamiento de nombres y el descarte de rondas incompletas. No son resultados de reconocimiento humano.
- La primera prueba nativa de navegación de la galería intentó entrar desde el combate que acababa de dibujar la prueba previa. Se restableció la pantalla inicial al empezar el recorrido. La nueva ejecución de `tests/native.gd` informó cero fallos.

## Público, vídeo y entrenamiento

- [Ejecución 51960803664](https://github.com/BrokenBulb0/Politifighter/actions/runs/51960803664) de `bc137ae` terminada con éxito en los cuatro trabajos. La página de reconocimiento y el código público devolvieron HTTP 200 y coincidieron con sus sumas publicadas.
- Se grabó con JavaScriptCore y CoreGraphics una partida de 15 s por escenario. Comprobada la decodificación H.264 de los 900 fotogramas a 30 FPS y la mezcla de 82 eventos PCM sin saturación. Las decisiones de los dos jugadores de esta captura provienen de la CPU.
- Se añadieron 16 dibujos para la afición, prensa y dron. Se comprobaron en 640 y 800 unidades de ancho.
- En entrenamiento se detectó una conversión errónea de un método de limpieza a un borrado de lista en la compilación portable. Tras la corrección pasaron las 27 pruebas, incluidos avance manual, velocidad, conservación de pulsaciones y separación de botones táctiles.
- La comprobación nativa reutilizaba un rival en guardia al buscar un impacto. Se probaron ambos casos en orden y pasaron con los cuatro estilos. Puño medio sin cancelar, dos fotogramas de desventaja al ser bloqueado y cinco de ventaja al acertar. El registro nativo dio cero fallos y coincidieron los 16 duelos.

## Renderizado en Linux

- [Ejecución 51992897898](https://github.com/BrokenBulb0/Politifighter/actions/runs/51992897898), `ad388da`. Los cuatro trabajos finalizaron correctamente. El editor nativo utilizó X11 y OpenGL por software en Xvfb. Se generaron diez PNG a 1280×720. Chromium y WebKit añadieron seis capturas de 844×390, 667×375 y 1280×720. Se publicaron los archivos y se inspeccionaron los de inicio, pelea, entrenamiento y WebKit a 844 px. No es una medición de FPS en hardware móvil.
- En el render de Godot se detectó una inclinación vertical indeseada de las letras. Se diseñaron 83 glifos para los rótulos y la cuenta atrás. La compilación local y la carga en Godot funcionaron. Las entradas y los elementos gráficos se volvieron a probar con 27 pruebas y los 16 cruces.
- En macOS, `godot --headless --export-debug iOS` rechazó el preset por carecer del identificador real de equipo de App Store, incluso con la opción de exportar solo el proyecto. Los archivos para simulador y dispositivo de `tools/ios.sh` se construyen con WebKit de manera independiente.

## Repeticiones y textos de la plaza

- [Ejecución 51993994563](https://github.com/BrokenBulb0/Politifighter/actions/runs/51993994563), `b6b479e`. Cuatro trabajos correctos. Cabildo se cargó en Chromium y WebKit. Chromium detectó una nueva revisión del trabajador de servicio, mantuvo el aviso fuera de la pausa y aplicó el cambio desde el menú. Funcionó la recarga sin conexión y el acceso a la prueba de retratos. Se revisaron imágenes del inicio nativo y de WebKit a 667×375.
- Se probaron repeticiones de CPU, local y arcade en Node, incluidas dos interrupciones con cambios de perfil. En cada paso se compararon tiempos, posiciones, medidores, puntuación, ganador, semilla y vida. Se verificó que volver conserva el resultado y que una grabación incompatible se detiene. La prueba de Godot hizo una ida y vuelta por JSON antes de reproducir el duelo.
- Los ajustes corruptos, coordenadas superpuestas, marcadores fuera de rango y estados ajenos a la versión admitida se filtraron en la lectura. En pruebas tanto nativas como portátiles se comprobó el uso de valores iniciales sin bloquear los menús.
- Se comprobaron las tres pestañas de la guía y las doce introducciones y cuatro cierres. Pasaron 32 pruebas en Node, cero errores en el registro de pruebas nativas y 16 resultados coincidentes. En la revisión de pantalla se movieron dos rótulos que tapaban los rostros.

## Cuatro secuencias de energía

- En la versión de desarrollo se inspeccionaron el pulso de Bucaram, el giro de Milei, la suspensión y descarga de Correa y la plataforma de Moreno. Las capturas están en [la carpeta de revisión](qa/). Se dibujan sobre las plazas, con las cuatro ilustraciones editoriales fijas.
- La prueba de ataque ejecutó cada súper durante 130 pasos. Aparecieron exactamente los cuatro dibujos de su propia fila del atlas en cada secuencia. Pasaron las 33 pruebas portátiles, el registro de Godot indicó cero fallos y los 16 enfrentamientos coincidieron. El host macOS aislado informó de que el llavero no estaba disponible para las funciones de red de Godot.

## Distribución web y memoria

- [Ejecución 51996007851](https://github.com/BrokenBulb0/Politifighter/actions/runs/51996007851) de `7c19b2c`. Los cuatro trabajos terminaron correctamente. Se abrieron las capturas que produjo Godot en Linux de la tormenta y la descarga. Ambas respondieron HTTP 200 en Pages.
- La codificación sin pérdida con Sharp 0.34.5 redujo los doce PNG de distribución de 22.916.010 a 18.059.104 bytes. Se compararon 18.874.696 píxeles decodificados, incluidos todos los valores alfa y los colores con alfa distinto de cero. Las texturas RGBA completas siguen necesitando unos 72 MiB. El ahorro corresponde a la transferencia y al almacenamiento.
- El destino comprimido pasó 35 pruebas portátiles. Las pruebas de caché simularon una respuesta desactualizada, una actualización que reutiliza todo el arte y otra incompleta. En el último caso se descartó la caché nueva sin borrar la anterior.

## Carga de la PWA y visibilidad

- [Trabajo web 160766356556](https://github.com/BrokenBulb0/Politifighter/actions/runs/51996463708/job/160766356556), versión `bb4062d`. Chromium recibió tres contactos por DevTools a 667×375 y 844×390. Se comprobó el cambio de dirección con dos botones pulsados, la cancelación conjunta y el bloqueo posterior. La actualización conservó el arte en caché. También se completó el recorrido con eventos de puntero en WebKit.
- Se midieron 45 intervalos por combinación de navegador y resolución, incluidas las dos dimensiones anteriores y 1280×720. Medianas de 16,7 ms en Chromium y 16 ms en WebKit. Los percentiles 95 fueron de 16,7 a 17 ms. Es una muestra breve de las llamadas de dibujo del servidor Linux. Se necesita una sesión sostenida y medición de batería y temperatura en móviles físicos.
- La publicación devolvió HTTP 200 y el manifiesto de `bb4062d` indicó WebP. Tras ver la descarga de Correa se adelantó la capa de los indicadores al primer plano. Se comprobaron los dos rótulos, la salida de créditos a la pausa, las 36 pruebas portátiles y los 16 cruces en Godot.
- Se volvió a capturar [el vídeo de muestra](media/duelos.mp4). 900 fotogramas decodificados, duración 30 s, 82 efectos con amplitud máxima 0,613 antes de AAC. El primer inicio de súper de cada estilo ocurrió en 6,70 s (Milei), 8,12 s (Bucaram), 22,42 s (Correa) y 24,28 s (Moreno).
- Se validaron la estructura de las 71 fichas y las 15 señales PCM. En el Mac se exportó y verificó un APK x86_64 para la prueba del emulador. El ZIP del simulador iOS contiene el guion de prueba. El ZIP arm64 sin firma para dispositivo no lo contiene.

## Instalación en entornos móviles y poderes por dirección

- [Simulador iOS, revisión 8d01868](https://github.com/BrokenBulb0/Politifighter/actions/runs/51997552282/job/160770622497). Se instaló el ZIP de simulador en un iPhone 17 Pro virtual con iOS 26.2. WebKit inició el juego y se probaron entrenamiento, dos contactos mediante PointerEvent, cancelación, pausa y reanudación. Las tres capturas de la aplicación midieron 2622×1206. El trabajo de Android de esa revisión se detuvo al buscar sdkmanager.
- Se corrigió la ruta del SDK. Con [733c66e](https://github.com/BrokenBulb0/Politifighter/actions/runs/52026927875/job/160864741386), el emulador arrancó en 1280×720. SwiftShader rechazó el shader de lienzo por exceso de uniformes y la prueba detectó la pantalla vacía. Al probar Mesa en [707c7e2](https://github.com/BrokenBulb0/Politifighter/actions/runs/52027519312/job/160866696393), la consulta de versión del emulador intentó abrir el binario con dependencias de audio de escritorio. Se cambió la consulta para leer los metadatos del SDK.
- Se verificó el vídeo de muestra en Pages por HTTP 200 y se comprobó que los 12.095.342 bytes coincidían con la copia local mediante SHA-256.
- En desarrollo se inspeccionaron los recortes de 16 especiales nuevos, la guía y las capturas de Enlace Mental e Impulso Hidráulico. En cada uno de los cuatro perfiles gráficos se simuló cada técnica desde ambos lados, 128 combinaciones. Pasaron 37 pruebas portátiles y los 16 cruces en Godot.

## Ensayos por técnica

- En [63ea892](https://github.com/BrokenBulb0/Politifighter/actions/runs/52028378367/job/160869516501), Mesa permitió ver el menú de Godot, seleccionar a ambos participantes y el escenario, probar el especial y reanudar. Falló la comprobación tras HOME. El sistema registró OnPause, pero no se vio el estado restablecido en los dos segundos de espera. Se instrumentó la recuperación de foco y se separaron los eventos anteriores al cambio de aplicación para evitar falsos positivos.
- Cada una de las veinte demostraciones produjo el evento esperado en Godot y en el destino portátil. Se verificaron las veinte respuestas del jugador y el guardado por identidad. Entrar desde una partida en pausa conservó la semilla, el tiempo, las entradas y los medidores originales.
- El primer barrido de ventanas de acierto detectó una colisión entre el módulo de ensayo y una función de interfaz en JavaScript. Se separaron los identificadores generados. Tras corregirlo pasaron las 40 pruebas portátiles. Se contrastaron 132 instantes por cada una de las siete técnicas de respuesta o antiaéreas, 924 en total. El registro de Godot indicó cero fallos y los resultados de los 16 duelos coincidieron.
- La guía, el ejemplo, el aviso del intento y el resultado se capturaron en 1280×720. El [nuevo vídeo](media/duelos.mp4) usa el atlas de dieciséis técnicas para los poderes que la CPU ejecuta durante esos duelos. Conserva 30 s de duración y 82 efectos.

## 27 de diciembre de 2026 UTC · publicación de los ensayos

- [Android 14, a3ddcc3](https://github.com/BrokenBulb0/Politifighter/actions/runs/52029040110/job/160871717359). El APK x86_64 recibió los toques en 1280×720, pulsó y soltó S, abrió y cerró la pausa y salió a HOME. Se observó la suspensión, se reabrió la actividad y se comprobó la pausa en el paso 120. Al reanudar, la máscara de entrada era cero.
- [Web, a3ddcc3](https://github.com/BrokenBulb0/Politifighter/actions/runs/52029040110/job/160870766421). Las 40 pruebas pasaron. Los 13 PNG ocuparon 25.063.095 bytes y la distribución WebP 19.815.048. Coincidieron los 20.447.212 píxeles visibles o transparentes bajo el criterio de la decisión 05. En seis series de 45 muestras, las medianas fueron 16,7 ms en Chromium y 16 ms en WebKit. Los percentiles 95 estuvieron entre 16,7 y 18 ms. El servidor volvió a abrir los enlaces de galería, técnicas y ensayo sin conexión.
- [Publicación de a3ddcc3](https://github.com/BrokenBulb0/Politifighter/actions/runs/52029040110/job/160871717320). Se comprobaron la revisión del manifiesto, las capturas de Godot y WebKit a 667 px y la igualdad del vídeo público con los 12.228.063 bytes locales. Se recibieron los enlaces directos de ¡Y ahora! e Influjo Psíquico con HTTP 200.
- El exportador local de macOS intentó mover el ZIP anterior a la papelera y no tuvo acceso. Se aisló la exportación a macOS y Android en un directorio temporal y se validó cada paquete antes de sustituir el anterior. Al repetir, Godot indicó cero fallos y coincidieron los 16 cruces. Se exportaron Linux, Windows, Web, macOS y Android, con una advertencia de llavero y el servicio adb local bloqueado.
- El APK local ARMv7 y ARM64 de depuración pasó apksigner con firmas v1, v2 y v3. El AAB de prueba sin firmar pasó la validación de bundletool. La envoltura macOS universal ejecutó 2.951 pasos de JavaScriptCore con 13 imágenes y marcador 1–2. Pasaron la firma local de macOS, las dos arquitecturas de simulador y los ZIP de iOS. El destino de dispositivo carece de firma de distribución.

## Mando compartido y reducción de efectos

- Fallo reproducido en el adaptador del navegador. Al mantener Start en versus local táctil con un solo mando, la pausa se deshacía al reasignar el dispositivo al menú. Se conservan ahora los flancos por mando físico. La prueba mantuvo la pausa 18 cuadros, soltó y volvió a pulsar Start. La siguiente partida continuó sin entrada retenida.
- Un impulso de mando de un solo cuadro entre dos pasos de simulación a 144 Hz simulados llegó una vez al juego. También se habilitó la asignación del único mando a los botones de J2 en el editor.
- Se compararon los estados tras 120 pasos de cada definitivo con y sin reducción de efectos. Se conservaron las señales de contacto y los rótulos. En reposo, el menú y la plaza dejaron de desplazarse al activar esa opción. Pasaron 43 pruebas en Node y los 16 cruces de Godot coincidieron. No se ha certificado accesibilidad médica.

## Nueva composición del duelo

- La ejecución de [Apple de a3ddcc3](https://github.com/BrokenBulb0/Politifighter/actions/runs/52029040110/job/160871671517) terminó cancelada sin asignar máquina en quince minutos. GitHub indicó saturación de los servidores ARM64. Se eligió la variante Intel para la siguiente prueba de los ejecutables universales.
- En la primera revisión, las antiguas instrucciones se superponían al pelo y los ojos de los dibujos de guardia. Se dividió la ayuda de ensayo y tutorial a ambos lados del reloj. El rótulo del definitivo pasó debajo de los pies. Se revisaron [inicio de combate](qa/fight.png), [bloqueo](qa/guard.png), [pantalla ancha](qa/wide.png) y [ensayo](qa/example.png).
- La comprobación de reducción de efectos falló tras sustituir los iconos. Se retiraron aves de fondo, brillos y trazos redundantes al activar la opción. Pasaron 43 pruebas de Node, el código nativo indicó cero fallos y los 16 cruces coincidieron. Los archivos de duelo y de marcador conservan posición, escala y orientación durante toda la partida. La animación corporal permanece pendiente.
- La nueva grabación produjo 900 fotogramas a 30 FPS con 82 eventos de audio y un máximo de 0,613 antes de la codificación AAC. FFmpeg decodificó el archivo completo de 10.087.149 bytes.

## Dos pulgares y archivo autónomo

- [Prueba web d97548e](https://github.com/BrokenBulb0/Politifighter/actions/runs/52063467047/job/160981611347). Los seis recorridos en pantalla pasaron y el HTML sin conexión se abrió en Chromium. El escenario WebKit con offline activo falló al navegar a la URL de archivo local. Se añadió bloqueo de todo HTTP y HTTPS y detección de cualquier petición externa para aislar la lectura de disco de la simulación de desconexión.
- Se probaron A y T junto al movimiento en 30 combinaciones de perfil, orientación de manos y ancho. Se comprobó separación respecto del panel de práctica, liberación de un dedo, cancelación, edición, persistencia independiente por distribución y rechazo de controles solapados. Los botones están ocultos inicialmente. El indicador de posición rozaba T en la disposición clásica zurda. Ahora se consulta la posición de cada control antes de ubicarlo. Pasaron 45 pruebas portátiles y se repitieron las seis combinaciones de manos y perfiles en Godot.
- [Prueba web b645c12](https://github.com/BrokenBulb0/Politifighter/actions/runs/52063890312/job/160982955234). Pasaron los seis recorridos en navegador y el archivo en Chromium. En WebKit la navegación local agotó los 30 segundos incluso con bloqueo selectivo de red. Se separó la comprobación del contenido autónomo en WebKit de la navegación directa a archivo en Chromium. Godot y el emulador Android pasaron.

## Lectura del contacto

- Se revisaron cinco imágenes a 1280×720 en ambos sentidos de ataque. En el instante de bloqueo aparece un arco azul, el contraataque produce un círculo violeta y el impacto directo muestra una explosión anaranjada. El polvo de impulso quedó alineado con el piso de la plaza.
- La prueba de contacto reproduce dos lados, cuatro niveles gráficos y cuatro tipos de evento. Comprueba la orientación, los recortes de los fotogramas 0, 2, 6 y 11, la desaparición a los 16 y la variante de movimiento reducido. Pasó en Node. Godot 4.4.1 importó la hoja y ejecutó los 16 cruces de CPU en paridad con el destino portátil.

## Ataques de dos tiempos

- Pasaron 47 pruebas de Node y la comparación de los 16 duelos de Godot. Se ejecutaron los veinte comandos especiales y definitivos desde entrenamiento y se verificó que cada par de preparación y descarga sea distinto y llegue en el paso de activación real.
- Al mezclar las señales PCM de 900 cuadros de vídeo se obtuvieron 150 eventos, pico de 0,860 y nivel cuadrático medio de 0,049 a 44.100 Hz, sin muestras saturadas. Queda por comprobar la respuesta en altavoces de teléfonos reales.

## Alcance, guardia y movimiento

- Cien configuraciones de ataque normal cubren los cuatro participantes, diez movimientos, ambos lados y el alcance extra de la plataforma. La punta de la estela coincide con el extremo de la caja ofensiva activa. Las pruebas de salto encontraron que la protección visual de los rostros también atenuaba dos guardias en tierra. Se ajustó al área de los ojos y se verificaron por separado salto, guardia en suelo y doble toque en los cuatro participantes.

## Reconocimiento del perfil

- Se revisaron los cuatro recortes anónimos de los dibujos del duelo y se ajustó el marco para ocultar las pistas del micrófono y los adornos del uniforme. Las pruebas recorren 24 permutaciones por conjunto y verifican ausencia de nombre, país y alias, conservación por separado, salida incompleta y rechazo de datos inválidos. Son pruebas de interfaz. No demuestran reconocimiento humano.
- Al reconstruir el HTML mientras lo abría una prueba, el lector encontró cero bloques de script. El documento terminado pasó la misma prueba. La nueva escritura reemplaza el destino después de terminar el archivo temporal. Se solaparon de nuevo las tareas y pasaron las 49 pruebas de Node y los 16 cruces de Godot.

## Estados intermedios

- Godot 4.4.1 y JavaScript coincidieron en 3.002 comparaciones de estado completo sobre 39.695 pasos de simulación de 16 partidas CPU. Se compararon todas las emisiones de eventos, cambios de fase y cada paso múltiplo de 60, incluidos los controles de ambos puestos. Esta ejecución es local.

## Publicación de las ilustraciones de combate

- [Flujo de la revisión 12b7b50](https://github.com/BrokenBulb0/Politifighter/actions/runs/52064457104). Pasaron los cinco trabajos, incluidos Android 14 y un iPhone 17 Pro simulado con iOS 26.2 en macOS Intel. WebKit cargó el HTML a través de `setContent` y Chromium mediante `file:`. Se verificaron 51 archivos publicados. Hubo 23 capturas de juego.
- Se descargaron y contrastaron diez respuestas públicas frente al manifiesto, incluidas las dos rutas de entrenamiento, el vídeo, el ZIP y cinco imágenes. El HTML extraído del ZIP midió 30.649.987 bytes y llevaba los dos scripts y las figuras del duelo. Se inspeccionaron las imágenes de los dos sistemas móviles, Godot y WebKit a 667 px. En la toma de Influjo Psíquico el anillo tapa buena parte de la cara del oponente.

## Retroceso de entrenamiento

- 51 pruebas de Node y Godot sin fallos. Al volver 120 pasos y avanzar con las mismas órdenes coincidieron estados, entradas, cámara, efectos, señales sonoras y respuesta de la CPU en los cuatro cruces con rival quieto y activo. Se cambió un puñetazo por una patada desde un paso anterior. Se verificó el control táctil y con Mayús+F3 y Mayús+F4. La prueba nativa también retrocedió 30 pasos con la CPU activa.
- La captura de desarrollo posterior se decodificó completa a 1280×720, 900 fotogramas a 30 Hz y audio AAC mono a 44,1 kHz. El vídeo ocupa 11.164.482 bytes.

## Profundidad de Influjo Psíquico

- Se comprobó en las capturas del lado de Correa y del lado contrario que el aro rodea el perfil visible del adversario. La descarga principal se dibuja detrás de las dos figuras y la palma se conecta con el borde del campo de energía. Una prueba verifica el orden de las capas en las dos fases con cuatro rivales, los dos lados y movimiento normal o reducido.

## Área segura e interrupción

- [Android, 74fea6e](https://github.com/BrokenBulb0/Politifighter/actions/runs/52066510719/job/160992092726). Funcionaron inicio, controles, pausa manual y reanudación. Tras Inicio y regreso, el motor registró la pausa sin contactos. No apareció el cuadro de pausa esperado y el registro mostró una superficie abandonada. Se conserva la versión publicada anterior.
- La prueba revisada distingue la cuenta de reanudación de una partida activa. Espera la salida completa al fondo antes de volver a abrir la actividad, como en el [ciclo de actividad de Android](https://developer.android.com/guide/components/activities/activity-lifecycle). Exige volver a capturar la pausa, reanudar y pulsar y soltar el especial tras el regreso.
- 54 pruebas locales pasaron con el nuevo ajuste de fondo. El adaptador DOM ejercitó seis áreas incluyendo recortes laterales asimétricos y una tableta. Se comprobó tanto la correspondencia de los toques como la cobertura de cielo y pavimento al desplazar la cámara en las dos plazas. Godot superó la batería nativa y las 3.002 comparaciones.

## 27 de diciembre de 2026 · mandos y teclado compartido

- [GitHub Actions de 86ad34c](https://github.com/BrokenBulb0/Politifighter/actions/runs/52067417861) pasó las cinco tareas. La entrega verificó 53 archivos públicos, con 23 capturas. Segunda comprobación local de diez descargas contra el manifiesto, incluido el ZIP autocontenido y el vídeo de 11 164 482 bytes. Revisión visual de Android y WebKit a 667 px.
- Se detectaron dos problemas. La palanca quedaba sin respuesta en los menús y era posible asignar una tecla a ambos jugadores. Se probaron la accesibilidad de cada botón por dirección en diez pantallas, la retención de columnas y la devolución de la palanca al centro, el intercambio de teclas entre asientos y la lectura de una partida local tras cargar las preferencias.
- 58 pruebas portátiles correctas. Godot 4.4.1 en modo sin ventana devolvió `PF_NATIVE failures=0` y completó la comparación de estados. La comprobación de mandos usa entradas simuladas. Se mantiene pendiente la prueba física.

## Previa y ayuda de alcance

- Las pruebas de los cuatro enlaces de combate comprueban que el tiempo no corre hasta confirmar. Se puede calentar, desafiar a la CPU en la misma plaza, volver a elegir o salir. Se revisaron la previa Correa–Moreno y el aviso de alcance en la presentación local.
- La primera prueba del puño ligero descubrió un supuesto incorrecto en la prueba. Cuando Moreno se agacha, su límite superior está en 223 cuartos de píxel y el puño de los otros tres empieza en 224. El aviso recomienda un agarre. La colisión se conservó.
- 61 pruebas portátiles correctas. El indicador se contrastó con el detector de contactos en 33 960 configuraciones de distancia, guardia, orientación, personaje y refuerzo. Godot pasó la entrada a la previa, el entrenamiento y el salto a CPU. Se han añadido dos tomas al control gráfico de Linux para el próximo despliegue.

## Carga de texturas y perfiles

- 64 pruebas locales correctas en Node. Con decodificación artificialmente detenida, el menú y la selección se hicieron utilizables por fases. Una transición que esperaba los efectos no consumió entradas ni avanzó la pelea durante 300 llamadas al ciclo de dibujo.
- Con las dimensiones de los PNG y un adaptador de prueba, el área RGBA de las superficies seleccionadas para el dibujo equivale a 27 MiB en bajo, 45 MiB en medio y 108 MiB en alto y ultra. Se probó el regreso a 28 309 792 píxeles al cambiar de perfil varias veces y el uso de originales ante error o ausencia de la función de reducción. Estas cifras excluyen la caché de decodificación, la memoria interna del navegador, el lienzo y los recursos nativos. Falta la medición física.

## Calibración de controles táctiles

- Godot 4.4.1 registró los ocho sectores, las pulsaciones individuales, dos contactos simultáneos, interrupción y salida sin guardar la sesión. 66 pruebas portátiles correctas. La prueba de la palanca se repitió en 48 variantes de perfil, lateralidad, ancho, origen y atajos. Se comprobó que dos pulsaciones sucesivas no validan el agarre, que una prueba parcial conduce al editor y que la pantalla de ajustes no altera el estado del duelo pausado.
- La revisión en JavaScriptCore muestra el aviso «Pulsa P + K a la vez» y los dos controles iluminados después de las trece primeras comprobaciones. Prueba física y mediciones de fatiga pendientes.

## Medición local opcional

- 68 pruebas en Node y Godot 4.4.1 sin fallos. Las pruebas del reloj usan series sintéticas para verificar frecuencia, percentiles, límite de 240 intervalos, agrupación de entradas, cámara lenta e interrupciones. Los resultados de la simulación coincidieron con el panel desactivado. La primera prueba esperaba 60 FPS con un intervalo medio de 16,5 ms. Se corrigió el cálculo de la expectativa para redondear la frecuencia observada.
- Los eventos de movimiento del puntero durante el combate actualizan la entrada al recibirlos y se dibujan en el siguiente cuadro. Las pulsaciones y liberaciones mantienen la respuesta visual inmediata. El panel permite anotar una sesión real en la pausa sin enviar ni guardar mediciones.

## Rótulos de combate

- El primer aviso se superponía al pelo de Milei. Se corrigió la profundidad y se encuadró la segunda tira para excluir una imperfección en el borde derecho del PNG. Las dos mitades se encuentran en el centro. Las pruebas cubren las cuatro tiras, la salida, las victorias de ambos lados, el empate, el tiempo agotado y el modo de movimiento reducido.
- 69 pruebas portátiles correctas y Godot sin fallos de simulación. Al incluir la hoja hay 19 imágenes de juego. La suma de sus superficies en RGBA es de 28,5 MiB en bajo, 46,5 MiB en medio y 114 MiB en alto y ultra con la reducción web disponible. El número de imágenes para abrir la portada y la previa sigue en seis y cinco.

## Actualización de capturas y sincronización de iPhone

- Se volvió a capturar el vídeo con los rótulos del juego. FFmpeg decodificó los 900 fotogramas a 1280×720 y 30 FPS, durante 30 segundos. 11 265 804 bytes, 150 señales del juego, AAC mono a 44,1 kHz.
- [La revisión 43dc61d](https://github.com/BrokenBulb0/Politifighter/actions/runs/52123668856) superó las comprobaciones web, Godot y Android. El simulador de iPhone agotó la espera inicial con la pantalla en home, en horizontal y sin la primera captura. La subida de los datos de diagnóstico también falló por resolución de red. Pages conservó la versión anterior.
- Se eliminó la dependencia de esperas fijas entre tomas. El guion vuelve a comprobar la pantalla después de que WebKit ceda el control y requiere confirmación de la escritura del PNG antes de cambiar de pantalla. La compilación local verificó los dos ZIP de iOS, la firma de prueba del simulador y las arquitecturas. Queda por comprobar en el simulador de CI.

## Paquetes de 2ef3b8b

- Los 13 archivos locales se comprobaron dos veces a partir del manifiesto. El paquete Git conserva HEAD y main en la revisión 2ef3b8b. La app de Mac pasó la firma local y ejecutó 2951 pasos con las 19 imágenes. El APK de depuración dio firmas v1, v2 y v3 y contiene ARMv7 y ARM64. Bundletool validó el AAB de prueba de 84 081 208 bytes. Se comprobaron los ZIP de iOS y sus arquitecturas. Las exportaciones no implican una prueba de juego en cada sistema.
- La conversión sin pérdida comprobó 29 882 308 píxeles. WebP ocupó 25 582 674 bytes frente a 32 898 389 bytes en PNG. En el [trabajo de navegador](https://github.com/BrokenBulb0/Politifighter/actions/runs/52126300333/job/161182540931) los dos motores usaron 12 189 658 píxeles en 844 y 667 y los originales en 1280. Chromium confirmó las ocho direcciones, los cinco botones y un agarre de dos contactos. En las ventanas de 45 intervalos el P95 estuvo entre 16,7 y 19 ms. La sesión larga de WebKit en 1280 con la captura incluida dio 46 cuadros/s, 50 pasos/s y dos intervalos de más de 25 ms. No se acredita fluidez constante.

## Android, entradas sostenidas

- En la [prueba de Android de 2ef3b8b](https://github.com/BrokenBulb0/Politifighter/actions/runs/52126300333/job/161183336855) la selección llegó al entrenamiento. El gesto de 420 ms no dejó un cuadro observado con el bit 64. El registro no permitía identificar si faltó la entrada o se perdió la observación en el render.
- La prueba usa ahora eventos DOWN y UP de [InputShellCommand de Android 14](https://android.googlesource.com/platform/prebuilts/fullsdk/sources/%2B/refs/heads/androidx-compose-integration-release/android-34/com/android/server/input/InputShellCommand.java). Exige la señal de dibujo y la muestra de la simulación durante la pulsación y tras soltarla. Se repite al volver del fondo. Solo el APK de prueba con la marca pf_smoke imprime las muestras. La compilación local del adaptador pasó Godot sin ventana. Pendiente de comprobar en Android.

## Simulador y sincronización de pares

- [El simulador de iOS en 2ef3b8b](https://github.com/BrokenBulb0/Politifighter/actions/runs/52126300333/job/161183708641) confirmó la portada, entrenamiento, pulsaciones, pausa y reanudación. Guardó tres capturas de 2622×1206. La publicación se omitió por la prueba de Android.
- Godot 4.4.1 sin errores de prueba y 74 pruebas de Node correctas. [Cinco de ellas](../tests/rollback.test.cjs) ejercitan las entradas remotas ordenadas, datos inválidos, corrección de impacto a bloqueo y dos partidas con retraso variable y pausas de red superiores a ocho pasos. Se comprobó cada estado confirmado contra un combate local y cada secuencia de sonidos y repetición contra el otro par. Entorno de red simulado, sin medir aún el transporte entre navegadores.

## Sesiones con dos puestos

- [Android 14 en d9ded61](https://github.com/BrokenBulb0/Politifighter/actions/runs/52166529790/job/161312185007) completó las pulsaciones y la vuelta desde segundo plano. Tras la reanudación mostró y procesó el especial en el paso 155 y lo liberó en el 163.
- Godot 4.4.1, 16 cruces y 3002 estados de comparación. Al interrumpir desde J2 la primera prueba comparaba el paso 333 de J1 con el 334 de J2. Se añadió una comprobación de la orden en tránsito. Al procesarla coincidieron los estados y las repeticiones en el mismo paso. La segunda ejecución pasó.
- 80 pruebas en Node. Se incluyeron etiquetas de versión, respuesta para otra sala, caducidad, rechazo de ofertas con medios, pausa simultánea, retirada de la confirmación, resultado discrepante, abandono sin victoria, acuses y lectura del historial. El adaptador de sala en Node usa un canal simulado. Chromium local terminó al arrancar, con un aviso de registro térmico. La ejecución con WebRTC entre dos sesiones del navegador se ha incorporado a CI.

## Despliegue, agarres y controles

- [d9ded61 en Pages](https://github.com/BrokenBulb0/Politifighter/actions/runs/52166529790) pasó los cinco trabajos. La comprobación pública leyó 56 recursos. Se volvió a descargar una muestra de diez y se comparó con el manifiesto. El ZIP contenía el juego autónomo de 34.450.663 bytes. El vídeo coincidió byte a byte. Se comprobó también la ruta de reto y se revisó la previa del combate en Godot.
- [Chromium en f8a5776](https://github.com/BrokenBulb0/Politifighter/actions/runs/52168513845/job/161317837560) confirmó la partida WebRTC entre dos contextos, aplicación de la entrada remota, pausa, dos confirmaciones para reanudar, 240 pasos verificados y salida. Se ejecutó en una máquina, con la opción de red local.
- El nuevo lote de movimientos pasó Godot 4.4.1 y 88 pruebas de Node. Se analizaron 2.875 estados de 38.269 pasos en 16 cruces. Se verificaron 192 combinaciones de inversión, las cuatro alturas, el cierre del efecto tras acierto y su ausencia al escapar, interrupción en KO, coordenadas en ambas esquinas y órdenes retenidas durante el impacto. La versión anterior de las grabaciones conserva el empuje común.
- El ensayo de escape acierta desde el paso 71 al 79. Se evaluaron los 132 posibles inicios para cada luchador con dos botones o el acceso A. Las tres prácticas de agarre se completaron en los perfiles casual, clásico y personalizado, con ambas orientaciones y con o sin A. [Pantalla de técnicas](qa/clinch.png) y [franja de escape](qa/escape.png).
- Se compararon cuatro variantes de impulso y el original. Los datos en [QA](QA.md) conservan dos grupos repetibles y un tercero de control. Con los valores escogidos la menor tasa global fue 48,44 % en las dos primeras muestras combinadas. En el grupo adicional fue 46,0 %. No se ha medido la ventaja humana.
- Un caso de red generaba órdenes con la asistencia de cada asiento invertida. La cinta se acababa en la segunda ronda y el simulador recibía solo ceros. Se regeneró a partir de la configuración acordada y se ensayaron las dos configuraciones. Se detectó que la entrega conjunta del resultado y su acuse podía cerrar la partida antes de vaciar la cola. Se espera al envío de la propia respuesta. Pasaron los nueve casos de sincronización y ambas partidas se decidieron en el número de pasos grabado.
- Nueva captura en 1280×720 con 900 fotogramas y 152 señales de audio del juego. En la mezcla previa a la codificación el pico fue 0,860 y el nivel cuadrático medio 0,049. FFmpeg decodificó el fichero de 11.189.422 bytes sin errores.

## Publicación de salas y mezcla estéreo

- [f8a5776 en Pages](https://github.com/BrokenBulb0/Politifighter/actions/runs/52168513845) pasó los cinco trabajos, con 58 recursos publicados. Se verificaron diez descargas por suma de comprobación y se revisaron la selección de sala y la espera de J2 en Chromium. La ruta de la sala respondió 200. El ZIP incluía la versión autónoma de 34.480.596 bytes.
- La prueba de audio encontró componente continua en las púas de la sierra después de la saturación. Se cambió el orden del filtrado y se corrigió el residuo del fundido. Pasaron el cotejo WAV con PCM web, la amplitud y el silencio en los extremos de las 27 señales nuevas. Se probaron 42 muestras distintas. La mezcla previa a AAC para el vídeo de 30 segundos dio pico 0,397 y nivel cuadrático medio 0,035 sobre 167 eventos. FFmpeg decodificó 900 fotogramas y audio estéreo a 44.100 Hz sin errores. Fichero de 11.354.210 bytes.
- El adaptador web con contexto de prueba comprobó reproducción PCM16 exacta de un especial, rutas con y sin panoramización, caché, interrupción y límite de doce voces. Las pruebas de escena contaron eventos de ambas plazas, pausa de impacto, nivel cero y movimiento reducido. La simulación y la cinta coincidieron con dos ajustes distintos. Pasaron 92 pruebas de Node y la comparación con Godot 4.4.1 de 2.875 estados en 38.269 pasos. Pendientes la escucha en equipos físicos y las pistas de fondo.

## Historia y acceso a las ediciones

- El trabajo de macOS [cc53b56](https://github.com/BrokenBulb0/Politifighter/actions/runs/52171170083) recibió ENOTFOUND al subir el artefacto. El portal retuvo la revisión anterior. Pasaron las pruebas de navegador, Godot y Android.
- Pasaron 94 pruebas de Node. Se ejercitaron los 24 capítulos, los cinco poderes de cada protagonista del primer lote, las ocho rutas y la recuperación desde el progreso guardado. La prueba de avance acorta el cierre de las rondas de manera controlada. También cubre derrota, repetición, datos dañados y una descarga interrumpida de las portadas. Godot comprobó las ocho aperturas y la paridad de 16 duelos. [Libros](qa/books.png) y [capítulo de Correa](qa/chapter.png) dibujados en CoreGraphics.

- La [sesión móvil de Chromium](https://github.com/BrokenBulb0/Politifighter/actions/runs/52197873568) pasó de la historia de Correa a Técnicas y completó la prueba. El control posterior buscaba el progreso de Bucaram. Ahora se comprueba la identidad al entrar al ensayo y que el único progreso guardado sea el de Correa. Se incluyeron las rutas públicas de la biblioteca y el libro de Moreno.

## 28 de diciembre de 2026 · Dibujo corporal y grito de archivo

- El flujo de [553ccc7](https://github.com/BrokenBulb0/Politifighter/actions/runs/52198244798) pasó los cuatro destinos y Pages verificó 67 archivos. Se descargaron y contrastaron el ZIP, el vídeo y los recursos públicos. La captura de agarre de esa revisión todavía corresponde a los campos de energía.
- El nuevo dibujo pasó las pruebas del anclaje horizontal de diez golpes normales en ambos sentidos. Se corrigió el alcance de la patada mecánica y el registro de los recortes entre siluetas. Se actualizaron [Quito](qa/fight.png), [Buenos Aires](qa/wide.png) y el [laboratorio](qa/lab.png).
- Se comprobó por escucha el primer grito del [clip registrado](../references/voice.json). Recorte de 180 a 1590 ms, 31 091 muestras monofónicas a 22 050 Hz. Se corrigió el redondeo de media muestra. El sonido entra en el paso 487 del vídeo y la descarga en el 511. La nueva mezcla tiene 168 eventos, pico 0,352 antes de AAC y 900 fotogramas decodificados.
- Pasaron 97 pruebas en Node y las pruebas nativas en Godot 4.4.1. Coincidieron las 2 875 comparaciones de estado de 16 emparejamientos y 38 269 pasos. El aviso local del llavero de macOS impide extrapolar a pruebas de conexión nativa. Quedan pendientes las pruebas de sonido en altavoces físicos y la evaluación humana.

### Archivo sonoro de los cuatro primeros participantes

- Los cortes duran 1410, 1440, 856 y 1260 ms en orden de selección. Se escucharon los originales y los WAV. En el vídeo actualizado hay 171 eventos y se decodifican 900 fotogramas. Los ensayos de las cuatro definitivas tienen un botón de entrada directa antes de que se inicie el sonido.
- 98 pruebas en Node. La prueba táctil de la nueva pantalla recorre todos los registros, comprueba la atribución, interrumpe, vuelve a reproducir, entra al ensayo, conmuta subtítulos y vuelve a Galería y Créditos. En Godot 4.4.1, cero fallos nativos y paridad en 38 269 pasos. [Vista de reproducción](qa/listen.png).

- [105470b](https://github.com/BrokenBulb0/Politifighter/actions/runs/52309911158) pasó navegador y Apple. El trabajo de Godot se canceló durante la descarga del repositorio. El emulador Android y Pages quedaron sin ejecutar. La siguiente ejecución excluye la documentación del primer intento de descarga de Godot y admite un reintento completo.

## 28 de diciembre de 2026 · Sudamérica y archivo visual

- Godot 4.4.1 en modo headless terminó con `PF_NATIVE failures=0`. La comparación con el destino portátil coincidió en 62 cruces, 11.637 puntos de control y 151.755 pasos. Los 25 participantes completaron las demostraciones y los intentos de las ocho pruebas de entrenamiento cada uno.
- El conjunto local de Node pasó 102 de 102. Incluye 25 fichas y dos pruebas de reconocimiento por entrada, navegación de todas las celdas, toques y descarga de recursos al volver al menú. En el adaptador de pruebas, el título conserva 24 texturas, el selector abre 36 y el combate de Lula contra Maduro conserva 30.
- Se verificaron 150 técnicas con agarres, 25 hojas mecánicas con 16 poses, las 21 figuras regionales de cuerpo entero, 112 cuadros de efectos, 175 archivos PCM con 17 voces reales y 247 entradas de referencia. El ZIP de consulta pasó lectura de integridad y tiene 260 archivos. Las imágenes de consulta se mantienen locales.
- Revisión visual del render compartido con JavaScriptCore a 1280 × 720. [Selector](qa/sur.png) y [previa de Uruguay](qa/uruguay.png). El entorno local sin pantalla emitió avisos de llavero y de conexión al demonio de Android. Las mediciones móviles y las pruebas de parecido con participantes humanos permanecen abiertas.

## 29 de diciembre de 2026 · Duelo de Bucaram y Milei

- La [ejecución de 524dbc3](https://github.com/BrokenBulb0/Politifighter/actions/runs/52418534667) completó sus cinco trabajos. Esa revisión anterior se conserva como referencia de partida.
- Se ejecutaron 105 pruebas de Node, con 105 aciertos. Se verificaron los cuatro primeros planos de cada súper propio en ambos lados, los límites del marcador y la opción de movimiento reducido. El enlace a Plaza de Mayo coincide con la configuración manual, incluida la semilla.
- La primera prueba nativa de los menús falló en dos expectativas de la cruceta. Desde una previa de invitado se conservaba la cuadrícula de cinco columnas y se comprobaban los índices de la selección de dos columnas. Se recorrieron ambas vistas por separado. La segunda ejecución en Godot 4.4.1 terminó con cero fallos. Se compararon 62 encuentros, 11.637 puntos de control y 151.755 pasos con la versión portátil. La sesión local no tuvo acceso al llavero de macOS ni al servicio de dispositivos Android.
- Se comprobó el catálogo de 71 fichas, las 247 referencias, 150 técnicas, 158 efectos y 20 voces. El empaquetador verificó 81 dibujos por luchador, dos atlas de 2048 × 2009 y 2048 × 1913 y los primeros planos en una textura común.
- Se revisaron las capturas locales de selección, carga, golpe, defensa, agarre, entrenamiento y ambos escenarios. Se decodificó el [vídeo de dos partidas](media/duelos.mp4) completo con FFmpeg, 900 imágenes de 1280 × 720 a 30 fps con audio estéreo de 44.100 Hz. La mezcla previa a la codificación registró 160 eventos y un pico de 0,380.
- Pendientes el reconocimiento independiente sin nombre de los cuerpos y la ergonomía en teléfonos físicos. Los 23 invitados tienen ilustraciones fijas y poderes asignables.

### Verificación del arranque en iPhone

- En [c885f98](https://github.com/BrokenBulb0/Politifighter/actions/runs/52477051448) pasaron Godot, Chromium, WebKit y Android. El simulador Intel tardó 3 min 35 s en arrancar y no confirmó la primera captura. Pages conservó la entrega anterior.
- Se añadieron avisos nativos de arranque y errores de navegación, comprobación de los fotogramas antes de la captura y un único reintento limitado al arranque previo al guion. Se conserva la exigencia de las tres capturas y la reanudación en el simulador. Se cambió el ejecutor a Apple Silicon.
- En local pasaron la sintaxis del guion de pruebas, la compilación de macOS y las dos de iOS. La autoprueba de JavaScriptCore alcanzó 1.914 pasos y un marcador de 2 a 0. Se comprobó la firma de desarrollo de simulador y la integridad de los dos ZIP. El APK pasó las verificaciones v1, v2 y v3 y bundletool validó el AAB de depuración sin firma.

### Confirmación de la sala privada

- En [48c0879](https://github.com/BrokenBulb0/Politifighter/actions/runs/52536974211) J2 confirmó el enlace y J1 quedó comprobando la conexión. La prueba WebRTC de Chromium agotó su espera. Pasaron Godot y Android. La validación de Apple dependía de la web y no llegó a ejecutarse.
- Se cambió el intercambio inicial para que J2 responda al mensaje validado de J1 aunque reciba el canal abierto antes de instalar el manejador. El selector de la sala distingue al luchador de los poderes prestados. Se probaron la recepción normal del evento de apertura, el canal ya abierto y un evento tardío. Las 107 pruebas locales de Node pasaron. La prueba con dos navegadores reales corre en GitHub Actions porque el entorno local impide abrir el puerto de prueba.

### Publicación web y reconocimiento de luchadores

- [8fc7a90](https://github.com/BrokenBulb0/Politifighter/actions/runs/52570730236) verificó las salas en Chromium con 240 pasos confirmados y reanudación de ambos jugadores. También pasaron WebKit, Android 14 y Godot. El simulador de Apple siguió en cola, lo que mantuvo los robots de la entrega anterior en producción.
- Se separó la validación de Apple del despliegue web. Pages conserva como requisitos Chromium, WebKit, Android 14 y Godot. Solo incluye las capturas de iPhone si hay constancia de éxito del simulador de la misma ejecución. Se comprueban los dos archivos de luchadores, la ausencia de recursos mecánicos retirados y la nueva página de entrada con código propio en `jugar/`.
- La prueba de reconocimiento corporal usa otro combate aislado. En local se compararon la pausa, el avance de un cuadro y un ciclo completo de cada luchador en Godot y JS. La primera comprobación del número de dibujos ignoraba que la opción de movimiento reducido fija la guardia en reposo. Se verificaron 25 dibujos de Bucaram con movimiento completo y 16 de Milei con movimiento reducido. Godot volvió a coincidir con el motor web en 62 enfrentamientos y 11.637 puntos de control.
- Se verificaron el audio original, la imagen de la entrevista y el corte final de Forbes Burnham. En el mismo programa se descartó una intervención de otro entrevistado. Pasaron las pruebas de los 21 cortes de voz y sus índices.

### Publicación verificada de Bucaram y Milei

- [7a1cc34](https://github.com/BrokenBulb0/Politifighter/actions/runs/52572853765) completó los cinco trabajos. La revisión pública se verificó con las 96 entradas del manifiesto y 39 capturas. Pasaron los 109 casos de Node, las dos sesiones WebRTC con 240 pasos confirmados y las pruebas de control en Chromium, WebKit y Android 14. La prueba de iOS corrió en un simulador de Apple Silicon. El resultado se publicó en el artefacto de control independiente.
- Se volvió a descargar de Pages la entrada de combate, los programas, las capturas, el vídeo y el ZIP. Con el trabajador de servicio anterior, la raíz devolvía código antiguo y la ruta `jugar/` llegaba al nuevo. Se verificaron 40 imágenes sin cambios y tres nuevas. El renderizador dibujó ambos cuerpos al intercambiar a los jugadores. Se comprobaron los trece paquetes locales de 7a1cc34.
- Sigue pendiente la valoración de parecido por personas ajenas al proyecto y la comprobación con pulgares en teléfonos físicos.

### Contacto de los golpes normales y enlaces con plaza

- Se generaron comparativas en Plaza de Mayo de los diez golpes normales por luchador a distancia media, a corta distancia y ante la guardia. Las capturas anteriores situaban algunos impactos de puño a la altura del abdomen. Ahora el empaquetador de las hojas exige veinte puntos de contacto sobre la silueta, y las estelas se dibujan detrás de los dos cuerpos.
- Se verificaron 240 casos combinando cuatro repertorios, ambos lados, diez golpes y tres resultados (impacto, guardia, defensa precisa). Pasaron las 111 pruebas de Node y, por separado, la comprobación adicional de cinco enlaces en el adaptador de pantalla a 844 × 390. En cada enlace se inspeccionaron ambos atlas durante 60 cuadros tras la entrada. Se comprobó que cambian los dibujos, que los cuerpos aparecen completos y orientados hacia el oponente, y que no se solicita el arte antiguo.
- Se verificó el acceso directo con red, sin red y con respuesta HTTP 503 en la prueba del trabajador de servicio. El simulador de Godot 4.4.1 indicó cero fallos y coincidió con la web en 62 enfrentamientos, 11.637 puntos de control y 151.755 pasos. Los avisos del llavero y de ADB locales no constituyen una prueba de red ni de teléfono.
- El vídeo actualizado se decodificó completo con FFmpeg. Contiene 900 cuadros a 1280 × 720 y 30 fps, dos partidas de muestra en 30 s y mezcla estéreo de 160 eventos del juego. En CI se contrasta cada nombre de captura de Godot con el listado de publicación.

## 30 de diciembre de 2026 · Entorno del navegador

En [la ejecución de 2a6db14](https://github.com/BrokenBulb0/Politifighter/actions/runs/52595063077) la descarga de dependencias del navegador dejó menos de veinte segundos para ejecutar las pruebas. Pasaron Godot y Android. El límite de tiempo interrumpió Chromium y no se publicó esa revisión. El flujo usa la [imagen oficial de Playwright](https://playwright.dev/docs/docker) a juego con el paquete de Node. La instalación directa queda como respaldo si falla la descarga de la imagen. Un fallo de las pruebas sigue bloqueando la publicación.

## 30 de diciembre de 2026 · Plantilla sudamericana

- Tras el ajuste del entorno, [1279b05](https://github.com/BrokenBulb0/Politifighter/actions/runs/52775225115) publicó la PWA. Se cotejaron 16 archivos públicos con el manifiesto, incluida la descarga sin conexión. Las dos entradas directas devolvieron la revisión publicada.
- En la siguiente versión local pasaron 114 pruebas Node. La matriz de `tests/presidents.test.cjs` seleccionó las 625 parejas, comprobó los dos nombres, las figuras y el lanzamiento del definitivo de J1 con su sonido y, cuando existe, la voz correspondiente. También verificó una repetición de Correa contra Moreno tras restaurar el guardado y los dos puestos de una sala.
- Revisión de fotogramas con JavaScriptCore y CoreGraphics a 1280 × 720 y 1592 × 720. El arranque local de Godot terminó con código 134 durante el registro de la aplicación de macOS. Se mantiene la validación gráfica de Godot y la ejecución de Android en CI.

- La [prueba nativa del cambio 16edfed](https://github.com/BrokenBulb0/Politifighter/actions/runs/52778302010/job/163360382538) detectó que el estado aislado del examen de reconocimiento corporal omitía el campo `presidents`. Godot detuvo la publicación por errores de acceso al diccionario. Se inicializó explícitamente en falso para los dos luchadores del examen. Pasaron las ocho pruebas portátiles seleccionadas de reconocimiento, perfiles y movimiento.

## 30 de diciembre · Lanzamiento y K.O.

- Verifiqué en Pages el commit `eb2b797`, los hashes de 18 archivos publicados y tres rutas de juego. Revisé las capturas nativas del selector, Correa contra Moreno y Lula contra Bolsonaro. La matriz de 625 cruces abarca las doce selecciones nacionales sudamericanas.
- `node tools/pack_fighters.cjs --check` confirmó dos atlas de 90 poses, de 2048 × 1886 y 2048 × 2014. Revisé secuencias del [cambio de lado](qa/lance.png) y [K.O.](qa/remate.png) en el renderizador portátil. Bajé 15 puntos el pico del arco para despejar el marcador.
- Corregí un salto en la incorporación cuando terminaba antes el movimiento del lanzador. Hice que el control de memoria usara las medidas reales del atlas. Pasaron 117 de 117 pruebas de Node, incluidos 32 remates, agarres en los dos sentidos y duración de los 125 poderes. Estos resultados son del destino portátil. Queda la comprobación de la revisión en Godot y móviles.

## 30 de diciembre de 2026 · 25 luchadores animados

- Se cotejaron los 23 PNG con el paquete de sprites. El comprobador de hojas registró 460 celdas nuevas y 90 por cada luchador clásico. La conversión WebP comprobó 135.713.644 píxeles en 66 imágenes.
- Las 120 pruebas en Node pasaron. Se recorrieron las 625 parejas ordenadas con animación y las mismas 625 en modo de energía, incluidos los espejos. Se comprobaron los extremos de los golpes en ambos sentidos, las cinco técnicas de cada ficha nueva y las repeticiones antiguas.
- Godot 4.8 sin interfaz pasó las pruebas nativas. En 62 enfrentamientos, la comparación con el destino portátil coincidió en 11.721 estados de 151.755 pasos.
- El ejecutable local de Chromium no estaba instalado. La validación real de Chromium, WebKit, Godot 4.4.1 con imagen y los emuladores corresponde al flujo de GitHub Actions. No se usaron teléfonos físicos en esta revisión.

## 31 de diciembre de 2026 · Selección, campaña y presentación

- 124 pruebas con Node. Se abrieron los seis modos desde el menú con los 25 luchadores y se comprobó la identidad de ambos puestos en red. El tutorial se completó con los 25 participantes y los tres perfiles de control.
- Godot 4.8 sin pantalla completó las pruebas nativas y el arranque. Los resultados de los 62 enfrentamientos y 11 721 puntos de control coincidieron con el destino portátil.
- Se revisaron imágenes del menú, la cuadrícula, las seis plazas, los capítulos, la carga de los poderes y el K.O. Se escucharon los finales e inicios de los siete cortes. Se comprobaron el primer gesto, la pausa, la pérdida de foco y las lecturas parciales sin red con el adaptador de pruebas.
- Se validaron el catálogo de 71 fichas y 247 referencias, 21 perfiles regionales, 112 cuadros de efectos y 23 hojas con 460 poses. Quedan pendientes pruebas en teléfonos físicos.

## 31 de diciembre de 2026 · Invitación, 25 biografías y cinco rivalidades

- El catálogo, retratos, siluetas, efectos y empaquetado de Bucaram y Milei pasaron sus verificaciones. Se ejecutaron las 127 pruebas de Node sin fallos, incluidos el rechazo del portapapeles, el intercambio manual, las 21 rutas añadidas y los diez órdenes de los cinco cruces.
- Godot 4.8 sin ventana terminó con cero fallos. Las 62 partidas de paridad coincidieron en 11.721 puntos de control y 151.755 pasos. El ensayo de progreso cubrió las 29 rutas en Godot.
- Un recorrido adicional del motor portátil disparó el poder de cada sello en 25 × 29 × 3 combinaciones, forzando únicamente el resultado de victoria. Las 2.175 combinaciones concedieron el sello. En 24 estados de interfaz se comprobó la posición de los botones y su accesibilidad desde cada selección con las cuatro direcciones. Se revisó la presentación con el dibujante web sobre lienzo local.
- La prueba de música mide qué pista se activa y el volumen programado. Queda escuchar en teléfonos físicos, jugar entre redes distintas y revisar la naturalidad del vestuario y la selección de voces.
- El barrido adicional del plantel completó 625 duelos por parejas, 625 repeticiones con resultado idéntico y 200 ejercicios. Se revisaron 208.573 cuadros de presentación durante el recorrido.
- Tras añadir **Ver K.O.**, las 129 pruebas pasaron en local. Se comprobó también el tramo final en ambas copias de la partida de red con retraso variable. El nuevo barrido produjo 625 fragmentos y 625 repeticiones completas con el mismo resultado que el combate original. El juego ofrece únicamente la pelea completa tras ganar por tiempo. Se validó el ajuste de todos los párrafos de Historia con la función de dibujo del juego.
- Con la carga de efectos retrasada, la sala abre desde el primer cuadro interactivo y devuelve el vals al cerrarse. Las 130 pruebas locales de Node pasaron. Se añadieron tres referencias de archivo para revisar. Los archivos de voz conservan sus versiones anteriores.

## Sala y música · pruebas locales

- 35 países, 71 fichas, 247 referencias, 25 luchadores y seis escenarios. Se validaron 112 dibujos de poderes y 640 poses de combate entre las 25 hojas.
- En Godot 4.8 sin pantalla se cargaron las diez pistas. Las pruebas nativas terminaron sin fallos. La paridad cubrió 62 cruces con 11.721 puntos de control y 151.755 pasos.
- La matriz local verificó música por sede y ronda, 625 combates de CPU, 1.445 cierres por K.O., 625 repeticiones completas, 625 finales y 200 ejercicios. El barrido de navegación recorrió 2.175 combinaciones sin detectar superposición ni controles inaccesibles.
- Dos clientes con el servicio en SQLite en memoria y WebRTC ausente verificaron una invitación, doble toque, recuperación de la plaza, rechazo de un tercero, controles del invitado, pausa, reanudación, 240 pasos confirmados y salida limpia. La preparación de una prueba real de navegador se registra en `tests/browser_rooms.cjs`.
- Se escucharon las fuentes y las diez versiones MP3 con sus empalmes. Quedan por medir los altavoces físicos, la respuesta de dos redes celulares y el regreso desde mensajería en dispositivos reales.
