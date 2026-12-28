# Salteador de nichos · 27

Revisión de movimiento pendiente de aprobación. Se conserva el recorte de `art/conceptos/Cripta_corte.png`, con su escala, color y cuchillo. El gesto de la ficha sigue siendo agacharse, mostrar los dientes y saltar hacia la garganta.

## Movimiento

En `scripts/rival_motion.gd` la pelvis empieza a avanzar en el fotograma de pose 12, el filo en el 15 y la continuación del arco en el 21. El contacto de referencia es el 23. La recogida conserva la fase del golpe si se interrumpe.

En `scripts/procession_skin.gd` el brazo gira desde el hombro y el cuchillo desde el puño. El corte bajo y la finta comparten salida pero se preparan a distinta altura. El ascendente arranca abajo y el golpe descendente arma por encima de la cabeza. La mano libre compensa el giro. Al avanzar, las rodillas y los tobillos se articulan detrás de la tela y la cola sigue a la pelvis con retraso. Se descartó mover el muslo completo junto con el faldón porque abría la costura al saltar.

## Comprobaciones en Godot 4.8

- Muestreo específico de 48 poses por ataque con la escena EchoesOfDawn. Los 288 casos mantuvieron los vértices finitos y la distancia entre puño y punta. Diferencia horizontal máxima de 0,0017 unidades frente al alcance de combate en el fotograma 23.
- Giros, parada e interrupción de la preparación del corte desde ambos lados a 30, 60 y 120 Hz. Se comprobaron orientación y vértices finitos.
- Comparación de marcha y seis ataques en espejo a 30 fps. Para revisar el contacto en el patio, colocar al rival a 2,35 unidades y avanzar hasta CLAW_START con CUT y RISE desde cada lado. Revisar también el pliegue de la rodilla delantera al saltar.
- Pendientes de valoración del equipo el peso del salto y la lectura de la finta a escala de juego. Sin medición en Steam Deck.

## Segunda revisión de la marcha y del repertorio

La primera prueba aislaba seis gestos y adelantaba la fase de marcha a mano. En el patio, el salto y el corte abrían las dos pruebas y el sexto gesto no aparecía hasta el octavo o noveno ataque.

- En `scripts/rival_tactics.gd` la marcha base pasa de 3,269 a 1,33 unidades por segundo. En `scripts/rival_gait.gd` se aplica el acecho en corto del Ratero y el apoyo bajo del Porteador. La fase sigue la distancia recorrida. En `scripts/procession_skin.gd` se deja pasar el pie bajo el faldón sin cortar la trayectoria de apoyo y se reduce la oscilación de mano, pelvis y cola.
- La estocada recoge el codo y mantiene horizontal la hoja durante el avance. El barrido prepara la muñeca por debajo del puño y sale en arco. Las dos técnicas usan los contactos existentes de THRUST y SWEEP, con 0,51 y 0,61 segundos de preparación respectivamente.
- En `scripts/rival_mind.gd` se comprueba la distancia tras el salto al encadenar. La selección general favorece las técnicas aún sin usar y penaliza la repetición reciente.
- Para reproducir la prueba, situar al rival y al jugador en extremos opuestos del patio de práctica, mantener al jugador quieto e invulnerable y registrar los cambios de paso durante 14 ataques por lado. La vista en espejo usa la misma secuencia para ambos perfiles y comprime el desplazamiento horizontal para mantener al rival en cuadro.
- Resultado en Godot 4.8 con el jugador quieto. En ambos sentidos el pico de aproximación bajó de 3,76 a 1,49 unidades por segundo. Ambos duelos abrieron con salto y corte y mostraron ocho técnicas en los primeros diez ataques. Pasaron 384 poses con error de alcance inferior a 0,002 unidades, giros e interrupciones a 30, 60 y 120 Hz.

## Tercera revisión · preparación, contacto y salida

Pendiente de aprobación visual. La guía 60/10/30 se aplica de forma aproximada. Prima la ventana breve solicitada de 50 ms. El corte bajo arma durante 360 ms, el corte y la salida de la finta durante 400 ms, el ascendente, el barrido y la estocada durante 440 ms y el salto y el golpe descendente durante 500 ms. La recuperación base equivale al 56 % de la preparación, entre 202 y 280 ms. El amago inicial y las penalizaciones por fallo o cruce se calculan aparte.

La pose se sostiene en la clave 13. En los últimos 67 ms se adelantan pelvis, hombro y mano en ese orden. El pie delantero se recoge al armar y la cola termina el gesto después del filo. El salto reparte más distancia en el aire. El avance terrestre concentra el impulso al soltar y frena durante la ventana activa sin ampliar el alcance. La estela de la hoja es independiente del cálculo de daño.

Al perder vida, el jugador recibe un destello de unos dos pasos de física a 60 Hz. La pausa existente del combate se ajusta a 45 ms o 82 ms según el peso. La cámara utiliza el eje del golpe y tiempo real, con máximos de 2,5 y 4 píxeles de referencia. El retroceso del jugador se amortigua tras la pausa y respeta los límites de movimiento.

Pruebas con Godot 4.8 en la escena EchoesOfDawn. Se verificaron 384 poses con una desviación horizontal máxima de 0,026 unidades en la clave de contacto. Para cada ataque, ambos sentidos y frecuencias de 30, 60 y 120 Hz, se situó al jugador a 2,15 y 4,9 unidades. Los 96 casos dieron un único impacto dentro de la ventana o ningún impacto fuera de alcance. Se revisó el corte y el descendente frente a Eva en el patio. Sin pruebas de rendimiento en Steam Deck.
