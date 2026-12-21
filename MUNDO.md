# Atlas de Vigilia

## Primer recorrido

Pulsa **E** junto al punto de aparición del Refugio. El arco del valle permite volver. Camina hacia la derecha hasta el primer obelisco, **Acueducto**, y pulsa **E** para encender la hoguera. Al salir del menú ya tienes un lugar al que regresar.

Desde el valle puedes tomar el camino del bosque, entrar en la mina, subir a la abadía o buscar la villa. Las puertas con reja dan acceso a mazmorras. Si el paso está sellado, el mensaje indica qué guardián lo protege.

## Orientación

| Acción | Teclado y ratón | Mando |
| --- | --- | --- |
| Abrir el atlas | M | Pausa y después Y |
| Alternar entre zona y mundo | Tab | Y |
| Elegir región y hoguera | A/D y arriba/abajo, o clic | Cruceta |
| Trazar una ruta a pie | R | X |
| Viajar a una hoguera | E o clic en Viajar | A |
| Ajustar el mapa local | Rueda y arrastre | Cruceta vertical y horizontal |
| Marcar y borrar un destino local | Clic izquierdo y derecho | A en el centro y X |
| Cerrar | M o Esc | B |

La cruz señala una mazmorra, el cuadrado una población y el doble círculo la región actual. Elige un destino y traza una ruta para ver en la brújula el siguiente paso y la distancia hasta la salida. El itinerario usa el menor número de conexiones abiertas. Se recalcula al cruzar una puerta. Una marca local es independiente del itinerario.

## Vida, viajes y economía

- Hay tres hogueras en cada una de las 24 regiones exteriores y en cada una de las 12 mazmorras. Las galerías y las tabernas comparten el destino de su zona principal.
- Encender una hoguera fija el punto de retorno. Descansar recupera vida, energía, aguante y al menos tres frascos. Los viajes rápidos también descansan y cambian el punto de retorno. Los caminos y las escaleras conservan los recursos actuales.
- Los enemigos comunes vuelven tras descansar. Los 18 cotos de caza permiten repetir encuentros tras unos 24 segundos si te apartas del punto de aparición. Los guardianes derrotados permanecen muertos.
- Al caer en el exterior pierdes una cuarta parte de las almas y vuelves a la última hoguera. Recupera el depósito con **E**. Solo se conserva el último depósito. Las muertes de práctica en el patio no descuentan almas.
- La armería comparte el equipo del Refugio. La alquimia vende frascos y restaura vida. La caravana vende raciones y ofrece transporte. En la posada puedes descansar o esperar a otra hora. Los guías marcan cofres y caminos.
- El archivo de partida conserva visitas, hogueras, punto de retorno, cofres, guardianes y almas pendientes de recuperar. Las partidas anteriores empiezan en el Refugio.

## Mazmorras

Cada mazmorra tiene tres tramos, dos escaleras a una galería opcional y un atajo que desbloquea el guardián. Las galerías contienen vasijas que permiten llevar cinco frascos.

| Entrada | Mazmorra | Galería | Atajo |
| --- | --- | --- | --- |
| Camposanto de Véspera | Cripta del diezmo | Fosa del recaudador | Valle de las campanas |
| Bosque de Linde | Raíces del patíbulo | Vivero de larvas | Arboleda de los ecos |
| Abadía sin techo | Archivo de las ánimas | Depósito de códices | Ciudad de Nácar |
| Pinar de escarcha | Caverna de las agujas | Lago subterráneo | Garganta de cristal |
| Paso del vendaval | Cárcel de la cumbre | Camino de los grilletes | Ciudadela del eclipse |
| Dunas de azafrán | Tumba del sol | Cámara de perfumes | Templo del mediodía |
| Cañón de los hornos | Fragua de los gigantes | Canal de escoria | Caldera del ocaso |
| Bahía de los pecios | Bodega de los náufragos | Santuario de los pilotos | Puerto de las velas |
| Marismas de índigo | Gruta de los ahogados | Cauce de raíces | Reino de la marea |
| Santuario de arces | Pagoda de las máscaras | Sala de las horas | Ciudad del ibis |
| Ciudadela del eclipse | Basílica invertida | Galería de los mártires | Santuario de arces |
| Valle de las campanas | Mina del bronce | Pozo de fundición | Dunas de azafrán |

## Edición y pruebas

Los recorridos suman 13 992 metros de juego fuera del Refugio, contando los interiores. Cada zona es un tramo de desplazamiento lateral con salidas. Solo se simulan las patrullas cercanas de la zona activa. La elevación modifica la proyección del suelo, los actores y la cámara. Los saltos y las colisiones mantienen el suelo local como referencia.

- [Territorios](scripts/territories.gd) contiene las conexiones, los nombres, la longitud, los grupos de criaturas y las referencias de arte. Conserva los identificadores al editar partidas existentes.
- [Exploración](scripts/realm.gd) gestiona viajes, comercios, patrullas, clima y persistencia.
- [Paisajes](scripts/landscape.gd) dibuja los planos del escenario, la vegetación y los elementos interactivos. Los [recursos](art/mundo) reúnen los fondos de dos en dos.
- [Atlas](scripts/realm_map.gd) dibuja el mapa de zona, el continente y la brújula.
- Ejecuta `godot --headless --path . --script tests/realm.gd` después de importar los recursos. La prueba recorre el grafo, comprueba los atajos y valida la serialización en memoria.
