# Necrófago errante · B · ID 31

**Referencia aprobada por el equipo el 29 de diciembre de 2026 para movimiento, impulso y ataques.** La referencia vigente es el montaje animado en Godot tras las revisiones del brazo, la garra y el contacto.

Al revisar otro enemigo, compara en ambos sentidos cómo frena, carga el peso, golpea y vuelve a guardia. En el Necrófago, el pie sostiene el avance del hombro, el codo sube sobre la cresta y la muñeca conduce las uñas desde arriba. El brazo fracturado sigue el giro por inercia. El gesto debe explicar el impacto incluso sin estela. Adapta esa secuencia a la anatomía, el arma y el peso de cada rival.

Se conserva la celda de Guardia_corte.png y su silueta de costillas abiertas. El montaje usa la tinta local del bestiario, una luz breve en el ojo y el cristal y tres rastros de garra. Al andar, el hombro se adelanta con el apoyo y el brazo roto acompaña el giro. El pliegue de la muñeca mantiene las uñas cerca del cuerpo en guardia.

## Lectura y respuesta

Conserva 17 puntos de vida y 20 de potencia frente a 12 y 17 del Homúnculo. La dificultad adicional procede de las respuestas. A larga distancia puede abrir con una onda. Requiere dos acciones intermedias para repetirla. En corto puede continuar un amago con un corte bajo, buscar al jugador en el aire con un arañazo alto o responder a una esquiva cercana con un temblor. A ocho puntos de vida o menos puede prolongar la pareja hasta tres acciones. El fallo de un salto o una descarga termina la cadena.

## Impulso y contacto

Tiempos base en milisegundos, sin demora adaptativa. Pauta 60/10/30 con las ventanas cortas del combate físico. El vuelo y el área tienen su propio reloj.

| Acción | Preparación / contacto o viaje / recuperación | Apoyo y foco |
|---|---|---|
| Salto | 500 / 60 / 280 | Comprime la cadera, impulsa desde atrás y cae con la garra adelantada. |
| Arañazo alto | 360 / 50 / 202 | La mano se arma por encima de la mandíbula y barre hacia la cara del rival. |
| Barrido | 500 / 50 / 280 | El hombro empuja el arco mientras el otro brazo frena el giro. |
| Finta | 482 / 50 / 270 | Amaga con la muñeca en alto, recoge y cruza en diagonal hacia la cintura. |
| Carga | 500 / 60 / 280 | La carrera impulsa el hombro y la muñeca cierra un arco corto hacia delante. |
| Temblor | 1050 / 210 / 946 | Eleva la garra y deja caer el peso sobre la losa. Área de 2,65. |
| Bajo | 500 / 50 / 280 | Arma por encima del pecho, flexiona las piernas y cruza hacia la rodilla del rival. |
| Onda | 720 / 704 / 440 | El cristal pulsa y la garra descarga a 1,32 del eje. El frente viaja a 0,22 de altura. |

## Godot 4.8

Se revisaron las ocho acciones en espejo sin efectos y en la Capilla con efectos. A 60 Hz en ambos sentidos, guardia a 1,52 con la malla de la garra hasta 1,329 y apertura con onda a 4,1. En cuatro simulaciones de 25 segundos se observaron las ocho acciones. Contacto de las seis variantes físicas y esquiva a 30, 60 y 120 Hz, 72 casos de ritmo con aciertos y fallos. Daño confirmado en ambos sentidos a esas frecuencias, 20 para onda y 28 para temblor. La prueba conjunta de 8160 poses pasó durante la revisión antes del último ajuste de guardia.

Pendientes ocho comprobaciones de estela y primer contacto del arma 2 del jugador a 200 cm en el corte 2. La prueba general de ritmo señala al ID 6. Sin pantalla persisten errores de shaders y avisos al cerrar. Falta valorar las cadenas con jugadores y medir en Steam Deck.

## Revisión de arañazos · 29 de diciembre de 2026

Los seis contactos físicos parten con la mano alta. La cadera inicia el giro, el codo se abre por delante de las costillas, la muñeca rota hacia el blanco y las uñas continúan el recorrido tras el impacto. La estela triple sigue la punta. La clave interna RISE conserva su función contra saltos. Sólo el temblor y la onda se dirigen a la losa.

Se revisaron las ocho acciones en espejo y con efectos en la Capilla. En las seis variantes físicas y ambos perfiles, la punta de la clave 13 queda más alta y recogida que en la 23. El alcance en la 23 coincide con la simulación. Se mantienen los tiempos 60/10/30 de la tabla. Pasaron 72 casos de ritmo y las pruebas de contacto y esquiva a 30, 60 y 120 Hz. En espera a distancia mínima la garra alcanzó 1,329 frente a 1,52 de separación. Persisten los ocho fallos del arma 2 descritos arriba.

### Elevación del brazo de ataque · 29 de diciembre de 2026

El brazo se recoge sobre la nuca con el codo doblado detrás del puño. El hombro eleva el codo por encima de la cresta. El antebrazo se extiende durante el arañazo y la muñeca conduce las uñas hacia el blanco. En los seis ataques físicos la punta queda a 1,25–1,32 alturas en la clave 13, con 0,44–0,51 alturas de avance. Llega a 0,99–1,00 de avance en la clave 23 sin cambiar el alcance de daño. Se mantienen los tiempos 60/10/30 de la tabla y la descarga de la onda y el temblor.

Godot 4.8, poses en espejo sin efectos, guardia a 1,52 con extensión máxima de 1,329 y comprobación de las dos orientaciones en la Capilla. Pasaron 72 casos de ritmo y las pruebas de contacto y esquiva a 30, 60 y 120 Hz. Persisten los ocho fallos del arma 2 y los avisos sin pantalla descritos arriba.

### Brazo pasivo fracturado · 29 de diciembre de 2026

El húmero expuesto termina en un codo suelto. El radio y el cúbito se quiebran a distinta altura y quedan sin mano. El brazo acompaña por inercia el giro del tronco. Los seis arañazos conservan el impulso de las piernas y el hombro sano, que extiende la garra desde arriba. La onda y el temblor mantienen su apoyo y punto de emisión. Sin cambios de daño, alcance ni tiempos 60/10/30 de la tabla.

Godot 4.8, ocho variantes en ambos sentidos sin efectos y en la Capilla con efectos. Guardia a 1,52 durante 25 s, extensión máxima 1,329. Pasaron 72 casos de ritmo y las pruebas de contacto y esquiva a 30, 60 y 120 Hz. Persisten los ocho fallos del arma 2 a altura 200, corte 2, y los avisos previos de sombreadores y ObjectDB sin pantalla. Consola gráfica limpia.

### Contacto compartido al final del golpe

Se conserva el ritmo 60/10/30. Si el paso cruza el final activo, se comprueba la posición horizontal interpolada al cierre con el alcance final del arma. Sin daño añadido en guardia ni recuperación. En Godot, 24 casos de entrada antes y después del cierre con el Necrófago y el lobo en ambos sentidos a 30, 60 y 120 Hz. Pasaron también 160 golpes por frecuencia con bordes, altura, espalda, recogida y esquiva. Persisten los fallos previos de IA y de clasificación de ritmo del rival 6.

### Marcha más lenta · 29 de diciembre de 2026 · Pendiente de valoración

En `scripts/rival_gait.gd` se reduce el avance del ID 31 un 52 % en corto y un 48 % en persecución. El ciclo de marcha recorre 0,76 alturas, con menor elevación del tobillo y un 56,25 % de apoyo por pie. La fase sigue la distancia recorrida. En la Capilla la velocidad máxima pasó de 4,20 a 2,19 unidades/s y la cadencia de 6,56 a 2,71 pasos/s.

En Godot 4.8, a izquierda y derecha a 30, 60 y 120 Hz, se midió una deriva horizontal inferior a 0,00001 unidades por fotograma en el tobillo de apoyo a velocidad estable. Frenó a 1,74 con el ataque en espera. Completó dos giros y mantuvo la garra a 1,329 en guardia a distancia mínima de 1,52. Se revisaron las ocho acciones en espejo sin efectos y en la Capilla con efectos. Se conservan el impulso y los tiempos 60/10/30 de la tabla. Pasaron los 72 casos de ritmo, el alcance de las seis garras en la clave 23, contacto, esquiva y desvío específicos, las 8160 poses y el bestiario.

Siguen abiertos los ocho fallos del arma 2 a 200 cm en el corte 2 y el ritmo del ID 6. Las pruebas generales registraron aserciones en rival_turn.gd (66), rival_motion.gd (784) y parry.gd (94). Persisten avisos de cierre y errores de sombreadores sin pantalla. Consola gráfica limpia en la captura de marcha.
