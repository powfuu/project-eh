shader_type canvas_item;

uniform float sky_time;
uniform float weather_strength;
uniform int weather;
uniform float airflow;
uniform float sheet_light;
uniform float twilight;
uniform sampler2D air_noise : filter_linear, repeat_enable;
varying vec4 sky_tint;

void vertex() {
 sky_tint = COLOR;
}

float star_seed(vec2 p) {
 vec3 v = fract(p.xyx*vec3(0.1031,0.103,0.0973));
 v += dot(v,v.yzx+33.33);
 return fract((v.x+v.y)*v.z);
}

float stars(vec2 p, float scale) {
 vec2 cell = floor(p/scale);
 float key = star_seed(cell);
 vec2 delta = abs(mod(p,scale)-scale*(0.14+0.72*vec2(star_seed(cell+7.0),star_seed(cell+3.0))));
 float radius = length(delta);
 float pulse = 0.75+0.25*sin(sky_time*(0.8+key)+key*81.0);
 float light = 1.0-smoothstep(0.1,0.55+key*1.25,radius);
 float cross_light = exp(-min(delta.x,delta.y)*2.1-radius*0.32);
 light += smoothstep(0.79,1.0,key)*(cross_light+0.45*exp(-radius*0.43));
 return light*pulse*smoothstep(0.28,0.88,key);
}

// Keep shooting stars behind the trees and masonry.
float meteor(vec2 p) {
 float cycle = sky_time/5.6;
 float age = fract(cycle)*4.0;
 if (age>=1.0) return 0.0;
 float key = star_seed(vec2(floor(cycle),23.0));
 vec2 axis = normalize(vec2(-1.0,0.31+0.38*key));
 vec2 head = vec2(1510.0,148.0+key*170.0)+age*887.0*axis;
 vec2 delta = p-head;
 float trail = -dot(delta,axis);
 float width = abs(dot(delta,vec2(axis.y,-axis.x)));
 float streak = exp(-width*1.1)*smoothstep(-2.0,1.0,trail)*(1.0-smoothstep(0.0,314.0,trail));
 return sin(age*3.141593)*(streak+exp(-length(delta)*0.19));
}

void fragment() {
 vec2 p = UV/TEXTURE_PIXEL_SIZE;
 vec2 wind = vec2(airflow,-sky_time*0.07);
 float cloud = texture(air_noise,UV*vec2(0.94,0.68)-wind*0.013).r;
 float wisp = texture(air_noise,UV*vec2(1.9,1.5)-wind*0.024+cloud*0.025).r;
 vec2 offset = vec2(cloud-0.5,wisp-0.5)*vec2(0.021,0.008);
 vec3 art = texture(TEXTURE,UV+offset).rgb;
 vec3 sky = art*sky_tint.rgb;
 float edge = smoothstep(0.63,0.99,art.r);
 float gold = (1.0-twilight)*(0.35+0.65*edge);
 sky += vec3(1.0,0.75,0.45)*gold*(0.12+0.16*wisp)*(1.0-weather_strength);
 vec3 light = vec3(0.0);
 if (weather==1 || weather==3) {
  vec3 bank = weather==1 ? vec3(0.26,0.42,0.63) : vec3(0.24,0.54,0.58);
  light = bank*(0.39*cloud+0.14*edge)-sky*0.34;
  light += bank*(twilight*0.18);
  sky += vec3(0.56,0.75,0.99)*sheet_light*(0.26+cloud*0.46);
 } else if (weather==2) {
  light = mix(vec3(0.07,0.17,0.27),vec3(0.39,0.19,0.14),smoothstep(0.4,0.9,art.r))*gold;
 } else if (weather==4) {
  light = vec3(0.74,0.9,1.0)*(0.11+0.26*cloud);
 } else if (weather==5) {
  light = vec3(1.0,0.4,0.065)*(smoothstep(0.36,0.76,UV.y+wisp*0.16)*0.43+0.34*edge);
 } else if (weather==6 || weather==7) {
  float band = UV.y-0.89+UV.x*0.97+0.075*sin(UV.x*18.0+sky_time*0.14);
  float ribbon = band+0.16*(cloud-0.5);
  float plume = exp(-abs(ribbon)*7.0);
  float lace = exp(-abs(ribbon-0.03*wisp)*42.0);
  vec3 aurora = mix(vec3(0.02,0.88,0.91),vec3(0.67,0.18,1.0),smoothstep(-0.09,0.12,band));
  light = aurora*(plume*(0.27+0.82*wisp)+0.29*lace);
  if (weather==6) light = light*0.31+vec3(0.14,0.28,0.32)*edge;
 }
 sky += weather_strength*light*(1.0-0.6*twilight);
 float galaxy = weather==7 ? weather_strength : 0.0;
 float visibility = max(galaxy,twilight*(1.0-weather_strength));
 if (visibility>0.0) {
  float dust = stars(p,40.0)+0.58*stars(p+179.0,21.0);
  sky += visibility*vec3(0.83,0.93,1.0)*dust;
  sky += galaxy*vec3(0.74,0.94,1.0)*meteor(p);
 }
 COLOR.rgb = sky;
}
