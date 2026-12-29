# Ballestero de guardia · 32 · B

## Guardia de la torre

Referente de [trazo y volumen](../../REFERENCIA_ENEMIGOS.md#trazo-y-volumen). Revisar en Godot la separación entre falanges, madera y cuerda, el ribete de la sobrevesta y los reflejos de las placas. Mantener el contraste sin perfilar cada pieza de negro.

Uniforme oliva aprobado en art/conceptos/Ballestero32_oliva.res. Coraza, hombreras articuladas, grebas y sobrevesta con galones. La tinta forma parte del dibujo. El montaje separa la cuerda y el virote, fija las dos manos a la madera y limita el desplazamiento de codos y rodillas.

El virote físico tiene prioridad desde 2,25 unidades hasta el alcance de tiro, incluso tras cinco disparos. Durante la pausa intenta recuperar 3,85 unidades si queda espacio detrás. En corto usa el repertorio básico sin magia. Se mantienen los tiempos 60/10/30 de la tabla y la recarga completa de 870 ms.

Prueba procession con ambos perfiles a 30, 60 y 120 Hz, 8064 poses, alcance del arma y daño del virote. Selección de tiro comprobada a 2,25, 3,85 y 5,2 y respuesta física a 1,52. La prueba de selección simula la salva previa. Falta medir la frecuencia en combate prolongado.

El diseño anterior se conserva en Guardia_corte.png. Del Lancero se toma la lectura del arma larga, de la Viuda el desfase entre cadera y nuca y del Patriarca la separación entre aviso y descarga.

El apoyo trasero recibe la carga. La mano adelantada guía el carril y la otra mantiene la culata contra el hombro. La cuerda sale al liberar el virote, la cabeza sigue el retroceso y baja hacia el carril al tensar. La recarga es abreviada, sin extracción individual del carcaj. A distancia 3,75 la preparación, vuelo y recogida duran 840/500/870 ms. Salida local en (1,40, −1,22).

En corto empuja con el frente de la ballesta. El bajo flexiona las piernas, el ascendente inicia abajo, el descendente arma por encima del pecho, la estocada extiende ambos brazos y la finta ofrece primero el carril.

| Acción | Preparación / contacto / recuperación en ms, 60/10/30 | Alcance |
|---|---|---|
| Corte | 621 / 103 / 310 | 1,82 |
| Bajo | 684 / 114 / 342 | 1,82 |
| Ascendente | 579 / 96 / 289 | 1,74 |
| Estocada | 667 / 111 / 333 | 1,82 |
| Descendente | 801 / 134 / 401 | 1,84 |
| Finta | 597 / 99 / 298 | 1,82 |

Godot 4.6.3. Visor de 48 muestras por gesto en ambos perfiles sin efectos. La punta coincide con el alcance en la muestra 23. Pasó rival_contact en ambos sentidos a 30, 60 y 120 Hz con borde, altura y esquiva. Diseño oliva aprobado e integrado. Pendientes la revisión de la cuerda durante los golpes, los efectos en sala, la guardia al límite y las armas cortas.

## Recarga rápida del virote · 29 de diciembre de 2026

Tras el retroceso, el apoyo delantero sostiene la madera y la mano del gatillo sube al carcaj. El codo se abre al extraer el virote, la muñeca orienta la punta y los dedos acompañan el asta hasta la guía. Claves 31–35 de alcance, 35–42 de extracción y asiento, 42–45 de vuelta al gatillo. La recuperación de 870 ms y los seis ritmos físicos 60/10/30 de la tabla se conservan.

Godot 4.8, secuencia ampliada en ambos perfiles sin efectos y capturas en la Capilla con efectos. Consola gráfica limpia. Pasaron 8064 poses de procession, daño y salida del virote y contacto físico de los seis golpes en ambos sentidos a 30/60/120 Hz. Media de piel del conjunto 177,5 μs. La ejecución sin pantalla sigue mostrando errores de shaders. La ampliación de combat_weapons al ID 32 señaló ocho fallos del arma 2, altura 200, corte 2, en la estela y primera pose de ambos lados. Pendientes esos casos, espera en guardia al límite y valoración artística.

## Apoyo del tiro · 29 de diciembre de 2026

El pie delantero ya no avanza durante la puntería ni rebota al pasar de la recarga a la pausa. El hombro y las manos siguen absorbiendo el retroceso. En Godot con el jugador quieto a cinco unidades, tres disparos por serie en ambos perfiles a 30/60/120 Hz. En 1826 muestras de los ataques encadenados y su pausa, el apoyo delantero se mantuvo a menos de 0,001 alturas de la guardia y el trasero a ras del suelo. Visor gráfico en espejo sin efectos, sin errores. Se conservan la aproximación inicial de la IA, la recarga de 870 ms, los seis ritmos físicos de la tabla y el daño del virote. Pruebas compartidas y pendientes en Combate_F_C_X.md.
