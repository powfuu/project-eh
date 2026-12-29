# Atlas de ECHOES OF DAWN

Consultar este atlas para la geografía y las conexiones. Para el acabado visual de cualquier zona, seguir la [guía de fondos](REFERENCIA_FONDOS.md) y sus tres referencias aprobadas.

## Primer recorrido

El terreno mide **14.100 metros** de extremo a extremo, incluido el Refugio. Camina hacia la derecha, pasa la armería y sigue por el Valle de las campanas. Tras el valle encontrarás la Mina del bronce, el Pozo de fundición y el Bosque de Linde. El recorrido termina en la Ciudadela del eclipse. Puedes volver caminando en dirección contraria.

Hacia la izquierda, cruza el Patio de las voces y pasa bajo el arco de piedra. El Bosque de poniente se recorre a pie. Tras los cerezos y el claro de los faroles, usa la acción de interacción bajo el segundo pórtico para entrar en el Bosque de Linde. La misma puerta permite regresar. La esquiva permite pasar junto al rival de práctica.

Las 55 áreas comparten el mismo espacio. No hace falta interactuar para avanzar. Las puertas y escaleras ofrecen atajos opcionales y los guardianes custodian los pasos sellados y las almas perdidas selladas. Las patrullas lejanas pausan su actividad y conservan sus heridas hasta el descanso.

## Orientación

| Acción | Teclado y ratón | Mando |
| --- | --- | --- |
| Abrir el atlas | M | Pausa y después Y |
| Alternar entre zona y mundo | Tab | Y |
| Elegir región según la posición en pantalla | WASD, flechas o clic | Cruceta |
| Elegir hoguera en la región | Z/X o clic | LB/RB |
| Mostrar solo las regiones visitadas | F | L3 |
| Volver a tu región o centrar el plano local | Espacio | R3 |
| Trazar una ruta a pie | R | X |
| Viajar a una hoguera | E o clic en Viajar | A |
| Saltar entre lugares del plano local | A/D o izquierda/derecha | Cruceta horizontal |
| Acercar y alejar el plano local | W/S, arriba/abajo o rueda | Cruceta vertical |
| Marcar y borrar un destino local | E/R o clic izquierdo y derecho | A/X |
| Cerrar | M o Esc | B |

Las líneas curvas del atlas siguen la calzada. La franja inferior ordena los paisajes según el recorrido a pie y muestra con una aguja tu posición en la ruta. El ancho de cada tramo fuera del Refugio es proporcional a su distancia.

El arco señala una mazmorra, la torre una población y el rombo blanco sobre un icono tu región actual. El anillo dorado sigue la selección. Tab conserva la selección y el zoom al alternar las vistas. También puedes arrastrar el plano local con el ratón. Elige un destino y traza una ruta para ver en la brújula el siguiente paso y la distancia hasta la salida. El itinerario sigue el terreno continuo e indica el siguiente tramo a pie. Una marca local es independiente del itinerario.

## Vida, viajes y economía

- Hay tres hogueras en cada una de las 24 regiones exteriores y en cada una de las 12 mazmorras. Las galerías y las tabernas comparten el destino de su zona principal.
- Las 109 hogueras están disponibles desde el inicio, incluida la del Refugio. Usar una hoguera fija el punto de retorno. Descansar recupera vida, energía, aguante y al menos tres frascos. Los viajes rápidos también descansan y cambian el punto de retorno. Los caminos y las escaleras conservan los recursos actuales.
- Los enemigos comunes vuelven tras descansar. Los 18 cotos de caza permiten repetir encuentros tras unos 24 segundos si te apartas del punto de aparición. Los guardianes derrotados permanecen muertos.
- Al caer en el exterior pierdes una cuarta parte de las almas y vuelves a la última hoguera. Recupera el depósito con **E**. Solo se conserva el último depósito. Las muertes de práctica en el patio no descuentan almas.
- La armería comparte el equipo del Refugio. La alquimia vende frascos y restaura vida. La caravana vende raciones y ofrece transporte. En la posada puedes descansar o esperar a otra hora. Los guías marcan almas perdidas y caminos.
- El archivo de partida conserva visitas, hogueras, punto de retorno, almas perdidas recogidas, guardianes y almas pendientes de recuperar. Las partidas anteriores empiezan en el Refugio.

## Mazmorras

Cada mazmorra tiene tres tramos, dos escaleras a una galería opcional y un atajo que desbloquea el guardián. Las galerías también contienen almas perdidas. Al recogerlas, su luz viaja hasta el personaje y aumenta el saldo de almas una sola vez.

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
- [Animación ambiental](scripts/world_motion.gd) mueve campanas, faroles, telas, ruedas, flores, aves y partículas con el reloj de la escena y el viento.
- [Reacción al clima](scripts/world_weather.gd) reúne cómo responde cada material. Las [normas del mundo vivo](NORMAS_MUNDO.md) son obligatorias para todo arte nuevo.
- [Atlas](scripts/realm_map.gd) dibuja el mapa de zona, el continente y la brújula.
- Ejecuta `godot --headless --path . --script tests/realm.gd` después de importar los recursos. La prueba comprueba la navegación por teclado desde cada región, recorre el grafo, comprueba los atajos y valida la serialización en memoria.

### Bosque de poniente · sector occidental del Refugio (ID 0) · 29/12/2026

- Propuesta pendiente de validación visual. El paso occidental amplía el recorrido 72 m sin desplazar la capilla, el patio, los puntos de práctica ni el Valle. El origen de los guardados sigue en 0.
- De este a oeste, el arco de piedra en −17,5 m da paso a los cerezos. El claro queda entre dos faroles y el pórtico de −88,5 m enlaza con Linde (ID 2). El último metro permite accionar la puerta desde ambos lados.
- En la escena EchoesOfDawn, [el bosque](scripts/western_forest.gd) usa el horizonte del Prado, árboles a media distancia, pórticos y faroles sobre la calzada del Valle. [El umbral](scripts/refuge_passage.gd) invierte el perfil de las hiladas para enlazar con el piso a cota cero. La luz, el viento y el clima proceden de Stage y WorldWeather. Sin sistema térmico propio.
- [El atlas local](scripts/world_map.gd) mantiene dos láminas y marcadores independientes. El [recorrido de prueba](tests/western_forest.gd) comprueba esquiva, pasos de ida y vuelta, salida este y carga de posiciones simuladas. Controles adicionales en map_connections, world_routing y world_weather.
- Revisión a mediodía con HUD en −12, −18, −23, −30, −53 y −88,5 m. Pendientes de validación visual la noche y los cambios de clima, además de pantalla completa, Steam Deck y mando físico.
- Medición breve en Apple M3, OpenGL Compatibility, ventana de 1600 × 900. Doce fotogramas por posición tras cuatro de calentamiento. Media de 23,0 ms en el claro, 31,9 ms en el arco oeste y 50,3 ms en la salida este. El monitor indicó 4,33 GB de texturas en el conjunto del juego. La muestra no acredita 60 FPS estables.

### Refugio · paisaje tras los arcos (ID 0) · 29/12/2026

- Propuesta pendiente de validación. En EchoesOfDawn, [las capas de la capilla](scripts/chapel_layers.gd) usan ValleAcueducto.png como paisaje fijo y fuente del reflejo. Los vanos dan al exterior entre el Bosque de poniente y el Valle de las Campanas. Se conservan la arquitectura, los apoyos y ambos pasos.
- [Los cerezos](scripts/chapel_cherries.gd) reutilizan ValleArboleda.png y los recortes de [las ramas del Valle](scripts/valley_branches.gd). Cada árbol tiene cuatro ramas con pivotes propios y una base fija. Los pétalos siguen el viento del escenario. La fachada oculta el conjunto.
- [El material del bosque](scripts/chapel_woodland.gdshader) conserva las coordenadas del arte y recibe la luz, la bruma, la humedad y la escarcha. La vegetación y el acueducto mantienen distintas velocidades de paralaje.
- Revisión desde el patio, el centro y la armería. Pruebas de los ocho climas a cuatro horas del día, recarga y paralaje en ambos sentidos. En Apple M3 a 1600 × 900, la muestra de 30 fotogramas del centro dio 12,76 ms de media y 4,33 GB de texturas en el conjunto del juego. Pendiente medir en Steam Deck.
