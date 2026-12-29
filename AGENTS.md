# Fondos y mundo de Echoes of Dawn

Para crear o modificar fondos, pisos, ambientación, mapas, conexiones o elementos del escenario, lee [la guía de fondos y mundo](REFERENCIA_FONDOS.md), abre su [galería](REFERENCIA_FONDOS.md#galería-de-referencia) y consulta [las normas del mundo vivo](NORMAS_MUNDO.md). **Todo fondo nuevo o revisado debe alcanzar la calidad de dibujo y nitidez del Bosque de Poniente aprobado.** Estudia en Godot [PonienteFlor](art/mundo/PonienteFlor.png), el Refugio y el Valle de las Campanas antes de intervenir. Comprueba el detalle a escala de juego, la luz y la separación de planos. Respeta la identidad de cada zona, compárala con sus dos vecinas y conserva el diseño aprobado fuera del encargo.

**Animación ambiental obligatoria.** Separa las piezas móviles de los fondos. Prohibido simular viento deformando la imagen, desplazando sus UV o inclinando el árbol completo por franjas. Ancla las ramas a sus bifurcaciones, los objetos colgantes al soporte y la corriente al cauce. Comprueba los apoyos con cámara fija y en marcha según las [normas de movimiento](NORMAS_MUNDO.md#movimiento-por-piezas).

# Combate cuerpo a cuerpo de Echoes of Dawn

**Obligatorio para el jugador, enemigos de cualquier rango y jefes.** Al crear o cambiar ataques, armas, movimiento, IA o colisiones, comprobar la [distancia y el contacto visible](REFERENCIA_ENEMIGOS.md#distancia-y-contacto-visible). Acercarse hasta el límite y esperar sin atacar. Si el arma atraviesa al otro personaje en guardia, preparación o recogida, revisar la frenada y la postura. Nunca añadir daño por roce para ocultarlo. Verificar en Godot que el golpe visible coincide con el daño y que siguen funcionando las armas cortas y la esquiva. Registrar el resultado en la ficha.

# Enemigos de Echoes of Dawn

**Referencia integral aprobada para todos los rangos y jefes.** Antes de crear o revisar un enemigo, estudia en Godot al [Fosero de la peste, ID 30](docs/enemigos/Fosero30.md). Compara diseño, materiales, movimiento, animación, agarre, impulsos, contacto, efectos y decisiones de combate. Registra en la ficha del rival qué principios aplicaste y cómo los adaptaste a su anatomía, equipo y rango. Conserva la identidad propia de cada enemigo.

Antes de crear o modificar un enemigo, estudia en Godot al [Necrófago errante, ID 31](docs/enemigos/Necrofago31.md), referencia aprobada de movimiento, impulso y ataques. Compara los apoyos, la anticipación, el contacto y la vuelta a guardia. Conserva la identidad y la mecánica propias del rival.

En cada alta o revisión aplica el [estilo vigente de enemigos](REFERENCIA_ENEMIGOS.md#estilo-vigente). Usa línea fina del color del material, apoyos estables, giros sin estrechar el cuerpo e impulso propio de cada ataque. Abre el Ballestero oliva para estudiar el trazo y la Viuda para estudiar los giros y la emisión. Respeta la identidad de cada rival. Las capturas antiguas sirven para estudiar el gesto aunque muestren una tinta anterior.

**OBLIGATORIO antes de crear o modificar cualquier enemigo.** Justificar [el impulso de cada ataque y hechizo](REFERENCIA_ENEMIGOS.md#impulso-y-coherencia-de-cada-ataque) según anatomía, apoyo, agarre, masa y foco mágico. Revisar todas las variantes en los dos sentidos, sin efectos y con ellos. Si el gesto no explica el contacto o la emisión, corregirlo antes de aprobar. El nombre interno de una acción nunca determina por sí solo su animación.

**Siempre que se cree o modifique un enemigo, de cualquier rango, aplicar y comprobar la [técnica de combate 60/10/30](REFERENCIA_ENEMIGOS.md#ritmo-de-combate-obligatorio).** Registrar los tiempos, el contacto y las pruebas en ambos sentidos en su ficha.

Para cualquier alta o modificación de enemigos, lee primero [la guía](REFERENCIA_ENEMIGOS.md) y abre su [galería de referencia](REFERENCIA_ENEMIGOS.md#galería-de-referencia). Consulta la [revisión por partes del cuerpo](REFERENCIA_ENEMIGOS_DETALLE.md#revisión-por-partes-del-cuerpo) y la ficha vigente del rival.

Antes de editar, comprueba los recursos activos, la escena y el código. Identifica el gesto de referencia, qué debe conservarse y el alcance autorizado. Si falta un medio, busca la misma acción en Godot y deja constancia de lo que no se pudo comprobar. No inventes un diseño para suplir una referencia ausente.

Al terminar, compara la misma secuencia en ambos sentidos, revisa la consola y documenta pruebas, diferencias y pendientes. No conviertas propuestas en referencias aprobadas sin la aprobación del equipo.
