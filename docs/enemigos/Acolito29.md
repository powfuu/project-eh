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
