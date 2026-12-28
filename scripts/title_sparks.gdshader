shader_type canvas_item;
render_mode unshaded, blend_add;
#include "res://scripts/title_burn.gdshaderinc"

uniform vec2 extent;
uniform sampler2D title_frame : source_color, filter_linear;
uniform float picker;
uniform float ambient_strength = -1.0;

void vertex() {
 float id = float(INSTANCE_ID);
 vec2 seed = vec2(ash_hash(vec2(id,3.0)), ash_hash(vec2(id,7.0)));
 float weight = ash_hash(vec2(id,17.0));
 if (ambient_strength >= 0.0) {
  float phase = fract(seed.y + TIME * (.035 + .049 * weight));
  float sway = .029 * sin(id + phase * 7.) + .045 * phase;
  vec2 spot = vec2(fract(seed.x + sway), 1. - phase);
  float pulse = .68 + .32 * sin(id + TIME * 2.4);
  float heat = ambient_strength * pulse * smoothstep(.0,.18,phase) * (1.-smoothstep(.72,1.,phase));
  heat *= mix(.18,1.,smoothstep(.12,.34,abs(spot.x-.5)));
  VERTEX = spot * extent + VERTEX * (8. + 19. * weight * weight);
  COLOR = vec4(1.,.28 + .34 * weight,.09,heat);
 } else {
 float power = 1.0;
 vec2 origin;
 if (id < 1200.0) {
  vec2 logo = (seed - 0.5) * vec2(0.40,0.67);
  origin = vec2(0.5,0.344 - 0.103 * picker) + logo / (1.38 + 0.61 * picker);
  power = smoothstep(0.19,0.55,textureLod(title_frame,logo + 0.5,0.0).r);
 } else {
  origin = vec2(0.5 + (seed.x - 0.5) * mix(0.13,0.47,picker),mix(0.62,0.47,picker) + seed.y * mix(0.28,0.43,picker));
 }
 float age = -burn_distance(origin);
 float life = clamp(age / (0.17 + weight * 0.27),0.0,1.0);
 float drift = (seed.x - 0.5) * 170.0 + 34.0 * sin(id + life * 5.0);
 vec2 travel = life * vec2(drift,-(65.0 + weight * 135.0) * (0.6 + life * 0.4));
 float heat = power * smoothstep(0.0,0.055,life) * (1.0 - smoothstep(0.2,1.0,life));
 heat *= 0.78 + 0.22 * sin(id + life * 20.0);
 VERTEX = origin * extent + (travel + VERTEX * (9.0 + 15.0 * weight) * step(0.001,heat)) * extent.y / 900.0;
 COLOR = vec4(1.0,0.28 + 0.34 * (1.0-life),0.09,heat);
 }
}

void fragment() {
 vec2 p = UV - 0.5;
 float core = 1.0 - smoothstep(0.025,0.14,length(vec2(p.x + p.y * 0.28,p.y * 0.54)));
 float glow = pow(max(0.0,1.0 - 2.0 * length(p)),3.0);
 COLOR.rgb = COLOR.rgb * core + vec3(0.82,0.19,0.017) * glow;
}
