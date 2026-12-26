shader_type canvas_item;
render_mode unshaded;
#include "res://scripts/title_burn.gdshaderinc"

uniform float menu : hint_range(0.0, 1.0) = 0.0;

uniform float picker = 0.0;
uniform sampler2D title_logo : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D current_frame : source_color, filter_linear, repeat_disable;
uniform sampler2D next_frame : source_color, filter_linear, repeat_disable;
uniform float frame_mix : hint_range(0.0, 1.0) = 0.0;

// 20 × 18 mapas de desplazamiento entre pares de fotogramas del vídeo.
uniform sampler2D motion_atlas : filter_linear, repeat_disable;
uniform vec2 motion_tile;

vec2 motion_at(vec2 uv) {
 vec2 cell = clamp(uv * vec2(120.0, 67.5), vec2(0.5), vec2(119.5, 67.5));
 vec2 at = (motion_tile * vec2(120.0, 68.0) + cell) / vec2(2400.0, 1224.0);
 // RG almacena octavos de píxel a media resolución, con cero en 128.
 return (texture(motion_atlas, at).rg * 255.0 - 128.0) / vec2(7680.0, 4320.0);
}

// Las brasas vienen grabadas en el vídeo. Conservar solo los destellos
// más luminosos, con una transición suave al encenderse y apagarse.
vec3 sparse_embers(vec3 color, float height) {
 float level = height * (0.45 + 0.55 * height);
 vec3 base = mix(vec3(0.014, 0.010, 0.028), vec3(0.22, 0.084, 0.095), level);
 vec3 glow = max(color - base, vec3(0.0));
 float strength = dot(glow, vec3(0.35, 0.55, 0.10));
 return color - glow + glow * (1.24 * smoothstep(0.12, 0.40, strength));
}

// Filtrar antes de interpolar para que las brasas tenues no parpadeen.
vec3 title_sample(sampler2D frame, vec2 uv, vec2 drift, vec2 d_sky, vec2 d_left, vec2 d_right) {
 // Prolongar las brasas de los márgenes sin incluir el logo del vídeo.
 vec3 left = texture(frame, drift + d_left + vec2(0.245, 0.0)).rgb;
 vec3 right = texture(frame, drift + d_right + vec2(0.755, 0.0)).rgb;
 vec3 embers = mix(left, right, smoothstep(0.445, 0.555, uv.x));
 float wings = smoothstep(0.21, 0.34, abs(uv.x - 0.5));
 vec3 sky = mix(sparse_embers(embers, drift.y), sparse_embers(texture(frame, uv + d_sky).rgb, uv.y), wings);
 vec3 dusk = mix(vec3(0.025, 0.016, 0.030), vec3(0.105, 0.052, 0.012), uv.y * uv.y);
 return mix(dusk, sky, mix(0.28, 0.43, wings));
}

void fragment() {
 vec2 center = vec2(0.5, mix(0.422, 0.344, menu) - 0.103 * picker);
 vec2 p = (UV - center) * (mix(1.15, 1.38, menu) + 0.61 * picker);
 // Recorte del emblema sin brasas en el vídeo de 1920 × 1080.
 vec2 logo_uv = (p + vec2(0.20, 0.375)) / vec2(0.40, 0.70);
 vec4 emblem = texture(title_logo, logo_uv);
 vec2 pixel = logo_uv * vec2(768.0,756.0);
 // Ocultar el adorno inferior sin cortar los remates de DAWN.
 if (pixel.y > 570.0) {
  float cut = 577.0;
  if (pixel.x < 100.0 || pixel.x > 689.0) cut = 615.0;
  else if (pixel.x < 170.0 || abs(pixel.x - 401.0) < 9.0) cut = 589.0;
  else if (abs(pixel.x - 474.0) < 9.0) cut = 584.0 - 2.8 * abs(pixel.x - 473.5);
  else if (abs(pixel.x - 290.0) < 9.0) cut = 570.0;
  if (pixel.y > cut) emblem.a = 0.0;
 }
 if (burn > 0.0) emblem = char_paper(emblem, UV);
 float shade = smoothstep(0.46, 0.90, UV.y);
 vec2 drift = (UV - vec2(0.5, 1.0)) * 0.70 + vec2(0.0, 0.94);
 vec2 sky = motion_at(UV);
 vec2 left = motion_at(drift + vec2(0.245, 0.0));
 vec2 right = motion_at(drift + vec2(0.755, 0.0));
 float a = -frame_mix;
 float b = 1.0 - frame_mix;
 vec3 first = title_sample(current_frame, UV, drift, sky*a, left*a, right*a);
 vec3 second = title_sample(next_frame, UV, drift, sky*b, left*b, right*b);
 vec3 color = mix(mix(first, second, frame_mix), emblem.rgb, emblem.a);
 float warmth = smoothstep(0.28, 0.93, UV.y) * (1.0 - smoothstep(0.20, 0.42, color.r));
 color.gb += vec2(0.23, -0.22) * max(color.r - color.g, 0.0) * warmth;
 float ivory = emblem.a * smoothstep(0.62, 0.96, min(color.r, min(color.g, color.b)));
 color *= mix(vec3(1.0), vec3(0.94, 0.915, 0.875), ivory);
 COLOR = vec4(color * (1.0 - shade * 0.36), 1.0);
}
