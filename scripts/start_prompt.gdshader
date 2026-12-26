shader_type canvas_item;
render_mode unshaded;

void fragment() {
	// El halo y los contornos dorados se atenúan más rápido que el texto marfil.
	if (COLOR.r > COLOR.b + 0.05) {
		COLOR.a *= 0.85 * smoothstep(0.0, 0.55, COLOR.a);
	}
}
