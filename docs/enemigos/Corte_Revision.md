# Revisión de enemigos · Cripta, B, A y A+

[Perfiles](Corte_Perfiles.png) · [Marcha](Corte_Marcha.png) · [Batida y ataques](Corte_Combate.png)

Las capturas de las mallas se hicieron en Godot 4.6.3. Los cinco enemigos individuales, los seis B, los seis A y los nueve A+ suman 26 fichas. El Ciervo y el Prior conservan su arte. Los otros 24 usan seis atlas de cuatro celdas. Se mantienen los ID de las partidas.

## Comprobaciones

- `tests/procession.gd` recorrió 7.968 poses de ataque, además de un ciclo de marcha o vuelo de cada perfil. Comprobó coordenadas de la malla, longitud del arma, punta en la clave 23, contactos en ambos sentidos, recogida, máscara de lluvia, pausa y tres recargas en caliente. La tolerancia entre punta y alcance nominal es de 0,15 unidades de mundo en esa clave.
- El virote se probó a 30, 60 y 120 Hz en ambos sentidos. La prueba de desvíos pasó también a 144 Hz. El disparo parte a 1,40 unidades del apoyo y a 1,22 del suelo. La preparación dura 0,84 s y la recuperación 0,87 s.
- El Devorador pasa de 28 a 42 puntos de vida y reduce su tiempo de recuperación. El Coloso y el Ciervo siguen con 28. El Escribano de espinas ocupa la ficha 35.
- El arranque sin ventana se completó sin errores. La vista del refugio con Murciélago, Carcelero y Ballestero se comprobó a 1280 × 720 y 3840 × 2160 sin mando conectado. El motor avisó de que GLES3 no admite MSAA 2D.
- Con una RTX 5070, en una serie de 265 fotogramas por resolución después del calentamiento, el dibujo de la escena de prueba alcanzó aproximadamente 250 y 164 FPS, respectivamente, con 132 llamadas de dibujo. Se avanzó el reloj visual de los tres rivales con la simulación detenida. Falta medir una partida completa en Steam Deck y hardware medio.

## Incidencias de la versión de referencia

De 40 scripts de prueba, 28 terminaron sin errores. Se compararon los mensajes de los otros 12 con los mismos casos cargando los scripts de la revisión de Git previa al trabajo. Los fallos coinciden. El recuento incluye las aserciones aunque el proceso terminara con código cero.

| Prueba | Incidencia reproducida |
| --- | --- |
| `highway` | Comprobación de vida y frascos al cruzar el mapa, línea 70. |
| `homunculus_mind` | El Homúnculo original no registra los castigos esperados. |
| `impact_field` | La pausa de impacto no coincide con la clasificación del golpe, línea 38. |
| `rain_contact` | La tabla de lluvia de MFU difiere de sus láminas. La prueba se detiene antes de comprobar los enemigos. |
| `realm` | Falta el ID 54 en el recuento de población. |
| `rival_ai` | Persecución del Soldado y el Lancero, variedad del Ratero en el patio. |
| `rival_continuity` | Saltos, pausas, apoyos y giros de los ID 2, 4, 24, 26, 54 y 55. |
| `rival_mind` | Postura repetida del ID 55, índice 56 fuera de rango y comprobación de identidad. |
| `rival_motion` | Salto del ID 2 en el ataque 0. |
| `rival_repertoire` | Cabeceo del ID 4 en el instante 18. |
| `souls` | Comprobación del saldo y vuelos de almas, línea 41. |
| `world_weather` | Falta registrar la reacción al clima de `EstatuasDerrumbadas.png`. |

Quedan por comprobar con mando físico y en pantalla completa el control de cámara, la lectura de las ventanas de esquiva y la respuesta a cambios de objetivo.
