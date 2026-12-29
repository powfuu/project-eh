# Echoes of Dawn · Guía de fondos, ambientación y mundo

## Criterio vigente para altas y modificaciones

**El Refugio y el Valle de las Campanas son las dos referencias principales del proyecto.** El equipo confirmó esta dirección el 29 de diciembre de 2026. Se aplica a fondos, suelos, ambientación, zonas nuevas y transiciones. Antes de dibujar, abrir ambos lugares en Godot con la cámara normal y el personaje en el camino.

| Decisión | Refugio | Valle de las Campanas |
|---|---|---|
| Agrupar la luz | Seguir cómo la luz gris recorre una cara del pilar y se rompe en las losas. Las juntas se pierden en sombra. | Seguir los claros entre copas hasta las manchas de luz de la calzada. Dejar descansos entre grupos de hojas. |
| Separar los planos | Comparar campana y pilares con los árboles que se ven por los arcos. La bruma reduce el contraste a distancia. | Comparar el tronco cercano, el acueducto y las siluetas del fondo. La distancia se lee también por el paralaje. |
| Elegir el detalle | Reservar aristas precisas para apoyos, cambios de plano y puntos de interés como las velas. | Concentrar pinceladas en raíces, bases de piedra y bordes de luz. Comprobar la silueta del héroe en los claros. |

**Aplicación a otras zonas.** Anotar qué material domina, de dónde viene la luz y qué elemento marca cada distancia. Dibujar primero las masas de luz y sombra, después seleccionar las aristas que necesitan definición. Evitar perfilar cada piedra, repetir motas por toda la superficie o compensar con enfoque global. Cada zona mantiene su geografía, historia y paleta. En una mina se puede tomar del Refugio la piedra en sombra y del Valle la separación entre planos, sin trasladar la campana ni los cerezos.

**Qué puede evolucionar.** Se pueden mejorar las uniones, el dibujo, la profundidad y la respuesta ambiental dentro del encargo. Los cortes de un puente, los patrones en espejo, las sombras flotantes y los fundidos visibles son defectos que corregir. Una prueba nueva solo sustituye al referente cuando el equipo la aprueba. Registrar entonces qué criterio cambia, la fecha y las vistas que lo demuestran.

## Movimiento y clima en cada entrega

En toda creación o revisión de fondos, incluso si se pide solo mejorar una vista, incluir de oficio la animación ambiental, el clima y la hora del día. Aplicar [Movimiento por piezas](NORMAS_MUNDO.md#movimiento-por-piezas) desde la composición inicial.

1. Mirar las dos zonas vecinas a la misma hora. Identificar qué se ve a través de cada hueco y qué elementos comparten luz, viento y distancia.
2. Separar el paisaje fijo de las piezas móviles. Registrar soporte, pivote, retardo y material de cada pieza. Conservar las coordenadas de textura del arte. Evitar cualquier deformación del fondo para fingir viento.
3. Compartir el reloj y el viento del escenario. Comprobar la respuesta por material a intensidad cero, parcial, máxima y de vuelta a cero. La luz de los claros debe acompañar el amanecer, el ocaso y la noche.
4. Revisar una ráfaga completa con cámara quieta y repetir en marcha en ambos sentidos. Comprobar pausa, anclajes y oclusión. Entregar una toma en movimiento y anotar qué condiciones se verificaron y cuáles quedan pendientes.

## Galería de referencia

Abrir los originales a tamaño nativo antes de dibujar. Para generar una pieza, adjuntar la vista de conjunto del referente más próximo, el detalle pertinente del otro y una captura del destino. Consultar también las referencias activas del estudio. Mantener el material de consulta fuera de la exportación.

### Refugio · capilla, luz y piedra

![Refugio, capilla y losas](art/mundo/refugio_ceniza/Capilla.png)

[Abrir la capilla](art/mundo/refugio_ceniza/Capilla.png). Es la base de las paredes y del pavimento. La [escena jugable](scenes/EchoesOfDawn.tscn) añade la campana, las velas, las estatuas y el bosque. Consultar [las capas de la capilla](scripts/chapel_layers.gd) y [su montaje en Stage](scripts/stage.gd). Conservar libres los huecos de los arcos y respetar los recortes de las naves laterales. El suelo empieza en la fila 728 de esta textura de 1672 × 941.

**Encuadres de control.** En el centro, comparar campana, pilar iluminado y suelo. Al caminar hacia el este, detenerse frente a la hornacina de las velas y después en el último pilar. Volver sobre los mismos pasos. Las ramas del bosque se ven a través de los vanos. El muro opaco debe tapar los cerezos exteriores incluso cuando giren las ramas. Si aparecen raíces suspendidas o flores delante de las velas, revisar la oclusión y el paralaje antes de retocar el dibujo.

### Valle de las Campanas · composición y profundidad

![Valle de las Campanas, del Acueducto al Puente del Alba](art/mundo/ValleContinuo.png)

[Abrir la panorámica](art/mundo/ValleContinuo.png). Seguir con la vista las copas, los arcos, el claro, el cauce y el campanario. Observar los huecos luminosos entre troncos y cómo cambia la densidad de detalle. La imagen fuente se completa en Godot con el tratamiento del acueducto, el suelo jugable, los objetos, la hora y el clima. **La comparación final se hace en la escena.**

### Suelo y encuentro con el bosque

![Calzada del valle](art/mundo/ValleCalzada.png)

[Abrir la calzada](art/mundo/ValleCalzada.png). Estudiar el tamaño de las piedras respecto al pie, la variación de luz en la tierra, el borde irregular del musgo y la caída a sombra del primer plano.

### Elementos y umbrales

| Original | Qué comparar en el juego |
|---|---|
| [Arboleda](art/mundo/ValleArboleda.png) | Masa de hojas, luz rota, corteza, raíces y escala de los faroles |
| [Pórtico](art/mundo/ValleTorii.png) | Madera desgastada, peso del dintel, cuerda, papeles y dos apoyos |
| [Indicador](art/mundo/ValleIndicador.png) | Lectura a distancia, farol sujeto al brazo y piedras al pie |
| [Umbral de la mina](art/mundo/ValleUmbral.png) | Cómo la roca enmarca la salida y prepara el cambio de luz |

Las vistas de [Acueducto](art/mundo/ValleAcueducto.png), [Prado](art/mundo/VallePrado.png) y [Puente](art/mundo/VallePuente.png) sirven para estudiar detalles. El recorrido principal usa la panorámica cuando está disponible. [PromptsPaisajes.md](PromptsPaisajes.md) documenta trabajos anteriores. Consultar el recurso activo antes de reutilizar una instrucción antigua.

## Antes de tocar una zona

1. Identificar área, nombre, puntos de interés, recorrido real y conexiones en [el atlas](MUNDO.md) y el código. Distinguir el fondo jugable del mapa de navegación. Los números de ID no indican el orden de viaje.
2. Abrir la [escena principal](scenes/EchoesOfDawn.tscn), localizar el archivo que efectivamente se dibuja y comprobar sus recortes, escala, pivote, material y capas. Revisar si se comparte con otras áreas.
3. Capturar la entrada, el centro y la salida con la misma hora, clima y posición de cámara que se usarán después. Conservar una vista con HUD y personaje. Identificar lo aprobado y el cambio concreto solicitado.
4. Completar la ficha al final de esta guía. Si falta una referencia, buscar el mismo material o situación en Godot y dejar constancia de lo que falta. Mantener intactos los elementos ajenos al encargo.

## Dirección de arte

| Aspecto | Criterio de aceptación |
|---|---|
| Dibujo | Silueta precisa, línea fina continua donde define forma, planos de sombra en dos o tres valores, pincelada agrupada y brillos selectivos. Evitar el contorno negro uniforme de pegatina. |
| Color | Sombras frías, tierras y ocres, granates y dorados envejecidos. Reservar los picos de saturación para magia, peligro e interacción. Tomar muestras de luz, medio tono y sombra de la zona a la misma hora. |
| Profundidad | Comprimir contraste y detalle en la distancia. Reservar los bordes más legibles para la acción. Al entrecerrar los ojos deben distinguirse fondo, camino y personaje. |
| Vegetación | Agrupar las copas en masas con huecos de cielo. Dibujar ramas que sostengan el follaje, raíces que entren en el terreno y musgo ligado a sombra y humedad. Evitar árboles de cartón y clones simétricos. |
| Arquitectura | Mantener escala de sillares, perspectiva, espesor, desgaste y dirección de luz. Toda carga necesita apoyo. Toda ruina debe mostrar dónde cedió y qué queda en pie. |
| Combate | Comprobar cara, mano, punta del arma, anticipación enemiga y contacto con el piso a 720p. Despejar de destellos y siluetas confusas la franja del duelo. |

## Construir un recorrido continuo

**Dibujar primero el trayecto completo.** Marcar en una tira horizontal los hitos, alturas, entradas, salidas, cauces y puntos de fuga. Elegir un motivo que atraviese cada unión. Componer fondos panorámicos recorribles. Si se necesitan varias piezas, diseñar sus bordes juntos y mantener una escala común en el solape.

| Tramo de referencia | Continuidad que debe poder seguirse en ambos sentidos |
|---|---|
| Refugio ↔ Valle | La última fábrica de piedra enmarca la apertura al bosque. El camino conserva el apoyo al cambiar de pavimento y la luz exterior se anticipa desde el arco. |
| Acueducto ↔ Prado del vigía | Seguir la coronación y el ritmo de pilares detrás del cedro. Los arcos reaparecen con perspectiva hasta apoyarse en el terreno. Si existe una rotura intencionada, mostrar fractura y restos. |
| Prado ↔ Puente del alba | El claro deja ver la ribera. Los dos extremos del puente llegan a tierra, los pilares entran en el agua y el cauce continúa bajo el tablero. |
| Valle ↔ Mina del bronce | Introducir afloramientos y sombra antes de la boca. La roca conserva volumen al volver hacia la luz. Comprobar dónde cesan el cielo y la precipitación. |

En cada frontera, detener la cámara antes, encima y después. Seguir una línea concreta, por ejemplo el borde del camino o una barandilla. Si desaparece, debe existir una oclusión o un final visible. Evitar transparentar dos paisajes completos, duplicar estructuras, esconder una junta con niebla o confiar en que un árbol la tape desde un único punto.

### Cámara y paralaje

- Ordenar de lejos a cerca cielo, horizonte, masas intermedias, objetos apoyados, plano jugable y primer término. El fondo lejano se desplaza menos que el terreno. Mantener juntos los componentes de una estructura rígida.
- Derivar el recorrido de la posición de cámara. Al regresar al mismo punto, los hitos recuperan su posición. Separar el movimiento del viento del desplazamiento de cámara.
- Comprobar marcha, esprint, giro, frenada, salto, pendiente y pausa. Vigilar bordes vacíos, temblores, deslizamiento de pies y saltos al cambiar de área. Conservar la cámara del combate y el HUD salvo encargo específico.

### Pisos, apoyos y objetos

- **Borde posterior.** Entrelazar el camino con hierbas, rocas, raíces y pequeñas oclusiones. Evitar una línea recta de transparencia o una banda de desenfoque.
- **Banda transitable.** Alinear el apoyo visual con la elevación real. Variar juntas, piedras y manchas de luz sin sugerir obstáculos inexistentes. Revisar varias repeticiones seguidas, especialmente el reflejo de texturas en los extremos.
- **Frente.** Resolver el espesor con tierra, piedra y vegetación en sombra. El viento afecta a las hojas sueltas. La tierra firme, los adoquines y las sombras de contacto permanecen estables.
- **Apoyos.** Situar la sombra en cada punto de carga. El pórtico deja libre el hueco central. Ajustar el valor de las bases al suelo local. Las llamas nacen de una mecha, brasero o combustible visible.
- **Estatuas y almas.** Comparar la grande de descanso y la pequeña de alma perdida. Conservar silueta, gesto, tamaño e interacción. Integrar la piedra con luz ambiente y clima, manteniendo legible la señal del alma. Revisar también el estado recogido o fragmentado.

## Hora, temperatura y mundo vivo

Aplicar [NORMAS_MUNDO.md](NORMAS_MUNDO.md). Compartir el reloj, la luz, la dirección del viento y la intensidad del escenario. Usar la temperatura y el clima que exponga el juego para la zona. Documentar cualquier estado que aún carezca de soporte. Evitar hornear una hora o un fenómeno pasajero en la textura base.

| Estado | Qué observar |
|---|---|
| Despejado, amanecer, mediodía, ocaso y noche | Luz coherente entre fondo, piso, madera y piedra. Los faroles conservan un núcleo sujeto y un halo contenido. La noche mantiene las siluetas. |
| Brisa y vendaval | Una ráfaga compartida con distinta respuesta por material. La punta de la rama llega después del tronco. Pétalos en el aire, sin bandas que barran el suelo. |
| Lluvia | Gotas y salpicaduras en superficies expuestas. Piedra húmeda y reflejo localizado. Verificar huecos, techos y paso al interior. |
| Nieve y hielo | Depósito en caras superiores y placas irregulares en aristas. Conservar tinta y color local. Comprobar la lectura nocturna y la vuelta a fuerza cero. |
| Brasas y galaxia | Revisar dirección, densidad y contraste respecto a ataques, objetos y HUD. Respetar el alcance ambiental de cada zona. |

Usar `stage.breeze()`, `atmosphere.flow`, la tabla de materiales de `WorldWeather` y `weather_strength`. Probar inicio, intensidad parcial, máximo y retirada. Las criptas y los espacios sumergidos siguen sus propias reglas de exposición.

## Dónde intervenir

| Responsabilidad | Archivos que revisar |
|---|---|
| Identidad, clima natural, anchura, relieve y rutas | [territories.gd](scripts/territories.gd), [realm.gd](scripts/realm.gd), [world_map.gd](scripts/world_map.gd) |
| Mapa de navegación y paso de vista | [realm_map.gd](scripts/realm_map.gd), [atlas_transition.gd](scripts/atlas_transition.gd) |
| Cámara, escena y luz | [game.gd](scripts/game.gd), [stage.gd](scripts/stage.gd), [world_sky.gd](scripts/world_sky.gd) |
| Panorámica, objetos, suelo y transiciones | [landscape.gd](scripts/landscape.gd), [bell_valley.gd](scripts/bell_valley.gd), [horizon_profiles.gd](scripts/horizon_profiles.gd) |
| Tinta, materiales y sombras | [tinta.gdshader](scripts/tinta.gdshader), [impact.gdshaderinc](scripts/impact.gdshaderinc) |
| Clima, movimiento y contacto | [world_weather.gd](scripts/world_weather.gd), [atmosphere.gd](scripts/atmosphere.gd), [world_motion.gd](scripts/world_motion.gd), [rain_contact.gd](scripts/rain_contact.gd) |

**Dependencia actual del valle.** La prolongación del acueducto en el shader usa el perfil 24, la panorámica de 4096 × 850 y coordenadas del cedro. Si se cambia el encuadre, el tamaño o el dibujo, revisar esa zona para evitar perder o duplicar arcos. Comprobar también las etiquetas UV, los perfiles de horizonte y el registro de superficies climáticas. Estas medidas pertenecen a esta pieza.

**Al crear un mapa**, comprobar IDs persistentes, orden físico, elevación, conexiones de ida y vuelta, accesos opcionales, sellos, descubrimiento y retorno tras cargar partida. Mantener nombres traducibles. Una mejora de fondo conserva rutas, colisiones, enemigos, guardados y posición de los marcadores.

## Verificación y entrega

- [ ] Guardar vídeo de la animación ambiental a cámara fija y en marcha. Verificar que la piedra y los troncos permanezcan estables y que el cambio de clima sea gradual.

- [ ] Comparar antes y después en los mismos encuadres con el Refugio y el Valle a la misma escala. Recorrer las dos fronteras en ambos sentidos y grabar el desplazamiento si cambia el paralaje.
- [ ] Revisar clima, hora, pausas, reinicio, partida nueva y partida existente de prueba. Verificar 720p, 1080p y 4K en 16:9, ventana y pantalla completa. Si cambia el mapa, comprobar teclado, ratón, mando, desconexión y reasignación.
- [ ] Medir tiempo de fotograma, memoria de texturas y cargas al cruzar el límite. Objetivo de 60 FPS, unos 16,7 ms por fotograma. Evitar cargas y asignaciones por cuadro. Registrar el hardware real y las plataformas pendientes.
- [ ] Ejecutar Godot tras los cambios, revisar consola y correr las pruebas aplicables. Ejemplo en PowerShell desde la raíz para arte, clima y rutas.

```powershell
& $env:GODOT --headless --path . --quit
foreach ($test in 'world_art','world_weather','day_weather','map_connections','map_surfaces','world_routing') {
    & $env:GODOT --path . --script "res://tests/$test.gd"
    if ($LASTEXITCODE -ne 0) { throw "Falló $test" }
}
```

Entregar capturas nativas o vídeo en la vista previa del estudio, archivos modificados, pruebas ejecutadas, diferencias y pendientes. Separar resultados comprobados de objetivos. Mantener las propuestas fuera de la galería aprobada hasta su validación.

## Ficha reutilizable por zona

Copiar este bloque en la documentación de la zona al iniciar una intervención. Actualizarlo al cerrar la revisión.

```markdown
### Nombre, ID y fecha
- Estado y última aprobación del equipo
- Encargo, límites y elementos que se conservan
- Qué se toma del Refugio y del Valle, qué rasgos son propios de la zona
- Entrada oeste, recorrido, salida este y rutas opcionales
- Hito que continúa a cada lado y dónde termina
- Capas, anclajes, escala, cámara y paralaje
- Piso, elevación y apoyos de objetos
- Materiales, viento, temperatura, hora y exposición
- Recursos activos, escena, scripts y dependencias compartidas
- Capturas comparables, posiciones y condiciones
- Pruebas, rendimiento, diferencias y pendientes
```
