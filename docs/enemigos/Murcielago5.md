# Murciélago de sangre · 5 · C

Prueba de movimiento del 28 de diciembre de 2026. Pendiente de revisión artística del movimiento.

El perfil anime V1 usa `art/conceptos/Murcielago5_anime.res` con niveles de detalle. Se conserva el original en Luto_corte. La ficha de anclajes en `scripts/procession_atlas.gd` conserva la base, la altura y el alcance de la garra. El ojo se sitúa en (494, 271).

En el duelo del patio del MP4 AQOLXu, entre 3,7 y 5 s, la cabeza dirige el impulso tras recoger el cuerpo. En `scripts/procession_skin.gd` la batida pasa del brazo a la membrana. La nuca compensa la inclinación, la mandíbula se recoge en el picado y la embestida, y la subida invierte el arco del pecho. El ala del fondo queda detrás de la oreja. Se mantienen los tiempos, los desplazamientos físicos y las reglas de daño.

Godot 4.8 en Apple M3. Comprobados el patio en ambos sentidos, el libro y las seis acciones en paralelo con perfiles reflejados en Murcielago.mp4, 324 cuadros a 30 fps. El vídeo aísla las poses sin desplazamiento global ni proyectiles. El bloque del rival de tests/procession.gd pasó 288 poses con una media de 149 µs por actualización de malla. La prueba completa se detuvo en la comprobación de daño del Ballestero de la línea 262. El modo sin ventana mostró errores de compilación de sombreadores. Quedan por validar los cruces e interrupciones en combate y el rendimiento en Steam Deck.

## Segunda prueba de vuelo

El ciclo de vuelo pasa de 2,24 a 1,20 Hz. En suspensión el ala conserva el 78 % de apertura de base. El empuje precede al ascenso del pecho y la membrana sigue al carpo. En la aproximación y retirada se aplica el 75 % de la velocidad anterior con aceleración y frenada propias. Se conserva el impulso de ataque y el reloj de contacto. La garra se repliega durante la preparación, el brazo libre compensa y el tobillo sigue al corvejón. No cambia la textura.

En Godot se contaron seis ciclos en cinco segundos a 30, 60 y 120 Hz en ambos sentidos, con inversión de perfil y aturdimiento simulado. La amplitud vertical en suspensión fue de 0,132 unidades. La vista ampliada de Vuelo.mp4 compara los dos sentidos con la posición horizontal fija para ver el movimiento de las extremidades. Pendiente de valoración en partida.

## Alternancia de garras

Cada ejemplar inicia el primer ataque físico con el brazo del fondo. El siguiente sale del hombro cercano y recoge la otra garra. El turno cambia al comenzar el ataque físico, aunque falle o se interrumpa. El proyectil conserva el turno. Durante la preparación el aviso sigue la uña elegida. El alcance en la clave 23 y los tiempos de combate se conservan.

Se probaron dos vueltas del repertorio en Godot 4.8, 576 poses con 200 µs de media por actualización de malla en Apple M3. La prueba de suspensión, giros y aturdimiento simulado pasó a 30, 60 y 120 Hz en ambos sentidos. Garras.mp4 muestra dos zarpazos y dos pasadas bajas en los dos perfiles durante 10 s. Queda por valorar la transición del hombro en una partida.

## Revisión del impulso y las muñecas

Las dos manos usan el recorte de garra abierta del propio murciélago. Cada extremidad encadena hombro, codo, muñeca y punta con distancias fijas. El ala impulsa el torso antes de la extensión. La mano sigue el arco después del contacto mientras el otro brazo compensa. Se mantienen los turnos, el daño y las ventanas físicas. No se suma otro desplazamiento al avance de combate.

En la pasada de Godot 4.8 se probaron 576 poses. La punta del zarpazo cercano pasa por alturas relativas de −0,398, −0,355 y −0,289 en las claves 22, 23 y 24. La desviación máxima de alcance en la clave 23 fue inferior a 0,023 unidades en los diez contactos físicos. La malla tardó de media 160 µs en Apple M3. Zarpazos.mp4 presenta cortes, pasadas bajas y ascendentes en ambos perfiles, sin la traslación del personaje. Pendiente de valoración artística.
