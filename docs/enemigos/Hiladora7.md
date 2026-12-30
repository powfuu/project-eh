# Hiladora de luto · 7 · B

Revisión jugable pendiente de aprobación. Vida 21, potencia base 25 y persecución máxima de 4,256 u/s. Conserva el dibujo de Luto con sombras angulares en el vestido, pelo marfil y ojo rubí. El Oráculo guía los planos de tela. Del Fosero toma el agarre a dos manos y la recuperación del asta. Del Necrófago, la inclinación durante el avance y el impulso desde el apoyo trasero.

| Acción | Preparación | Contacto | Recogida |
|---|---:|---:|---:|
| Entrada, bajo y barrido | 360 ms | 60 ms | 180 ms |
| Siega y ascendente | 420 ms | 70 ms | 210 ms |
| Sello | 840 ms | 140 ms | 420 ms |

Ritmo base 60/10/30. La lectura de esquiva puede alargar la preparación y el fallo prolonga el castigo. El paso proyecta el asta en la entrada, la flexión baja el filo, el giro de hombros abre el barrido y la mano atrasada recoge el gancho en la siega. Contra salto, el apoyo impulsa el filo hacia arriba. El amago recoge el arma. El sello levanta la guadaña y descarga siete agujas sobre la posición marcada, con radio de 0,69 u. Cruzar la espalda o salir de alcance corta la serie.

En Godot, punta a 1,37 u en guardia con separación 1,55. Al contacto llega a 1,97 u o 1,81 en ascendente. Margen corporal 0,08. Pruebas hiladora y rival_contact en ambos perfiles a 30, 60 y 120 Hz para cadena, bordes, esquiva y contacto de arma corta. Sello probado a cuatro unidades tras cuatro acciones. Vídeo de avance, cadena y sello hacia la derecha. Queda revisar visualmente todas las variantes hacia la izquierda con y sin efectos y valorar la dificultad en partida.

Revisión posterior completada hacia la izquierda en Godot, con preparación, contacto sin efecto de impacto, contacto con efecto y recogida de las siete variantes. Se conserva el agarre a dos manos. El sello aparece a la izquierda de la lanzadora.

## Revisión de ráfaga de cinco cortes
Sustituye la cadena anterior. La entrada conserva 360/60/180 ms. Bajo, barrido y segundo bajo usan 144/24/72 ms cada uno. La siega cierra en 180/30/90 ms. Ritmo base 60/10/30 antes de respuestas a esquiva. La mano baja tira del asta mientras el peso avanza. La punta queda a 1,38 u en guardia, 1,97 al cortar y 1,81 al subir. Alturas de contacto 0,43, 1,02 y 2,19 u. Se limita la elevación del talón y la rodilla sigue la guía del dibujo. El antebrazo une codo y agarre con dos huesos y el arco violeta nace del filo. Prueba de cadena a ambos lados a 30, 60 y 120 Hz. Pendiente valoración de dificultad en partida.

## Revisión de apoyos y recorrido
Sustituye las alturas fijas anteriores. Paso de guardia con relevo de talones y trasera plantada al cargar. Como en el Necrófago, la pelvis arranca antes del hombro (fotogramas 11 y 14). Como en el Fosero, la mano trasera hace palanca y el arma continúa hasta el 34. Entrada y siega bajan desde arriba, el bajo abre hacia la rodilla y el revés y el ascendente salen desde abajo. La punta conserva el límite horizontal y varía en altura. Guardia a 1,44 u. Se conservan el ritmo 60/10/30 y la ráfaga. Vídeo derecho y lámina izquierda en Godot. Pasan hiladora y rival_contact en ambos perfiles a 30/60/120 Hz. rival_motion se detiene antes en ID 0, movimiento 1, fotograma 14.

## Revisión de la marcha, el agarre y la siega · pendiente de aprobación

Estas medidas sustituyen a las anteriores. Se conserva la ilustración de Luto. La cara y la melena usan las sombras del atlas sin reclasificar cada tono al cambiar de escala. El trazo sigue el material, como en el Ballestero oliva. La tela cae desde la cintura y el muslo, con los tobillos libres. En marcha se alternan los pies. Solo al frenar se abre la guardia. Como en el Necrófago, el apoyo trasero empuja la pelvis antes de que gire el hombro. La mano baja tira del mango y la alta conduce la hoja, como en el Fosero. Las manos conservan la distancia sobre el asta rígida.

| Acción | Impulso y salida | Preparación / contacto / recogida en ms |
|---|---|---|
| Entrada | El pie delantero gana terreno, sale la cadera y el filo cae desde arriba. | 360 / 60 / 180 |
| Bajo | La rodilla delantera absorbe el peso. La mano alta guía el filo por debajo de la cintura. | 360 / 60 / 180 |
| Revés | Desde el apoyo bajo se extienden las piernas y se abre el codo para subir por el costado. | 360 / 60 / 180 |
| Ascendente | Mayor extensión de la cadera y retorno del mango al hombro para interceptar el salto. | 420 / 70 / 210 |
| Siega | La mano alta carga por encima de la cabeza. El pecho acompaña el tirón y la hoja roza el suelo antes de recoger. | 420 / 70 / 210 |
| Amago | Los codos recogen el asta antes de abrir el corte con el paso real. | 360 / 60 / 180 tras el engaño |
| Sello | El cuerpo se asienta sobre los dos pies. El descenso del engaste da la señal de emisión sobre la marca, siguiendo la lectura del foco de la Viuda. | 840 / 140 / 420 |

Ritmo base 60/10/30. En la ráfaga, la entrada enlaza bajo, revés y bajo a 144 / 24 / 72 ms cada uno. La siega termina la serie a 180 / 30 / 90 ms. La carga lleva la cadera hacia atrás. La pelvis arranca en la clave 11, el giro de hombros en la 14 y el filo contacta en la 23. La inercia lo lleva hasta la 30. La estela recorre posiciones anteriores de la punta y se apaga al recoger. Se conservan daño, desplazamiento físico y ventanas de esquiva.

En Godot se compararon las siete acciones en ambos sentidos con y sin efectos. A 1,55 u de separación, tras dos segundos en guardia, la punta queda a 1,08 u y el punto más adelantado del arco muestreado a 1,27 u. Se comprobó el hueco frente al cuerpo de la protagonista en los dos perfiles. Al contacto la punta llega a 1,97 u, salvo el ascendente a 1,81 u. En la siega baja de 2,77 u a 0,02 u del suelo. La prueba de Hiladora recorre las articulaciones, ambos apoyos y las uniones de la mano al arma. La cadena, el contacto, la esquiva, los puños y la daga se verificaron a 30, 60 y 120 Hz. Pasaron `hiladora`, `rival_contact`, `rival_impact` y `combat_weapons`. Coste local de colocación de la piel de 33 a 59 µs de media por acción en la muestra de desarrollo.

Pendientes externos a esta revisión. `rival_motion` se detiene en el ID 0, ataque 1, clave 14. `procession` espera para el ID 30 la textura del atlas general y encuentra la textura propia del Fosero. Queda la valoración de la animación en partida por el equipo.

## Cadencia de la marcha y continuidad de la ráfaga · pendiente de aprobación

La distancia por ciclo de dos pasos pasa de 0,82 alturas al andar a 1,12 en carrera. A 5,1744 u/s se midieron 4,04 pasos por segundo frente a los 7,66 anteriores. Como en el Necrófago, la entrada aprovecha el apoyo trasero. El pie delantero solo amplía la base si hay avance físico. La Hiladora conserva la flexión al enlazar los bajos, se incorpora en el revés y recoge el asta con las dos manos como el Fosero. La salida del cuarto corte inicia la subida de la siega. Si el objetivo sale del alcance entre cortes, los brazos vuelven a guardia en 210 ms sin demorar la decisión de la IA.

Se mantiene el reparto 60/10/30. En la serie, la entrada usa 360/60/180 ms, los tres enlaces 144/24/72 ms cada uno y la siega 180/30/90 ms antes de las reacciones. La preparación llega a la clave 13 al 50 % en el golpe normal y al 36 % en los enlaces rápidos. El contacto sigue en la 23. Partiendo a seis unidades, a 60 Hz sin pausas de impacto, las ventanas se abren en los pasos de física 75, 98, 113, 128 y 145 antes y después del ajuste. El mayor salto de la punta en un fotograma baja de 0,407 a 0,237 alturas. Con la física completa y sus pausas, la captura a velocidad real registra 75, 101, 116, 131 y 151 en ambos sentidos.

En Godot se revisaron las siete acciones en ambos perfiles con y sin efectos. A 1,55 u durante dos segundos en guardia, el arco muestreado alcanza 1,27 u y deja libre a la protagonista. La punta conserva el alcance de contacto y baja a 0,02 u del suelo en la siega. La prueba `hiladora` cubre carrera, uniones, ráfaga completa y retirada tras el revés a 30, 60 y 120 Hz. Pasan también `rival_contact`, `rival_impact` y `combat_weapons`, con esquiva y armas cortas. La colocación de la piel promedió entre 35 y 69 µs por acción en la muestra local de 121 poses por variante.

## Marcha de acecho y frenada · pendiente de aprobación

La velocidad se adapta a la distancia que queda por recorrer. A una unidad del punto de parada, la marcha sostenida baja de 3,77 a 1,94 pasos por segundo y de 4,70 a 1,80 u/s. En retirada alcanza 1,71 u/s. En persecución larga conserva la mayor velocidad del rango B, con 4,256 u/s y 3,36 pasos por segundo. El talón se eleva menos y la cadera apenas rebota al caminar. Como en el Fosero, las manos estabilizan el asta. El pie delantero recibe el peso al frenar y el trasero impulsa la entrada, como en el Necrófago.

Al retroceder el muslo cercano, el forro se recoge bajo el pliegue granate y deja visible la otra rodilla. La costura de la cintura permanece fija. Se comprobaron 1.080 poses entre marcha, carrera, retirada y parada en ambos sentidos sin inversión de los triángulos del forro. La colocación de la piel promedió entre 50 y 95 µs por acción en la muestra local de 121 poses por variante.

Desde seis unidades a 60 Hz, la preparación empieza a los 1,35 s en lugar de 0,90 s. La velocidad justo antes de cargar baja de 4,71 a 1,81 u/s. Sin pausas de impacto, las cinco ventanas se abren en los pasos de física 102, 125, 140, 155 y 172. Se conservan los intervalos y el reparto 60/10/30 de la tabla. La ráfaga mantiene 360/60/180 ms de entrada, tres enlaces de 144/24/72 ms y 180/30/90 ms de siega.

En Godot se comprobaron la aproximación, las articulaciones, la ráfaga y su interrupción en ambos sentidos a 30, 60 y 120 Hz. En marcha sostenida no se midió deslizamiento de la planta apoyada. A 60 Hz se revisaron parada, retroceso y cambios de perfil con las pruebas de continuidad del ID 7. Las siete acciones se vieron con y sin efectos a ambos lados. En dos segundos de guardia a 1,55 u, el borde de la hoja se mantuvo a 1,27 u como máximo. Pasaron `hiladora`, `rival_contact`, `rival_impact` y `combat_weapons`, incluidas la esquiva y las armas cortas. La prueba general `rival_ai` repite los fallos previos de repertorio y variedad del patio 1. `rival_turn` falla en las líneas 193 y 66 con otros rivales.

## Continuidad de las piernas · pendiente de aprobación

La rodilla, la tibia y el pie cercanos pasan juntos por delante del faldón. La tibia de atrás usa el perfil completo del mismo dibujo, con la sombra de la pierna lejana. Como en el Fosero, la planta que recibió el peso al frenar se mantiene hasta el relevo. Si aún está en el aire, acaba el paso. La cadera acompaña al muslo y conserva una ligera flexión al extender la pierna, siguiendo el apoyo del Necrófago. Al preparar el Sello, la Hiladora levanta el pie si aún tiene que recogerlo.

Se mantienen los impulsos y el reparto 60/10/30 de la tabla. La ráfaga conserva la entrada de 360/60/180 ms, los tres enlaces de 144/24/72 ms y la siega de 180/30/90 ms. En ambos perfiles se revisaron las siete acciones con y sin efectos. Tras dos segundos de guardia a 1,55 u, el borde alcanzó 1,27 u. En contacto, la punta llega a 1,97 u en los tajos y a 1,81 u en el ascendente.

En Godot a 60 Hz se comprobaron 1.080 poses de marcha, carrera, retirada y parada en ambos sentidos, y 105 distancias de aproximación. Desde 4 u, la rodilla cercana se desplazó un 1,2 % de la altura del personaje en el primer fotograma de carga, frente al 9,9 % anterior. Pasaron `hiladora`, `rival_impact`, `rival_contact` y `combat_weapons`, con ráfaga y esquiva a 30, 60 y 120 Hz. Colocar la piel costó entre 53 y 107 µs de media por acción en 121 muestras locales.

En las 35 transiciones del ID 7, el mayor desplazamiento local de un vértice visible de las piernas fue de 0,092 alturas por fotograma. Los 14 casos de apoyo en ataque pasaron, incluido el Sello tras la marcha. Quedan tres fallos previos de `rival_continuity` al invertir la siega, el revés y el amago. Se reprodujeron con el cálculo anterior de los apoyos y corresponden a los vértices 1248 y 1249 del asta auxiliar en `stride`. La Hiladora se dibuja con `guard_skin`.

## Cruce de piernas y caída de la falda · pendiente de aprobación

Cada rodilla comparte cuatro puntos de contorno entre muslo y tibia. La cadera acompaña el relevo de los apoyos y cada talón se levanta sobre la punta de su propio pie. Del Fosero se conserva la estabilidad al frenar y del Necrófago, el impulso de la pierna atrasada. El pliegue granate sigue el muslo hasta la abertura. El bajo cuelga desde ahí y se recoge al agacharse. El jirón que cruzaba la rodilla pasa por detrás de ella.

En Godot 4.6.3, `hiladora` comprobó 5.196 poses, incluidas 1.080 de marcha, carrera, retirada y parada. En ambos sentidos se mantuvieron unidas las rodillas, sin triángulos invertidos en las piernas ni en la falda y con el bajo por encima del suelo. Se revisaron las siete acciones con y sin efectos. La guardia a 1,55 u dejó el borde a 1,27 u durante dos segundos. Al contacto, la punta alcanzó 1,97 u en los tajos y 1,81 u en el ascendente. Se mantienen los impulsos de la tabla y el reparto 60/10/30. La ráfaga conserva 360/60/180 ms de entrada, tres enlaces de 144/24/72 ms y 180/30/90 ms de siega.

Pasaron `rival_impact`, `rival_contact` y `combat_weapons`, con esquiva a 30, 60 y 120 Hz y 672 golpes cortos. Se comprobó la pausa y se volvió a instanciar la escena entre 720p y 4K sin mando conectado. La colocación de la malla tardó de 41 a 81 µs de media por acción en 121 muestras locales. Se repitieron las 35 transiciones del ID 7 y persisten los tres fallos del asta auxiliar descritos arriba.
