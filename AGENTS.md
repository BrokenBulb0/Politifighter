# Mandato maestro para la IA desarrolladora
Construye POLITIFIGHTER como juego original de lucha 2D arcade. Usa Godot 4.x y GDScript como decisión inicial reversible. No copies sprites, música, interfaces ni código de Street Fighter o Dragon Ball. El ataque de Bucaram es una onda energética original a dos manos con su grito «¡Y ahora!». Milei tiene estética ficticia General Ancap y motosierra de energía no realista.

## Orden de ejecución
1. Lee docs y data/roster.json; valida 35 países y al menos dos líderes por país.
2. Crea project.godot, escena de prueba, controlador de entrada, simulación fija a 60 Hz, hitboxes y hurtboxes, estados, cámara y HUD.
3. Vertical slice: Bucaram vs Milei, escenario original, entrenamiento, versus local y CPU. No avanzar si los controles o colisiones fallan.
4. Agrega personajes por lotes regionales con movimientos únicos; no considerar terminado un personaje con sprites provisionales o especiales clonados.
5. Implementa arcade, selección, dificultad, accesibilidad, localización y guardado. Multijugador online solo tras validar simulación determinista; rollback como objetivo posterior.
6. Ejecuta pruebas, exporta build y registra resultados reales. Nunca afirmar que se probó algo sin evidencia.

## Reglas
Sátira transversal, sin propaganda, sin atribuir delitos inventados ni citas falsas. Ataques fantásticos no gráficos; no representar violencia real. Investigar biografías y referencias con fuentes y registrar licencias. No estereotipos nacionales, raciales o religiosos. Usar solo voces de archivo con autorización y procedencia registrada. No crear ni clonar voces. Separar hechos documentados de ficción. Mantener CHANGELOG y decisiones técnicas. Si faltan assets, etiquetarlos como pendientes y continuar con prototipos explícitos.


## Requisito prioritario de personajes
Leer docs/CHARACTER_LIKENESS.md. Fidelidad facial y corporal obligatoria para los 71 luchadores. Ecuador tiene tres personajes. Correa usa Influjo Psíquico y Moreno combate desde una silla tecnológica ficticia con animaciones propias. No aprobar sprites genéricos.

## Estado de la primera versión

La escena principal es `scenes/boot.tscn`. Las reglas compartidas viven en `src/combat`, los comandos en `src/input` y los 25 repertorios en `data/league.json`. Los dos luchadores de `src/view/actors.gd` proceden de los rostros de la captura aportada por el usuario. En la selección principal cada presidente tiene su cuerpo entero fijo y dirige su energía. Mantener la identidad de ambos participantes en la previa, el marcador, el historial y la repetición. Solo el modo explícito de poderes prestados usa el crédito independiente. Conservar [las fuentes de animación](references/cels/README.md). Si cambia una hoja o ancla, ejecutar `node tools/pack_fighters.cjs` y validar con `--check`. Comparar las poses en el suelo, el contacto, el cruce de lado, los remates y el modo de movimiento reducido. Para animar a otras figuras públicas se requiere material visual aportado por el usuario.

El [archivo visual](references/FOTOS.md) documenta los 71 nombres. Los archivos de consulta locales permanecen en `builds/referencias/`, separados de la edición publicada de enlaces. Verificar el inventario con `python3 tools/portraits.py`, las ilustraciones regionales con `node tools/measure_guards.cjs` y los efectos con `node tools/measure_bursts.cjs`.

Para iterar, consultar [arquitectura](docs/ARCHITECTURE.md), [control de calidad](docs/QA.md) y [plan de producción](docs/ROADMAP.md). Al cambiar la simulación, comparar los mismos cruces en Godot y en el destino portátil. Al cambiar el dibujo o los controles, revisar capturas y comprobar teclado, mando, multitáctil, pausas y reanudación. Dejar resultados, limitaciones y fallos en [el registro de pruebas](docs/TEST_LOG.md).

Se generan `builds/`, `.godot/` y los paquetes locales. Los archivos generados para una revisión visual concreta se conservan en `docs/qa/` y `docs/media/`. No subir credenciales ni claves de firma. Al modificar la comunicación entre pares, validar las pausas simultáneas, la corrección de entradas y el resultado en ambos puestos. Excluir códigos de invitación y datos de red de las capturas y los registros. La compilación web debe seguir funcionando bajo el subdirectorio `/Politifighter/`.
