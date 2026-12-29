# Echoes of Dawn · Guía de fondos, ambientación y mundo

## Criterio vigente para altas y modificaciones

**El Bosque de Poniente aprobado el 29 de diciembre de 2026 fija la calidad mínima de dibujo y nitidez para todo fondo nuevo o revisado.** Antes de dibujar, abrir en Godot Poniente, el Refugio y el Valle de las Campanas con la cámara normal y el personaje en el camino. Aplicar este criterio también al suelo, la vegetación, los objetos y las transiciones.

| Referencia | Qué comprobar en Godot |
|---|---|
| Bosque de Poniente | Dibujo nítido a escala de juego. Corteza, flores y ruinas legibles sin halos ni pixelación. |
| Refugio | Luz sobre piedra, peso de los objetos y oclusión de la vegetación detrás de los arcos. |
| Valle de las Campanas | Profundidad, continuidad del camino y movimiento de copas, hierba y agua. |

Conservar la identidad y la paleta de cada zona. Aplicar los criterios al material local. Una propuesta solo entra en la galería tras la aprobación del equipo.

## Antes de tocar una zona

1. Identificar área, nombre, puntos de interés, recorrido real y conexiones en [el atlas](MUNDO.md) y el código. Distinguir el fondo jugable del mapa de navegación. Los números de ID no indican el orden de viaje.
2. Abrir la [escena principal](scenes/EchoesOfDawn.tscn), localizar el archivo que efectivamente se dibuja y comprobar sus recortes, escala, pivote, material y capas. Revisar si se comparte con otras áreas.
3. Capturar la entrada, el centro y la salida con la misma hora, clima y posición de cámara que se usarán después. Conservar una vista con HUD y personaje. Identificar lo aprobado y el cambio concreto solicitado.
4. Comparar con las dos zonas vecinas a la misma hora. Preparar las piezas móviles según las [normas del mundo vivo](NORMAS_MUNDO.md#movimiento-por-piezas).

## Galería de referencia

Abrir los originales a tamaño nativo. Para generar arte, adjuntar PonienteFlor, una referencia del material que se va a trabajar y una captura del destino. Consultar también las referencias activas del estudio.

### Bosque de Poniente · calidad de dibujo a escala de juego

![Panorámica aprobada del Bosque de Poniente](art/mundo/PonienteFlor.png)

Abrir [PonienteFlor.png](art/mundo/PonienteFlor.png) al 100 % y revisar [su montaje en Godot](scripts/western_forest.gd).

- **Dibujo.** Seguir las líneas largas de la corteza hasta las bifurcaciones. En las copas cercanas se distinguen pétalos, ramitas y huecos de luz. En la distancia, la bruma agrupa los troncos sin convertirlos en bloques. Trasladar esa jerarquía al material de cada zona, conservando su paleta y arquitectura.
- **Resolución útil.** Medir la parte de la imagen que llega a pantalla. En Poniente se pasó de 499 a 638 filas útiles para cubrir 750 unidades de dibujo. La ampliación bajó de 1,50× a 1,18×. Si se ven píxeles, halos o manchas en las formas principales, revisar primero el original y el recorte. Si falta detalle, redibujar la fuente antes de aumentar el enfoque.
- **Profundidad.** Comparar la abadía en x = −76, el campanario en −53, el claro en −29 y la entrada del Refugio en −20. Seguir el fondo, la arboleda lejana, los árboles intermedios y las ramas próximas al caminar. Mantener libres los hitos y la silueta del personaje. Revisar la unión de raíces, hierba y camino.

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
| Poniente ↔ Refugio | Seguir el borde de la hierba hasta las losas. La jamba oculta las ramas exteriores al entrar y las descubre al salir. |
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

## Movimiento, hora y clima

Aplicar las [normas del mundo vivo](NORMAS_MUNDO.md) en cada revisión. Compartir la luz, la hora y el viento del escenario. Comprobar la transición de calma a intensidad parcial, máxima y vuelta a calma. Revisar amanecer, mediodía, ocaso y noche.

## Dónde intervenir

| Responsabilidad | Archivos que revisar |
|---|---|
| Identidad, clima natural, anchura, relieve y rutas | [territories.gd](scripts/territories.gd), [realm.gd](scripts/realm.gd), [world_map.gd](scripts/world_map.gd) |
| Cámara, escena y luz | [game.gd](scripts/game.gd), [stage.gd](scripts/stage.gd), [world_sky.gd](scripts/world_sky.gd) |
| Panorámica, objetos, suelo y transiciones | [landscape.gd](scripts/landscape.gd), [bell_valley.gd](scripts/bell_valley.gd), [horizon_profiles.gd](scripts/horizon_profiles.gd) |
| Vegetación y suelo | [Ramas](scripts/valley_branches.gd), [hierba](scripts/valley_grass.gd), [umbral](scripts/refuge_passage.gd) |
| Tinta, materiales y sombras | [tinta.gdshader](scripts/tinta.gdshader), [impact.gdshaderinc](scripts/impact.gdshaderinc) |
| Clima, movimiento y contacto | [world_weather.gd](scripts/world_weather.gd), [atmosphere.gd](scripts/atmosphere.gd), [world_motion.gd](scripts/world_motion.gd), [rain_contact.gd](scripts/rain_contact.gd) |

**Dependencia actual del valle.** La prolongación del acueducto en el shader usa el perfil 24, la panorámica de 4096 × 850 y coordenadas del cedro. Si se cambia el encuadre, el tamaño o el dibujo, revisar esa zona para evitar perder o duplicar arcos. Comprobar también las etiquetas UV, los perfiles de horizonte y el registro de superficies climáticas. Estas medidas pertenecen a esta pieza.

Conservar rutas, colisiones, enemigos, guardados y marcadores en los encargos visuales. Consultar [el atlas](MUNDO.md) para cambios de recorrido.

## Verificación y entrega

- [ ] Guardar vídeo de la animación ambiental a cámara fija y en marcha. Verificar que la piedra y los troncos permanezcan estables y que el cambio de clima sea gradual.
- [ ] Comparar antes y después con Poniente, el Refugio y el Valle a la misma escala. Revisar capturas nativas al 100 % en entrada, centro y salida. Rechazar pixelación visible, halos y bordes que parpadeen en marcha. Recorrer las dos fronteras en ambos sentidos y grabar el desplazamiento si cambia el paralaje.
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
- Cómo se alcanza el detalle de Poniente, qué se toma del Refugio y del Valle y qué rasgos son propios de la zona
- Entrada oeste, recorrido, salida este y rutas opcionales
- Hito que continúa a cada lado y dónde termina
- Capas, anclajes, escala, cámara y paralaje
- Piso, elevación y apoyos de objetos
- Materiales, viento, temperatura, hora y exposición
- Recursos activos, escena, scripts y dependencias compartidas
- Capturas comparables, posiciones y condiciones
- Pruebas, rendimiento, diferencias y pendientes
```
