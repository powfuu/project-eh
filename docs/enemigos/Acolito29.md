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
