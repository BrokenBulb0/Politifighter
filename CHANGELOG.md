# Changelog

## 1 de enero de 2027 · Voces y sellos de Historia

- Dos definitivas seguidas dejan oír las dos frases. El subtítulo sigue a quien habla y el sello de Historia se aparta de la última línea.
- Se incluye una prueba que recorre los 150 capítulos en las tres dificultades con entradas normales del juego.

## 1 de enero de 2027 · Idiomas de práctica, Historia y salas

- El tutorial y las acciones de Historia siguen el idioma de los menús. Las dos primeras lecciones indican que debes moverte y saltar.
- Los diálogos de invitación, confirmación, pausa y reconexión usan el idioma local de cada jugador.

## 1 de enero de 2027 · Dos etapas por biografía

- 21 etapas nuevas con fuentes, 63 capítulos y 21 desenlaces de ficción. Los índices de progreso de las versiones anteriores se conservan.
- El luchador elegido demuestra el poder necesario para el sello. La portada reproduce una secuencia de combate. Los enlaces admiten el número de etapa, por ejemplo `?historia=mujica-2`.

## 1 de enero de 2027 · Exhibición y gira de las Américas

- **Ver pelea** ejecuta combates entre CPU. Los botones quedan a los lados de los subtítulos y los golpes bajan de volumen durante las voces. Puedes cambiar de pareja o empezar a jugar en cualquier momento.
- Los 25 luchadores usan sus fotogramas de combate en selección, técnicas y duelo de energía. Las 23 definitivas regionales tienen secuencias propias.
- Se puede cubrir en el aire y enlazar puño y patada en salto tras acertar. Las repeticiones siguen usando sus propias reglas.
- 70 sedes en 35 países, 97 pistas en la radio y dos pasajes por sede. La sala privada admite las doce páginas.
- Las CPU disputan los demás cruces del torneo. El guardado conserva sus resultados.

## 31 de diciembre de 2026 · Música regional y copas

- 24 escenarios con entradas musicales distintas, 33 pistas, selección de música desde Inicio y dos temas de menú.
- Nueva voz «Mudança!» de Lula con crédito del Arquivo da Câmara dos Deputados. Finales recortados en Morales, Bolsonaro, Uribe y García. Compensación por grabación y reducción de música durante las voces. Volúmenes independientes para voces, música, ambiente y efectos.
- Copas, Supervivencia, 12 rivalidades, sedes de campaña y ajustes de reacción de la CPU.
- Selector de idioma para menús en español, inglés, portugués, francés y neerlandés. El archivo conserva las citas originales.
- El acceso de las salas privadas sigue limitado a las seis sedes del servicio desplegado.

- 0.1.0: kit de preproducción y roster conceptual.

## 0.2 — Fidelidad visual y Ecuador
Añadido Lenín Moreno, rediseñado Rafael Correa y establecidos requisitos de parecido físico. Sin sprites ni código ejecutable todavía.

## 0.3.0 · Sesión extraordinaria · versión de desarrollo

- Godot 4.4.1 y destino web generado desde los mismos módulos GDScript. Simulación a 60 Hz, CPU, versus local, arcade de tres rondas narrativas, entrenamiento y tutorial.
- Cuatro ilustraciones estáticas originales en pixel art. Los poderes controlables llevan el micrófono de Bucaram, la motosierra de Milei, el megáfono de Correa y el escudo con turbinas de Moreno. Se retiró la presentación inicial con autómatas.
- Plaza Grande de Quito y Plaza de Mayo de Buenos Aires, con público, fauna, periodistas, vehículo de reparto, luces, banderas, dron y capas de profundidad.
- Mandos, teclado, controles multitáctiles, edición de posición y opacidad, guardado local e historial. Perfil gráfico seleccionable y reducción de efectos.
- Galería y comprobación voluntaria de reconocimiento a ciegas, datos de entrenamiento y tipografía Cabildo dibujada para el proyecto.
- Publicación en GitHub Pages con controles de compilación, comparación de partidas entre Godot y web, verificación de archivos públicos y capturas de los dos destinos.
- Veinte ensayos jugables con ejemplo, ayuda de ejecución, progreso local y retorno al duelo en pausa. Dieciséis dibujos de especiales y cuatro secuencias de energía para los definitivos.
- Repeticiones de los tres últimos duelos, adelanto de fotograma, seis botones clásicos, ajuste de velocidad y datos de ventaja en entrenamiento.
- WebP sin pérdida, actualización incremental de la PWA y comprobación sin conexión. APK y AAB de prueba, simulador de iPhone y emulador de Android 14 en integración continua.
- Se sustituyeron los dos objetos flotantes por cuatro diseños de duelo en guardia. Los dibujos de cuerpo entero permanecen fijos y las técnicas se proyectan desde cada diseño. Las ayudas respetan los rostros y las sesiones de prueba admiten enlaces directos a Quito y Buenos Aires.
- Persisten las limitaciones de animación, audio, validación de dispositivos y firma indicadas en el [plan de producción](docs/ROADMAP.md).

## Contacto y defensa

- Se puede mostrar Agarre y Gesto en la pantalla táctil y guardar su distribución por perfil y mano dominante.
- Cada acierto, bloqueo, defensa perfecta y nube de polvo muestra cuatro dibujos sucesivos. El modo de movimiento reducido conserva la respuesta al contacto y omite el polvo.
- Las 20 técnicas tienen señales de preparación y descarga distintas en Godot, navegador y captura de vídeo. Se diferencia un golpe fuerte de uno ligero y se agregó sonido al aterrizar.
- El alcance visible de los normales y de la plataforma sigue la caja activa. Se añadieron 16 estelas, una prueba anónima de perfiles del duelo y dos recuentos de reconocimiento independientes.

## Laboratorio de entrenamiento

- Se puede retroceder uno o treinta fotogramas en los dos segundos más recientes y repetir la acción con otra entrada. Se restauran la CPU, las cajas, el daño y los efectos del momento seleccionado.
- Godot y la versión portátil comparan todos los datos del combate en cada evento, al cambiar de fase y cada segundo.
- En móviles, las dos plazas aprovechan la superficie bajo los bordes del teléfono y el mando queda en la zona segura. Se reforzó la prueba de regreso al juego en Android y la cobertura de cámara frontal en iOS y web.
- Influjo Psíquico muestra la descarga detrás de los participantes y el enlace entre la palma y la guardia. Los dos perfiles se mantienen visibles.

- Navegación por filas y columnas con palanca, cruceta y teclado. Las teclas repetidas entre jugadores se intercambian y los perfiles antiguos se corrigen al cargar.

- Enlaces de combate con los cuatro participantes. La previa permite combatir, calentar o cambiar selección. El entrenamiento indica la distancia al puño ligero, el momento de encadenar y el nombre de cada técnica.

- La web carga primero la portada o la previa. El combate espera al resto de recursos sin gastar tiempo de ronda. Bajo y medio pueden usar texturas más pequeñas en memoria.

- Prueba táctil adaptada a la distribución actual. Mide direcciones, botones, combinaciones simultáneas y contactos sin asignar. Los resultados permiten ir al editor sin alterar una partida pausada.

- Panel opcional en pausa con FPS, pasos por segundo, tiempos de cuadro y espera entre una pulsación y el siguiente paso de combate.

- Cuatro rótulos ilustrados para el inicio, la salida, el final y el resultado de cada ronda. Los perfiles se dibujan por delante y el movimiento del aviso se puede reducir.

- Salas web mediante invitación y respuesta. Cada jugador elige su luchador y el anfitrión el escenario. Se han incorporado predicción limitada a ocho pasos, pausa compartida, comprobaciones de sincronización y repeticiones con perfiles independientes.

- Cuatro efectos de agarre con sonido, impulso y elevación propios. Atrás más agarre invierte los lados. Se mantienen las repeticiones de la primera versión.
- Doce prácticas nuevas en Técnicas → Básicos. Los 32 ejercicios admiten una demostración y un intento jugable con las reglas del duelo.

- Veinte sonidos para los especiales y definitivos, descarga de energía y seis señales de plaza. El sonido sigue la posición del contacto. El nivel de ambiente se guarda en el dispositivo. El vídeo de los dos duelos tiene sonido estéreo.

- Historia con cuatro portadas ilustradas, dos caminos por protagonista, ocho desenlaces y capítulos con sellos opcionales. Se puede volver a leer el final y repetir los capítulos tras terminar cada ruta.

## 28 de diciembre · Combate corporal y audio de archivo

- Cuatro autómatas con 64 poses en conjunto, desde la guardia hasta la caída. Las ilustraciones de los políticos se mantienen en la selección y el marcador.
- Once sonidos de contacto, desplazamiento y caída con material de Hitokage Production. El primer grito de «¡Y ahora!» se reproduce al empezar la técnica. El nivel de voces se guarda por separado.
- El [ensayo de Bucaram](https://brokenbulb0.github.io/Politifighter/?ensayo=bucaram-5) se inicia con un gesto para abrir el audio del navegador. Actualización del vídeo de dos duelos y de las capturas de juego.

- Archivo sonoro con forma de onda del audio original, crédito, duración, reproducción, acceso al ensayo y enlaces directos por participante. Se añaden recortes de Casa Rosada, Damián Profeta y Voz de América para Milei, Correa y Moreno. Se incluyen subtítulos de voz separados del nombre de cada técnica.

## 28 de diciembre de 2026 · Selección sudamericana

- Selección con 25 participantes de los doce países soberanos de Sudamérica. Ecuador conserva tres. Dos ilustraciones independientes, selección, ficha, perfil anónimo y rival para cada uno.
- 21 autómatas de fantasía adicionales, 105 técnicas especiales nuevas con sonidos propios y obtención de las texturas por pantalla. Las personas aparecen en ilustraciones fijas.
- Archivo de 17 voces reales. Las ocho restantes continúan en investigación. Se conserva cada corte con su fuente y contexto.
- Archivo visual local y edición pública de enlaces para las 71 fichas de los 35 países. Se comprobaron 247 referencias, entre ellas un monumento señalado como tal.
- Controles y formatos de guardado compatibles con la versión de cuatro participantes. Los dígitos del selector de la sala y la simulación aceptan ahora los 25 índices.

## 29 de diciembre de 2026 · Bucaram contra Milei

- Dos luchadores animados a partir de la referencia visual adjunta. Cada uno tiene 81 dibujos de cuerpo entero y cuatro expresiones para el inicio de su definitivo. Se retiraron los autómatas.
- Dos estilos propios y 23 repertorios invitados. El marcador, la selección y el historial identifican quién pelea y qué técnicas eligió. Se conservan 150 técnicas con agarres y 200 ensayos.
- Nuevos extractos de Evo Morales, Fernando Lugo y José Mujica con subtítulos y crédito individual. El archivo alcanza 20 grabaciones.
- Se actualizó el vídeo de muestra, se corrigió la inicialización del duelo en Plaza de Mayo y se añadieron comprobaciones de las hojas de animación, la accesibilidad de los remates y la navegación del selector.

## 29 de diciembre de 2026 · Acceso directo

- Entrada de combate con código independiente de la caché anterior. Comprobación de los atlas de los dos presidentes al publicar. El simulador de iPhone conserva su control de calidad en paralelo.
- Prueba a ciegas de los dos cuerpos con pausa y avance de un fotograma. Los datos de reconocimiento se conservan por separado.
- Archivo de 21 grabaciones con «One clear condition» de la entrevista de Forbes Burnham de 1971.

## 29 de diciembre de 2026 · Puños y patadas en Plaza de Mayo

- La entrada [Bucaram contra Milei](https://brokenbulb0.github.io/Politifighter/jugar/?combate=bucaram-mayo) respeta el lado de cada jugador y la plaza. La versión instalada puede abrir enlaces directos sin conexión. Los lectores de pantalla reciben los dos nombres y el escenario al entrar.
- Los veinte golpes normales fijan los destellos y las estelas a la altura del puño o la bota de cada dibujo. Los efectos se detienen en la guardia. Se conservan el alcance, el daño, las ventanas de bloqueo y las entradas de las repeticiones.
- Se añaden capturas del combate en Buenos Aires y comprobaciones de los cuerpos dibujados por el navegador al abrir los enlaces públicos.

## 30 de diciembre de 2026 · CI

- El trabajo de navegador usa una imagen con Chromium y WebKit ya instalados y conserva los controles de publicación anteriores.

## 30 de diciembre de 2026 · Duelo de poderes

- La opción principal abre los 25 retratos sudamericanos. Cada elección conserva su propia figura completa durante el duelo, con efectos de energía dirigidos por el jugador.
- Las rutas `?vs=correa-moreno-quito` y `?practica=lula-bolsonaro` aceptan parejas libres. Se mantiene el combate animado con Bucaram y Milei y la opción secundaria de prestar poderes.

## 30 de diciembre · Agarre, poderes y final de ronda

- Bucaram y Milei pasan a 90 poses por luchador con preparación, presa, elevación, inversión, caída y recuperación. El escape y el fallo no muestran la presa cerrada.
- Se prolongan el primer plano, la iluminación y la estela de los poderes. Se conservan daño, mando, ventanas de contacto y coste.
- El golpe de K.O. conserva la postura final y ralentiza la caída, las chispas y el ambiente. El final por tiempo y el entrenamiento conservan su ritmo.

## Combate animado de Sudamérica

- Los 25 luchadores se enfrentan cuerpo a cuerpo. Las 23 hojas nuevas suman 460 poses. El juego conserva los atlas de Bucaram y Milei.
- Se puede elegir el modo de energía en la selección y reproducir duelos guardados con su presentación original.
- En la galería, la prueba de cuerpo utiliza la ficha abierta y su rival. Los ensayos y las historias muestran los cuerpos de sus protagonistas.
- El control de publicación comprueba la presencia de las 25 hojas y las sumas de los archivos publicados.

## 31 de diciembre de 2026 · Seis escenarios y selección completa

- Se retiró la Galería. Los seis modos abren los 25 luchadores. La sala privada identifica a cada participante por su retrato y técnica reales dentro del juego.
- Historia incluye cuatro biografías y 24 capítulos. El jugador escoge el luchador independientemente de la cronología. Se conservan los sellos.
- Se incorporaron Guayaquil, Obelisco, Lima y Brasilia, siete temas originales y transiciones entre pantallas.
- Las técnicas tienen carga y descarga animadas. El K.O. incluye acercamiento y cámara lenta, con controles fijos y ajustes de movimiento reducido.

## 31 de diciembre de 2026 · Desafíos privados e historias de Sudamérica

- Inicio agrupa los duelos por tipo y reúne las ayudas de entrenamiento. **Invitar a un amigo** abre la sala con retrato, definitiva y envío privado. La respuesta admite pegado manual y lectura del portapapeles bajo demanda.
- Historia admite 25 protagonistas y 25 biografías, con 29 rutas y 87 capítulos. Se conservan las partidas de las ocho rutas originales. Arcade presenta cinco cruces con un reto que se evalúa aparte del resultado.
- El vals se activa en el menú y la mezcla cambia en el último cuarto de vida y el K.O. Quedan pendientes la revisión de los [cortes de archivo](docs/PODERES.md) y el traje de la toma de posesión de Milei.
- La pantalla de resultados permite repetir el último K.O. y volver a la pelea completa. Se ajustaron cuatro textos de Historia para que quepan antes de los controles.

## Salas por enlace y banda sonora de 8 bits

- Un enlace de J1 permite a J2 elegir personaje y unirse. Ambos confirman. La sala admite entrega por HTTPS y negociación automática de un canal directo.
- Diez bucles instrumentales nuevos. La selección muestra el género de cada plaza. La música sigue la sede y la ronda en combate y repetición. La pausa y el archivo atenúan la mezcla.
