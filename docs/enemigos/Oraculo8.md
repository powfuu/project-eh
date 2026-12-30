# Oráculo del fango · ID 8

Revisión del 30 de diciembre de 2026, pendiente de valoración visual. Mago terrestre sin ataques básicos. Conserva la máscara, el amuleto y la ropa de juncos. Una aureola partida de cinco puntas y tres colgantes sigue la cabeza y se abre durante el conjuro. La marcha base baja de 2,21 a 1,28 unidades por segundo.

Del Fosero toma la continuidad entre foco, aviso y zona peligrosa. Del Necrófago, la transferencia del peso y la recuperación del hombro. Aquí planta los pies y dirige el amuleto con la muñeca. El brazo libre equilibra el torso. No hay daño de contacto con las manos.

| Conjuro | Preparación | Actividad | Recogida base | Impulso y respuesta |
|---|---:|---:|---:|---|
| Meteoros | 1320 ms | 220 ms | 660 ms | Alza el amuleto, abre los dedos y sostiene la invocación. Salir del círculo fijo antes de que caigan las tres piedras. |
| Escarcha | 960 ms | 160 ms | 480 ms | Baja la mano hacia el suelo delante del cuerpo. Saltar la franja. |
| Temblor | 1080 ms | 180 ms | 540 ms | Descarga ambos brazos desde arriba. Saltar o salir del radio. |
| Proyectil | 960 ms | 605 ms de vuelo | 480 ms | Recoge el codo y extiende la mano hacia el blanco. Esquivar el disparo. |
| Onda | 960 ms | 835 ms de vuelo | 480 ms | Barre a ras del suelo desde el hombro. Saltar el frente. |

Ritmo base 60/10/30 para los tres impactos de área. En los dos proyectiles la actividad depende del recorrido. Los meteoros comparten un impacto de radio 0,69, con alcance de invocación de 6,4. Las grietas y los escombros son temporales. El golpe suma 4 de potencia base y los demás hechizos suman 2.

## Pruebas en Godot 4.8

Ambos perfiles con y sin efectos, cinco gestos. Cuatro simulaciones de 25 segundos esperando a 1,55 y 4,1, con 42 lanzamientos y ningún ataque físico. En guardia a 1,55 la malla alcanzó 0,868. Pasaron tests/oraculo_magia.gd y tests/rival_contact.gd a 30, 60 y 120 Hz, incluida la salida del círculo. Prueba de armas contra el ID 8 sin fallos en 366 trayectorias físicas, 210 disparos y 1098 inicios de contacto.

## Revisión de tinta y materiales · pendiente de valoración

[Comparación en Godot, original a la izquierda y revisión a la derecha](Oraculo8_tinta.png). La piel de combate procede de Luto_corte. Se conserva el montaje y se aplica la línea local del Ballestero y el Fosero. El antifaz con borde de latón destaca el ojo verde. El manto de juncos oliva, la faja granate y el hueso marfil se distinguen sobre la túnica fría.

Godot 4.8 a 1280×720. Veinte capturas en sala con los cinco hechizos en ambos sentidos, entre 542 y 656 llamadas de dibujo de la escena completa. Quince pares de poses aisladas sin efectos para comprobar el gesto original. La tinta final requiere el sombreador de sala. Pasaron oraculo_magia y rival_contact a 30, 60 y 120 Hz. Sin cambios de tiempos, daño ni apoyo.

## Línea de material y sombreado anime · pendiente de valoración

[Antes y después en la misma invocación](Oraculo8_linea.png). A la derecha, el trazo recoge el color de los materiales vecinos y las sombras se agrupan en tres planos. Se mantiene el alfa del original. Se comparó con la Viuda, el Fosero, el Necrófago y el Ballestero de rango B. Sin cambios en gestos, contacto ni tiempos.

Godot 4.8 a 1280×720, veinte capturas de los cinco conjuros en ambos sentidos. La escena registró entre 542 y 656 llamadas de dibujo, como en la revisión anterior. Pasaron oraculo_magia y rival_contact a 30, 60 y 120 Hz.

## Paleta de grafito y oliva · pendiente de valoración

[Comparación en la misma pose](Oraculo8_paleta.png). A la derecha, túnica de grafito, juncos oliva, faja de cuero rojizo y hueso marfil envejecido. Se conserva el verde mágico. Godot 4.8 a 1280×720, cinco hechizos en ambos sentidos, veinte capturas. Pasaron oraculo_magia y rival_contact a 30, 60 y 120 Hz. Sin cambios de movimiento, tiempos ni contacto.

## Acabado del Fosero · pendiente de valoración visual

La referencia es el Fosero equipado que dibuja ProcessionSkin con máscara, sombrero y pico esmeralda. El atlas aislado muestra un diseño anterior. En tinta.gdshader los pliegues se dibujan desde el hombro y la cintura en coordenadas del atlas, con sombra, plano medio y luz en cuña. El grafito, el oliva, la faja rojiza y el marfil son propios del Oráculo. Se conservan la corona, el ojo, el amuleto y la silueta. No cambian los impulsos, el contacto ni los tiempos 60/10/30 y vuelos de la tabla.

Godot 4.6.3, comparación estática a 1280×720 con ambos personajes mirando a la derecha. Pasaron oraculo_magia y rival_contact. Queda pendiente comprobar visualmente las cinco secuencias completas en ambos sentidos con y sin efectos.

## Diseño aprobado y movimiento del péndulo · 30 de diciembre de 2026

La máscara de marfil, el tocado oliva y el péndulo de Oraculo8.res sustituyen al diseño de Luto. La nueva animación queda pendiente de valoración. Como en el Fosero, la herramienta se articula desde el agarre. Aquí la cadena conserva su longitud y oscila bajo los dedos. Del Necrófago se toma el relevo de apoyos antes de lanzar el torso. Las botas siguen el contacto calculado por RivalStride. El borde del faldón y el tocado acompañan la marcha con retraso.

El brazo ya parte alto. Meteoros abre el codo para despejar la máscara. Temblor sube el hombro y descarga el peso. Escarcha baja la muñeca hacia el suelo. El proyectil extiende el antebrazo y la onda barre en diagonal. Se conservan las ventanas 60/10/30 y los vuelos de la tabla inicial, sin daño de contacto adicional.

Godot 4.6.3. oracle_skin comprobó ambos sentidos, 60 muestras de marcha y 70 por conjuro y lado. Pasaron oraculo_magia y rival_contact. Se revisó la animación aislada a 1280×720 y la emisión de los cinco conjuros con la corona en ambos perfiles. La vista previa muestra los gestos en tiempos uniformes para compararlos. Falta revisar la secuencia completa con los efectos de escenario y daño. La prueba general procession pasó el ID 8 tras recarga y se detuvo en el ID 30 por la diferencia entre el atlas y su textura equipada.

## Revisión de pisada y brazos

La marcha descuenta la separación de la malla anterior, recoge la guardia y alterna el apoyo. El brazo libre contrapesa la pierna opuesta al brazo del péndulo. En los cinco conjuros desde parado se mantienen ambas suelas en su sitio. La pelvis absorbe el impulso y el forro sigue la flexión de rodillas sin copiar el giro del pecho. Se conservan el contacto y los tiempos 60/10/30 y vuelos de la tabla.

Godot 4.6.3. oracle_skin comprobó ambos perfiles, alza alterna, amplitud del brazo libre, apoyo en los cinco lanzamientos y longitud de cadena. Pasaron oraculo_magia y rival_contact. Vídeo aislado de 420 fotogramas a 30 Hz, sin efectos de entorno. Pendiente de valoración en combate real.

## Revisión del faldón y las botas

La pieza anterior mezclaba el desplazamiento de ambas rodillas en una única malla. Ahora el forro, los dos paños y la faja giran por separado desde el cinturón. El borde delantero conserva la longitud del dibujo y se limita contra el suelo. La rodilla delantera sigue el pliegue y la caña de la bota gira con el pie. Sin cambios en tiempos 60/10/30, alcance, contacto ni impulso de los cinco conjuros.

Godot 4.6.3, vídeo a 1280×720 y 30 Hz. Se comprobaron los pasos abiertos, el cruce y los lanzamientos. oracle_skin verifica en ambos perfiles las distancias desde el primer vértice de cada pieza, las plantas y la cadena. También pasaron oraculo_magia y rival_contact. Pendiente de valoración en partida con efectos.

## Faldón corto y articulación de piernas

Se retiró el volumen rígido trasero que cubría la pierna izquierda y se acortaron ambos paños. La posición de cada rodilla se calcula desde la cadera y el tobillo, con flexión residual al extender el paso. La caña sigue la espinilla y el pie gira desde el tobillo. Se conservan los impulsos, los tiempos 60/10/30 y el contacto de la tabla.

Godot 4.6.3. oracle_skin comprobó la continuidad entre muslo, rodilla y tobillo en ambos perfiles, durante la marcha y los cinco conjuros. Pasaron oraculo_magia y rival_contact. Vídeo aislado de 14 s a 30 Hz, pendiente de valoración visual en partida.

## Pierna trasera y apoyo del tobillo

La pierna del fondo utiliza el mismo dibujo de pantorrilla y bota que la delantera, con menos luz. Se acercó el apoyo trasero a la cadera y se suavizó la extensión de rodilla. La falda, el impulso de cada conjuro, los tiempos 60/10/30 y el contacto permanecen iguales.

Godot 4.6.3. oracle_skin comprobó los pivotes de ambas botas y la altura de rodillas en ambos sentidos durante marcha y lanzamientos. Pasaron oraculo_magia y rival_contact. Vídeo aislado de 14 segundos, pendiente de valoración en partida.
