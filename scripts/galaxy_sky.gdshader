shader_type canvas_item;

uniform float sky_time;
uniform float weather_strength;

float star_seed(vec2 p) {
 vec3 v = fract(p.xyx*vec3(0.1031,0.103,0.0973));
 v += dot(v,v.yzx+33.33);
 return fract((v.x+v.y)*v.z);
}

void fragment() {
 vec2 p = UV/TEXTURE_PIXEL_SIZE;
 vec2 cell = floor(p/23.0);
 float key = star_seed(cell);
 vec2 delta = mod(p,23.0)-3.0-17.0*vec2(key,star_seed(cell+3.0));
 float radius = length(delta);
 float pulse = 0.75+0.25*sin(sky_time*1.7+key*81.0);
 float stars = (1.0-smoothstep(0.1,0.7+key,radius))*pulse;
 stars += smoothstep(0.93,1.0,key)*exp(-radius*0.43)*pulse;
 float band = abs(UV.y-0.64+UV.x*0.47+0.065*sin(UV.x*18.0+sky_time*0.13));
 float mist = exp(-band*10.0)*texture(TEXTURE,UV).r;
 COLOR.rgb += weather_strength*(vec3(0.13,0.24,0.42)*mist+vec3(0.76,0.84,1.0)*stars);
}
