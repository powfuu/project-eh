uniform float burn : hint_range(0.0, 1.0) = 0.0;

float ash_hash(vec2 p) {
 vec3 q = fract(p.xyx * vec3(0.1031, 0.1030, 0.0973));
 q += dot(q, q.yzx + 33.33);
 return fract((q.x + q.y) * q.z);
}

float ash_noise(vec2 p) {
 vec2 i = floor(p);
 vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(p));
 return mix(mix(ash_hash(i), ash_hash(i + vec2(1,0)), f.x),
            mix(ash_hash(i + vec2(0,1)), ash_hash(i + vec2(1)), f.x), f.y);
}

// Un mismo frente irregular asciende por el emblema y la interfaz.
float burn_distance(vec2 uv) {
 vec2 p = uv * vec2(16.0, 9.0);
 float grain = 0.22 * ash_noise(p) + 0.09 * ash_noise(p * 3.7) + 0.035 * ash_noise(p * 13.0);
 return (1.0 - uv.y) * 0.65 + grain - mix(-0.06, 1.02, burn);
}

vec4 char_paper(vec4 ink, vec2 uv) {
 float d = burn_distance(uv);
 float rim = 1.0 - smoothstep(0.0, 0.046, abs(d));
 vec3 coal = mix(vec3(0.075,0.023,0.012), ink.rgb, smoothstep(0.012,0.061,d));
 vec3 fire = mix(vec3(1.0,0.29,0.035),vec3(1.0,0.89,0.55),rim*rim);
 return vec4(mix(coal,fire,rim), ink.a * smoothstep(-0.015,0.002,d));
}
