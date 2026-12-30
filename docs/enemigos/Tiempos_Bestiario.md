# Fichas de combate · tiempos de partida

Mediciones de Echoes of Dawn en Godot 4.6.3. Ver [criterios y pruebas](Combate_Mandragora.md) y [anatomía e impulso](Impulso_Bestiario.md). Las dos partes juntas forman la ficha de esta revisión de cada rival.

Tiempos en milisegundos al llamar a `Tactics.begin` en la primera acción. La finta se suma por separado. La columna central indica contacto, vuelo o persistencia según la acción. El alcance en unidades mide el límite de inicio de la técnica con paso incluido. Un blanco dentro de ese límite puede salir del filo, pasar entre columnas o saltar la onda. Se mide el hueco mínimo de pie a pie entre los ejes de ambos cuerpos.

Las ramas son opciones condicionadas por el resultado y la distancia al recuperar el apoyo. Pueden ceder ante un cruce, falta de espacio, enfriamiento, salto o interrupción. Los nombres de las técnicas son las claves del código. Cada medición se contrasta en los dos sentidos.

## 00 · Ratero de la cripta · F

Apoyo mínimo 0.99 u. Tras CUT, cerca LOW y a distancia THRUST.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| CUT | 0 | 430 | 50 | 241 | 2.28 | Sí |
| LOW | 0 | 500 | 50 | 280 | 2.12 | Sí |
| THRUST | 0 | 470 | 50 | 263 | 2.75 | Sí |
| POUNCE | 0 | 500 | 60 | 280 | 3.34 | Sí |
| RISE | 0 | 490 | 50 | 274 | 2.07 | Sí |

## 01 · Roedor del osario · F

Apoyo mínimo 1.32 u. Tras LOW, cerca CUT y a distancia POUNCE.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| LOW | 0 | 460 | 50 | 258 | 2.44 | Sí |
| POUNCE | 0 | 500 | 60 | 280 | 3.52 | Sí |
| CUT | 0 | 380 | 50 | 213 | 2.26 | Sí |
| SWEEP | 0 | 500 | 50 | 280 | 2.35 | Sí |
| RUSH | 0 | 500 | 60 | 280 | 3.71 | Sí |

## 02 · Vigía sin carne · F

Apoyo mínimo 0.99 u. Tras THRUST, cerca CUT y a distancia FEINT.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| THRUST | 0 | 500 | 50 | 280 | 2.47 | Sí |
| CUT | 0 | 500 | 50 | 280 | 2.03 | Sí |
| LOW | 0 | 500 | 50 | 280 | 1.99 | Sí |
| RISE | 0 | 500 | 50 | 280 | 1.88 | Sí |
| FEINT | 440 | 500 | 50 | 280 | 2.27 | Sí |

## 03 · Homúnculo · C

Apoyo mínimo 1.13 u. Tras BITE, cerca RIFT y a distancia PIN.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| BITE | 0 | 460 | 60 | 255 | 2.32 | Sí |
| PIN | 0 | 1210 | 60 | 300 | 3.47 | Sí |
| RIFT | 0 | 710 | 380 | 620 | 3.42 | No |
| SCISSORS | 0 | 490 | 60 | 275 | 2.22 | Sí |
| HEART | 0 | 1120 | 480 | 1030 | 2.94 | No |
| GAZE | 0 | 1030 | 460 | 870 | 4.72 | No |

## 04 · Lobo del alba · C

Apoyo mínimo 1.14 u. Tras POUNCE, cerca LOW y a distancia RUSH.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| POUNCE | 0 | 500 | 60 | 280 | 5.02 | Sí |
| LOW | 0 | 360 | 50 | 202 | 2.09 | Sí |
| CUT | 0 | 360 | 50 | 202 | 2.06 | Sí |
| RUSH | 0 | 500 | 60 | 280 | 3.03 | Sí |
| RISE | 0 | 370 | 50 | 207 | 2.01 | Sí |
| FEINT | 240 | 360 | 50 | 202 | 2.76 | Sí |

## 05 · Murciélago de sangre · C

Apoyo mínimo 1.13 u. Tras DIVE, cerca CUT y a distancia BOLT.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| DIVE | 0 | 500 | 60 | 280 | 3.25 | Sí |
| CUT | 0 | 474 | 50 | 265 | 2.30 | Sí |
| POUNCE | 0 | 500 | 60 | 280 | 3.32 | Sí |
| LOW | 0 | 500 | 50 | 280 | 2.13 | Sí |
| RISE | 0 | 360 | 50 | 202 | 2.12 | Sí |
| BOLT | 0 | 550 | 605 | 298 | 5.30 | No |

## 06 · Viuda del velo · B

Apoyo mínimo 1.10 u. Tras SIGIL, cerca SWEEP y a distancia BOLT.

El barrido requiere tres conjuros consecutivos. Si aún no corresponde, puede esperar.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| SIGIL | 0 | 610 | 190 | 335 | 4.65 | No |
| SWEEP | 0 | 500 | 50 | 280 | 2.16 | Sí |
| BOLT | 0 | 610 | 518 | 335 | 5.30 | No |
| REAP | 0 | 500 | 50 | 280 | 1.86 | Sí |
| LOW | 0 | 500 | 50 | 280 | 2.19 | Sí |
| FEINT | 440 | 500 | 50 | 280 | 2.81 | Sí |
| WAVE | 0 | 610 | 710 | 335 | 5.30 | No |

## 07 · Hiladora de luto · B

Apoyo mínimo 1.10 u. Tras SWEEP, cerca REAP y a distancia THRUST.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| REAP | 0 | 600 | 50 | 336 | 2.15 | Sí |
| LOW | 0 | 600 | 50 | 336 | 2.48 | Sí |
| SWEEP | 0 | 600 | 50 | 336 | 2.45 | Sí |
| RISE | 0 | 459 | 50 | 257 | 2.35 | Sí |
| SIGIL | 0 | 610 | 240 | 440 | 4.65 | No |
| THRUST | 0 | 600 | 50 | 336 | 2.81 | Sí |
| FEINT | 440 | 564 | 50 | 316 | 3.10 | Sí |

## 08 · Oráculo del fango · B

Apoyo mínimo 1.10 u. Tras SIGIL, cerca QUAKE y a distancia WAVE.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| SIGIL | 0 | 1320 | 220 | 660 | 6.40 | No |
| FROST | 0 | 960 | 160 | 480 | 2.84 | No |
| BOLT | 0 | 960 | 605 | 480 | 5.30 | No |
| QUAKE | 0 | 1080 | 180 | 540 | 2.65 | No |
| WAVE | 0 | 960 | 835 | 480 | 5.30 | No |

## 09 · Verdugo de hierro · A

Apoyo mínimo 1.19 u. Tras SWEEP, cerca LOW y a distancia RUSH.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| SLAM | 0 | 720 | 60 | 403 | 3.18 | Sí |
| SWEEP | 0 | 634 | 60 | 355 | 2.84 | Sí |
| CRUSH | 0 | 720 | 60 | 403 | 2.97 | Sí |
| REAP | 0 | 720 | 60 | 403 | 2.54 | Sí |
| RUSH | 0 | 500 | 60 | 280 | 4.38 | Sí |
| RISE | 0 | 520 | 50 | 291 | 2.85 | Sí |
| LOW | 0 | 600 | 50 | 336 | 2.87 | Sí |
| QUAKE | 0 | 1264 | 210 | 946 | 2.65 | No |

## 10 · Toro del bronce · A

Apoyo mínimo 1.19 u. Tras RUSH, cerca SWEEP y a distancia WAVE.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| RUSH | 0 | 500 | 60 | 280 | 4.31 | Sí |
| SLAM | 0 | 708 | 60 | 396 | 2.94 | Sí |
| CRUSH | 0 | 720 | 60 | 403 | 2.90 | Sí |
| QUAKE | 0 | 1226 | 210 | 968 | 2.65 | No |
| POUNCE | 0 | 500 | 60 | 280 | 3.99 | Sí |
| RISE | 0 | 502 | 50 | 281 | 2.81 | Sí |
| SWEEP | 0 | 600 | 50 | 336 | 2.77 | Sí |
| WAVE | 0 | 616 | 835 | 546 | 5.30 | No |

## 11 · Carnicero del pozo · A

Apoyo mínimo 1.19 u. Tras SWEEP, cerca LOW y a distancia THRUST.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| SWEEP | 0 | 720 | 60 | 403 | 2.75 | Sí |
| RUSH | 0 | 500 | 60 | 280 | 4.29 | Sí |
| FEINT | 440 | 600 | 50 | 336 | 3.40 | Sí |
| REAP | 0 | 720 | 60 | 403 | 2.45 | Sí |
| LOW | 0 | 600 | 50 | 336 | 2.78 | Sí |
| CRUSH | 0 | 720 | 60 | 403 | 2.88 | Sí |
| THRUST | 0 | 600 | 50 | 336 | 3.11 | Sí |
| SLAM | 0 | 720 | 60 | 403 | 2.85 | Sí |

## 12 · Devorador de escarcha · A+

Apoyo mínimo 1.17 u. Tras POUNCE, cerca SWEEP y a distancia WAVE.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| POUNCE | 0 | 500 | 60 | 280 | 4.04 | Sí |
| FROST | 0 | 469 | 200 | 370 | 2.84 | No |
| RISE | 0 | 360 | 50 | 202 | 2.80 | Sí |
| WAVE | 0 | 530 | 835 | 370 | 5.30 | No |
| RUSH | 0 | 500 | 60 | 280 | 4.36 | Sí |
| QUAKE | 0 | 1071 | 210 | 823 | 2.65 | No |
| SWEEP | 0 | 551 | 50 | 309 | 2.82 | Sí |
| DIVE | 0 | 500 | 60 | 280 | 3.97 | Sí |

## 13 · Coloso de sal · A+

Apoyo mínimo 1.17 u. Tras FROST, cerca REAP y a distancia BOLT.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| FROST | 0 | 886 | 240 | 649 | 2.84 | No |
| SLAM | 0 | 720 | 60 | 403 | 2.65 | Sí |
| QUAKE | 0 | 1374 | 210 | 1001 | 2.65 | No |
| WAVE | 0 | 646 | 835 | 564 | 5.30 | No |
| CRUSH | 0 | 720 | 60 | 403 | 2.64 | Sí |
| BOLT | 0 | 646 | 605 | 564 | 5.30 | No |
| REAP | 0 | 720 | 60 | 403 | 2.21 | Sí |
| RISE | 0 | 520 | 50 | 291 | 2.48 | Sí |

## 14 · Ciervo del hambre · A+

Apoyo mínimo 1.17 u. Tras RUSH, cerca REAP y a distancia WAVE.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| RUSH | 0 | 500 | 60 | 280 | 3.89 | Sí |
| REAP | 0 | 584 | 50 | 327 | 2.40 | Sí |
| RISE | 0 | 409 | 50 | 229 | 2.26 | Sí |
| POUNCE | 0 | 500 | 60 | 280 | 3.47 | Sí |
| FROST | 0 | 659 | 170 | 492 | 2.84 | No |
| FEINT | 440 | 538 | 50 | 301 | 3.07 | Sí |
| CRUSH | 0 | 720 | 60 | 403 | 2.74 | Sí |
| WAVE | 0 | 610 | 835 | 428 | 5.30 | No |

## 15 · Caballero del ocaso · S

Apoyo mínimo 1.18 u. Tras THRUST, cerca CUT y a distancia RUSH.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| THRUST | 0 | 580 | 50 | 325 | 3.13 | Sí |
| CUT | 0 | 499 | 50 | 280 | 2.28 | Sí |
| RISE | 0 | 360 | 50 | 202 | 2.26 | Sí |
| FEINT | 440 | 511 | 50 | 286 | 3.07 | Sí |
| CRUSH | 0 | 720 | 60 | 403 | 2.74 | Sí |
| SWEEP | 0 | 600 | 50 | 336 | 2.51 | Sí |
| RUSH | 0 | 500 | 60 | 280 | 3.89 | Sí |
| LOW | 0 | 600 | 50 | 336 | 2.39 | Sí |
| REAP | 0 | 600 | 50 | 336 | 2.40 | Sí |

## 16 · Cuervo de la lanza · S

Apoyo mínimo 1.18 u. Tras DIVE, cerca CUT y a distancia THRUST.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| DIVE | 0 | 500 | 60 | 280 | 3.58 | Sí |
| THRUST | 0 | 566 | 50 | 317 | 3.13 | Sí |
| FEINT | 440 | 548 | 50 | 307 | 3.07 | Sí |
| RISE | 0 | 428 | 50 | 240 | 2.26 | Sí |
| POUNCE | 0 | 500 | 60 | 280 | 3.47 | Sí |
| SWEEP | 0 | 600 | 50 | 336 | 2.51 | Sí |
| RUSH | 0 | 500 | 60 | 280 | 3.89 | Sí |
| BOLT | 0 | 610 | 605 | 384 | 5.30 | No |
| CUT | 0 | 600 | 50 | 336 | 2.28 | Sí |

## 17 · Custodio hueco · S

Apoyo mínimo 1.18 u. Tras REAP, cerca SLAM y a distancia THRUST.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| REAP | 0 | 689 | 60 | 386 | 2.40 | Sí |
| SLAM | 0 | 708 | 60 | 396 | 3.18 | Sí |
| CRUSH | 0 | 720 | 60 | 403 | 2.74 | Sí |
| QUAKE | 0 | 1242 | 210 | 946 | 2.65 | No |
| THRUST | 0 | 600 | 50 | 336 | 3.13 | Sí |
| FEINT | 440 | 597 | 50 | 334 | 3.07 | Sí |
| RISE | 0 | 520 | 50 | 291 | 2.26 | Sí |
| WAVE | 0 | 638 | 835 | 422 | 5.30 | No |
| RUSH | 0 | 500 | 60 | 280 | 3.89 | Sí |

## 18 · Serafín caído · S+

Apoyo mínimo 1.22 u. Tras DIVE, cerca SWEEP y a distancia BOLT.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| DIVE | 0 | 500 | 60 | 280 | 3.58 | Sí |
| REAP | 0 | 558 | 50 | 312 | 2.40 | Sí |
| BOLT | 0 | 610 | 605 | 316 | 5.30 | No |
| SIGIL | 0 | 610 | 210 | 316 | 4.65 | No |
| FEINT | 440 | 528 | 50 | 296 | 3.07 | Sí |
| RISE | 0 | 391 | 50 | 219 | 2.26 | Sí |
| SWEEP | 0 | 600 | 50 | 336 | 2.51 | Sí |
| POUNCE | 0 | 500 | 60 | 280 | 3.47 | Sí |
| QUAKE | 0 | 1126 | 210 | 946 | 2.65 | No |
| RUSH | 0 | 500 | 60 | 280 | 3.89 | Sí |

## 19 · Ángel del sudario · S+

Apoyo mínimo 1.22 u. Tras THRUST, cerca LOW y a distancia DIVE.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| THRUST | 0 | 570 | 50 | 319 | 3.13 | Sí |
| DIVE | 0 | 500 | 60 | 280 | 3.58 | Sí |
| RISE | 0 | 360 | 50 | 202 | 2.26 | Sí |
| FEINT | 440 | 508 | 50 | 285 | 3.07 | Sí |
| BOLT | 0 | 570 | 605 | 210 | 5.30 | No |
| REAP | 0 | 600 | 50 | 336 | 2.40 | Sí |
| LOW | 0 | 600 | 50 | 336 | 2.39 | Sí |
| SIGIL | 0 | 570 | 170 | 210 | 4.65 | No |
| RUSH | 0 | 500 | 60 | 280 | 3.89 | Sí |
| CRUSH | 0 | 720 | 60 | 403 | 2.74 | Sí |

## 20 · Pontífice de la muda · S+

Apoyo mínimo 1.22 u. Tras SIGIL, cerca SWEEP y a distancia WAVE.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| SIGIL | 0 | 775 | 200 | 378 | 4.65 | No |
| THRUST | 0 | 600 | 50 | 336 | 3.13 | Sí |
| BOLT | 0 | 646 | 605 | 378 | 5.30 | No |
| WAVE | 0 | 646 | 835 | 378 | 5.30 | No |
| ERUPTION | 0 | 775 | 200 | 378 | 4.65 | No |
| QUAKE | 0 | 1341 | 210 | 946 | 2.65 | No |
| FEINT | 440 | 600 | 50 | 336 | 3.07 | Sí |
| DIVE | 0 | 500 | 60 | 280 | 3.58 | Sí |
| REAP | 0 | 600 | 50 | 336 | 2.40 | Sí |
| SWEEP | 0 | 600 | 50 | 336 | 2.51 | Sí |

## 21 · Rey de las cenizas · S++

Apoyo mínimo 1.25 u. Tras SWEEP, cerca REAP y a distancia RUSH.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| SWEEP | 0 | 600 | 50 | 336 | 2.51 | Sí |
| SIGIL | 0 | 582 | 180 | 285 | 4.65 | No |
| CRUSH | 0 | 720 | 60 | 403 | 2.74 | Sí |
| FEINT | 440 | 554 | 50 | 310 | 3.07 | Sí |
| BOLT | 0 | 610 | 605 | 285 | 5.30 | No |
| QUAKE | 0 | 1170 | 210 | 946 | 2.65 | No |
| REAP | 0 | 600 | 50 | 336 | 2.40 | Sí |
| THRUST | 0 | 600 | 50 | 336 | 3.13 | Sí |
| RUSH | 0 | 500 | 60 | 280 | 3.89 | Sí |
| RISE | 0 | 440 | 50 | 247 | 2.26 | Sí |
| ERUPTION | 0 | 610 | 180 | 285 | 4.65 | No |

## 22 · Draco de la caldera · S++

Apoyo mínimo 1.25 u. Tras ERUPTION, cerca SWEEP y a distancia POUNCE.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| ERUPTION | 0 | 866 | 280 | 459 | 4.65 | No |
| SWEEP | 0 | 600 | 50 | 336 | 2.51 | Sí |
| QUAKE | 0 | 1407 | 210 | 946 | 2.65 | No |
| WAVE | 0 | 646 | 835 | 459 | 5.30 | No |
| BOLT | 0 | 646 | 605 | 459 | 5.30 | No |
| RUSH | 0 | 500 | 60 | 280 | 3.89 | Sí |
| SLAM | 0 | 720 | 60 | 403 | 3.18 | Sí |
| POUNCE | 0 | 500 | 60 | 280 | 3.47 | Sí |
| CRUSH | 0 | 720 | 60 | 403 | 2.74 | Sí |
| REAP | 0 | 600 | 50 | 336 | 2.40 | Sí |
| DIVE | 0 | 500 | 60 | 280 | 3.58 | Sí |

## 23 · Soberano sin sepulcro · S++

Apoyo mínimo 1.25 u. Tras THRUST, cerca CUT y a distancia DIVE.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| THRUST | 0 | 600 | 50 | 336 | 3.13 | Sí |
| RUSH | 0 | 500 | 60 | 280 | 3.89 | Sí |
| FEINT | 440 | 574 | 50 | 321 | 3.07 | Sí |
| CRUSH | 0 | 720 | 60 | 403 | 2.74 | Sí |
| RISE | 0 | 477 | 50 | 267 | 2.26 | Sí |
| DIVE | 0 | 500 | 60 | 280 | 3.58 | Sí |
| LOW | 0 | 600 | 50 | 336 | 2.39 | Sí |
| REAP | 0 | 600 | 50 | 336 | 2.40 | Sí |
| WAVE | 0 | 610 | 835 | 175 | 5.30 | No |
| SIGIL | 0 | 610 | 150 | 175 | 4.65 | No |
| CUT | 0 | 600 | 50 | 336 | 2.28 | Sí |

## 24 · Soldado del umbral · F

Apoyo mínimo 1.02 u. Tras CUT, cerca LOW y a distancia THRUST.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| CUT | 0 | 500 | 50 | 280 | 2.28 | Sí |
| LOW | 0 | 496 | 50 | 278 | 2.39 | Sí |
| THRUST | 0 | 500 | 50 | 280 | 3.13 | Sí |
| RISE | 0 | 360 | 50 | 202 | 2.26 | Sí |
| SLAM | 0 | 500 | 60 | 280 | 3.18 | Sí |

## 25 · Porteador febril · F

Apoyo mínimo 1.02 u. Tras THRUST, cerca SWEEP y a distancia SLAM.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| SWEEP | 0 | 460 | 60 | 258 | 2.09 | Sí |
| THRUST | 0 | 390 | 50 | 218 | 2.45 | Sí |
| SLAM | 0 | 500 | 60 | 280 | 2.24 | Sí |
| LOW | 0 | 460 | 50 | 258 | 2.12 | Sí |
| RISE | 0 | 410 | 50 | 230 | 2.03 | Sí |

## 26 · Lancero de ronda · F

Apoyo mínimo 1.02 u. Tras THRUST, cerca CUT y a distancia FEINT.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| THRUST | 0 | 500 | 50 | 280 | 3.13 | Sí |
| CUT | 0 | 500 | 50 | 280 | 2.28 | Sí |
| LOW | 0 | 500 | 50 | 280 | 2.39 | Sí |
| FEINT | 440 | 500 | 50 | 280 | 3.07 | Sí |
| SLAM | 0 | 500 | 60 | 280 | 3.18 | Sí |

## 27 · Salteador de nichos · C

Apoyo mínimo 1.06 u. Tras POUNCE, cerca CUT y a distancia THRUST.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| POUNCE | 0 | 500 | 60 | 280 | 3.70 | Sí |
| LOW | 0 | 360 | 50 | 202 | 2.51 | Sí |
| CUT | 0 | 400 | 50 | 224 | 2.68 | Sí |
| FEINT | 440 | 400 | 50 | 224 | 3.13 | Sí |
| RISE | 0 | 440 | 50 | 246 | 2.37 | Sí |
| SLAM | 0 | 500 | 60 | 280 | 2.61 | Sí |
| THRUST | 0 | 440 | 50 | 246 | 2.84 | Sí |
| SWEEP | 0 | 440 | 50 | 246 | 2.48 | Sí |

## 28 · Carcelero del hierro · C

Apoyo mínimo 1.56 u. Tras SWEEP, cerca LOW y a distancia RUSH.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| SLAM | 0 | 720 | 60 | 430 | 3.30 | Sí |
| SWEEP | 0 | 650 | 60 | 390 | 3.05 | Sí |
| CRUSH | 0 | 720 | 60 | 430 | 3.20 | Sí |
| RUSH | 0 | 650 | 60 | 390 | 4.38 | Sí |
| RISE | 0 | 650 | 60 | 390 | 2.76 | Sí |
| LOW | 0 | 650 | 60 | 390 | 3.00 | Sí |

## 29 · Acólito del rescoldo · C

Apoyo mínimo 1.06 u. Tras SIGIL, cerca LOW y a distancia WAVE.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| SIGIL | 0 | 610 | 190 | 391 | 4.65 | No |
| SWEEP | 0 | 500 | 50 | 280 | 2.00 | Sí |
| BOLT | 0 | 610 | 538 | 391 | 5.30 | No |
| LOW | 0 | 500 | 50 | 280 | 2.03 | Sí |
| RISE | 0 | 484 | 50 | 271 | 2.03 | Sí |
| WAVE | 0 | 610 | 743 | 391 | 5.30 | No |
| REAP | 0 | 500 | 50 | 280 | 1.70 | Sí |

## 30 · Fosero de la peste · B

Apoyo mínimo 1.55 u. Tras REAP, cerca CUT y a distancia FEINT.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| REAP | 0 | 500 | 50 | 280 | 2.13 | Sí |
| SLAM | 0 | 500 | 60 | 280 | 2.64 | Sí |
| LOW | 0 | 500 | 50 | 280 | 2.46 | Sí |
| RISE | 0 | 428 | 50 | 240 | 2.58 | Sí |
| CUT | 0 | 500 | 50 | 280 | 2.63 | Sí |
| FEINT | 440 | 500 | 50 | 280 | 3.08 | Sí |
| WAVE | 0 | 830 | 696 | 540 | 5.30 | No |
| SIGIL | 0 | 1120 | 880 | 540 | 6.40 | No |

## 31 · Necrófago errante · B

Apoyo mínimo 1.52 u. Tras POUNCE, cerca SWEEP y a distancia RUSH.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| POUNCE | 0 | 500 | 60 | 280 | 3.82 | Sí |
| RISE | 0 | 360 | 50 | 202 | 2.63 | Sí |
| SWEEP | 0 | 500 | 50 | 280 | 2.60 | Sí |
| FEINT | 440 | 482 | 50 | 270 | 3.25 | Sí |
| RUSH | 0 | 500 | 60 | 280 | 4.14 | Sí |
| QUAKE | 0 | 1050 | 210 | 946 | 2.65 | No |
| LOW | 0 | 500 | 50 | 280 | 2.63 | Sí |
| WAVE | 0 | 720 | 704 | 440 | 5.30 | No |

## 32 · Ballestero de guardia · B

Apoyo mínimo 1.08 u. Tras BOLT, cerca SLAM y a distancia BOLT.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| BOLT | 0 | 840 | 500 | 870 | 5.30 | Sí |
| CUT | 0 | 621 | 103 | 310 | 2.50 | Sí |
| LOW | 0 | 684 | 114 | 342 | 2.33 | Sí |
| RISE | 0 | 579 | 96 | 289 | 2.28 | Sí |
| THRUST | 0 | 667 | 111 | 333 | 2.66 | Sí |
| SLAM | 0 | 801 | 134 | 401 | 2.56 | Sí |
| FEINT | 440 | 597 | 99 | 298 | 2.95 | Sí |

## 33 · Decapitador de leva · A

Apoyo mínimo 1.13 u. Tras SWEEP, cerca LOW y a distancia RUSH.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| SLAM | 0 | 720 | 60 | 403 | 3.20 | Sí |
| LOW | 0 | 600 | 50 | 336 | 3.21 | Sí |
| CRUSH | 0 | 720 | 60 | 403 | 3.31 | Sí |
| RISE | 0 | 508 | 50 | 285 | 2.85 | Sí |
| SWEEP | 0 | 648 | 60 | 363 | 3.18 | Sí |
| RUSH | 0 | 500 | 60 | 280 | 4.72 | Sí |

## 34 · Escribano de espinas · A

Apoyo mínimo 1.13 u. Tras THRUST, cerca CUT y a distancia RUSH.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| THRUST | 0 | 480 | 50 | 269 | 3.26 | Sí |
| REAP | 0 | 425 | 50 | 238 | 2.60 | Sí |
| RUSH | 0 | 500 | 60 | 280 | 4.44 | Sí |
| CUT | 0 | 504 | 50 | 282 | 3.10 | Sí |
| RISE | 0 | 360 | 50 | 202 | 2.66 | Sí |
| FEINT | 440 | 478 | 50 | 268 | 3.55 | Sí |
| SLAM | 0 | 557 | 60 | 312 | 2.90 | Sí |

## 35 · Vicario menguante · A

Apoyo mínimo 1.13 u. Tras SIGIL, cerca REAP y a distancia WAVE.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| SIGIL | 0 | 661 | 200 | 403 | 4.65 | No |
| REAP | 0 | 600 | 50 | 336 | 2.56 | Sí |
| WAVE | 0 | 646 | 835 | 403 | 5.30 | No |
| FROST | 0 | 714 | 200 | 463 | 2.84 | No |
| BOLT | 0 | 646 | 605 | 403 | 5.30 | No |
| RISE | 0 | 520 | 50 | 291 | 2.62 | Sí |
| THRUST | 0 | 600 | 50 | 336 | 3.22 | Sí |

## 36 · Horno ambulante · A+

Apoyo mínimo 1.16 u. Tras SWEEP, cerca RISE y a distancia RUSH.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| SLAM | 0 | 720 | 60 | 403 | 2.66 | Sí |
| SWEEP | 0 | 634 | 60 | 355 | 2.59 | Sí |
| QUAKE | 0 | 1308 | 210 | 946 | 2.65 | No |
| CRUSH | 0 | 720 | 60 | 403 | 2.72 | Sí |
| RUSH | 0 | 500 | 60 | 280 | 4.13 | Sí |
| RISE | 0 | 520 | 50 | 291 | 2.46 | Sí |
| ERUPTION | 0 | 730 | 240 | 515 | 4.65 | No |

## 37 · Corsario de la sima · A+

Apoyo mínimo 1.16 u. Tras RUSH, cerca REAP y a distancia WAVE.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| RUSH | 0 | 500 | 60 | 280 | 4.34 | Sí |
| REAP | 0 | 593 | 50 | 332 | 2.50 | Sí |
| SWEEP | 0 | 600 | 50 | 336 | 2.80 | Sí |
| LOW | 0 | 600 | 50 | 336 | 2.83 | Sí |
| SLAM | 0 | 708 | 60 | 396 | 2.93 | Sí |
| RISE | 0 | 415 | 50 | 233 | 2.68 | Sí |
| WAVE | 0 | 610 | 835 | 428 | 5.30 | No |

## 38 · Buzo del arrecife · A+

Apoyo mínimo 1.16 u. Tras SWEEP, cerca SLAM y a distancia THRUST.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| SWEEP | 0 | 720 | 60 | 403 | 2.78 | Sí |
| SLAM | 0 | 708 | 60 | 397 | 2.88 | Sí |
| THRUST | 0 | 600 | 50 | 336 | 3.14 | Sí |
| CRUSH | 0 | 720 | 60 | 403 | 2.91 | Sí |
| QUAKE | 0 | 1319 | 210 | 1034 | 2.65 | No |
| FROST | 0 | 804 | 230 | 670 | 2.84 | No |
| RUSH | 0 | 500 | 60 | 280 | 4.32 | Sí |

## 39 · Novia de la resaca · A+

Apoyo mínimo 1.13 u. Tras SIGIL, cerca REAP y a distancia BOLT.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| SIGIL | 0 | 610 | 210 | 372 | 4.65 | No |
| FROST | 0 | 659 | 210 | 428 | 2.84 | No |
| WAVE | 0 | 610 | 835 | 372 | 5.30 | No |
| BOLT | 0 | 610 | 605 | 372 | 5.30 | No |
| RISE | 0 | 490 | 50 | 274 | 2.43 | Sí |
| REAP | 0 | 600 | 50 | 336 | 2.24 | Sí |
| SWEEP | 0 | 600 | 50 | 336 | 2.54 | Sí |

## 40 · Señuelo abisal · A+

Apoyo mínimo 1.13 u. Tras POUNCE, cerca LOW y a distancia THRUST.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| POUNCE | 0 | 500 | 60 | 280 | 3.89 | Sí |
| LOW | 0 | 487 | 50 | 273 | 2.70 | Sí |
| RISE | 0 | 360 | 50 | 202 | 2.65 | Sí |
| THRUST | 0 | 540 | 50 | 302 | 3.03 | Sí |
| FEINT | 440 | 498 | 50 | 279 | 3.32 | Sí |
| DIVE | 0 | 500 | 60 | 280 | 3.82 | Sí |
| SLAM | 0 | 626 | 60 | 351 | 2.76 | Sí |
| BOLT | 0 | 540 | 605 | 347 | 5.30 | No |

## 41 · Prior del musgo · A+

Apoyo mínimo 1.13 u. Tras THRUST, cerca REAP y a distancia WAVE.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| THRUST | 0 | 600 | 50 | 336 | 3.13 | Sí |
| REAP | 0 | 600 | 50 | 336 | 2.40 | Sí |
| SIGIL | 0 | 610 | 180 | 446 | 4.65 | No |
| RUSH | 0 | 500 | 60 | 280 | 3.89 | Sí |
| WAVE | 0 | 610 | 835 | 446 | 5.30 | No |
| SLAM | 0 | 708 | 60 | 396 | 3.18 | Sí |
| RISE | 0 | 465 | 50 | 260 | 2.26 | Sí |
| FEINT | 440 | 568 | 50 | 318 | 3.07 | Sí |

## 42 · Jabalí del diezmo · S

Apoyo mínimo 1.17 u. Tras RUSH, cerca RISE y a distancia POUNCE.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| RUSH | 0 | 500 | 60 | 280 | 3.89 | Sí |
| SLAM | 0 | 708 | 60 | 396 | 3.18 | Sí |
| CRUSH | 0 | 720 | 60 | 403 | 2.74 | Sí |
| QUAKE | 0 | 1231 | 210 | 946 | 2.65 | No |
| SWEEP | 0 | 600 | 50 | 336 | 2.51 | Sí |
| POUNCE | 0 | 500 | 60 | 280 | 3.47 | Sí |
| RISE | 0 | 508 | 50 | 285 | 2.26 | Sí |
| LOW | 0 | 600 | 50 | 336 | 2.39 | Sí |

## 43 · Avispa de ámbar · S

Apoyo mínimo 1.17 u. Tras DIVE, cerca REAP y a distancia THRUST.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| DIVE | 0 | 500 | 60 | 280 | 3.58 | Sí |
| THRUST | 0 | 361 | 50 | 202 | 3.13 | Sí |
| RUSH | 0 | 500 | 60 | 280 | 3.89 | Sí |
| RISE | 0 | 360 | 50 | 202 | 2.26 | Sí |
| FEINT | 440 | 465 | 50 | 261 | 3.07 | Sí |
| REAP | 0 | 475 | 50 | 266 | 2.40 | Sí |
| SLAM | 0 | 510 | 60 | 286 | 3.18 | Sí |
| BOLT | 0 | 530 | 605 | 202 | 5.30 | No |

## 44 · Tocón de la horca · S

Apoyo mínimo 1.17 u. Tras SWEEP, cerca SLAM y a distancia RUSH.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| SLAM | 0 | 720 | 60 | 403 | 3.18 | Sí |
| SWEEP | 0 | 681 | 60 | 381 | 2.51 | Sí |
| CRUSH | 0 | 720 | 60 | 403 | 2.74 | Sí |
| QUAKE | 0 | 1357 | 210 | 968 | 2.65 | No |
| RISE | 0 | 520 | 50 | 291 | 2.26 | Sí |
| RUSH | 0 | 500 | 60 | 280 | 3.89 | Sí |
| ERUPTION | 0 | 798 | 270 | 546 | 4.65 | No |
| WAVE | 0 | 646 | 835 | 546 | 5.30 | No |

## 45 · Zorra de las ofrendas · S

Apoyo mínimo 1.15 u. Tras CUT, cerca FEINT y a distancia THRUST.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| CUT | 0 | 472 | 50 | 265 | 2.28 | Sí |
| FEINT | 440 | 468 | 50 | 262 | 3.07 | Sí |
| THRUST | 0 | 450 | 50 | 252 | 3.13 | Sí |
| LOW | 0 | 495 | 50 | 277 | 2.39 | Sí |
| RISE | 0 | 360 | 50 | 202 | 2.26 | Sí |
| POUNCE | 0 | 500 | 60 | 280 | 3.47 | Sí |
| REAP | 0 | 486 | 50 | 272 | 2.40 | Sí |
| SLAM | 0 | 522 | 60 | 292 | 3.18 | Sí |
| BOLT | 0 | 530 | 605 | 186 | 5.30 | No |

## 46 · Grulla de los votos · S

Apoyo mínimo 1.15 u. Tras REAP, cerca SWEEP y a distancia THRUST.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| REAP | 0 | 600 | 50 | 336 | 2.40 | Sí |
| THRUST | 0 | 484 | 50 | 271 | 3.13 | Sí |
| DIVE | 0 | 500 | 60 | 280 | 3.58 | Sí |
| FEINT | 440 | 515 | 50 | 288 | 3.07 | Sí |
| RISE | 0 | 366 | 50 | 205 | 2.26 | Sí |
| SLAM | 0 | 684 | 60 | 383 | 3.18 | Sí |
| SWEEP | 0 | 600 | 50 | 336 | 2.51 | Sí |
| WAVE | 0 | 590 | 835 | 335 | 5.30 | No |
| SIGIL | 0 | 590 | 190 | 335 | 4.65 | No |

## 47 · Relojero de vísperas · S

Apoyo mínimo 1.15 u. Tras REAP, cerca SLAM y a distancia RUSH.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| SLAM | 0 | 720 | 60 | 403 | 3.18 | Sí |
| REAP | 0 | 600 | 50 | 336 | 2.40 | Sí |
| CRUSH | 0 | 720 | 60 | 403 | 2.74 | Sí |
| QUAKE | 0 | 1242 | 210 | 946 | 2.65 | No |
| RUSH | 0 | 500 | 60 | 280 | 3.89 | Sí |
| FEINT | 440 | 597 | 50 | 334 | 3.07 | Sí |
| RISE | 0 | 520 | 50 | 291 | 2.26 | Sí |
| SIGIL | 0 | 638 | 230 | 403 | 4.65 | No |
| BOLT | 0 | 638 | 605 | 403 | 5.30 | No |

## 48 · Bastión del rubí · S+

Apoyo mínimo 1.21 u. Tras RUSH, cerca SWEEP y a distancia THRUST.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| RUSH | 0 | 500 | 60 | 280 | 3.89 | Sí |
| SWEEP | 0 | 600 | 50 | 336 | 2.51 | Sí |
| THRUST | 0 | 600 | 50 | 336 | 3.13 | Sí |
| SLAM | 0 | 708 | 60 | 396 | 3.18 | Sí |
| QUAKE | 0 | 1215 | 210 | 946 | 2.65 | No |
| CRUSH | 0 | 720 | 60 | 403 | 2.74 | Sí |
| RISE | 0 | 490 | 50 | 274 | 2.26 | Sí |
| REAP | 0 | 600 | 50 | 336 | 2.40 | Sí |
| FEINT | 440 | 581 | 50 | 325 | 3.07 | Sí |

## 49 · Iria del cristal · S+

Apoyo mínimo 1.21 u. Tras THRUST, cerca SWEEP y a distancia DIVE.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| THRUST | 0 | 600 | 50 | 336 | 3.13 | Sí |
| FROST | 0 | 602 | 190 | 378 | 2.84 | No |
| RISE | 0 | 422 | 50 | 236 | 2.26 | Sí |
| DIVE | 0 | 500 | 60 | 280 | 3.58 | Sí |
| SWEEP | 0 | 600 | 50 | 336 | 2.51 | Sí |
| FEINT | 440 | 544 | 50 | 305 | 3.07 | Sí |
| SIGIL | 0 | 610 | 190 | 329 | 4.65 | No |
| BOLT | 0 | 610 | 605 | 329 | 5.30 | No |
| WAVE | 0 | 610 | 835 | 329 | 5.30 | No |

## 50 · Alcaide de la jaula · S+

Apoyo mínimo 1.21 u. Tras REAP, cerca LOW y a distancia RUSH.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| SLAM | 0 | 720 | 60 | 403 | 3.18 | Sí |
| REAP | 0 | 687 | 60 | 384 | 2.40 | Sí |
| RUSH | 0 | 500 | 60 | 280 | 3.89 | Sí |
| CRUSH | 0 | 720 | 60 | 403 | 2.74 | Sí |
| QUAKE | 0 | 1341 | 210 | 946 | 2.65 | No |
| RISE | 0 | 520 | 50 | 291 | 2.26 | Sí |
| ERUPTION | 0 | 775 | 260 | 502 | 4.65 | No |
| SWEEP | 0 | 720 | 60 | 403 | 2.51 | Sí |
| LOW | 0 | 600 | 50 | 336 | 2.39 | Sí |

## 51 · Sol insepulto · S++

Apoyo mínimo 1.23 u. Tras ERUPTION, cerca SWEEP y a distancia BOLT.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| ERUPTION | 0 | 692 | 200 | 366 | 4.65 | No |
| SWEEP | 0 | 600 | 50 | 336 | 2.51 | Sí |
| SIGIL | 0 | 692 | 200 | 366 | 4.65 | No |
| BOLT | 0 | 646 | 605 | 366 | 5.30 | No |
| QUAKE | 0 | 1281 | 210 | 946 | 2.65 | No |
| REAP | 0 | 600 | 50 | 336 | 2.40 | Sí |
| RISE | 0 | 520 | 50 | 291 | 2.26 | Sí |
| THRUST | 0 | 600 | 50 | 336 | 3.13 | Sí |
| WAVE | 0 | 646 | 835 | 366 | 5.30 | No |
| CRUSH | 0 | 720 | 60 | 403 | 2.74 | Sí |

## 52 · Ciempiés de la guerra · S++

Apoyo mínimo 1.23 u. Tras THRUST, cerca CUT y a distancia DIVE.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| THRUST | 0 | 520 | 50 | 291 | 3.13 | Sí |
| FEINT | 440 | 492 | 50 | 275 | 3.07 | Sí |
| RISE | 0 | 360 | 50 | 202 | 2.26 | Sí |
| RUSH | 0 | 500 | 60 | 280 | 3.89 | Sí |
| CUT | 0 | 546 | 50 | 306 | 2.28 | Sí |
| SWEEP | 0 | 541 | 50 | 303 | 2.51 | Sí |
| DIVE | 0 | 500 | 60 | 280 | 3.58 | Sí |
| CRUSH | 0 | 720 | 60 | 403 | 2.74 | Sí |
| SLAM | 0 | 603 | 60 | 338 | 3.18 | Sí |
| LOW | 0 | 572 | 50 | 320 | 2.39 | Sí |

## 53 · Draco del último faro · S++

Apoyo mínimo 1.23 u. Tras SWEEP, cerca RISE y a distancia THRUST.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| SWEEP | 0 | 600 | 50 | 336 | 2.51 | Sí |
| THRUST | 0 | 590 | 50 | 331 | 3.13 | Sí |
| CRUSH | 0 | 720 | 60 | 403 | 2.74 | Sí |
| QUAKE | 0 | 1176 | 210 | 946 | 2.65 | No |
| DIVE | 0 | 500 | 60 | 280 | 3.58 | Sí |
| RUSH | 0 | 500 | 60 | 280 | 3.89 | Sí |
| FEINT | 440 | 558 | 50 | 312 | 3.07 | Sí |
| RISE | 0 | 446 | 50 | 250 | 2.26 | Sí |
| WAVE | 0 | 610 | 835 | 230 | 5.30 | No |
| ERUPTION | 0 | 610 | 210 | 230 | 4.65 | No |
| BOLT | 0 | 610 | 605 | 230 | 5.30 | No |

## 54 · Centinela del juramento · S

Apoyo mínimo 1.11 u. Tras THRUST, cerca LOW y a distancia RUSH.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| THRUST | 0 | 439 | 50 | 246 | 3.20 | Sí |
| CUT | 0 | 500 | 50 | 280 | 2.64 | Sí |
| LOW | 0 | 499 | 50 | 279 | 2.59 | Sí |
| RISE | 0 | 464 | 50 | 260 | 2.45 | Sí |
| FEINT | 440 | 421 | 50 | 236 | 2.95 | Sí |
| CRUSH | 0 | 500 | 60 | 280 | 2.91 | Sí |
| RUSH | 0 | 500 | 60 | 280 | 4.19 | Sí |
| POUNCE | 0 | 500 | 60 | 280 | 3.84 | Sí |
| SWEEP | 0 | 387 | 50 | 217 | 2.79 | Sí |

## 55 · Patriarca del alba · X

Apoyo mínimo 2.10 u. Tras POUNCE, cerca LOW y a distancia RUSH.

A media vida o menos, tras TIDE o FAULT puede seguir LOW o POUNCE. Tras las otras artes, RISE o RUSH.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| POUNCE | 0 | 570 | 60 | 300 | 8.91 | Sí |
| LOW | 0 | 430 | 50 | 241 | 5.25 | Sí |
| CUT | 0 | 430 | 50 | 241 | 5.42 | Sí |
| RUSH | 0 | 570 | 60 | 300 | 7.54 | Sí |
| RISE | 0 | 530 | 60 | 297 | 4.85 | Sí |
| ECLIPSE | 0 | 880 | 240 | 560 | 7.60 | No |
| ECLIPSE · furia | 0 | 739 | 240 | 560 | 7.60 | No |
| TIDE | 0 | 830 | 710 | 520 | 7.60 | No |
| TIDE · furia | 0 | 697 | 710 | 520 | 7.60 | No |
| RAIN | 0 | 1020 | 820 | 620 | 7.60 | No |
| RAIN · furia | 0 | 857 | 820 | 620 | 7.60 | No |
| PINCER | 0 | 940 | 680 | 590 | 7.60 | No |
| PINCER · furia | 0 | 790 | 680 | 590 | 7.60 | No |
| FAULT | 0 | 1060 | 760 | 730 | 7.60 | No |
| FAULT · furia | 0 | 890 | 760 | 730 | 7.60 | No |

## 55 · Patriarca del alba · X · Cripta del diezmo

Apoyo mínimo 2.10 u. Tras POUNCE, cerca LOW y a distancia RUSH.

A media vida o menos, tras TIDE o FAULT puede seguir LOW o POUNCE. Tras las otras artes, RISE o RUSH.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| POUNCE | 0 | 570 | 60 | 300 | 8.91 | Sí |
| LOW | 0 | 430 | 50 | 241 | 5.25 | Sí |
| CUT | 0 | 430 | 50 | 241 | 5.42 | Sí |
| RUSH | 0 | 570 | 60 | 300 | 7.54 | Sí |
| RISE | 0 | 530 | 60 | 297 | 4.85 | Sí |
| ECLIPSE | 0 | 880 | 240 | 560 | 7.60 | No |
| ECLIPSE · furia | 0 | 739 | 240 | 560 | 7.60 | No |
| TIDE | 0 | 830 | 710 | 520 | 7.60 | No |
| TIDE · furia | 0 | 697 | 710 | 520 | 7.60 | No |
| RAIN | 0 | 1020 | 820 | 620 | 7.60 | No |
| RAIN · furia | 0 | 857 | 820 | 620 | 7.60 | No |
| PINCER | 0 | 940 | 680 | 590 | 7.60 | No |
| PINCER · furia | 0 | 790 | 680 | 590 | 7.60 | No |
| FAULT | 0 | 1060 | 760 | 730 | 7.60 | No |
| FAULT · furia | 0 | 890 | 760 | 730 | 7.60 | No |

## 44 · Tocón de la horca · X · Raíces del patíbulo

Apoyo mínimo 1.17 u. Tras SWEEP, cerca SLAM y a distancia RUSH.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| SLAM | 0 | 720 | 60 | 403 | 3.18 | Sí |
| SWEEP | 0 | 681 | 60 | 381 | 2.51 | Sí |
| CRUSH | 0 | 720 | 60 | 403 | 2.74 | Sí |
| QUAKE | 0 | 1357 | 210 | 968 | 2.65 | No |
| RISE | 0 | 520 | 50 | 291 | 2.26 | Sí |
| RUSH | 0 | 720 | 60 | 403 | 3.89 | Sí |
| ERUPTION | 0 | 798 | 270 | 546 | 4.65 | No |
| WAVE | 0 | 646 | 835 | 546 | 5.30 | No |

## 20 · Pontífice de la muda · X · Archivo de las ánimas

Apoyo mínimo 1.22 u. Tras SIGIL, cerca SWEEP y a distancia WAVE.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| SIGIL | 0 | 775 | 200 | 378 | 4.65 | No |
| THRUST | 0 | 570 | 50 | 319 | 3.13 | Sí |
| BOLT | 0 | 646 | 605 | 378 | 5.30 | No |
| WAVE | 0 | 646 | 835 | 378 | 5.30 | No |
| ERUPTION | 0 | 775 | 200 | 378 | 4.65 | No |
| QUAKE | 0 | 1341 | 210 | 946 | 2.65 | No |
| FEINT | 440 | 570 | 50 | 319 | 3.07 | Sí |
| DIVE | 0 | 720 | 60 | 403 | 3.58 | Sí |
| REAP | 0 | 570 | 50 | 319 | 2.40 | Sí |
| SWEEP | 0 | 570 | 50 | 319 | 2.51 | Sí |

## 49 · Iria del cristal · X · Caverna de las agujas

Apoyo mínimo 1.21 u. Tras THRUST, cerca SWEEP y a distancia DIVE.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| THRUST | 0 | 570 | 50 | 319 | 3.13 | Sí |
| FROST | 0 | 602 | 190 | 378 | 2.84 | No |
| RISE | 0 | 430 | 50 | 241 | 2.26 | Sí |
| DIVE | 0 | 634 | 60 | 355 | 3.58 | Sí |
| SWEEP | 0 | 570 | 50 | 319 | 2.51 | Sí |
| FEINT | 440 | 544 | 50 | 305 | 3.07 | Sí |
| SIGIL | 0 | 610 | 190 | 329 | 4.65 | No |
| BOLT | 0 | 610 | 605 | 329 | 5.30 | No |
| WAVE | 0 | 610 | 835 | 329 | 5.30 | No |

## 50 · Alcaide de la jaula · X · Cárcel de la cumbre

Apoyo mínimo 1.21 u. Tras REAP, cerca LOW y a distancia RUSH.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| SLAM | 0 | 720 | 60 | 403 | 3.18 | Sí |
| REAP | 0 | 687 | 60 | 384 | 2.40 | Sí |
| RUSH | 0 | 720 | 60 | 403 | 3.89 | Sí |
| CRUSH | 0 | 720 | 60 | 403 | 2.74 | Sí |
| QUAKE | 0 | 1341 | 210 | 946 | 2.65 | No |
| RISE | 0 | 520 | 50 | 291 | 2.26 | Sí |
| ERUPTION | 0 | 775 | 260 | 502 | 4.65 | No |
| SWEEP | 0 | 720 | 60 | 403 | 2.51 | Sí |
| LOW | 0 | 570 | 50 | 319 | 2.39 | Sí |

## 51 · Sol insepulto · X · Tumba del sol

Apoyo mínimo 1.23 u. Tras ERUPTION, cerca SWEEP y a distancia BOLT.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| ERUPTION | 0 | 692 | 200 | 366 | 4.65 | No |
| SWEEP | 0 | 570 | 50 | 319 | 2.51 | Sí |
| SIGIL | 0 | 692 | 200 | 366 | 4.65 | No |
| BOLT | 0 | 646 | 605 | 366 | 5.30 | No |
| QUAKE | 0 | 1281 | 210 | 946 | 2.65 | No |
| REAP | 0 | 570 | 50 | 319 | 2.40 | Sí |
| RISE | 0 | 520 | 50 | 291 | 2.26 | Sí |
| THRUST | 0 | 570 | 50 | 319 | 3.13 | Sí |
| WAVE | 0 | 646 | 835 | 366 | 5.30 | No |
| CRUSH | 0 | 720 | 60 | 403 | 2.74 | Sí |

## 22 · Draco de la caldera · X · Fragua de los gigantes

Apoyo mínimo 1.25 u. Tras ERUPTION, cerca SWEEP y a distancia POUNCE.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| ERUPTION | 0 | 866 | 280 | 459 | 4.65 | No |
| SWEEP | 0 | 570 | 50 | 319 | 2.51 | Sí |
| QUAKE | 0 | 1407 | 210 | 946 | 2.65 | No |
| WAVE | 0 | 646 | 835 | 459 | 5.30 | No |
| BOLT | 0 | 646 | 605 | 459 | 5.30 | No |
| RUSH | 0 | 720 | 60 | 403 | 3.89 | Sí |
| SLAM | 0 | 720 | 60 | 403 | 3.18 | Sí |
| POUNCE | 0 | 720 | 60 | 403 | 3.47 | Sí |
| CRUSH | 0 | 720 | 60 | 403 | 2.74 | Sí |
| REAP | 0 | 570 | 50 | 319 | 2.40 | Sí |
| DIVE | 0 | 720 | 60 | 403 | 3.58 | Sí |

## 53 · Draco del último faro · X · Bodega de los náufragos

Apoyo mínimo 1.23 u. Tras SWEEP, cerca RISE y a distancia THRUST.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| SWEEP | 0 | 570 | 50 | 319 | 2.51 | Sí |
| THRUST | 0 | 570 | 50 | 319 | 3.13 | Sí |
| CRUSH | 0 | 720 | 60 | 403 | 2.74 | Sí |
| QUAKE | 0 | 1176 | 210 | 946 | 2.65 | No |
| DIVE | 0 | 634 | 60 | 355 | 3.58 | Sí |
| RUSH | 0 | 659 | 60 | 369 | 3.89 | Sí |
| FEINT | 440 | 558 | 50 | 312 | 3.07 | Sí |
| RISE | 0 | 446 | 50 | 250 | 2.26 | Sí |
| WAVE | 0 | 610 | 835 | 230 | 5.30 | No |
| ERUPTION | 0 | 610 | 210 | 230 | 4.65 | No |
| BOLT | 0 | 610 | 605 | 230 | 5.30 | No |

## 19 · Ángel del sudario · X · Gruta de los ahogados

Apoyo mínimo 1.22 u. Tras THRUST, cerca LOW y a distancia DIVE.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| THRUST | 0 | 570 | 50 | 319 | 3.13 | Sí |
| DIVE | 0 | 530 | 60 | 297 | 3.58 | Sí |
| RISE | 0 | 430 | 50 | 241 | 2.26 | Sí |
| FEINT | 440 | 508 | 50 | 285 | 3.07 | Sí |
| BOLT | 0 | 570 | 605 | 210 | 5.30 | No |
| REAP | 0 | 570 | 50 | 319 | 2.40 | Sí |
| LOW | 0 | 570 | 50 | 319 | 2.39 | Sí |
| SIGIL | 0 | 570 | 170 | 210 | 4.65 | No |
| RUSH | 0 | 616 | 60 | 345 | 3.89 | Sí |
| CRUSH | 0 | 720 | 60 | 403 | 2.74 | Sí |

## 47 · Relojero de vísperas · X · Pagoda de las máscaras

Apoyo mínimo 1.15 u. Tras REAP, cerca SLAM y a distancia RUSH.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| SLAM | 0 | 720 | 60 | 403 | 3.18 | Sí |
| REAP | 0 | 570 | 50 | 319 | 2.40 | Sí |
| CRUSH | 0 | 720 | 60 | 403 | 2.74 | Sí |
| QUAKE | 0 | 1242 | 210 | 946 | 2.65 | No |
| RUSH | 0 | 689 | 60 | 386 | 3.89 | Sí |
| FEINT | 440 | 570 | 50 | 319 | 3.07 | Sí |
| RISE | 0 | 520 | 50 | 291 | 2.26 | Sí |
| SIGIL | 0 | 638 | 230 | 403 | 4.65 | No |
| BOLT | 0 | 638 | 605 | 403 | 5.30 | No |

## 23 · Soberano sin sepulcro · X · Basílica invertida

Apoyo mínimo 1.25 u. Tras THRUST, cerca CUT y a distancia DIVE.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| THRUST | 0 | 570 | 50 | 319 | 3.13 | Sí |
| RUSH | 0 | 659 | 60 | 369 | 3.89 | Sí |
| FEINT | 440 | 570 | 50 | 319 | 3.07 | Sí |
| CRUSH | 0 | 720 | 60 | 403 | 2.74 | Sí |
| RISE | 0 | 477 | 50 | 267 | 2.26 | Sí |
| DIVE | 0 | 634 | 60 | 355 | 3.58 | Sí |
| LOW | 0 | 570 | 50 | 319 | 2.39 | Sí |
| REAP | 0 | 570 | 50 | 319 | 2.40 | Sí |
| WAVE | 0 | 610 | 835 | 175 | 5.30 | No |
| SIGIL | 0 | 610 | 150 | 175 | 4.65 | No |
| CUT | 0 | 570 | 50 | 319 | 2.28 | Sí |

## 10 · Toro del bronce · X · Mina del bronce

Apoyo mínimo 1.19 u. Tras RUSH, cerca SWEEP y a distancia WAVE.

| Acción | Finta | Preparación | Contacto o efecto | Recogida | Alcance | Desvío |
|---|---:|---:|---:|---:|---:|---|
| RUSH | 0 | 665 | 60 | 372 | 4.31 | Sí |
| SLAM | 0 | 708 | 60 | 396 | 2.94 | Sí |
| CRUSH | 0 | 720 | 60 | 403 | 2.90 | Sí |
| QUAKE | 0 | 1226 | 210 | 968 | 2.65 | No |
| POUNCE | 0 | 640 | 60 | 359 | 3.99 | Sí |
| RISE | 0 | 502 | 50 | 281 | 2.81 | Sí |
| SWEEP | 0 | 570 | 50 | 319 | 2.77 | Sí |
| WAVE | 0 | 616 | 835 | 546 | 5.30 | No |

