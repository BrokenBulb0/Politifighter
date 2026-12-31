# Salas privadas

[Crear una sala](https://brokenbulb0.github.io/Politifighter/jugar/?sala) · [Instrucciones de juego](../README.md#sala-privada-en-el-navegador) · [Pruebas](TEST_LOG.md)

## Alcance

Dos navegadores con WebRTC pueden jugar en la misma versión web servida por HTTPS o en el servidor local de desarrollo. La página estática de GitHub Pages entrega el juego. Se intercambian manualmente una invitación y una respuesta por un canal elegido por los jugadores. No hay directorio de usuarios ni emparejamiento público. Desde Godot o un archivo local, **Invitar a un amigo** abre la sala web oficial en el navegador. La versión de iOS limita la solicitud al marco principal y a una URL fija. La partida por red se juega en la web y usa los ajustes de ese navegador. Los modos locales se pueden seguir usando sin Internet.

La sala está disponible desde el primer cuadro interactivo del menú, mientras se cargan los efectos de combate. Al elegir personaje se muestran su retrato y definitiva. El botón **Compartir** entrega el enlace de J1 o el código de J2 al selector del dispositivo. El jugador elige el destinatario. **Pegar y conectar** solo solicita el portapapeles tras pulsar el botón. Descarta datos ajenos a la sala antes de copiarlos al campo. Si el navegador rechaza el permiso, queda la entrada manual.

## Datos de conexión

[La interfaz de sala](../web/rooms.js) lee los datos del fragmento del enlace al entrar y limpia la URL. El juego solicita la participación del invitado antes de iniciar la negociación. La invitación vincula versión de las reglas, identificador aleatorio, luchador, asistencia y escenario a una descripción WebRTC. La respuesta debe coincidir en versión, sala, caducidad y escenario. Los enlaces y las respuestas contienen datos de conexión temporales. Se deben compartir con personas de confianza. Un tercero con acceso al canal donde se copiaron podría leerlos. La hora de los dispositivos influye en la validez de los códigos.

El juego [espera a reunir las rutas de conexión](https://developer.mozilla.org/en-US/docs/Web/API/RTCPeerConnection/iceGatheringState) antes de presentar el código. Por defecto crea una conexión con la [lista de servidores ICE](https://developer.mozilla.org/en-US/docs/Web/API/RTCPeerConnection/RTCPeerConnection) vacía. Si cada participante elige Internet, su navegador puede consultar el servidor STUN de [la muestra de WebRTC](https://webrtc.github.io/samples/src/content/peerconnection/trickle-ice/). El rival puede conocer la dirección IP del otro participante. Los dispositivos que necesiten un intermediario TURN pueden quedar sin ruta. [Guía de conexión entre pares y señalización](https://webrtc.org/getting-started/peer-connections).

El juego solamente admite una descripción con un canal de datos, descarta las de audio o vídeo y no abre cámara ni micrófono. Se limpian los campos de intercambio al confirmar, cerrar o abandonar la sala. El juego no envía los códigos a Pages ni los escribe en el historial del juego. El navegador, el portapapeles y el servicio elegido para compartirlos tienen su propia política de conservación. Las credenciales temporales de WebRTC, las direcciones de red y los enlaces completos deben quedar fuera de las pruebas públicas.

## Simulación compartida

J1 inicia el intercambio de confirmación. J2 responde una sola vez tras comprobar que coinciden la versión, el identificador, los puestos, la plaza y las asistencias. Así se admite que el navegador entregue el canal de J2 ya abierto. La previa identifica a los luchadores y el origen de las técnicas invitadas. Ambos jugadores deben confirmar antes de empezar.

- [El canal de datos ordenado y fiable](https://developer.mozilla.org/en-US/docs/Web/API/RTCPeerConnection/createDataChannel) entrega las órdenes de un puesto. Cada cliente lee el perfil de controles de su dispositivo. Los dos puestos conservan por separado su asistencia de combos.
- [La sesión](../src/net/session.gd) acepta secuencias consecutivas y las entrega al [módulo de predicción](../src/net/rollback.gd). Las simulaciones comparan cada 120 pasos un resumen del estado. Es una comprobación de divergencias y no constituye una garantía contra trampas. Se descartan órdenes no válidas, sesiones incompatibles y resultados discrepantes.
- La predicción puede adelantar el dibujo ocho pasos. Al alcanzar el límite se espera y se conserva el primer ataque solicitado. Audio, vibración, registro y repeticiones consumen entradas confirmadas. Los cambios de ronda esperan a que se conozcan los dos comandos. El resultado se registra al recibir el acuse del otro par.
- La pausa requiere la confirmación de ambos para volver. Un jugador puede retirar su consentimiento antes de la reanudación. Interrumpir la sesión durante el combate activa la pausa. La desconexión, una cola [de salida](https://developer.mozilla.org/en-US/docs/Web/API/RTCDataChannel/bufferedAmount) excesiva o 20 segundos sin órdenes durante la lucha pueden cerrar la sala. Las repeticiones de partidas completadas se guardan en el dispositivo igual que en versus local.
- No hay servidor que arbitre el resultado ni reconexión a mitad del combate. Una pérdida de conexión en el último acuse puede dejar resultado confirmado en un solo dispositivo. No se otorgan puntos de clasificación.

## Pruebas reproducibles

Tras compilar, ejecuta `node --test tests/rollback.test.cjs tests/invites.test.cjs`. La primera batería compara estados y repeticiones con retrasos variables. La segunda usa una interfaz y un transporte simulados. Godot vuelve a comprobar el núcleo con `bash tools/native.sh --test`. La verificación completa de navegador incluye [dos contextos Chromium](../tests/browser_rooms.cjs) con WebRTC en una sola máquina mediante `node tests/browser.cjs`. Se debe repetir en dos teléfonos, en redes distintas y con cambios de aplicación durante el combate.
