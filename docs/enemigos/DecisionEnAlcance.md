# Decisión en alcance · 56 rivales

Cuando el jugador está en tierra y ya terminó el recobro, la IA puede abandonar la espera voluntaria. Se usa el alcance sin desplazamiento del repertorio, excluyendo amagos, carreras y conjuros a distancia. El Homúnculo mide mordida y tijeras. El Fosero conserva el apoyo del pico y el Necrófago el impulso del zarpazo. Se mantienen los tiempos propios de preparación, contacto y vuelta a guardia (criterio 60/10/30), sin redirigir golpes iniciados ni añadir daño.

En Godot, rival_standing comprueba el inicio desde el apoyo original a 1,52 unidades y el bloqueo durante 0,3 s de recobro en el primer paso de simulación, en ambos sentidos. Durante el recobro todavía puede haber desplazamiento táctico. rival_contact comprobó 184 ataques a 30, 60 y 120 Hz. combat_response pasó 784 comprobaciones. homunculus_mind pasó en las tres frecuencias.

Pendientes de revisión: variedad del rival 7 en rival_ai antes del cambio, avisos, series y respuestas en rival_mind, piezas y sombreadores en rival_turn. Falta comparar visualmente todas las variantes con y sin efectos y repetir la secuencia exacta de la grabación. Sin aprobación visual.
