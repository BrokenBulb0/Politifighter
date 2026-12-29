# Compilar y publicar

La [web jugable](https://brokenbulb0.github.io/Politifighter/) se publica desde [el repositorio](https://github.com/BrokenBulb0/Politifighter) en el subdirectorio con P mayúscula. La web y los binarios de prueba son destinos diferentes.

## Requisitos locales

| Destino | Herramientas y artefactos |
|---|---|
| HTML autónomo y PWA | Python 3.10 o superior. Node 20 o superior para pruebas. Se genera `builds/Politifighter.html` y el árbol relativo `builds/web/` |
| Godot nativo | Godot 4.4.1 estable y sus plantillas de la misma versión. `GODOT` permite indicar la ruta del editor. El preset Web nativo utiliza WebAssembly y WebGL 2.0, según la [guía del motor](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_web.html) |
| Android | Java 17, SDK de Android, platform-tools, build-tools y plataforma 34 para la comprobación local, clave de depuración y plantillas. Consultar la [exportación de Godot 4.4](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_android.html) |
| Aplicaciones de Apple | Mac con Xcode, Swift, Clang y SDK de dispositivo y simulador. Las envolturas de WebKit de [macOS](../packaging/macos) e [iOS](../packaging/ios) empaquetan el destino portátil sin servidor |
| Vídeo de muestra | macOS con Swift, CoreGraphics, JavaScriptCore, FFmpeg, Python y Node. `bash tools/capture.sh` vuelve a simular dos duelos y valida la decodificación del resultado |

```sh
python3 tools/check_roster.py
python3 tools/movebook.py
python3 tools/feedback.py --check
python3 tools/build_web.py
node --test tests/*.test.cjs tests/combat.cjs tests/application.cjs
bash tools/native.sh --test
bash tools/native.sh
```

La última orden crea `builds/native/linux/Politifighter.x86_64`, `builds/native/windows/Politifighter.exe` y `builds/native/web/index.html` con sus dependencias. Desde macOS genera también `builds/native/mac/Politifighter.zip`. El resultado de exportación por sí mismo no demuestra que un binario haya arrancado.

Para empaquetar el arte web en WebP sin pérdida se puede usar Sharp 0.34.5 instalado en un directorio de herramientas. En macOS o Linux se prepara así.

```sh
npm install --prefix builds/deps --no-audit --no-fund --ignore-scripts sharp@0.34.5
NODE_PATH="$PWD/builds/deps/node_modules" PF_WEBP=1 python3 tools/build_web.py
```

Las dos variantes comprueban el mismo catálogo. Si se actualizan las tablas de tiempos, ejecutar `python3 tools/movebook.py --write`, revisar las fichas y confirmar que pasan las pruebas. Para jugar sin un servidor se abre el HTML autónomo. La caché instalable requiere el sitio servido por HTTPS o un servidor de pruebas en localhost.

## Android

Con el SDK y la clave de desarrollo ya configurados en el editor, `PF_ANDROID=1 bash tools/native.sh` genera `builds/native/android/Politifighter.apk` de depuración con ARMv7 y ARM64. El identificador configurado es `io.github.brokenbulb0.politifighter`. La clave del servidor de integración es efímera. APK instalados con claves distintas no son actualizaciones compatibles. Preservar los datos de una instalación de prueba antes de cambiar de clave.

[ci_android.sh](../tools/ci_android.sh) verifica el APK, comprueba el identificador y las ABI, y descarga una versión fijada de bundletool con suma esperada. [android_bundle.py](../tools/android_bundle.py) convierte los recursos del APK de prueba a formato proto con aapt2, arma el módulo base y ejecuta la validación de bundletool. El resultado `Politifighter-debug-unsigned.aab` está sin firmar, derivado de la plantilla de depuración y destinado al control estructural. El APK x86_64 tiene un preset independiente para CI. Solo esa variante incluye trazas de pantalla.

Para una publicación real se requiere una compilación de lanzamiento desde el preset Android AAB con la plantilla Gradle, revisar el nivel objetivo vigente, fijar un código de versión y configurar la clave de carga del propietario y la cuenta de Play Console. [Generar paquetes desde la línea de comandos](https://developer.android.com/build/building-cmdline) y [firmar una aplicación Android](https://developer.android.com/studio/publish/app-signing) describen el flujo de distribución. No guardar las claves o contraseñas en Git.

## Apple

```sh
bash tools/macos.sh
bash tools/ios.sh
```

- El paquete `builds/Politifighter-macOS.zip` contiene una aplicación universal x86_64 y arm64 con firma local. Para distribución externa revisar [Developer ID y notarización de Apple](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution).
- `builds/ios/Politifighter-simulator.zip` contiene una app de simulador universal. [ci_simulator.sh](../tools/ci_simulator.sh) elige un iPhone disponible en el servidor de Apple, inicia el simulador, instala la app y captura tres pantallas. La instrumentación se activa con el argumento de prueba en simulador.
- `builds/ios/Politifighter-device-unsigned.zip` contiene el ejecutable para dispositivo arm64 sin firma. No es un IPA instalable. Para pruebas por TestFlight o publicación, el titular necesita un equipo de Apple Developer, el identificador de aplicación registrado, certificados y perfiles válidos. Revisar la [guía de distribución de Xcode](https://developer.apple.com/documentation/xcode/distributing-your-app-for-beta-testing-and-releases).
- La alternativa de exportar directamente la escena Godot a un proyecto Xcode necesita el App Store Team ID real en el preset. El [exportador de iOS de Godot](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_ios.html) lo exige incluso al exportar solo el proyecto. Ningún identificador ajeno se ha incorporado.

## GitHub Actions y Pages

[verify.yml](../.github/workflows/verify.yml) se ejecuta con solicitudes de cambio, envíos a main y ejecución manual. Las solicitudes de cambio prueban web y Godot sin publicar. Las compilaciones de main añaden la validación del APK en emulador y la preparación de los paquetes Apple con su simulador.

Para Apple se usa [macOS 15 en Apple Silicon](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax#jobsjob_idruns-on). Los binarios universales incluyen arm64 y x86_64. Se prueba en el simulador arm64. Se registra el inicio del proceso y de WebKit antes de comprobar portada, combate, contactos simultáneos, pausa y reanudación. Si el simulador no inicia WebKit, se permite un segundo arranque limpio. Un error de navegación o una prueba fallida detienen la publicación.

Pages exige que pasen la PWA en Chromium y WebKit, Godot y Android. La validación de Apple corre en paralelo y conserva su propio resultado. La galería incluye tomas de iPhone solo si el simulador de esa revisión ha confirmado la reanudación a tiempo. En caso contrario enlaza la ejecución de GitHub Actions. Solo el trabajo de publicación necesita permisos de escritura de Pages y de identidad del despliegue. La fuente configurada en Settings → Pages es GitHub Actions, siguiendo la [guía de flujos de Pages](https://docs.github.com/en/pages/getting-started-with-github-pages/using-custom-workflows-with-github-pages).

La [entrada directa al combate](https://brokenbulb0.github.io/Politifighter/jugar/?combate=bucaram) usa una ruta independiente con el código de la misma revisión incrustado y las mismas imágenes. Permite jugar desde una instalación con los scripts de una versión previa todavía en caché. Para renovar la versión instalada, vuelve al menú y pulsa **Actualizar**.\n\nEl trabajo publica la PWA probada con sus [capturas y vídeo](https://brokenbulb0.github.io/Politifighter/capturas/). Se copian únicamente los PNG previstos, sin los registros de los emuladores. Chromium abre el HTML autónomo con `file:`. El ejecutor WebKit de Linux recibe el mismo contenido de disco mediante `setContent`, porque la navegación a `file:` se bloquea en ese entorno. Ambos deben llegar a la selección sin red, cargar la fuente y evitar toda solicitud HTTP. La [descarga pública](https://brokenbulb0.github.io/Politifighter/descargas/Politifighter-offline.zip) conserva ese mismo archivo. Después contrasta la revisión y las sumas SHA-256 del [manifiesto público](https://brokenbulb0.github.io/Politifighter/release.json). La caché del juego excluye esos medios y el ZIP. Las actualizaciones compatibles se ofrecen desde el menú al detectar una versión nueva. Si se detecta un problema, corregirlo en un commit o revertir el cambio afectado y enviar la revisión a main. Comprobar los [registros del flujo](https://github.com/BrokenBulb0/Politifighter/actions/workflows/verify.yml) y el manifiesto al terminar.

Para saber qué se probó de hecho, consultar [el registro de pruebas](TEST_LOG.md). Cada artefacto de Actions pertenece a una ejecución concreta y tiene retención limitada.

## Colección local de escritorio y móvil

En un Mac con los exportadores configurados, reúne los binarios de la misma revisión ejecutando las instrucciones anteriores para Godot, Android, macOS, el simulador y el dispositivo iOS. Al final genera la web y la colección local desde la raíz de Git.

```sh
GITHUB_SHA="$(git rev-parse HEAD)" python3 tools/build_web.py
python3 tools/package.py
python3 tools/package.py --check
```

Para usar la copia web comprimida, establece también `PF_WEBP=1` con Sharp disponible en Node. El script comprueba la revisión de la PWA, cambios pendientes, antigüedad de los binarios nativos, los módulos portátiles incluidos en las aplicaciones Apple y la integridad de los archivos comprimidos. Produce `builds/index.html` y `builds/packages.json` con los tamaños y sumas SHA-256. Los enlaces son locales. La lista incluye el HTML autónomo, los destinos de plataforma, el archivo fuente y un paquete Git de la rama principal verificable con `git bundle verify builds/Politifighter.bundle`. Una compilación posterior puede sustituir la salida. Repite el empaquetado para renovar las sumas.
