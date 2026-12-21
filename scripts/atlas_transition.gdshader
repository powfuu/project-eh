shader_type canvas_item;

uniform float reveal : hint_range(0.0, 1.0);

void fragment() {
 // La abertura sigue el eje horizontal del camino, sin desplazar los iconos.
 vec2 p = (SCREEN_UV - vec2(0.5, 0.56)) * vec2(0.72, 1.0);
 float radius = mix(-0.15, 0.82, reveal * (1.5 - 0.5 * reveal));
 float aperture = 1.0 - smoothstep(radius - 0.15, radius + 0.15, length(p));
 COLOR.a *= mix(reveal, aperture, 0.72);
}
