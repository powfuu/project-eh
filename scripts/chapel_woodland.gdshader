shader_type canvas_item;

uniform sampler2D clouds : source_color, filter_linear, repeat_disable;
uniform sampler2D air_noise : filter_linear, repeat_enable;
uniform vec4 sky;
uniform bool branches = false;
uniform sampler2D valley_cherry : source_color, filter_linear_mipmap;
uniform int weather;
uniform float strength;
varying vec4 daylight;
uniform vec3 blossom_wind;
#include "res://scripts/cherry_blossoms.gdshaderinc"

void vertex() {
 daylight = COLOR;
}

void fragment() {
 vec4 sample_art = texture(TEXTURE,UV);
 vec3 wood = sample_art.rgb;
 float value = dot(wood,vec3(.299,.587,.114));
 vec3 view = wood;
 float gaps = smoothstep(.62,.95,value);
 if (!branches) {
  vec2 p=UV/TEXTURE_PIXEL_SIZE;
  if (p.y<420.) {
   vec2 d=TEXTURE_PIXEL_SIZE;
   vec2 across=vec2(d.x,-d.y);
   float flank=.25*(texture(TEXTURE,UV+d).b+texture(TEXTURE,UV-d).b
       +texture(TEXTURE,UV+across).b+texture(TEXTURE,UV-across).b);
   float flowers=(1.-smoothstep(215.,420.,p.y))*smoothstep(.46,.69,max(wood.b,flank));
   flowers*=1.-smoothstep(0.,.08,wood.b-wood.r);
   float light=texture(air_noise,p*.008).r;
   if (flowers>.001) wood*=mix(vec3(1.),cherry_paint(p,blossom_wind)*mix(.89,1.04,light),flowers);
  }
  // El cielo matiza la luz de los claros sin borrar la silueta de las copas.
  vec2 high = UV+sky.xy;
  vec3 cloud = texture(clouds,high).rgb;
  wood *= mix(vec3(1.),cloud+vec3(.22),.24*gaps);
  float mist = texture(air_noise,UV*vec2(2.,6.)-vec2(sky.z*.013,0.)).r;
  float bank = smoothstep(.29,.64,UV.y+.12*(mist-.5));
  // El contraluz atraviesa los claros detrás de las ramas y del muro.
  float shaft=UV.x+.31*UV.y;
  float veil=texture(air_noise,vec2(shaft*2.7-sky.z*.009,.41)).r;
  float beam=smoothstep(.48,.74,veil)*smoothstep(.24,.74,value);
  view = mix(wood,vec3(.76,.71,.62),.07+.15*bank);
  view+=vec3(.092,.074,.044)*beam*(1.-.78*strength);
 }
 if (weather==1) {
  view *= mix(vec3(1.),vec3(.72,.80,.89),strength);
 } else if (weather==4 || weather==6) {
  float rim = max(0.,texture(TEXTURE,UV-vec2(0.,3.)*TEXTURE_PIXEL_SIZE.y).g-wood.g);
  float patches = texture(air_noise,UV*vec2(18.,11.)).r;
  float frost = smoothstep(.38,.63,patches+rim)*smoothstep(.18,.68,value);
  view = mix(view,weather==4 ? vec3(.87,.90,.96) : vec3(.60,.76,.87),strength*frost*.68);
 }
 COLOR = vec4(view*.96,sample_art.a)*daylight;
 COLOR.rgb += vec3(.20,.26,.38)*sky.w*(.14+gaps);
}
