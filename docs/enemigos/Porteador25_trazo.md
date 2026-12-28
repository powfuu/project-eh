# Porteador febril · Estudio de trazo y luz

[Guardia](Porteador25_osario_guardia.png) · [Las seis variantes de rango F en el patio](Porteador25_osario_fila.png) · [Selector a 720p](Porteador25_osario_rueda.png)

[Marcha y mazazo en el patio a 30 fps](Porteador25_osario_marcha.webp) · [Desglose del paso](Porteador25_osario_paso.png) · [Preparación, contacto y recuperación de los cinco ataques](Porteador25_osario_golpes.png)

## Versión jugable de la campana pesada

El mango cruza la palma en diagonal. El pulgar se cierra sobre el índice y el medio. La venda acompaña al antebrazo y la anilla queda por debajo de la muñeca, separada de la rodilla en guardia. En el ascendente, el puño y el cáliz suben casi juntos.

El hueso de ambos brazos y las piernas comparte un tono marfil apagado. El bronce envejecido recoge una luz más tenue que los nudillos. Reservar el granate para los jirones y el ámbar para el ojo. Evitar el tinte gris, la luz de contorno y el destello en la punta de la campana.

La capucha y el faldón conservan el marrón de las vendas. Los jirones dejan ver las costillas, la columna y los dos codos. El cinto es una cuerda sin bolsa. En la marcha, la mano libre sigue al hombro y la campanilla inferior bascula desde su anilla. La carga cae con el torso al flexionar las rodillas.

La nueva ilustración ya incorpora la campana grande. La malla añade un 4 % desde el casquillo para ajustar el alcance. El puño y el mango giran juntos sobre la venda. En el mazazo, la cadera se mantiene baja hasta que termina el contacto.

Antes del ajuste de ritmo, la marcha base era de 1,20 unidades por segundo y la persecución llegaba a 1,32. Para golpear, acerca el pie trasero, adelanta el otro y descarga el peso sobre él. El codo guía el movimiento y la campana alcanza la extensión al inicio del contacto. Dejar que termine la recuperación antes de encadenar otro golpe.

| Gesto | Preparación base | Contacto | Recuperación base |
| --- | ---: | ---: | ---: |
| Barrido | 0,56 s | 0,24 s | 0,49 s |
| Empuje | 0,51 s | 0,21 s | 0,46 s |
| Mazazo | 0,72 s | 0,25 s | 0,61 s |
| Golpe bajo | 0,59 s | 0,23 s | 0,51 s |
| Ascendente | 0,52 s | 0,21 s | 0,48 s |

### Ajuste de ritmo en prueba · 28 de diciembre de 2026

Porteador febril, ID 25, rango F. La tabla anterior y el vídeo del patio reflejan el ritmo previo. La versión en prueba usa 2,25 unidades por segundo al andar y 2,475 en persecución. Sigue por debajo del Soldado y el Lancero. Conserva el giro de 0,25 s, los apoyos, la inclinación bajo la carga, el agarre y el alcance de la campana.

| Gesto | Preparación | Contacto | Recuperación base |
| --- | ---: | ---: | ---: |
| Barrido | 0,44 s | 0,15 s | 0,40 s |
| Empuje | 0,39 s | 0,14 s | 0,37 s |
| Mazazo | 0,57 s | 0,17 s | 0,50 s |
| Golpe bajo | 0,46 s | 0,15 s | 0,42 s |
| Ascendente | 0,41 s | 0,14 s | 0,39 s |

En Godot se comprobaron los cinco contactos y los cruces durante preparación, golpe y recuperación en ambos sentidos a 30, 60 y 120 Hz. El contacto comenzó dentro de un fotograma del tiempo previsto. Contra un objetivo invulnerable, el golpe bajo terminó la recuperación dos fotogramas antes del cálculo nominal a 120 Hz (unos 17 ms). Queda pendiente la valoración del ritmo en partida por el equipo.

Se conservan [el vestuario anterior](Porteador25_harapos.png), [su comparación](Porteador25_rango_F.png) y el estudio de agarre en la [secuencia de 20 segundos](Porteador25_campana.webp), la [guardia](Porteador25_guardia.png), la [marcha](Porteador25_paso.png), los [cinco ataques](Porteador25_golpes.png) y la [vista del patio](Porteador25_patio_campana.png).

El [dibujo de base](Porteador25_trazo.png) y el [estudio de iluminación](Porteador25_comparativa.png) se conservan como originales. Las [comparativas de color](Cripta25_trazo_luz.png), la [marcha anterior](Cripta25_movimiento.png) y [los tres en el patio](Cripta25_patio.png) corresponden a la versión previa a estos ajustes.

## Criterio de dibujo

La carga hunde la cabeza entre los hombros. El corte negro bajo la capucha dirige la mirada hacia una sola brasa. En las manos y el pómulo, la luz cálida separa el hueso de la tela. El brillo estrecho de la campana permite distinguir el metal de la madera. El granate ya presente en los jirones basta para romper la gama de sombras.

El Homúnculo conserva un violeta ahumado en la quitina, también al girar. El rojo de la gema y del ojo sigue avisando del ataque. El Prior lleva musgo oliva seco en tres planos de luz. La máscara, las astas, el filo y las cuentas del collar conservan reflejos de hueso y bronce. Comparar a tamaño de juego, especialmente contra la piedra oscura.

En el resto del bestiario, decidir el acento caso por caso. El Carcelero puede mantener una gama de hierro casi monocroma si se distinguen los planos superpuestos de las placas. En el Murciélago, el contraste entre los dedos del ala y la membrana debe permitir leer el sentido de la batida.

## Integración en Godot

La [ilustración de 1254 × 1254](Porteador25_osario.png) tiene el apoyo en (470, 1223) y una altura de referencia de 1149 píxeles. La textura de juego `art/conceptos/Porteador25_osario.res` usa el primer nivel reducido de 627 × 627 con los bordes corregidos. Ejecutar `godot --headless --path . --script tools/porteador_textura.gd` para verificar los niveles de detalle contra el dibujo o generar el recurso si falta.

La malla de `scripts/procession_skin.gd` deja pasar ambas piernas por detrás del faldón. `scripts/porter_pose.gd` articula los codos, la mano libre, la campanilla y la maza. El atlas separa cada muslo, tibia y pie con dos puntos comunes por articulación. La prueba `tests/procession.gd` comprueba las uniones de las piernas y los brazos, la anchura del cáliz, el apoyo, la altura del mazazo, el alcance durante el contacto y las coordenadas de la tinta tras varias recargas en caliente. En `scripts/tinta.gdshader`, las bandas U de 36, 122 y 124 identifican al Homúnculo, al Porteador y al Prior respectivamente. La sombra del suelo usa coordenadas independientes.

## Instrucción de la versión de rango F

Herramienta integrada `imagegen`. Imágenes de entrada en orden de referencia.

1. `docs/enemigos/Porteador25_trazo.png`
2. `art/conceptos/Lancero26_v3.png`
3. `art/conceptos/Vigia_sin_carne_F_v2.png`
4. `art/conceptos/Ratero_de_la_Cripta_Enemigo_v5.png`
5. `art/conceptos/Soldado24_v1.png`

> Redibuja SOLO el esqueleto PORTEADOR FEBRIL de la imagen 1 como el sexto miembro de la MISMA tropa de las otras imágenes. Un ÚNICO sprite de cuerpo entero aislado en transparencia, lienzo cuadrado, perfil lateral de juego 2D hacia la DERECHA. La imagen 1 es la plantilla de POSE, posición de articulaciones y de accesorios. Las imágenes 2 (Lancero), 3 (Vigía) y 5 (Soldado) mandan en anatomía de esqueleto, línea y acabado. La 4 (Ratero) solo para el desgaste de la capucha. 
>
> Transformación MUY IMPORTANTE. EL PORTADOR ES UN ESQUELETO ENTERO DE VERDAD como el Soldado y el Vigía. En lugar de brazos y piernas con piel, muestra huesos marfil cálido apagado, un húmero delgado con cabezas de hueso redondeadas, codos y rodillas de esqueleto articulados bien definidos, cinco dedos de hueso por mano, tobillos con vendas viejas marrón sucio y pies de esqueleto con dedos descubiertos. Columna y COSTILLAS VISIBLES perfiladas sobre negro. Cráneo adulto bien legible del Soldado con mandíbula entreabierta y pómulo alto, un punto ámbar minúsculo en la cuenca negra bajo una capucha de trapo muy rota de color pardo oscuro. Es muy pobre, apenas le quedan jirones de una camisa sin mangas bajo la cuerda, una falda corta de paño de saco marrón ceniza oscuro deshecha en pliegues afilados irregulares sobre muslos y cinto de cuerda anudado SIN BOLSA. 
>
> Conserva el peso de la pose: muy encorvado bajo un sencillo bastidor inclinado de palos viejos atados a su espalda, con UNA GRAN campana de bronce viejo mate y cuatro campanillas colgando separadas, un jirón rojo vino desvaído. Brazo más cercano cuelga hacia atrás libre con sus falanges ligeramente curvadas lejos de la pierna. Brazo delantero flexionado hacia derecha con su puño esquelético cerrado firmemente alrededor del mango de su gran maza de campana apuntando adelante ligeramente arriba. Agranda el cáliz del arma un 20%, metal oscuro viejo sin adorno. Deja hueco transparente generoso entre el arma y la cara y entre las piernas. Conserva ambos pies de perfil apoyados sobre la misma línea tal como en imagen 1. Silueta completa sin cortar, margen transparente estrecho.
> Exactamente el trazo estilizado y LAS MISMAS proporciones finas del Soldado de la imagen 5: cel shading de anime de horror adulto 2 tonos duros por material, línea de tinta negra limpia variable bien marcada, negros sólidos, planos gráficos bien agrupados y legibles en miniatura. Sin filtro marrón global, sin gris lavado, sin halo, sin brillos de luz, sin volumen realista ni grano, sin texto ni suelo ni sombra proyectada. Fondo transparente real.

## Instrucción histórica del dibujo de base

La siguiente instrucción corresponde al [dibujo anterior](Porteador25_trazo.png). Para futuras poses, seguir la [guardia de rango F](Porteador25_osario_guardia.png).

Herramienta integrada `imagegen`. Referencias en orden de entrada según las rutas de la raíz del proyecto.

1. `art/conceptos/Cripta_corte.png`
2. `art/conceptos/Lancero26_v3.png`
3. `art/conceptos/Vigia_sin_carne_F_v2.png`

> Crea un único sprite de cuerpo entero sobre transparencia real para un videojuego 2D de fantasía oscura. El objetivo es REDIBUJAR en anime cel shading de alta calidad exactamente al PORTEADOR FEBRIL, el enemigo de la esquina superior izquierda de la primera imagen. Copia solamente ese personaje. Las imágenes 2 y 3 son modelos de línea limpia, proporción adulta y planos de luz de la misma producción. No copies sus armas ni su traje.
> 
> Misma vista lateral hacia la derecha, misma postura encorvada, silueta, anatomía, tamaño de cabeza, piernas muy largas y flacas en zancada, pies vendados sobre una misma línea y brazo libre colgando hacia atrás con cinco dedos huesudos en tensión. La mano adelantada empuña firme la misma maza de una mano con cabeza de campana hacia la derecha. Mantén su gran armazón de madera a la espalda, la gruesa soga, una gran campana y cuatro pequeñas, su jirón rojo roto, capucha oscura y túnica raída con bolsa en la cadera. Conserva las prendas tal cual.
> 
> Lo que cambia es el TRAZO y la LUZ. Un fotograma de anime de horror adulto entintado a mano, enérgico y depurado. Volúmenes simplificados de diseño deliberado, 2 o 3 formas planas con cortes de sombra angulosos por material, negros ricos bajo la capucha y en huecos, trazos afilados de grosor variable. Nada de pincel seco, punteado, rayado, ruidito o grano. Cara de cadáver demacrado con pómulo afilado y dientes desiguales apenas descubiertos, una mínima pupila ámbar ominosa hundida en la sombra. El gesto debe dar escalofríos sin ser caricatura. La luz cálida de vela talla la cara y los nudillos de marfil marchito y recorta en dos pinceladas los bordes de las campanas de metal viejo oscuro. Sombras profundas con un sutil matiz ciruela frío, en contraste con luz hueso cálida. La tela sigue siendo marrón carbón casi negra. El único acento de color perceptible es el pequeño jirón de vino seco existente. Evita filtro gris, sepia uniforme, oro amarillo, azul en prendas, colores chillones, luces mágicas difusas, degradados y halo. Claridad a 160 píxeles. Sin fondo, sin horizonte, sin sombra proyectada bajo los pies, sin texto ni leyendas. Composición cuadrada con la figura completa centrada, margen transparente pequeño en todos los lados.
