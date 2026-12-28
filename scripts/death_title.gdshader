shader_type canvas_item;
render_mode unshaded;

uniform float progress : hint_range(0.0, 1.0);
varying vec4 ink;

void vertex() {
 ink = COLOR;
}

float grain(vec2 cell) {
 vec3 p = fract(cell.xyx * vec3(.1031, .1030, .0973));
 p += dot(p, p.yzx + 33.33);
 return fract((p.x + p.y) * p.z);
}

// El frente recorre los trazos con vetas anchas y bordes granulados.
float release_at(vec2 p) {
 float height = clamp((p.y - 135.) / 98., 0., 1.);
 float wave = .046 * sin(p.x * .035 + p.y * .041) + .022 * sin(p.x * .09 - p.y * .12);
 vec2 cut = p + vec2(.38 * p.y, -.26 * p.x);
 return .072 + .31 * height + .075 * clamp((p.x - 320.) / 640., 0., 1.)
  + wave + .084 * grain(floor(cut / 5.)) + .095 * grain(floor(p / 1.65));
}

void fragment() {
 if (progress <= .04) {
  COLOR = vec4(ink.rgb, COLOR.a);
 } else {
 vec2 p = UV / TEXTURE_PIXEL_SIZE;
 float age = progress - release_at(p);
 float solid = COLOR.a * (1. - smoothstep(-.012, .012, age));
 float dust = 0.;
 float sparks = 0.;
 if (p.y < 250.) {
  // Cada corriente nace en el borde encendido y se curva al ascender.
  for (int i = 0; i < 14; i++) {
   float k = float(i);
   float start = .055 + k * .046;
   float flight = progress - start;
   if (flight < 0. || flight > .40) continue;
   float life = flight * 2.5;
   float seed = grain(vec2(k, 7.));
   float lift = life * (64. + seed * 76.) * (.68 + .32 * life);
   vec2 source = p + vec2(0., lift);
   if (source.y < 116. || source.y > 250.) continue;
   source.x -= life * (38. + 58. * sin(k * 2.4 + life * 3. + source.y * .046 + p.x * .012));
   source.y += life * 12. * sin(source.x * .038 + k + life * 2.);
   float pitch = 1.55 + (1. - seed) * 2.25;
   vec2 cell = floor(source / pitch);
   vec2 origin = (cell + .5) * pitch;
   float fleck = grain(cell + k);
   float mask = texture(TEXTURE, origin * TEXTURE_PIXEL_SIZE).a;
   float delta = start - release_at(origin);
   float radius = pitch * (.27 + .34 * fleck) * (1. - .55 * life);
   float bead = 1. - smoothstep(radius - .55, radius + .55, length(source - origin));
   float plume = mask * bead * (1. - smoothstep(.014, .048, abs(delta))) * (1. - smoothstep(.22, 1., life));
   dust += plume * smoothstep(.08, .42, fleck);
   sparks += plume * smoothstep(.76, .99, fleck);
  }
 }
 float rim = smoothstep(-.065, .0, age) * solid;
 vec3 ember = mix(ink.rgb, vec3(1., .48, .17), clamp(rim + dust, 0., 1.));
 vec3 fire = mix(ember, vec3(1., .87, .59), clamp(rim * rim + sparks, 0., 1.));
 COLOR = vec4(fire, max(solid, ink.a * min(1., dust) * smoothstep(0., 32., p.y)));
 }
}
