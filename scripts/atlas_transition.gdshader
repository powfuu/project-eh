shader_type canvas_item;

uniform float reveal : hint_range(0.0, 1.0);

uniform float closing_blend : hint_range(0.0, 1.0);

void fragment() {
 // La abertura sigue el eje horizontal del camino, sin desplazar los iconos.
 vec2 p = (SCREEN_UV - vec2(0.5, 0.56)) * vec2(0.72, 1.0);
 // Al cerrar, repartir el recorrido visible en lugar de acelerarlo en el centro.
 float radius = mix(-0.13, 0.80, smoothstep(0.0, 1.0, reveal));
 radius = mix(radius, mix(-0.13, 0.73, reveal), closing_blend);
 float aperture = 1.0 - smoothstep(radius - 0.13, radius + 0.13, length(p));
 COLOR.a *= aperture;
}
