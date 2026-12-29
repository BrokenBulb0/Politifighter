# Control de calidad

[Registro cronológico](TEST_LOG.md) · [Pruebas en GitHub](https://github.com/BrokenBulb0/Politifighter/actions/workflows/verify.yml) · [Capturas de la compilación publicada](https://brokenbulb0.github.io/Politifighter/capturas/)

## Protocolo reproducible

```sh
python3 tools/check_roster.py
python3 tools/feedback.py --check
python3 tools/build_web.py
node --test tests/*.test.cjs tests/combat.cjs tests/application.cjs
bash tools/native.sh --test
node tools/balance.cjs 96 9
node tools/balance.cjs 96 500
```

- El catálogo debe conservar los 35 códigos ISO, 71 identidades distintas, tres entradas de Ecuador y correspondencia de nombres, técnicas y comandos con el primer lote.
- Las pruebas del simulador incluyen cambio de lado, contactos simultáneos, prioridad, agarres, defensa, antiaéreos, congelación, cancelación, reloj, KO, tiempo y repetición. La ejecución de Godot debe salir con cero fallos. Comparar sus 16 cruces con el destino portátil cada vez que cambien los datos o el traductor. El guion nativo compara los estados intermedios de los dos adaptadores y debe rechazar diferencias aun con idéntico resultado.
- En [Actions](../.github/workflows/verify.yml), Chromium y WebKit recorren el juego bajo un subdirectorio con Playwright. El caso de tres contactos usa el canal de entrada de Chromium. El adaptador de pruebas aisladas simula DOM, teclado y mando. El guion de iOS utiliza eventos sintéticos dentro de WebKit. Android recibe los toques por el sistema operativo del emulador.
- Comparar capturas de Godot con las de navegador. Comprobar que los retratos permanecen fijos, que las técnicas se diferencian por forma además de color, que los indicadores no quedan ocultos por el nombre o el destello del súper y que se puede leer el HUD a 667×375.
- Para los retratos seguir [el protocolo sin nombres](CHARACTER_LIKENESS.md). Un test del código de navegación no acredita el parecido.

## Muestreo de equilibrio

Se conservan [96 semillas desde 9](qa/balance/final96.json) y [96 desde 500](qa/balance/independent96.json). Cada muestra cubre 12 parejas ordenadas, tres niveles de dificultad y 3.456 duelos. Las cifras son el porcentaje de victorias de la fila. Cada cruce distinto suma 1.152 partidas al intercambiar lados. Se excluye el espejo.

| Contra | Bucaram | Milei | Correa | Moreno | Global |
|---|---:|---:|---:|---:|---:|
| Bucaram | — | 48,87 % | 53,39 % | 51,30 % | 51,19 % |
| Milei | 51,13 % | — | 45,75 % | 51,13 % | 49,33 % |
| Correa | 46,61 % | 54,25 % | — | 54,51 % | 51,79 % |
| Moreno | 48,70 % | 48,87 % | 45,49 % | — | 47,69 % |

La CPU completó 6.912 duelos. Hubo 15 rondas empatadas y ninguna decidida por tiempo. Para la siguiente revisión interesan la capacidad del escudo para responder a la onda de Correa y el margen de castigo que deja la motosierra de Milei. Separar las decisiones de la CPU de problemas de daño, velocidad o alcance al revisar los resultados.

### Revisión con agarres diferenciados

Se repitieron las dos muestras con la misma selección de rivales y dificultades. [Primer grupo](qa/balance/grapples96.json) y [segundo grupo](qa/balance/grapples-independent96.json) suman 18.910.095 pasos, 17.278 rondas, nueve empates de ronda y ningún tiempo agotado.

| Contra | Bucaram | Milei | Correa | Moreno | Global |
|---|---:|---:|---:|---:|---:|
| Bucaram | — | 50,17 % | 53,21 % | 50,61 % | 51,33 % |
| Milei | 49,83 % | — | 46,09 % | 49,39 % | 48,44 % |
| Correa | 46,79 % | 53,91 % | — | 54,25 % | 51,65 % |
| Moreno | 49,39 % | 50,61 % | 45,75 % | — | 48,58 % |

Al comparar empujes con 192 semillas adicionales desde 1300, Milei pasó de 45,1 % a 46,0 % en el global y de 42,3 % a 42,9 % contra Correa. El global de Correa subió de 52,9 % a 53,2 %. [Configuración inicial de empujes](qa/balance/grapples-baseline192.json) y [configuración elegida](qa/balance/grapples-holdout192.json). La mejora en el cruce entre Milei y Correa resultó menor en esta muestra. Revisar la entrada ante un proyectil, el riesgo de un agarre fallido y la defensa en esquina en sesiones con personas antes de cambiar el daño.

## Prueba física abierta

Registrar modelo, sistema operativo, navegador o paquete, tamaño útil, frecuencia de pantalla, perfil y revisión. Hacer primero una ronda sin instrucciones, una con el tutorial y diez minutos de combate. Repetir conectado a corriente y con batería, sin recoger identificadores personales.

| Prueba | Comprobar y anotar |
|---|---|
| Pulgares | Facilidad para alcanzar P, K, S, G, X y pausa con ambas manos. Anotar toques equivocados sobre el total y registrar si hay fatiga |
| Combinaciones | Ocho direcciones, salto con ataque, guardia baja, agarre, cuatro especiales, carrera y súper. Repetir con modo zurdo y palanca flotante |
| Interrupciones | Retirar un dedo fuera del control, recibir una llamada, cambiar de app, desconectar un mando y girar dos veces. No deben quedar entradas activas |
| Personalización | Mover, redimensionar, ajustar transparencia, zona muerta, separación y vibración. Reiniciar y comparar con los valores guardados |
| Carga y fluidez | Medir inicio frío, carga posterior, memoria, calentamiento, tiempos entre cuadros y retraso de la entrada hasta el primer cambio visible en los cuatro niveles de calidad |
| Accesibilidad | Legibilidad con poca luz, volumen, textos, reducción de efectos, cámara frontal, bordes seguros, contraste y visibilidad de ambos poderes en las esquinas |

El objetivo es mantener 60 FPS en equipos compatibles. El contador interno y los tiempos observados en un servidor o simulador no sustituyen esta prueba.

## Riesgos abiertos

Quedan pendientes los dispositivos físicos, la audición de la mezcla con música, las pruebas independientes de parecido, la revisión de las traducciones y la comprobación de firmas de distribución. Mantener cada incidencia con contexto, reproducción, revisión en que se encontró y evidencia de su cierre en el registro de pruebas.

## Comprobar una distribución en el teléfono

Desde el navegador se puede abrir [la prueba táctil](https://brokenbulb0.github.io/Politifighter/?controles). En el juego está en Ajustes, Pantalla táctil, Probar controles. La sesión usa las posiciones, tamaños y zona muerta guardados. Recorre la palanca sin levantar el dedo. Suelta entre instrucciones. Al final pulsa pausa y anota los resultados antes de salir.

Los contactos sin asignación incluyen un toque fuera de las zonas activas o un segundo dedo sobre un botón ocupado. El contador de otros botones incluye pulsaciones de botones ajenos a la tarea. El máximo simultáneo corresponde a contactos activos sobre controles, incluidos los que sostienen la palanca. Las cifras sirven para observar una sesión y contrastar la percepción del jugador. Determinar qué fue accidental requiere preguntárselo a la persona. El juego no guarda ni transmite las muestras.

## Prueba regional

Abrir la [selección completa](https://brokenbulb0.github.io/Politifighter/?sudamerica), elegir dos filas y columnas diferentes, entrar en entrenamiento y regresar al título. Revisar las fórmulas de contacto en técnicas con varios impactos, cruce de lados, bloqueo y cancelación. Verificar en la [galería de Uruguay](https://brokenbulb0.github.io/Politifighter/?galeria=mujica) que la identidad sigue oculta durante la prueba de perfiles. Comprobar que el [archivo de fuentes](https://brokenbulb0.github.io/Politifighter/referencias/#ury-1) admite búsquedas sin tildes y que cada publicación conserva su pie.

Ni la revisión automática de recortes ni las respuestas autodeclaradas constituyen la aceptación de parecido. El registro de riesgo incluye los móviles físicos, accesibilidad, música integrada, voces restantes, derechos de publicación comercial y evaluación independiente de los encuentros.
