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
