# Combate · Sesión extraordinaria

Una urna parlante pide la palabra y consigue que se suspenda la gravedad. Se pueden enfrentar dos de los 25 luchadores en cada plaza, incluso dos versiones del mismo personaje. Si se eligen poderes invitados, el marcador muestra su procedencia bajo la barra del luchador. Las marcas bajo sus pies indican el bando, la curva iluminada muestra la defensa y la estela indica de quién viene cada ataque. La posición del luchador determina el alcance, el salto y el contacto. Las facultades, enfrentamientos y diálogos de la plaza son ficticios.

## Duelo

- Gana quien suma dos rondas. Cada una empieza con 1.000 de vida y 99 segundos de reloj de simulación. Un empate repite la ronda sin conceder punto. El medidor se conserva entre rondas. El súper gasta 100 al iniciar, incluso si falla.
- El salto permite cambiar de lado. Hacia atrás o G protege de medios y altos. Agacharse con guardia cubre bajos y medios. Ni el salto ni el desplazamiento rápido permiten bloquear. Un toque preciso de G reduce el bloqueo a cuatro pasos. Los especiales bloqueados pueden desgastar la vida hasta dejar un punto.
- P + K inicia un agarre corto o su escape. Hay siete pasos de margen para responder. Un agarre válido atraviesa la guardia y las posturas de contraataque. No se agarra a un rival en el aire ni aturdido.
- Dos pulsaciones laterales en un intervalo máximo de 12 pasos inician una carrera de 10. La retirada rápida y ciertos antiaéreos se benefician de invulnerabilidad inicial. Los comandos se almacenan seis pasos. Durante una pausa de impacto las nuevas entradas se leen sin consumir ese margen.
- Las colisiones se calculan antes de aplicar las dos respuestas cuerpo a cuerpo. Si dos ataques contactan a la vez se compara potencia. A igual potencia pueden intercambiar daños. El impacto ordinario detiene la acción de 6 a 11 pasos según la potencia, dentro del límite de 12.
- Se puede cancelar un golpe conectado en otro de potencia mayor o en un especial durante su ventana. El súper puede cancelar ataques compatibles. El daño del combo pierde 13 puntos porcentuales por impacto hasta un mínimo del 44 %. Un golpe contra la preparación rival recibe una bonificación. Los ataques al aire fallidos tienen recuperación.

## Entradas

| Acción | Casual | Clásico |
|---|---|---|
| Puño o patada | P o K. Repite al conectar para aumentar la fuerza | P / MP / HP y K / MK / HK |
| Medio y fuerte | Adelante o atrás más P o K | Botón de la fuerza deseada |
| Aéreo, bajo | P o K al saltar o agacharse | Igual |
| Especial neutro | S | 236P |
| Especial hacia el rival | Adelante + S | 214P |
| Especial de retroceso | Atrás + S | 214K |
| Antiaéreo | Abajo + S | 623P |
| Definitivo | X con medidor lleno | 236236P o X |
| Agarre o escape | P + K o botón A opcional | P + K o entrada de agarre |
| Provocación | T opcional | T o botón de gesto |
| Defensa | G o atrás | G o atrás |

La notación numérica mira al rival. 2 es abajo, 6 adelante, 4 atrás, 1 y 3 las diagonales inferiores. Los botones S y X siguen disponibles en clásico. El perfil personalizado guarda mapa de teclas, mando y distribución táctil. Los perfiles convergen en la misma tabla de daño, tiempos y costes.

## Lectura del primer lote

| Participante | Idea de juego | Respuesta rival |
|---|---|---|
| [Abdalá Bucaram](../assets/fighters/ecu-1/README.md) | Alterna un paso de engaño, un deslizamiento bajo y la respuesta del micrófono. ¡Y ahora! lanza una onda de pulsos musicales | Esperar la finta, agacharse ante el barrido o acercarse para agarrar durante la postura de respuesta |
| [Javier Milei](../assets/fighters/arg-1/README.md) | Avanza rápido y presiona a corta distancia. La motosierra de luz conserva una zona activa prolongada | Provocar un fallo y castigar la recuperación. La tormenta deja 42 pasos de recuperación |
| [Rafael Correa](../assets/fighters/ecu-2/README.md) | La onda recorre la plaza. El enlace acerca al rival y el megáfono cubre el aire. El influjo suspende la energía alcanzada durante 30 pasos antes de descargar | Bloquear el influjo o retroceder más allá del alcance. Saltar la onda cuando el megáfono esté ocupado |
| [Lenín Moreno](../assets/fighters/ecu-3/README.md) | La energía de la silla utiliza impulsores, pistones, giro bajo y escudo. La plataforma amplía el alcance de los normales durante 360 pasos activos | Alternar alturas, evitar el giro bajo y usar agarres contra la postura de escudo |

En [league.json](../data/league.json), la primera línea de campos fija el significado de cada columna. Por ejemplo, el puño ligero tiene 5 pasos de preparación, 3 de actividad y 9 de recuperación. El panel de entrenamiento permite inspeccionar las fases y la ventaja final. La velocidad de reproducción y el modo de un solo paso no cambian esos valores.

## Ensayos individuales

Desde **Técnicas → Poderes** se puede escoger una de las veinte pruebas, incluso desde una partida en pausa. Primero se ve la entrada sobre los controles. Después el juego restablece la posición y entrega el control. Para un contraataque se debe interceptar un puño y para un antiaéreo se debe alcanzar al rival durante el salto. La franja turquesa marca cuándo dar la orden. El ejemplo y el intento usan los mismos tiempos que la partida. Probar [el ejemplo de Correa](https://brokenbulb0.github.io/Politifighter/?ensayo=correa-5) o [la guía de Moreno](https://brokenbulb0.github.io/Politifighter/?tecnicas=moreno).

## Modos

El tutorial reinicia cada lección con distancias y energía adecuadas. El versus local asigna un mando único al segundo jugador si el primero usa la pantalla del teléfono. La CPU elige entradas con un intervalo de reacción dependiente de la dificultad. En el arcade, el rival y la plaza cambian a lo largo de tres duelos con textos y cierre propios. La galería separa historia y ficción, y la prueba ciega oculta las pistas de identidad. La campaña completa y las salas en red siguen en [la hoja de ruta](ROADMAP.md).
