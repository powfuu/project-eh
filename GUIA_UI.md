# ECHOES OF DAWN · Dirección visual de la interfaz

La [galería de Mortal Shell II](https://interfaceingame.com/games/mortal-shell-ii/) sirve de referencia para la composición, la jerarquía y el uso de la luz. ECHOES OF DAWN conserva su ilustración, sus retratos, su eclipse y la llama de las almas.

## Composición

| Situación | Foco | Información secundaria |
| --- | --- | --- |
| Exploración y duelo | El centro queda libre para leer poses y ataques. | Vida, energía y almas abajo a la izquierda. Atajos a la derecha. La fijación solo señala al rival con un rombo. No mostrar su vida, cifras ni barras sobre los enemigos. |
| Pausa y hoguera | El refugio sigue visible. La pausa ocupa la izquierda y la hoguera la derecha. | El texto bajo las opciones explica la selección o confirma el descanso. |
| Inventario | El personaje se ve a cuerpo entero en el centro. | A la izquierda, mochila de cuatro columnas con filtros Z/X y una E sobre cada pieza equipada. Q/E cambia de pestaña. Alinear nombre, nivel y almas a la derecha. A la derecha se comparan los atributos del arma, efecto, peso, velocidad y carga prevista. Mantener las constantes vitales visibles mientras el mundo siga activo. |
| Bendiciones | Conservar el personaje con su equipo actual. | Mostrar seis engranajes en dos columnas y el estado del engranaje seleccionado. |
| Pasivas y atributos | Conservar el personaje con su equipo actual. | Vincular los efectos a cada acabado y mostrar los costes de combate y el efecto del siguiente rango. |
| Armería de Osario | Compartir la silueta central y la ficha comparativa del inventario. | Categorías arriba. Catálogo de cuatro filas a la izquierda, con el precio y el saldo previsto debajo. Mostrar el importe que falta si la compra supera el saldo. |
| Creación | Previsualización amplia a la izquierda. | Categorías arriba, selección y datos a la derecha, acciones al pie. |
| Diálogo | El retrato identifica a quien habla. | Oscurecer la franja de lectura. Separar nombre, parlamento y respuestas. |
| Atlas y bestiario | El terreno y la criatura elegida son protagonistas. | En el atlas, agrupar la leyenda al pie. En el libro, conservar la cuadrícula al cambiar de ficha. |

**Libro de criaturas.** Comparar la ficha seleccionada con la misma criatura en reposo en la sala. Comprobar que la nueva paleta y el cel shading se lean bien en ambas vistas según la [guía de enemigos](REFERENCIA_ENEMIGOS.md). Observar una respiración completa. Revisar la nuca y los reflejos de las crestas del Homúnculo, el contraste entre faja y daga del Ratero y la separación entre incisivos y hocico del Roedor. Cambiar de ficha y volver para comprobar el encuadre y que la pose se recupera sin saltos.

## Material, texto y selección

- Usar Cinzel en mayúsculas espaciadas para pestañas y títulos, Crimson Pro para nombres y lectura, y la sans serif de Godot para datos y controles. Medir cada título con la fuente que lo dibuja. En el lienzo de 1600 × 900, partir de 24–32 px para títulos y 17–21 px para datos.
- El fondo es negro. Utilizar blanco `#F2F2F2` para el texto principal, gris `#B5B5B7` para el secundario y amarillo suave `#E8D99D` en la selección.
- Usar `blade_meter` para la vida rubí y la energía jade. Conservar los remates diagonales, la estela de daño, el pulso crítico, las partículas y los destellos de curación y recarga.
- El círculo de aguante usa un arco sólido de 5 px sin borde. El tramo gastado ocupa solo la parte vacía. El tramo disponible usa dorado suave `#DBBF90`. Cambia a rojo `#ED4245` al 20 % o menos y mientras dure el agotamiento.
- En `scripts/stage.gd`, usar `menu_wash` para dirigir la luz, `veil` para oscurecer una zona de lectura e `inventory_surface` para una ficha. Evitar marcos opacos alrededor de cada grupo.
- Usar `inscription` para títulos cortos, `ui_tile` para selección y `key_hint` para acciones. El foco debe distinguirse por su forma incluso sin color. Dar prioridad visual a la selección sobre el simple paso del puntero.
- Al mover una pestaña o una celda, compartir el rectángulo entre dibujo y entrada. Mantener las zonas de clic separadas. Probar teclado, mando y ratón, nombres largos, personajes altos y fondos claros y oscuros.

## Movimiento

- Animar con el reloj de la interfaz, incluso con el juego en pausa. Mantener la entrada activa desde el primer fotograma y calcular las zonas de clic a partir de la posición de destino.
- Usar `ui.slide` con una clave por grupo para desplazar el foco en 160–180 ms. Si se cambia de dirección durante el recorrido, partir de la posición visible. Dibujar el marco después de las casillas.
- Usar `ui.weight` para iluminar al pasar el puntero, `ui.pulse` para confirmar la pulsación y `ui.reveal` para introducir un valor nuevo. No reiniciar el efecto mientras persista el mismo valor.
- Mantener la figura estable en el creador y conservar las capas de personaje hasta terminar el fundido de cierre. No retocar las animaciones de combate al cambiar las de los menús.

## Verificación

Ejecutar `godot --headless --path . -- --verify` desde el proyecto. Comprobar también en una ventana el contraste, la silueta del arma y el personaje, el cambio de foco, la comparación de objetos y la legibilidad en combate.
