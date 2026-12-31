# Derechos y procedencia

## Material del proyecto

El titular del proyecto todavía no ha establecido una licencia general para reutilizar el código ni el arte. Esta versión de desarrollo no concede permisos sobre marcas, nombres, derechos de imagen o material de terceros. La obra es una sátira de ficción. La revisión de derechos para cada jurisdicción y canal de distribución sigue pendiente.

| Material | Procedencia y alcance |
|---|---|
| Código GDScript, adaptadores, datos jugables y pruebas | Trabajo original del proyecto. La base editorial partió del catálogo del repositorio |
| Retratos fijos, [ilustraciones de duelo](references/DUEL.md), plazas, icono, logotipo y efectos | Creación original con ImageGen. [Registro de imágenes e instrucciones](references/ART.md). Se conservan los PNG de producción y las coordenadas de recorte |
| Animación de Bucaram y Milei | Adaptación de los dos retratos de la captura aportada por el usuario. [Instrucciones, fuentes y registro de las 20 hojas](references/cels/README.md). Se publican los dibujos derivados y los atlas |
| Animación de los otros 23 participantes | 460 dibujos del paquete Politifighter-Sprites, basados en la lámina de cuerpo entero aportada para el juego. En el repositorio se incluyen las hojas transparentes de combate y sus datos de presentación |
| Fotografías y documentos de referencia | [Fichas y atribuciones](references/ROSTROS.md). Exclusivamente consulta. No se distribuyen como texturas ni dentro de los paquetes |
| Títulos y marcador | Cabildo, familia dibujada para el juego con [su generador](tools/cabildo.py). Las fuentes de sistema y la de reserva del motor dependen del destino |
| Banda sonora | Siete cortes instrumentales originales generados para este proyecto con Sound, sin voces ni grabaciones de terceros aportadas. Mezcla y cortes MP3 en `assets/audio/music/`. |
| Efectos | 147 sonidos propios a 22.050 Hz. Se generan 15 [señales de juego](tools/feedback.py) y 132 [efectos de técnicas y ambiente](tools/foley.py) con síntesis determinista y ruido filtrado. El [grito de tarima](https://www.larepublica.ec/blog/2017/06/17/cientos-personas-acuden-mitin-politico-abdala-bucaram/) sirve como referencia escrita |
| Once impactos y desplazamientos | [Hitokage Production](https://hitokageproduction.com/stock/audio), colección «Melee fight» del [vídeo de demostración](https://www.youtube.com/watch?v=aEbTfF_3QB4). Los sonidos proceden del paquete que facilita su creador para obras con aportación propia. Se recortan y mezclan con transitorios sintéticos en [impacts.py](tools/impacts.py). Se registran enlaces y verificaciones en [impacts.json](references/impacts.json). El archivo de muestras originales queda fuera del juego |
| Grito de «¡Y ahora!» | [Grabación atribuida a Abdalá Bucaram](https://tuna.voicemod.net/sound/ea2cb320-c5f8-411d-b42b-0372b940a512) publicada por ParametricPhaserSquare7972. El responsable del proyecto confirmó el permiso para usar el fragmento. Se conservan 1,41 s a tono y velocidad originales. [Datos de procedencia](references/voice.json) y [recorte](tools/voice_clip.py). El permiso indicado no se extiende a otras grabaciones ni concede derechos de reutilización a terceros |
| Otras voces de archivo | Créditos, contexto, enlaces de origen y condiciones individuales en el [registro de grabaciones](references/VOICES.md). Los extractos conservan sus licencias. No se modifican las palabras, la velocidad ni el tono |
| Vídeo y capturas | Grabaciones del proyecto. En el vídeo se mezclan los eventos sonoros de dos duelos simulados. No hay metraje de otros juegos |

## Motor y construcción

**Godot Engine** se distribuye bajo la [licencia MIT y los avisos de autoría de Godot](https://godotengine.org/license/). En **Ajustes → Créditos** se indica el enlace a la licencia. Consultar [los avisos de las bibliotecas de Godot 4.4.1](https://github.com/godotengine/godot/blob/4.4.1-stable/COPYRIGHT.txt) y la [guía de atribución del motor](https://docs.godotengine.org/en/4.4/about/complying_with_licenses.html) para los paquetes nativos.

Los adaptadores de Apple utilizan los marcos de sistema de cada plataforma. El destino web ligero se genera desde el código del proyecto. [Sharp](https://github.com/lovell/sharp) se usa al preparar el arte de distribución, [fontTools](https://github.com/fonttools/fonttools) al construir la tipografía, [Playwright](https://github.com/microsoft/playwright) en pruebas, [FFmpeg](https://ffmpeg.org/legal.html) al grabar y [bundletool](https://github.com/google/bundletool) al validar el paquete Android de ensayo. Los ejecutables de estas herramientas no se incluyen en el juego.

Antes de la distribución comercial revisar atribuciones de cada versión de las plantillas, contratos de publicación, derechos de imagen, marcas y condiciones de los recursos que se incorporen después de esta revisión.

## Selección sudamericana y álbum de consulta

Los dibujos originales y descargas de diciembre de 2026 tienen su [registro de instrucciones](references/ART.md). El [inventario de imágenes](references/PORTRAITS.json) guarda procedencia, descripción de encuadre y huella de 247 archivos de consulta. Los créditos y permisos aplicables a esos originales deben revisarse en cada publicación. El repositorio y Pages publican enlaces a las fuentes. La copia local de investigación se excluye de los paquetes públicos. No distribuir ese ZIP como parte del juego.

El [archivo de audio](references/VOICES.md) identifica las voces reales y el uso de cada recorte. Verificar la cadena de derechos para publicación comercial, especialmente el permiso comunicado por el responsable para Bucaram y los archivos con declaraciones de dominio público del depositante. Las locuciones se oyen como fragmentos históricos en un combate ficticio. Los efectos de los 105 movimientos regionales se sintetizaron con [foley.py](tools/foley.py).
