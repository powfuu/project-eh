// Relieve estimado en la ilustración. Dos radios suavizan la sombra de las cavidades.
float soft_occlusion(sampler2D source, vec2 uv, vec2 radius, vec3 base, bool keyed) {
 const vec2 taps[8] = vec2[8](
  vec2(.36,0.), vec2(-.36,0.), vec2(0.,.36), vec2(0.,-.36),
  vec2(.71,.71), vec2(-.71,.71), vec2(.71,-.71), vec2(-.71,-.71));
 const vec3 weights = vec3(.299,.587,.114);
 float level = dot(base,weights);
 float cover = 0.;
 for (int i=0; i<8; i++) {
  vec4 sample_art = texture(source,uv+radius*taps[i]);
  vec3 c = sample_art.rgb;
  float solid = keyed ? 1.-smoothstep(.025,.16,c.g-max(c.r,c.b)) : 1.;
  cover += solid*sample_art.a*smoothstep(.012,.14,dot(c,weights)-level);
 }
 return cover*.125*(1.-smoothstep(.35,.68,level));
}
