# Registro de pruebas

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
