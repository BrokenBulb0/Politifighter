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
Sátira transversal, sin propaganda, sin atribuir delitos inventados ni citas falsas. Ataques fantásticos no gráficos; no representar violencia real. Investigar biografías y referencias con fuentes y registrar licencias. No estereotipos nacionales, raciales o religiosos. No usar voz clonada; actuación caricaturesca original. Separar hechos documentados de ficción. Mantener CHANGELOG y decisiones técnicas. Si faltan assets, etiquetarlos como pendientes y continuar con prototipos explícitos.


## Requisito prioritario de personajes
Leer docs/CHARACTER_LIKENESS.md. Fidelidad facial y corporal obligatoria para los 71 luchadores. Ecuador tiene tres personajes. Correa usa Influjo Psíquico y Moreno combate desde una silla tecnológica ficticia con animaciones propias. No aprobar sprites genéricos.
