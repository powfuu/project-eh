# ECHOES OF DAWN · Historial técnico de enemigos

**Norma permanente para todo enemigo nuevo o modificado, sin excepción de rango.** Aplicar la [técnica 60/10/30](REFERENCIA_ENEMIGOS.md#ritmo-de-combate-obligatorio), comprobar la [distancia y el contacto visible](REFERENCIA_ENEMIGOS.md#distancia-y-contacto-visible) y completar la ficha de verificación en cada intervención.

## Ritmo y contacto en F y C

La revisión del 29 de diciembre de 2026 incluye los rangos F, C y X. Consultar el [análisis de combate y las pruebas](docs/enemigos/Combate_F_C_X.md) y las [fichas de tiempos y contacto en ambos sentidos](docs/enemigos/Contacto_F_C_X.md). Pendiente de valoración del equipo.

Revisión de trabajo, pendiente de aprobación visual. Los intervalos de esta revisión sustituyen las cifras históricas de los ataques físicos afectados. Se conservan las ilustraciones y articulaciones de cada rival.

| Rango | Rivales comprobados por ID |
|---|---|
| F | 0 Ratero, 1 Roedor, 2 Vigía, 24 Soldado, 25 Porteador, 26 Lancero |
| C | 3 Homúnculo, 4 Lobo del alba, 5 Murciélago, 27 Salteador, 28 Carcelero, 29 Acólito |

- `rival_tactics.gd` distingue golpe directo y peligro con recorrido. El contacto físico dura 50–60 ms. La preparación base ordinaria dura 360–500 ms y la recuperación unos 200–300 ms. Fintas, lecturas defensivas, fallos y cruces pueden ampliar o alterar los intervalos. La presa aérea del Homúnculo conserva 1,21 s de aviso para no cortar su salto. Los proyectiles y peligros mágicos conservan su trayectoria, duración y zonas seguras.
- `rival_motion.gd` y `homunculus_motion.gd` coordinan la tensión, la salida y el arrastre con los apoyos. El Porteador debe mantener la campana en el borde del contacto. En el Vigía, comprobar que el paso de finta respeta el alcance propio. El Patriarca comparte ilustración con el Lobo, pero conserva su ritmo de jefe X.
- `rival_art.gd` presenta la estela. `game.gd`, `stage.gd` y `tinta.gdshader` aplican la respuesta al daño. Pausa de 45 u 82 ms, destello de 25 ms de simulación y sacudida de 2,5 o 4 píxeles de referencia. El retroceso respeta los obstáculos.
- `tests/rival_impact.gd` comprueba la pertenencia al rango contra `Game.rank_for`, 62 ataques directos en ambos sentidos a 30, 60 y 120 Hz, con blanco dentro y fuera del alcance. Son 744 casos de F y C, más 60 del [Patriarca de rango X](#patriarca-del-alba--ritmo-de-combate-x). La prueba no sustituye la revisión visual de agarres ni la prueba específica de cada hechizo.

- En un cruce por la espalda, el golpe directo reserva 340–420 ms para el cambio de apoyo si la recuperación prevista era más corta. El contacto no se prolonga. La prueba de giro tras contacto de `rival_ai.gd` pasó en las tres frecuencias.
- Verificación de trabajo en Godot 4.8. Pasaron los 744 casos y `rival_contact.gd`. Se compararon dos ataques por rival en los dos perfiles en vídeo a 30 FPS. La media del visor en M3 fue de 0,565 ms por pose, sin incluir el renderizado. Falta medir en Steam Deck.
- Pendiente antes de aprobar. En continuidad quedan saltos al invertir o cruzar al Vigía, Homúnculo y Lobo, además de apoyos o giros de arma del Lobo, Soldado y Lancero. Revisar también el cabeceo del Lobo, las persecuciones de los rivales 5, 24 y 26 y la variedad del Ratero en el patio. Las pruebas generales señalan además a los rivales 9 y 32, fuera de estos rangos.

## Auditoría de impulso en F, C y X

**Criterios de revisión, pendientes de aprobación visual.** En Godot se compararon cuatro poses sin efectos en ambos sentidos por acción, al 54 % y 88 % del aviso, 12 ms después de la liberación y al 36 % de la recuperación. Son 75 entradas de catálogo y 79 secuencias al desglosar los cinco conjuros del Patriarca. La comparación aísla el cuerpo y el arma. No mide la distancia de carrera, el deslizamiento en el escenario ni la coincidencia del efecto con el blanco.

| Segundo del vídeo | Rival | Cómo debe producirse el ataque |
|---|---|---|
| 00–04 | F · Ratero | Recoger la daga junto al flanco. El paso lanza la punta, el giro corta y la pierna impulsa el salto. En el ascendente, extender rodilla antes de levantar la mano. |
| 05–09 | F · Roedor | Comprimir cuartos traseros, impulsar el hocico y cerrar los incisivos. En carrera plantar las patas delanteras al frenar. El barrido requiere giro del cuello. |
| 10–14 | F · Vigía | Adelantar la punta con el pie para pinchar. En corte y ascendente girar el hombro y dejar pasar la hoja. La finta cambia de altura antes del compromiso. |
| 15–20 | C · Homúnculo | Distinguir mordida, presa aérea, desgarro, pinza, sístole y mirada. Cargar mandíbula, patas, garras, pecho u ojo según el caso. Los códigos de movimiento comunes tienen aquí significado propio. |
| 21–26 | C · Lobo | Los saltos y la carrera nacen de los cuartos traseros y cierran con la boca. Apoyar la pata contraria al arañar. Distinguir amago de mordida. |
| 27–32 | C · Murciélago | Plegar alas en picado y abrirlas al frenar. Alternar garras con contragiro del pecho. En el proyectil, inspirar, sostener con las alas, soltar desde la boca y absorber el retroceso. |
| 33–37 | F · Soldado | El escudo equilibra el peso al sacar la hoja. Retraer el codo para pinchar. Cargar hombro para el golpe alto y flexionar las piernas para el ascendente. |
| 38–42 | F · Porteador | Usar la campana como péndulo. El hombro y el codo deben preceder al cáliz. El golpe corto debe recorrer un arco antes de frenar. Revisar sobre todo el segundo 39. |
| 43–47 | F · Lancero | La mano trasera empuja y la delantera guía el asta. Mantener el eje en la estocada. Para segar o golpear desde arriba, girar ambas manos alrededor del apoyo. |
| 48–55 | C · Salteador | Separar salto, tajo corto, finta, ascendente, caída, puñalada y revés. Cargar la pierna antes de lanzar el cuchillo hacia delante sin soltarlo. Recoger la mano libre al cambiar de dirección. |
| 56–61 | C · Carcelero | Mantener los dos agarres. El paso pone el cuerpo a distancia y la maza barre después. Comprobar el giro del mango en los seis golpes con `tests/procession.gd`. |
| 62–68 | C · Acólito | El brazo mueve la cadena antes que la brasa. Elevar el foco para el sello, recoger y expulsar al frente para el proyectil, descargar hacia la losa para la onda. |
| 69–78 | X · Patriarca | La mandíbula sujeta el hacha. La nuca dirige el filo y las patas absorben el peso. Para el eclipse fijar la marca, para la marea abrir los frentes, para la lluvia elevar el foco, para la pinza cerrar los lados y para la fractura plantar el filo. |

**Puntos abiertos.** El Porteador conserva la clave `THRUST` con muy poco giro del cáliz y una estela de punta. Revisar el arco y la estela juntos. En el Murciélago se anula el impulso longitudinal de lanzamiento al conjurar y la carga del disparo se dibuja en una posición fija. Comprobar la salida desde la boca. En el Acólito comparar el centro de la brasa con la altura de la onda al liberarla. Los cambios de animación en curso requieren otra captura antes de aprobar.

### Tiempos de la auditoría

Valores base de `Tactics.begin` en Godot 4.8, sin adaptación ni furia, en el orden del vídeo. Cada terna indica aviso, actividad y recuperación en milisegundos. La actividad de una zona o proyectil incluye su persistencia o recorrido.

| ID | Acciones |
|---|---|
| 0 | CUT 430/50/241 · LOW 500/50/280 · THRUST 470/50/263 · POUNCE 500/60/280 · RISE 490/50/274 |
| 1 | LOW 460/50/258 · POUNCE 500/60/280 · CUT 380/50/213 · SWEEP 500/50/280 · RUSH 500/60/280 |
| 2 | THRUST 500/50/280 · CUT 500/50/280 · LOW 500/50/280 · RISE 500/50/280 · FEINT 500/50/280 |
| 3 | SWEEP 460/60/255 · POUNCE 1210/60/300 · LOW 710/380/620 · RISE 490/60/275 · SLAM 1120/480/1030 · RUSH 1030/460/870 |
| 4 | POUNCE 500/60/280 · LOW 360/50/202 · CUT 360/50/202 · RUSH 500/60/280 · RISE 370/50/207 · FEINT 360/50/202 |
| 5 | DIVE 500/60/280 · CUT 474/50/265 · POUNCE 500/60/280 · LOW 500/50/280 · RISE 360/50/202 · BOLT 550/605/298 |
| 24 | CUT 500/50/280 · LOW 496/50/278 · THRUST 500/50/280 · RISE 360/50/202 · SLAM 500/60/280 |
| 25 | SWEEP 460/60/258 · THRUST 390/50/218 · SLAM 500/60/280 · LOW 460/50/258 · RISE 410/50/230 |
| 26 | THRUST 500/50/280 · CUT 500/50/280 · LOW 500/50/280 · FEINT 500/50/280 · SLAM 500/60/280 |
| 27 | POUNCE 500/60/280 · LOW 360/50/202 · CUT 400/50/224 · FEINT 400/50/224 · RISE 440/50/246 · SLAM 500/60/280 · THRUST 440/50/246 · SWEEP 440/50/246 |
| 28 | SLAM 720/60/430 · SWEEP 650/60/390 · CRUSH 720/60/430 · RUSH 650/60/390 · RISE 650/60/390 · LOW 650/60/390 |
| 29 | SIGIL 610/190/391 · SWEEP 500/50/280 · BOLT 610/538/391 · LOW 500/50/280 · RISE 484/50/271 · WAVE 610/743/391 · REAP 500/50/280 |
| 55 | POUNCE 570/60/300 · LOW 430/50/241 · CUT 430/50/241 · RUSH 570/60/300 · RISE 530/60/297 · SIGIL 880/240/560 |

En el Patriarca, `SIGIL` corresponde al eclipse. Las otras variantes de `patriarch_magic.gd` son marea 830/710/520, lluvia 1020/820/620, pinza 940/680/590 y fractura 1060/760/730. En esta revisión pasaron los 804 casos de `rival_impact.gd`, los bordes de `rival_contact.gd` y los rituales de `wolf.gd` a 30, 60 y 120 Hz. Pendiente comprobar con efectos todos los demás lanzamientos y las interrupciones.

## Cómo usar este documento

Abrir la [galería de referencia con imágenes y vídeos](REFERENCIA_ENEMIGOS.md#galería-de-referencia) antes de consultar el historial. En la ficha, vincular el archivo usado y el momento concreto que se comparó.

La [guía del bestiario](REFERENCIA_ENEMIGOS.md) fija las referencias vigentes para altas y retoques. Las decisiones históricas sobre color, tiempos o repertorio corresponden al enemigo y a la versión que se estudiaron. Ante discrepancias, comprobar la versión aprobada en juego antes de trasladar una solución.

- **Preparación** · [Dirección del siguiente enemigo](#13-cómo-dirigir-al-siguiente-enemigo) y [ficha de trabajo](#14-ficha-para-copiar-al-empezar-cada-enemigo).
- **Casos estudiados** · [Lancero](#lancero-de-ronda--26--diseño-aprobado-v3), [Homúnculo](#del-dibujo-antiguo-al-resultado-aprobado), [Ratero](#11-ratero-de-la-cripta--id-0), [Roedor](#12-roedor-del-osario--id-1) y [Porteador](docs/enemigos/Porteador25_trazo.md).
- **Comparación en movimiento** · [Giros](#giros-aprobados-del-ratero-y-el-homúnculo), [Lobo y Patriarca](scripts/wolf_skin.gd) y [tiempos de combate](scripts/rival_tactics.gd).

## Lectura a escala de juego

Comparar ambos perfiles con la misma cámara, iluminación y línea de suelo a 720p. Revisar primero la figura completa y después ampliar las articulaciones.

| Si domina este rasgo | Qué revisar en la propuesta |
|---|---|
| Una mueca cómica en un cráneo | Comprobar el ángulo de la mandíbula, la sombra de la cuenca y el contraste de los dientes. Evitar una hilera blanca que parezca una sonrisa. |
| Manos o botas que parecen guantes y bloques | Comparar su tamaño con el antebrazo y la tibia. Mantener legibles los dedos que cierran el agarre y el apoyo del talón. |
| Tela rígida con picos repetidos | Dibujar pliegues desde los puntos de tensión, variar los desgarros y dejar que los paños pesados caigan por gravedad. |
| Adornos o brillos que eclipsan la acción | Reducir el contraste secundario. Comprobar que se distinguen la mano, el arma y el origen de la magia sin depender de un halo. |

En movimiento, revisar que la intención se lea por el cambio de apoyo y la dirección de la mirada. Evitar el rebote elástico de todo el cuerpo y las deformaciones exageradas de cráneo, huesos y metal.

## Revisión por partes del cuerpo

Para cada gesto, identificar qué parte lo inicia, cuál sostiene el peso y cuál termina de moverse. Revisar primero la silueta sin efectos y después la escena completa. Adaptar la revisión a la anatomía real.

| Zona | Movimiento buscado | Señal que exige corregir |
|---|---|---|
| Mirada, cabeza y cuello | La mirada localiza al jugador. La nuca amortigua la pisada. El mentón acompaña la trayectoria del golpe y vuelve a guardia con un breve retraso. | Cabeza soldada al pecho, cabeceo continuo en pausa o hueco bajo la capucha. |
| Columna, pelvis y hombros | La cadera recibe el apoyo y transmite el impulso al pecho. El hombro armado conduce la herramienta. | Tronco que se estira, placas que se doblan o todas las piezas que suben a la vez. |
| Brazo libre | Seguir hombro, codo, muñeca y dedos en ese orden. El codo flexiona cerca del costado y la mano compensa la carga sin rozar la pierna. | Brazo en arco, mano que atraviesa la cadera o dedos que vibran con cada paso. |
| Mano armada | Mantener el puño fijo sobre el mango. Para dos manos, comprobar ambas distancias al pomo y resolver cada codo desde su hombro. | Mango que patina, arma elástica o muñeca invertida en el cambio de perfil. |
| Piernas y patas | Marcar la huella en el suelo. Comprimir rodilla o corvejón, despegar, pasar y recibir el peso. Al frenar, acortar la zancada. | Pie plantado que desliza, rodilla que se invierte o salto sin impulso. |
| Alas, cola y telas | El hombro impulsa el ala, el codo la pliega y la membrana cede después. Cola y tela se asientan desde su anclaje hasta la punta. | Aleteo plano, piezas sueltas al girar o balanceo idéntico en reposo y carrera. |

### Del giro al siguiente ataque

Probar izquierda → derecha → izquierda y la secuencia opuesta, en reposo y en marcha. Cruzar detrás durante carga, contacto y recuperación. Seguir un pie, la mirada y el extremo del arma. Comprobar que el daño conserva el lado anunciado y que al terminar el giro no se repite el golpe. Medir aparte la espera para reaccionar y el tiempo del giro.

El [Porteador](scripts/porter_pose.gd) sirve para separar peso y velocidad. Su paso es lento, el giro base dura 0,25 s y el empuje se prepara en 0,51 s frente a 0,72 s del mazazo. En el ascendente levanta la mirada y en el mazazo acompaña la caída. Conservar esa relación entre intención y gesto al elegir tiempos propios para cada rival.

### Lectura de golpes, proyectiles y magia

| Acción | Antes del contacto | Durante y después |
|---|---|---|
| Golpe físico | Distinguir altura y dirección por el apoyo, el codo y el arma. | Comparar el primer y último fotograma de daño con el recorrido del filo o la maza. Probar acierto, parada y fallo al borde del alcance. |
| Disparo | Mostrar cómo se carga, se apunta y se libera el proyectil. | Comprobar la salida desde el arma en ambos perfiles, la trayectoria y la recarga. Verificar qué sucede si se interrumpe antes de soltar. |
| Hechizo | Anclar el aviso al ojo, mano, foco o suelo. Mostrar cuándo se fija el objetivo y dónde queda espacio para esquivar. | Separar lanzamiento, peligro activo y residuo visual. Probar dentro y fuera del límite, tras una pausa y al morir el lanzador. Documentar qué efectos persisten y por qué. |

Revisar a velocidad normal y por fotogramas a 30, 60 y 120 Hz. Conservar el mismo encuadre para el antes y el después. Registrar los fallos por fase y repetir la transición completa tras corregirlos.

## Archivo de casos y decisiones

## Lancero de ronda · 26 · diseño aprobado V3

[Arte definitivo](art/conceptos/Lancero26_v3.png) · [Escala y paleta](docs/enemigos/Lancero26_v3_escala.png). La V1 tenía exceso de textura y la V2 resultaba infantil y saturada. La V3 comparte anatomía con el Vigía y el Centinela. Conservar casco de ala baja, hombrera, bufanda oliva rasgada, costillas expuestas, estrella pequeña y lanza a dos manos. Revisar cada propuesta junto a estos tres soldados. La aprobación corresponde al diseño.

Empezar por la [guía breve vigente](REFERENCIA_ENEMIGOS.md). Este anexo reúne decisiones aprobadas, pruebas e historial. Para los giros del Ratero y el Homúnculo prevalece la [toma de 200 ms](docs/enemigos/Giros-00-03-200ms.mp4).

**3 referencias aprobadas · 4 diseños con movimiento en revisión · 56 criaturas** · Fantasía oscura de estética anime

| Referencia | Diseño aprobado | Movimiento y combate aprobados | Qué estudiar primero |
|---|---|---|---|
| Homúnculo · ID 3 | [V1 · Garras, fauces y gema](art/conceptos/Homunculo_Enemigo_v1.png) | Seis ataques, tres desviables | Cuello, impulso, energía y fractura de la losa |
| Ratero de la Cripta · Goblin · ID 0 | [V5 · Daga invertida](art/conceptos/Ratero_de_la_Cripta_Enemigo_v5.png) | Tercera pasada de movimiento y cinco ataques desviables | Escucha, paso corto, proporción de brazos y manejo de la daga |
| Roedor del Osario · ID 1 | [V16 · Rata cuadrúpeda](art/conceptos/Roedor_del_Osario_Enemigo_v16.png) | Marcha corregida y cinco mordidas desviables | Cuatro apoyos, giro frontal, estabilidad del vientre y alcance de los incisivos |

### Lobo del Alba · ID 4 y Patriarca del Alba · ID 55

[Perfil V1](art/conceptos/Lobo_del_Alba_Enemigo_v1.png) y [vistas del giro](art/conceptos/Lobo_giro.png). El montaje de `scripts/wolf_skin.gd` mantiene las cuatro patas en la anatomía del lobo. Escalonar orejas, melena y cola tras el movimiento del tronco.

- Trote en diagonales y galope al perseguir. Medir la zancada por distancia recorrida, recoger dedos y corvejones durante el vuelo y mantener cada apoyo fijo respecto al suelo. Velocidad base de 4,65 y máxima de 5,35 unidades/s.
- Salto con 0,20 s de preparación base y 0,32 s de vuelo. El avance total de 3,52 incluye el primer apoyo. Los colmillos del común completan un alcance visual de 5,02 unidades. Mantener la trayectoria si la presa cruza por detrás al despegar.
- En el lobo común, el salto y la carrera cierran las fauces. Los zarpazos bajo, alto, ascendente y con amago siguen la pata activa. Comprobar ambos perfiles, los seis contactos, la esquiva y la persecución con `tests/wolf.gd` a 30, 60 y 120 Hz.

- Conservar el tamaño de referencia de 1,99 unidades. El común usa un factor de 0,72 y el Patriarca de 1,326 sobre la misma base. La altura de juego es 1,43 y 2,64 respectivamente. Escalar el filo, la recogida y la fractura del hacha mediante `AXE_SCALE`. La prolongación del asta hacia el filo usa `AXE_EXTENSION` y suma `AXE_EXTRA_REACH` al alcance físico. La extensión del pomo es solo visual. El sello tiene alcance propio. El libro limita la escala para que quepa la silueta. Verificar los tamaños relativos en la sala.
- Articular cada pata como una malla continua desde el hombro o la cadera hasta los dedos. Mezclar la influencia de los huesos en filas compartidas. Recortar restos de patas vecinas y unir pecho, gola y cabeza de forma gradual. Revisar la silueta sobre fondo claro con las extremidades recogidas. En la embestida, `Gait.advance` ya incrementa la fase de las patas. Sumarle otra vez el avance producía tirones.
- El Patriarca comparte anatomía con el común. Es el jefe X de la Cripta del diezmo. Conserva su ID al elegir conducta, daño y apariencia. Usa el modelo 4 para la animación. La banda U=38 en `tinta.gdshader` aplica el pelaje blanco y las cicatrices también en las vistas de giro. Respira más despacio, encadena ataques y carga 70 ms más. Su salto avanza hasta 4,05 unidades y fractura el suelo al caer. La fractura es visual.

- El hacha de `patriarch_axe.gd` se ancla entre los caninos. Comprobar el filo al contacto de los cinco golpes físicos desviables. La malla de `art/conceptos/Hacha_Patriarca.png` recorta el contorno de las dos hojas de plata y la cresta de hierro negro. El relieve de `Lobo_del_Hacha.svg` cierra la figura bajo el rubí rojo. Mantener el metal macizo, sin boca ni dientes. `HANDLE` fija la mordida y `TIP` el extremo de contacto. Al cargar, la mandíbula aprieta el mango y el canino inferior encaja entre los superiores. El pañuelo rojo oscuro tiene bordes rasgados, dos puntas desfasadas y un nudo fijo al mango. Desviar la tela hacia fuera al alzar el arma para dejar visible el hocico. La hoja principal se alza con la nuca, acelera al final de la carga y deja una estela roja que nace en el filo. El rubí anticipa el eclipse carmesí. La corona se forma detrás del jugador y los filos se cruzan delante al iniciar el daño. Mantener la fractura sin superponer el sello genérico. El eclipse fija la posición al iniciar la carga, marca un radio de 0,72 y alcanza 2,52 de altura. Se esquiva. Verificar aviso, daño, fractura y desaparición.
- **Magia animada.** `patriarch_flames.gd` reproduce por separado el frente (`Patriarca_Surco.png`) y las llamas de cada losa (`Patriarca_Fuego.png`), con 16 dibujos por ciclo a 24 fps. La posición del frente sigue la simulación. Las lanzas, el eclipse y los estallidos usan secuencias de una sola pasada. La exposición sigue el reloj de combate. Anclar cada lanza a la punta, la espuma a la losa y las ascuas a su origen. En la revisión cuadro a cuadro, comprobar que el dibujo cambie incluso durante la espera y que las partículas se disipen fuera de la zona de daño.
- `patriarch_magic.gd` comparte posiciones y tiempos entre dibujo y daño. La marea se abre a ras de suelo, la lluvia cae del centro hacia fuera en tres columnas (cinco con media vida) y las medias lunas convergen desde ambos lados. Cada lanzamiento puede herir una vez. A distancia el Patriarca intercala un quinto conjuro, la grieta. El hacha fija el origen a 4,16 unidades y la dirección hacia el jugador en el impacto. El fuego recorre hasta 4,28 unidades en 0,76 s. Dañar solo en el frente, conservar la fractura y dejar que se apaguen las brasas. Probar también el cruce por debajo del arma. Al saltar con el hacha, levantar la nuca antes del filo, apretar la mandíbula y mantener el apoyo al aterrizar.
- Usar `Game.rank_for(id)` para la ficha y `Game.is_boss(e)` para el encuentro. Los guardianes de mazmorra también muestran X durante el combate. Conservar el grado de familia para recompensas y cenizas. La barra de `boss_display.gd` recibe la vida real del encuentro, con la interpolación de daño del jugador, degradado granate de `#AC3543` a `#561222` sin marco ni adornos laterales. En la referencia de 1600 × 900, el centro de la barra queda en Y 797 y la línea base del nombre 35 px más arriba. El diamante de fuego marca al objetivo fijado.

#### Patriarca del Alba · Ritmo de combate X

Revisión de trabajo del ID 55. Conservar los 70 ms adicionales de preparación del hacha sobre el compás común y los 320 ms de vuelo dentro del salto. El apoyo impulsa el torso, la nuca guía la mordida y el filo arrastra el pañuelo. El arco rojo es visual. El daño se comprueba por separado.

| Ataque | Aviso base | Daño | Recogida base | Pausa al acertar |
|---|---:|---:|---:|---:|
| Corte y barrido bajo | 430 ms | 50 ms | 241 ms | 45 ms |
| Ascendente | 530 ms | 60 ms | 297 ms | 82 ms |
| Embestida y salto | 570 ms | 60 ms | 300 ms | 82 ms |

La adaptación al jugador puede prolongar la espera. El fallo y el cruce pueden alargar la recogida. La cámara sigue la dirección del golpe con 2,5 o 4 píxeles de desplazamiento. Los cinco conjuros conservan sus propios avisos, trayectorias y zonas seguras.

Comprobar con `tests/rival_impact.gd`, `tests/rival_contact.gd` y `tests/wolf.gd`. En Godot 4.8 pasaron los cinco contactos físicos a izquierda y derecha, dentro y fuera del alcance, a 30, 60 y 120 Hz. También pasaron el agarre del hacha, las esquivas, los apoyos, la persecución y los hechizos. La prueba del lobo desactiva la vida infinita únicamente en su instancia. Pendiente de aprobación visual.

### Murciélago de sangre · ID 5 · Rango C

Revisión de reflejos pendiente de aprobación. En `tinta.gdshader`, la textura de rival de 622 × 569 (`Murcielago5_anime.res`) atenúa hasta un 40 % los brillos fríos de alas, pelo y extremidades. El marfil de los colmillos recibe una corrección menor. Se conservan el atlas original, la membrana granate, el ojo rojo y el destello de daño.

Comparación de vuelo y zarpazo en Godot 4.8 a 30 FPS, hacia ambos lados, con la misma pose e iluminación. El corte conserva el ritmo 60/10/30 con 474 ms de aviso, 50 ms de contacto y 265 ms de recuperación en la secuencia medida. Pasaron `rival_impact.gd` y `rival_contact.gd` a 30, 60 y 120 Hz. Pendiente de revisar en el libro y durante la aparición y disolución.

### Carcelero de hierro · ID 28 · Rango C

Referencia de apoyo y reparto del peso en `Porteador25_osario_paso.png`. Se conserva el recorte de `Cripta_corte.png`. En los mazazos verticales, la maza sube por encima del casco. La cadera inicia el avance, la mano superior guía la cabeza y la inferior tira del pomo. Los dos codos se flexionan antes de frenar contra la losa. La tela termina de caer durante la recogida. Si el jugador cruza por detrás, el Carcelero conserva el lado anunciado hasta cerrar el contacto. El paso al caminar gira en 280 ms y la recogida con la maza requiere 460 ms más la inercia.

Revisión de brazos y casco pendiente de aprobación. Cada brazo articula dos piezas entre la hombrera y el agarre. La última lámina del brazal gira hasta 0,36 radianes respecto al antebrazo. El yelmo pivota en la gola y sigue la altura del blanco. En los dos verticales los puños pasan delante del visor. El barrido parte del costado alto, la embestida descarga desde encima del hombro y el golpe bajo cae hacia los tobillos. En el ascendente la maza se retrasa por debajo de los puños y el casco se eleva. Cada ataque tiene su propio arco de descarga y recogida. Al revisar ambos perfiles, comprobar que las manos conservan su separación y que el visor acompaña la frenada.

La hombrera del primer plano gira sobre el hombro con un recorrido menor que el del brazo. El recorte deja a la vista el paño al levantar la maza. En `tests/procession.gd`, `check_maul` reconstruye los cuatro segmentos desde los vértices dibujados. Comprueba la escala y el apoyo de la hombrera, la flexión de los dos brazales, ambos codos, el contacto de los guantes con el mango y la extensión máxima de cada pieza durante las 288 poses. La revisión conserva la tabla de tiempos y el alcance de cada golpe.

Revisión de cel shading y maza pendiente de aprobación. La banda U=126 de `tinta.gdshader` separa los planos fríos del hierro, el granate y el ocre de las llaves sin modificar el atlas compartido. Comparar con `Lancero26_v3_escala.png` y `Acolito29_articulado_1.png`. En `procession_skin.gd` la cabeza y la distancia del puño superior a la punta miden 1,66 veces el original del atlas. El mango se prolonga bajo el segundo guante. Los dos agarres comparten la transformación rígida del arma.

Marcha como la del Porteador, sin pasar a carrera. Se aplica el 72 % de la velocidad base de marcha y el 69 % de la de persecución. El ciclo cubre 0,78 alturas y la fase depende de la distancia recorrida. Aceleración en 610 ms y frenada desde velocidad punta en 310 ms. Las botas pasan bajo la cadera, la rodilla trasera gana recorrido al cruzar el faldón y los puños siguen al pecho con retraso.

**Maza a dos manos.** Los seis ataques se resuelven por giro. La pierna impulsa la cadera, los brazos arrastran el mango y la cabeza de hierro continúa por inercia después del contacto. En `RUSH` la carrera acerca al Carcelero y termina en un mazazo diagonal de unos 141° con estela curva. Evitar cualquier estocada, incluso al cerrar distancia. En `RISE` las púas parten cerca de la losa y suben al enderezarse el torso. `check_maul` mide el giro entre carga y contacto y exige más de 1,55 rad en las bajadas y más de 1,10 rad en sentido contrario en el ascendente. Revisión visual pendiente de aprobación.

La cadera retrocede durante la carga. El paso gana hasta 0,32 unidades en los dos mazazos verticales y 0,21 en los demás golpes de apoyo. El impulso se concentra en los últimos 190 ms del aviso. La embestida conserva su carrera. El alcance desde el eje del cuerpo es de 2,26 en `SLAM`, 2,27 en `CRUSH`, 2,01 en `RISE`, 2,28 en `LOW` y 2,36 en barrido y embestida. La prueba `check_maul` de `tests/procession.gd` verifica la altura de carga, el contacto bajo y las siete púas durante las 48 poses de cada ataque.

Ritmo 60/10/30 con las ventanas breves de contacto del proyecto. Tiempos medidos en Godot 4.8 sin adaptación ni pausa de impacto.

| Ataques | Aviso | Contacto | Recogida |
| --- | ---: | ---: | ---: |
| `SLAM`, `CRUSH` | 720 ms | 60 ms | 430 ms |
| `SWEEP`, `RUSH`, `RISE`, `LOW` | 650 ms | 60 ms | 390 ms |

Por petición de una maza más pesada se alargan aviso y recuperación respecto al intervalo habitual. La pose se sostiene entre el 48 % y el 60 % del aviso (86 o 78 ms). La descarga ocupa el último 40 % (288 o 260 ms). La zona de daño conserva sus 60 ms. `tests/rival_impact.gd` comprueba ambos ritmos sin cambiar los límites de los demás rivales.

Los seis golpes aplican pausa selectiva de 82 ms y desplazamiento direccional de cámara de 4 píxeles al acertar.

Se compararon los seis ataques hacia izquierda y derecha. El daño se limita a la fase activa y conserva el alcance físico independiente del arco visual. Pruebas aisladas del ID 28 con `procession.gd` y `rival_continuity.gd` sobre 288 poses y 30 transiciones. Los 144 cruces de `rival_turn.gd` cubren cuatro momentos por ataque y sentido a 30, 60 y 120 Hz. Pendiente de aprobación visual.

**Guardia a corta distancia · revisión pendiente de aprobación.** En el ascendente, el mango cruzaba el cuerpo antes de la descarga. El Carcelero ahora busca frenar a 1,94 unidades y permite acercarse hasta 1,56 entre apoyos en suelo llano. En guardia, la coraza cede hacia la pierna trasera y los codos se pliegan. Se conserva la escala de la maza. Se toma del Porteador la transferencia del apoyo, del Lancero la continuidad entre guantes y asta y del Patriarca la separación entre aviso y descarga.

La púa más adelantada de las siete limita el recorrido de los dos puños. A distancia mínima, la separación respecto al eje de la protagonista se mantuvo en unas 0,32 unidades o más hasta los últimos 50 ms de preparación. Al conectar fue de 0,08. La estela queda detrás del hierro y la chispa de daño nace sobre la púa. Durante una esquiva se conserva el lado anunciado. El roce en guardia y la recogida no dañan.

| Gesto | Impulso y frenada a corta distancia | Primer daño a 30 / 60 / 120 Hz |
|---|---|---|
| Mazazo | La pierna trasera lleva la cadera hacia delante. La mano superior baja el hierro desde el casco y el pomo frena el rebote. | 733 / 733 / 725 ms |
| Aplastamiento | El torso carga más atrás. Rodillas y codos absorben la caída sobre la losa. | 733 / 733 / 725 ms |
| Barrido | El pecho rota desde el costado alto. El guante inferior recoge el mango al pasar por la cintura. | 667 / 650 / 650 ms |
| Carga | El Carcelero planta el pie delantero para frenar la carrera. El hombro inicia la diagonal y el codo amortigua la salida. | 667 / 650 / 650 ms |
| Ascendente | Tras flexionar las rodillas, el Carcelero eleva la cadera y arrastra las púas desde el suelo. La mano inferior frena al elevar el casco. | 667 / 650 / 650 ms |
| Bajo | La rodilla delantera cede y baja el hombro. El codo recoge el arco rasante a la altura de los tobillos. | 667 / 650 / 650 ms |

Se mantiene la variante pesada del ritmo 60/10/30 de la tabla anterior. Los tiempos se cuentan desde el inicio del ataque sin demora adaptativa. En Godot 4.8 se revisaron las seis secuencias en ambos sentidos, con y sin efectos, y la vista del libro. En 12 desvíos y 12 rodadas se conservaron los puntos de vida. La rodada permite cruzar el arma mientras dura la evasión. En `tests/jailer_space.gd` pasaron 162 secuencias a 30, 60 y 120 Hz, incluidas las siete púas, el borde exterior, fallos, entrada con puños y daga y cruce a la espalda. Pasaron también `rival_contact`, `rival_impact`, `rival_turn`, `combat_poses` y `rival_ai`. La prueba de virotes de `procession` requiere vida normal en la instancia de prueba.

En Apple M3, tres series de 3.840 pasos tras el calentamiento dieron una mediana de 0,576 ms antes y 0,567 ms después para actualizar al Carcelero y calcular su pose a 120 Hz. Medición sin dibujo de pantalla. Queda por valorar la distancia en partida con mando.

### Contacto de los siete enemigos

Para los golpes del jugador, medir hasta la superficie de la criatura con `Game.body_extent`. Revisar altura de la cabeza, perfil, salto y orientación al cruzar el apoyo. Los disparos terminan en la piel. El arma, los pañuelos y la cola quedan fuera del volumen vulnerable.

Medir desde el origen del rival hasta la punta del arma, incisivo o garra en el fotograma de contacto. `span` mide esa extensión y `reach` incluye el desplazamiento. `contact_margin` representa la distancia entre el centro del jugador y el borde que puede rozar el golpe. La IA sigue decidiendo con el alcance del gesto.

| Perfil | Margen horizontal en unidades |
|---|---|
| Roedor | 0,10 |
| Ratero | 0,13 |
| Homúnculo | 0,17 en golpes físicos |
| Ambos lobos | 0,18 en golpes físicos |
| Vigía y Centinela | 0,18 en estocada, barrido y corte. 0,17 en los demás |
| Otros perfiles | 0,08 en golpes directos |

El Ratero acompaña la daga con el hombro y el Roedor adelanta los incisivos. `melee_limit` recoge el extremo de la zona junto al filo o la pinza. Un ascendente deja de alcanzar lejos cuando la hoja sube. Conservar los huecos bajo las pinzas, el interior del salto y las zonas seguras de rayos y grietas. Medir la altura de cada mordida y zarpazo en cada tamaño. Probar ambos lados, esquiva, espalda, blanco quieto y salto justo por encima con `tests/rival_contact.gd` y `tests/rival_patterns.gd`. Grabar a escala de sala para distinguir un roce de un golpe en el aire.

### Giro animado obligatorio para todo el bestiario

Al cambiar de izquierda a derecha o de derecha a izquierda, la criatura frena, carga el apoyo, cruza el eje y recupera su postura. Evitar invertir la imagen completa en un fotograma. Conservar diseño, proporciones, equipo, postura de reposo y paleta aprobados. Comprobar los dos sentidos y la vuelta a medio giro.

- **Referencia de ritmo**. El Roedor pasa de perfil a tres cuartos, casi de frente y de frente antes de salir por los mismos ángulos. La cola conserva el impulso. MFU sirve de referencia para separar la orientación de cara, torso, brazos y prendas.
- **Reposo de los esqueletos**. En `scripts/guard_skin.gd` el Vigía cede sobre la rodilla y descuelga muñeca y mandíbula. El Centinela desplaza el peso y corrige la guardia. La tela responde más tarde. El libro usa el mismo ciclo y el combate atenúa el gesto al salir del reposo. Verificar siete segundos con `tests/skeleton_guards.gd`.
- **Vigía y Centinela**. Conservar durante todo el giro las piezas originales del cráneo y la mandíbula de cada rango. Las vistas alternativas cambiaban la silueta, las grietas y los dientes. En `scripts/guard_skin.gd`, la pelvis alinea el centro del cráneo con el eje de giro y la nuca inclina la cabeza. La mandíbula sigue articulada en la misma bisagra. Comprobar la textura, las proporciones y el desplazamiento del cráneo al cruzar el eje en ambos sentidos.
- **Combate**. Separar el giro visual de la elección del objetivo. En los siete modelos, fijar el lado desde la carga hasta el final de la ventana activa. Durante la recuperación, girar si el objetivo sigue detrás. Compartir los tiempos de `Tactics.TURN_SECONDS` con la IA para que un golpe nuevo o una parada esperen al apoyo. Probar con `tests/rival_turn.gd` los dos perfiles y cuatro momentos del cruce por ataque a 30, 60 y 120 Hz. Revisar reposo → ataque → reposo, ataque → ataque y parada → réplica a velocidad real y lenta. La pose alcanzada proporciona el inicio del enlace siguiente.

### Giros aprobados del Ratero y el Homúnculo

[Vídeo de referencia · ID 0 y 3 · 1280 × 720 · 60 FPS](docs/enemigos/Giros-00-03-200ms.mp4). Desde el inicio se ven los dos en marcha. A los 3,67 s empieza el cruce durante el ataque del Homúnculo y a los 5,43 s el del Ratero.

- **Ritmo.** De perfil a perfil en 200 ms, con el frente a los 100 ms. Son 6, 12 o 24 intervalos a 30, 60 o 120 Hz. Usar `Read.turn_duration` en [tácticas](scripts/rival_tactics.gd) y [movimiento](scripts/rival_motion.gd). La carrera no añade tiempo a estos dos giros. Si la presa vuelve a cruzar, invertir desde el ángulo alcanzado.
- **Montaje.** [Cuatro vistas intermedias](scripts/rival_turn_art.gd) de cuerpo entero por personaje. Elegir una por fotograma según el ángulo y compartir la malla con la sombra. Los fundidos hacían titilar las extremidades. En el frente, compensar la inversión para mantener ojos, pliegues y arma en su sitio. Enlazar las plantas con la zancada real.
- **Ratero.** Mantener las piernas separadas, la espalda inclinada y la daga recogida. Vigilar la trayectoria del ojo al salir del frente. Comparar capucha y pañuelo bajo la misma luz que el perfil.
- **Homúnculo.** Al cruzar la presa durante la tijera, la salida del giro recuperaba la extensión del ataque anterior y parecía un segundo golpe. Después de la ventana activa, `claw_return` lleva los brazos a `Homunculus.GUARD` y guarda esa postura. Evitar una segunda flexión del codo. Al recuperar el perfil deben quedar bajas las garras y estable la nuca.
- **Revisión.** Ver la toma a velocidad real y avanzar cuadro a cuadro desde el último contacto hasta el primer paso. Repetir hacia ambos lados, en marcha y tras un fallo. [La prueba de giros](tests/rival_turn.gd) cubre los siete enemigos a tres frecuencias, incluidos 336 cruces por frecuencia. Comprobar también las pausas de impacto y la reaparición en cámara.

### Movimiento secundario obligatorio

Antes de animar, identificar qué parte impulsa el gesto, cuál sostiene el peso, dónde se fija cada elemento y qué extremo queda libre. Anotar cómo reaccionan al reposo, paso, carrera, frenada, giro, ataque, impacto y recuperación.

- En tela, mantener la costura en su anclaje. El borde de una bufanda sigue al cuello con retraso. El bajo de una falda responde al paso y los jirones vuelven a descansar en tiempos distintos. Conservar el impulso entre acciones y congelarlo durante la pausa de impacto.
- En cuerpos sin prendas, buscar el equivalente anatómico. En el Homúnculo son cuello, mandíbula, dedos y garras. En el Ratero, orejas, capucha, faja y daga. En el Roedor, lomo, orejas, mandíbula y cola. Elegir movimientos que expliquen el peso y la intención. Evitar que todo oscile al mismo ritmo.
- En los esqueletos, el hombro inicia el corte, el codo alza el arma y la muñeca guía el filo. Reservar el arco alto para tajos y remates. Mantener bajas las entradas de tobillo. Al enlazar, amortiguar la salida del brazo y la cadera sin retrasar el contacto. La capa del Centinela tarda más en asentarse que el pañuelo verde oscuro del Vigía.
- **Pruebas**. `tests/rival_turn.gd` recorre ambos sentidos a 30, 60 y 120 Hz en los siete modelos. `tests/skeleton_guards.gd` comprueba longitud del arma y alcance. Verificar además en pantalla que el giro no sustituye al personaje por otra pose de cuerpo entero.

### Cel shading obligatorio para todo el bestiario

El Ratero V5 con el color corregido es la referencia de acabado. Los tres enemigos de la tabla ya usan este tratamiento. Aplicarlo al resto conforme se apruebe cada diseño. **La paleta se puede rediseñar por completo.** Elegir tonos, saturación, contraste y distribución de luces según la identidad de la criatura y su entorno. La petición de mantener los HEX exactos se limitó a la prueba de cel shading del Goblin. Sólo se aplica si se pide expresamente para el encargo actual.

1. **Separar materiales.** Explorar colores para piel, tela, pelo, cuero, metal y detalles luminosos. Probar cómo se distinguen los materiales entre sí y del fondo a escala de juego.
2. **Dibujar los planos.** Dar a cada material una base plana y una sombra de borde definido que siga la forma. Reservar un tercer tono para separar volúmenes o marcar el filo, el esmalte o el brillo del ojo. Evitar el ruido de pincel y los degradados extensos. Conservar los detalles finos de expresión.
3. **Comparar la superficie de cada tono.** Comparar las propuestas sobre un fondo común. Ajustar el área de cada tono hasta que se distingan la silueta, la expresión y el origen del peligro.
4. **Validar en Godot.** En un cambio de color, conservar dimensiones, transparencia, pivotes y recortes. Comprobar perfil, giro, ataque, sombra, aparición, disolución y bestiario. Revisar a escala real y en movimiento antes de aprobar.

| Modelo | Decisión de color de esta versión | Qué evitar |
|---|---|---|
| Ratero | Faja granate con base `#623C3C`, pliegue `#5A3839` y sombra `#432B2C`. Separar la bolsa de cuero y la piel ceniza. | Extender `#683E40` por toda la faja la hacía parecer demasiado roja. |
| Roedor | Agrupar el pelo en mechones. Mantener el lomo cálido, los flancos violáceos y los incisivos claros. Comparar el perfil con las tres vistas del giro. | Un cambio de luz al girar o una sombra que oculte el cierre de los dientes. |
| Homúnculo | Conservar el violeta sobre el ojo rojo. La sombra estrecha del párpado, el interior oscuro de la boca y las garras contrastadas dan el gesto siniestro. | Una mancha negra que cubra la frente o impida distinguir la dirección de la mirada. |

### Antes de abrir el siguiente enemigo

**Trabajar en un solo enemigo cuando el equipo lo indique.** Empezar por los apartados 13 y 14. Elegir la referencia que mejor explique su anatomía y otra que ayude a resolver un problema concreto. Guardar una captura del original en la sala y anotar tres rasgos que deben conservarse.

1. **Primera entrega · Arte.** Comparar la propuesta con el original, BETA MFU y, para EVA, únicamente `eva full body (2).png`. Mostrarla junto a la protagonista a escala jugable. Esperar la aprobación del diseño antes de modificar animaciones, ataques o IA.
2. **Segunda entrega · Movimiento y combate.** Completar la ficha corporal. Revisar primero reposo, desplazamiento y giro. Después coreografiar los ataques y comprobar el alcance, la defensa y la respuesta del entorno en el juego.
3. **Cierre · Referencia aprobada.** Tras la aprobación en movimiento, registrar el resultado, los descartes útiles y la prueba que detectaría cada fallo. Actualizar el contador y la comparación. Los otros 50 enemigos quedan pendientes de indicación.

**Mapa de la guía.** Los apartados 1 a 10 reúnen el trabajo del Homúnculo, el 11 recoge al Ratero y el 12 al Roedor. El 13 explica cómo trasladar sus soluciones a otras anatomías. El 14 es la ficha de trabajo.

### Homúnculo

**Enemigo base · ID 3 · 6 ataques · 3 admiten parry · 3 exigen evasión o posición segura**

Esta ficha reúne las decisiones tomadas desde la revisión artística del Homúnculo hasta el último ajuste de fluidez. El objetivo para los 56 enemigos es que el jugador pueda leer en el cuerpo qué prepara el rival, de dónde saldrá el peligro, cómo defenderse y cuándo responder.

## Del dibujo antiguo al resultado aprobado

El Homúnculo antiguo ya tenía crestas, garras, ojos rojos, una gema y seis movimientos. La primera imagen del atlas mostraba un monstruo alto, con los brazos colgando casi en paralelo. A la escala del combate, la cara y las manos competían con el contorno del cuerpo. Además, varios ataques se leían como variaciones de un mismo zarpazo. La transformación tuvo dos partes decisivas. **Primero cambiamos cómo se veía la criatura quieta. Después cambiamos qué hacía con cada parte de su cuerpo.**

### Qué cambió a simple vista

| Mirar | Antes | Resultado que aprobamos |
|---|---|---|
| Silueta | Peso alto, manos bajas y cercanas entre sí. | Espalda arqueada, cuello hacia delante, piernas flexionadas y espacio entre las garras. Parece capaz de saltar. |
| Cabeza | La cresta dominaba el perfil y el rostro ocupaba poco espacio. | El ojo carmesí, el hocico y el recorte de los dientes orientan la mirada hacia la víctima. |
| Cuerpo | Predominaban masas grises oscuras. | Planos violetas profundos, sombras recortadas, músculos y antebrazos más claros. La mano trasera queda en segundo plano. |
| Manos | Las uñas se perdían entre los brazos y las piernas. | Dedos separados y uñas largas con curvas distintas. Se distingue qué mano amenaza y cuál protege. |
| Centro de atención | La gema y el ojo eran detalles pequeños del diseño. | Cada uno anuncia una acción diferente. La gema prepara el ataque bilateral y el ojo concentra el disparo. |
| Actitud | El dibujo de partida comunicaba principalmente tamaño y ferocidad. | La pose, el acecho, la pausa y el retroceso cuentan qué piensa hacer, incluso sin partículas. |

La comparación visual es una lectura de los dibujos y las capturas. El atlas anterior ya tenía animación y articulaciones. Se mantuvo la base que funcionaba y se sustituyó el arte visible, la coreografía y el comportamiento que dependía de cada ataque.

### Orden de trabajo que seguimos en este chat

| Paso | Qué hicimos con el Homúnculo | Cómo decidir si el siguiente enemigo está listo para avanzar |
|---|---|---|
| 01 · Observar | Estudiamos cómo anticipan, ejecutan y recuperan sus golpes los referentes 2D. Elegimos un único enemigo piloto. | Poder describir dos o tres cualidades de movimiento que le beneficiarían. |
| 02 · Conservar | Identificamos qué debía sobrevivir al cambio de arte. En este caso, la cresta, las garras, la gema, la boca y la forma de acechar. | Reconocer al personaje por su silueta y sus rasgos propios. |
| 03 · Redibujar | Trabajamos una ilustración anime de cuerpo completo con BETA MFU y la referencia concreta de EVA. Ajustamos pose, proporciones, anatomía, contrastes y expresión. | Aprobar el dibujo quieto, ampliado y a tamaño de juego, antes de cambiar el combate. |
| 04 · Articular | Separamos las partes móviles, colocamos pivotes y conectamos el nuevo dibujo al esqueleto. | Girar, agachar y estirar al personaje sin abrir huecos ni deformar sus rasgos. |
| 05 · Dar vida | Animamos respiración, mirada, mandíbula, manos, gesto de alerta y pequeñas reacciones. | Distinguir reposo, peligro y cansancio sin mostrar ningún ataque. |
| 06 · Replantear los golpes | La primera mejora de animación seguía dejando ataques genéricos. Rehicimos los seis a partir de las capacidades de la criatura. | Identificar una función, un origen corporal y una respuesta del jugador para cada acción. |
| 07 · Corregir el peso | Repetimos el salto en varias pasadas. Corregimos el cuello, los brazos, el apoyo, la pausa, el vuelo y la caída. | Poder congelar el despegue, el punto más alto y el impacto y entender dónde está el peso. |
| 08 · Dar origen a la energía | Rehicimos el ojo, el pulso del pecho, los dos proyectiles y el desgarro desde las uñas. | Seguir cada efecto desde la parte del cuerpo que lo crea hasta la superficie que toca. |
| 09 · Limpiar | Redujimos la subida de cabeza después de ver la grabación. Integramos las fracturas en el piso y retiramos rocas y líneas superpuestas. | Ver al rival y la zona peligrosa con claridad en el escenario real. |
| 10 · Definir defensas | Separamos contacto físico, energía y suelo. Lo probamos con parry normal, perfecto, choque simultáneo y esquiva. | La reacción esperada coincide con lo que muestra la animación. |
| 11 · Revisar el desplazamiento | Comparamos carrera, frenada y retirada. Corregimos dos errores de mezcla que anulaban la transferencia de peso. | Distinguir persecución y retirada en la misma silueta. |
| 12 · Pulir cada impacto | Medimos el movimiento de ojo y garra, corregimos el reloj de contacto e interpolamos las poses. Grabamos el antes y el después. | Revisar a velocidad real y lenta, en ambos sentidos, y conservar las partes ya aprobadas. |

**La lección principal para los demás enemigos.** Si un rival se distingue por una maza, una máscara o unas alas, el primer trabajo es decidir cómo se ve ese rasgo a distancia y qué acciones permite. Una maza puede arrastrar el hombro y exigir recuperación. Unas alas pueden plegarse antes de impulsarlo. Estos son ejemplos para diseñar en el futuro. Las garras, la paleta violeta, el láser y los seis ataques pertenecen al Homúnculo.

## 1. Dirección artística e identidad

- Se trabajó primero el diseño y después la animación, los ataques y la respuesta del escenario. Se mantuvo la identidad del enemigo base.
- Se tomó como guía de estilo a BETA MFU y, para EVA, exclusivamente la imagen indicada por el equipo, `eva full body (2).png`. El objetivo fue un acabado anime coherente con las protagonistas.
- Se conservó la silueta encorvada, con cabeza proyectada hacia delante, crestas largas, brazos desproporcionados, espalda arqueada, piernas flexionadas, mandíbula dentada y garras de gran tamaño.
- Separar los planos con sombras violetas, línea fina del color del material y zonas claras en las extremidades. Mantener la profundidad entre ambas manos. El ojo y la gema carmesí concentran los acentos de luz.
- [Homunculo_Enemigo_v1.png](art/conceptos/Homunculo_Enemigo_v1.png) contiene la ilustración cel shading que eligió el equipo, con reflejos angulares en las dos crestas y cortes de sombra en el pecho. En la primera prueba se aplanaron los tonos de la textura antigua y se perdieron esas formas. Para conservarlas, integrar la ilustración elegida y adaptar los recortes de la malla a sus contornos.
- En la sala y en el libro se usa un tinte base neutro. La banda U=36 de `scripts/tinta.gdshader` recupera el violeta en las sombras y aclara ligeramente la órbita. Atenuar sólo los reflejos claros de las crestas por encima del ojo y conservar el brillo de los dientes y la gema. La ilustración ya define los planos de sombra. Aplicar otra vez el sombreado general de enemigos oscurecía demasiado el pecho y el rostro. El escenario sigue aportando su luz. Al revisar el resultado, comparar en la misma pose el ojo, la apertura de las fauces, la posición de la gema y las tres uñas de cada mano.
- De Silksong se tomó como criterio la lectura previa de la intención, de Ori el peso y la continuidad entre movimientos, y de Castlevania la diferenciación entre patrones y zonas de peligro. Son criterios de evaluación usados en esta revisión.

## 2. Anatomía, montaje y expresión

**Integración nueva**

- Se separó la ilustración en piezas de cabeza, cuello, mandíbula, tronco, cadera, muslos, piernas, pies, brazos, manos y dedos. Se preparó una malla reutilizable por esqueleto.
- Se colocaron las piezas entre articulaciones reales. La distancia entre dos articulaciones regula el largo de la pieza y conserva su grosor.
- Se corrigió la separación de la cabeza en las poses extremas. La base del cuello sigue el eje entre las caderas y el hombro. Una pieza rígida se solapa con el pecho y el cráneo. La nuca conserva su distancia a la base del cuello y el ojo gira con el cráneo alrededor de la nuca.
- Se separó el giro del cráneo del movimiento del pecho. El cuello compensa la inclinación durante la marcha y acompaña el golpe.
- Se articuló la mandíbula para respirar, abrir las fauces y cerrarlas. La mordida tiene apertura adicional. Los dientes visibles acompañan la mandíbula.
- Se anclaron al dibujo el ojo, la articulación de la mandíbula y la gema. El brillo y el origen de la energía siguen la pose animada.
- El ojo se enciende al preparar ataques. La gema palpita en reposo y gana protagonismo en Sístole, donde se reduce el brillo ocular.
- Se añadieron movimientos secundarios en las piezas sueltas de la cintura. El dibujo y la sombra comparten pose para mantener la silueta y los apoyos.

**Base existente que se conservó y se conectó al nuevo arte**

- Cada mano tiene tres dedos. La carne flexiona desde el nudillo y cada uña gira desde la raíz como pieza rígida. La muñeca del fondo y el pulgar tienen comportamiento propio.
- Los dedos responden mediante muelles con pasos de integración de hasta 1/240 s. Se abren, tensan, arrastran, cierran o quedan flojos según el gesto y reaccionan a la velocidad del brazo.
- Se usaron las puntas animadas para las estelas y la proximidad al suelo. El codo corrige la altura de la muñeca para mantener las uñas sobre la losa. En la última revisión se suavizó la extensión casi vertical que provocaba un tirón.
- Se conservaron los gestos de guardia, amago, impacto, pérdida de fuerza, aturdimiento y recuperación. Esta revisión no incorporó una muerte nueva.

## 3. Reposo, actitud y desplazamiento

1. **Reposo.** Respiración con desfase entre hombros, codos y dedos. Una mano tantea la distancia y la otra queda preparada. Hay pequeños gestos de escucha y tensión.
2. **Altura de la cabeza.** Usar la misma articulación en reposo, avance, carrera, retirada, frenada y ataques. Antes el ojo determinaba la altura del cráneo y la nuca se deformaba para alcanzarlo. Ahora el cuello absorbe parte de la oscilación del paso y acompaña la inclinación durante la carga. El cráneo gira desde la nuca, la mandíbula desde su propia bisagra. Revisar la miniatura y la ficha al mismo instante. En cada ataque comprobar la longitud del cuello, el contorno de la nuca y el origen del rayo en el ojo, además de la trayectoria de la mirada.
3. **Alerta.** Al detectar al jugador, adelanta las garras y adopta una guardia de depredador. La transición se mezcla con la postura previa.
4. **Acecho.** Puede medir distancia, acercarse despacio, retroceder y volver a acelerar. La orientación del cuerpo comunica la intención. La velocidad base es 2,40 unidades por segundo. En corto usa el 89 % y en persecución alcanza 2,712. La marcha baja las rodillas y reduce el balanceo del tronco. La distancia recorrida determina la fase de los pies.
5. **Carrera.** El torso se inclina con el impulso, la pelvis acompaña cada apoyo y el brazo se opone a la pierna. El hombro inicia el movimiento, el codo sigue y las uñas llegan al final.
6. **Frenada.** Desde la velocidad máxima, frenar lleva unos 310 ms. Desde parado, alcanzar esa velocidad lleva unos 580 ms. Se conserva la fase de la pisada al enlazar carrera, parada y golpe. Los pies vuelven a la guardia mientras el cuerpo absorbe el impulso.
7. **Retroceso.** Se corrigió un cálculo que confundía dos valores negativos con una persecución. Al retirarse, el peso va atrás y las garras quedan bajas. Reducir el arco del paso y cambiar progresivamente el desfase del codo y las uñas al invertir la marcha. Sumar otra elevación a la guardia levantaba los dos brazos hasta el pecho. En retroceso sostenido con la presa a la vista, comprobar que ambas muñecas quedan bajo la mitad del cuerpo y que las uñas despejan la losa. Al detenerse, recuperar la guardia.
8. **Fatiga.** El jadeo se suma a la postura. Antes sustituía el cálculo de la zancada incluso en un personaje descansado. Se conserva la respiración más intensa al estar malherido y después de una serie.
9. **Enlaces.** Se comprobaron los giros, cruces del jugador, entradas desde carrera, interrupciones y recuperación para evitar cambios repentinos de postura.

## 4. Sustitución completa del repertorio

Se conservaron los identificadores compartidos por el bestiario para mantener la compatibilidad. El Homúnculo recibió seis coreografías, zonas de daño, efectos y decisiones de uso propias.

| Acción anterior | Ataque actual | Preparación | Fase activa | Recuperación | Parry |
|---|---|---:|---:|---:|---|
| Tajo diagonal · SWEEP | Mordida · BITE | 540 ms | 105 ms | 570 ms | Sí |
| Salto · POUNCE | Cepo aéreo · PIN | 1.210 ms | 135 ms | 880 ms | Sí |
| Zarpazo bajo · LOW | Desgarro del suelo · RIFT | 710 ms | 380 ms | 620 ms | No |
| Gancho · RISE | Pinza ascendente · SCISSORS | 560 ms | 140 ms | 700 ms | Sí |
| Aplastamiento · SLAM | Sístole · HEART | 1.120 ms | 480 ms | 1.030 ms | No |
| Embestida · RUSH | Mirada perforante · GAZE | 1.030 ms | 460 ms | 870 ms | No |

Son tiempos base. La IA puede demorar la descarga o acortar la recuperación al enlazar una serie. En los ataques de propagación, el peligro llega a cada posición en un instante diferente. Las distancias siguientes se expresan en unidades del juego y se miden desde el apoyo del enemigo, en la dirección del ataque salvo donde se indica.

### 4.1. Mordida

- Retrae el pecho y abre los brazos para despejar la mandíbula. El cuello adelanta el cráneo y las fauces se cierran con dos filos opuestos.
- El ojo deja un rastro breve. El destello final cae en la boca. Se afinó el frenado para que la cabeza no se detenga de golpe.
- Cubre de 0,05 a 1,63 por delante, hasta 1,29 de altura. El avance físico puede añadir hasta 0,69 antes del contacto.
- **Respuesta.** Parry frontal, esquiva o retroceso antes del cierre. Puede castigar a quien rueda a su espalda si ha logrado reorientarse antes del compromiso.

### 4.2. Cepo aéreo

- Sustituyó el salto de aspecto flotante por una secuencia de contramovimiento, flexión, retención, extensión, vuelo, caída y absorción del peso.
- La preparación base reserva unos 730 ms en tierra y 480 ms de vuelo. La breve retención ocurre con los pies apoyados. Si duda, prolonga el apoyo.
- Lleva el brazo cercano atrás, adelanta el otro, impulsa el cuerpo con la pierna trasera y levanta primero la rodilla delantera. Las dos piernas se recogen y se extienden en momentos distintos.
- Se sincronizaron brazos, tronco, pies y estelas con el despegue real. El avance queda fijado al abandonar el suelo. La altura sigue una parábola de 1,05, con avance máximo de 1,70.
- Las garras se abren en vuelo, caen sobre el área marcada y cierran el cepo. Las piernas flexionan al recibir el peso. El polvo del despegue permanece en el origen y el impacto deja una rotura localizada.
- El golpe cubre de 0,78 a 1,77 desde la posición de aterrizaje, hasta 1,64 de altura.
- **Respuesta.** Parry en el cierre o abandonar la zona tras el despegue. El vuelo sirve de aviso.

### 4.3. Desgarro del suelo

- La garra se carga, desciende y araña la losa. La energía conecta la punta de la uña con el punto de contacto. Una cresta baja viaja por el piso y arrastra chispas.
- El centro de la onda va de 0,76 a 3,06, con radio 0,36. El recorrido total afectado va de 0,40 a 3,42, hasta 0,49 de altura.
- El cálculo de daño considera el espacio barrido entre dos actualizaciones de física. La losa se abre a medida que llega el frente.
- Queda una fractura continua en toda la línea. Se eliminaron la hilera de rocas, las esquirlas añadidas y el trazo negro superpuesto.
- **Respuesta.** Saltar cuando llegue la onda, esquivar o salir del recorrido. Atraviesa el parry.

### 4.4. Pinza ascendente

- Una garra espera arriba y la otra se arma abajo. El torso carga la subida y los brazos cierran en sentidos opuestos. Las estelas de ambas manos muestran el cruce.
- Se suavizó el arco de elevación, se retrasó el gesto de las uñas respecto al hombro y se redondeó la frenada.
- Cubre de 0,12 a 1,83 por delante, hasta 2,52 de altura. Avanza hasta 0,39. En la zona cercana, antes de 1,34, deja libre la franja baja hasta 0,19 de altura.
- **Respuesta.** Parry frontal, esquiva, salir del arco o aprovechar el hueco bajo cercano. Es la respuesta principal ante saltos previsibles.

### 4.5. Sístole

- El monstruo recoge los brazos alrededor de la gema. Dos pulsaciones preparan la salida. El pecho se abre y las manos acompañan la separación de la energía.
- Dos proyectiles nacen en el pecho y describen arcos simétricos hacia ambos lados. Sus colas siguen la curva. Al separarse dejan de seguir el retroceso del torso.
- El suelo anticipa los bordes. Al tocarlo, la energía se abre por las losas y dos filos curvos ascienden y se cierran en cada lado. Se afinó la apertura de los brazos y la disipación.
- Los centros están a 2,23 a izquierda y derecha. Cada banda peligrosa va de 1,52 a 2,94 del centro y alcanza 1,70 de altura. El peligro se activa entre el 17 % y el 71 % de la fase activa, aproximadamente de 82 a 341 ms después de iniciarse esa fase.
- Quedan dos roturas separadas. El corredor central permanece sin fractura causada por esta habilidad. Se retiraron las rocas y las líneas negras añadidas.
- **Respuesta.** Acercarse al núcleo, salir de ambas bandas o esquivar el estallido. Los proyectiles en vuelo anticipan la zona de daño. No admite parry.

### 4.6. Mirada perforante

- Oculta el ojo tras la muñeca, descubre la cara, concentra partículas hacia la pupila, contrae el foco y dispara un único rayo. Durante la carga las partículas convergen en el ojo y ningún proyectil se adelanta al haz.
- La descarga nace en el ojo animado y se mantiene alineada con él. Tiene núcleo claro, bordes carmesí, pulsos de luz, estelas laterales y dispersión en el extremo.
- El cuello absorbe el retroceso. Al agotarse la emisión, la cola se afila, se despega del ojo y libera primero la distancia corta. Se eliminaron las vibraciones excesivas y el corte plano.
- El alcance frontal va de 1,06 a 4,72, hasta 1,21 de altura. El frente completa su recorrido en el 43 % de la fase activa, la cola sale en el 57 % y termina en el 92 %. Equivale a unos 198, 262 y 423 ms desde el comienzo de la descarga.
- **Respuesta.** Cruzar a su espalda durante la carga, superar la altura, salir del alcance o esquivar el frente. El aviso no hace daño. Atraviesa el parry y no rompe el suelo.

### Cómo reconocer los seis ataques antes del impacto

Revisar la preparación sin destellos ni estelas. Congelar la imagen antes de la descarga y predecir la dirección del peligro. Estas diferencias importan especialmente cuando dos acciones comparten duración o parte del cuerpo.

| Ataque | Qué decisión plantea al jugador | Qué debe seguir leyéndose al reproducirlo despacio |
|---|---|---|
| Mordida | Decidir pronto si ceder terreno o desviar a corta distancia. | Las manos despejan el espacio frente a la boca. El cuello sigue unido al pecho hasta el final de la frenada. |
| Cepo aéreo | Esperar a que fije el destino y aprovechar el vuelo para salir. | El peso baja antes de subir. La pierna empuja mientras todavía toca la losa. Al caer, la flexión recoge el peso y las garras cierran delante. |
| Desgarro | Calcular el salto según la distancia al frente. | La uña toca primero. Después avanzan juntos la cresta, el daño y la rotura. Una grieta que aparece entera de golpe delata el destino antes de tiempo. |
| Pinza ascendente | Evitar el salto automático ante una carga corta. | Durante los 560 ms de preparación, las manos a dos alturas anuncian el cruce vertical. Conservar el hueco bajo cercano. |
| Sístole | Reconocer que acercarse también puede ser una salida. | La dirección de las manos separa las dos trayectorias. La apertura de los filos marca el peligro. El centro permanece limpio incluso después del impacto. |
| Mirada perforante | Elegir entre cruzar durante la carga o sortear el frente a distancia. | La pupila anticipa la dirección. El haz acompaña el retroceso hasta soltarse. La cola deja pasar al jugador a medida que se retira. |

## 5. Fluidez y sincronización

- Se conservaron las 48 poses de referencia de cada acción. Son posiciones en una curva de animación, independientes de los FPS de pantalla. Se puede mostrar una pose intermedia en cualquier instante.
- Las poses parten de la guardia, alcanzan el contacto en la posición 23, cierran la fase activa en la 32 y vuelven a la guardia en la 47. El salto usa un reloj especial hasta tocar el suelo.
- Se distribuyó el esfuerzo por el cuerpo. La cadera inicia el gesto, el hombro arrastra el brazo, el codo sigue y la muñeca y las uñas terminan el arco.
- Se sustituyó la interpolación lineal de los ataques por curvas cúbicas con pendientes limitadas. Se conserva el recorrido entre claves y se evita que una articulación sobrepase su pose extrema.
- Se igualó la velocidad de entrada y salida del contacto en segundos reales. Se corrigió el tiempo sobrante del paso de física cuando la preparación termina entre dos cuadros.
- El salto usa la misma fase para cuerpo, pies y estela. La caída mantiene su impulso hasta tocar la losa y el cuerpo absorbe el impacto después.
- Las seis acciones dedican más tiempo a cargar el peso y recuperar la guardia. Las fases activas mantienen su duración. La mordida y la pinza desplazan el cuerpo durante los últimos 180 ms de preparación. El salto conserva la parábola y los 480 ms de vuelo.

| Gesto final antes del contacto | Duración | Imágenes aproximadas a 60 FPS |
|---|---:|---:|
| Mordida y Pinza | 165 ms | 10 |
| Desgarro | 175 ms | 11 |
| Sístole y Mirada | 195 ms | 12 |
| Cepo, último 24 % del vuelo | 115 ms | 7 |

Antes se usaba un tramo común de 115 ms para las descargas. El beneficio se aprecia especialmente en la mano que descubre el ojo, la apertura del pecho y el frenado del ataque ascendente.

## 6. Efectos, sonido y contacto con el escenario

- Se aprovecharon las estelas existentes y se asignaron por ataque. Cepo, Desgarro y Pinza siguen las uñas. Cepo y Pinza utilizan ambas manos. Mordida y Cepo también dejan una estela del ojo.
- Se conserva una historia breve de las puntas, con 20 muestras y 170 ms de vida de la estela. Las trayectorias discontinuas se cortan para evitar tajos falsos. Durante la pausa de impacto se congela el gesto.
- Se vincularon brasas, chispas y roces a la velocidad y la proximidad de la garra al piso. Los filos de luz se afinan en los extremos y se disipan.
- Los efectos de energía usan geometría animada, gradientes, frentes, colas, contracción y dispersión. Se redujeron las partículas que ocultaban la pose y los bordes dentados del brillo.
- Se conservaron los avisos del juego. El destello se concentra alrededor de 200 ms antes del contacto y el sonido de advertencia se activa unos 210 ms antes. Se asignaron sonidos existentes de garra, golpe pesado y magia según la acción.
- El piso usa el mismo sistema de huellas que los impactos pesados. Cepo deja una marca en la zona de cierre, Desgarro una superficie continua y Sístole dos áreas independientes. La fractura queda en el mundo aunque el enemigo se mueva.
- La duración nominal de una huella es de 16 s, incluidos los últimos 2,2 s de reparación. El sistema admite 12 huellas activas y puede cerrar antes las antiguas si se llena. La rotura es visual y conserva la colisión del suelo.
- Se retiraron los montones de piedra, fragmentos extra, ramas negras y línea oscura de los dos ataques terrestres. Se preservaron la textura natural de la losa rota, el breve calor del impacto y el polvo y gravilla propios del salto.

## 7. Combate y decisiones del enemigo

**Cambios de esta revisión**

- Se conectaron las seis acciones al sistema de decisiones. La selección considera alcance, altura, distancia mínima, repetición reciente y defensas observadas.
- La mordida gana prioridad cerca. El salto y la mirada cubren distancia. La mirada se favorece especialmente más allá de 3,2 unidades. La pinza responde al aire y Sístole evita lanzarse con el jugador dentro del centro seguro.
- Se adaptaron las continuaciones. Puede responder a un salto con la pinza, a una rodada con el desgarro o a un cruce por detrás con la mordida. Mirada y Sístole cierran la serie.
- El avance se ajusta durante la preparación dentro de los límites propios de cada ataque. Al despegar se fija el destino del salto. Los ataques comprometidos evitan perseguir de forma instantánea al jugador que cruza por detrás.
- El contacto usa la zona propia de cada movimiento y su altura. El rayo y la grieta comprueban cuándo alcanza el frente al jugador. El ataque bilateral espera a la apertura de los filos.
- La mordida, el cepo y la pinza permiten parry frontal. Mirada, Sístole y Desgarro lo atraviesan, incluso con precisión perfecta o durante la breve protección de un choque simultáneo. Un intento fallido no concede aturdimiento, recompensa ni contraataque.
- Se conservan la esquiva y la esquiva perfecta frente a los seis ataques. Entre las tres referencias aprobadas hay trece golpes físicos desviables y tres ataques que exigen evasión o posición segura. Clasificar cada acción futura según lo que realmente alcanza al jugador. El Desgarro empieza con una garra, pero lo que viaja hasta el jugador es la onda del suelo.

**Capacidades previas que se conservaron al adaptar la IA**

- Observa acciones visibles con una referencia de reacción de 170 ms. Reconoce curación, carga, salto, proximidad y ataques fallidos. No necesita consultar qué botón se pulsó.
- Mide distancia, se repliega cuando recibe presión, tiene memoria reciente del daño y puede castigar una apertura. Varía la elección y evita repetir siempre la última acción.
- Las series llegan hasta dos ataques en estado normal y hasta tres con la mitad de vida o menos. La recuperación de enlace puede bajar a 310 ms y la pausa a 90 ms. El último golpe deja una oportunidad de respuesta.
- Puede retener la carga entre 140 y 300 ms ante defensas repetidas. La advertencia sigue vinculada al contacto. Un desvío o rotura de postura puede cortar la serie.

## 8. Decisiones que descartamos después de verlas en movimiento

| Problema que señaló el equipo | Decisión final |
|---|---|
| El arte seguía sin encajar con la protagonista. | Aprobar primero el nuevo dibujo y comprobarlo en el juego. |
| Los ataques parecían variantes de un golpe genérico. | Dar a mandíbula, manos, ojo y gema usos diferentes. |
| La cabeza se separaba o subía demasiado. | Cuello articulado y amortiguación localizada en reposo. |
| El salto parecía suspendido y ambos pies se recogían juntos. | Retención en tierra, empuje trasero, piernas desfasadas y caída continua. |
| El rayo parecía una imagen fija o un disparo instantáneo. | Crear una carga visible, frente móvil, retroceso y cola que se extingue. |
| Los dos proyectiles parecían marcas que aparecían en el piso. | Mostrar su origen, arco, llegada, apertura y apagado. |
| El desgarro dejaba pequeños cráteres aislados. | Abrir una única superficie a lo largo de toda la trayectoria. |
| El suelo se reparaba al terminar el gesto. | Mantener la huella en el mundo con su propio reloj. |
| Las rocas y líneas añadidas ensuciaban el piso. | Dejar visible la fractura integrada en la textura. |
| Se podía desviar cualquier habilidad. | Clasificar la defensa por la naturaleza del golpe. |
| La retirada parecía una persecución y el cuerpo corría rígido. | Separar dirección y velocidad, sumar el jadeo y recuperar el balance del paso. |
| La mano se frenaba o aceleraba al cambiar de fase. | Mantener la continuidad de velocidad y conservar el tiempo entre cuadros. |

## 9. Qué transferir del Homúnculo al resto del bestiario

**Conservar como método**

1. Capturar al rival anterior y acordar qué rasgos lo hacen reconocible.
2. Aprobar primero su ilustración, su silueta jugable y su expresión.
3. Elegir las partes que cuentan la intención y darles articulaciones, peso y límites.
4. Definir cómo respira, mira, se acerca, duda, se retira, ataca y se recupera.
5. Diseñar cada golpe alrededor de una acción física o una fuente de energía reconocible. Darle un uso táctico y una respuesta justa.
6. Compartir el reloj entre gesto, señal, sonido, desplazamiento, efecto y contacto. Revisar la lectura a distancia real de juego.
7. Decidir qué altera el entorno y cuánto dura. Eliminar adornos que oculten la zona peligrosa.
8. Comparar capturas equivalentes y corregir únicamente lo que mejore el resultado. Revisar por separado las transiciones y la lógica de defensa.

**Decidir de nuevo por enemigo**

La postura, los colores, la cantidad de ataques, las articulaciones, la velocidad, los avisos, las distancias, las debilidades y el tipo de huella. Un rival sin ojos puede anticipar con el arma, las alas o la postura. Un rival pesado puede necesitar más tiempo para frenar. El criterio compartido es que el jugador entienda qué ha visto y por qué recibió o evitó el golpe.

## 10. Evidencia y mantenimiento

### Qué se comprobó durante el trabajo

| Prueba | Cobertura registrada |
|---|---|
| Reposo | Comparación de 600 poses del ojo y hombro. |
| Anatomía y animación | Apoyos, contacto con la losa, cuello, amplitud de brazos, dedos, estelas, guardia y fatiga. |
| Desplazamiento | Carrera, cambio de dirección, retroceso, detención y entrada al ataque, con salud normal y baja. |
| Coreografía | Recorrido creciente, continuidad de velocidad en el impacto, tiempo sobrante, arco de salto y caída de ambos proyectiles. |
| IA | Lectura, acecho, castigo, alcance y series a 30, 60 y 120 Hz. |
| Defensa | Los seis ataques a izquierda y derecha. Parry, choque simultáneo y evasión a 30, 60, 120 y 144 Hz. |
| Continuidad focalizada | 12 ejecuciones y 30 transiciones del Homúnculo. |
| Integración | 2.508 casos de impacto del conjunto del bestiario. La cifra incluye otros rivales. |
| Revisión visual | Grabaciones de Godot en fondo neutro y capilla, a velocidad normal y lenta. |

Los resultados corresponden a las revisiones realizadas. Cada cambio posterior necesita su propia comprobación. La prueba visual completa lo que los números no pueden decidir, como la claridad de una silueta o el carácter de un gesto.

### Dónde está cada parte en el proyecto

| Área | Archivos |
|---|---|
| Arte y montaje | `art/conceptos/Homunculo_Enemigo_v1.png`, `scripts/homunculus_skin.gd`, `scripts/rival_rig.gd` |
| Poses, desplazamiento y mezcla | `scripts/homunculus_motion.gd`, `scripts/rival_motion.gd`, `scripts/rival_stride.gd`, `scripts/rival_gait.gd`, `scripts/rival_footwork.gd` |
| Manos y estelas | `scripts/homunculus_grip.gd`, `scripts/homunculus_talons.gd`, `scripts/homunculus_smear.gd` |
| Ataques y efectos | `scripts/homunculus_hunt.gd`, `scripts/rival_art.gd`, `scripts/stage.gd` |
| IA, contacto y defensa | `scripts/homunculus_mind.gd`, `scripts/rival_tactics.gd`, `scripts/game.gd`, `scripts/duel.gd` |
| Piso y restauración | `scripts/impact_field.gd`, `scripts/impact_art.gd`, `scripts/impact.gdshaderinc` |
| Verificación | `tests/homunculus_motion.gd`, `tests/homunculus_mind.gd`, `tests/parry.gd`, `tests/impact_field.gd`, `tests/rival_continuity.gd` |

Para rastrear la evolución en Git, `c8d0d12` aporta el punto de comparación anterior, `49b8af1` contiene la integración del nuevo arte y el repertorio, `08f7eab` recoge el pulido posterior y `5f84194` registra el nombre actual de la ilustración. Estos cambios de proyecto incluyen también trabajo ajeno al Homúnculo.

## 11. Ratero de la Cripta · ID 0

**Goblin · Arte V5, tercera pasada de movimiento y combate aprobados.** El Ratero mide 1,72 unidades. Es un ladrón de tumbas que calcula cuándo entrar, muestra el filo tarde y necesita recuperar el equilibrio si falla. Conserva cinco ataques y los cinco admiten parry.

### Cómo llegamos a la V5

| Versión | Qué vimos | Decisión para la siguiente pasada |
|---|---|---|
| Original | Duende oliva, orejas largas, nariz ganchuda, capucha marrón, bolsa y daga curva. | Conservar el oficio, la especie y la silueta encorvada. |
| V1 | La anatomía ganó intención. El ojo encendido y la dentadura completa daban una expresión genérica. | Trabajar el gesto de la cara. |
| V2 | Ojo blanco grande, ceja humana, sonrisa y colmillo aislado. El equipo lo percibió infantil. | Eliminar la sonrisa y esconder la mirada. |
| V3 | Las arrugas y la cara modelada con sombras suaves chocaban con los planos grandes de la ropa. | Comparar el tratamiento de piel, telas y cara en el dibujo entero. |
| V4 | El acabado era más uniforme. Las proporciones y las botas aún recordaban a una caricatura. | Revisar las masas y la postura desde cero. |
| V5 | Cuerpo fibroso, brazos largos, dedos huesudos, capucha profunda y un ojo ámbar apenas visible. Piel ceniza, paños oscuros y faja granate. | El equipo aprobó esta versión. La daga invertida y la mano libre baja dirigen el movimiento. |

**Prueba de dirección artística.** Reducir el dibujo al tamaño de combate y tapar el rostro. Si el resto del cuerpo sigue contando una historia demasiado amable para la cripta, revisar proporciones, apoyos, desgaste y contraste. Mantener el tono adulto de fantasía oscura en todos los enemigos. El tratamiento concreto de la piel y los colores pertenece a cada criatura.

### Movimiento y lectura

- Durante el acecho, la mano libre busca el suelo, el pecho oscila poco y el ojo queda en la sombra. El puño y la hoja respiran juntos. Los dedos se cierran durante la preparación.
- Al correr, el brazo armado y la mano abierta se compensan. Los pies usan el sistema de apoyos del juego con una separación de reposo mayor. La capa y la faja responden con distinto giro al paso, el vuelo y la frenada.
- La malla articula la V5 por partes. La sombra y la disolución usan los mismos vértices. La hoja y la empuñadura se mueven como una sola pieza. El impacto conserva la pose del arma durante la pausa.
- Las curvas de 48 poses se interpolan entre claves. El filo tiene un canal angular propio para conservar el sentido del arco. La clave 23 marca la entrada en contacto y la 32 cierra la fase activa. La estela reconstruye el recorrido reciente de la punta en el espacio del hombro.
- La carga real lleva aviso sonoro y destello en el filo. La daga produce una estela fría y breve. El contacto levanta polvo. Ninguno de estos cinco golpes abre una fractura persistente en la losa.

### Segunda pasada de animación · V5

**Gesto propio.** El Homúnculo amenaza con las fauces. El Ratero se queda escuchando. Primero levanta la oreja, luego orienta el hocico y recoge la daga. El gesto de escucha es una animación de reposo. No añade detección de sonidos a la IA.

- **Rostro.** La mandíbula pivota bajo los dientes superiores. La respiración se vuelve más marcada tras un esfuerzo o con poca vida. El párpado cubre el brillo ámbar y la oreja se repliega durante la descarga. La expresión mantiene la tensión de la V5.
- **Apoyos.** Las botas se articulan desde los tobillos. El talón de atrás se recoge en el salto y la rodilla delantera sube para proteger el vientre. Al aterrizar se limita el descenso de la rodilla de atrás antes de tocar la losa.
- **Desplazamiento.** La pelvis se desplaza sobre el apoyo. Hombro, codo y muñeca invierten el sentido en momentos distintos. Al retirarse, el Ratero retrasa la cadera y recoge el arma. El extremo de la capa conserva el impulso del paso.
- **Ataques.** El revés abre el codo antes de acelerar. El desjarrete esconde el brazo antes de barrer. La estocada retiene la punta alineada con el objetivo. La caída alterna compresión, elevación y recepción. El gancho ascendente describe un arco de vuelta al costado. Se conservaron las ventanas de daño y parry.
- **Revisión ampliada.** Comprobar la boca abierta, la zona detrás de la oreja y la unión de tibia y bota. En esta pasada se corrigieron un recorte del mentón y una rodilla que descendía demasiado al caer. La prueba de reposo toma 480 muestras a 60 Hz en coordenadas relativas al ojo para distinguir los gestos faciales de la oscilación del cuerpo.

### Tercera pasada · Caminar con la daga recogida

En la segunda pasada, la mano libre bajaba hasta la losa al caminar y el brazo armado se plegaba sobre sí mismo al preparar el revés. En la tercera se revisó el paso lento al mismo tiempo que el golpe.

- **Proporciones en movimiento.** El brazo armado pasa de 0,553 a 0,462 alturas de personaje entre hombro y puño. El brazo libre pasa de 0,458 a 0,376 hasta la muñeca. Se conserva la ilustración V5. El codo libre queda cerca de las costillas y la muñeca sube al entrar en marcha.
- **Apoyo.** El ciclo de dos pasos lentos recorre 0,71 alturas en lugar de 0,60. La elevación del pie baja un 24 % a paso lento. La altura de la pelvis aumenta al pasar sobre el apoyo y el hombro opuesto sigue la separación real de las plantas. La velocidad de avance y la zancada máxima de carrera se conservan.
- **Golpe.** El hombro y la cadera aportan el avance que antes daban los brazos. El revés y la caída recuperan la daga por un arco más corto. Para no rozar la losa, el antebrazo gira alrededor del codo sin cambiar de longitud. Se mantienen los cinco tiempos de contacto y la defensa de cada golpe.
- **Prueba reutilizable.** Grabar un ciclo lento completo, con frenada y retirada, antes de juzgar la carrera. Medir ambas muñecas, la longitud del antebrazo y la distancia al filo al resolver el daño. Comparar las versiones con la misma velocidad, orientación y cámara.

### Cinco ataques de daga

Nombres de trabajo para reconocer los gestos en la grabación. Tiempos base en milisegundos. Las tres últimas columnas espaciales se expresan en unidades del juego y miden distancia al centro del jugador, altura máxima de sus pies y avance máximo del atacante.

| Gesto | Señal, acción y respuesta | Preparación | Activo | Salida | Alcance | Altura | Avance |
|---|---|---:|---:|---:|---:|---:|---:|
| Corte de revés · CUT | Recoge el codo y sube la muñeca. Cruza de arriba abajo. Parry al abrir el brazo o cruce tras el compromiso. | 430 | 110 | 390 | 1,60 | 1,20 | 0,68 |
| Desjarrete · LOW | Baja el pecho y esconde el filo atrás. Barre a la altura de las piernas. Se puede saltar o desviar. | 530 | 130 | 470 | 1,61 | 0,50 | 0,51 |
| Estocada de costilla · THRUST | Ofrece la mano vacía y alinea la punta junto al costado. Es el ataque de mayor alcance desde el apoyo final. Esquiva lateral o parry. | 470 | 95 | 460 | 1,91 | 1,18 | 0,84 |
| Caída de la cripta · POUNCE | Flexiona, despega, recoge los pies y cae con la punta inclinada. Cruzar por debajo tras el despegue o desviar al aterrizar. | 760 | 125 | 670 | 1,64 | 1,18 | 1,70 |
| Gancho ascendente · RISE | Carga junto a la rodilla y levanta el filo por delante de la cara. Castiga el salto. Retroceder o desviar desde el suelo. | 490 | 150 | 540 | 1,53 | 2,36 | 0,54 |

La preparación puede variar por el historial de defensas o un giro anticipado. La parte final de la descarga dura 130 ms. En el salto, los últimos 380 ms de la preparación corresponden al vuelo, con una altura máxima de 0,49 unidades. Los demás ataques fijan su orientación al llegar a 0,40 del reloj interno, antes del contacto en 0,655. La espalda queda fuera del área de daño. Cada golpe solo puede consumir un contacto.

### Por qué conservar cinco golpes con una sola daga

El Ratero puede cambiar de táctica sin cambiar de arma. Para distinguir los golpes, mirar primero el pecho, el codo y el apoyo. La punta confirma la dirección al salir. Esta lectura permite reaccionar incluso cuando la hoja se pierde un instante contra el fondo.

| Gesto | Función y contraste más importante | Qué revisar al fallar |
|---|---|---|
| Revés | Presiona de cerca. La muñeca alta anuncia el corte descendente y lo diferencia del gancho. | El hombro frena, el codo se pliega y la hoja vuelve cerca del cuerpo. Un círculo amplio al volver sugeriría un segundo ataque. |
| Desjarrete | Obliga a levantar los pies o desviar. El pecho bajo y el filo retrasado distinguen el barrido de una estocada. | La punta pasa junto a la losa. Vigilar que el antebrazo conserve su longitud durante el giro y que el polvo deje ver la bota. |
| Estocada | Castiga a quien se cura a media distancia. La mano libre ocupa el frente mientras la punta se alinea al costado. | El paso y el giro del torso dan alcance. Comprobar la distancia al filo en el primer contacto posible para evitar daño en el aire. |
| Caída | Cierra distancia y deja una oportunidad de castigo al cruzar bajo el salto. | Las rodillas amortiguan la recepción. La daga vuelve por el arco corto y la serie termina. La salida de 670 ms es la mayor de los cinco golpes. |
| Gancho | Cubre el aire que deja libre el desjarrete. El filo junto a la rodilla anticipa la subida frente a la cara. | La vuelta al costado deja libre la espalda. La trayectoria de regreso no debe producir otro contacto. |

El parry frontal se conserva en las cinco acciones porque siempre golpea la hoja. Incluso en la caída, la amenaza termina en la punta. El polvo de la recepción comunica peso sin insinuar una onda expansiva.

### Conducta y oportunidades

- Aprovecha las señales percibidas por su IA. Ante una cura intenta la estocada o el salto si caben a esa distancia. Ante un salto observado puede responder con el gancho. El tiempo de reacción de este rango es de 270 ms.
- Puede enlazar después de acertar. Un fallo, una evasión o la caída de la cripta cortan la serie. Al fallar busca más distancia durante la pausa si no está acorralado.
- Un fallo o una evasión prolongan la salida. Los tiempos de la tabla son la base y pueden cambiar al enlazar o al girarse durante la recuperación.
- El alcance se calcula con zonas de combate y una tolerancia para el cuerpo del jugador. La estocada anterior llegaba a 2,29 unidades y la hoja visible rondaba 1,70. El nuevo límite es 1,91. Comprobar la distancia en el primer instante de daño y en ambos sentidos.

### Comprobaciones y archivos

| Área | Referencia |
|---|---|
| Arte | Primera pose de `art/GoblinAnime.png` y `art/conceptos/Ratero_de_la_Cripta_Enemigo_v5.png` |
| Concepto y apoyos | `scripts/rival_concept.gd`, `scripts/rival_gait.gd` y `scripts/rival_footwork.gd` |
| Malla y postura | `scripts/ratero_skin.gd`, `scripts/rival_rig.gd` y `scripts/rival_stride.gd` |
| Trayectoria, reloj y estela | `scripts/ratero_motion.gd`, `scripts/rival_motion.gd`, `scripts/rival_repertoire.gd` y `scripts/rival_art.gd` |
| Decisión y contacto | `scripts/rival_mind.gd`, `scripts/rival_tactics.gd` y `scripts/game.gd` |
| Pruebas | `tests/ratero.gd`, `tests/rival_ai.gd`, `tests/rival_patterns.gd`, `tests/rival_mind.gd`, `tests/rival_repertoire.gd`, `tests/rival_continuity.gd` y `tests/parry.gd` |

En las capturas se corrigieron una rodilla invertida y huecos bajo el brazo al descubrir la capa. La prueba específica comprueba 40 combinaciones de ataque, orientación y frecuencia, incluyendo longitud rígida de la daga, contacto, pausa y altura de salto. Revisar visualmente también la silueta en movimiento, el giro y las superposiciones de mano, tela y rodilla.

### Cómo reproducir las comprobaciones del Goblin

Los límites siguientes pertenecen a la malla V5 y a las escenas controladas de `tests/ratero.gd`. Sirven para detectar si reaparece un defecto. Cada nueva anatomía necesita sus propias medidas.

| Prueba | Medición | Por qué se mide así |
|---|---|---|
| Escucha | 480 muestras a 60 Hz. Recorrido vertical de oreja superior a 0,05 y de mentón superior a 0,003, medidos desde el ojo y corrigiendo el giro. Recorrido del párpado superior a 0,9. | Si se mide desde el suelo, el balanceo del cuerpo puede simular una cara animada aunque todos sus rasgos estén inmóviles. |
| Paso lento | 330 muestras por orientación a 60 Hz. Acelerar, frenar, retroceder y parar. Desplazamiento de cada muñeca inferior a 0,07 entre muestras y longitud de antebrazo constante. | La transición al paso lento revelaba el exceso de brazo que la carrera disimulaba. Revisar también el pie que sostiene el peso. |
| Primer contacto | Cinco golpes en dos sentidos a 30, 60, 120 y 144 Hz. Separación frontal restante inferior a 0,39 unidades en la prueba de alcance. | Detecta daño adelantado, alcance invisible y diferencias al invertir la orientación. La tolerancia incluye el volumen del jugador. |
| Pausa y suelo | Repetir la misma pose durante el impacto y comparar vértices. Rodillas por encima de la losa, punta con tolerancia vertical de 0,001 y distancia del puño a la punta constante. | Una hoja que cambia de longitud, una rodilla hundida o una tela que salta durante la pausa rompen la sensación de contacto. |

## 12. Roedor del Osario · ID 1

**Diseño V16, movimiento y combate aprobados.** Mantener el pelaje oscuro, el ojo rojo y la silueta horizontal. Las versiones bípedas con capucha y cuchilla se confundían con el Ratero. La V16 se reconoce por el hocico adelantado, la cola larga y la distancia entre las cuatro patas. A escala de juego mide 1,1492 unidades, un 30 % más que la versión de 0,884. Comprobar la escala en el patio antes de juzgarla por la ilustración del bestiario.

### Actitud, escala y giro

En reposo respira, olfatea, mueve la oreja y ondula la cola. El paso sigue la distancia recorrida, también al retroceder, para que las patas apoyadas conserven su sitio. La velocidad base subió un 40 % de 2,36 a 3,304 unidades por segundo. En persecución alcanza 3,7996 unidades por segundo. En una recta con espacio, la aceleración hasta el máximo tarda unos 430 ms. La zancada se alarga de 0,44 a 0,94 al correr para repartir el aumento de velocidad entre la amplitud y la frecuencia del paso. Al girar desde la carrera, frena en 115 ms y completa el giro en unos 404 ms.

Intercalar las [tres vistas de giro](art/conceptos/Roedor_giro.png) entre ambos perfiles. El hocico cruza el eje en la vista frontal y la punta de la cola pasa por detrás de la pelvis. Invertir el perfil directamente producía un salto visible, sobre todo al aumentar la escala. Al cargar, las ancas recogen el peso y las orejas se repliegan. Leer la apertura de la boca y el ojo incluso a cámara normal. El destello de contacto sigue al incisivo.

### Cinco ataques con los incisivos

Tiempos base de `BITE_TEMPO`. La distancia y la postura de la presa determinan la elección. La carrera necesita espacio para ganar velocidad y el salto necesita espacio para aterrizar.

| Mordida | Señal y trayectoria | Preparación | Contacto | Recuperación |
|---|---|---:|---:|---:|
| Chasquido | Orienta el hocico, sube la mandíbula de golpe y tira hacia atrás. | 380 ms | 90 ms | 400 ms |
| Rasante | Empuja desde las ancas y cierra a la altura del tobillo con el hocico horizontal. | 460 ms | 95 ms | 460 ms |
| Ascendente | Carga las ancas y despega las patas delanteras para morder más alto. | 550 ms | 120 ms | 580 ms |
| Salto | Carga las ancas durante 420 ms, vuela 400 ms y muerde al apoyar las delanteras. Las traseras terminan de recoger el peso. | 820 ms | 115 ms | 720 ms |
| Persecución | Fija el rumbo, galopa con la boca abierta y planta las patas al cerrar. | 720 ms | 105 ms | 690 ms |

| Acción | Clave del motor | Alcance al contacto | Altura máxima de los pies de la presa | Avance máximo |
|---|---|---:|---:|---:|
| Chasquido | `CUT` | 1,74 | 0,64 | 0,52 |
| Rasante | `LOW` | 1,75 | 0,40 | 0,69 |
| Ascendente | `SWEEP` | 1,74 | 1,05 | 0,61 |
| Salto | `POUNCE` | 1,82 | 0,56 | 1,70 |
| Persecución | `RUSH` | 1,89 | 0,47 | 1,82 |

Valores en unidades de juego de `BITE_SHAPE`. El alcance se mide entre centros al cerrar la boca. El avance es el máximo que puede recorrer antes del cierre. Una pared o el límite del patio pueden reducirlo. La altura de los pies de la presa determina si logra saltar por encima de los dientes. La elevación máxima del propio Roedor en el salto es 0,68.

**Cómo hacer que se vea la mordida.** La cabeza seguía avanzando mientras la boca se cerraba y la pierna de la protagonista ocultaba los incisivos. El resultado parecía un cabezazo. Revisar tres momentos con los dos personajes en pantalla.

1. **Abrir y apuntar.** Elevar ligeramente el hocico y dejar caer la mandíbula desde la comisura. El interior oscuro separa los dos pares de incisivos. Mantener la apertura durante el avance. En salto y persecución, esperar hasta el último tramo para cerrar.
2. **Atrapar.** Reducir el recorrido final del cráneo. La mandíbula inferior sube y los incisivos se cruzan en la clave 23 de la animación. Mantener el cierre hasta la 32. Son claves de la acción, independientes de los FPS. Durante el ataque, dibujar al Roedor delante de la protagonista para que se vea el cierre sobre la pierna.
3. **Soltar.** Al retirar la nuca, entreabrir la boca y devolverla gradualmente a la postura de reposo. También debe verse cómo cierra y suelta cuando falla.

**Regla de combate.** Las cinco mordidas admiten parry. Solo el cierre frontal puede dañar, una vez por ataque. Atravesar al objetivo durante la carrera o el vuelo no cuenta como mordida. La recepción de una rata pequeña deja el suelo intacto.

**Proporciones durante las mordidas.** Una versión anterior desplazaba por separado la pelvis y el pecho. En la ascendente alargaba el tronco y en los ataques cortos llegaban a despegarse las cuatro patas. Ahora una misma rotación y traslación mueve el tórax y la pelvis. El cuello gira desde el hombro. Las patas absorben el desplazamiento del cuerpo y se recogen por turnos. En la carrera, alternar los apoyos diagonales hasta terminar la frenada. Al aterrizar, cargar primero las delanteras. Medir las 15 distancias entre seis puntos de la grupa, el hombro y el vientre durante las mordidas y comprobar que las patas en apoyo mantienen la posición en el suelo.

### Marcha y carrera

Aplicar la misma comprobación en reposo, avance, retroceso y carrera de perfil. El rebote del lomo se sumaba al movimiento de las patas y el vientre bajaba con ellas. Mover el tronco con una sola oscilación y una inclinación leve alrededor del centro. Mantener el vientre fuera de la zona de influencia de las patas. Dibujar las dos patas lejanas detrás de las cercanas y sujetar su raíz bajo el pelo. Revisar a cámara lenta el cruce de los tobillos y la frenada. Al cambiar de vista durante el giro, comprobar la secuencia de perfiles por separado.

### Distancia de ataque

Los límites del patio dejaban al Roedor fuera de alcance en ambos extremos. Calcular su recorrido desde los bordes de la zona de combate, descontando el espacio del cuerpo y el margen de aproximación. Antes de iniciar la mordida, comprobar que el avance disponible basta para llegar. Corregir el impulso durante la preparación y mantener el rumbo al despegar. El jugador puede seguir esquivando. A distancia corta, priorizar una mordida directa. Aprovechar la pausa para recuperar espacio antes de volver a correr o saltar.

**Verificación.** `tests/roedor.gd` comprueba reposo, escala, apoyos, frenada, giro en ambas direcciones y 80 casos de alcance con cinco ataques, dos orientaciones, justo dentro y fuera del límite a 30, 60, 120 y 144 Hz. En cada caso mide la separación entre las puntas de los incisivos en el eje del hocico. Comprueba apertura antes del contacto, solapamiento durante el cierre y separación al soltar. También exige que la IA alcance con la primera mordida a un jugador inmóvil en seis posiciones del patio a esas cuatro frecuencias. La revisión visual final incluyó marcha, retirada, carrera, giro, frenada y las cinco mordidas. La comparación a media velocidad permitió distinguir el movimiento del vientre del paso de cada pata.

### Dónde comprobar el Roedor

| Pieza | Archivos y función |
|---|---|
| Dibujo y giro | `art/conceptos/Roedor_del_Osario_Enemigo_v16.png` y `art/conceptos/Roedor_giro.png`. El segundo contiene las tres vistas intermedias. |
| Cuerpo | `scripts/roedor_skin.gd` sitúa el tronco, el cráneo, la mandíbula y las cuatro patas. `scripts/rival_rig.gd` comunica la posición del incisivo. |
| Paso y ataque | `scripts/rival_gait.gd` acumula distancia. `scripts/rival_motion.gd` sincroniza el impulso. `scripts/rival_repertoire.gd` contiene las poses de cada mordida. |
| Decisión y contacto | `scripts/rival_mind.gd`, `scripts/rival_tactics.gd` y `scripts/game.gd` resuelven distancia, límites, avance y contacto. |
| Pruebas | `tests/roedor.gd`, `tests/rival_ai.gd` y `tests/parry.gd`. Revisar las aserciones del registro incluso cuando el proceso termine con código cero. |

## 13. Cómo dirigir al siguiente enemigo

### Vigía y Centinela · Movimiento en revisión

- **Vigía sin carne, F (ID 2)**. Parte de `Vigia_sin_carne_F_v2.png`. El pañuelo verde apagado y la falda oscura mantienen los bordes rotos y los planos de cel shading. Ajustar los tonos por pieza en `scripts/guard_skin.gd` para conservar el contraste del hueso. La cojera, la preparación larga y el esfuerzo de recuperar la hoja rota revelan su debilidad.
- **Centinela del juramento, S (ID 54)**. Parte de `Vigia_sin_carne_Enemigo_v9.png`. Tiene 42 de vida, 31 de potencia base y velocidad base 2,98. A los cinco cortes del Vigía añade el remate pesado, la embestida de punta, el salto de ejecución y el revés. Si el jugador se aleja alterna las entradas según alcance e historial. Ante una cura puede cerrar distancia y ante un salto responde con el ascendente. Al despegar fija su dirección. Un salto fallido deja tiempo para castigar la caída.
- **Desvío del Centinela**. Levanta la hoja durante 220 ms y dispone de 190 ms para desviar un golpe ligero frontal. El brillo marca la ventana. Admite golpes fuertes, ataques a distancia, críticos y golpes por la espalda. Tras un desvío responde con revés cercano o estocada, ambos desviables. Si la guardia queda vacía, tarda en volver a atacar. Probar ambos lados en `tests/rival_ai.gd`.
- **Movimiento del Centinela**. El apoyo desplaza la cadera y el brazo libre compensa al del arma. El cuello sigue la mirada sin despegarse del torso. La bufanda y la falda siguen el giro con distinta amplitud. Para el salto, sincronizar la flexión de rodillas con la altura real y la caída con la huella en el suelo.
- **Comprobación**. Revisar en ambos sentidos la estocada, el tajo, el corte bajo, el ascendente y la finta con corte. La espada gira rígida desde la mano. Verificar que al elevarla no queden restos sobre la falda y que el filo llegue a la zona de daño al activarse. Usar `tests/skeleton_guards.gd` para el alcance y `tests/parry.gd` para los catorce golpes físicos.

### Dos puntos de partida

**Actualizar una criatura existente.** Guardar una toma de reposo y otra en movimiento con su ID, escala, orientación y sala. Identificar los tres rasgos que la hacen reconocible. Si el encargo es sólo de acabado, mantener dibujo, proporciones, anatomía, recortes y tiempos. Comparar a igual cámara y con la misma luz. Documentar aparte cualquier cambio de especie, postura o arma que se haya aprobado.

**Crear una criatura nueva.** Describir en una frase cómo caza y qué hará el jugador al reconocer el peligro. Dibujar su apoyo, su perfil y la parte que amenaza. Comparar la silueta con la de su vecino más parecido a tamaño jugable. Explorar paletas que refuercen su función y su carácter. Si carece de una referencia anterior, guardar esa propuesta como punto de comparación.

En ambos casos, presentar primero el diseño en cel shading, con la protagonista como escala. Tras aprobarlo, resolver un ciclo corto de reposo, avance, parada, retirada y giro. Probar después una acción completa con acierto, fallo y recuperación. Resolver los problemas de anatomía y contacto en esa acción antes de extenderla al repertorio.

### Control del cel shading en la sala y el libro

| Si se observa… | Comparar en la misma pose | Ajuste que funcionó |
|---|---|---|
| El granate parece rojo vivo | Muestras del archivo fuente y tamaño de cada plano sobre la faja | Ratero · Restituir la proporción de base, pliegue y sombra. Mantener el brillo del filo separado del cuero. |
| El pelo cambia de color al girar | Perfil, tres vistas intermedias y perfil opuesto a escala de juego | Roedor · Seguir los mismos grupos de pelo y sus planos de luz. Dejar visibles los incisivos sobre el fondo de la boca. |
| Una cresta blanca distrae de la pupila o la órbita se vuelve negra | Ilustración, pose en sala iluminada y retrato del libro | Homúnculo · Bajar sólo las luces altas de las crestas hacia el violeta. Mantener estrecha la sombra del ojo y conservar el rojo de la gema y el marfil de los dientes. |

Si hace falta diagnosticar diferencias entre la ilustración propuesta y el juego, tomar muestras en el interior de cada plano. Evitar bordes suavizados, transparencias y píxeles iluminados por el escenario. Si el original es correcto y sólo cambia la sala, revisar el tinte de dibujo y `scripts/tinta.gdshader`. Si cambia sólo el libro, comparar el recorte, la escala y la pose en `scripts/bestiary_pose.gd` y `scripts/stage.gd`. Verificar de nuevo con y sin brillo de ataque. La máscara de las crestas depende de las coordenadas del dibujo del Homúnculo. Al cambiar el encuadre hay que volver a situarla.

### Elegir qué estudiar en cada referencia

| Decisión | Homúnculo | Ratero de la Cripta | Roedor del Osario |
|---|---|---|---|
| Silueta a distancia | Crestas, brazos abiertos, garras y fauces | Capucha baja, mano libre y daga invertida | Lomo horizontal, hocico proyectado y cola larga |
| Expresión | Mandíbula y tensión de los dedos | Oreja que escucha antes de orientar la cabeza | Olfateo breve y orejas que se repliegan |
| Fuente del impulso | Cadera, piernas y torsión del tronco | Paso corto, hombro, codo y muñeca | Ancas que cargan y apoyos diagonales |
| Qué debe conservar su forma | Enlace del cuello, raíz de las uñas | Antebrazo, empuñadura y hoja | Distancias entre grupa, pecho y vientre |
| Punto que amenaza | Dientes, uñas, ojo o gema | Punta y filo de la daga | Incisivos al cerrar |
| Respuesta del suelo | Fractura en la zona que recibe el impacto pesado | Polvo breve al apoyar | Polvo de recepción y losa intacta |
| Defensa | Tres contactos desviables y tres ataques de energía o suelo que exigen evasión | Cinco golpes físicos desviables | Cinco mordidas desviables |

**Cómo combinar las referencias.** Para un bípedo armado, estudiar el agarre del Ratero y la transferencia de peso del Homúnculo. Para una bestia baja, partir de los apoyos del Roedor y observar cómo el Homúnculo mantiene unida la mandíbula al cuello. Si la criatura emite energía, seguir la preparación del ojo o del pecho del Homúnculo aunque camine como el Roedor. Las cantidades de ataques, las alturas, los colores y los tiempos se deciden según cada criatura.

### Arte antes de animar

- **Especie y función.** Dibujar primero la línea de la columna, el volumen del cráneo, las articulaciones y la postura que sostiene el peso. Tapar cara y accesorios. Si se confunde con otro rival, revisar la silueta. La rata perdió la capucha y la cuchilla cuando el equipo decidió que atacaría únicamente con los dientes.
- **Rostro de fantasía oscura.** Dar forma a la órbita, el párpado, el hocico y la mordida según la especie. Revisar la cara junto al cuello y la ropa. En el Ratero, la mirada hundida y la sombra de la capucha resolvieron el tono infantil. En la rata, funcionaron el perfil animal y la cabeza baja.
- **Cel shading anime obligatorio.** Comparar con las protagonistas el grosor de línea, los cortes de sombra, la separación de planos y el contraste en el foco principal. Reservar los acentos para lo que el jugador debe seguir. Al reducir la imagen, retirar arañazos y adornos que se confundan con ojos, articulaciones o filos.
- **Prueba de escala.** Ver la figura sobre fondo neutro y dentro de la sala, de frente al jugador y mirando en sentido contrario. Separar visualmente la extremidad cercana de la lejana. Comprobar qué parte de la protagonista alcanza de forma natural antes de fijar la distancia de ataque.

### Qué animar en cada zona

Elegir solo las zonas que existan en esa anatomía. Para cada una, anotar qué la sostiene, qué inicia su movimiento, qué parte se retrasa y cómo vuelve a descansar. En reposo, dejar intervalos de quietud entre gestos.

| Zona | Movimiento y función | Comprobación en pantalla |
|---|---|---|
| Ojos y párpados | Dirigen la atención antes del ataque. Un brillo puntual puede anunciar la descarga. | El ojo sigue al cráneo. Con el brillo apagado todavía se reconoce la intención. |
| Orejas, crestas y antenas | Orientar al escuchar, replegar al acelerar y dejar que se asienten al frenar. | Medir el movimiento respecto al cráneo para distinguirlo del balanceo de la cabeza. |
| Hocico, mandíbula y dientes | Olfatear o respirar con poca amplitud. Abrir desde la articulación y cerrar sobre el objetivo. | La mandíbula conserva su bisagra. Dientes, destello y contacto coinciden. |
| Cabeza y cuello | Mirar, recoger y proyectar la cabeza desde un punto unido al hombro. | Revisar el reposo más alto, la extensión máxima y la vuelta tras un fallo. |
| Pecho, espalda y vientre | Trasladar e inclinar el tronco desde el centro de masa. Dar a la respiración una sola fuente. | Medir ancho, alto y diagonales con el cuerpo de perfil. Una pata levantada deja estable el vientre. |
| Pelvis y ancas | Recibir el peso, cargar el impulso y frenar antes de invertir la marcha. | Identificar qué apoyo sostiene cada fase y dónde se libera. |
| Hombros, brazos y codos | Acercar el cuerpo con un paso, girar el hombro y desplegar el codo según el alcance. | Seguir hombro, codo y muñeca. Vigilar el largo aparente del brazo y los huecos en la axila. |
| Manos, dedos, garras y arma | Ajustar el agarre y tensar dedos antes de extender. Mantener uñas y hoja rígidas. | La empuñadura permanece en la palma. El filo o la punta guía la estela y llega al contacto. |
| Piernas, rodillas y pies | Alternar apoyo y vuelo, flexionar al recibir peso y despegar el talón al salir. | Seguir la planta respecto a la losa. Revisar cruces de piernas y rodillas invertidas. |
| Cuatro patas | Coordinar pares, ocultar las patas lejanas detrás de las cercanas y repartir la recepción. | Comprobar cada tobillo por separado. Todo tramo sin apoyo debe corresponder a un vuelo intencional. |
| Cola, pelo, capa y correas | Seguir el giro con retraso desde la raíz y perder energía al detenerse. | Verificar superposiciones, extremos y uniones al invertir el perfil y al recibir un golpe. |
| Alas o apéndices especiales | Para futuras criaturas, definir pivote, fase de impulso, planeo y recogida según su función. | Comprobar que la raíz sigue al tronco y que la elevación corresponde al esfuerzo visible. |

### Prueba de marcha en ambos sentidos

Grabar desde ambos perfiles, con la presa a la vista. Empezar quieto, avanzar, frenar, retroceder sin perder de vista al jugador, detenerse y por último girar para perseguirlo. Repetir el cambio de sentido a mitad de paso y justo después de un fallo. Distinguir la retirada, en la que conserva la mirada, del giro, en el que cambia de frente.

| Referencia | Seguir cuadro a cuadro | Señal de que hay que corregir |
|---|---|---|
| Homúnculo | Nuca respecto al hombro, muñecas y puntas respecto a la losa. En retirada reduce el arco y cambia gradualmente el desfase para que el codo y las uñas sigan al hombro. | Cabeza elevada al respirar o andar, dos elevaciones de guardia superpuestas o garras enterradas. En retirada sostenida ambas muñecas deben quedar bajo la mitad del cuerpo. Mantener el balanceo de avance y recuperar la guardia al parar. |
| Ratero | Oreja respecto a la capucha, codo respecto al torso, puño respecto a la empuñadura y punta respecto al blanco. | La daga arrastra el brazo durante el paso o la estocada alarga el antebrazo. Recoger el arma y repartir el avance entre paso, torso y hombro. |
| Roedor | Distancia entre grupa, pecho y vientre, apoyos de cada pata, cruce del hocico y arrastre de la cola. | El vientre sigue al pie, el giro salta de perfil o la frente llega antes que los incisivos. Separar el tronco de las patas y observar la apertura y el cierre en las cinco mordidas. |

Usar la misma velocidad de reproducción para comparar. Conservar las proporciones, cadencias y límites propios de cada especie. La altura de muñeca del Homúnculo sólo se aplica a su retirada.

### Cómo distinguir los ataques

Escribir qué situación resuelve cada acción. Si dos preparaciones se distinguen únicamente por el color del efecto, cambiar el apoyo inicial, la altura, la trayectoria o el momento de compromiso. El Ratero y el Roedor demuestran cómo obtener cinco acciones legibles con una sola fuente de daño.

**Prueba de lectura.** Ocultar temporalmente las partículas y detener el vídeo justo antes del impulso. Identificar dónde caerá el golpe, de qué parte nace y cómo responder. Al reanudar, comprobar la trayectoria hasta el primer daño, el último instante peligroso y la ventana de respuesta. Un golpe físico directo admite parry. Una onda de suelo o un rayo exige esquiva o posición segura, aunque lo inicie una garra.

**Prueba de conducta.** Dejar que la IA elija y ejecute el ataque contra un jugador inmóvil en el centro y en ambos extremos de la sala. Después probar retirada, salto, cruce por detrás e interrupción. Si falla ante un blanco quieto, comparar distancia inicial, recorrido disponible, separación entre cuerpos y alcance visible antes de ampliar la zona de daño.

### Orden de revisión para el siguiente enemigo

1. **Dibujo.** Colocar el original y la propuesta a igual altura, primero en silueta y después a color. Comprobar especie, edad aparente, oficio y amenaza. Si falla la cara, revisar la relación entre cráneo, mirada, mandíbula y vestuario antes de añadir detalle.
2. **Reposo.** Elegir qué parte del cuerpo revela la intención. Seguir un punto estable del torso y otro del rostro. Si ambos suben por igual, revisar el apoyo. Si solo se aleja la cabeza, revisar el cuello. Conservar la expresión al respirar.
3. **Marcha.** Comparar ida, parada y retirada a velocidad idéntica. Si un brazo parece largo, observar por separado la distancia hombro–puño, la apertura del codo y la trayectoria de la mano. Verificar el alcance al golpear tras cualquier cambio de proporción.
4. **Ataque.** Guardar cinco imágenes por acción con la guardia, la primera señal inequívoca, el instante en que fija el rumbo, el primer daño y la recuperación. Añadir despegue y recepción si salta, o nacimiento, avance y extinción si emite energía.
5. **Defensa.** Repetir de frente, por detrás y al límite del alcance. Probar acierto, fallo, parry y esquiva. Verificar si el rival puede enlazar y cuándo queda expuesto. En ataques de área, recorrer también los huecos seguros.
6. **Escena final.** Comparar en fondo neutro y en la sala real con idéntica cámara. Ver primero a velocidad normal para juzgar intención y ritmo. Usar cámara lenta para localizar la causa de cada defecto. Volver a velocidad normal antes de aprobar.

**Revisar el contacto en juego.** Comparar la preparación, el primer instante de daño y la retirada, primero a velocidad normal y después a cámara lenta. Incluir un acierto y un fallo. La parte que daña debe completar el gesto a la vista del jugador. Si el hombro oculta la daga o la pierna tapa los dientes, comprobar la silueta y el orden de dibujo antes de añadir efectos.

**Cómo conservar una corrección.** Anotar el síntoma visto en pantalla, el cambio concreto, lo que se decidió mantener y la prueba que detectaría una recaída. En el Homúnculo se limitó la subida de la cabeza conservando la respiración. En el Goblin se recogieron los brazos y se redistribuyó el alcance hacia el cuerpo conservando los tiempos de golpe. En el Roedor se aisló el vientre del movimiento de las patas y se conservó la velocidad de persecución.

### Prueba de proximidad en Godot

Para cada golpe físico, repetir en ambos sentidos a 30, 60 y 120 Hz. Usar vida normal en la instancia de prueba sin cambiar los ajustes del editor. Comparar con la misma cámara a velocidad normal y por fotogramas, primero sin efectos y después con ellos.

| Situación | Qué comprobar |
|---|---|
| Jugador quieto y rival que se acerca. Después, invertir quién avanza. | Esperar un ciclo de guardia a distancia mínima. El arma queda fuera del cuerpo y se ven los apoyos. Repetir en el centro, contra ambas paredes y en desnivel cuando corresponda. Sin saltos de posición ni penetración del suelo. |
| Distancia mínima, frenada habitual y justo dentro y fuera del alcance | Seguir el extremo peligroso desde la carga hasta la recogida. Comparar posición y altura con el primer y último instante de daño posible. El blanco fuera de alcance conserva la vida. El contacto confirmado produce el número de impactos previsto en el lugar correcto. |
| Interrupción, desvío si procede y rodada a la espalda | Comprobar que la postura se recupera sin tirones, el ataque respeta el lado anunciado y el giro no repite el daño. Volver a entrar y comprobar que puños y daga alcanzan la zona vulnerable a ras de suelo. |

En los rivales, contrastar `Game.creature_gap` y la frenada de la IA con `span`, `reach`, `contact_margin` y `melee_limit` de `scripts/rival_tactics.gd`. Medir el borde visible de la pose a la altura del blanco. El pivote del arma y el rectángulo transparente del atlas pueden dar una medida falsa. Resolver el daño en física sin depender del último fotograma dibujado.

**Caso de referencia para la prueba.** El [Carcelero de hierro](#carcelero-de-hierro--id-28--rango-c) usa las siete púas de la maza. [jailer_space.gd](tests/jailer_space.gd) reconstruye sus posiciones y comprueba la distancia, el suelo, el daño y la respuesta del jugador. Ejecutar `"$GODOT" --headless --path . --script res://tests/jailer_space.gd` al tocar el ID 28 o la separación compartida. Para otro rival, adaptar la medición a su anatomía y cubrir su propio repertorio. Las distancias del Carcelero son específicas de su arma.

### Integración en Godot y pruebas que conviene repetir

1. **Identidad.** En `scripts/game.gd`, `creature_id` calcula `kind * 3 + form`. Las primeras 18 familias tienen tres formas. La última contiene al Centinela (54, S) y al Patriarca (55, X). Consultar `practice_count` al recorrerlas. Revisar `CREATURES` por ID y `GRADE`, `ENEMY_HP` y `ENEMY_HEIGHT` por familia. Para una variante con altura propia, consultar `creature_height` y el caso del Roedor. Cambiar la altura familiar afecta a sus tres formas.
2. **Ampliación del catálogo.** Conservar los ID publicados. Para añadir una forma fuera de las ternas actuales, decidir primero cómo se representará su ID. Revisar las divisiones y restos por tres, las filas de atlas en `scripts/stage.gd`, la paginación del libro, la selección de práctica, las apariciones y las partidas guardadas. Si se añade una familia completa, comprobar también las tablas de familia y los límites fijos del catálogo. Abrir la primera y última ficha y volver a una partida anterior.
3. **Movimiento.** Revisar pivotes y recortes en `scripts/rival_rig.gd`, distancia de paso en `scripts/rival_gait.gd`, mezcla de poses en `scripts/rival_motion.gd` y claves en `scripts/rival_repertoire.gd` o la coreografía propia. Seguir un punto de contacto visible desde la carga hasta la recuperación.
4. **Decisión y daño.** Contrastar conducta en `scripts/rival_concept.gd` y `scripts/rival_mind.gd` con `STYLE`, `TEMPO`, `PROFILE`, alcance y ventanas en `scripts/rival_tactics.gd`. Comprobar el resultado en `scripts/game.gd`. Al añadir un rayo o peligro de suelo, declarar expresamente su defensa. Hoy `can_deflect(id, move)` distingue los seis ataques del Homúnculo y devuelve verdadero por defecto para otros ID. Probar tanto el golpe físico desviable como el área que exige evasión. Los índices de movimiento pueden tener significados distintos según el rival.
5. **Comprobación.** Ejecutar desde la raíz, por ejemplo `godot --headless --path . --script tests/ratero.gd`. Cambiar la ruta según la tabla. Leer el registro completo en busca de errores de script y aserciones aunque aparezca PASS. Complementar las pruebas con vídeo a velocidad normal y revisión cuadro a cuadro.

| Cambio | Pruebas que sirven de referencia | Evidencia visual |
|---|---|---|
| Giro y salida del ataque | `tests/rival_turn.gd`, `tests/rival_contact.gd` | Revisar el apoyo central, la salida en guardia y la correspondencia entre contacto y orientación. |
| Cuello, brazos, salto o efectos | `tests/homunculus_motion.gd`, `tests/homunculus_mind.gd` | Reposo del libro, retirada en guardia, aterrizaje y recorrido completo de la fractura. |
| Arma y articulaciones | `tests/ratero.gd` | Marcha lenta, mano libre y contacto de la daga por ambos lados. |
| Guardia, frenada y contacto a corta distancia | `tests/rival_contact.gd`, `tests/rival_impact.gd`, `tests/combat_poses.gd`, `tests/combat_terrain.gd` y prueba propia del rival | Repetir la [prueba de proximidad](#prueba-de-proximidad-en-godot). Comprobar qué ID y ataques cubre cada prueba. |
| Cuadrúpedo, giro o mordida | `tests/roedor.gd` | Vientre estable, cambio de perfil, cierre sobre un blanco quieto y retirada. |
| Sistema compartido o ID nuevo | `tests/rival_motion.gd`, `tests/rival_repertoire.gd`, `tests/rival_ai.gd`, `tests/parry.gd` | Probar el ID afectado y las otras formas de su familia. Si se toca el sistema común, comparar también los tres modelos aprobados. |

Al cerrar la ficha, incorporar el nuevo caso a la tabla inicial, actualizar el recuento y añadir al apartado 13 sólo lo que ayude a resolver un problema futuro. Guardar la toma aprobada con ID, versión y condiciones de captura. Rotular como archivo las tomas que muestren una versión anterior.

## 14. Ficha para copiar al empezar cada enemigo

**[Estilo vigente](REFERENCIA_ENEMIGOS.md#estilo-vigente) y continuidad**

- [ ] Anotar el ID, rango, recurso activo y referente de gesto. Separar diseño aprobado, propuesta y comprobaciones pendientes.
- [ ] Comparar el mismo perfil en sala y libro a 720p. Revisar línea por material, contraste local, transparencia y detalle de manos y arma. Descartar halos, ribete negro uniforme o doble corrección de tinta.
- [ ] Revisar marcha, retirada, frenada y cruce de ida y vuelta. Comprobar pie fijo, volumen constante, mirada, retraso de cabeza y accesorios, agarres y uniones en poses extremas.
- [ ] Comprobar que la IA respeta el rol a corta, media y larga distancia y al quedar acorralada. En proyectiles registrar la dirección al fijar, al soltar y tras un cruce tardío.

**Control obligatorio 60/10/30 para cada ataque y cada revisión**

- [ ] Inventariar todas las acciones y variantes. Justificar cada una según anatomía, masa, agarre o foco y especificar qué gesto sería incoherente.
- [ ] Mostrar la secuencia sin efectos en ambos sentidos. Registrar qué inicia el impulso, qué lo transmite, qué impacta y qué parte se frena al final.
- [ ] Repetir con efectos. En magia medir origen, fijación, emisión, recorrido o zona y persistencia. En cuerpo a cuerpo comprobar el extremo del arma y la dirección del arco.

- [ ] Anotar preparación, pose sostenida, duración activa, recuperación y cualquier tiempo adicional.
- [ ] Comprobar apoyo, pelvis, hombro, extremo que daña, estela independiente y arrastre secundario.
- [ ] Registrar pausa ligera y pesada, destello, dirección de cámara, avance y retroceso.
- [ ] Adjuntar resultado en ambos perfiles, a 30, 60 y 120 Hz, con fallo, interrupción y defensa. Distinguir resultados, pendientes y aprobación.

- **Nombre e ID** ____________________
- **Papel en el combate** ____________________
- **Personalidad y forma de moverse** ____________________
- **Tres rasgos que deben sobrevivir al redibujo** ____________________
- **Referencia visual aprobada y captura anterior** ____________________
- **Referencias elegidas y motivo** ____________________
- **Comparación con F, X, Homúnculo y Lobo del Alba** Indicar el gesto observado, qué se adapta y qué se conserva del rival.
- **Cadena de movimiento** Anotar apoyo, articulación que inicia, seguimiento de cabeza y extremidades, y pose final.
- **Cruce en ambos sentidos** Registrar tiempo de reacción, duración del giro y continuidad del siguiente ataque.
- **Por golpe o hechizo** Registrar aviso, origen, fijación del objetivo, intervalo de daño, defensa, interrupción y recuperación.
- **Paleta propuesta y efecto que se busca** ____________________
- **Escala junto a la protagonista y origen del daño** ____________________
- **Qué se conserva y qué cambio de concepto se ha autorizado** ____________________

### Hoja de arte y color

Conservar la paleta aprobada salvo petición expresa de cambio. Para un diseño nuevo o un cambio autorizado, documentar las muestras de las referencias activas y comprobarlas en la iluminación de la sala y del libro.

- **Trabajo** Actualización o alta nueva. Familia, forma, ID y otros rivales que comparten recursos.
- **Silueta** Apoyo dominante, línea de la columna, parte amenazante y diferencia respecto al rival más parecido.
- **Comparación** Versión del dibujo, fondo, cámara, escala, iluminación y capturas en sala y libro.
- **Aprobación de arte** Versión, fecha y cambios autorizados para la fase de movimiento.

| Material y zona de muestra | Base | Sombra | Luz si procede | Qué plano domina y dónde corta la sombra | Vistas comprobadas |
|---|---|---|---|---|---|
| | | | | | |

### Mapa corporal para completar antes de animar

Repetir una fila por cada zona relevante del apartado 13. Incluir la parte lejana si se cruza con la cercana.

| Zona y pivote | Gesto en reposo | Marcha, giro y frenada | Carga, golpe y recuperación | Qué debe permanecer estable | Cómo comprobarlo |
|---|---|---|---|---|---|
| | | | | | |

### Registro de revisiones

| Etapa | Defecto observado y causa | Cambio y motivo | Qué se conserva | Prueba o vídeo | Aprobación |
|---|---|---|---|---|---|
| Diseño y rostro | | | | | |
| Cel shading, paleta y reflejos | | | | | |
| Reposo y expresión | | | | | |
| Marcha y apoyos | | | | | |
| Ataques y defensa | | | | | |
| Efectos y escenario | | | | | |
| Integración final | | | | | |

### Repetir esta tabla por ataque

| Decisión | Completar |
|---|---|
| Nombre y propósito | ¿Qué situación resuelve y qué lo diferencia del resto? |
| Origen | ¿Qué parte del cuerpo, arma o fuente de energía lo produce? |
| Preparación | ¿Qué ve y oye el jugador? ¿Dónde se concentra el peso? |
| Compromiso | ¿Cuándo deja de seguir al objetivo? |
| Ejecución | ¿Qué articulación inicia el movimiento y cuál termina? |
| Tiempos | Preparación, tramo final, fase activa, daño efectivo y recuperación en ms. |
| Espacio | Avance, altura, alcance interior y exterior, trayectoria y huecos seguros. |
| Proximidad | Separación mínima y distancia de frenada. ¿Qué borde se midió y dónde coincide con el daño? ¿Qué ocurre al acercarse durante la carga y al entrar durante la recogida? |
| Defensa | ¿Admite parry? ¿Se salta, esquiva o evita por posición? |
| Consecuencias | Impacto, reacción si falla, suelo, persistencia, disipación y posibles enlaces. |
| Evidencia | Grabación normal y lenta, pruebas en ambos sentidos y resultado aprobado. |

### Revisión antes de darlo por terminado

- [ ] El cel shading y la paleta propuesta permiten distinguir materiales, expresión y amenaza en la sala y en el bestiario.
- [ ] Se reconoce en reposo y en silueta a la escala real del juego.
- [ ] La nueva ilustración tiene aprobación antes de rehacer los ataques.
- [ ] Cuello, manos, pies, arma y sombra siguen unidos en las poses extremas.
- [ ] Se distinguen reposo, alerta, avance, frenada, retirada y recuperación.
- [ ] Al caminar y frenar, el pecho y el vientre conservan su volumen. Las plantas apoyadas se mantienen en el mismo punto de la losa.
- [ ] Al invertir la marcha, brazos, cabeza y accesorios siguen al cuerpo sin acumular elevaciones. La parada recupera la guardia.
- [ ] El giro está animado en ambos sentidos, también al invertirlo a mitad de paso. Se conservan el aspecto y los apoyos.
- [ ] Las piezas libres tienen anclajes, retrasos y recuperación propios. Revisar tela, pelo, orejas, cola, dedos, arma y accesorios según la criatura.
- [ ] El brazo enlaza reposo, ataque, siguiente ataque y vuelta a la guardia sin saltos de postura ni cambios de longitud.
- [ ] Si salta, se entiende qué pie empuja, cómo viaja y cómo recibe el peso.
- [ ] Los ataques tienen funciones distintas y señales previas reconocibles.
- [ ] El jugador puede identificar el origen del peligro y una respuesta válida.
- [ ] Se completó la [prueba de proximidad](#prueba-de-proximidad-en-godot) en ambos sentidos. La guardia deja espacio, el arma sale limpia del golpe y se puede responder con armas cortas o cruzar con una esquiva.
- [ ] El daño llega con el efecto visible y termina al desaparecer el peligro.
- [ ] El escenario responde en el área correcta sin tapar la acción.
- [ ] Se comprueban giros, cruces, golpes recibidos, interrupciones y pausas.
- [ ] Se verifican el tiempo de contacto y las defensas a distintas frecuencias.
- [ ] La IA logra alcanzar a un blanco inmóvil en el centro y en los límites del escenario.
- [ ] El antes y el después se comparan en condiciones equivalentes.
- [ ] Se han anotado las pruebas, el ID, la versión y los archivos de evidencia. Si es un alta, se revisaron las fichas vecinas y el acceso al nuevo rival.
- [ ] El equipo aprueba el resultado antes de pasar al siguiente enemigo.
