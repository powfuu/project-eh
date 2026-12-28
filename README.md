# ECHOES OF DAWN

Abre project.godot con Godot 4.6 y ejecuta el proyecto. Consulta la [guía visual de la interfaz](GUIA_UI.md) para diseñar nuevas pantallas.

**MFU (Modelo Femenino Universal)** designa al modelo femenino del creador de personajes en todas sus razas, apariencias y variantes de equipo. Incluye la base femenina previa a la personalización. Eva y los demás personajes independientes quedan fuera. En código se identifica con `is_mfu()` y conserva el nombre elegido por el jugador.

- Pulsa E en el punto de aparición del Refugio para salir al Valle de las campanas. Consulta la [guía del mundo](MUNDO.md) para trazar rutas, descubrir hogueras y encontrar los accesos a las mazmorras.
- A y D para moverte, espacio para saltar y E para interactuar.
- H cambia de personaje. P abre la pausa y el editor de personaje.
- A la derecha está la tienda de Osario. I abre el inventario.
- Q/E cambia entre Inventario, Pasivas, Bendiciones y Atributos. Z/X filtra la mochila. La E en una casilla indica que el objeto está equipado. Selecciona con las flechas y equipa con Intro o Espacio.
- En la armería, A/D cambia de categoría. Las flechas seleccionan el objeto y E confirma.
- M abre y cierra el atlas. Tab cambia entre zona y mundo. Espacio vuelve a tu posición o región.
- En el mundo, usa WASD o las flechas para elegir una región por dirección. Z/X cambia de hoguera, F filtra las regiones visitadas, R traza una ruta y E viaja fuera de combate.
- En la zona, A/D salta entre lugares, W/S cambia el zoom, E marca un destino y R lo borra. También puedes arrastrar el plano, usar la rueda y marcar o borrar con clic izquierdo o derecho.
- Abre la rueda con V o desde Pausa → Clima. Previsualiza con el ratón, la rueda, las flechas o la palanca izquierda. Confirma con clic, E o A del mando. Esc, clic derecho o B cancelan. Natural recupera el clima de la zona y la hora.
- En el patio de la izquierda, T cambia de rival, Y alterna sus tres variantes y E reinicia la práctica.
- L fija el objetivo, Tab cambia de blanco y C desenfunda o guarda el arma del personaje creado.

El refugio conserva el perfil y el equipo de la partida anterior. Guarda los cambios en refugio.cfg.

## Combate en el patio

**Almas.** Al derrotar a un rival, entre 10 y 16 pequeñas almas blancas se desprenden de sus cenizas y te siguen hasta el pecho con estelas de niebla, incluso si saltas o esquivas. Al llegar la última, el contador bajo la barra de energía muestra la ganancia y suma entre 20 y 340 almas según el rango. Puedes gastarlas en la tienda o al subir de nivel en la hoguera. Si cierras el juego o reinicias la práctica durante el vuelo, conservas la recompensa.

| Teclado | Mando | Acción |
|---|---|---|
| J | LT | Golpe ligero. Encadena hasta tres. |
| K | RT | Golpe fuerte. Con J → K avanzas al atacar. J → J → K castiga la guardia. |
| F | LB / L1 | Desvío frontal. Pulsa una vez justo antes del impacto. |
| Mayús | B | Esquiva. Elige la dirección con A y D o el stick. |
| L | Stick derecho | Fija al rival para mantenerlo de frente. |

**Ataca en el aire.** Con el personaje femenino creado, salta y pulsa J o K (LT o RT en mando). Puedes encadenar golpes y completar el ataque al aterrizar. Con armas cortas, espera a que empiece el descenso para alcanzar a rivales bajos. El arco y los conjuros apuntan al primer rival en alcance. El revólver abre con un disparo ligero y el golpe fuerte usa la daga.

**Aprende el ritmo.** Al conectar el primer o segundo golpe ligero, aparece un rombo turquesa a tus pies. Pulsa J o K mientras brilla para potenciar el siguiente golpe y gastar cinco puntos menos de energía. En tierra también puedes cancelar la recuperación con un desvío o una esquiva. Si fallas, quedas expuesto.

**Lee la defensa.** Encadena ataques para romper la postura del rival. Cuando aparezcan las astillas doradas, aprovecha la apertura para asestar un crítico. A partir del rango A, algunos rivales levantan una defensa azul tras dos cortes seguidos. Rómpela con K o con un tercer golpe a ritmo. Un golpe ligero fuera de ritmo rebota y provoca una respuesta rápida.

**Desvía de frente.** En tierra, mira al atacante y pulsa F en los 170 ms anteriores al contacto. Gastas 22 de energía, o 16 con escudo. Al acertar recuperas 12 y el rival queda expuesto durante 1,30 s. En los últimos 67 ms, el desvío es perfecto, recuperas el coste completo y la apertura dura 1,50 s.

**Elige la respuesta.** Durante la pausa del choque puedes pulsar J para iniciar otra cadena con Réplica, K para lanzar Eclipse o F para preparar el siguiente desvío. Los primeros 100 ms de combate tras el choque cubren otros golpes frontales sin repetir la recompensa. Los ataques por la espalda siguen siendo peligrosos. Un desvío perfecto potencia Réplica y añade un segundo corte a Eclipse. También puedes usar ambas respuestas tras una esquiva perfecta.

**Si fallas**, recuperas el movimiento a los 270 ms y puedes volver a desviar a los 450 ms desde la pulsación inicial. El juego admite una pulsación hasta 75 ms antes de que termine la recuperación. Mantener el botón pulsado no repite el desvío.

**Prueba otras armas.** El arma inicial cambia la velocidad, alcance y presión sobre la guardia. El arco y los conjuros alcanzan al primer rival en la línea de tiro. El revólver alterna disparo y daga. El escudo abarata el desvío, la daga potencia la respuesta y la katana recompensa el ritmo.

## Libro de criaturas

Hay 56 criaturas. Las primeras 18 familias tienen tres formas y la última contiene al Centinela del juramento (S) y al Patriarca del alba (X), primer jefe de la Cripta del diezmo. En la pausa, abre el Libro de criaturas. Usa Q y E o la rueda para cambiar de página y las flechas para recorrer las fichas. El libro se abre en el rival del patio.

El número de la ficha empieza en 1. Los identificadores internos empiezan en 0. Las fichas 25 a 34 corresponden a los diez enemigos comunes y las fichas 35 a 55 a los especialistas. La ficha 56 es el Patriarca del alba.

| Fichas | Primera variante | Segunda variante | Tercera variante |
| --- | --- | --- | --- |
| 25–27 | Soldado del umbral | Porteador febril | Lancero de ronda |
| 28–30 | Salteador de nichos | Carcelero del hierro | Acólito del rescoldo |
| 31–33 | Fosero de la peste | Necrófago errante | Ballestero de guardia |
| 34–36 | Decapitador de leva | Escribano de espinas | Vicario menguante |
| 37–39 | Horno ambulante | Corsario de la sima | Buzo del arrecife |
| 40–42 | Novia de la resaca | Señuelo abisal | Prior del musgo |
| 43–45 | Jabalí del diezmo | Avispa de ámbar | Tocón de la horca |
| 46–48 | Zorra de las ofrendas | Grulla de los votos | Relojero de vísperas |
| 49–51 | Bastión del rubí | Iria del cristal | Alcaide de la jaula |
| 52–54 | Sol insepulto | Ciempiés de la guerra | Draco del último faro |
| 55–56 | Centinela del juramento | Patriarca del alba | — |

Para reutilizar un enemigo, elige un id de `Game.DUNGEON_COMMON` y llama a `add_creature(id, zona, posicion_x, Vector2(oeste, este))`. Los dos extremos delimitan la persecución y el combate en esa sala. Si omites el último parámetro, se aplican los límites del patio del Refugio. Cada instancia tiene su propia memoria de combate.

Los cinco atlas `art/CriptaAnime*.png` se articulan con las coordenadas de `scripts/crypt_atlas.gd`. Cada criatura tiene un punto de contacto para la luz del arma. Los impactos fuertes dejan grietas temporales que se cierran sin cambiar la colisión del suelo.

## Estilos de combate de los rivales

**Cambia de ritmo.** Si desvías o ruedas varias veces, el rival puede amagar, cargar un golpe o retrasar la suelta. Si saltas sus barridos, dará prioridad a los cortes ascendentes cuando los tenga. Si sueles escapar hacia atrás, puede perseguirte o colocar un sello por delante de ti. Prueba a frenar en cuanto aparezca la marca. Cada intercambio pesa más que los anteriores y la memoria se reinicia al reaparecer el rival.

Cada rival elige la distancia a la que quiere pelear. El Toro del bronce acelera, embiste y busca el martillazo en corto. Puede castigar una cura con una onda, pero entre dos ondas necesita iniciar cuatro ataques físicos.

Si ruedas pronto hacia la espalda del toro, puede corregir la embestida y golpearte al salir de la rodada. Si esquivas justo al contacto, girará para responder con otro ataque. Mira hacia él y espera el segundo aviso para desviarlo. Cada rival recuerda los cruces recientes y puede anticiparse con barridos o fintas de su repertorio. Los proyectiles que ya están en vuelo mantienen su trayectoria y las áreas marcadas permanecen donde se anunciaron.

El Homúnculo tiene mente propia en `scripts/homunculus_mind.gd`. Acecha en el borde de tu alcance y espera un error. Castiga las curas y los tajos al aire, aunque tarda 170 ms en reaccionar a lo que ve y a veces deja pasar la ocasión. Enlaza hasta dos golpes, o tres cuando le queda la mitad de la vida, y elige el siguiente según hayas rodado, saltado o retrocedido. Reserva la embestida y el salto para la distancia. Tras el último golpe de la serie baja la guardia: ese es tu turno. Contra la pared no puede ceder terreno y responde antes. Los tiempos de sus golpes están en `HOMUNCULUS_TEMPO` y sus pruebas en `tests/homunculus_mind.gd`.

Los otros 53 rivales usan `scripts/rival_mind.gd`, que hereda esos sentidos. El carácter de cada uno está en su fila de `scripts/rival_concept.gd`: pausa entre series, distancia, manera de acechar (`Stalk`), qué error no perdona, series propias y cómo cambia a media vida (`Blood`). El Relojero ataca siempre a la misma cadencia, el Señuelo espera inmóvil y la Zorra intercala fintas. El rango decide la astucia: los peones reaccionan en 270 ms y perdonan más, los señores en 170 ms. El repertorio y sus límites siguen en `rival_tactics.gd`, donde `COMPASS` alarga la anticipación y la recuperación de los golpes pesados. Lo cubre `tests/rival_mind.gd`.

La misma fila mueve el cuerpo: guardia al ver a la presa, manías en reposo y cuánto se recoge y descarga el tronco en cada golpe. `embody`, en `rival_motion.gd`, lo suma a la animación común, junto con el suspiro al acabar y el jadeo con poca vida. El arma de cualquier rival destella 0,20 s antes del contacto, como las garras del Homúnculo. El amago no lleva ese destello. `POINTS`, en `rival_rig.gd`, indica dónde brilla en las 22 criaturas sin punto de luz propio.

El lobo encadena carreras y saltos. El murciélago bate las alas para entrar en picado. La Viuda, el Oráculo y el Pontífice buscan espacio para lanzar hasta dos hechizos seguidos antes de entrar en corto. El Draco alterna erupciones y ataques físicos, y puede repetir su primera erupción si falla.

En el patio, aléjate del enemigo con el personaje aún dentro de la zona de combate para ver cómo te persigue. Con T cambias de familia y con Y de variante. Las pruebas de persecución y elección de ataques están en `tests/rival_ai.gd`.

## Animación de los rivales

El **cel shading anime es obligatorio** para cada actualización y alta del bestiario. Consultar la [guía de arte, movimiento y combate](REFERENCIA_ENEMIGOS.md) y copiar la [ficha de trabajo](REFERENCIA_ENEMIGOS.md#ficha-de-trabajo). El [anexo técnico](REFERENCIA_ENEMIGOS_DETALLE.md#13-cómo-dirigir-al-siguiente-enemigo) distingue rediseño y alta nueva, explica las pruebas de color, marcha y contacto y enumera los puntos de integración en Godot. Aprobar primero el diseño del enemigo elegido. Consultar la [galería F, C y X](REFERENCIA_ENEMIGOS.md#galería-de-referencia) y conservar la paleta salvo petición expresa. Comprobar la propuesta en la sala y el libro.

| Referencia aprobada | Qué conviene estudiar |
|---|---|
| Ratero de la Cripta · ID 0 | Acabado V5, proporción de sombras granate, escucha, paso corto y daga recogida. |
| Roedor del Osario · ID 1 | Perfil V16, giro en tres vistas intermedias, vientre estable y cinco cierres de incisivos. |
| Homúnculo · ID 3 | Crestas de brillo violeta tenue, mirada despejada, cuello unido al torso, garras bajas al retroceder y seis ataques. |

El Homúnculo tiene coreografía propia en `scripts/homunculus_motion.gd`. La cadera inicia el movimiento y las uñas cierran el arco. El tramo final de carga depende del ataque. Mordida y Pinza emplean 165 ms, Desgarro 175 ms y Sístole y Mirada 195 ms. El Cepo aéreo dedica el último 24 % de sus 480 ms de vuelo a la caída final. El aviso visual de `scripts/homunculus_smear.gd` y la estela siguen a la criatura. Al retirarse en guardia, reduce el recorrido de los brazos e invierte progresivamente el desfase del codo y las uñas. Al parar recupera la guardia. Las pruebas están en `tests/homunculus_motion.gd`.

El Ratero, el Roedor, el Vigía, el Centinela, el Lobo y el Murciélago usan el mismo sistema en `scripts/rival_repertoire.gd`, con sus 36 golpes escritos en `KEYS`. El Ratero se encoge detrás de la daga y pincha estirado, el Roedor acecha a ras del suelo y muerde con los incisivos, el Vigía tarda en recuperar la espada rota, el Centinela desvía golpes ligeros y enlaza cortes, embestidas y saltos con el mandoble, el Lobo trota a cuatro patas (`paws`), gruñe y lanza dentelladas mientras te mide, y se alza para desplomarse sobre la presa y el Murciélago trepa y cae de cabeza. `SNAP` fija cuánto dura la descarga de cada uno, `poise` y `carriage` su guardia, sus manías en reposo, su paso y su carrera. El corte nace en la punta del arma (`Flow.edge`) y se abre hasta el alcance real del golpe. En el Roedor, ese punto sigue al incisivo y marca el cierre de la boca. Las pruebas de repertorio se encuentran en `tests/rival_repertoire.gd`.

Los seis dedos del Homúnculo se mueven por separado. `scripts/homunculus_grip.gd` decide el gesto (mano suelta, golpe, sacudida, sin fuerza) y lo persigue con muelles: los dedos se retrasan cuando el brazo arranca y se asientan cuando frena. `scripts/homunculus_talons.gd` lo aplica al dibujo. La malla de cada mano se corta por la línea de tinta que ya separa los dedos, la carne se dobla en el nudillo y la uña gira rígida en su raíz. La mano del fondo también dobla la muñeca. Al cambiar el dibujo de reposo hay que revisar ahí nudillos, raíces, puntas, líneas y muñeca.

Cada secuencia usa 48 poses articuladas sobre las ilustraciones del bestiario. El juego interpola entre ellas según el tiempo del ataque. En `scripts/rival_motion.gd` los índices 23 y 32 coinciden con el inicio y el fin de la fase activa. En los proyectiles esa fase representa el vuelo. Consultar `can_deflect` por criatura y ataque. En el Homúnculo se desvían Mordida, Cepo aéreo y Pinza ascendente. Desgarro del suelo, Sístole y Mirada perforante exigen esquivar o buscar una zona segura.

El ataque y la recuperación comparten la postura final del golpe. Una secuencia de 48 poses devuelve el peso al apoyo, recoge la muñeca y deja oscilar la ropa mientras el rival recupera la guardia. Para ver el giro de apoyo, rueda al otro lado del lobo durante su salto.

Al perseguirte, los 56 rivales aumentan su velocidad habitual entre un 8 % y un 18 % según la criatura. Vuelven a su ritmo normal al acercarse. El Ratero, el Roedor, el Vigía, el Centinela, el Lobo y el Murciélago van más allá: corren de lejos y, a pocos pasos, bajan a entre el 62 % y el 81 % de su paso normal para acechar (`STALK` en `scripts/rival_gait.gd`). Las embestidas, los saltos y los picados conservan su propio impulso.

Los 52 rivales terrestres enlazan ciclos de marcha, trote y carrera de 48 poses. Conservan las mismas piernas en reposo y durante la marcha. La distancia recorrida determina la fase del paso. El pie de apoyo se queda en el suelo y la rodilla se flexiona sobre el tobillo. El Verdugo carga el peso del hacha sobre el talón. El Coloso alterna los puños de cristal y la maza del Custodio oscila al final de la cadena. El Caballero avanza en guardia, el Rey alarga el paso y el Cuervo adelanta el pico al cambiar de apoyo.

El Murciélago recoge las patas y equilibra cada batida con la cola. Las plumas del Ángel se abren en abanico durante la suspensión. Cuando el Soberano levita, la espada oscila desde el puño y una onda recorre el manto hasta el último jirón. En el aire, el ciclo de 48 poses sigue el tiempo de juego para mantener el ritmo cuando el rival retrocede.

En `scripts/rival_stride.gd`, `STANCE` elige la celda del propio enemigo donde se ve mejor la pierna. Las coordenadas de `LEGS` se expresan en porcentajes de esa celda. Los contornos del torso y las garras usan la celda de reposo, al igual que las alas y el manto de `scripts/rival_flight.gd`. Si cambia una ilustración, revisa los apoyos y el contorno del arma. La prueba `tests/rival_motion.gd` mide las articulaciones y reproduce la entrada, la salida y el regreso al patio con los 56 rivales.

Las astillas doradas indican ruptura de postura y las turquesas acompañan al desvío. Mientras los destellos orbitan sobre el rival, aún puedes aprovechar la apertura. Al atacar o cuando se agota el tiempo, desaparecen.

Para comprobar los repertorios y las poses, ejecuta `godot --headless --path . --script tests/rival_motion.gd`. Las pruebas de colisiones y ventanas de desvío están en `tests/rival_ai.gd` y `tests/parry.gd`.

## Sonido

Escucha el roce del arma y observa el movimiento del rival para anticipar el golpe. Un desvío perfecto deja una resonancia más larga y atenúa el ambiente durante un instante. Con el arco se oyen por separado la tensión, la suelta y el impacto. Si fallas, solo suenan las dos primeras fases.

Las muestras originales de `audio/` están en Ogg Vorbis estéreo a 48 kHz. En `scripts/combat_audio.gd`, cada fila de `WEAPONS` asigna movimiento, impacto, guardia y tono del desvío. Los archivos con el mismo nombre y un dígito final son variaciones que se alternan sin repetir la última. Los bucles de ambiente se configuran en la importación.

Ejecuta `godot --headless --path . --script tests/audio.gd` para comprobar el banco, la selección de armas y la secuencia del arco.
