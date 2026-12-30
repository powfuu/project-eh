# Jugador · Contacto en salto

## Heridas consecutivas

Cada ataque consumido solo resta vida una vez. Una herida ya no concede 0,92 s de inmunidad base frente a otros golpes, incluso simultáneos. El equipo conserva 45 ms por nivel. Sin cambios en esquiva, desvío ni tiempos del rival.

En Godot, player_repeat_damage pasó de 18 fallos a cero con tres rivales en ambos sentidos a 30, 60 y 120 Hz. Pasaron rival_contact, rival_last_contact, rival_impact y combat_weapons. Pendientes la comprobación visual en guardia y la aserción de desvío de duel.gd:32.

## Salto

El primer impacto cuerpo a cuerpo de cada ataque corta la subida y conserva la velocidad si el personaje ya cae. Fallar el golpe no altera el salto.

Pruebas en Godot 4.8 a 30, 60 y 120 Hz, en ambos sentidos:

- `tests/aerial_attacks.gd` comprueba la postura, el instante de daño y la velocidad vertical tras conectar con ataques ligeros y fuertes.
- `tests/jailer_space.gd` superó 162 secuencias de distancia, contacto, aproximación sin daño por roce, armas cortas y rodada.
- `tests/rival_contact.gd` comprobó el alcance y la esquiva en 160 golpes por frecuencia.

La comprobación de posturas y contacto fue automática, sin revisión visual fotograma a fotograma.

## Cadencia de básicos en suelo

La preparación de los dos primeros ligeros pasa de 60 y 40 ms a 160 y 200 ms. El filo sigue activo durante 40 ms. La cancelación defensiva se abre al final del corte, a los 200 y 240 ms desde el inicio de cada ataque. Tras 190 ms de recogida se puede enlazar otro ataque, ligero o fuerte, a los 390 y 430 ms respectivamente. La reserva sigue siendo de 140 ms.

Con pulsaciones continuas, sin pausas de impacto y antes de redondear a pasos de física, la separación entre los dos primeros impactos pasa de 270 a 430 ms. El remate conserva sus 660 ms. Con energía suficiente se puede repetir la cadena a los 1,48 s.

En Godot 4.8 a 30, 60 y 120 Hz, en ambos sentidos, pasaron las pulsaciones continuas, el contacto único, las cancelaciones, las armas cortas, la proximidad al Carcelero y la rodada. En la grabación contra el Soldado del Umbral, la espera dejó espacio entre armas y cuerpos y los tres impactos coincidieron con el filo en ambos sentidos. Revisión visual por muestras con efectos.

Las rutas de combo de duel.gd pasaron por separado. La prueba completa se detiene en la parada de la línea 32 también con la cadencia anterior. Persisten los avisos de recursos al salir y los errores previos del sombreador de la capilla y de acciones de entrada en combat_response.gd.

## Efectos de contacto de MFU

Del [estudio de Mandragora](enemigos/Combate_Mandragora.md) se toma el arco que sigue al arma y el destello breve en el cruce de los filos. Las referencias de movimiento y luz se revisaron en 6:50, 20:02 y 55:10. Los tiempos de dibujo son propios de Echoes of Dawn. Se miden desde el evento de combate y conservan las ventanas de defensa y daño.

| Acción | Duración del trazo | Señal visual |
| --- | ---: | --- |
| Voltereta perfecta | 260 ms | Estela turquesa desde el punto de esquiva hasta la posición de MFU. |
| Desvío | 190 ms | Arco frío en el contacto. El aviso de guardia desaparece al acertar. |
| Desvío perfecto | 255 ms | Segundo borde dorado y destello en la dirección del rebote. |
| Ruptura | 270 ms | La guardia se separa en dos y se desprenden tres fragmentos. |
| Bloqueo o desvío rival | 150 ms | Reflejo corto azul en el arma que recibe el golpe. |
| Réplica de Eclipse | 210 ms | Un corte turquesa sobre el segundo impacto. |

En Godot 4.6.3 se repitieron siete intercambios en el patio a 60 Hz, incluido el golpe fuerte. En las dos grabaciones de 566 fotogramas coincidieron acciones, instante de contacto, posiciones y daño. Se revisó la secuencia invertida con pausas y cambios entre 720p, 1080p y 4K. En los primeros 18 fotogramas de cada intercambio desde el contacto, el promedio de llamadas de dibujo de la escena pasó de 620 a 538. La medición se limita al patio en PC.

Pasaron las pruebas de desvío de 30 a 144 Hz, respuesta, rodada, guardia, armas, técnicas y contacto. Se verificaron también los virotes en ambos sentidos y la ausencia del destello de acierto al rodar o intentar una parada sin contacto.

Al cargar los tres scripts visuales anteriores se reprodujeron los mismos fallos en `impact_field.gd` (líneas 47 y 164 y avisos al salir), `rival_series.gd` (8 comprobaciones del rival 7) y `rival_impact.gd` (72 casos del rival 7).

## Retroceso con objetivo fijado · MFU

Ciclo base de 0,80 s con 360 px de recorrido y apoyo del 46 % por pie. La primera celda de Retroceso-Herida aporta las piernas y usa la banda U=140 de tinta. Comprobados el ciclo en ambos sentidos con y sin herida y el apoyo a 30, 60 y 120 Hz en mfu_wounded. Captura lateral en Godot sin blanqueo. Pasaron combat_weapons, rival_contact y dev_roll. Pendiente comprobar visualmente la guardia al límite y el instante de daño en duelo.
