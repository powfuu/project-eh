# Echoes of Dawn · Guía de enemigos

## Estilo vigente

**Anime de fantasía oscura para todos los rangos.** Esta dirección se aplica a los próximos enemigos y a las revisiones autorizadas. Mantener la anatomía, paleta, escala y equipo aprobados de cada personaje. Usar la galería para estudiar silueta y postura. Para el acabado final manda el recurso vigente visto en Godot, en sala y en el libro.

| Qué estudiar | Referencia | Qué comprobar |
|---|---|---|
| Conjunto del enemigo | [Fosero de la peste, ID 30](docs/enemigos/Fosero30.md) · aprobado por el equipo | Seguir una secuencia completa desde la marcha hasta la vuelta a guardia. Comprobar cómo la silueta, los apoyos, el arma y la magia permiten anticipar la acción y decidir cuándo esquivar. |
| Línea y materiales | [Ballestero de guardia](docs/enemigos/Ballestero32.md), ID 32 | Hueso marfil, hierro mate y paño distinguibles sin un perímetro negro grueso. Los dedos se separan de la madera y la cuerda sigue visible. |
| Apoyo e impulso | [Viuda del velo](docs/enemigos/Viuda6.md), ID 6 | El pie sostiene la carga, la cadera inicia el avance y el torso lo transmite. La cabeza acompaña con un retraso pequeño y amortigua al frenar. La mirada conserva el objetivo. |
| Giro y masa | Ratero, Homúnculo, Roedor y Patriarca | Cambiar de apoyo y orientar el cuerpo sin comprimir el ancho. Las placas conservan su forma. Tela, pelo, cola y cadenas siguen a su anclaje con inercia propia. |

### Trazo y volumen

- Dibujar el borde con el tono oscuro de la superficie contigua. Usar línea fina de grosor variable. Aligerarla donde incide la luz y reforzarla solo donde dos piezas se solapan. Reservar el negro profundo para huecos, cuencas y sombras de contacto. Evitar la silueta de pegatina y las líneas negras entre cada diente, dedo o placa.
- Construir el volumen con dos o tres planos de sombra y brillos breves en aristas. Conservar la nitidez de la mirada, los nudillos, el filo y el foco mágico. Revisar sobre fondo claro y oscuro a 720p. Si se pierde una pieza, ajustar su valor local antes de engrosar todo el perfil.
- En F, C, la Viuda y el Patriarca, comprobar la tinta local de `scripts/tinta.gdshader` sobre el montaje real. El [Ballestero oliva](art/conceptos/Ballestero32_oliva.res) ya lleva el acabado en la textura. Evitar aplicar la corrección dos veces. El oliva pertenece a su uniforme y cada familia conserva sus colores.

### Del reposo al ataque

1. Probar avance, retirada, parada y dos cruces seguidos. El pie de apoyo se mantiene en el suelo. La cabeza busca al jugador, el torso gira y el equipo llega después. Revisar de frente y de perfil que las uniones queden cubiertas y el arma permanezca rígida.
2. Dar a cada acción una preparación reconocible. Variar la altura, el reparto del peso y la trayectoria según el efecto buscado. En la finta se ofrece el arma antes de recogerla. En un ataque bajo se flexionan las piernas. Adaptar la cadena corporal a la especie.
3. En ataques a distancia distinguir seguimiento, fijación, emisión y recuperación. Mirar hacia el destino al soltar. Un cruce tardío permite esquivar y el proyectil conserva el rumbo. La magia de la Viuda nace al tañer la campana. El Ballestero prioriza el virote, vuelve a tensar la cuerda y se defiende físicamente de cerca. Cada rival mantiene su repertorio.
4. Comprobar el contacto y el fallo a velocidad real y fotograma a fotograma. Aplicar 60/10/30 al gesto y medir por separado vuelo, persistencia y recarga. Verificar que la misma pose explica el ataque sin efectos. Al añadirlos, mantener visibles el arma y la ventana de esquiva.

## Impulso y coherencia de cada ataque

> **SIEMPRE, para todo rango y toda revisión.** Antes de animar, enumerar el repertorio real, incluidas las variantes de magia, las fintas y las fases de jefe. Para cada acción explicar qué inicia el movimiento, qué parte transmite la fuerza, qué llega al blanco y qué absorbe la frenada. Aplicar después el ritmo 60/10/30.

1. **Identidad y apoyo.** Abrir la ilustración y el montaje. Marcar pie de apoyo, centro de masa, articulaciones útiles y límites de la armadura. En cuadrúpedos revisar el empuje del tren posterior, en vuelo la batida y la compensación del pecho. La carrera acerca al atacante. El golpe necesita además su propio impulso.
2. **Arma y trayectoria.** Seguir el extremo que hace daño, desde la carga hasta que se detiene. Una punta permite una estocada con paso, alineación y recogida. Una maza o campana requiere un arco impulsado desde arriba, abajo o el costado. La mano guía y la masa llega después. Una cadena se tensa antes de arrastrar el foco. Comprobar que la dirección de la estela coincide con ese recorrido, también cuando se reutiliza una acción interna.
3. **Magia.** Identificar la fuente y el gesto que la alimenta. Mostrar concentración, fijación del blanco, descarga y reacción física. Un proyectil debe salir del foco sin saltar de posición. Una zona debe tener un vínculo visible con el conjurador, aviso antes del daño y salida segura. Medir aparte el tiempo de vuelo o persistencia. Registrar qué ocurre al interrumpir, girar o matar al lanzador.
4. **Criterio de aceptación.** Revisar guardia, carga sostenida, aceleración, primer y último contacto, inercia y vuelta a guardia. Comparar a izquierda y derecha, a velocidad normal y por fotogramas. Sin efectos debe leerse qué va a golpear y desde dónde. Con efectos, probar acierto, fallo, interrupción y esquiva al borde. Rechazar armas empujadas como lanzas sin punta, muñecas que generan solas el golpe, apoyos que patinan y magia que aparece sin preparación. Registrar los resultados por acción en la ficha.

## Ritmo de combate obligatorio

> **SIEMPRE. En cada alta y cada modificación de un enemigo, de cualquier rango, aplicar y verificar la técnica 60/10/30.** Incluirla en su ficha y comprobar el gesto en Godot antes de cerrar. La aprobación de una ilustración no valida el combate.

| Fase | Objetivo | Lectura en pantalla |
|---|---|---|
| Anticipación | 50–60 %, normalmente 350–500 ms | Cargar el apoyo, bajar el centro de gravedad y sostener la pose extrema. El jugador debe poder leer la dirección. |
| Golpe | 10–15 %, normalmente 30–60 ms | Acelerar el extremo del arma. Mostrar una estela breve y activar el daño físico solo en el contacto. |
| Recuperación | 30–35 %, normalmente 200–300 ms | Completar el arco por el espacio libre, frenar y recobrar el equilibrio. La tela, cola o cadena termina el gesto dos o tres fotogramas después. |

Usar tiempos de simulación. A 60 Hz cada paso dura 16,67 ms. Los porcentajes orientan el ritmo. Priorizar la ventana de daño, la legibilidad y el recorrido real. Separar amagos, vuelo, impactos sucesivos, lanzamiento, viaje y persistencia de la magia. Documentar las diferencias por ataque.

- **Cadena corporal.** Impulsar desde pie o ala, adelantar pelvis y torso, seguir con hombro y terminar con mano, filo o mandíbula. Respetar la anatomía, los apoyos y el dibujo existente.
- **Estela independiente.** Seguir la punta durante el barrido con un arco, una prolongación de la estocada o varias trazas de garra. El efecto visual nunca amplía el área de daño.
- **Impacto confirmado.** Pausar atacante y víctima 40–50 ms en golpes ligeros y 70–100 ms en remates pesados. Mantener ambiente, audio e interfaz en marcha. Aplicar destello blanco o rojo de 1–2 fotogramas a la víctima, cámara direccional de 2–4 píxeles con caída en tiempo real y retroceso amortiguado con colisiones. Integrar una sola vez el avance físico. Una esquiva o fallo no activa la respuesta de daño.
- **Prueba obligatoria.** Revisar ambos sentidos a velocidad real y cuadro a cuadro. Ensayar a 30, 60 y 120 Hz, con acierto, fallo, cruce, defensa e interrupción. Ejecutar `tests/rival_impact.gd` y `tests/rival_contact.gd`. Ampliar la cobertura al introducir técnicas o familias. Consultar el [registro técnico](REFERENCIA_ENEMIGOS_DETALLE.md#ritmo-y-contacto-en-f-y-c).

## Distancia y contacto visible

**Regla permanente para el jugador, todos los rangos y jefes.** Acercarse hasta que los cuerpos se detengan y esperar sin atacar. Debe distinguirse cuándo es seguro estar ahí y cuándo llega el golpe. Si el mango cruza el torso y la cabeza del arma aparece al otro lado mientras el blanco sigue quieto e ileso, la secuencia falla aunque los tiempos sean correctos.

1. **Guardia y aproximación.** Distinguir la separación mínima entre cuerpos, la distancia a la que frena el atacante y el alcance de cada golpe. Si falta espacio, ajustar el paso y recoger el arma con el apoyo, el torso y los codos. Conservar la longitud, los agarres y el diseño. Evitar empujar al jugador, agrandar la colisión o añadir daño pasivo para disimular un cruce.
2. **Preparación y golpe.** Seguir todo el contorno peligroso, incluidas las púas, el filo o las garras. Comprobar el arma completa durante la carga. El daño solo corresponde a la ventana activa y al recorrido visible. La estela sigue ese recorrido y la chispa de impacto nace donde conecta. Un fallo no produce respuesta de daño.
3. **Esquiva y recogida.** Respetar la dirección comprometida. Al cruzar a la espalda, el arma no debe perseguir al jugador ni volver a golpear al girar. Conservar los huecos seguros, la réplica con armas cortas y la salida de la esquiva. Distinguir en la ficha un cruce intencional durante la evasión de una penetración en guardia.

Aplicar la [prueba de proximidad en Godot](REFERENCIA_ENEMIGOS_DETALLE.md#prueba-de-proximidad-en-godot) junto con el ritmo 60/10/30. Si la corrección requiere cambiar un diseño o una animación fuera del encargo, documentar el fallo y pedir autorización.

## Criterio vigente para altas y modificaciones

**Una criatura por vez.** El listón para todo el bestiario lo marcan **el rango F completo, los jefes X, el Homúnculo y el Lobo del Alba de rango C**. El rango determina la amenaza. Todos reciben el mismo cuidado en dibujo, articulación y respuesta al jugador.

1. **Delimitar el encargo.** Confirmar nombre, ID y rango con `Game.rank_for(id)`. Abrir las referencias activas y observar al rival actual en sala y libro. Si se pide movimiento, conservar dibujo, proporciones y paleta. Para un alta o rediseño, presentar el arte junto a la protagonista a escala de juego y esperar aprobación antes de animar o cambiar el combate.
2. **Elegir modelos por función.** Comparar la silueta con un F, estudiar el movimiento del referente de anatomía más próxima y revisar en X cómo se anuncia el peligro. Anotar qué se toma de cada uno. Conservar la identidad, el peso y el repertorio propios del enemigo.
3. **Probar la secuencia completa.** Pasar de guardia a marcha, invertir el sentido, atacar, fallar y recuperar. Repetir con impacto, interrupción y cruce del jugador. Revisar la [dirección por partes del cuerpo](REFERENCIA_ENEMIGOS_DETALLE.md#revisión-por-partes-del-cuerpo) incluso si solo cambia una articulación.

> Al retomar, leer esta guía y la ficha del enemigo. Identificar la última versión aprobada y el cambio pendiente antes de tocar archivos.

## Galería de referencia

Expresar amenaza mediante la postura, la mirada y el peso del equipo. Evitar sonrisas permanentes, ojos redondos luminosos y extremidades sobredimensionadas ajenas a la especie. Aplicar el [trazo vigente](#trazo-y-volumen) aunque una captura anterior tenga bordes más oscuros.

Antes de aprobar un diseño, comprobar la [lectura a escala de juego](REFERENCIA_ENEMIGOS_DETALLE.md#lectura-a-escala-de-juego) junto a la protagonista y al referente más próximo.

**Abrir antes de crear o retocar un enemigo.** Las nueve capturas proceden de la misma escena de Godot, con la misma escala y el mismo recorte. Leer cada fila de izquierda a derecha.

![Comparación en el patio de los seis F, los dos referentes C y el jefe X](docs/enemigos/Referentes_F_C_X.png)

| Fila | Izquierda | Centro | Derecha |
|---|---|---|---|
| F | Ratero · 0 | Roedor · 1 | Vigía · 2 |
| F | Soldado · 24 | Porteador · 25 | Lancero · 26 |
| C y X | Homúnculo · 3 | Lobo del Alba · 4 | Patriarca del Alba · 55 |

### Qué abrir según el encargo

| Material local | Qué comparar antes y después |
|---|---|
| [Giros del Ratero y del Homúnculo · MP4 a 60 fps](docs/enemigos/Giros-00-03-200ms.mp4) | Seguir mirada, pie de apoyo y arma o garras al pasar por el frontal. A 200 ms, el cambio de perfil ocupa 12 fotogramas a 60 fps. Es el ritmo de estos dos rivales. |
| [Marcha y mazazo · WebP animado](docs/enemigos/Porteador25_osario_marcha.webp) · [Paso a paso](docs/enemigos/Porteador25_osario_paso.png) | Seguir primero la planta del pie contra la losa. Repetir mirando solo nuca, codo libre y campanas. Distinguir impulso, retraso y asentamiento. |
| [Cinco golpes del Porteador](docs/enemigos/Porteador25_osario_golpes.png) · [Agarre y tiempos](docs/enemigos/Porteador25_trazo.md) | Tapar mentalmente el arma. Identificar el ataque por cadera y hombros. Volver a mirar el mango y comprobar qué parte puede hacer daño. |
| [Lancero V3 junto a la tropa](docs/enemigos/Lancero26_v3_escala.png) · [Selector a 720p](docs/enemigos/Porteador25_osario_rueda.png) | Comparar grosor de línea, separación de materiales, rostro y silueta pequeña. Mantener el color propio de cada especie. |

Los vídeos y desgloses conservan la versión en que se capturaron. Para medir tiempos actuales, comprobar la escena y [los parámetros del combate](scripts/rival_tactics.gd). Si el visor muestra una imagen fija, abrir el archivo animado en un reproductor.

**Prueba en vivo para C y X.** En práctica, provocar una retirada y un nuevo avance del Homúnculo, un salto del Lobo y una secuencia física y otra mágica del Patriarca. Para magia, seguir el foco antes del lanzamiento, el borde del peligro al activarse y el primer instante seguro. Conservar una captura de cada fase para la comparación. La imagen de perfil solo acredita el aspecto.

**Orden de decisión.** Respetar el encargo y las referencias activas del rival. Usar esta galería para resolver dudas de ejecución. Los estudios descartados y las propuestas pendientes quedan fuera de la selección. Actualizar la galería al aprobar una nueva versión, conservando el historial y anotando el ID, la acción y las condiciones de captura.

## Qué estudiar en el juego

| Enemigo | Observar y adaptar a su anatomía |
|---|---|
| [Ratero de la Cripta · 0](scripts/ratero_skin.gd) | La oreja detecta, la mirada confirma y la mano recoge la daga. El codo regula el alcance de sus brazos largos. |
| [Roedor del Osario · 1](scripts/roedor_skin.gd) | Referencia de giro. Las patas sostienen el vientre, la cola arrastra y los incisivos cierran sobre la presa. |
| [Vigía sin carne · 2, F](scripts/guard_skin.gd) | Cede una rodilla, cae la muñeca, se abre la mandíbula y recupera el apoyo. La tela gastada sigue al hueso. |
| [Homúnculo · 3](scripts/homunculus_skin.gd) | Nuca estable, garras bajas al retroceder, impulso del salto, ojo y gema que anuncian el peligro. |
| [Lobo del Alba · 4](scripts/wolf_skin.gd) | Trote diagonal, galope y salto largo. Los cuartos traseros impulsan, las patas delanteras amortiguan y la mandíbula cierra en el contacto. |
| [Centinela del juramento · 54, S](scripts/guard_skin.gd) | Desplaza el peso bajo la armadura, reajusta la espada, desvía y replica. Su rango se reconoce por el control y las decisiones. |
| [Patriarca del Alba · 55, X](scripts/wolf_skin.gd) | Primer jefe. Ojo dorado, cicatrices y hacha entre los colmillos. El pañuelo rojo sigue al mango con retraso. El salto se impulsa con la nuca. Desviar el hacha. El rubí encendido anuncia magia imposible de desviar. Saltar el frente de fuego que nace del hachazo y las ondas, salir del eclipse, buscar huecos en la lluvia o atravesar las medias lunas con una esquiva. |

### Comparación de referencia

| Grupo | Qué comprobar a velocidad de juego |
|---|---|
| F · Ratero, Roedor, Vigía, Soldado, Porteador y Lancero | Distinguir los seis por postura y equipo a 720p. Comparar mano libre del Ratero, apoyos del Roedor y [cabeza, codo y peso de la campana del Porteador](scripts/porter_pose.gd). Contrastar el agarre corto del Soldado con la palanca larga del Lancero. |
| C · Homúnculo | Seguir mirada, nuca, hombros y garras al cambiar de objetivo. La carga permite distinguir qué ataque viene antes de que salga. |
| C · Lobo del Alba | Seguir la transferencia de peso entre las cuatro patas, desde el primer impulso hasta la frenada. Comprobar el enlace entre trote, galope, salto y giro. |
| X · Patriarca del Alba | Estudiar cómo se distinguen cuerpo, arma y hechizo al cambiar de fase. El jugador debe ver el origen, el área peligrosa y la salida incluso con efectos superpuestos. Reservar la escala y las mecánicas de jefe para su encuentro. |

### Perfiles de la cripta y rangos B, A y A+

El [estudio de color del Porteador, el Homúnculo y el Prior](docs/enemigos/Porteador25_trazo.md) complementa las referencias vigentes. Separar los materiales con dos o tres planos de luz y mantener los negros bajo capuchas y placas. Usar matices apagados y reservar los acentos para rasgos o avisos que deban leerse a distancia. Algunos enemigos pueden conservar una gama casi monocroma.

Comparar [los 26 perfiles](docs/enemigos/Corte_Perfiles.png), [la marcha](docs/enemigos/Corte_Marcha.png) y [las fases de combate](docs/enemigos/Corte_Combate.png). Las láminas muestran las mallas de Godot a escala de inspección. En el patio, comprobar el tamaño real frente a la protagonista y el contraste bajo la luz de la sala.

- El Murciélago de sangre empuja con el brazo del ala y deja que la membrana termine la batida. El ala del fondo pasa detrás de la oreja. La cola del Salteador parte de la pelvis y queda libre cuando se cruzan los pies.
- La Hiladora y el Fosero mantienen ambas manos en un mango rígido. Al girar la herramienta, resolver cada codo desde el hombro hasta el borde de la manga. El Ballestero encara la culata, suelta la cuerda y vuelve a tensarla al bajar el arma. Medir el origen del virote sobre el carril.
- El Escribano de espinas conserva el ID 34 y la ficha 35. El Devorador de escarcha baja la cabeza entre los hombros al cargar. El Necrófago ataca con la única garra sana y el brazo fracturado sigue el giro por inercia. El Ciervo del hambre y el Prior del musgo conservan sus ilustraciones originales.
- Consultar [anclajes y recortes](scripts/procession_atlas.gd) y [articulaciones](scripts/procession_skin.gd). Si cambia un filo, medir la clave 23, revisar `EDGE_REACH` en [rival_tactics.gd](scripts/rival_tactics.gd) y ejecutar [la prueba de poses, contactos y disparo](tests/procession.gd).

## Arte y montaje

**Referencia aprobada para la tropa esquelética** · [Lancero de ronda 26 V3](art/conceptos/Lancero26_v3.png) y [comparativa con los guardias](docs/enemigos/Lancero26_v3_escala.png). Abrir también el Vigía y el Centinela antes de dibujar. Conservar hueso marfil apagado, cuencas profundas con una brasa mínima, mandíbula adulta, hierro oscuro y telas desaturadas. Resolver el volumen con dos o tres planos de sombra recortada. Reservar el latón para detalles pequeños. Descartar ojos redondos luminosos, ribetes amarillos extensos, acero azul brillante y textura pictórica. Las versiones V1 y V2 del Lancero quedan descartadas como referencias.

- **Cel shading anime obligatorio.** Fantasía oscura, seria y legible. Silueta propia, anatomía de la especie y desgaste funcional. Usar BETA MFU y, de EVA, únicamente `eva full body (2).png` como referencias de acabado.
- Bases planas, sombras recortadas que describan volumen y reflejos selectivos según el material. Dejar visibles ojos, boca y arma. Evitar brillos blancos extensos y sombras que borren la expresión. La paleta puede cambiar al rediseñar. Fijar HEX solo por petición expresa.
- Separar piezas por articulación. Cubrir las uniones también en las poses extremas. Mantener longitudes, volumen, agarre y sombra. Revisar la textura, el tinte y la luz en sala y libro.

## Movimiento con intención

**Referencia aprobada para todo el bestiario · [Necrófago errante, B, ID 31](docs/enemigos/Necrofago31.md).** Observa en Godot el paso de marcha a guardia y dos ataques consecutivos. Los pies deben sostener el cambio de peso sin un paso extra entre acciones. En sus seis arañazos, compara la carga alta y recogida de la clave 13 con la extensión de la 23. En la onda y el temblor, comprueba qué apoyo y gesto producen la descarga. Aplica la misma claridad de intención a cada rival según su anatomía y su arma. Las claves y los alcances concretos pertenecen al Necrófago.

1. **Reposo y alerta.** Definir dónde pesa el cuerpo y qué vigila. Combinar un ciclo visible con un gesto ocasional propio. Desfasar pelvis, pecho, mirada, boca, dedos y orejas. Evitar que todo oscile al mismo ritmo. Un esqueleto reajusta su apoyo.
2. **Marcha y salto.** Plantar cada pie hasta el despegue. Coordinar zancada y velocidad, incluidas frenada y retirada. Flexionar antes de saltar, impulsar con piernas y brazos, recoger en vuelo y absorber el aterrizaje. Unir cada pata con vértices compartidos y fundir la nuca con el pecho. En una embestida, contar una sola vez la distancia recorrida.
3. **Giro animado obligatorio en ambos sentidos.** Cargar un pie, orientar la mirada, cruzar el eje y salir con el otro apoyo. Conservar silueta, color, altura de la mirada y agarre incluso si la presa vuelve a cruzar. Durante un ataque, mantener el lado hasta terminar el contacto. Girar en la recuperación y completar el apoyo antes del siguiente golpe o parada.
4. **Movimiento secundario.** Anclar bufanda, faldones, pelo, orejas y cola. La raíz sigue el cuerpo, la punta llega después y se asienta según su peso. Probar carrera, frenada, giro, ataque, impacto y caída. Conservar la inercia al cambiar de estado.
5. **Enlaces.** Partir de la pose alcanzada. Revisar reposo → ataque → reposo, ataque → ataque, interrupción y muerte. Evitar saltos de postura, estiramientos y cambios instantáneos de perfil.

### Giros aprobados · [Vídeo a 60 FPS](docs/enemigos/Giros-00-03-200ms.mp4)

- **Ratero y Homúnculo · 200 ms de perfil a perfil**, también en carrera. Usar sus vistas de cuerpo entero sin fundidos. El Ratero mantiene la guardia baja y abierta. El Homúnculo recoge las garras durante el giro y sale en guardia, sin repetir el zarpazo. Ver [montaje y pruebas](REFERENCIA_ENEMIGOS_DETALLE.md#giros-aprobados-del-ratero-y-el-homúnculo).
- Adaptar el ritmo a cada especie. Ambos lobos tardan 330 ms en reposo, el Roedor 380, el Centinela 480 y el Vigía 540. En los esqueletos conservar las piezas originales del cráneo.

## Ataques, decisiones y efectos

- **Magia anime en cel shading.** Mantener el color de `RivalArt.MARK[id]` desde la carga hasta el impacto. En [ember_forge.gd](scripts/ember_forge.gd), `Magia_Alma` y `Magia_Hielo` aportan la silueta y `spell_cel` separa sombra, cuerpo, luz y núcleo. El Homúnculo usa rojo rubí `#FF303F` y cierra sus descargas como colmillos. Reservar líneas y luces para acentos. Comprobar el contacto, el aviso y las salidas en ambos sentidos. Compartir [magic_items.gd](scripts/magic_items.gd) entre equipo, combate e inventario.
- **Magia exclusiva de jefes X.** Diseñar para cada jefe una familia de hechizos con siluetas, anticipaciones, trayectorias y zonas seguras propias. Reservar `Magia_Eclipse`, `Magia_Hierro`, el fuego y el surco del hacha para [el Patriarca](scripts/patriarch_flames.gd). Para jefes más fuertes, crear nuevas interacciones y patrones que el jugador pueda aprender. Evitar reciclar ataques comunes cambiando el color o el tamaño.

- Dar una función distinta a cada ataque. Dibujar aviso, carga, impulso, contacto y recuperación con oportunidad de respuesta. Seguir el punto que daña, sea filo, garra o diente. En una mordida debe verse abrir, atrapar y cerrar la mandíbula.
- **Contacto físico.** Al recibir daño, medir hasta la piel según altura y orientación. Incluir cabeza y hocico, excluir arma y adornos. Al atacar, admitir el roce con la silueta del jugador. Medir la punta visible durante el golpe, reducir la zona al retirar el arma y dejar libres espalda, altura y huecos del arco. Probar justo dentro y fuera de cada borde. Al cambiar el tamaño, recalibrar también la separación, la zancada, el alcance y la altura del daño.
- Ajustar la distancia de decisión al alcance real. Probar un blanco quieto a ambos lados y contra la pared. Alternar aproximación, presión y retirada según el rango. Respetar la dirección comprometida al soltar el golpe.
- **Solo los golpes físicos admiten parry.** Rayos y peligros de suelo se esquivan. Hacer legible la defensa desde la preparación. Sincronizar daño, sonido, destello y reacción.
- Animar las partículas desde su origen. Carga en el ojo o la mano, recorrido, impacto y disipación. Ajustar dirección, gravedad y duración al material. Si rompe el suelo, conservar la fractura en todo el recorrido con el sistema de impactos, sin rocas residuales ni líneas negras.

## Integración y revisión

- Para altas, conservar los ID existentes. Revisar catálogo, familia, estadísticas, aparición, práctica y libro en `scripts/game.gd` y `scripts/stage.gd`. Consultar el [anexo técnico](REFERENCIA_ENEMIGOS_DETALLE.md#13-cómo-dirigir-al-siguiente-enemigo) para el detalle.
- En `scripts/`, revisar `rival_rig.gd`, `rival_motion.gd`, `rival_turn.gd` y la piel propia. Contrastar la coreografía de `rival_repertoire.gd` con las decisiones y ventanas de `rival_mind.gd` y `rival_tactics.gd`.
- Reservar la X animada para la ficha. Al fijar un jefe, mostrar un diamante de fuego con degradado rojo y naranja. Centrar abajo la barra granate sin marco, con ascuas discretas. Dejar aire entre el nombre y la barra. Probar aparición, daño diferido en la barra, salida y derrota en una sala real. Ver [boss_display.gd](scripts/boss_display.gd).
- Tras importar el proyecto en Godot, ejecutar desde la raíz `godot --headless --path . --script tests/rival_turn.gd`. Repetir según corresponda con `skeleton_guards.gd`, `ratero.gd`, `roedor.gd`, `wolf.gd`, `rival_contact.gd`, `rival_patterns.gd`, `homunculus_motion.gd`, `parry.gd` y `bestiary.gd`. Leer errores y aserciones además de PASS.
- Comparar vídeo normal y cuadro a cuadro a escala real. Ver un ciclo completo en sala y libro. Probar giros y contactos a 30, 60 y 120 Hz. Registrar lo aprobado antes de pasar al siguiente.

## Ficha de trabajo

- **Obligatorio en cada revisión** · 60/10/30, tiempos medidos, cadena corporal, estela, ventana de daño, pausa, destello, cámara y retroceso. Anotar excepciones y resultados por sentido.

Copiar la [ficha detallada](REFERENCIA_ENEMIGOS_DETALLE.md#14-ficha-para-copiar-al-empezar-cada-enemigo) para un alta o actualizar la existente para una revisión. Registrar solo lo comprobado y separar las propuestas de los resultados.

- Nombre, ID, rango, especie, amenaza y rasgos que conservar.
- Diseño aprobado, escala, paleta, materiales y archivos.
- Apoyos, gesto de reposo, partes móviles, giro y enlaces.
- Por ataque, anotar función, aviso, tiempos, alcance, defensa, efecto y recuperación.
- Registrar la separación en guardia, la frenada y el punto de contacto a distancia mínima y al borde del alcance. Verificar que se puede responder con puños y daga.
- Adjuntar la secuencia de apoyo, carga, transmisión, contacto o emisión y frenada. Identificar el punto medido y justificar la trayectoria según el arma o la anatomía.
- Pruebas, vídeo, decisiones aprobadas y pendientes.
