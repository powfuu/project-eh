# Impulso y enlaces de combate del bestiario

Ficha de trabajo anterior a la revisión de las decisiones de combate. Describe qué conservar de cada gesto al cambiar el orden de los ataques. Consultar las [mediciones por rival](Tiempos_Bestiario.md) y el [registro de las pruebas en Godot](Combate_Mandragora.md).

El catálogo de `scripts/game.gd` y los repertorios `PRIMARY`, `SECONDARY` y `EXTRA` de `scripts/rival_tactics.gd` dan **56 rivales y 437 acciones**. Las 12 bóvedas reutilizan 112 de esas acciones en contexto de jefe. Al sustituir el sello del Patriarca en cada contexto por cinco artes en dos fases, quedan 446 variantes de catálogo y 121 de bóveda. Son variantes a revisar, sin contar perfiles, frecuencias ni resultados del contacto.

## Cómo leer una acción

Cruzar la fila del rival con la del gesto. Por ejemplo, el `THRUST` del Lancero proyecta la punta por el eje del asta. El del Porteador necesita el giro corto de una campana. Comparten la intención de alcanzar de frente, pero la masa y el agarre cambian la trayectoria. La descripción específica de cada rival prevalece sobre la regla común.

Del [Fosero](Fosero30.md) se toma el recorrido que une apoyo, agarre y extremo peligroso. Del [Necrófago](Necrofago31.md), el paso de la carga a la extensión y la recuperación del apoyo antes de otro impulso. Para el giro y la emisión se siguen la [Viuda](Viuda6.md) y el [Ballestero](Ballestero32.md). Referencias de silueta y postura en la [galería F, C y X](Referentes_F_C_X.png) y los [perfiles de la Corte](Corte_Perfiles.png).

**Ritmo 60/10/30.** Preparar la postura, acelerar el extremo durante el contacto y recoger el peso. Una serie debe conservar la recuperación visible de cada golpe. El amago, el vuelo, la persistencia del peligro y la recarga se miden por separado. La zancada se cuenta una vez. Girar después de un cruce exige un apoyo nuevo antes del siguiente ataque. Ni la estela ni el equipo en reposo deben producir daño.

### Trayectoria y frenada por gesto

| Clave | Qué impulsa el ataque y qué llega | Qué debe quedar libre o asentado al terminar |
|---|---|---|
| `CUT` | El apoyo adelanta la cadera y el hombro abre un arco corto. El filo o la garra pasan por delante del torso. | El codo recoge el extremo hacia el flanco. |
| `LOW` | La flexión baja el centro de masa y el extremo cruza a la altura de las piernas. | La rodilla sostiene el peso hasta retirar el arma antes de subir. |
| `THRUST` | Retraer el codo y extender sobre el paso. La punta conserva su eje. Con herramientas romas manda el arco de la cabeza o el empuje del puño. | El apoyo delantero detiene el cuerpo. El brazo recupera la línea sin atravesar la guardia. |
| `POUNCE` | Comprimir piernas o ancas, despegar y presentar el arma o la presa al caer. | El aterrizaje absorbe la velocidad. Medir de nuevo la distancia después de apoyar. |
| `SWEEP` | El giro de pelvis y torso arrastra el hombro en un barrido ancho. | El brazo libre o el apoyo opuesto frenan el giro. |
| `SLAM` | Elevar la masa y dejar caer el hombro sobre el apoyo adelantado. | Terminar abajo y retirar el peso del suelo antes de levantarlo otra vez. |
| `DIVE` | Plegar el cuerpo y extender en diagonal. En vuelo manda la batida. Las excepciones terrestres figuran en sus filas. | Abrir el pecho o flexionar las piernas al salir. |
| `REAP` | El hombro tira del extremo por una curva de siega. La espalda solo está en peligro en el arco doble de `in_arc`. | Hacer pasar el extremo por el espacio libre y cerrar la torsión sin repetir el contacto. |
| `RUSH` | La carrera proporciona avance. El contacto exige además un cierre de mandíbula, un golpe de hombro o el recorrido del arma. | Acortar el paso y plantar antes del cambio de perfil. |
| `RISE` | Empujar desde abajo y elevar el extremo al extender el apoyo. | El codo baja después de que la punta salga del contacto alto. |
| `FEINT` | Mostrar una amenaza parcial, retirar el peso y cargar el ataque verdadero. | Separar el amago inocuo del golpe y absorber solo el impulso real. |
| `CRUSH` | Sostener la masa sobre el apoyo retrasado y transferir el peso al rematar. | Flexionar el apoyo delantero y completar la salida del arma pesada. |
| `QUAKE` | Descargar el peso contra la losa. La zona baja se extiende a ambos lados del atacante. | Mantener el apoyo durante la descarga y liberar la zona antes de otra presión. |
| `FROST` | Orientar el foco hacia el suelo. La escarcha ocupa una franja delante del rival. | La descarga termina en el suelo. Recoger el foco sin arrastrar la franja. |
| `SIGIL` | Elevar o dirigir el foco a la marca anunciada. El peligro nace en la marca. | La mano cede tras la emisión. Distinguir la fijación de la descarga y respetar las variantes del ID 55. |
| `ERUPTION` | El brazo carga abajo y sube al brotar la columna sobre la marca. El otro brazo compensa. | El hombro absorbe la subida. El aviso deja espacio a ambos lados. |
| `BOLT` | Sostener el foco, apuntar y soltar en línea. El virote del ID 32 tiene su propio carril. | El hombro amortigua el retroceso. Al girar el emisor, el proyectil conserva el rumbo de salida. |
| `WAVE` | Bajar la descarga hasta la losa. El frente avanza por el terreno. | Recoger el foco después de soltar. El peligro sigue en el frente, separado del brazo. |

## Fichas por rango

Las claves aparecen en el orden del catálogo de ataques de cada rival. **El orden de la lista no prescribe un combo.** Cada fila indica el apoyo, el extremo o foco que conviene seguir y el límite anatómico para enlazar. En los conjuros comunes, `RivalArt.cast_origin` toma el extremo de la pose o el foco del guante. El Murciélago usa la boca. La posición exacta del brillo frente a la silueta queda sujeta a comprobación gráfica.

### Rango F

| ID y rival | Repertorio | Impulso, contacto o emisión y frenada |
|---|---|---|
| 0 · Ratero de la cripta | `CUT LOW THRUST POUNCE RISE` | Encoger la daga junto al flanco para pinchar y girar hombro para cortar. Bajar la rodilla en el rasante, extenderla en el ascendente y recibir la caída del salto antes de retirar la punta. |
| 1 · Roedor del osario | `LOW POUNCE CUT SWEEP RUSH` | Comprimir las ancas, estirar el lomo y cerrar los incisivos. Distinguir el mentón bajo, el chasquido corto y la mordida ascendente de `SWEEP`. Tras salto o galope, las patas delanteras frenan el hocico. |
| 2 · Vigía sin carne | `THRUST CUT LOW RISE FEINT` | Pie y punta avanzan en la estocada. Subir y bajar la espada en el corte, ceder una rodilla en el bajo y alzar desde ella en el ascendente. La finta anuncia arriba y entra por debajo. Recoger el codo al girar. |
| 24 · Soldado del umbral | `CUT LOW THRUST RISE SLAM` | La bota sostiene el giro de la espada corta y la mano libre equilibra. Retraer el codo para pinchar, flexionar para subir y armar alto para caer. Al frenar despejar la línea de las piernas. |
| 25 · Porteador febril | `SWEEP THRUST SLAM LOW RISE` | El hombro inicia el péndulo y el codo conduce el cáliz. `THRUST` exige arco corto con la campana. Para subir o caer cambiar la altura del apoyo. Dejar que el torso absorba el contrapeso de la carga dorsal. |
| 26 · Lancero de ronda | `THRUST CUT LOW FEINT SLAM` | La mano trasera empuja la lanza y la delantera conserva el eje. Para cortar o caer, girar ambas sobre el apoyo. La finta retira la punta y el codo la recoge antes del giro. |

### Rango C

| ID y rival | Repertorio | Impulso, contacto o emisión y frenada |
|---|---|---|
| 3 · Homúnculo | `SWEEP POUNCE LOW RISE SLAM RUSH` | Mandíbula en `SWEEP` y patas en el cepo aéreo `POUNCE`. La grieta de `LOW` sale de la garra y avanza por el suelo. `RISE` cierra la pinza alta dejando hueco debajo. `SLAM` pulsa desde el pecho con centro seguro y `RUSH` proyecta la mirada desde el ojo. Replegar las garras y recuperar el apoyo antes de otra presa. |
| 4 · Lobo del alba | `POUNCE LOW CUT RUSH RISE FEINT` | Las ancas lanzan el salto y la carrera. La nuca dirige la mordida y las patas delanteras frenan. Para los arañazos apoyar la pata contraria, bajar el hombro en el rasante y alzarse en el ascendente. El amago cambia de zarpa. |
| 5 · Murciélago de sangre | `DIVE CUT POUNCE LOW RISE BOLT` | La batida sostiene el pecho. En picado cae de cabeza, en salto adelanta la boca y en las pasadas alterna la garra que alcanza. Abrir alas al frenar. El soplo sale de la boca y conserva el turno de la garra. |
| 27 · Salteador de nichos | `POUNCE LOW CUT FEINT RISE SLAM THRUST SWEEP` | La pierna carga el salto con cuchillo. El codo recoge la estocada, la muñeca prepara el revés y el hombro diferencia ascenso y caída. La finta sale baja. Aterrizar antes de enlazar. La cola sigue la pelvis. |
| 28 · Carcelero del hierro | `SLAM SWEEP CRUSH RUSH RISE LOW` | La pelvis precede a la coraza. Ambos guantes sostienen la maza. Tras el paso, hacer girar las púas en barrido o ascenso. Separar el descenso del aplastamiento sostenido. Recoger con ambos codos y devolver peso al talón. |
| 29 · Acólito del rescoldo | `SIGIL SWEEP BOLT LOW RISE WAVE REAP` | De la cadera al hombro y la anilla. La cadena tensa arrastra el incensario en los arcos. La brasa sube para marcar, sale de frente para disparar y baja a la losa en la onda. Amortiguar el péndulo con el codo. |

### Rango B

| ID y rival | Repertorio | Impulso, contacto o emisión y frenada |
|---|---|---|
| 6 · Viuda del velo | `SIGIL SWEEP BOLT REAP LOW FEINT WAVE` | Del pie trasero al hombro y al asa. La campana barre a media altura, cae en la siega y baja con el cuerpo en el rasante. La finta ofrece la mano. El cristal al tañer dirige marca, disparo u onda. Recoger el asa antes del paso del velo. |
| 7 · Hiladora de luto | `REAP LOW SWEEP RISE SIGIL THRUST FEINT` | Ambas manos giran la guadaña sobre el apoyo. El arco largo siega, baja o remonta. Para alcanzar de frente, guiar el extremo curvo con el asta. En la marca seguir la hoja. Frenar con el segundo agarre antes de invertir. |
| 8 · Oráculo del fango | `SIGIL FROST BOLT QUAKE WAVE` | Plantar ambos pies. El amuleto sube para los meteoros de `SIGIL`, apunta al suelo para escarcha, sale del codo para el disparo y barre bajo para la onda. Descargar ambos brazos en el temblor. El brazo libre equilibra la vuelta. Solo magia. |
| 30 · Fosero de la peste | `REAP SLAM LOW RISE CUT FEINT WAVE SIGIL` | El puño trasero pivota y el delantero guía el pico. Siega diagonal, golpe a plomo, bajo a la pierna, ascenso largo o corto (`CUT`) y finta con caída. Onda y sello nacen del pico en tierra. Retirar el hierro antes de rodar. |
| 31 · Necrófago errante | `POUNCE RISE SWEEP FEINT RUSH QUAKE LOW WAVE` | La garra sana se arma sobre la mandíbula en el alto y cruza a rodilla en el bajo. Distinguir el salto de la carrera por la recepción, y la finta del barrido por la recogida previa. El cristal anuncia la onda y la garra golpea la losa en el temblor. El brazo fracturado sigue por inercia. |
| 32 · Ballestero de guardia | `BOLT CUT LOW RISE THRUST SLAM FEINT` | La mano delantera guía el carril y la culata transmite el retroceso al hombro. `BOLT` lanza un virote físico. Recuperar la cuerda y el agarre. En corto bajar, elevar, empujar o amagar con el frente de la ballesta, sin disparar. |

### Rango A

| ID y rival | Repertorio | Impulso, contacto o emisión y frenada |
|---|---|---|
| 9 · Verdugo de hierro | `SLAM SWEEP CRUSH REAP RUSH RISE LOW QUAKE` | Piernas y tronco ponen en marcha el hacha a dos manos. Separar el descenso, el remate sostenido y el impacto de suelo. En carga o siega dejar salir el filo antes de devolver el mango al pecho. |
| 10 · Toro del bronce | `RUSH SLAM CRUSH QUAKE POUNCE RISE SWEEP WAVE` | El apoyo impulsa la embestida con la cabeza baja. El martillo requiere palanca de los brazos para barrer, remontar o caer. Plantar al terminar el salto. En temblor y onda la cabeza del martillo conduce el peso a la losa. |
| 11 · Carnicero del pozo | `SWEEP RUSH FEINT REAP LOW CRUSH THRUST SLAM` | El hombro arrastra la cuchilla ancha. Cerrar el arco de siega o presentar el extremo de frente sobre el paso. La cadena acompaña la frenada por inercia. El brazo armado debe recobrar margen después del golpe pesado. |
| 33 · Decapitador de leva | `SLAM LOW CRUSH RISE SWEEP RUSH` | El hombro alza la hoja pesada. El paso lleva al barrido o al corte bajo. La rodilla impulsa el ascenso. Al descargar o aplastar, el codo y el apoyo delantero absorben el peso de la hoja antes de otro arco. |
| 34 · Escribano de espinas | `THRUST REAP RUSH CUT RISE FEINT SLAM` | La pierna inicia el fondo y el codo libera la punta fina. Diferenciar la estocada del corte de muñeca y el arco de siega. La mano libre compensa al elevar, caer o retirar la hoja tras una finta. |
| 35 · Vicario menguante | `SIGIL REAP WAVE FROST BOLT RISE THRUST` | Desde el apoyo, elevar el báculo desde la cintura y sostener la media luna sobre la marca. Su extremo orienta el disparo, la onda y la escarcha. Para el contacto barrer o presentar el asta y retirar el codo al frenar. |

### Rango A+

| ID y rival | Repertorio | Impulso, contacto o emisión y frenada |
|---|---|---|
| 12 · Devorador de escarcha | `POUNCE FROST RISE WAVE RUSH QUAKE SWEEP DIVE` | Bajar la cabeza entre los hombros y comprimir las piernas para proyectar las garras. Abrir el torso al remontar y amortiguar la caída. En la descarga helada bajan ambas manos. La onda sale hacia la losa y el temblor carga el suelo. |
| 13 · Coloso de sal | `FROST SLAM QUAKE WAVE CRUSH BOLT REAP RISE` | El apoyo ancho aguanta los puños de roca. El hombro empuja el arco lateral o alza la masa para dejarla caer. Mantener el peso abajo en el temblor y recoger los nudillos tras orientar la escarcha, la onda o el disparo. |
| 14 · Ciervo del hambre | `RUSH REAP RISE POUNCE FROST FEINT CRUSH WAVE` | Desde la espera, las pezuñas impulsan el avance y el salto. Los hombros conducen las garras por el arco y compensan el peso de las astas al frenar. Seguir las uñas en la escarcha y la onda. |
| 36 · Horno ambulante | `SLAM SWEEP QUAKE CRUSH RUSH RISE ERUPTION` | La base de hierro soporta la inclinación del cuerpo. El hombro mueve el brazo metálico al golpear o barrer. En temblor el peso queda abajo. En erupción el brazo sube desde la rodilla. Asentar la masa antes de cargar. |
| 37 · Corsario de la sima | `RUSH REAP SWEEP LOW SLAM RISE WAVE` | El torso acompaña el balanceo del ancla. El avance permite cerrar el arco con la uña, que también guía la onda hacia la losa. Al caer o remontar, compensar con el brazo libre y recoger el ancla sin soltarla. |
| 38 · Buzo del arrecife | `SWEEP SLAM THRUST CRUSH QUAKE FROST RUSH` | La bota planta y el hombro adelanta el guante de púas. Presentar los nudillos de frente, barrer o dejar caer el peso. Orientar a losas para escarcha y temblor. Flexionar bajo la escafandra al frenar. |
| 39 · Novia de la resaca | `SIGIL FROST WAVE BOLT RISE REAP SWEEP` | El hombro guía la caracola desde la cintura hacia la marca. Inclinarla para escarcha y onda o dirigirla al frente para el disparo. En corto su extremo sigue el arco del brazo. El manto continúa al recoger la mano. |
| 40 · Señuelo abisal | `POUNCE LOW RISE THRUST FEINT DIVE SLAM BOLT` | El apoyo comprimido lanza el cuerpo y el brazo largo presenta la garra al saltar, entrar o barrer bajo. El otro brazo estabiliza al frenar. Distinguir la luz de la frente del extremo de la mano usado como referencia del disparo. |
| 41 · Prior del musgo | `THRUST REAP SIGIL RUSH WAVE SLAM RISE FEINT` | La mano trasera hace palanca y la otra guía la hoja de la lanza. En fondo conservar el eje, en siega girar ambos agarres. El extremo sube desde la cintura para el sello y baja en la onda. Recoger sin separar las manos. |

### Rango S

| ID y rival | Repertorio | Impulso, contacto o emisión y frenada |
|---|---|---|
| 15 · Caballero del ocaso | `THRUST CUT RISE FEINT CRUSH SWEEP RUSH LOW REAP` | La espada sale del codo en la estocada y del giro de cadera en los cortes. Recoger la hoja sobre el apoyo antes de amagar, desviar o rematar. Dejar que la capa termine detrás del torso. |
| 16 · Cuervo de la lanza | `DIVE THRUST FEINT RISE POUNCE SWEEP RUSH BOLT CUT` | Impulsar el picado o el salto desde las piernas. Dos manos guían el asta y la curva del extremo distingue barrido de estocada. Retraer el codo tras emitir desde el extremo o cerrar la guardia. |
| 17 · Custodio hueco | `REAP SLAM CRUSH QUAKE THRUST FEINT RISE WAVE RUSH` | El guante inicia el giro y la cadena debe tensarse para que llegue la bola. Incluso el alcance frontal necesita tensión previa. Dejar caer la masa en temblor u onda y recoger la cadena antes del desvío. |
| 42 · Jabalí del diezmo | `RUSH SLAM CRUSH QUAKE SWEEP POUNCE RISE LOW` | Las pezuñas impulsan la carga o el salto. Al plantar, el hombro pone en arco la cabeza del martillo. Bajar el centro de masa para el golpe bajo y sostener el peso en la losa al provocar el temblor. |
| 43 · Avispa de ámbar | `DIVE THRUST RUSH RISE FEINT REAP SLAM BOLT` | El paso coloca el cuerpo para picar y la extensión dirige el estoque. Recoger el codo tras la punta, el ascenso o la siega. La mano libre equilibra el retroceso del disparo. Distinguir las alas visibles de la suspensión continua. |
| 44 · Tocón de la horca | `SLAM SWEEP CRUSH QUAKE RISE RUSH ERUPTION WAVE` | Las piernas anchas sostienen el giro de los puños de roca. Los nudillos caen y se mantienen abajo en el temblor. En la erupción suben desde la carga baja. Orientar la onda al suelo y frenar con las dos plantas. |
| 45 · Zorra de las ofrendas | `CUT FEINT THRUST LOW RISE POUNCE REAP SLAM BOLT` | Bajar la cadera y esconder el cuchillo tras el amago. El hombro conduce el arco y el codo la entrada de punta. Recibir el salto antes de cambiar de altura. La mano armada guía el disparo y la cola acompaña la salida. |
| 46 · Grulla de los votos | `REAP THRUST DIVE FEINT RISE SLAM SWEEP WAVE SIGIL` | El apoyo sostiene la rotación de la hoz. La curva de la hoja alcanza al cerrar el arco, incluso en la entrada frontal. Recogerla tras el descenso antes de elevar la mano para marcar o dirigirla a la losa para la onda. |
| 47 · Relojero de vísperas | `SLAM REAP CRUSH QUAKE RUSH FEINT RISE SIGIL BOLT` | Plantar al compás. El codo inicia la oscilación de la maza y las púas llegan después. Mantener el peso en el temblor. El péndulo guía el sello y la cabeza apunta el disparo. Frenar la masa antes de invertir. |
| 54 · Centinela del juramento | `THRUST CUT LOW RISE FEINT CRUSH RUSH POUNCE SWEEP` | De la bota a la cadera y al hombro de espada. La punta sale al plantar en la carrera. Amortiguar el salto antes de girar. La finta ofrece arriba, el revés cruza a las costillas y el aplastamiento carga sobre la nuca. Rehacer guardia antes de desviar. |

### Rango S+

| ID y rival | Repertorio | Impulso, contacto o emisión y frenada |
|---|---|---|
| 18 · Serafín caído | `DIVE REAP BOLT SIGIL FEINT RISE SWEEP POUNCE QUAKE RUSH` | Elevar los hombros y flexionar las piernas para lanzarse. Las garras largas cierran al caer y suben con el pecho al remontar. El apoyo recibe el temblor. Seguir la mano adelantada en disparo y marca, sin atribuir empuje a alas ausentes. |
| 19 · Ángel del sudario | `THRUST DIVE RISE FEINT BOLT REAP LOW SIGIL RUSH CRUSH` | En suspensión, el pecho conduce la punta de la lanza. La extensión recta contrasta con el descenso diagonal y la siega. La apertura de las alas y el repliegue del codo contienen el avance. La punta dirige el disparo y el sello. |
| 20 · Pontífice de la muda | `SIGIL THRUST BOLT WAVE ERUPTION QUAKE FEINT DIVE REAP SWEEP` | Plantar y girar el torso bajo el cuello para guiar el báculo curvo. `DIVE` entra a ras del suelo. El extremo dirige sellos, disparo, onda y erupción. Sostener la base en el temblor y retirar el asta antes de otro arco. |
| 48 · Bastión del rubí | `RUSH SWEEP THRUST SLAM QUAKE CRUSH RISE REAP FEINT` | La coraza avanza con el hacha baja y el antebrazo libre cubre el pecho. En la entrada frontal manda el filo curvo. El doble filo alcanza pronto la losa. Retirarlo antes de remontar, sobre todo tras el temblor. |
| 49 · Iria del cristal | `THRUST FROST RISE DIVE SWEEP FEINT SIGIL BOLT WAVE` | La pierna inicia la estocada y el hombro la caída. La mano libre guía el hielo separada del eje de la lanza. Distinguir la franja, la marca, el disparo y la onda por la orientación del cristal. Recoger el asta antes de invertir. |
| 50 · Alcaide de la jaula | `SLAM REAP RUSH CRUSH QUAKE RISE ERUPTION SWEEP LOW` | El paso carga el martillo y el brazo libre estabiliza la jaula. Separar barrido bajo, siega y caída pesada. El temblor termina en la losa y la erupción tira hacia arriba. Amortiguar el rebote antes de recobrar altura. |

### Rango S++

| ID y rival | Repertorio | Impulso, contacto o emisión y frenada |
|---|---|---|
| 21 · Rey de las cenizas | `SWEEP SIGIL CRUSH FEINT BOLT QUAKE REAP THRUST RUSH RISE ERUPTION` | La pierna trasera impulsa espada y coraza. Diferenciar el fondo de punta de los arcos de hombro. El filo guía sello, disparo y erupción. Descargar a la losa en temblor y sacar la espada del suelo antes de retomar presión. |
| 22 · Draco de la caldera | `ERUPTION SWEEP QUAKE WAVE BOLT RUSH SLAM POUNCE CRUSH REAP DIVE` | El tronco lanza la garra desde apoyo terrestre, también en `POUNCE` y `DIVE`. Dar salida al arco antes de plegar el codo. Distinguir el impacto de suelo de la marca de erupción. La garra orienta onda y disparo. |
| 23 · Soberano sin sepulcro | `THRUST RUSH FEINT CRUSH RISE DIVE LOW REAP WAVE SIGIL CUT` | Desde suspensión, el hombro arma la espada y el puño la dirige al frente o en arco. Retraer el arma pesada hacia el costado al frenar. Conservar visible su extremo al orientar la onda y la marca. |
| 51 · Sol insepulto | `ERUPTION SWEEP SIGIL BOLT QUAKE REAP RISE THRUST WAVE CRUSH` | El hombro eleva el cetro sin tapar la corona y la mano libre acompaña la marca. El sol del extremo orienta disparo, onda y erupción. Para el temblor pesa abajo. En corto el brazo barre, empuja y recoge el cetro. |
| 52 · Ciempiés de la guerra | `THRUST FEINT RISE RUSH CUT SWEEP DIVE CRUSH SLAM LOW` | Paso corto bajo las placas y codo recogido para liberar el sable. El giro conduce los cortes, la finta cambia de altura y la pierna absorbe la caída. Devolver el filo al costado antes de otra aceleración. |
| 53 · Draco del último faro | `SWEEP THRUST CRUSH QUAKE DIVE RUSH FEINT RISE WAVE ERUPTION BOLT` | La pierna sostiene la embestida, la punta de espada y el descenso. El brazo libre equilibra la siega o el ascenso del arma. La descarga baja provoca temblor, la subida guía erupción y el filo dirige onda o disparo. Recoger tras el arco. |

### Rango X

| ID y rival | Repertorio | Impulso, contacto o emisión y frenada |
|---|---|---|
| 55 · Patriarca del alba | `POUNCE LOW CUT RUSH RISE SIGIL` | Las ancas impulsan la carga y el salto. La mandíbula sujeta el hacha y la nuca orienta la hoja en corte, rasante o ascenso. El tren delantero recibe el peso y la cruz absorbe la vuelta. El rubí anuncia los cinco conjuros detallados abajo. |

### Las cinco artes del Patriarca

En `scripts/wolf_skin.gd` se usa la pose de finta para montar el conjuro. El repertorio real lo identifica como `SIGIL`. Las patas estabilizan la cruz, la nuca orienta el hacha y el rubí marca la emisión. Permitir que la nuca acompañe la hoja antes de otro impulso. Para cada arte, conservar en furia la ventana de peligro propia aunque cambie la anticipación.

| Arte | Impulso y recorrido | Salida que debe seguir disponible |
|---|---|---|
| Eclipse · `ECLIPSE` | Levantar el hacha y orientar el foco hacia una sola marca fija. | Apartarse del centro señalado. |
| Marea · `TIDE` | Bajar la hoja para abrir dos frentes que parten de la marca y se alejan en sentidos opuestos. | Saltar el frente bajo. El centro queda libre al abrirse. |
| Lluvia · `RAIN` | Sostener el foco alto mientras cae la primera columna y después los pares laterales. En furia pasan de tres a cinco columnas. | Conservar los huecos entre columnas y el desfase entre pares. |
| Pinza · `PINCER` | Llevar la cabeza hacia la línea de salida. Los dos frentes empiezan separados, se cierran y se cruzan. | Abandonar el sector de cierre o atravesar un frente con una esquiva. |
| Falla · `FAULT` | Cargar la nuca y plantar el filo. Al golpear, el frente parte de la hoja hacia dentro o hacia fuera según dónde quedó la presa. | Saltar o salir de la trayectoria. El frente ya lanzado conserva su sentido. |

### Guardianes de bóveda

El rango del libro y el papel de guardián son independientes. Revisar también el encuentro con `e.warden` en cada fila de `scripts/territories.gd`. Las comprobaciones de enlace siguientes corresponden a variantes del repertorio existente. Cada entrada conserva su anatomía, su foco y su recuperación.

| Bóveda | ID | Qué vigilar entre acciones |
|---|---:|---|
| Cripta del diezmo | 55 | Distinguir la frenada del hacha de la plantada mágica y medir los huecos de las cinco artes en las dos fases. |
| Raíces del patíbulo | 44 | Levantar los puños tras el temblor antes de volver a barrer. |
| Archivo de las ánimas | 20 | Conservar el apoyo terrestre al entrar de frente tras orientar el báculo. |
| Caverna de las agujas | 49 | Retirar la palma que guía el hielo antes del nuevo fondo de lanza. |
| Cárcel de la cumbre | 50 | Recuperar el martillo desde la losa antes de cargar una siega. |
| Tumba del sol | 51 | Cerrar el gesto de marca y reorientar el cetro para el barrido. |
| Fragua de los gigantes | 22 | Mantener el impulso de las garras a ras del terreno tras una erupción. |
| Bodega de los náufragos | 53 | Separar el frente de la onda de la nueva extensión de la espada. |
| Gruta de los ahogados | 19 | Frenar el descenso antes de orientar de nuevo la punta. |
| Pagoda de las máscaras | 47 | Terminar la oscilación de la maza antes de levantar la siguiente marca. |
| Basílica invertida | 23 | Volver a la línea del pecho después de la siega antes de proyectar la espada. |
| Mina del bronce | 10 | Recibir la embestida sobre los pies antes de barrer con el martillo. |

## Límites de esta ficha

- Un enlace requiere que el extremo pueda alcanzar al blanco desde el apoyo real. Si falta espacio, conservar la recuperación y volver a medir. Para los ID 15, 16, 17 y 54, distinguir la postura de desvío de la carga de la réplica. El paso del velo de la Viuda y la voltereta del Fosero son desplazamientos independientes del golpe.
- Esta lectura combina las fichas, las ilustraciones y el montaje. No acredita por sí sola el ajuste de las manos, el origen exacto de cada emisión ni el contacto en partida. En herramientas curvas, cadenas y puños comprobar especialmente el extremo real frente al alcance común. En el Serafín, el Rey y los demás perfiles con láminas compartidas, comprobar el montaje activo antes de atribuirles un gesto exclusivo.
- Para reproducir la revisión, consultar [gestos y controles](Combate_F_C_X.md), [contactos anteriores](Contacto_F_C_X.md), [magia](Magia_Enemigos.md) y las fichas de [Murciélago](Murcielago5.md), [Salteador](Salteador27.md), [Porteador](Porteador25_trazo.md), [Acólito](Acolito29.md) y [Oráculo](Oraculo8.md). Los datos históricos sirven para comparar. Las decisiones de combate de esta revisión requieren validación en ambos sentidos, con y sin efectos.
