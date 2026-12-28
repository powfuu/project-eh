// Recuperar detalle al ampliar sin endurecer la bruma ni acentuar ruido al reducir.
vec3 chapel_detail(sampler2D source_tex, vec2 uv, vec2 texel, vec3 base, float strength) {
 float scale = max(length(dFdx(uv)/texel),length(dFdy(uv)/texel));
 float amount = strength*(1.-smoothstep(.42,1.12,scale));
 if (amount <= 0.) return base;
 vec2 dx = vec2(texel.x,0.);
 vec2 dy = vec2(0.,texel.y);
 vec3 mean = .25*(texture(source_tex,uv+dx).rgb+texture(source_tex,uv-dx).rgb
                 +texture(source_tex,uv+dy).rgb+texture(source_tex,uv-dy).rgb);
 float detail = dot(base-mean,vec3(.299,.587,.114));
 return base+amount*detail/(1.+abs(detail)*22.);
}
