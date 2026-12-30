# Combate de Echoes of Dawn · F, C y X

## Rango F · Lectura de la hoja y del asta · 30 de diciembre de 2026

Revisión visual pendiente de valoración. En [el intercambio de 20:02 a 20:06](https://www.youtube.com/watch?v=3ctGUzTtAyQ&t=1202s) el reflejo anticipa el movimiento y el arco queda detrás del arma. En el patio, el arco fijo del Soldado pasaba sobre el casco y el aviso del Lancero aparecía por encima de la madera. Ambos usan ahora la punta calculada por su malla. La estela recoge hasta 110 ms de su trayectoria. Se corta al cambiar de lado o de ataque y se detiene durante la pausa de impacto.

Se conserva el ritmo 60/10/30 con las ventanas de juego vigentes. Los tiempos siguientes son preparación, ventana activa y recogida en milisegundos. La referencia de contacto sigue siendo la [ficha de tiempos](Tiempos_Bestiario.md). Las colisiones, el avance, la esquiva y los costes permanecen iguales.

### Soldado del umbral · ID 24

Se conserva la hoja corta de `Soldado24_poses.png` y la mano libre como contrapeso. Como en el Fosero, la señal sale del extremo que golpea. Como en el Necrófago, la recogida empieza por el brazo antes de recuperar el apoyo. Cerca del blanco recoge el codo y reserva la extensión para el final. El corte gira sobre la bota y la estocada empuja en línea, ambos con 500/50/280. El bajo sale al flexionar las rodillas con 496/50/278. El ascendente sube desde esa flexión con 360/50/202. El mazazo carga alto y conserva la marca en el suelo con 500/60/280.

A 1,02 u entre apoyos, la punta en guardia estaba a 1,06 u del Soldado en la captura inicial. Tras el ajuste, durante un segundo de espera a 60 Hz quedaron al menos 0,23 u hasta el eje de la heroína. En contacto, el corte llegó a 0,86 u de altura y el bajo a 0,44 u.

### Lancero de ronda · ID 26

Se conserva el largo rígido de `Lancero26_v3_escala.png`. Del Fosero se toma el trabajo de las dos manos sobre el mango. La trasera desliza sobre el asta al acortar la distancia y la delantera baja la punta. Del Necrófago se toma la separación entre el impulso y la frenada. La estocada avanza sobre el eje, el corte pivota sobre las manos y el bajo inclina el hierro hacia los pies. Los tres usan 500/50/280. En la finta hay 440 ms previos de retirada y un reflejo tenue, seguidos de 500/50/280. Para el mazazo el torso acompaña la caída del asta con 500/60/280 y se mantiene el aviso del suelo.

A 1,02 u de separación, la punta horizontal estaba a 1,84 u del Lancero. En la guardia alta quedaron al menos 0,27 u hasta el eje de la heroína durante el mismo segundo. En contacto la punta llegó a 1,07 u de altura en la estocada y a 0,35 u en el bajo.

### Comprobación en Godot

- `guard_steel` pasó 180 casos con ambos perfiles, tres distancias y 30, 60 y 120 Hz. Comprueba espera, longitud, primer daño, retirada y reinicio del trazo. La revisión visual cubrió las diez acciones en ambos sentidos con y sin efectos. La comparación a media velocidad usa la misma cámara y el blanco inmóvil e invulnerable para aislar el gesto. La prueba de daño sí usa vida real.
- Pasaron `soldier`, `lancer`, `skeleton_guards`, `bestiary`, `homunculus_motion`, `parry`, `rival_contact`, `combat_weapons` y `combat_poses`. Se comprobaron 672 golpes de armas cortas, 450 interrupciones y 282 cruces.
- Sigue pendiente la revisión general de `rival_turn` y `rival_continuity`. La primera repite las aserciones del registro anterior. Los fallos de continuidad corresponden a otros rivales. En la segunda ejecución de `rival_impact` fallaron solo las 72 comprobaciones del ID 7, que se estaba ajustando en paralelo.
- En ventana y en segundo plano se midieron 122 imágenes del patio con dos mazazos del Lancero por resolución. Las llamadas de dibujo aumentaron en unas 1,2 por imagen. La tabla recoge los FPS medios. La variación entre pasadas impide atribuir los cambios de FPS al retoque. Queda probar en primer plano y en Steam Deck.

| Resolución | Antes | Después, primera pasada | Después, segunda pasada |
|---|---:|---:|---:|
| 1280 × 720 | 61,1 | 52,2 | 62,1 |
| 1920 × 1080 | 55,2 | 51,5 | 53,5 |
| 3840 × 2160 | 21,4 | 21,4 | 21,5 |

## Contornos de los perfiles

Los seis F, los seis C, el Patriarca y la Viuda usan tinta local en las zonas oscuras. El material distingue sus mallas con la banda vertical 128, que se retira antes de muestrear el atlas. Las sombras del suelo conservan sus coordenadas. El Ballestero lleva el tratamiento en su ilustración oliva.

Comprobación de las poses del libro en ambos sentidos en Godot. Se conservan las ventanas 60/10/30 y los alcances de las fichas de contacto. Pasó rival_contact con 160 golpes a 30, 60 y 120 Hz. Pendiente comprobar todas las variantes con iluminación y efectos en sala.

**Revisión jugable del 29 de diciembre de 2026. Pendiente de valoración del equipo.** Las [fichas de contacto](Contacto_F_C_X.md) recogen el aviso, la ventana de daño, la recuperación, el alcance, el desplazamiento y el primer impacto de cada gesto en los dos sentidos.

La revisión abarca a los seis F, los seis C y el Patriarca del catálogo. Se incluyen aparte los doce encuentros que adquieren rango X en las bóvedas. Hay 25 encuentros y 24 identidades, porque el Patriarca combate con 96 de vida en el patio y 158 en la Cripta del diezmo. El modo de práctica del proyecto sigue activo. Las pruebas de bóvedas instancian los guardianes en memoria. El visor los traslada al patio sin otorgar progreso.

## Cómo probar el cambio

Abrir **visor_combate** en Tests de Lemon Studio o ejecutar `"$GODOT" --path . --script res://tools/visor_combate.gd`. Se inicia un duelo con fijación de blanco, vida y costes normales. Se respetan las acciones de entrada. Estos son los valores iniciales de teclado y mando Xbox.

| Acción del visor | Teclado | Mando | Acción reasignable |
|---|---|---|---|
| Siguiente rival | T | Cruceta abajo | `practice_next` |
| Rival anterior | Y | X | `practice_form` |
| Repetir desde el lado contrario | O | Y | `practice_kill` |
| Ver u ocultar el contacto | Tab | RB | `target_next` |

Con el contacto visible, el dorado anticipa el alcance físico **desde la posición actual**. Puede avanzar con la zancada. El rojo muestra la zona activa. La marca blanca sigue los pies de la protagonista. En golpes cuerpo a cuerpo, la línea turquesa indica el alcance del arma y el círculo muestra la superficie del rival. Se llena al coincidir la ventana y la distancia. El visor muestrea el suelo del patio cada 0,02 unidades y consulta las mismas funciones que resuelven el daño. Su ayuda visual es aproximada y solo se dibuja si se pide.

Para valorar el tacto, conviene ocultar la ayuda visual y repetir tres enfrentamientos.

1. Dejar que el Lancero prepare una estocada y pasar a su espalda. Repetir con el Vigía cuando eleva la espada. El cuerpo debe recoger el arma antes de volver a encararse.
2. Esperar bajo la Pinza del Homúnculo y repetir saltando en el mismo sitio. El hueco bajo la garra permite quedarse dentro a ras del suelo. Saltar pronto expone al personaje.
3. Ante el Patriarca, atraer el salto a media distancia y cruzar cuando despegue. Acercarse de nuevo y comparar un corte con la lluvia de sellos. El corte admite desvío. Los sellos requieren salir de la zona o esquivar el pulso.

## Qué enseñan los referentes

### Hollow Knight: Silksong

En el [tráiler de lanzamiento](https://store.steampowered.com/app/1030300/), entre 42,6 y 44,1 s, se encadenan un corte contra un rival aéreo, un cruce y un ataque desde arriba. El destello y el rebote permiten seguir el resultado con ambos cuerpos en movimiento. La [guía del duelo con Lace](https://www.gamesradar.com/games/action/silksong-lace-boss-guide/) distingue entrada, salto y guardia con réplica. [Team Cherry explica también el compromiso de la cura](https://www.teamcherry.com.au/blog/post-e3-wrap-silksong-systems-update).

En Echoes, la orientación se decide al iniciar la acción. El rival que ya se ha comprometido sigue su trayectoria al cruzarlo. Se preservan el rebote aéreo propio y los huecos de los ataques altos. La IA observa salto, cura y alcance efectivo antes de contestar. Al interrumpir una carga, la postura conserva el punto desde el que se soltó el ataque.

### Castlevania: Belmont’s Curse

Se tomó la entrega publicada el 15 de octubre de 2026 según [Konami](https://www.konami.com/games/castlevania/belmonts_curse/us/en-us/). En el [vídeo de juego comentado](https://www.youtube.com/watch?v=eyZIGR9W-r0) distribuido también en [Steam](https://store.steampowered.com/app/4231820/), el tramo de 68,8 a 74,8 s enseña un armado alto, barrido de suelo, cruce superior y réplica. Las guías de [la Muerte](https://mobalytics.gg/gamebase/guides/castlevania-belmonts-curse-how-to-beat-death) y [Medusa](https://mobalytics.gg/gamebase/guides/castlevania-belmonts-curse-medusa-boss) ilustran dos preguntas distintas. ¿A qué altura pasa el peligro? ¿Cuánto terreno deja libre? La [entrevista al equipo](https://news.xbox.com/en-us/2026/07/24/castlevania-belmonts-curse-xbox/) trata la relación entre animación, sonido e impacto.

En Echoes, el brazo y la hoja llegan juntos al primer paso activo. El ascendente conserva su alcance interior mientras el extremo ya sube. El suelo modifica la altura relativa de los dos combatientes. La onda sigue la pendiente y el virote conserva la altura de salida. Las columnas del Patriarca siguen siendo legibles por encima de los cuerpos. El personaje permanece visible al pasar bajo el hocico.

### Dead Cells

Los [consejos de Motion Twin](https://blog.playstation.com/2018/07/10/dead-cells-invades-ps4-august-7-6-tips-for-surviving/) dan valor a atravesar al rival y ganar la espalda. El [tráiler de críticas](https://store.steampowered.com/app/588650/), de 9,6 a 11,1 s, muestra la rapidez del arco y la respuesta localizada en la víctima. El equipo explica el tratamiento del golpe crítico en [su entrevista con 80 Level](https://80.lv/articles/interview-with-the-developers-of-dead-cells).

En el patio se conserva la separación física de los cuerpos. El daño depende del gesto activo. La rodada y el desvío tienen prioridad si se piden a tiempo aunque haya un ataque pendiente. Solo el impacto confirmado añade la pausa y el retroceso correspondientes. Un segundo enemigo conserva su propio reloj durante la pausa local.

Los vídeos sirven para estudiar intención, silueta y respuesta. Sus cortes de montaje impiden deducir tiempos internos fiables. Todas las cifras de esta revisión se midieron en Godot con el código y los recursos de Echoes of Dawn.

## Ritmo 60/10/30 y contacto

Se aplicó la regla de combate del proyecto recogida en `REFERENCIA_ENEMIGOS.md`. El porcentaje organiza la intención de las fases. Se priorizan el tiempo de contacto y la lectura del arma.

- En la mayoría de F y C, la preparación dura de 350 a 500 ms, la ventana física de 50 a 60 ms y el retorno base de 200 a 300 ms. La finta suma el amago. El cepo aéreo del Homúnculo conserva 1210 ms de preparación. El Carcelero conserva 720/60/430 ms en mazazo y aplastamiento, y 650/60/390 en los demás golpes.
- El Patriarca prepara el golpe bajo y el corte durante 430 ms, el ascendente durante 530 ms y el salto o la carga durante 570 ms. Los demás guardianes usan preparaciones de 430 a 720 ms y recuperaciones base del 56 % del aviso. Los perfiles de bóveda se aplican al encuentro con el guardián. El tiempo de viaje de una onda, un virote o una secuencia de columnas se mide aparte.
- Cuando un paso de física agota el golpe, la fracción de tiempo restante entra en recuperación usando la duración de esa fase. Cruzar puede prolongar la recogida para que los pies y el torso vuelvan a orientarse. La pausa de impacto descuenta solo el tiempo que realmente cubre.
- Al recibir daño se detienen los dos implicados 45 ms en el golpe ligero o 82 ms en el pesado. El destello inicial dura 25 ms. La sacudida direccional parte de 2,5 o 4 píxeles de la resolución de diseño y decae en 110 o 160 ms de reloj real. El retroceso se frena contra cuerpos y límites. En cuerpo a cuerpo del jugador, el avance cae al 5 % durante 45 u 80 ms. El desvío normal o preciso conserva su pausa global de 50 o 75 ms. El fallo no dispara la respuesta de daño.
- La cadena de apoyo, pelvis, pecho, hombro, mano y extremo se comprueba sobre la piel dibujada. El cambio de perfil centra el arma antes de invertir la proyección. La estela sigue el barrido o la estocada y no añade alcance. Al aturdir o disolver se conserva la última pose. Las cuatro patas alternan por diagonales durante el trote y liberan el apoyo en el galope.
- El ataque en tierra de la Errante femenina decide al inicio cuánto bajar el cuerpo según su estatura, el desnivel y el blanco bajo alcanzable. La hoja llega con el primer contacto físico incluso si el render salta entre dos poses. Los ataques en el aire y a distancia conservan sus perfiles. Los demás personajes comparten las correcciones de control, contacto y terreno.

### Qué leer en cada duelo

| Rival | Señal que conviene probar | Respuesta y diferencia verificada |
|---|---|---|
| F · Ratero | Daga pegada a la rodilla o estirada | La estocada llega a 2,04. La hoja se retira hasta 1,99 durante el daño. Saltar un bajo deja aún el riesgo del ascendente. |
| F · Roedor | Incisivos y último apoyo | El empuje coincide con el cierre de la boca. Se puede saltar el ataque raso y devolver un corte bajo. |
| F · Vigía | Espada que sube desde el suelo | Alejarse del eje. Al acabar la ventana se conserva alcance hasta 1,33 mientras el interior de la hoja sigue subiendo. |
| F · Soldado | Brazo alto antes del mazazo | Cruzar durante la descarga y castigar el retorno. El arma se recoge sin aparecer de golpe en la espalda. |
| F · Porteador | Peso de la campana y contrapeso de los brazos | El borde se recoge 0,12 durante la ventana. El giro mantiene el agarre. |
| F · Lancero | Punta alineada o finta | Atravesar tras el aviso. La punta conserva su eje en el giro y la estocada no alcanza detrás. |
| C · Homúnculo | Apertura de las garras, pulso o mirada | Mordida, cepo y pinza admiten desvío. Desgarro, sístole y mirada se evitan por posición o rodada. El desgarro avanza desde el suelo. |
| C · Lobo | Compresión del cuerpo antes del salto | Esquivar tras el despegue, entrar por detrás. Se comprobó el apoyo de las cuatro patas al acelerar, frenar y girar. |
| C · Murciélago | Picado o virote | Entra de frente y tarda 260 ms en girar. El virote atraviesa la guardia y conserva la altura de salida. |
| C · Salteador | Salto y separación al aterrizar | El siguiente gesto depende de la distancia. El giro de 340 ms da tiempo a recoger daga y hombro. |
| C · Carcelero | Maza arriba o barrido lateral | Esperar el compromiso de los dos brazos. Su pausa de 82 ms distingue el golpe y la recuperación larga deja una réplica. |
| C · Acólito | Cadena del incensario o marca | La siega se puede cruzar. La onda sigue el terreno y el virote conserva su cota. Ambos requieren esquiva o separación. |
| X · Patriarca | Hacha levantada, salto, carga o cinco sellos | A 4,90 de salida, el salto deja al personaje a unas 4,08 unidades del eje, entre colmillos y filo. A corta distancia puede abrir con corte o bajo. El personaje permanece delante del cuerpo. |

El resto de guardianes comparte el criterio de contacto durante la bóveda. Las siegas con estela a ambos lados conservan daño a ambos lados, incluso después de cruzar. Las fichas separan cada encuentro, las áreas, los disparos y los dos estados mágicos del Patriarca.

### Control, IA y terreno

La entrada se orienta hacia el objetivo válido o la dirección elegida al arrancar. Se reserva el enlace de ataque hasta 140 ms antes de su ventana. Rodar respeta el coste y el enfriamiento, con una reserva de 140 ms o lo que dure el aterrizaje si es mayor. El salto y el desvío pueden anticiparse 75 ms al punto de cancelación permitido. Un impacto, una reaparición o la apertura de un panel eliminan las órdenes pendientes. En la pausa local la reserva del desvío se traduce al reloj real.

La IA contrasta la trayectoria observada con el perfil alcanzable de su cuerpo. Las criaturas que deciden si responden al salto hacen una sola tirada por oportunidad y vuelven a disponer de ella tras aterrizar. Los perseguidores pueden llegar al blanco junto a las dos paredes del patio. Las armas no conectan con enemigos de otro tramo ni desde fuera del área de combate. El mapa, las conexiones y la progresión conservan su configuración.

### Tres gestos revisados en la sala

**Porteador febril.** El empuje conserva la clave interna `THRUST`. El ángulo del cáliz pasa de −0,42 a 0,22 radianes entre carga y contacto. Antes apenas cambiaba de 0,17 a 0,22. El codo inicia la descarga. El borde del bronce avanza 0,85 y baja 0,22 respecto al cuerpo. Ese recorrido define la estela corta. Se verificaron la unión del puño con la venda, el pie de apoyo y el límite de la campana en cada clave activa.

**Murciélago de sangre.** La brasa sigue el hueco entre el colmillo superior y la mandíbula. El torso y las alas acompañan la suspensión hasta que la boca llega al origen del virote. A 60 Hz la separación en la salida pasó de 0,364 a menos de 0,001 unidades. Se repitió a 30 y 120 Hz por ambos lados. El centro del disparo sigue a 0,58 del eje y 1,08 sobre el suelo del lanzador.

**Acólito del rescoldo.** El virote se alinea con la brasa a 1,10 del eje y 1,08 de altura. En la onda baja, el centro del incensario queda a 0,41 y el frente viaja a 0,22. La carga acompaña la cadena y desciende ese último 0,19 al soltarla. Así se distingue el proyectil alto de la amenaza que recorre la calzada. Se comparó el movimiento con el mismo virote, la misma distancia y los dos perfiles.

## Qué cambió en las mediciones

Se usaron Godot 4.8, los recursos de la escena y simulaciones con reloj fijo. Las series comparativas reproducen los mismos gestos con los mismos valores de entrada antes y después de cada ajuste. Cada fila tiene su propio conjunto de muestras. Los recuentos se solapan y se deben leer por separado.

| Medición | Antes | Tras el ajuste |
|---|---:|---:|
| Golpes que alcanzaban la espalda tras cruzar durante el aviso, entre 402 cruces físicos | 78 | 0 |
| Mayor adelanto de la recuperación al pasar de contacto a retorno, a 30 / 60 / 120 Hz | 324 / 160 / 99 ms | <1 / <1 / <1 ms |
| Acercamientos sin golpear durante 12 s en el patio, entre 468 salidas | 17 | 0 |
| Giros en los que la punta recorría más de 0,19 alturas al invertir el perfil, entre 1.410 cruces | 1.108 | 0 |
| Mayor patinaje de una pata en un paso de frenada o arranque del Lobo o el Patriarca, en alturas del cuerpo | 0,324 | 0,054 |
| Interrupciones que perdían la pose congelada o saltaban al recoger, en la serie inicial de 300 | 144 | 0 |
| Casos de desnivel con altura incorrecta en la serie de 1.098 comprobaciones | 12 | 0 |

El barrido físico de referencia incluyó 67 gestos, dos lados, tres frecuencias y tres situaciones por gesto. En total fueron 1.206 ejecuciones de acierto, fallo y cruce. La medición del cambio de fase compara los milisegundos sobrantes del último paso activo con los milisegundos que avanzó realmente la recuperación. El error crecía a frecuencias bajas porque el retorno heredaba la velocidad del contacto.

La segunda pasada interrumpió cada gesto de los trece rivales en carga, descarga y contacto. También se detuvieron las mordidas, carreras, saltos y mazazos del Lobo, el Patriarca y el Carcelero en veinte instantes por técnica. En esas 1.680 interrupciones se mantuvo la pose durante la pausa y el máximo de desplazamiento de la malla quedó bajo 11,4 alturas por segundo. En el giro se comparó la misma parte del cuerpo después de aplicar el signo de su perfil. Las cuatro patas se midieron en la piel del cuadrúpedo.

## Duelos completos

`combat_duels` usa las acciones de combate y un piloto que conoce el reloj de la técnica para comprobar que existe una respuesta. Espera al primer ataque rival, se defiende y replica hasta terminar. Logró 150 victorias en 150 duelos, con 1.822 impactos a favor y dos recibidos. Cada encuentro se ejecutó por ambos lados a 30, 60 y 120 Hz. El piloto da una referencia de ejecución precisa.

`combat_styles` repite cada encuentro a 120 Hz por ambos lados, con tres semillas y cuatro formas de jugar. Los perfiles de defensa reaccionan a la señal de aviso y consultan el estado del ataque. Cada duelo empieza con vida completa. Las celdas muestran victorias sobre intentos.

| Perfil automatizado | F | C | X del patio | Guardianes |
|---|---:|---:|---:|---:|
| Ligero al entrar en alcance, cada 190 ms | 36/36 | 36/36 | 0/6 | 0/72 |
| Pesado al entrar en alcance, cada 480 ms | 36/36 | 36/36 | 0/6 | 0/72 |
| Guardia, desvío, rodada y cura, reacción de 120 a 260 ms | 36/36 | 36/36 | 6/6 | 32/72 |
| Variante ágil con saltos, reacción de 100 a 210 ms | 36/36 | 36/36 | 6/6 | 35/72 |

Los 600 duelos terminaron. En C, el perfil de golpe ligero acabó con una media de 41,67 de vida sobre 70. El ágil acabó con 63. Frente a los jefes fue decisivo defenderse. Los perfiles tienen latencias y decisiones distintas, por lo que la diferencia entre ambos defensores no mide por sí sola el valor del salto. Tampoco predice la tasa de victoria de una persona.

### Seis rivales seguidos

Se repitieron los perfiles contra los seis rivales de cada rango. La vida y los frascos pasan de un duelo al siguiente. La energía y la resistencia se recuperan entre encuentros. Cada combinación de rango y perfil se probó en orden de catálogo e inverso, con tres semillas y dos orientaciones. La serie se detiene al morir. En total se jugaron 96 series y 478 duelos.

| Perfil | Series F superadas | Series C superadas | Rivales F vencidos | Rivales C vencidos |
|---|---:|---:|---:|---:|
| Ligero | 0/12 | 0/12 | 54 | 26 |
| Pesado | 0/12 | 0/12 | 60 | 20 |
| Guardia | 12/12 | 8/12 | 72 | 58 |
| Ágil | 12/12 | 8/12 | 72 | 60 |

El daño acumulado explica por qué cambia tanto el resultado frente a los mismos rivales. En estos recorridos los pilotos no encontraron ocasión de beber bajo sus condiciones de cura. Antes de endurecer un F o C por el resultado aislado, conviene valorar la distancia entre descansos y las oportunidades de curarse en el recorrido real. Se conservaron las cifras de daño, vida y coste.

### Armas, formas y mandos

Se hicieron dos pasadas adicionales de 728 duelos cada una a 120 Hz en el patio. Cubrieron los trece rivales en los dos sentidos, las doce armas del Errante femenino y masculino, y las cuatro transformaciones jugables. En la primera, el piloto venció en los 728. En 18 combates con el Acólito, el sello llegó a completar su ventana fuera del personaje. Esos casos se registraron como falta de contacto porque el piloto ya se había alejado. Al repetir esperando sobre la marca hasta la rodada, los 728 duelos tuvieron un ataque resuelto y terminaron en victoria. Se contaron 2.472 impactos a favor y 16 en contra en esa segunda pasada. La comprobación de la altura exacta de la hoja de las doce armas se hizo en el modelo de la Errante femenina.

Los botones y ejes de combate generados por el juego usan la [selección de cualquier mando de Godot](https://github.com/godotengine/godot/blob/master/core/input/input_map.cpp#L141). Se conserva una configuración existente, también si especifica una única ranura. La prueba adicional inyectó once acciones de entrada en la ventana de Godot con sus teclas, botones y ejes, y después con otra tecla, otro botón de mando y un botón lateral de ratón. Pasaron 55 casos con la ranura 0 y 55 con la ranura 1. Se repitió la recarga seis veces, incluidas tres con asignaciones particulares. El dispositivo, el evento y el número de entradas se conservaron. Se usaron eventos simulados.

## Cómo repetir las pruebas

Ejecutar desde la raíz del proyecto con la configuración del estudio. Las pruebas nuevas usan escenas o instancias en memoria, errores explícitos y código de salida distinto de cero al fallar.

```sh
"$GODOT" --headless --path . --quit
for prueba in rival_impact rival_contact combat_response combat_poses combat_weapons combat_terrain combat_techniques combat_duels combat_styles
do
  "$GODOT" --headless --path . --script "res://tests/$prueba.gd" || break
done
"$GODOT" --headless --path . --script res://tests/combat_styles.gd -- --series
```

| Prueba | Qué comprueba | Resultado |
|---|---|---|
| `combat_response` | Dispositivos, reasignación, orientación, prioridad de entradas, caducidad, aterrizaje, interrupción, avance y pausa con un tercer rival | 508 comprobaciones |
| `combat_poses` | Carga, descarga y contacto interrumpidos, disolución y cambio de perfil, con la piel que se dibuja | 450 interrupciones y 282 cruces |
| `combat_weapons` | Errante femenina, doce armas, estaturas de 148, 167 y 200 cm, cuatro enlaces, dos intensidades y cinco cuerpos de referencia a ambos lados | 1.830 trayectorias físicas, 1.050 disparos y 5.490 primeros contactos |
| `combat_terrain` | Alcance junto a paredes y umbrales, altura sobre pendientes y relación entre suelo y proyectiles | 1.098 comprobaciones |
| `combat_techniques` | 142 variantes físicas y 63 de magia o peligro, con casos de acierto y defensa | 7.002 situaciones, incluidas 1.890 de magia |
| `combat_duels` | Respuesta precisa hasta la victoria con gastos, entradas, ataque y daño reales | 150 duelos |
| `combat_styles` | Cuatro tácticas contra los 25 encuentros y una variante de desgaste con los doce F y C | 600 duelos aislados y 478 en serie |

Las siete pruebas pasaron sin fallos. También pasaron `rival_impact`, `rival_contact`, `player_combo` y `parry` en la carpeta del juego. En las pruebas heredadas conviene revisar la consola además del código de salida. Algunos asertos de Godot solo interrumpen la función donde fallan.

### Imagen, sonido y coste

Se revisaron las entradas y salidas de ataque de los dos perfiles en sala, el movimiento del bestiario, la pausa al impactar y el regreso al apoyo. El visor se recorrió en los 25 encuentros, con 780 lecturas de aviso y contacto. Se comprobó a 1280 × 720 y en un lienzo de Godot de 3840 × 2160. La ventana del Mac se limitó a 3662 × 2060, por lo que la prueba de 4K usó una superficie de renderizado interna.

Los duelos se grabaron a 1920 × 1080 y 30 imágenes por segundo, con cuatro pasos de simulación por imagen. Las dos secuencias de guardianes muestran el primer intercambio de cada uno. Los efectos de combate se grabaron en una ejecución aislada con música desactivada. Se mantuvo la configuración de sonido del proyecto. La repetición de contacto reproduce un paso de 120 Hz por imagen a 30 Hz, sin audio.

La comparación de las dos versiones usa las mismas órdenes y distancias en dos ejecuciones de Godot. Cada lado conserva la escala nativa del encuadre. Se ve el golpe contra el Roedor, el empuje del Porteador, las cargas del Murciélago y el Acólito, el giro del Lancero y el salto del Patriarca. En esta última toma, partiendo a 4,90, el primer paso de contacto pasó de 2,30 a 4,08 unidades de separación. El golpe conserva los 31 puntos de daño.

En la repetición de contacto, la estocada del Lancero quita 14 puntos, la Pinza 17 y el salto del Patriarca 31. Los casos emparejados de desvío, hueco interior y rodada conservan los 70 puntos de vida. La ayuda de contacto solo aparece en el visor.

En un Mac con Apple M3, se midieron cinco series de 2.400 pasos por caso después de 200 pasos de calentamiento. El tiempo medio por paso de física a 120 Hz pasó de 0,047 a 0,049 ms con un rival y de 0,095 a 0,103 ms con tres. El percentil 95 con tres pasó de 0,126 a 0,128 ms. La memoria estática se mantuvo en torno a 150 MB. Estas cifras miden la lógica sin renderizado. Queda medir el cuadro completo en una Steam Deck y comprobar la reasignación con mandos físicos.

### Dónde está cada cambio

| Sistema | Archivos |
|---|---|
| Entrada, ventanas, orientación, contacto con desnivel y pausa | `scripts/game.gd`, `scripts/duel.gd` |
| Postura y trayectoria del arma del personaje, orden de dibujo y efectos | `scripts/origin_weapon.gd`, `scripts/stage.gd`, `scripts/impact_art.gd`, `scripts/rival_art.gd` |
| Decisión y perfil de ataque | `scripts/rival_tactics.gd`, `scripts/rival_mind.gd`, `scripts/homunculus_mind.gd` |
| Fases, apoyos y giros | `scripts/rival_motion.gd`, `scripts/rival_footwork.gd`, `scripts/rival_gait.gd`, `scripts/homunculus_motion.gd` |
| Poses específicas | `scripts/roedor_skin.gd`, `scripts/wolf_skin.gd`, `scripts/soldier_skin.gd`, `scripts/lancer_skin.gd`, `scripts/procession_skin.gd`, `scripts/porter_pose.gd`, `scripts/acolyte_pose.gd` |
| Duelo libre y comprobaciones | `tools/visor_combate.gd`, las siete pruebas de combate y las pruebas ajustadas en `tests` |

## Qué falta por validar

- El estudio debe juzgar la lectura de las nuevas poses y el peso de los golpes con las ayudas del visor apagadas. El piloto conoce el estado del ataque y las series conservan los recursos entre encuentros de un solo rival. Queda valorar la presión con varios rivales simultáneos en una partida jugada por una persona.
- La configuración `PRACTICE_ONLY` de `scripts/territories.gd` se conservó. Los doce guardianes se probaron en sus regiones instanciadas en memoria y en el visor. No se recorrió la campaña desde una partida real.
- Se ejecutaron 41 pruebas. Once se lanzaron desde la raíz y 30 con los mismos scripts y recursos en un entorno que excluye las ayudas de Lemon. En 38 no falló ninguna aserción. También se verificaron el audio de las armas, la rodada con y sin ayuda, la carga de equipo, la elección de rival y los apoyos y agarres de las doce armas.
- `tests/rival_motion.gd` ya se detenía en el aserto de la línea 784. Su función `clock_at` invierte la curva de animación sin recibir el movimiento concreto. Además, `visible_mesh` elige la malla de paso o de ala aunque haya una piel específica en pantalla. El aserto original sigue ahí. La prueba nueva de poses utiliza la piel visible y el reloj real.
- `tests/rival_continuity.gd` pasó de 47 asertos fallidos a 30. Los 30 corresponden al Centinela, ID 54 de rango S, y ya estaban en la referencia inicial. Quedan 27 de avance en pausa, dos de salto entre poses y uno de apoyo. No se intervino en ese rival.
- `tests/rain_contact.gd` se detiene al comparar la tabla de lluvia de la Errante con sus láminas. En las dos versiones difieren los mismos 589 de 12.960 valores. En una comprobación separada se utilizaron las máscaras y celdas que el escenario elige al dibujar, con 60 poses por cada lado de las 24 criaturas distintas. En las 2.880 lecturas hubo al menos doce puntos de superficie y ninguna coordenada fuera de la figura. La tabla de ambiente se mantuvo intacta.
- La carga sin ventana termina con código cero y conserva los mensajes previos de `custom_samplers` al compilar el sombreador del escenario y de objetos pendientes al salir. Algunos scripts heredados informan de un recurso aún abierto al terminar. Las ejecuciones gráficas del visor y las grabaciones se revisaron sin errores de ejecución. Los resultados nuevos son material de revisión del equipo.

## Persecución en el Refugio · 29 de diciembre de 2026

El rival aparece en el mismo sitio. La práctica abarca desde −30 en los Cerezos del umbral hasta antes de −6, fuera de la zona de conversación de la capilla. El rival puede seguir avanzando al perder la fijación de cámara. Las patrullas con recinto propio conservan sus límites.

Godot 4.8, ambos sentidos a 30, 60 y 120 Hz. En combat_terrain los 56 rivales redujeron la distancia de 14 a menos de 10 unidades en cinco segundos o menos. Pasaron las 1.476 comprobaciones de persecución, primer contacto, salida y desnivel. Pasaron widow, rival_contact y combat_weapons. Sin cambios de impulso, alcance ni ritmo 60/10/30. La Viuda mantiene 500/50/280 ms en los golpes físicos. Al incluir su ID en una ejecución aparte de rival_impact pasaron los 852 casos.

La prueba original de impacto excluye a la Viuda por rango. Las aserciones de rival_ai también se reproducen con los límites anteriores. La prueba rival_motion se detuvo al comprobar el fotograma de ataque. Queda pendiente la revisión visual de la guardia y de las secuencias con y sin efectos en el tramo ampliado.

## Apoyo al encadenar ataques · F, C, B y X · 29 de diciembre de 2026

La recogida de cada gesto devuelve los pies a guardia. RECOVER conserva la inercia de pelvis, hombros, agarre y tela sin repetir la apertura ni la elevación del pie. No se modifican los impulsos, los focos de magia ni los tiempos 60/10/30 y contactos de Contacto_F_C_X.md. El Ballestero apoya el retroceso en ambos pies al tirar. El paso de los ataques físicos se conserva.

Godot 4.8. Verificadas las dos componentes de apoyo en 20 880 muestras de recuperación de todo el bestiario, con la curva anterior fuera de los 19 ID de estos rangos. Pasaron 450 interrupciones, 282 cruces, contacto físico y 8064 poses de procession. Pendientes revisión gráfica individual de los demás rivales y guardia al límite. rival_impact señala la clasificación de la Viuda. rival_motion se detiene en 784 y su cálculo de reloj omite la variante de ataque. En el ID 0, movimiento 1, la clave 14 calculada así devuelve 15,92. Persisten errores de shaders sin pantalla.
