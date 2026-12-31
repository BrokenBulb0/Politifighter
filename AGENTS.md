# Mandato de desarrollo de POLITIFIGHTER

Construir un juego original de lucha arcade 2D de sátira política panamericana. Usar Godot 4 y GDScript. Evaluar un cambio de motor solo si aporta una mejora demostrable. Mantener la simulación determinista a 60 Hz. Usar las referencias arcade para estudiar fluidez, claridad e impacto. Crear arte, interfaz, audio y código originales.

## Orden de trabajo

1. Leer la documentación del proyecto, [ROSTER.md](ROSTER.md) y [data/roster.json](data/roster.json). Verificar con `python3 tools/check_roster.py` los 35 países soberanos, las 71 fichas, el mínimo de dos dirigentes por país y los tres de Ecuador.
2. Revisar el estado del repositorio y el último despliegue. La escena de inicio es `scenes/boot.tscn`. La simulación vive en `src/combat`, la entrada en `src/input`, la presentación en `src/view` y los repertorios en `data/league.json`.
3. Mantener jugables Bucaram contra Milei, la CPU, el entrenamiento y el versus local. Resolver fallos de controles y colisiones antes de ampliar la plantilla. Conservar las pruebas de determinismo, historial, accesibilidad, localización y guardado.
4. Priorizar Sudamérica completa, incluidos Guyana y Surinam. Permitir como mínimo 25 elecciones en los doce países. Extender el mismo criterio a Latinoamérica y Estados Unidos. Incorporar el resto del continente por lotes con arte, referencias y movimientos propios. Evitar personajes genéricos o especiales clonados.
5. Ejecutar el juego, revisar imágenes y audio, corregir fallos y exportar los destinos viables. Actualizar [CHANGELOG.md](CHANGELOG.md), [arquitectura](docs/ARCHITECTURE.md), [pruebas](docs/TEST_LOG.md) y [plan de producción](docs/ROADMAP.md). Hacer commits coherentes. Documentar qué se pudo comprobar y qué sigue pendiente.

## Prioridades aprobadas para la siguiente entrega

- Dar acceso a **Invitar a un amigo** desde Inicio y Versus. Mostrar el intercambio privado, la vigencia del enlace y los errores de conexión. Exigir que ambos confirmen antes de combatir. Mantener la CPU y el juego en el mismo dispositivo.
- Ordenar Inicio en Historia, Arcade, Versus, Entrenamiento y Ajustes. Agrupar tutorial y técnicas con la práctica. Mantener el historial al alcance, las 25 elecciones desde el inicio en cada modo y cualquier premio opcional limitado a lo cosmético.
- Diseñar una campaña por protagonista, con fecha, lugar, fuentes de cada titular y desenlace ficticio identificado. Dejar que el jugador elija su luchador y la biografía por separado. Escribir presentaciones, objetivos y motivos musicales para cada rivalidad. Distinguir adversarios históricos de cruces imaginarios entre épocas.
- Crear dos escenarios vivos por país como mínimo. Revisar referencias locales, público, ambiente, lectura de ataques y rendimiento móvil. Mantener el pixel art coherente entre retratos, combate y fondos.
- Definir estilo, distancia, riesgo, contrajuego y hábitos de CPU para cada luchador. Afinar combos, cancelaciones, defensa aérea y repetición del K.O. Medir equilibrio, respuesta táctil y legibilidad con movimiento reducido y sin sonido.
- Seguir los [pendientes de vestuario y audio](docs/ROADMAP.md) y la [selección de audios por personaje](docs/PODERES.md). Dar a Milei un atuendo principal fiel a sus apariciones públicas. Revisar la música al entrar y volver al menú, la mezcla dinámica de combate y cada poder de cada luchador. Buscar momentos absurdos y memorables, con la inmediatez de «¡Y ahora!» de Bucaram. Cada voz de poder debe proceder de una intervención real del propio luchador. Verificar palabras, contexto y permiso antes de incorporar una voz. No añadir relator, diálogos inventados, imitaciones ni voces sustitutas. Si falta un corte apto, dejar el efecto del poder y anotar la búsqueda pendiente.
- Queda excluido el punto 4 de la propuesta, **La Cumbre**. No incorporar su modo de estrategia ni sus sistemas de gestión geopolítica.

## Identidad de los personajes

- Leer [la guía de parecido](docs/CHARACTER_LIKENESS.md). Documentar época, silueta, anatomía, rostro, gesto, vestuario, fuentes y licencias. El [archivo visual](references/FOTOS.md) identifica a los 71 dirigentes. Las fotos de estudio permanecen en `builds/referencias/`. Publicar solo los enlaces de consulta. Revisar el reconocimiento sin nombres y mantener abierto el control humano mientras falte evidencia.
- Cada puesto se elige por separado. Respetar la identidad desde la previa hasta la victoria, el registro y la repetición. La selección principal muestra a los presidentes elegidos. Solo **Prestar poderes** puede separar al luchador del titular de la técnica y debe acreditar a ambos. Conservar las repeticiones antiguas.
- En duelo de poderes, las figuras completas permanecen fijas en sus puestos y el jugador dirige su energía. Mostrar con precisión alcance, impactos, bloqueos y contraataques. Distinguir los dibujos fijos del combate corporal animado. Para animar figuras públicas utilizar material visual aportado por el usuario.
- En [actors.gd](src/view/actors.gd), Bucaram y Milei parten de la captura y los otros 23 luchadores de la lámina de cuerpo entero aportada por el usuario. Conservar [las fuentes de animación](references/cels/README.md). Si cambian hojas o anclas, regenerar con `node tools/pack_fighters.cjs` y comprobar con `--check`. Revisar apoyos, contacto, cambios de lado, expresiones, agarres y remates.
- Bucaram lanza una onda original a dos manos con su grito de archivo «¡Y ahora!». Milei usa una motosierra de energía. Conservar General Ancap como variante al preparar su vestuario realista. Correa controla el espacio con Influjo Psíquico. La silla tecnológica de Moreno aporta propulsión, escudos, giros, hidráulica y Protocolo Presidencial X. La animación de la silla utiliza su propia hoja de combate.
- Conservar las particularidades de cada luchador. Revisar cuatro especiales, definitivo, agarre, antiaéreo y respuesta de la CPU. Dar tiempo a la anticipación y al desenlace de los poderes. Hacer legibles la captura, el lanzamiento, la caída y el escape. Dar cámara lenta al golpe de K.O. y respetar el ajuste de movimiento reducido.

## Sonido, música y procedencia

- Mantener la sátira transversal y fantástica, sin propaganda, violencia gráfica, estereotipos nacionales, raciales o religiosos, acusaciones falsas ni citas inventadas. Separar los hechos documentados de la ficción. Investigar biografías, entornos y sonidos con fuentes.
- Usar solo voces de archivo autorizadas, con procedencia, frase, marcas de tiempo y estado de derechos registrados en [el inventario de voces](references/VOICES.md). No crear ni clonar voces. Si falta la voz de un político, indicarlo y conservar su efecto propio.
- Preparar música original de 8 bits para **PRESS START** con un bucle de 15 segundos, vals para el menú, un tema de combate según el país del rival y una celebración al completar Arcade. Dar a Argentina un arreglo de cumbia villera. Evitar copiar melodías, grabaciones o arreglos protegidos. Mantener independientes los niveles de música, voces, público y efectos. Comprobar bucles, cambios de pista, pausa, pérdida de foco y reproducción sin conexión.

## Pruebas y publicación

- Seguir [el protocolo de QA](docs/QA.md). Verificar inventarios con `python3 tools/portraits.py`, `node tools/measure_guards.cjs` y `node tools/measure_bursts.cjs`. Construir con `python3 tools/build_web.py`. Ejecutar `node --test tests/*.test.cjs tests/combat.cjs tests/application.cjs`. La matriz de [presidentes](tests/presidents.test.cjs) debe cubrir todas las parejas en ambos órdenes, incluidos los duelos espejo.
- Comparar los mismos cruces en Godot y el destino portátil. Probar móvil desde el primer ciclo, con pulgares, multitáctil, áreas seguras, teclado y mando. Comprobar desconexiones, personalización, pausas y reanudación. Registrar por separado mediciones de navegador, emulador y dispositivos físicos.
- La red depende de la simulación determinista. Al modificarla, verificar corrección de entradas, pausas simultáneas y resultado en ambos puestos. Excluir códigos de invitación y datos de red de capturas y registros.
- Mantener la ruta de proyecto `/Politifighter/`, las entradas directas y el uso sin conexión. Verificar el flujo de GitHub Actions, la revisión de `release.json` en Pages y los archivos publicados. No confundir un commit con un despliegue confirmado.
- No subir credenciales ni claves de firma. Los productos generados permanecen en `builds/` y `.godot/`. Guardar las evidencias elegidas en `docs/qa/` y `docs/media/`. Etiquetar los prototipos y los recursos pendientes. Nunca declarar una prueba realizada sin evidencia.
