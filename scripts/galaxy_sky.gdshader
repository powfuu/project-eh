shader_type canvas_item;

uniform float sky_time;
uniform float weather_strength;
uniform int weather;
uniform float airflow;
uniform float sheet_light;
uniform float twilight;
uniform sampler2D air_noise : filter_linear, repeat_enable;
uniform vec4 zenith : source_color;
uniform vec4 horizon : source_color;
uniform vec4 cloud_shadow : source_color;
uniform vec4 cloud_rim : source_color;
uniform vec2 orbit;
uniform float parallax;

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
 vec2 p = UV*vec2(1600.,900.);
 vec2 wind = vec2(airflow,-sky_time*.07);
 float cloud = texture(air_noise,UV*vec2(.94,.68)-wind*.013).r;
 float wisp = texture(air_noise,UV*vec2(1.9,1.5)-wind*.024+cloud*.025).r;
 float storm = (weather==1 || weather==3) ? weather_strength : 0.;
 float galaxy = weather==7 ? weather_strength : 0.;
 float snow = weather==4 ? weather_strength : 0.;
 float breeze = weather==2 ? weather_strength : 0.;
 float night = max(twilight*smoothstep(.03,.46,-orbit.y),galaxy);
 vec3 sky = mix(zenith.rgb,horizon.rgb,smoothstep(-.1,.48,UV.y));
 sky = mix(sky,vec3(.055,.058,.17),galaxy*.91);

 // Sol y luna recorren arcos opuestos, siempre detrás de las nubes.
 bool lunar = orbit.y < 0.;
 vec2 arc = lunar ? -orbit : orbit;
 vec2 center = vec2(800.-arc.x*570.,346.-arc.y*241.);
 vec2 delta = p-center;
 float radius = lunar ? 32. : 39.;
 float distance_px = length(delta);
 float disc = 1.-smoothstep(radius-1.,radius+1.,distance_px);
 vec3 glow = lunar ? vec3(.64,.79,1.) : vec3(1.,.72,.38);
 float rise = smoothstep(.0,.19,arc.y)*(1.-storm*.86)*(1.-snow*.65);
 if (!lunar) rise *= 1.-galaxy;
 float halo = exp(-distance_px*.012);
 sky += glow*halo*rise*(lunar ? .36 : .63);
 if (lunar) disc *= smoothstep(25.,26.,length(delta+vec2(12.,9.)));
 sky = mix(sky,lunar ? vec3(.92,.96,1.) : vec3(1.,.96,.79),disc*rise);
 if (night>.01) {
  float dust = stars(p,40.)+.58*stars(p+179.,21.);
  sky += night*vec3(.83,.93,1.)*dust*(1.-disc)*(1.-storm);
  if (galaxy>0.) sky += galaxy*vec3(.74,.94,1.)*meteor(p);
 }

 // La ilustración aporta los trazos de nube. Las colinas empiezan en el tercio inferior.
 vec2 uv = vec2(.11+UV.x*.78+parallax,.025+UV.y*1.35);
 uv += vec2(.016*sin(airflow*.09),0.) + (vec2(cloud,wisp)-.5)*vec2(.019,.012);
 uv.y = min(uv.y,.64);
 float value = texture(TEXTURE,uv).g;
 float edge = smoothstep(.76,.94,value);
 float shade = .24*smoothstep(.35,.42,value)+.37*smoothstep(.49,.57,value)+.39*smoothstep(.63,.78,value);
 vec3 bank = mix(cloud_shadow.rgb,cloud_rim.rgb,shade);
 bank = mix(bank,vec3(.09,.12,.27)+shade*vec3(.23,.18,.35),galaxy);
 bank += glow*rise*halo*edge*.29;
 // Abrir claros entre las masas de nubes sin perder los bordes dibujados.
 float coverage = 1.-smoothstep(.51,.68,value+.12*(wisp-.5));
 coverage = max(coverage,smoothstep(.72,.86,value)*(.94-.45*night));
 coverage *= .97-.24*night-.16*breeze;
 coverage *= 1.-.70*rise*(1.-smoothstep(radius,3.*radius,distance_px));
 coverage = mix(coverage,.98,max(storm,snow*.70));
 sky = mix(sky,bank,coverage*(1.-smoothstep(.38,.47,UV.y)));
 vec3 light = vec3(0.);
 if (weather==1 || weather==3) {
  vec3 rain = weather==1 ? vec3(.26,.39,.56) : vec3(.19,.31,.38);
  light = rain*(.15+.36*cloud)-sky*.43;
  sky += vec3(.56,.75,.99)*sheet_light*(.26+cloud*.46);
 } else if (weather==2) {
  light = vec3(.09,.065,.037)*edge;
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
 COLOR = vec4(sky,1.);
}
