shader_type canvas_item;
render_mode unshaded;

uniform float sweep = 0.0;

void fragment() {
	float distance_x = abs(SCREEN_UV.x - sweep);
	float halo = 1.0 - smoothstep(0.0, 0.095, distance_x);
	float core = 1.0 - smoothstep(0.0, 0.045, distance_x);
	// Los contornos dorados y el texto marfil comparten la misma pasada.
	if (COLOR.r > COLOR.b + 0.05) {
		COLOR.a *= halo;
	} else if (COLOR.r > 0.5) {
		COLOR.rgb = mix(COLOR.rgb, vec3(1.0, 0.95, 0.78), halo);
		COLOR.rgb = mix(COLOR.rgb, vec3(1.0, 0.99, 0.94), core);
		COLOR.a *= 1.0 + 0.38 * core;
	}
}
