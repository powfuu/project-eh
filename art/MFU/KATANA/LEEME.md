# MFU · Katana V13

## Secuencia continua

Las tres hojas de Secuencia forman una animación de 170 fotogramas a 30 fps. Usa celdas de 1760 × 1472 px y un anclaje en (656, 1424) desde la esquina superior izquierda. Lee de izquierda a derecha por filas de ocho. Reproduce 62 celdas de la primera hoja, 60 de la segunda y 48 de la tercera. Omite las celdas vacías.

| Acción | Índices continuos desde 0 | Origen |
|---|---|---|
| Desenvainar | 0–19 | V11 |
| Ligero | 20–34 | V10 |
| Fuerte | 35–61 | V10 |
| Combo | 62–121 | V10 |
| Parry y contraataque | 122–142 | V10 |
| Envainar | 143–169 | V11 |

La guardia compartida se dibuja una sola vez en cada enlace. En MFU-Secuencia.json, first incluye la guardia inicial para reproducir una acción aislada. Para encadenarla después de la anterior, usa continue_from. El índice last es inclusivo. La primera y última pose coinciden.

## Acciones independientes

- EnParado-V10 contiene el ligero, fuerte, combo, sus cuatro cortes y parry originales con la vaina visible.
- Vaina-V11 conserva el desenvainado y el envainado completos, con la vaina a la cadera al entrar en guardia.
- Especiales incluye Iai Slash y Falling Slash. El avance incorporado es de 168 y 538 px respectivamente.
- EnCarrera conserva las variantes de guardia y las transiciones de trote y sprint de la V12. Para atacar en parado, usa EnParado-V10 después de la frenada.
- Movimiento mantiene las 14 hojas de la V12. Conservan los 128 px adicionales a cada lado respecto de los originales sin katana. Si ya usas la V12, conserva el anclaje actual.
- Recursos contiene las dos piezas de referencia. La vaina está integrada en las hojas, no hace falta volver a dibujarla.

Los vídeos V13 muestran el ciclo continuo en parado. Los demás vídeos muestran las animaciones de la V12, incluidos los especiales. Las hojas de agacharse, agarrarse, quedar colgada y escalar no estaban en el paquete V12.

MFU-Katana-V13.json reúne los índices de todas las carpetas.
