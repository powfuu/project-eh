shader_type canvas_item;

uniform float wind_time;
uniform float pressure;
uniform float force = 1.0;
uniform sampler2D air_noise : filter_linear, repeat_enable;
uniform int weather;
uniform float weather_strength;
uniform bool misty_grove = false;
varying vec4 tint;
varying float phase;

void vertex() {
 tint = COLOR;
 // Tree scale stays constant as the camera travels.
 phase = length(MODEL_MATRIX[0].xy)*8.0;
}

void fragment() {
 float crown = 1.0-smoothstep(0.03,0.69,UV.y);
 float gust = wind_time*0.92+phase-UV.y*1.6;
 float sway = sin(gust)+0.26*sin(gust*2.35+UV.x*17.0);
 float tips = sin(wind_time*2.5+UV.x*42.0+UV.y*8.0);
 vec2 drift = vec2((3.5*sway+0.85*tips)/2172.0,0.55*tips/724.0);
 vec2 at = UV + crown*crown*(drift*force-vec2(pressure*0.006,0.0));
 if (misty_grove) {
  // Distancia a la raíz de cada árbol del atlas. Las puntas ceden después del tronco.
  float root = UV.x < 1./3. ? 188. : (UV.x < 2./3. ? 340. : 511.);
  float arm = fract(UV.x*3.)-root/724.;
  float bend = 1.-smoothstep(.04,.81,UV.y);
  float lag = wind_time*1.52+phase-2.6*abs(arm)-1.9*bend;
  float branch = sin(lag)+.32*sin(lag*2.7+arm*9.);
  float flex = bend*smoothstep(.03,.46,abs(arm));
  vec2 motion = vec2(5.5*sway*bend*bend,0.) + flex*vec2(4.*branch,arm*(8.*branch+2.*tips));
  at = UV + (motion*force-vec2(15.*pressure*bend*bend,0.))*TEXTURE_PIXEL_SIZE;
 }
 // Difuminar las siluetas lejanas sin cruzar la separación del atlas.
 vec2 radius = TEXTURE_PIXEL_SIZE * mix(3.2,1.3,smoothstep(.22,.53,tint.a));
 if (misty_grove) {
  float footprint = length(dFdy(UV)/TEXTURE_PIXEL_SIZE);
  radius = TEXTURE_PIXEL_SIZE*mix(.28,.72,smoothstep(.35,1.,footprint));
 }
 float cell = floor(UV.x*3.)/3.;
 float margin = radius.x+TEXTURE_PIXEL_SIZE.x*.5;
 at.x = clamp(at.x,cell+margin,cell+1./3.-margin);
 at.y = clamp(at.y,radius.y,1.-radius.y);
 vec4 grove = texture(TEXTURE,at)*.24;
 grove += .19*(texture(TEXTURE,at+radius)+texture(TEXTURE,at-radius)
              +texture(TEXTURE,at+vec2(radius.x,-radius.y))+texture(TEXTURE,at+vec2(-radius.x,radius.y)));
 COLOR = tint * grove;
 if (misty_grove) {
  // La humedad suaviza la base sin borrar la silueta de las ramas altas.
  float height_fog = smoothstep(.34,.91,UV.y);
  COLOR.rgb = mix(COLOR.rgb,vec3(.61,.60,.63)*tint.rgb,.10+.34*height_fog);
 }
 if ((weather==1 || weather==4 || weather==6) && COLOR.a > 0.01) {
  // La nieve se posa sobre las ramas, el hielo las vela y la lluvia las oscurece.
  float top = 1.0-texture(TEXTURE, at-vec2(0.0,5.0)*TEXTURE_PIXEL_SIZE).a;
  float bank = texture(air_noise, at*vec2(4.1,1.7)).r;
  float cover = weather==4 ? 0.20+0.72*max(top,smoothstep(0.52,0.60,bank)*0.45) : 0.24+0.34*max(top,smoothstep(0.46,0.62,bank));
  vec3 frost = weather==4 ? vec3(0.86,0.91,0.98) : vec3(0.60,0.78,0.92);
  vec3 cold = weather==1 ? COLOR.rgb*vec3(0.76,0.82,0.90)+vec3(0.10,0.13,0.16)*top : mix(COLOR.rgb,frost*mix(tint.rgb,vec3(1.0),0.25),cover);
  COLOR.rgb = mix(COLOR.rgb,cold,weather_strength);
 }
}
