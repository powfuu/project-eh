shader_type canvas_item;
render_mode unshaded;

uniform float vanish : hint_range(0.0, 1.0) = 0.0;

void fragment() {
 vec2 p = UV - 0.5;
 // El logo está incrustado en el vídeo. Mantener fijos los bordes del fondo.
 float center = 1.0 - smoothstep(0.30, 0.50, max(abs(p.x) * 1.25, abs(p.y)));
 vec2 uv = UV + center * (p * (0.15 + vanish * 0.07) - vec2(0.0, 0.03));
 vec2 dx = vec2(TEXTURE_PIXEL_SIZE.x, 0.0);
 vec2 dy = vec2(0.0, TEXTURE_PIXEL_SIZE.y);
 vec3 base = texture(TEXTURE, uv).rgb;
 vec3 blur = (texture(TEXTURE, uv + dx).rgb + texture(TEXTURE, uv - dx).rgb
            + texture(TEXTURE, uv + dy).rgb + texture(TEXTURE, uv - dy).rgb) * 0.25;
 vec3 sharp = base + clamp((base - blur) * 0.48, vec3(-0.04), vec3(0.04)) * center;
 float fade = smoothstep(0.0, 0.75, vanish - 0.25 * UV.y);
 COLOR = vec4(sharp * (1.0 - fade), 1.0);
}
