shader_type canvas_item;
render_mode unshaded;

uniform sampler2D field : repeat_enable, filter_linear_mipmap;
uniform vec4 sites[37];
uniform vec3 view_map;
uniform float uncover;

float density(vec2 p, float z) {
 vec2 drift = TIME * vec2(.0016, -.00045);
 vec2 q = p / vec2(1860.,1380.) - drift;
 return textureLod(field, q + vec2(z * .023, z * .015), 1.6).r * .85
      + textureLod(field, q * 2.1 + drift + vec2(.37, z * .038), 1.9).r * .15;
}

void fragment() {
 vec2 screen = UV * vec2(1100.,740.);
 vec2 p = (screen + vec2(34.,93.) - view_map.xy) / view_map.z;
 float clear_d = 1e7;
 float fog_d = 1e7;
 float new_d = 1e7;
 for (int i=0; i<37; i++) {
  vec2 d = p-sites[i].xy;
  float ds = dot(d,d);
  if (sites[i].z<.5) fog_d=min(fog_d,ds);
  else if (sites[i].w>.5) new_d=min(new_d,ds);
  else clear_d=min(clear_d,ds);
 }
 float n = sqrt(new_d);
 float old_edge = sqrt(clear_d)-min(sqrt(fog_d),n);
 float final_edge = min(sqrt(clear_d),n)-sqrt(fog_d);
 float front = mix(-70.,170.,smoothstep(0.,1.,uncover));
 float boundary = clamp(n-front,final_edge,old_edge);
 if (boundary < -78.) discard;
 float cloud = density(p,0.);
 float edge = boundary + (cloud-.5)*52. - 5.;
 float coverage = smoothstep(-48.,25.,edge);
 vec3 light = vec3(.94,.91,.85);
 vec3 shade = vec3(.53,.52,.52);
 vec3 pearl = vec3(.76,.745,.715);
 vec3 rgb = mix(shade,pearl,.28);
 // Capas de condensación y sombra hacia el sureste.
 for(int j=0;j<4;j++){
  float z=float(j)/3.;
  float vapor=density(p,z);
  float sun=density(p-vec2(16.,21.),z+.18);
  float mass=smoothstep(.12,.48,vapor-z*.32);
  float value=.23+.55*z+(vapor-sun)*.65;
  vec3 layer=mix(shade,pearl,smoothstep(.12,.58,value));
  layer=mix(layer,light,smoothstep(.58,.93,value));
  rgb=mix(rgb,layer,mass);
 }
 vec2 rim=min(screen,vec2(1100.,740.)-screen);
 vec2 fade=smoothstep(vec2(-10.),vec2(88.),rim);
 rgb*=.06+.94*fade.x*fade.y;
 COLOR=vec4(rgb,coverage*0.90*COLOR.a);
}
