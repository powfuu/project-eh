shader_type canvas_item;
uniform sampler2D air_noise : repeat_enable, filter_linear;
uniform vec4 wind;
varying vec4 light_tint;

void vertex() {
 light_tint = COLOR;
}

void fragment() {
 vec2 p = UV;
 float drift = wind.x*.012 + wind.y*.016;
 float haze = texture(air_noise,p*vec2(1.6,4.2)-vec2(drift,0.)).r;
 p.x += smoothstep(.62,.95,p.y)*.0015*(haze-.5)*wind.z;
 // El plano de enfoque queda delante del bosque.
 vec2 r = TEXTURE_PIXEL_SIZE * vec2(1.35,1.9);
 vec3 base = texture(TEXTURE,p).rgb*.32;
 base += .17*(texture(TEXTURE,p+r).rgb + texture(TEXTURE,p-r).rgb
         + texture(TEXTURE,p+vec2(r.x,-r.y)).rgb + texture(TEXTURE,p+vec2(-r.x,r.y)).rgb);
 vec2 b = r*6.;
 vec3 wide = .25*(texture(TEXTURE,p+b).rgb + texture(TEXTURE,p-b).rgb
            + texture(TEXTURE,p+vec2(b.x,-b.y)).rgb + texture(TEXTURE,p+vec2(-b.x,b.y)).rgb);
 float fog = smoothstep(.18,.75,p.y)*(1.-smoothstep(.76,1.,p.y));
 float luma = dot(base,vec3(.27,.58,.15));
 vec3 forest = mix(vec3(luma),base,.68)*vec3(.88,.81,.88);
 forest += max(wide-.38,vec3(0.))*.38;
 forest = mix(forest,vec3(.53,.71,.76),fog*(.08+.22*haze+.09*wind.w));
 COLOR = vec4(forest,1.)*light_tint;
}
