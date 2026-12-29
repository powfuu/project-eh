# Viuda del velo · ID 6 · B

[Estilo vigente](../../REFERENCIA_ENEMIGOS.md#estilo-vigente) · Referente de giro, transferencia de peso y magia dirigida.

Recurso vigente art/conceptos/Viuda6_v2.res. Sustituye el perfil anterior de Luto para el ID 6. Máscara, doble velo, vestido petróleo y campana de plata. El apoyo trasero impulsa el hombro y el guante frena el asa mientras la campana gira. Al tañer, el cristal enciende el sello, dispara a 1,26 de avance y 1,08 de altura o descarga desde 0,67 hacia la onda a 0,22 de altura y 1,29 de avance. El balanceo de marcha no activa magia.

## Apoyo, carga y contacto

Piernas recortadas detrás de la falda, cortes de rodilla y tobillo y brazo de campana separado del pecho. Paso de 0,69 a 0,8 alturas por ciclo. La pelvis inicia la carga, el codo sigue el asa y el cristal remata. Se conservan los cuatro arcos físicos y tres gestos mágicos del repertorio. Referencia 60/10/30, medición física 500/50/280 ms y 1,68 de alcance en clave 23. Magia 610 ms de carga y 335 ms de recuperación base, con tres puntos más de potencia.

La cadera inicia el avance en la muestra 12 y se asienta en la 23. La nuca acompaña desde la 18, culmina en la 25 y amortigua hasta la 46. La finta reduce el impulso, el bajo y la onda inclinan más la cabeza y el sello eleva la mirada. Se conserva el agarre de la campana.

El barrido cruza a media altura, la siega cae desde arriba, el bajo hunde el cuerpo y la finta ofrece la mano antes de recogerla.

## Mirada y giro

Tres cuartos, frente y salida en art/conceptos/Viuda6_giro.res. El montaje precarga la lámina aprobada. Giro de hasta 200 ms en ataque y 260 ms en desplazamiento. Mantiene el aviso, el impulso de la campana y el ritmo físico 500/50/280 ms. La sombra comparte la vista de giro.

El sello conserva la marca y la Viuda mira hacia ella al tañer. Disparo y onda siguen un cruce temprano, fijan rumbo los últimos 120 ms y respetan la esquiva. Tras 80 ms de emisión retoma el seguimiento sin invertir la magia lanzada. El sello dura 190 ms y los vuelos de disparo y onda duran 518 y 710 ms respectivamente.

## Paso del velo

El destino se fija al empezar la recogida. El disparo, la siega y la finta favorecen el flanqueo. Si el primer destino queda ocupado o fuera de los límites, se busca una posición válida. En una esquina puede cruzar al otro lado a 4,25 unidades. La luz asciende al partir y desciende al volver. El traslado no inflige daño.

Retirada a 6,75, flanqueo a 3,65 y persecución a 2,15 del otro lado si hay sitio. Enfriamiento 620 ms, retorno 280 ms y pausa de ataque 380 ms. Desde 5,45 unidades puede iniciar un salto sin atacar con 320 ms de aviso. En visor con IA y blanco quieto durante 9 s se observaron cuatro ataques y cinco saltos de entre 3,13 y 8,59 unidades.

## Comprobaciones registradas

Godot 4.6.3. Prueba widow con 36 cruces tempranos y tardíos en ambos sentidos a 30, 60 y 120 Hz, perfil al emitir y a los 240 ms, marca y rumbo. Visor de los tres hechizos con efectos a 30 Hz y comprobación de salida y giro del disparo. Pasa rival_contact en los tres ritmos.

Godot 4.6.3. Visor a 30 Hz con el recurso integrado y el material del escenario. Se comprobaron las tres vistas en ambos sentidos tras sello, disparo y onda. Pasaron widow, rival_contact y rival_turn a 30, 60 y 120 Hz.

Godot 4.6.3. Marcha y siete acciones en perfiles especulares sin efectos y secuencia de IA con efectos a 30 Hz. Pasan widow y rival_contact a 30/60/120 Hz y combat_weapons. Pendientes revisión de tela y apoyos durante cruces en sala, espera al límite con arma corta y valoración del equilibrio contra un jugador móvil.

Para la última revisión de cadera y nuca se comprobaron 48 muestras por gesto en ambos perfiles sin efectos. Falta repetirla con efectos en partida y medir el rendimiento en Steam Deck.

## Prioridad de magia · 29 de diciembre de 2026

La selección ordinaria prioriza tres conjuros antes de volver al repertorio físico. Elige el que lleva más tiempo sin usar entre los que alcanzan al jugador. Por debajo de 2,25 unidades sólo entra el sello. Conserva las respuestas de la IA y el impulso desde el apoyo trasero al hombro y al asa. El cristal dirige el sello, el disparo alto y la onda baja. Sin cambios de gesto, daño ni contacto.

Godot 4.8, ambos perfiles a 60 Hz, objetivo invulnerable. Con salidas a 1,4 y 4 unidades, 120 de 160 ataques mágicos frente a 30 de 160 antes. Con desplazamiento del jugador, 117 de 155. Pasan widow, rival_contact y combat_poses. Ritmo 60/10/30 sin cambios (referencia física 500/50/280 ms y mágica 610 ms de carga y 335 ms de recogida). Los 48 casos físicos específicos pasan a 30/60/120 Hz. La prueba general rival_impact sigue excluyendo el rango B al comprobar la clasificación del ID 6. Pendientes revisión gráfica de la nueva secuencia y guardia al límite.
