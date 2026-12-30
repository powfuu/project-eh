# MFU con katana

## Enlaces y contacto de la katana

Desde el inicio de cada corte, el siguiente puede entrar a los 260, 340 y 330 ms de reloj de ataque. Antes eran 390, 430 y 660 ms. La pausa al acertar se cuenta aparte. La reserva ofensiva admite una orden durante los 220 ms previos al enlace y respeta las defensas pendientes. Tras el tercer corte se conserva también la ventana tardía de 380 ms desde el final de la animación.

El primer corte termina abajo, el revés levanta el filo y la estocada recoge hacia el cuarto corte. El remate reinicia el clip de colisión compartido con el tercero. El fuerte simple en tierra dura 600 ms sin carga, con primer contacto a los 258 ms. La carga mantiene la celda 10 de Heavy Slash. El impulso de cámara solo se refuerza al conectar.

En Godot 4.6.3, `tests/katana_links.gd` comprueba con AnimationPlayer a 30, 60 y 120 Hz en ambos sentidos los enlaces, la prioridad de la primera orden, cuatro contactos de la cadena y uno del fuerte en sus celdas, y la salida del fuerte. En la escena de práctica a 720p se grabaron los cuatro impactos hacia la derecha y el fuerte hacia la izquierda contra el Toro del Bronce. En guardia, el mango del rival se superpone a MFU a corta distancia, como en la revisión anterior. No se modificó al rival.

Pasaron las pruebas de guardia al límite sin daño, armas cortas, rodada, ataques aéreos y contacto. La prueba combat_response mantiene los errores de InputMap descritos más abajo.

## V13 · Integración en MFU

Tras un ataque o desvío aceptado, la katana queda fuera hasta usar el control de equipar (C por defecto). La guardia sustituye al descanso automático mientras está fuera. Iai enlaza la retirada con la guardia antes de que el dibujo original guarde el filo.

Con el arma fuera, salto, voltereta, impulso, giro, retroceso normal y herido, descenso de plataforma, sentarse y levantarse usan las hojas base de MFU. En `scripts/mfu_katana_motion.gd`, HIP sigue la cadera de MFU-Movimiento.json y GRIP sitúa el mango en la mano e indica el ángulo y la proyección del filo. Las piezas proceden de Idle y Light Slash. El movimiento de la hoja durante la esquiva es visual y no añade daño. Con la katana guardada se mantienen los atlas completos V13.

Godot 4.6.3 confirmó en ambos sentidos a 30, 60 y 120 Hz la persistencia tras ligero, fuerte y desvío, el umbral de descanso y el envainado manual. Se revisaron capturas tras ligero, desvío y C. Pasaron las pruebas de combo, contacto, armas cortas y esquiva.

El arma inicial del perfil selecciona la katana. El movimiento de MFU BETA usa las 14 hojas de Movimiento con el margen lateral de 128 píxeles compensado. El trote, el sprint y las frenadas con el arma fuera usan EnCarrera. La guardia en proximidad recoge la hoja en alto. El mando de equipar reproduce las dos transiciones de Vaina-V11.

- Un ligero con el arma guardada inicia Light Slash. Con el arma fuera inicia Combo 1. El segundo y el tercer ligero enlazan Combo 2 y 3. Tras el tercero hay 0,38 s para ejecutar Combo 4 con ligero o fuerte. Cada pulsación conserva el coste, la ventana y el daño de su categoría. Cuatro ligeros cuestan 56 puntos con el perfil inicial de prueba.
- Un fuerte en parado usa Heavy Slash. Un fuerte después del primer ligero o una respuesta fuerte usa Iai Slash. Tras el segundo ligero, el fuerte usa el remate de Combo 4. En salto, el fuerte usa Falling Slash con la altura del salto físico.
- Al trote, el fuerte que abre cadena detiene a MFU y ejecuta Heavy Slash en parado. Se puede mantener la carga. En Godot 4.6.3, `tests/mfu_katana.gd` confirmó en ambos sentidos a 30, 60 y 120 Hz que mantener la dirección deja los pies fijos durante el golpe y reanuda el trote al terminar.
- En tierra, al aceptar un ataque se cancela el trote o esprint. El ligero conserva el impulso del combo y el fuerte planta los pies y admite carga. Falling Slash queda para el salto. En Godot 4.6.3, tests/mfu_katana.gd verificó ambos sentidos a 30, 60 y 120 Hz con dirección mantenida, un segundo de guardia sin daño al límite y un único impacto del fuerte en su ventana. Pasaron combat_weapons, dev_roll y katana_links. Pendiente la revisión visual.
- El desvío en parado usa las celdas 4–6 de Perfect Parry. La respuesta ligera continúa hacia el contacto 11–12. La transición de frenada y la carrera tienen sus propias variantes. Sin orden de atacar, un desvío no causa daño de réplica.
- El reloj de combate recorre los intervalos de impacto de los JSON. En frenada, el ligero empieza el contacto en la celda 7 y el fuerte en la 26. Los tiempos de reproducción en partida dependen de la acción y de los apoyos.

Los 42 WebP originales siguen en `art/MFU/KATANA/`. El archivo `.gdignore` evita que Godot importe los atlas gigantes. Para reconstruir `art/MFU/KatanaV13/`, ejecutar `tools/pack_mfu_katana.gd` con Godot sin ventana. Cada textura contiene las regiones, anclajes y fotogramas de contacto a un cuarto por eje. Las piezas de Recursos y los seis vídeos son referencias. La vaina está integrada en cada pose.

`tools/visor_katana.gd` reproduce las tres páginas de Secuencia a 30 fps, sin las celdas vacías, y el combo continuo en sentido contrario. El visor usa la base de las hojas. El peinado se aplica en partida.

### Comprobación en Godot 4.6.3

Movimiento con la katana fuera. Tras el desvío se verificaron salto, aterrizaje, voltereta y envainado manual a 30, 60 y 120 Hz en ambos sentidos. La grabación de 140 fotogramas muestra el salto y la voltereta en ambas direcciones. Se revisaron también capturas de giro e impulso. Las pruebas de separación, armas cortas, contacto y esquiva pasaron sin cambios en la física.

`tests/mfu_katana.gd` comprobó 42 hojas y 1327 fotogramas contando los montajes. A 30, 60 y 120 Hz, en ambos sentidos, verificó un segundo sin daño en guardia al límite de separación, el primer daño de cada corte en las celdas de impacto, los enlaces con energía inicial, las marchas, los especiales y el cambio de arma. Se revisaron capturas de la escena con guardia, ataque, carrera, impulso y descanso. La espada del rival de prueba se superpone a MFU en la distancia mínima. El arma del rival queda fuera de esta intervención.

Pasaron `player_combo`, `combat_weapons`, `aerial_attacks`, `mfu_wounded`, `female_motion`, `dev_roll`, `jailer_space` y `rival_contact`. El Carcelero cubrió 162 secuencias con armas cortas y rodada. La prueba de contacto cubrió 172 golpes por frecuencia.

Incidencias separadas. En modo sin ventana, `chapel_layers.gd:59` registra un error de samplers. `parry.gd:94` falla con el rival 6, movimiento 6 y 0,001 s de antelación también sin los cambios de combate y con arma −1. `combat_response` termina 508 comprobaciones sin fallos pero informa de acciones ausentes en InputMap. Queda pendiente la inspección visual de todos los peinados, alturas, cruces y rivales, y el rendimiento en Steam Deck.

## Histórico · Ataques simples

La selección de katana del creador se lee del arma inicial del perfil. Las trece hojas de «Ataques simples» se usan mediante copias compactas a un cuarto de la resolución por eje. Cada celda mide 440 × 368 píxeles y el apoyo está en (164, 356).

Los golpes simples y el desvío toman la marcha al iniciar la acción. El golpe sigue el reloj de combate y el desvío sigue el de levantar la guardia. El retroceso con objetivo fijado conserva su ciclo por distancia, tanto con salud normal como con heridas.

En Godot 4.6.3 se verificaron la selección del perfil, los 336 fotogramas y las tres marchas en ambos sentidos. Pasaron las pruebas de armas, contacto y movimiento herido. Queda pendiente la inspección visual del filo durante la aproximación, el golpe y la recogida frente a un rival en ambos sentidos.

### Proporciones en movimiento

Se compararon dos complexiones con pecho y cintura en los extremos del selector, en ambos sentidos, en reposo, marcha, carrera, salto y dos momentos del ataque ligero. Las hojas de acción estiman la inclinación a partir del cráneo y del apoyo. Las pruebas mfu_creator, mfu_katana, combat_weapons y dev_roll pasaron en Godot 4.8. La comprobación de guardia y contacto fue automática. Sigue pendiente la inspección visual frente a un rival indicada arriba.

## Ritmo de katana en tierra · revisión de fluidez

En MFU, los tres primeros contactos comparten 25 ms de pausa con el rival. El fuerte y el cuarto usan 50 ms. Se mantienen los enlaces en tiempo de ataque y las celdas de daño. El revés arranca desde abajo, la estocada vuelve por la guardia alta si no se encadena y el Iai conserva la retirada hasta la cintura.

Godot 4.6.3. Pasaron katana_links y mfu_katana en ambos sentidos a 30, 60 y 120 Hz, con guardia un segundo al límite sin daño y contacto en las celdas de impacto. Pasaron combat_weapons, rival_contact y dev_roll. Captura lateral del combo en vacío. Pendiente comprobar visualmente en duelo la separación en guardia y el contacto en ambos sentidos.

## Desvío de katana

La guardia en vacío dura visualmente 580 ms. Los 250 ms finales de recogida solo se dibujan en reposo. El desvío conserva 170 ms activos y tras el choque muestra 245 ms de respuesta más la recogida. Cerca del rival, la punta se inclina hacia delante. El contacto usa un destello de acero sin arco ni velo de pantalla. El aturdimiento se indica con trazos plateados.

Godot 4.6.3. Captura hacia la derecha en vacío y contra la embestida del rival 10 con respuesta y contraataque habilitado. Se sigue viendo el mango del martillo sobre MFU a corta distancia. Sin cambios en el rival. parry pasó en ambos sentidos a 30, 60, 120 y 144 Hz. mfu_katana comprobó guardia al límite sin daño y contacto en las celdas de ataque. Pasaron katana_links, rival_contact, combat_weapons y dev_roll. En espejo se revisó el gesto en vacío. El martillo quedó fuera de alcance en esa toma. En headless persiste el error del compilador de la capilla.
