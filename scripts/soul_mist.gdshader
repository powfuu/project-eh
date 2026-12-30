shader_type canvas_item;
render_mode unshaded, blend_add;

uniform sampler2D mist : filter_linear, repeat_enable;
uniform vec4 palette[9] : source_color;
uniform vec4 boss_tint : source_color;
varying vec4 flow;
varying vec3 tint;

void vertex() {
 flow = COLOR;
 tint = palette[int(round(COLOR.b * 8.0))].rgb;
}

// La fase sigue el vuelo, por lo que la niebla también se detiene al pausar.
float veil(float s, float y, float phase, float seed) {
 float lag = 1.0-s;
 vec2 p = vec2(s*.51-phase*.23, y*.14+seed);
 float eddy = texture(mist,p).r-.5;
 float grain = texture(mist,p*2.7+vec2(phase*.31,eddy*.15)).r-.5;
 float twist = sin(seed*37.0 + s*9.0 - phase*3.1);
 float d = y+(eddy*.64+grain*.19+twist*.18)*sqrt(lag);
 float fold = sin(seed*18.0 + s*11.0 - phase*4.8 + eddy*1.6);
 float density = max(.0,.85+eddy*.7+grain*.62);
 float w = d+lag*.45*fold;
 float v = d-lag*.42*fold;
 float fog = exp(-8.0*d*d)*.115*density;
 float silk = exp(-78.0*w*w)*.23 + exp(-155.0*v*v)*.14;
 float fade = smoothstep(.0,.57,s)*(1.0-smoothstep(.86,1.0,s));
 return (fog+silk*density)*fade*(1.0-smoothstep(.68,1.0,abs(y)));
}

// Núcleo nacarado con dos pliegues que se abren hacia atrás.
float spirit(vec2 p, float phase, float seed) {
 float wake = max(0.0,-p.x);
 float wave = sin(wake*7.0+seed*32.0-phase*6.0);
 float y = p.y + wake*.28*wave;
 float x = p.x + wake*.71;
 float r = length(vec2(x,y));
 float body = exp(-66.0*r*r)*.51;
 float edge = (r-.12)*32.0;
 float rim = exp(-edge*edge)*.45*smoothstep(-.43,.04,p.x);
 float fringe = abs(y)-.11-wake*.13*wave;
 float silk = exp(-320.0*fringe*fringe)*.32*smoothstep(0.0,.22,wake);
 float halo = exp(-6.8*dot(p,p))*.16;
 return (body+rim+silk+halo)*(1.0-smoothstep(.23,.94,wake))*(1.0-smoothstep(.84,1.0,phase));
}

void fragment() {
 // U entre 0 y 1 conserva la textura de las motas.
 if (UV.x > 8.) {
  float x=mod(UV.x,8.);
  vec3 c=UV.x>16. ? boss_tint.rgb : tint;
  if (x>3.5) {
   vec2 p=vec2(x-5.,UV.y);
   float r=dot(p,p);
   float flame=spirit(p*vec2(.96,1.35),.42+.32*sin(flow.r*7.+flow.g*18.),flow.g);
   float entry=smoothstep(.64,.99,flow.r);
   vec3 light=c*(1.12*flame+.25*exp(-r*12.))+mix(vec3(1.,.98,.93),c*c,entry)*.94*exp(-r*180.);
   COLOR=vec4(light,flow.a);
  } else {
   COLOR=vec4(c,.56*veil(clamp(x-2.,0.,1.),UV.y*1.35,flow.r,flow.g)*flow.a);
  }
 } else if (UV.x > 3.5) {
  COLOR=vec4(flow.b == 0.0 ? vec3(1.,.992,.95) : tint,spirit(UV-vec2(5.,0.),flow.r,flow.g)*flow.a);
 } else if (UV.x > 1.5) {
  COLOR=vec4(tint,veil(clamp(UV.x-2.0,0.0,1.0),UV.y,flow.r,flow.g)*flow.a);
 }
}
