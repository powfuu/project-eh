# Fosero de la peste · ID 30

## Referencia integral aprobada por el equipo

La aprobación corresponde a la versión jugable con magia esmeralda y voltereta ampliada. Para futuras revisiones del bestiario, abrir el ID 30 en Godot y comparar a escala de juego, en ambos sentidos, primero sin efectos y después con ellos.

- **Diseño y materiales.** En reposo se distinguen los pliegues negros, la máscara de grafito y el acero frío. La capucha continúa bajo la capa. La lente ámbar guía la mirada y el verde esmeralda identifica el peligro mágico.
- **Marcha y esquiva.** Seguir los pies al acelerar y frenar, el retraso del faldón y el peso del pico. Al rodar recoge el arma, flexiona las piernas, gira sobre el hombro y recupera el apoyo. La distancia cambia según el espacio disponible.
- **Animación y contacto.** Comparar el golpe pesado con el ascendente. En el primero cae el peso del hierro. En el segundo las piernas impulsan el giro desde abajo. La mano trasera hace palanca y la delantera guía el asta. El gesto debe explicar el alcance incluso sin destello. Revisar la tabla 60/10/30 y la vuelta a guardia.
- **Magia y decisiones.** Observar cómo planta los pies y golpea el suelo. La onda avanza y el sello sigue al jugador hasta fijarse. Cada aviso permite una respuesta distinta. Comparar la retirada ante una carga cercana con el avance tras dos conjuros.

Trasladar a cada rival la relación entre diseño, peso, intención y respuesta del jugador. Elegir gestos, colores, habilidades y distancias propios de su identidad y rango. El Necrófago sigue siendo referencia de impulso y contacto.

## Historial de revisiones

Las propuestas y valoraciones pendientes que aparecen a continuación describen etapas anteriores. Para el repertorio actual rigen la tabla de tiempos y las secciones desde «Repertorio vigente sin estocada» hasta «Tinta esmeralda».

Revisión del 29 de diciembre de 2026, pendiente de valoración visual. Se conserva el dibujo de Guardia_corte, el pico de dos puntas y los dos agarres. El apoyo trasero carga el torso y la mano atrasada hace palanca mientras la delantera dirige el hierro. El peso termina en el pie adelantado. El pico frena y vuelve a guardia.

## Ritmo 60/10/30

Tiempos base en milisegundos. El contacto breve prima sobre el porcentaje exacto. Los tiempos excluyen las pausas adaptativas.

| Acción | Carga | Contacto | Recogida | Impulso |
|---|---:|---:|---:|---|
| Barrido | 500 | 50 | 280 | Carga alta y descarga diagonal hacia el torso |
| Golpe pesado | 500 | 60 | 280 | Pico sobre la cabeza, peso hacia el suelo |
| Corte bajo | 500 | 50 | 280 | Descarga desde el hombro hacia la pierna adelantada |
| Ascendente | 428 | 50 | 240 | Flexión de piernas y empuje alto |
| Corte ascendente corto | 500 | 50 | 280 | Flexión de rodillas y giro del mango desde abajo |
| Finta | 500 | 50 | 280 | Amago previo de 440 ms y descarga desde arriba |

## Verificación en Godot 4.8

Ambos perfiles, seis acciones sin efectos y 24 capturas de preparación y contacto en la Capilla. En guardia el extremo llega a 1,417 con separación de 1,55. Simulación sin atacar durante 25 segundos por lado y distancia, a 1,55 y 4,1. Pasaron 72 casos propios de ritmo y las pruebas de contacto, borde y esquiva a 30, 60 y 120 Hz. El barrido cuenta con el margen físico de 0,08 y la finta conserva el avance calculado tras el retroceso.

La prueba de armas del jugador registra ocho fallos a 200 cm, arma 2, corte 2. La prueba general de ritmo señala al rival 6. Persisten los avisos de sombreadores y recursos al cerrar sin pantalla. Sin errores en la vista gráfica.

## Revisión de aspecto e impulso · pendiente de valoración

Media máscara de hierro con borde de latón bajo las vendas y paño granate prendido al hombro. Tinta local del bestiario. La guardia baja los puños y el torso se echa menos hacia atrás. Barrido y finta parten de una diagonal intermedia, la estocada se recoge junto al pecho y los cortes bajo y ascendente nacen de la flexión. Solo el golpe pesado eleva el pico casi a la vertical.

Se conservan los tiempos 60/10/30 de la tabla y los contactos. Godot 4.8, seis acciones en ambos sentidos con y sin efectos, guardia a 1,55 con extensión máxima de 1,417. Pasaron 72 casos propios y 172 golpes por frecuencia a 30, 60 y 120 Hz con esquiva. Persisten los ocho fallos del arma 2 y los avisos sin pantalla descritos arriba. Consola gráfica limpia.

## Médico de la peste · propuesta vigente

Sustituye el paño granate y la media máscara por uniforme negro, esclavina de cuero, capucha, sombrero de ala ancha y máscara con lente de latón. El pico conserva los dos agarres y la punta de contacto, con filos más finos y casquillo reforzado. La leva posterior y la guía de la mano delantera conservan los impulsos y tiempos 60/10/30 de la tabla.

Godot 4.8, seis ataques en ambos perfiles sin efectos y 24 capturas en la Capilla. Extensión máxima en guardia 1,411 a distancia 1,55. Pasaron 72 casos de ritmo y 172 golpes por frecuencia a 30, 60 y 120 Hz con esquiva. Persisten los ocho fallos del arma 2 y los avisos sin pantalla. Pendiente de valoración visual.

## Revisión ilustrada · aprobada e integrada

El recurso integrado `art/conceptos/Fosero30.res` reúne máscara y sombrero, esclavina, faldón y hierro grabado. El faldón acompaña los muslos. El torso carga hacia atrás, adelanta el hombro desde la clave 12 y el hierro acelera desde la 15 (18 en la finta) hasta la 23. La inercia culmina en la 28 antes de recoger. Se mantienen los impulsos específicos y tiempos 60/10/30 de la tabla.

Godot 4.8 con el recurso precargado desde el proyecto. Los 148 fotogramas de la animación coinciden con la propuesta aprobada. Seis acciones en ambos sentidos, aisladas y en la Capilla. En guardia a 1,55 el límite de malla fue 1,405 y la punta 1,207. Pasaron 72 casos de ritmo y 172 golpes por frecuencia a 30, 60 y 120 Hz con esquiva. Persisten los ocho fallos del arma 2 y los avisos sin pantalla. Sin errores gráficos en la consola de las dos vistas.

## Ajuste de color · pendiente de valoración

Tonos de acero frío en la hoja, cuero negro algo más frío y mayor separación de máscara, guantes y piernas. Se conserva el atlas original, la silueta y el impulso de cada ataque. Godot 4.8, seis acciones en ambos sentidos con y sin efectos. Sin cambios en los tiempos 60/10/30 de la tabla. Guardia a 1,55 con punta a 1,207. Pasaron 72 casos de ritmo y 172 golpes por frecuencia a 30, 60 y 120 Hz con esquiva. Persisten los ocho fallos del arma 2 y los avisos previos sin pantalla.

## Revisión del agarre y del impulso

El puño trasero hace de pivote. La mano guía se desliza por el mango entre las claves 16 y 24 y recupera su posición entre la 29 y la 44. Cierra un 31 % de la separación en el golpe pesado, un 12 % en la estocada y un 22 % en las demás variantes. La pelvis inicia la salida en la 12, los puños avanzan desde la 13 (16,5 en la finta) y el hierro llega en la 23. La recogida empieza por los brazos y luego gira el pico. Los tiempos de la tabla 60/10/30 y el daño se mantienen.

Godot 4.8, seis variantes en ambos sentidos con y sin efectos. Guardia a 1,55, punta a 1,207. Pasaron 72 casos de ritmo y 172 golpes por frecuencia a 30, 60 y 120 Hz con esquiva. Persisten ocho fallos del arma 2 y los avisos sin pantalla. Pendiente de valoración visual.

## Altura del pico · revisión pendiente de valoración

Preparación más baja y estela anclada al hierro. El gancho asciende desde el apoyo flexionado hasta el torso. Su punta alcanza 0,94 y el límite de daño vertical baja de 2,36 a 1,24. La estocada sale a 0,84 y la finta conecta a 0,64. Barrido, golpe pesado y corte bajo conservan la altura de impacto. Sin cambios de tiempos 60/10/30 ni alcance horizontal.

Godot 4.8, seis ataques en ambos perfiles aislados y con efectos en la Capilla. Guardia a 1,55 con punta a 1,207. Pasaron 72 casos de ritmo y 172 golpes por frecuencia a 30, 60 y 120 Hz con esquiva. Persisten los ocho fallos del arma 2 y los avisos previos de sombreadores y recursos sin pantalla.

## Guardia centrada · pendiente de valoración

En reposo la mano trasera avanza un 34 % del espacio original entre guantes y la delantera retrocede un 7 %. El mango cruza el torso por debajo de la máscara. El puño trasero vuelve al extremo al cargar para recuperar la palanca. Se mantienen los impulsos por variante, las alturas de impacto y los tiempos 60/10/30 de la tabla.

Godot 4.8, seis ataques en ambos perfiles con y sin efectos. A distancia 1,55 la malla llega a 1,429 y la punta a 1,056 en guardia. Pasaron 72 casos de ritmo y 172 golpes por frecuencia a 30, 60 y 120 Hz con esquiva. Persisten ocho fallos del arma 2 y los avisos previos sin pantalla.

## Propuesta de tinta para F, C y X pendiente de aprobación

El atlas opcional `art/conceptos/Fosero30_tinta.res` conserva la silueta, el agarre y los apoyos. El uniforme negro separa los pliegues en sombras frías, con máscara marfil, forro granate apagado y pico de acero mate. Hasta la importación sigue activo el original.

En Godot 4.8 se compararon las seis variantes a izquierda y derecha con y sin efectos. Se conservan los impulsos y tiempos 60/10/30 de la tabla. En guardia a 1,55 la malla llega a 1,429 y la punta a 1,056. Pasaron 72 casos de ritmo y 172 golpes con pruebas de contacto y esquiva por frecuencia a 30, 60 y 120 Hz. Siguen pendientes los ocho fallos previos del arma 2.

## Tinta aprobada e integrada

El Fosero usa `art/conceptos/Fosero30_tinta.res`. Un asta continua une los guantes con el casquillo. La luz verde sigue la punta, sin daño adicional. La marcha terrestre usa el 70 % de la velocidad previa y conserva el ciclo por distancia. Se mantienen los impulsos por variante y los tiempos 60/10/30 de la tabla.

Godot 4.8, ambos perfiles. A distancia 1,55 en guardia la malla llega a 1,462 y la punta a 1,056. Pasaron 72 casos de ritmo y 172 golpes por frecuencia a 30, 60 y 120 Hz con esquiva. Persisten ocho fallos del segundo corte del arma 2 a altura 200.

## Máscara de grafito

La máscara y el cuello comparten los grises fríos del uniforme. Se conservan el latón y la lente ámbar. Godot 4.8, seis ataques en ambos perfiles con y sin efectos. Las muestras de la punta coinciden con la revisión anterior y se mantienen la guardia y los tiempos 60/10/30 de la tabla. Pasaron 72 casos de ritmo y 172 golpes por frecuencia a 30, 60 y 120 Hz con esquiva. Persisten los ocho fallos del arma 2.

## Contraste del pico

Acero pavonado, biseles fríos y casquillo de latón cálido. La máscara conserva luz en el puente y sombra en la punta. En Godot 4.8 se revisaron las seis variantes en ambos sentidos con y sin efectos. La guardia a 1,55 mantiene la malla en 1,462 y la punta en 1,056. Se mantienen los impulsos y tiempos 60/10/30 de la tabla. Pasaron los 72 casos de ritmo y 172 golpes por frecuencia a 30, 60 y 120 Hz con esquiva. Persisten ocho fallos del arma 2.

## Capucha y pico de la máscara

La capucha comparte el tinte de la capa. El pico negro violáceo conserva el reflejo superior y la lente ámbar. Godot 4.8, seis ataques en ambos perfiles, con y sin efectos. Se conservan los impulsos y tiempos 60/10/30 de la tabla. A 1,55 en guardia la punta del arma llega a 1,056. Pasaron 72 casos de ritmo y 172 golpes por frecuencia a 30, 60 y 120 Hz con esquiva. Persisten ocho fallos del arma 2.

## Capucha integrada y asta de acero

La nuca sigue la cabeza y la base queda bajo el cuello de la capa, anclada al torso. El asta usa el acero de la hoja con un tinte oscuro. Godot 4.8, seis ataques en ambos perfiles con y sin efectos. Las muestras de la punta coinciden con la revisión anterior. Se conservan los impulsos y tiempos 60/10/30 de la tabla. A 1,55 en guardia la malla llega a 1,462. Pasaron 72 casos de ritmo y 172 golpes por frecuencia a 30, 60 y 120 Hz con esquiva. Persisten ocho fallos del arma 2.

## Pico mágico y marcha

Casquillo de acero frío. La luz verde recorre la hoja desde el casquillo y aumenta durante la carga sin añadir daño. La mano trasera hace palanca cerca del extremo y la guía se recoge más en el golpe pesado que en la estocada. El torso carga antes de girar el hierro. El paso bajo sigue la distancia recorrida y el mango acompaña el cambio de apoyo.

Godot 4.8, seis variantes en ambos perfiles, aisladas y en la Capilla. Se mantienen los impulsos por variante y tiempos 60/10/30 de la tabla. A 1,55 en guardia la malla llega a 1,478 y la punta a 1,052. Pasaron 72 casos de ritmo y 172 golpes por frecuencia a 30, 60 y 120 Hz con esquiva. Persisten ocho fallos del segundo corte del arma 2.

## Repertorio vigente sin estocada

La IA enlaza descargas altas con cortes ascendentes desde la flexión. La mano trasera pivota antes de soltar la cabeza del pico. El golpe pesado llega a 1,884 antes del contacto y a 1,92 al golpear. La tabla superior recoge los tiempos 60/10/30 vigentes.

Godot 4.8, seis variantes en ambos sentidos aisladas y en la Capilla. Cuatro simulaciones de 25 segundos a 1,55 y 4,1 registraron 62 ataques sin estocadas. En guardia la malla llegó a 1,478 a distancia 1,55. Pasaron 72 casos de ritmo y 172 golpes por frecuencia a 30, 60 y 120 Hz con esquiva. Persisten ocho fallos del arma 2.

## Destello del pico

El acero se ilumina al llegar a la pose de contacto 23 y recupera su tono al recoger. El halo sigue el filo y la chispa se ancla a la punta. Se mantienen los impulsos y tiempos 60/10/30 de la tabla. Godot 4.8, seis ataques en ambos sentidos, trayectoria idéntica a la versión anterior. Pasaron 72 casos de ritmo y 172 golpes por frecuencia a 30, 60 y 120 Hz con esquiva. Persisten ocho fallos del arma 2. Con dos Foseros a 1280×720 se midieron 25 llamadas de dibujo en guardia y 39 en impacto.

## Magia de suelo

Se conservan los seis ataques anteriores y sus tiempos 60/10/30. A partir de 2,65 el Fosero puede encadenar dos hechizos antes de volver al cuerpo a cuerpo. En ambos planta los pies, eleva el pico con las dos manos y descarga el peso en la punta, a 1,68 del cuerpo. La fractura del escenario es temporal y no causa daño por sí sola.

| Acción | Carga | Actividad | Recogida base | Respuesta |
|---|---:|---:|---:|---|
| Onda de suelo | 830 ms | 696 ms | 540 ms | Saltar o esquivar el frente que recorre hasta 5,3 |
| Sello de peste | 1120 ms | 880 ms | 540 ms | Sigue hasta 6,4 de alcance y se fija 460 ms antes de arder. Salir del radio de 0,69 |

Cada lanzamiento puede dañar una vez. Godot 4.8, ambos perfiles en la Capilla y aislados. A 4,1 abrió con onda y sello. A 1,55 mantuvo el repertorio cercano. En tests/fosero_magia.gd se comprobaron seguimiento, fijación, impacto y salida en ambos sentidos. Pasaron 72 casos de ritmo y 172 golpes por frecuencia a 30, 60 y 120 Hz con esquiva. Persisten ocho fallos del arma 2 a altura 200.

## Voltereta táctica

El Fosero recoge el pico entre las manos, flexiona las piernas y gira sobre el hombro. Usa la curva de avance de MFU con 620 ms para completar el apoyo. Retrocede hasta 3,2 al leer una carga cercana y avanza hasta 4,5 al agotar dos conjuros o quedar fuera del alcance mágico. Necesita 1,65 de espacio. Durante el giro evita los cortes cuerpo a cuerpo entre 140 y 340 ms. Al levantarse espera al menos 160 ms y entre inicios de voltereta pasan como mínimo 4,2 s. El giro no inflige daño.

Godot 4.8, 18 casos en tests/fosero_voltereta.gd a ambos lados a 30, 60 y 120 Hz. Desde 6,5 avanza 4,5. Desde 4,5 frena tras 2,65 y deja 1,85 de separación. Ante una carga a 2,25 retrocede 3,2. Se revisó el avance en el Refugio a 1280×720. Medición anterior del rendimiento en la Capilla. En la Capilla a 1280×720 se observaron 540–548 llamadas de dibujo en tres muestras durante el giro frente a 548 antes de iniciar. Los seis ataques conservan los impulsos y tiempos 60/10/30 de la tabla y los dos conjuros su reloj propio. A 1,55 en guardia la malla llega a 1,478. Pasaron 72 casos de ritmo, la magia y 172 golpes por frecuencia con esquiva. Persisten ocho fallos del arma 2.

## Tinta esmeralda

La onda, el sello, sus avisos y las grietas usan el verde esmeralda del pico. Los canales 4–7 de las llamas conservan los verdes en las sombras. Se mantienen los impulsos, tiempos 60/10/30 y ventanas de los hechizos. Godot 4.8, guardia a 1,55 con alcance de malla 1,478 en ambos sentidos. Pasaron 72 casos de ritmo, la prueba de magia y 172 golpes por frecuencia a 30, 60 y 120 Hz con esquiva. Persisten ocho fallos del arma 2.
