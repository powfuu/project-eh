# Echoes of Dawn · Guía de enemigos

**Una criatura por vez.** Empieza por el arte. Presenta el diseño a escala de juego junto a la protagonista y espera aprobación antes de animar o cambiar el combate. Si el encargo se limita al movimiento, conserva el diseño aprobado.

> Para retomar en otro ordenador, pide «Lee REFERENCIA_ENEMIGOS.md y trabaja únicamente en [nombre e ID]. Empieza por el diseño y espera mi aprobación».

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

## Arte y montaje

**Referencia aprobada para la tropa esquelética** · [Lancero de ronda 26 V3](art/conceptos/Lancero26_v3.png) y [comparativa con los guardias](docs/enemigos/Lancero26_v3_escala.png). Abrir también el Vigía y el Centinela antes de dibujar. Conservar hueso marfil apagado, cuencas profundas con una brasa mínima, mandíbula adulta, hierro oscuro y telas desaturadas. Resolver el volumen con dos o tres planos de sombra recortada. Reservar el latón para detalles pequeños. Descartar ojos redondos luminosos, ribetes amarillos extensos, acero azul brillante y textura pictórica. Las versiones V1 y V2 del Lancero quedan descartadas como referencias.

- **Cel shading anime obligatorio.** Fantasía oscura, seria y legible. Silueta propia, anatomía de la especie y desgaste funcional. Usar BETA MFU y, de EVA, únicamente `eva full body (2).png` como referencias de acabado.
- Bases planas, sombras recortadas que describan volumen y reflejos selectivos según el material. Dejar visibles ojos, boca y arma. Evitar brillos blancos extensos y sombras que borren la expresión. La paleta puede cambiar al rediseñar. Fijar HEX solo por petición expresa.
- Separar piezas por articulación. Cubrir las uniones también en las poses extremas. Mantener longitudes, volumen, agarre y sombra. Revisar la textura, el tinte y la luz en sala y libro.

## Movimiento con intención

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

- Nombre, ID, rango, especie, amenaza y rasgos que conservar.
- Diseño aprobado, escala, paleta, materiales y archivos.
- Apoyos, gesto de reposo, partes móviles, giro y enlaces.
- Por ataque, anotar función, aviso, tiempos, alcance, defensa, efecto y recuperación.
- Pruebas, vídeo, decisiones aprobadas y pendientes.
