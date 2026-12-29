# Jugador · Contacto en salto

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
