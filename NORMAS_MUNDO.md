# ECHOES OF DAWN · Normas del mundo vivo

Aplicar estas normas junto con la [galería de Poniente, Refugio y Valle](REFERENCIA_FONDOS.md#galería-de-referencia). La cámara determina el paralaje. El viento mueve las piezas flexibles o suspendidas. La luz y el clima afectan también a las superficies inmóviles.

## Reglas

1. **Respuesta por material.** Definir el apoyo de cada pieza, qué partes pueden moverse y cómo reacciona al clima según su exposición.
2. **Un solo viento.** Usar `stage.breeze()` y `atmosphere.flow`. No crear relojes ni ráfagas propias.
3. **Una sola tabla.** Las amplitudes salen de [`scripts/world_weather.gd`](scripts/world_weather.gd). No escribir multiplicadores de clima sueltos en cada dibujo.
4. **Se mueve lo que puede moverse.** La raíz, el pilar o la soga quedan sujetos. La punta se mueve más y llega tarde. La piedra no ondula.
5. **El hielo respeta el dibujo.** Conservar tinta, volumen y parte del color original. Sin carámbanos añadidos, velos uniformes ni bloques blancos.
6. **El hielo es desigual.** Avanza desde bordes y extremos en placas de borde limpio y deja zonas sin cubrir. La referencia son las estatuas.
7. **Transición gradual.** Todo efecto se multiplica por `weather_strength`. Con fuerza cero, el arte es idéntico al original.
8. **De noche también se lee.** La nieve y la escarcha recogen luz fría, pero no brillan como una lámpara.
9. **En interiores no llueve ni nieva.** Las criptas conservan un movimiento leve. Bajo el mar, la lluvia, la nieve y el hielo llegan como corriente (`WorldWeather.reaching`).
10. **Los PNG no se tocan.** La reacción vive en el código y en los shaders.

## Movimiento por piezas

- **Capas y superposición.** Separar la panorámica, los planos intermedios, el camino y el primer término. Al pasar por un arco, el muro tapa las ramas y el hueco deja ver el fondo. Al volver al mismo punto, cada plano recupera su posición.
- **Hierba y grama.** Fijar cada mata a la pendiente. Variar altura y densidad entre claros y sombra. Las briznas se flexionan desde la base con distinto retardo. Mantener quietos la tierra y los apoyos. Ver [valley_grass.gd](scripts/valley_grass.gd).

- Mantener la panorámica estable. Separar las partes móviles con recortes, mallas articuladas o sprites independientes. Si una pieza está pintada en el fondo, conservarla fija hasta poder aislarla y resolver lo que queda detrás. Nunca ondular una zona del paisaje para sugerir viento.
- En árboles, fijar raíces y tronco. Cada rama gira desde su unión real con la madera. Las ramitas y flores siguen el movimiento de su rama y responden con distinto retardo a la misma ráfaga. No partir una rama por la mitad ni estirar la textura.
- En campanas y otros objetos suspendidos, conservar tamaño y silueta durante el giro. Comprobar la suspensión, el peso, la oclusión por los postes y el fondo descubierto. Evitar dobles contornos.
- En agua, limitar el desplazamiento de reflejos a la superficie líquida. Tanto el punto visible como el reflejo muestreado deben estar dentro del cauce. Fijar orillas, rocas, pilares y origen de las cascadas. La velocidad y dirección de la corriente deben concordar con la pendiente.
- Verificar en Godot a cámara fija durante una ráfaga completa y al avanzar y retroceder. Comparar extremos de giro, pausa, calma y vendaval. Rechazar huecos en bifurcaciones, vibración de arquitectura, deslizamiento de apoyos y deformación del fondo. Guardar una toma en movimiento para revisión.

## Qué hace cada clima

| Clima | Plantas y ramas | Tela | Campanas y metal | Suelo y horizonte | Fauna y aire |
| --- | --- | --- | --- | --- | --- |
| Calma | Vaivén leve | Vaivén leve | Oscilación lenta | Original | Aves y mariposas |
| Lluvia | Mojadas y algo agitadas | Pesada, se mueve menos | Mojado | Charcos que reflejan el cielo, color apagado | Casi sin fauna |
| Brisa | Doble movimiento | Ondea | Oscila más | Polvo leve | Más hojas sueltas |
| Vendaval | Se doblan en ráfagas | Tirante hacia el viento | Oscilación amplia | Rachas de polvo | Sin fauna, máximo de hojas |
| Nieve | Medio cubiertas, pesadas | Escarcha, poco vuelo | Frenado y nevado | Nieve cuajada en planos | Pocas aves y hojas |
| Ascuas | Agitación leve | Vaivén leve | Vaivén leve | Reflejo de rescoldo en el camino | Menos fauna |
| Hielo | Medio heladas, casi rígidas | Rígida, con escarcha | Muy frenado | Lámina de hielo, grietas y brillos | Casi sin fauna ni hojas |
| Galaxia | Vaivén suave | Vaivén suave | Oscilación lenta | Velos de color en el camino | Aves y mariposas |

## Añadir una pieza

1. Declara el recurso en `SURFACES`, dentro de `scripts/world_weather.gd`, con su reacción.
2. Dibújala por la vía que ya recibe el clima:
   - Objetos, árboles y ruinas: `outdoor` o la etiqueta `STONE_TAG` de `landscape.gd`.
   - Metal colgante: `ornament` de `world_motion.gd`.
   - Flores y estandartes: `ripple` de `world_motion.gd`.
   - Caminos: `ROAD_TAG`. Horizontes: `panorama`.
   - Piezas del Refugio: el material `ink`, o uno propio que reciba `weather` y `weather_strength`.
3. Multiplica su movimiento por `WorldWeather.give(...)` con el material correcto: `LEAF`, `BRANCH`, `CLOTH` o `METAL`.
4. Compárala en calma, lluvia, vendaval, nieve y hielo, de día y de noche, y durante el cambio de clima.
5. Ejecutar `& $env:GODOT --headless --path . --script res://tests/world_weather.gd` y revisar la consola. Comprobar los apoyos y las oclusiones en la escena con cámara fija y en marcha.
