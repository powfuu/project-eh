shader_type canvas_item;
render_mode unshaded;

uniform float menu : hint_range(0.0, 1.0) = 0.0;

uniform float picker = 0.0;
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
 return color - glow * (1.0 - smoothstep(0.16, 0.46, strength));
}

// Filtrar antes de interpolar para que las brasas tenues no parpadeen.
vec3 title_sample(sampler2D frame, vec2 uv, vec2 p, float mask, vec2 drift, vec2 d_logo, vec2 d_sky, vec2 d_left, vec2 d_right) {
 vec3 emblem = texture(frame, clamp(p + 0.5 + d_logo, 0.001, 0.999)).rgb;
 float below = smoothstep(0.212, 0.245, p.y) * smoothstep(0.018, 0.038, abs(p.x));
 float outside = max(smoothstep(0.195, 0.22, abs(p.x)), below);
 emblem = mix(emblem, sparse_embers(emblem, p.y + 0.5), outside);

 // Prolongar las brasas de los márgenes sin incluir el logo del vídeo.
 vec3 left = texture(frame, drift + d_left + vec2(0.245, 0.0)).rgb;
 vec3 right = texture(frame, drift + d_right + vec2(0.755, 0.0)).rgb;
 vec3 embers = mix(left, right, smoothstep(0.445, 0.555, uv.x));
 float wings = smoothstep(0.21, 0.34, abs(uv.x - 0.5));
 vec3 sky = mix(sparse_embers(embers, drift.y), sparse_embers(texture(frame, uv + d_sky).rgb, uv.y), wings);
 vec3 dusk = mix(vec3(0.025, 0.016, 0.030), vec3(0.064, 0.026, 0.038), uv.y);
 vec3 background = mix(dusk, sky, mix(0.22, 0.34, wings));

 return mix(background, emblem, mask);
}

void fragment() {
 vec2 center = vec2(0.5, mix(0.422, 0.344, menu) - 0.103 * picker);
 vec2 p = (UV - center) * (mix(1.25, 1.46, menu) + 0.53 * picker);
 float edge = length(p * vec2(1.55, 1.0));
 float mask = 1.0 - smoothstep(0.36, 0.495, edge);
 float shade = smoothstep(0.46, 0.90, UV.y);
 vec2 drift = (UV - vec2(0.5, 1.0)) * 0.70 + vec2(0.0, 0.94);
 vec2 logo = motion_at(p + 0.5);
 vec2 sky = motion_at(UV);
 vec2 left = motion_at(drift + vec2(0.245, 0.0));
 vec2 right = motion_at(drift + vec2(0.755, 0.0));
 float a = -frame_mix;
 float b = 1.0 - frame_mix;
 vec3 first = title_sample(current_frame, UV, p, mask, drift, logo*a, sky*a, left*a, right*a);
 vec3 second = title_sample(next_frame, UV, p, mask, drift, logo*b, sky*b, left*b, right*b);
 COLOR = vec4(mix(first, second, frame_mix) * (1.0 - shade * 0.36), 1.0);
}
