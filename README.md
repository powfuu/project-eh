# Vigilia · Refugio

Abre project.godot con Godot 4.6 y ejecuta la escena Vigilia.

- A y D para moverte, espacio para saltar y E para interactuar.
- H cambia de personaje. P abre la pausa y el editor de personaje.
- A la derecha está la tienda de Osario. I abre el inventario.
- En el inventario y la tienda, A/D cambia de categoría, las flechas seleccionan un objeto y E confirma.
- M abre y cierra el atlas. La rueda cambia el zoom, arrastrar desplaza el plano y espacio centra al personaje. Clic izquierdo marca un destino y clic derecho lo elimina.
- V cambia el clima.
- En el patio de la izquierda, T cambia de rival, Y alterna sus tres variantes y E reinicia la práctica.
- L fija el objetivo, Tab cambia de blanco y C desenfunda o guarda el arma del personaje creado.

El refugio conserva el perfil y el equipo de la partida anterior. Guarda los cambios en refugio.cfg.

## Combate en el patio

**Almas.** Al derrotar a un rival, entre 10 y 16 pequeñas almas blancas se desprenden de sus cenizas y te siguen hasta el pecho con estelas de niebla, incluso si saltas o esquivas. Al llegar la última, el contador bajo la barra de energía muestra la ganancia y suma entre 20 y 340 almas según el rango. Puedes gastarlas en la tienda o al subir de nivel en la hoguera. Si cierras el juego o reinicias la práctica durante el vuelo, conservas la recompensa.

| Teclado | Mando | Acción |
|---|---|---|
| J | LT | Golpe ligero. Encadena hasta tres. |
| K | RT | Golpe fuerte. Con J → K avanzas al atacar. J → J → K castiga la guardia. |
| F | LB / L1 | Desvío frontal. Pulsa una vez justo antes del impacto. |
| Mayús | B | Esquiva. Elige la dirección con A y D o el stick. |
| L | Stick derecho | Fija al rival para mantenerlo de frente. |

**Ataca en el aire.** Con el personaje femenino creado, salta y pulsa J o K (LT o RT en mando). Puedes encadenar golpes y completar el ataque al aterrizar. Con armas cortas, espera a que empiece el descenso para alcanzar a rivales bajos. El arco y los conjuros apuntan al primer rival en alcance. El revólver abre con un disparo ligero y el golpe fuerte usa la daga.

**Aprende el ritmo.** Al conectar el primer o segundo golpe ligero, aparece un rombo turquesa a tus pies. Pulsa J o K mientras brilla para potenciar el siguiente golpe y gastar cinco puntos menos de energía. En tierra también puedes cancelar la recuperación con un desvío o una esquiva. Si fallas, quedas expuesto.

**Lee la defensa.** La barra roja indica la vida del enemigo. Llena la dorada para romper su postura. Cuando se vuelva turquesa, el siguiente golpe será crítico. A partir del rango A, algunos rivales levantan una defensa azul tras dos cortes seguidos. Rómpela con K o con un tercer golpe a ritmo. Un golpe ligero fuera de ritmo rebota y provoca una respuesta rápida.

**Desvía de frente.** En tierra, mira al atacante y pulsa F en los 150 ms anteriores al contacto. Gastas 22 de energía, o 16 con escudo. Al acertar recuperas 12 y el rival queda expuesto durante 1,30 s. En los últimos 67 ms, el desvío es perfecto, recuperas el coste completo y la apertura dura 1,50 s.

**Elige la respuesta.** Durante la pausa del choque puedes pulsar J para iniciar otra cadena con Réplica, K para lanzar Eclipse o F para preparar el siguiente desvío. Los primeros 100 ms de combate tras el choque cubren otros golpes frontales sin repetir la recompensa. Los ataques por la espalda siguen siendo peligrosos. Un desvío perfecto potencia Réplica y añade un segundo corte a Eclipse. También puedes usar ambas respuestas tras una esquiva perfecta.

**Si fallas**, recuperas el movimiento a los 270 ms y puedes volver a desviar a los 450 ms desde la pulsación inicial. El juego admite una pulsación hasta 75 ms antes de que termine la recuperación. Mantener el botón pulsado no repite el desvío.

**Prueba otras armas.** El arma inicial cambia la velocidad, alcance y presión sobre la guardia. El arco y los conjuros alcanzan al primer rival en la línea de tiro. El revólver alterna disparo y daga. El escudo abarata el desvío, la daga potencia la respuesta y la katana recompensa el ritmo.

## Estilos de combate de los rivales

Cada rival elige la distancia a la que quiere pelear. El Toro del bronce acelera, embiste y busca el martillazo en corto. Puede castigar una cura con una onda, pero entre dos ondas necesita iniciar cuatro ataques físicos. Si esquivas la embestida, intentará volver a entrar a pie.

El lobo encadena carreras y saltos. El murciélago bate las alas para entrar en picado. La Viuda, el Oráculo y el Pontífice buscan espacio para lanzar hasta dos hechizos seguidos antes de entrar en corto. El Draco alterna erupciones y ataques físicos, y puede repetir su primera erupción si falla.

En el patio, aléjate del enemigo con el personaje aún dentro de la zona de combate para ver cómo te persigue. Con T cambias de rango y con Y de variante. Las pruebas de persecución y elección de ataques están en `tests/rival_ai.gd`.

## Animación de los rivales

Cada secuencia usa 48 poses articuladas sobre las ilustraciones del bestiario. El juego interpola entre ellas según el tiempo del ataque. En `scripts/rival_motion.gd` los índices 23 y 32 coinciden con el inicio y el fin de la fase activa. En los proyectiles esa fase representa el vuelo. Desvía cuando la punta te alcance.

Al cambiar de postura, el rival conserva el impulso del torso y de la ropa. Los pies, la mirada y el agarre guían el cambio de dibujo con una sola silueta visible. En el patio puedes comparar la estocada del caballero desde la guardia con el hachazo del verdugo, que eleva el arma en dos tiempos. Para ver el giro de apoyo, rueda al otro lado del lobo durante su salto.

Las astillas doradas indican ruptura de postura y las turquesas acompañan al desvío. Mientras los destellos orbitan sobre el rival, aún puedes aprovechar la apertura. Al atacar o cuando se agota el tiempo, desaparecen.

Para comprobar los repertorios y las poses, ejecuta `godot --headless --path . --script tests/rival_motion.gd`. Las pruebas de colisiones y ventanas de desvío están en `tests/rival_ai.gd` y `tests/parry.gd`.

## Sonido

Escucha el roce del arma y observa el movimiento del rival para anticipar el golpe. Un desvío perfecto deja una resonancia más larga y atenúa el ambiente durante un instante. Con el arco se oyen por separado la tensión, la suelta y el impacto. Si fallas, solo suenan las dos primeras fases.

Las muestras originales de `audio/` están en Ogg Vorbis estéreo a 48 kHz. En `scripts/combat_audio.gd`, cada fila de `WEAPONS` asigna movimiento, impacto, guardia y tono del desvío. Los archivos con el mismo nombre y un dígito final son variaciones que se alternan sin repetir la última. Los bucles de ambiente se configuran en la importación.

Ejecuta `godot --headless --path . --script tests/audio.gd` para comprobar el banco, la selección de armas y la secuencia del arco.
