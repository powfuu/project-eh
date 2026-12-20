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

| Teclado | Mando | Acción |
|---|---|---|
| J | LT | Golpe ligero. Encadena hasta tres. |
| K | RT | Golpe fuerte. Con J → K avanzas al atacar. J → J → K castiga la guardia. |
| F | LB | Desvío frontal. Pulsa cuando el destello naranja se cierre sobre el rival. |
| Mayús | B | Esquiva. Elige la dirección con A y D o el stick. |
| L | Stick derecho | Fija al rival para mantenerlo de frente. |

**Ataca en el aire.** Con el personaje femenino creado, salta y pulsa J o K (LT o RT en mando). Puedes encadenar golpes y completar el ataque al aterrizar. Con armas cortas, espera a que empiece el descenso para alcanzar a rivales bajos. El arco y los conjuros apuntan al primer rival en alcance. El revólver abre con un disparo ligero y el golpe fuerte usa la daga.

**Aprende el ritmo.** Al conectar el primer o segundo golpe ligero, aparece un rombo turquesa a tus pies. Pulsa J o K mientras brilla para potenciar el siguiente golpe y gastar cinco puntos menos de energía. En tierra también puedes cancelar la recuperación con un desvío o una esquiva. Si fallas, quedas expuesto.

**Lee la defensa.** La barra roja indica la vida del enemigo. Llena la dorada para romper su postura. Cuando se vuelva turquesa, el siguiente golpe será crítico. A partir del rango A, algunos rivales levantan una defensa azul tras dos cortes seguidos. Rómpela con K o con un tercer golpe a ritmo. Un golpe ligero fuera de ritmo rebota y provoca una respuesta rápida.

**Devuelve el golpe.** Tras un desvío o esquiva perfecta puedes pulsar J para iniciar otra cadena con Réplica o K para lanzar Eclipse. Puedes elegir durante la pausa del impacto. Si desvías en los últimos 67 ms, recuperas el coste completo del desvío y Eclipse añade un segundo corte.

**Prueba otras armas.** El arma inicial cambia la velocidad, alcance y presión sobre la guardia. El arco y los conjuros alcanzan al primer rival en la línea de tiro. El revólver alterna disparo y daga. El escudo abarata el desvío, la daga potencia la respuesta y la katana recompensa el ritmo.

## Sonido

El roce que precede al ataque enemigo coincide con el aviso naranja. Un desvío perfecto deja una resonancia más larga y atenúa el ambiente durante un instante. Con el arco se oyen por separado la tensión, la suelta y el impacto. Si fallas, solo suenan las dos primeras fases.

Las muestras originales de `audio/` están en Ogg Vorbis estéreo a 48 kHz. En `scripts/combat_audio.gd`, cada fila de `WEAPONS` asigna movimiento, impacto, guardia y tono del desvío. Los archivos con el mismo nombre y un dígito final son variaciones que se alternan sin repetir la última. Los bucles de ambiente se configuran en la importación.

Ejecuta `godot --headless --path . --script tests/audio.gd` para comprobar el banco, la selección de armas y la secuencia del arco.
