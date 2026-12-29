# Atlas del Eclipse · Echoes of Dawn

Carta topográfica de la pestaña **Mundo** integrada el 29 de diciembre de 2026. La lámina de 1536 × 1024 en gris piedra y azul pizarra está en `art/AtlasDelEclipse.png`. Al iniciar el juego, la lámina y sus coordenadas se activan juntas. Sin ese recurso se mantiene el atlas anterior.

## El día después de la conquista

El acueducto del Valle aún conduce al poblado. Más al este, el mismo río cae al vacío antes de llegar al mar. La grieta ha partido el anillo de Nácar y los dos extremos del puente han quedado a distinta altura. En la costa solo asoman los espigones del antiguo puerto. Al sur, las arcadas que antes daban al agua hoy se levantan en un lecho seco.

La única obra reciente es la red de calzadas negras que sale de la ciudadela imperial. Desde allí el enemigo domina los pasos nevados y la vía oriental, mientras el Refugio, los cerezos de Poniente y los campos del Valle sobreviven al otro lado de la fractura.

El **jefe final** tiene su sede prevista en la **Torre sin sol**, al final de la Ciudadela del eclipse, en el noreste. El mapa identifica el Imperio del Eclipse con una fortaleza roja y la categoría «Trono imperial». El encuentro queda pendiente de diseño y producción.

## Territorios y peligro propuesto

Las franjas orientan el futuro diseño de encuentros. La remasterización conserva la dificultad de juego actual, las hogueras y los sellos. Una ciudad ocupada aún puede albergar una posada, y una cueva de un bosque tranquilo puede ser peligrosa.

| Franja | Territorio | Cómo reconocerlo | Decisión de exploración |
| --- | --- | --- | --- |
| I · Abrigo | Refugio, Bosque de Poniente y Valle de las Campanas | Campanario aislado, copas marfil y el acueducto en el claro | Salir al oeste por Poniente hacia Linde o al este por la armería hacia el Valle. |
| II · Poblado | Villa del molino, Linde y Arboleda de los ecos | Campos vivos, aspas de madera y dos pozas de luz en la espesura | Bordear las raíces por el bosque o entrar en Raíces del patíbulo para alcanzar la arboleda encantada. |
| III · Inundado | Marismas de índigo, Costa del faro y Reino de la marea | Canales de limo entre los islotes y columnas que emergen del mar | Seguir la costa o descender por la Gruta de los ahogados. |
| III · Aislado | Pinar de escarcha, Aldea del alud, Garganta de cristal y Paso del vendaval | La nieve cubre las cumbres. Una lengua de hielo azul baja al lago por encima del caserío | Buscar refugio en la aldea o atravesar la Caverna de las agujas, con un desvío al Lago subterráneo. |
| III · Exhausto | Dunas de azafrán, Bazar de la luna, Templo del mediodía y Cañón de los hornos | Arcos enterrados en sal, palmeras junto a la última poza y canteras de arenisca | Reponer en el bazar, explorar la Tumba del sol o buscar la fragua por el cañón. |
| IV · Sitiado | Puerto de las velas y Bahía de los pecios | El agua entra por la antigua muralla del puerto. Las calles se pierden entre las islas | Cruzar la Bodega de los náufragos o buscar la costa desde tierra. |
| IV · Ocupado | Ciudad de Nácar, Santuario de arces y Ciudad del ibis | La brecha divide la capital blanca. Los campos calcinados llegan hasta el bosque de arces | Pasar por las ruinas o rodear la línea de ocupación desde el cañón. |
| V · Frente imperial | Caldera del ocaso, Fragua de los gigantes y Ciudadela del eclipse | Tres coladas de lava entre la cresta de basalto y los bastiones del trono | Entrar por el volcán, la prisión de la cumbre o el subsuelo del santuario. |

## Tres entradas al imperio

Los siguientes recorridos usan conexiones existentes de `scripts/territories.gd`. Son alternativas que el jugador puede explorar. El cálculo de ruta a pie también tiene en cuenta distancias y escaleras.

| Acceso | Itinerario de referencia | Último tramo |
| --- | --- | --- |
| Norte | Refugio → Poniente → Bosque de Linde → Arboleda de los ecos → Pinar de escarcha → Aldea del alud → Paso del vendaval | Cárcel de la cumbre → Ciudadela |
| Capital | Refugio → Valle de las campanas → Ciudad de Nácar → Santuario de arces | Basílica invertida → Ciudadela |
| Sur | Refugio → Valle de las campanas → Mina del bronce → Dunas de azafrán → Cañón de los hornos | Fragua de los gigantes → Caldera del ocaso → Ciudadela |

Poniente es el sector occidental del ID 0. Se conserva la salida de Linde. Las 55 áreas se representan mediante 37 destinos seleccionables. Las seis posadas comparten la marca de su población y las doce galerías comparten la de su mazmorra. El relieve, la longitud recorrible y el orden físico siguen siendo independientes.

## Criterios de dibujo y referencias

- Las dos cartas aportadas por el estudio guían la vista desde arriba, las cuencas y los contornos de las costas. Los edificios y las crestas se levantan en relieve para que conserven su silueta. La geografía se articula en torno a la fractura que nace junto a la ciudadela y desemboca en el estuario del suroeste.
- Del Refugio se toman las aristas de piedra en sombra y la forma del campanario. Del Valle se toman la luz rota de las copas, los arcos con musgo y la continuidad del agua. Las capturas de Poniente fijan el color marfil de las flores y la posición del claro al oeste de la capilla.
- Los hitos separan destinos y sugieren desvíos, siguiendo el [análisis del relieve de Breath of the Wild](https://www.nintendolife.com/news/2017/10/zelda_breath_of_the_wilds_ingenious_design_is_all_about_triangles_apparently). La relación entre cavernas y superficie toma como referencia los [mapas de Tears of the Kingdom](https://www.gamesradar.com/zelda-tears-of-the-kingdom-map-full-hyrule-revealed/). Los pasos entre territorios y sus rutas opcionales se estudiaron en el [atlas de Elden Ring](https://www.shacknews.com/article/130335/elden-ring-map-all-areas).
- La pestaña Mundo muestra una carta estática. Las curvas de nivel describen las pendientes y los contornos marinos indican la profundidad. El terreno, las rutas y la vista lateral permanecen fijos durante la consulta. Se conservan las transiciones de menú y viaje y la animación de la pestaña Zona.

## Verificación en Godot 4.6.3

- Escena `scenes/EchoesOfDawn.tscn`, con personaje y HUD a mediodía. Poniente a −85, −54 y −19 m, capilla a 0 y 16 m, Valle a 34, 171 y 323 m y umbral de la mina a 345 m. Revisión de ambos atlas con los mismos datos, sin guardar partida.
- En la vista previa se cargó la textura en memoria antes de instanciar la escena. Las pruebas cubrieron la selección de los 37 destinos, la separación de sus áreas de clic, las 66 curvas en ambos sentidos, el filtro, la cruceta y el teclado. Se verificaron la vuelta al Refugio, las 109 hogueras, los 55 destinos de ruta y la serialización en memoria.
- Se probaron vistas de 1280 × 720, 1920 × 1080 y 3840 × 2160, pausa, reinicio, cuatro horas y los ocho estados de clima. En una RTX 5070, con la lámina nueva a 1080p en una subventana de renderizado y la aplicación a pantalla completa, la media de 300 fotogramas sin sincronización vertical fue de 3,61 ms. La apertura y el cierre pasaron a 30, 60 y 120 Hz.
- Con ambos atlas, `tests/map_connections.gd` pasó en 255 encuadres a 720p y tres en pausa a 4K. En `tests/map_surfaces.gd` se supera la comprobación del atlas y falla la posterior del suelo del Valle, que exige más de 3000 px de ancho cuando el recurso mide 1817. En `tests/world_weather.gd`, `ArboledaPonienteValle.png` figura en el pasaje del Refugio sin declarar su reacción al clima. Ambos fallos se reprodujeron también con la ilustración anterior.
- Quedan pendientes los mandos físicos y su desconexión, las pruebas en Steam Deck y el equilibrio de los encuentros. Continúa activo el modo de práctica del proyecto.
