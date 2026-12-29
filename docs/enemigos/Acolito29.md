# Acólito del rescoldo · C · ID 29

El [dibujo V3](Acolito29_v3.png) conserva la mitra y el incensario del original. La anatomía se contrastó con el Lancero V3, el Vigía y el Centinela. Las versiones 1 y 2 quedaron descartadas. El recurso de juego es [Acolito29_v3.res](../../art/conceptos/Acolito29_v3.res).

En la marcha, seguir el codo libre, la mano y la cadena. El giro base dura 0,32 s más la inercia de marcha. El puño sostiene la anilla mientras el incensario oscila como una pieza rígida.

![Ataque con incensario y sello en ambos sentidos](Acolito29_v3_combate.png)

![Proyectil y onda en ambos sentidos](Acolito29_v3_magia.png)

En cada pareja de filas, comparar el gesto alto con el bajo. La brasa libera el proyectil a 1,10 unidades del eje del cuerpo. La onda desciende a la losa. Revisar la coincidencia del lanzamiento en el fotograma 23 con [la prueba de poses](../../tests/procession.gd).

## Revisión de movimiento del Acólito 29

Se conserva el dibujo V3. La cabeza, los brazos y las piernas se articulan por tramos. Comprobar el apoyo al cruzar los pies y la continuidad entre codo, muñeca e incensario.

- Marcha a 720p hacia la [derecha](Acolito29_pasos_1.png) y la [izquierda](Acolito29_pasos_-1.png). Leer por filas, una muestra cada cuatro fotogramas a 60 Hz.
- Combate hacia la [derecha](Acolito29_articulado_1.png) y la [izquierda](Acolito29_articulado_-1.png). Filas REAP, SIGIL, BOLT y WAVE. Comparar la elevación del brazo al lanzar con la bajada hacia el suelo en la onda.

Capturas de revisión pendientes de valoración artística. En Godot con renderizador gráfico pasaron el bloque de 7968 poses del conjunto y las pruebas específicas de continuidad e impactos del Acólito. La prueba completa en modo sin pantalla falló en la comprobación de daño del virote y mostró errores de shader de la capilla.

## Revisión del 28 de diciembre de 2026 · pendiente de valoración artística

El dibujo V3 y los tiempos de combate se conservan. La marcha despeja el pie en vuelo y desfasa la mano libre, la cadena y los jirones. En los siete ataques, la cadera inicia el impulso, el brazo se extiende y el incensario completa el arco. El ascendente arranca desde abajo y el golpe bajo flexiona el cuerpo. El sello se sostiene en alto, mientras que la brasa y la onda mantienen sus orígenes de juego.

La revisión a 30 fps en ambos perfiles mostró que el brazo se estiraba al lanzar la brasa. Ahora la distancia del hombro a la venda se limita a 135 píxeles del dibujo. Se unieron los bordes compartidos de las articulaciones. La vista previa muestra la marcha y los siete gestos sin efectos, con ambos perfiles en paralelo. Las capturas anteriores documentan la versión previa.

En Godot se comprobaron cruces en preparación, contacto y recuperación a 30, 60 y 120 Hz. La prueba de 7968 poses pasó en copia aislada sin las ayudas de desarrollo, con comprobaciones de uniones, extensión, alcance y salida de los proyectiles. Persisten los errores conocidos de compilación de shaders sin pantalla. Pendiente de valorar la lectura en partida con los efectos activos.

## 29 de diciembre de 2026 · magia en revisión

El apoyo y la cadera impulsan el hombro. La mano tira de la cadena y el incensario libera la brasa. El codo recoge la inercia. El sello concentra la llama en la brasa y cierra dos crecientes sobre la marca fija, el disparo sale alto y la onda baja a la losa. Sin cambios en los cuatro gestos físicos ni en el daño.

Godot a 30 Hz, ambos perfiles con efectos, a 3,2 unidades y con invulnerabilidad para observar el recorrido. Preparación 610 ms y recuperación 391 ms. Sello activo 190 ms, vuelos de disparo y onda 538 y 743 ms. El reparto 60/10/30 es orientativo para el gesto físico y no se impone al vuelo. Contacto y esquiva a 30/60/120 Hz y ritmo físico superados. La prueba de poses llegó hasta la comprobación de daño del ballestero, que falla en procession.gd, línea 319. Pendientes la revisión visual sin efectos, guardia al límite, armas cortas y aprobación artística.

### Corrección del codo armado · 29 de diciembre de 2026

El codo vuelve al lado inferior del eje hombro-venda del V3. El hombro impulsa el barrido, la siega, el golpe bajo y el ascendente. El puño guía la cadena al elevar el sello, proyectar la brasa y descargar la onda. Se conservan anilla, trayectoria y tiempos. Godot 4.6.3, dos perfiles especulares sin efectos de escena, 48 muestras por gesto. Las 336 mantuvieron el sentido de flexión, la unión de la venda y el anclaje del puño. Ritmo 60/10/30 orientativo, físicos medidos 500/50/280 ms y 484/50/271 ms. Magia 610 ms de carga y 391 ms de recuperación, sello 190 ms y vuelos 538/743 ms. Pendiente comprobar en partida con efectos, proximidad, daño, armas cortas y esquiva. Sin aprobación artística.

### Visibilidad de hechizos · 29 de diciembre de 2026

Las poses adicionales del jugador interceptaban las coordenadas de la magia en tinta.gdshader. Se trasladaron a U=136–143. En la Capilla, Godot 4.8 a 30 Hz, ambos perfiles con invulnerabilidad de prueba, se ven la brasa alta del incensario, la onda a ras de suelo y el sello sobre la marca. Se mantienen el impulso de cadera, hombro, puño y cadena y los tiempos anteriores (físicos 500/50/280 o 484/50/271 ms, magia 610/391 ms de carga y recogida, sello 190 ms y vuelos 538/743 ms).

Contacto, esquiva, poses sin efectos y ritmo físico 60/10/30 del 29 sin fallos a 30/60/120 Hz. Prueba de armas específica del 29 sin fallos en 1098 inicios de contacto. La prueba global de ritmo señala al ID 6. Consola gráfica limpia. Persisten errores de la capilla sin pantalla y avisos de recursos al salir. No se midió daño mágico en las capturas ni se repitió la espera en guardia al límite. Pendiente de valoración artística.
