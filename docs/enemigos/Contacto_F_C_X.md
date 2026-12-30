# Fichas de contacto y ritmo 60/10/30

[Lectura de los duelos, fuentes y decisiones](Combate_F_C_X.md) · Echoes of Dawn · 29 de diciembre de 2026

**Versión de trabajo para revisión.** Hay 25 encuentros, 142 variantes físicas y 63 de magia o peligro. El Patriarca se mide en patio y como guardián de la Cripta del diezmo. Una fila representa una variante concreta y agrupa seis impactos confirmados en Godot. En los seis casos, el daño se aplica una sola vez. Las lecturas de vida y tiempo coinciden en ambos sentidos a cada frecuencia.

## Cómo leer las fichas

- **Gesto** usa el tipo de ataque del código. D indica un golpe que se puede desviar. M indica que la guardia no lo desvía. La misma clave de movimiento puede corresponder a gestos de especies distintas.
- **A / G / R** son anticipación, golpe y recuperación base en ms de simulación. Se suma el amago previo cuando figura entre paréntesis. En magia, G es el intervalo del peligro, que puede incluir la trayectoria, las pausas entre columnas y la disipación. La ventana física se prioriza sobre los porcentajes literales. Hay avisos largos en el cepo, en armas pesadas y en X. La recuperación indicada precede al ajuste por fallo, giro o cadena. Una respuesta aprendida puede añadir 180 ms de aviso.
- **Contacto ↔** es el primer paso en el que bajó la vida, desde el inicio del gesto y en ms redondeados, a 30 / 60 / 120 Hz. Se ha probado por separado cada lado, con semilla 234, sin ayudas y sobre suelo plano. El paso de muestreo puede añadir hasta 33,33 / 16,67 / 8,33 ms. No se ha estimado la duración a partir de un vídeo.
- **Límite × altura** está en unidades del mundo. En un ataque frontal se indica la distancia desde el eje del rival hasta el centro de la víctima, con el margen de contacto. La flecha indica cómo se retira el filo entre el inicio y el fin del golpe. La altura es la cota máxima de los pies del blanco, con corrección de desnivel. Estos dos valores describen límites de la prueba, no una caja de daño constante.
- **Paso** mide el avance horizontal hasta el primer daño a 120 Hz. **Daño / pausa** expresa la vida perdida por el personaje de prueba y la detención en ms. La defensa del personaje puede modificar el daño en otra partida.
- En `tests/combat_techniques.gd` cada ataque físico se comprueba en acierto, salida, desvío, rodada, interrupción y cruce. Las magias recorren los cinco primeros casos, incluida la comprobación de que la guardia no cancela la magia. Distancia inicial del blanco en físicos igual al menor valor entre 2 y el alcance nominal. En magia se usaron 2,45 para el Homúnculo, 5,20 para el Patriarca, 1,55 para escarcha, 3,74 para proyectiles y 2,15 para las demás áreas.

### Límites interiores y excepciones

- **Homúnculo.** La mordida empieza a 0,05 y el cepo a 0,78. La pinza deja un hueco interior para quien sigue en el suelo, con los pies a 0,19 o menos y distancia inferior a 1,34. El desgarro barre el suelo con radio 0,36. La sístole deja libre el centro hasta 1,52 y pulsa entre el 17 y el 71 % del intervalo. La mirada arranca a 1,06 y retira la cola antes del final.
- **Proyectiles y áreas.** En vuelo se indica el extremo del recorrido. El frente barre la distancia relativa con un radio de 0,16. La onda sigue el suelo y el virote conserva su cota de origen. En sellos y erupciones se mide un radio desde la marca, en temblor desde el atacante. En la siega de los guardianes con doble arco se mide a cada lado. La siega del Acólito va al frente.
- **Patriarca.** Se indica el radio de cada foco. La marea desplaza su centro, la lluvia desfasa las columnas, la pinza cierra dos frentes y la falla avanza desde el origen marcado. La furia se prueba con la vida a la mitad. Conserva la persistencia de los cinco hechizos y acorta su aviso.

## Rango F

### F · Ratero de la cripta · ID 0

Vida máxima 7 · 180 situaciones en ambos sentidos · 0 fallos.

| Gesto | A / G / R (ms) | Contacto ↔ (ms) | Límite × altura | Paso | Daño / pausa |
|---|---:|---:|---:|---:|---:|
| D · Corte | 430 / 50 / 241 | 433 / 433 / 433 | 1,73 → 1,65 × 1,20 | 0,39 | 14 / 45 |
| D · Bajo | 500 / 50 / 280 | 500 / 500 / 500 | 1,74 → 1,69 × 0,50 | 0,40 | 14 / 45 |
| D · Estocada | 470 / 50 / 263 | 500 / 483 / 475 | 2,04 → 1,99 × 1,18 | 0,70 | 14 / 45 |
| D · Salto | 500 / 60 / 280 | 500 / 500 / 500 | 1,77 → 1,62 × 0,82 | 0,43 | 14 / 45 |
| D · Ascendente | 490 / 50 / 274 | 500 / 500 / 492 | 1,66 → 1,41 × 2,16 | 0,32 | 14 / 45 |

### F · Roedor del osario · ID 1

Vida máxima 7 · 180 situaciones en ambos sentidos · 0 fallos.

| Gesto | A / G / R (ms) | Contacto ↔ (ms) | Límite × altura | Paso | Daño / pausa |
|---|---:|---:|---:|---:|---:|
| D · Bajo | 460 / 50 / 258 | 467 / 467 / 467 | 1,85 × 0,40 | 0,21 | 14 / 45 |
| D · Salto | 500 / 60 / 280 | 500 / 500 / 500 | 1,92 × 0,56 | 0,28 | 14 / 45 |
| D · Corte | 380 / 50 / 213 | 400 / 383 / 383 | 1,84 × 0,64 | 0,20 | 14 / 45 |
| D · Barrido | 500 / 50 / 280 | 500 / 500 / 500 | 1,84 × 1,05 | 0,20 | 14 / 45 |
| D · Carga | 500 / 60 / 280 | 500 / 500 / 500 | 1,99 × 0,47 | 0,35 | 14 / 45 |

### F · Vigía sin carne · ID 2

Vida máxima 7 · 180 situaciones en ambos sentidos · 0 fallos.

| Gesto | A / G / R (ms) | Contacto ↔ (ms) | Límite × altura | Paso | Daño / pausa |
|---|---:|---:|---:|---:|---:|
| D · Estocada | 500 / 50 / 280 | 500 / 500 / 500 | 2,10 × 1,11 | 0,54 | 14 / 45 |
| D · Corte | 500 / 50 / 280 | 500 / 500 / 500 | 1,87 × 1,23 | 0,33 | 14 / 45 |
| D · Bajo | 500 / 50 / 280 | 500 / 500 / 500 | 1,83 × 0,45 | 0,32 | 14 / 45 |
| D · Ascendente | 500 / 50 / 280 | 500 / 500 / 500 | 1,74 → 1,33 × 1,59 | 0,32 | 14 / 45 |
| D · Finta | 500 (+440) / 50 / 280 | 967 / 950 / 942 | 1,93 × 0,63 | 0,13 | 14 / 45 |

### F · Soldado del umbral · ID 24

Vida máxima 8 · 180 situaciones en ambos sentidos · 0 fallos.

**Revisión del brazo armado.** Del Fosero se toma el apoyo que precede a la herramienta y del Necrófago la continuidad de hombro, codo y muñeca. El Soldado lleva una espada corta. La cadera inicia el corte, baja para el tajo bajo y acompaña la extensión de la estocada. El ascendente sale de las piernas y el mazazo se arma delante de la visera. El pie delantero recibe el peso y la pierna trasera se recoge. El puño y el acero siguen el mismo arco aunque el jugador se acerque. Se conserva el ritmo 60/10/30 con las excepciones de la tabla.

En Godot 4.6.3 se revisaron las cinco acciones en ambos sentidos, con y sin estela. La prueba de articulaciones y contacto en `tests/guard_steel.gd` pasó 120 casos del Soldado a 30, 60 y 120 Hz. Se comparó la trayectoria local de la mano y la punta a cuatro distancias por ataque desde un segundo de guardia hasta la recogida. Se comprobaron el primer daño y la rigidez de brazos, piernas y arma. A 1,03 u, la hoja puede quedar detrás de la silueta del jugador en guardia. Se recuperó esta postura a petición del equipo. El roce no causa daño.

| Gesto | A / G / R (ms) | Contacto ↔ (ms) | Límite × altura | Paso | Daño / pausa |
|---|---:|---:|---:|---:|---:|
| D · Corte | 500 / 50 / 280 | 500 / 500 / 500 | 1,68 × 1,04 | 0,36 | 14 / 45 |
| D · Bajo | 496 / 50 / 278 | 500 / 500 / 500 | 1,96 × 0,50 | 0,51 | 14 / 45 |
| D · Estocada | 500 / 50 / 280 | 500 / 500 / 500 | 2,37 × 1,18 | 0,76 | 14 / 45 |
| D · Ascendente | 360 / 50 / 202 | 367 / 367 / 367 | 1,80 × 1,82 | 0,48 | 14 / 45 |
| D · Mazazo | 500 / 60 / 280 | 500 / 500 / 500 | 2,54 × 0,65 | 0,72 | 14 / 82 |

### F · Porteador febril · ID 25

Vida máxima 8 · 180 situaciones en ambos sentidos · 0 fallos.

El empuje usa la clave interna `THRUST`. El borde de la campana pasa de una carga de −0,42 rad a 0,22 rad al golpear. La estela va unida al bronce.

| Gesto | A / G / R (ms) | Contacto ↔ (ms) | Límite × altura | Paso | Daño / pausa |
|---|---:|---:|---:|---:|---:|
| D · Barrido | 460 / 60 / 258 | 467 / 467 / 467 | 1,69 → 1,57 × 1,35 | 0,37 | 14 / 82 |
| D · Empuje | 390 / 50 / 218 | 400 / 400 / 392 | 1,69 → 1,57 × 1,18 | 0,37 | 14 / 45 |
| D · Mazazo | 500 / 60 / 280 | 500 / 500 / 500 | 1,60 → 1,48 × 0,65 | 0,28 | 14 / 82 |
| D · Bajo | 460 / 50 / 258 | 467 / 467 / 467 | 1,69 → 1,57 × 0,69 | 0,37 | 14 / 45 |
| D · Ascendente | 410 / 50 / 230 | 433 / 417 / 417 | 1,57 → 1,45 × 2,08 | 0,25 | 14 / 45 |

### F · Lancero de ronda · ID 26

Vida máxima 8 · 180 situaciones en ambos sentidos · 0 fallos.

**Revisión del agarre.** Como en el pico del Fosero, la mano de atrás impulsa y la de delante orienta la punta. La estocada avanza por el eje, el corte lo hace girar y el bajo nace de la flexión de las piernas. En la finta se recoge la punta antes del impulso real. En el mazazo se levanta el asta y se frena con ambas manos. Se aplica la recuperación del apoyo del Necrófago. Los puños recuperan la separación de la ilustración original. En el corte, el apoyo trasero compensa la palanca más larga. Se mantienen la guardia horizontal y el gesto completo de cada ataque a cualquier distancia. Se conserva el ritmo 60/10/30 de la tabla y se mide aparte el amago.

En Godot 4.6.3 se revisaron los cinco ataques hacia ambos lados, con y sin estela. `tests/guard_steel.gd` pasó 120 casos del Lancero con las mismas distancias de prueba y frecuencias que el Soldado. Se compararon el recorrido de la mano y la punta y el desplazamiento del codo. El paso atrás de la finta conserva el balanceo de la marcha. A 1,03 u, el asta en guardia puede cruzar la silueta del jugador y asomar por el lado opuesto sin causar daño. En ambos rivales se comprobó la pausa a 720p, 1080p y 4K. Pasaron el contacto al borde, el cruce en esquiva, la respuesta con armas cortas y el desvío. `rival_impact.gd` pasó los 4044 casos.

| Gesto | A / G / R (ms) | Contacto ↔ (ms) | Límite × altura | Paso | Daño / pausa |
|---|---:|---:|---:|---:|---:|
| D · Estocada | 500 / 50 / 280 | 500 / 500 / 500 | 2,37 × 1,18 | 0,76 | 14 / 45 |
| D · Corte | 500 / 50 / 280 | 500 / 500 / 500 | 1,68 × 0,83 | 0,36 | 14 / 45 |
| D · Bajo | 500 / 50 / 280 | 500 / 500 / 500 | 1,96 × 0,50 | 0,51 | 14 / 45 |
| D · Finta | 500 (+440) / 50 / 280 | 967 / 950 / 942 | 2,02 × 1,29 | 0,70 | 14 / 45 |
| D · Mazazo | 500 / 60 / 280 | 500 / 500 / 500 | 2,54 × 0,86 | 0,72 | 14 / 82 |

## Rango C

### C · Homúnculo · ID 3

Vida máxima 12 · 198 situaciones en ambos sentidos · 0 fallos.

| Gesto | A / G / R (ms) | Contacto ↔ (ms) | Límite × altura | Paso | Daño / pausa |
|---|---:|---:|---:|---:|---:|
| D · Mordida | 460 / 60 / 255 | 467 / 467 / 467 | 1,80 × 1,29 | 0,28 | 17 / 82 |
| D · Cepo aéreo | 1210 / 60 / 300 | 1233 / 1217 / 1208 | 1,94 × 1,64 | 0,42 | 17 / 45 |
| M · Desgarro del suelo | 710 / 380 / 620 | 933 / 933 / 933 | 3,42 × 0,49 | 0,00 | 17 / 45 |
| D · Pinza ascendente | 490 / 60 / 275 | 500 / 500 / 492 | 2,00 → 1,84 × 2,52 | 0,39 | 17 / 45 |
| M · Sístole | 1120 / 480 / 1030 | 1200 / 1200 / 1200 | 2,94 × 1,70 | 0,00 | 17 / 82 |
| M · Mirada perforante | 1030 / 460 / 870 | 1133 / 1117 / 1108 | 4,72 × 1,21 | 0,00 | 17 / 82 |

### C · Lobo del alba · ID 4

Vida máxima 12 · 216 situaciones en ambos sentidos · 0 fallos.

| Gesto | A / G / R (ms) | Contacto ↔ (ms) | Límite × altura | Paso | Daño / pausa |
|---|---:|---:|---:|---:|---:|
| D · Salto | 500 / 60 / 280 | 500 / 500 / 500 | 1,68 × 0,71 | 0,15 | 17 / 45 |
| D · Bajo | 360 / 50 / 202 | 367 / 367 / 367 | 1,76 × 0,26 | 0,23 | 17 / 45 |
| D · Corte | 360 / 50 / 202 | 367 / 367 / 367 | 1,56 × 0,69 | 0,02 | 17 / 45 |
| D · Carga | 500 / 60 / 280 | 500 / 500 / 500 | 1,76 × 0,71 | 0,22 | 17 / 45 |
| D · Ascendente | 370 / 50 / 207 | 400 / 383 / 375 | 1,65 × 1,11 | 0,11 | 17 / 45 |
| D · Finta | 360 (+240) / 50 / 202 | 633 / 617 / 608 | 1,81 × 0,26 | 0,11 | 17 / 45 |

### C · Murciélago de sangre · ID 5

Vida máxima 12 · 210 situaciones en ambos sentidos · 0 fallos.

El virote nace entre los colmillos, a 0,58 del eje y 1,08 sobre el suelo del lanzador. Se comprobó el punto de salida en los dos perfiles.

| Gesto | A / G / R (ms) | Contacto ↔ (ms) | Límite × altura | Paso | Daño / pausa |
|---|---:|---:|---:|---:|---:|
| D · Picado | 500 / 60 / 280 | 500 / 500 / 500 | 1,70 → 1,58 × 1,16 | 0,27 | 17 / 45 |
| D · Corte | 474 / 50 / 265 | 500 / 483 / 475 | 1,70 → 1,58 × 0,92 | 0,27 | 17 / 45 |
| D · Salto | 500 / 60 / 280 | 500 / 500 / 500 | 1,70 → 1,58 × 1,05 | 0,27 | 17 / 45 |
| D · Bajo | 500 / 50 / 280 | 500 / 500 / 500 | 1,70 → 1,58 × 0,50 | 0,27 | 17 / 45 |
| D · Ascendente | 360 / 50 / 202 | 367 / 367 / 367 | 1,66 → 1,54 × 1,32 | 0,23 | 17 / 45 |
| M · Virote | 550 / 605 / 298 | 967 / 950 / 942 | 5,30 × 1,24 | 0,00 | 17 / 45 |

### C · Salteador de nichos · ID 27

Vida máxima 14 · 288 situaciones en ambos sentidos · 0 fallos.

| Gesto | A / G / R (ms) | Contacto ↔ (ms) | Límite × altura | Paso | Daño / pausa |
|---|---:|---:|---:|---:|---:|
| D · Salto | 500 / 60 / 280 | 500 / 500 / 500 | 2,08 → 1,96 × 1,68 | 0,67 | 17 / 45 |
| D · Bajo | 360 / 50 / 202 | 367 / 367 / 367 | 2,08 → 1,96 × 1,04 | 0,51 | 17 / 45 |
| D · Corte | 400 / 50 / 224 | 400 / 400 / 400 | 2,08 → 1,96 × 1,20 | 0,68 | 17 / 45 |
| D · Finta | 400 (+440) / 50 / 224 | 867 / 850 / 842 | 2,08 → 1,96 × 1,05 | 0,61 | 17 / 45 |
| D · Ascendente | 440 / 50 / 246 | 467 / 450 / 442 | 1,91 → 1,79 × 2,36 | 0,54 | 17 / 45 |
| D · Mazazo | 500 / 60 / 280 | 500 / 500 / 500 | 1,97 → 1,85 × 1,14 | 0,61 | 17 / 82 |
| D · Estocada | 440 / 50 / 246 | 467 / 450 / 442 | 2,08 → 1,96 × 1,42 | 0,72 | 17 / 45 |
| D · Barrido | 440 / 50 / 246 | 467 / 450 / 442 | 2,08 → 1,96 × 1,68 | 0,48 | 17 / 45 |

### C · Carcelero del hierro · ID 28

Vida máxima 14 · 216 situaciones en ambos sentidos · 0 fallos.

| Gesto | A / G / R (ms) | Contacto ↔ (ms) | Límite × altura | Paso | Daño / pausa |
|---|---:|---:|---:|---:|---:|
| D · Mazazo | 720 / 60 / 430 | 733 / 733 / 725 | 2,34 → 2,22 × 0,65 | 0,72 | 17 / 82 |
| D · Barrido | 650 / 60 / 390 | 667 / 650 / 650 | 2,44 → 2,32 × 1,25 | 0,69 | 17 / 82 |
| D · Aplastamiento | 720 / 60 / 430 | 733 / 733 / 725 | 2,35 → 2,23 × 1,02 | 0,72 | 24 / 82 |
| D · Carga | 650 / 60 / 390 | 667 / 650 / 650 | 2,44 → 2,32 × 1,42 | 0,72 | 17 / 82 |
| D · Ascendente | 650 / 60 / 390 | 667 / 650 / 650 | 2,09 → 1,97 × 2,58 | 0,72 | 17 / 82 |
| D · Bajo | 650 / 60 / 390 | 667 / 650 / 650 | 2,36 → 2,24 × 0,50 | 0,72 | 17 / 82 |

### C · Acólito del rescoldo · ID 29

Vida máxima 14 · 234 situaciones en ambos sentidos · 0 fallos.

El virote y la brasa coinciden a 1,10 del eje y 1,08 de altura. Al soltar la onda, la carga desciende desde la brasa a 0,41 de altura hasta el frente a 0,22.

| Gesto | A / G / R (ms) | Contacto ↔ (ms) | Límite × altura | Paso | Daño / pausa |
|---|---:|---:|---:|---:|---:|
| M · Sello | 610 / 190 / 391 | 633 / 617 / 617 | r 0,69 × 1,86 | 0,00 | 17 / 45 |
| D · Barrido | 500 / 50 / 280 | 500 / 500 / 500 | 1,60 → 1,48 × 1,14 | 0,24 | 17 / 45 |
| M · Virote | 610 / 538 / 391 | 933 / 933 / 933 | 5,30 × 1,24 | 0,00 | 17 / 45 |
| D · Bajo | 500 / 50 / 280 | 500 / 500 / 500 | 1,60 → 1,48 × 0,50 | 0,24 | 17 / 45 |
| D · Ascendente | 484 / 50 / 271 | 500 / 483 / 483 | 1,57 → 1,45 × 1,80 | 0,21 | 17 / 45 |
| M · Onda | 610 / 743 / 391 | 1067 / 1050 / 1050 | 5,30 × 0,46 | 0,00 | 17 / 45 |
| D · Siega | 500 / 50 / 280 | 500 / 500 / 500 | 1,60 → 1,48 × 1,06 | 0,18 | 17 / 45 |

## Rango X del catálogo

### X · Patriarca del alba · ID 55

Vida máxima 96 · 480 situaciones en ambos sentidos · 0 fallos.

| Gesto | A / G / R (ms) | Contacto ↔ (ms) | Límite × altura | Paso | Daño / pausa |
|---|---:|---:|---:|---:|---:|
| D · Salto | 570 / 60 / 300 | 600 / 583 / 575 | 5,04 → 4,68 × 1,78 | 0,10 | 31 / 82 |
| D · Bajo | 430 / 50 / 241 | 433 / 433 / 433 | 4,92 → 4,56 × 1,33 | 0,10 | 31 / 45 |
| D · Corte | 430 / 50 / 241 | 433 / 433 / 433 | 4,92 → 4,56 × 1,78 | 0,10 | 31 / 45 |
| D · Carga | 570 / 60 / 300 | 600 / 583 / 575 | 5,04 → 4,68 × 1,78 | 0,10 | 31 / 82 |
| D · Ascendente | 530 / 60 / 297 | 533 / 533 / 533 | 4,49 → 4,13 × 2,86 | 0,10 | 31 / 82 |
| M · Eclipse | 880 / 240 / 560 | 900 / 883 / 883 | r 0,72 × 2,52 | 0,00 | 31 / 45 |
| M · Eclipse en furia | 739 / 240 / 560 | 767 / 750 / 742 | r 0,72 × 2,52 | 0,00 | 31 / 45 |
| M · Marea | 830 / 710 / 520 | 833 / 833 / 833 | r 0,42 × 0,62 | 0,00 | 31 / 45 |
| M · Marea en furia | 697 / 710 / 520 | 700 / 700 / 700 | r 0,42 × 0,62 | 0,00 | 31 / 45 |
| M · Lluvia | 1020 / 820 / 620 | 1033 / 1033 / 1025 | r 0,38 × 3,15 | 0,00 | 31 / 45 |
| M · Lluvia en furia | 857 / 820 / 620 | 867 / 867 / 858 | r 0,38 × 3,15 | 0,00 | 31 / 45 |
| M · Pinza | 940 / 680 / 590 | 1400 / 1383 / 1383 | r 0,35 × 2,38 | 0,00 | 31 / 45 |
| M · Pinza en furia | 790 / 680 / 590 | 1233 / 1233 / 1233 | r 0,35 × 2,38 | 0,00 | 31 / 45 |
| M · Falla | 1060 / 760 / 730 | 1300 / 1300 / 1292 | r 0,47 × 1,08 | 0,00 | 31 / 45 |
| M · Falla en furia | 890 / 760 / 730 | 1133 / 1117 / 1117 | r 0,47 × 1,08 | 0,00 | 31 / 45 |

## Rango X durante las bóvedas

### X · Patriarca del alba · ID 55 · Cripta del diezmo

Vida máxima 158 · 480 situaciones en ambos sentidos · 0 fallos.

| Gesto | A / G / R (ms) | Contacto ↔ (ms) | Límite × altura | Paso | Daño / pausa |
|---|---:|---:|---:|---:|---:|
| D · Salto | 570 / 60 / 300 | 600 / 583 / 575 | 5,04 → 4,68 × 1,78 | 0,10 | 31 / 82 |
| D · Bajo | 430 / 50 / 241 | 433 / 433 / 433 | 4,92 → 4,56 × 1,33 | 0,10 | 31 / 45 |
| D · Corte | 430 / 50 / 241 | 433 / 433 / 433 | 4,92 → 4,56 × 1,78 | 0,10 | 31 / 45 |
| D · Carga | 570 / 60 / 300 | 600 / 583 / 575 | 5,04 → 4,68 × 1,78 | 0,10 | 31 / 82 |
| D · Ascendente | 530 / 60 / 297 | 533 / 533 / 533 | 4,49 → 4,13 × 2,86 | 0,10 | 31 / 82 |
| M · Eclipse | 880 / 240 / 560 | 900 / 883 / 883 | r 0,72 × 2,52 | 0,00 | 31 / 45 |
| M · Eclipse en furia | 739 / 240 / 560 | 767 / 750 / 742 | r 0,72 × 2,52 | 0,00 | 31 / 45 |
| M · Marea | 830 / 710 / 520 | 833 / 833 / 833 | r 0,42 × 0,62 | 0,00 | 31 / 45 |
| M · Marea en furia | 697 / 710 / 520 | 700 / 700 / 700 | r 0,42 × 0,62 | 0,00 | 31 / 45 |
| M · Lluvia | 1020 / 820 / 620 | 1033 / 1033 / 1025 | r 0,38 × 3,15 | 0,00 | 31 / 45 |
| M · Lluvia en furia | 857 / 820 / 620 | 867 / 867 / 858 | r 0,38 × 3,15 | 0,00 | 31 / 45 |
| M · Pinza | 940 / 680 / 590 | 1400 / 1383 / 1383 | r 0,35 × 2,38 | 0,00 | 31 / 45 |
| M · Pinza en furia | 790 / 680 / 590 | 1233 / 1233 / 1233 | r 0,35 × 2,38 | 0,00 | 31 / 45 |
| M · Falla | 1060 / 760 / 730 | 1300 / 1300 / 1292 | r 0,47 × 1,08 | 0,00 | 31 / 45 |
| M · Falla en furia | 890 / 760 / 730 | 1133 / 1117 / 1117 | r 0,47 × 1,08 | 0,00 | 31 / 45 |

### X · Tocón de la horca · ID 44 · Raíces del patíbulo

Vida máxima 64 · 270 situaciones en ambos sentidos · 0 fallos.

| Gesto | A / G / R (ms) | Contacto ↔ (ms) | Límite × altura | Paso | Daño / pausa |
|---|---:|---:|---:|---:|---:|
| D · Mazazo | 720 / 60 / 403 | 733 / 733 / 725 | 2,54 × 0,65 | 0,61 | 30 / 82 |
| D · Barrido | 681 / 60 / 381 | 700 / 683 / 683 | 2,11 × 1,44 | 0,48 | 30 / 82 |
| D · Aplastamiento | 720 / 60 / 403 | 733 / 733 / 725 | 2,21 × 1,84 | 0,61 | 42 / 82 |
| M · Temblor | 1357 / 210 / 968 | 1367 / 1367 / 1358 | r 2,65 × 0,63 | 0,00 | 42 / 82 |
| D · Ascendente | 520 / 50 / 291 | 533 / 533 / 525 | 1,80 × 2,36 | 0,33 | 30 / 45 |
| D · Carga | 720 / 60 / 403 | 733 / 733 / 725 | 1,95 × 1,42 | 0,48 | 30 / 82 |
| M · Erupción | 798 / 270 / 546 | 800 / 800 / 800 | r 0,96 × 2,10 | 0,00 | 30 / 82 |
| M · Onda | 646 / 835 / 546 | 1200 / 1183 / 1183 | 5,30 × 0,46 | 0,00 | 30 / 45 |

### X · Pontífice de la muda · ID 20 · Archivo de las ánimas

Vida máxima 76 · 330 situaciones en ambos sentidos · 0 fallos.

| Gesto | A / G / R (ms) | Contacto ↔ (ms) | Límite × altura | Paso | Daño / pausa |
|---|---:|---:|---:|---:|---:|
| M · Sello | 775 / 200 / 378 | 800 / 783 / 775 | r 0,69 × 1,86 | 0,00 | 33 / 45 |
| D · Estocada | 570 / 50 / 319 | 600 / 583 / 575 | 2,37 × 1,18 | 0,56 | 33 / 45 |
| M · Virote | 646 / 605 / 378 | 1033 / 1033 / 1033 | 5,30 × 1,24 | 0,00 | 33 / 45 |
| M · Onda | 646 / 835 / 378 | 1200 / 1183 / 1183 | 5,30 × 0,46 | 0,00 | 33 / 45 |
| M · Erupción | 775 / 200 / 378 | 800 / 783 / 775 | r 0,96 × 2,10 | 0,00 | 33 / 82 |
| M · Temblor | 1341 / 210 / 946 | 1367 / 1350 / 1342 | r 2,65 × 0,63 | 0,00 | 47 / 82 |
| D · Finta | 570 (+440) / 50 / 319 | 1067 / 1033 / 1017 | 2,02 × 0,72 | 0,12 | 33 / 45 |
| D · Picado | 720 / 60 / 403 | 733 / 733 / 725 | 2,03 × 1,69 | 0,51 | 33 / 45 |
| D · Siega | 570 / 50 / 319 | 600 / 583 / 575 | ±2,22 × 1,06 | 0,18 | 33 / 45 |
| D · Barrido | 570 / 50 / 319 | 600 / 583 / 575 | 2,11 × 1,44 | 0,48 | 33 / 45 |

### X · Iria del cristal · ID 49 · Caverna de las agujas

Vida máxima 87 · 300 situaciones en ambos sentidos · 0 fallos.

| Gesto | A / G / R (ms) | Contacto ↔ (ms) | Límite × altura | Paso | Daño / pausa |
|---|---:|---:|---:|---:|---:|
| D · Estocada | 570 / 50 / 319 | 600 / 583 / 575 | 2,37 × 1,18 | 0,57 | 35 / 45 |
| M · Escarcha | 602 / 190 / 378 | 633 / 617 / 608 | 2,84 × 0,49 | 0,00 | 35 / 45 |
| D · Ascendente | 430 / 50 / 241 | 433 / 433 / 433 | 1,80 × 2,36 | 0,29 | 35 / 45 |
| D · Picado | 634 / 60 / 355 | 667 / 650 / 642 | 2,03 × 1,69 | 0,52 | 35 / 45 |
| D · Barrido | 570 / 50 / 319 | 600 / 583 / 575 | 2,11 × 1,44 | 0,48 | 35 / 45 |
| D · Finta | 544 (+440) / 50 / 305 | 1033 / 1000 / 992 | 2,02 × 0,72 | 0,13 | 35 / 45 |
| M · Sello | 610 / 190 / 329 | 633 / 617 / 617 | r 0,69 × 1,86 | 0,00 | 35 / 45 |
| M · Virote | 610 / 605 / 329 | 1000 / 1000 / 1000 | 5,30 × 1,24 | 0,00 | 35 / 45 |
| M · Onda | 610 / 835 / 329 | 1167 / 1150 / 1142 | 5,30 × 0,46 | 0,00 | 35 / 45 |

### X · Alcaide de la jaula · ID 50 · Cárcel de la cumbre

Vida máxima 87 · 312 situaciones en ambos sentidos · 0 fallos.

| Gesto | A / G / R (ms) | Contacto ↔ (ms) | Límite × altura | Paso | Daño / pausa |
|---|---:|---:|---:|---:|---:|
| D · Mazazo | 720 / 60 / 403 | 733 / 733 / 725 | 2,54 × 0,65 | 0,57 | 35 / 82 |
| D · Siega | 687 / 60 / 384 | 700 / 700 / 692 | ±2,22 × 1,06 | 0,18 | 35 / 82 |
| D · Carga | 720 / 60 / 403 | 733 / 733 / 725 | 1,95 × 1,42 | 0,44 | 35 / 82 |
| D · Aplastamiento | 720 / 60 / 403 | 733 / 733 / 725 | 2,21 × 1,84 | 0,57 | 49 / 82 |
| M · Temblor | 1341 / 210 / 946 | 1367 / 1350 / 1342 | r 2,65 × 0,63 | 0,00 | 49 / 82 |
| D · Ascendente | 520 / 50 / 291 | 533 / 533 / 525 | 1,80 × 2,36 | 0,29 | 35 / 45 |
| M · Erupción | 775 / 260 / 502 | 800 / 783 / 775 | r 0,96 × 2,10 | 0,00 | 35 / 82 |
| D · Barrido | 720 / 60 / 403 | 733 / 733 / 725 | 2,11 × 1,44 | 0,48 | 35 / 82 |
| D · Bajo | 570 / 50 / 319 | 600 / 583 / 575 | 1,96 × 0,50 | 0,45 | 35 / 45 |

### X · Sol insepulto · ID 51 · Tumba del sol

Vida máxima 112 · 330 situaciones en ambos sentidos · 0 fallos.

| Gesto | A / G / R (ms) | Contacto ↔ (ms) | Límite × altura | Paso | Daño / pausa |
|---|---:|---:|---:|---:|---:|
| M · Erupción | 692 / 200 / 366 | 700 / 700 / 692 | r 0,96 × 2,10 | 0,00 | 39 / 82 |
| D · Barrido | 570 / 50 / 319 | 600 / 583 / 575 | 2,11 × 1,44 | 0,48 | 39 / 45 |
| M · Sello | 692 / 200 / 366 | 700 / 700 / 692 | r 0,69 × 1,86 | 0,00 | 39 / 45 |
| M · Virote | 646 / 605 / 366 | 1033 / 1033 / 1033 | 5,30 × 1,24 | 0,00 | 39 / 45 |
| M · Temblor | 1281 / 210 / 946 | 1300 / 1283 / 1283 | r 2,65 × 0,63 | 0,00 | 55 / 82 |
| D · Siega | 570 / 50 / 319 | 600 / 583 / 575 | ±2,22 × 1,06 | 0,18 | 39 / 45 |
| D · Ascendente | 520 / 50 / 291 | 533 / 533 / 525 | 1,80 × 2,36 | 0,27 | 39 / 45 |
| D · Estocada | 570 / 50 / 319 | 600 / 583 / 575 | 2,37 × 1,18 | 0,55 | 39 / 45 |
| M · Onda | 646 / 835 / 366 | 1200 / 1183 / 1183 | 5,30 × 0,46 | 0,00 | 39 / 45 |
| D · Aplastamiento | 720 / 60 / 403 | 733 / 733 / 725 | 2,21 × 1,84 | 0,55 | 55 / 82 |

### X · Draco de la caldera · ID 22 · Fragua de los gigantes

Vida máxima 99 · 372 situaciones en ambos sentidos · 0 fallos.

| Gesto | A / G / R (ms) | Contacto ↔ (ms) | Límite × altura | Paso | Daño / pausa |
|---|---:|---:|---:|---:|---:|
| M · Erupción | 866 / 280 / 459 | 867 / 867 / 867 | r 0,96 × 2,10 | 0,00 | 37 / 82 |
| D · Barrido | 570 / 50 / 319 | 600 / 583 / 575 | 2,11 × 1,44 | 0,48 | 37 / 45 |
| M · Temblor | 1407 / 210 / 946 | 1433 / 1417 / 1408 | r 2,65 × 0,63 | 0,00 | 52 / 82 |
| M · Onda | 646 / 835 / 459 | 1200 / 1183 / 1183 | 5,30 × 0,46 | 0,00 | 37 / 45 |
| M · Virote | 646 / 605 / 459 | 1033 / 1033 / 1033 | 5,30 × 1,24 | 0,00 | 37 / 45 |
| D · Carga | 720 / 60 / 403 | 733 / 733 / 725 | 1,95 × 1,42 | 0,40 | 37 / 45 |
| D · Mazazo | 720 / 60 / 403 | 733 / 733 / 725 | 2,54 × 0,65 | 0,53 | 37 / 82 |
| D · Salto | 720 / 60 / 403 | 733 / 733 / 725 | 1,85 × 1,18 | 0,30 | 37 / 45 |
| D · Aplastamiento | 720 / 60 / 403 | 733 / 733 / 725 | 2,21 × 1,84 | 0,53 | 52 / 82 |
| D · Siega | 570 / 50 / 319 | 600 / 583 / 575 | ±2,22 × 1,06 | 0,18 | 37 / 45 |
| D · Picado | 720 / 60 / 403 | 733 / 733 / 725 | 2,03 × 1,69 | 0,48 | 37 / 45 |

### X · Draco del último faro · ID 53 · Bodega de los náufragos

Vida máxima 112 · 372 situaciones en ambos sentidos · 0 fallos.

| Gesto | A / G / R (ms) | Contacto ↔ (ms) | Límite × altura | Paso | Daño / pausa |
|---|---:|---:|---:|---:|---:|
| D · Barrido | 570 / 50 / 319 | 600 / 583 / 575 | 2,11 × 1,44 | 0,48 | 39 / 45 |
| D · Estocada | 570 / 50 / 319 | 600 / 583 / 575 | 2,37 × 1,18 | 0,55 | 39 / 45 |
| D · Aplastamiento | 720 / 60 / 403 | 733 / 733 / 725 | 2,21 × 1,84 | 0,55 | 55 / 82 |
| M · Temblor | 1176 / 210 / 946 | 1200 / 1183 / 1175 | r 2,65 × 0,63 | 0,00 | 55 / 82 |
| D · Picado | 634 / 60 / 355 | 667 / 650 / 642 | 2,03 × 1,69 | 0,50 | 39 / 45 |
| D · Carga | 659 / 60 / 369 | 667 / 667 / 658 | 1,95 × 1,42 | 0,42 | 39 / 45 |
| D · Finta | 558 (+440) / 50 / 312 | 1033 / 1017 / 1000 | 2,02 × 0,72 | 0,11 | 39 / 45 |
| D · Ascendente | 446 / 50 / 250 | 467 / 450 / 450 | 1,80 × 2,36 | 0,27 | 39 / 45 |
| M · Onda | 610 / 835 / 230 | 1167 / 1150 / 1142 | 5,30 × 0,46 | 0,00 | 39 / 45 |
| M · Erupción | 610 / 210 / 230 | 633 / 617 / 617 | r 0,96 × 2,10 | 0,00 | 39 / 82 |
| M · Virote | 610 / 605 / 230 | 1000 / 1000 / 1000 | 5,30 × 1,24 | 0,00 | 39 / 45 |

### X · Ángel del sudario · ID 19 · Gruta de los ahogados

Vida máxima 76 · 348 situaciones en ambos sentidos · 0 fallos.

| Gesto | A / G / R (ms) | Contacto ↔ (ms) | Límite × altura | Paso | Daño / pausa |
|---|---:|---:|---:|---:|---:|
| D · Estocada | 570 / 50 / 319 | 600 / 583 / 575 | 2,37 × 1,18 | 0,56 | 33 / 45 |
| D · Picado | 530 / 60 / 297 | 533 / 533 / 533 | 2,03 × 1,69 | 0,51 | 33 / 45 |
| D · Ascendente | 430 / 50 / 241 | 433 / 433 / 433 | 1,80 × 2,36 | 0,28 | 33 / 45 |
| D · Finta | 508 (+440) / 50 / 285 | 1000 / 967 / 950 | 2,02 × 0,72 | 0,12 | 33 / 45 |
| M · Virote | 570 / 605 / 210 | 967 / 967 / 958 | 5,30 × 1,24 | 0,00 | 33 / 45 |
| D · Siega | 570 / 50 / 319 | 600 / 583 / 575 | ±2,22 × 1,06 | 0,18 | 33 / 45 |
| D · Bajo | 570 / 50 / 319 | 600 / 583 / 575 | 1,96 × 0,50 | 0,44 | 33 / 45 |
| M · Sello | 570 / 170 / 210 | 600 / 583 / 575 | r 0,69 × 1,86 | 0,00 | 33 / 45 |
| D · Carga | 616 / 60 / 345 | 633 / 617 / 617 | 1,95 × 1,42 | 0,43 | 33 / 45 |
| D · Aplastamiento | 720 / 60 / 403 | 733 / 733 / 725 | 2,21 × 1,84 | 0,56 | 47 / 82 |

### X · Relojero de vísperas · ID 47 · Pagoda de las máscaras

Vida máxima 74 · 306 situaciones en ambos sentidos · 0 fallos.

| Gesto | A / G / R (ms) | Contacto ↔ (ms) | Límite × altura | Paso | Daño / pausa |
|---|---:|---:|---:|---:|---:|
| D · Mazazo | 720 / 60 / 403 | 733 / 733 / 725 | 2,54 × 0,65 | 0,63 | 32 / 82 |
| D · Siega | 570 / 50 / 319 | 600 / 583 / 575 | ±2,22 × 1,06 | 0,18 | 32 / 45 |
| D · Aplastamiento | 720 / 60 / 403 | 733 / 733 / 725 | 2,21 × 1,84 | 0,61 | 45 / 82 |
| M · Temblor | 1242 / 210 / 946 | 1267 / 1250 / 1242 | r 2,65 × 0,63 | 0,00 | 45 / 82 |
| D · Carga | 689 / 60 / 386 | 700 / 700 / 692 | 1,95 × 1,42 | 0,50 | 32 / 45 |
| D · Finta | 570 (+440) / 50 / 319 | 1067 / 1033 / 1017 | 2,02 × 0,72 | 0,19 | 32 / 45 |
| D · Ascendente | 520 / 50 / 291 | 533 / 533 / 525 | 1,80 × 2,36 | 0,35 | 32 / 45 |
| M · Sello | 638 / 230 / 403 | 667 / 650 / 642 | r 0,69 × 1,86 | 0,00 | 32 / 45 |
| M · Virote | 638 / 605 / 403 | 1033 / 1033 / 1025 | 5,30 × 1,24 | 0,00 | 32 / 45 |

### X · Soberano sin sepulcro · ID 23 · Basílica invertida

Vida máxima 99 · 384 situaciones en ambos sentidos · 0 fallos.

| Gesto | A / G / R (ms) | Contacto ↔ (ms) | Límite × altura | Paso | Daño / pausa |
|---|---:|---:|---:|---:|---:|
| D · Estocada | 570 / 50 / 319 | 600 / 583 / 575 | 2,37 × 1,18 | 0,53 | 37 / 45 |
| D · Carga | 659 / 60 / 369 | 667 / 667 / 658 | 1,95 × 1,42 | 0,40 | 37 / 45 |
| D · Finta | 570 (+440) / 50 / 319 | 1067 / 1033 / 1017 | 2,02 × 0,72 | 0,09 | 37 / 45 |
| D · Aplastamiento | 720 / 60 / 403 | 733 / 733 / 725 | 2,21 × 1,84 | 0,53 | 52 / 82 |
| D · Ascendente | 477 / 50 / 267 | 500 / 483 / 483 | 1,80 × 2,36 | 0,25 | 37 / 45 |
| D · Picado | 634 / 60 / 355 | 667 / 650 / 642 | 2,03 × 1,69 | 0,48 | 37 / 45 |
| D · Bajo | 570 / 50 / 319 | 600 / 583 / 575 | 1,96 × 0,50 | 0,41 | 37 / 45 |
| D · Siega | 570 / 50 / 319 | 600 / 583 / 575 | ±2,22 × 1,06 | 0,18 | 37 / 45 |
| M · Onda | 610 / 835 / 175 | 1167 / 1150 / 1142 | 5,30 × 0,46 | 0,00 | 37 / 45 |
| M · Sello | 610 / 150 / 175 | 633 / 617 / 617 | r 0,69 × 1,86 | 0,00 | 37 / 45 |
| D · Corte | 570 / 50 / 319 | 600 / 583 / 575 | 1,68 × 1,20 | 0,13 | 37 / 45 |

### X · Toro del bronce · ID 10 · Mina del bronce

Vida máxima 36 · 276 situaciones en ambos sentidos · 0 fallos.

| Gesto | A / G / R (ms) | Contacto ↔ (ms) | Límite × altura | Paso | Daño / pausa |
|---|---:|---:|---:|---:|---:|
| D · Carga | 665 / 60 / 372 | 667 / 667 / 667 | 2,37 → 2,25 × 1,42 | 0,59 | 23 / 45 |
| D · Mazazo | 708 / 60 / 396 | 733 / 717 / 708 | 2,30 → 2,18 × 0,65 | 0,59 | 23 / 82 |
| D · Aplastamiento | 720 / 60 / 403 | 733 / 733 / 725 | 2,37 → 2,25 × 1,84 | 0,59 | 33 / 82 |
| M · Temblor | 1226 / 210 / 968 | 1233 / 1233 / 1225 | r 2,65 × 0,63 | 0,00 | 33 / 82 |
| D · Salto | 640 / 60 / 359 | 667 / 650 / 642 | 2,37 → 2,25 × 1,18 | 0,59 | 23 / 45 |
| D · Ascendente | 502 / 50 / 281 | 533 / 517 / 508 | 2,35 → 2,23 × 2,36 | 0,54 | 23 / 45 |
| D · Barrido | 570 / 50 / 319 | 600 / 583 / 575 | 2,37 → 2,25 × 1,44 | 0,48 | 23 / 45 |
| M · Onda | 616 / 835 / 546 | 1167 / 1150 / 1150 | 5,30 × 0,46 | 0,00 | 23 / 45 |
