shader_type canvas_item;
render_mode blend_premul_alpha;

uniform float age = 0.0;
uniform float pulse_time = 0.0;
uniform float released = -1.0;

uniform float power = 0.0;
uniform bool targeted = false;
uniform vec2 wake_offset = vec2(0.);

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

void fragment(){
 vec2 q=(UV-.5)*72.;
 float t=pulse_time*2.0943951;
 float steady=smoothstep(.16,.4,released);
 float a=1.12*(1.+.085*mix(sin(t),1.,steady));
 vec2 p=q.yx/(vec2(34.,23.)*a);
 float flame=spirit(p,.44+.38*sin(t),.1);
 float r=dot(q,q)/(a*a);
 vec3 c=COLOR.rgb;
 vec3 light=c*(flame*.84+.27*exp(-r/252.)+.18*exp(-r/42.))+vec3(1.,.98,.93)*.87*exp(-r/4.);

 float open=1.-smoothstep(.06,.36,age);
 float flash=exp(-pow(abs(age-.34)*12.,2.));
 if (released>=0.) {
  open=smoothstep(.0,.2,released);
  flash=.65*exp(-pow(abs(released-.12)*16.,2.));
  float bloom=smoothstep(.0,.12,released)*(1.-smoothstep(.2,.62,released));
  float halo=exp(-r/430.)*(1.-smoothstep(576.,1296.,dot(q,q)));
  light+=c*halo*(.115+.018*sin(t)+.36*bloom+steady*(.07+.045*sin(t)));
  light+=mix(c,vec3(1.),.3)*(.07+.18*bloom)*exp(-r/58.);
  light+=c*power*(.24*halo+.32*flame)*smoothstep(0.,.18,released);
  if (power>.9) {
   // Las hebras se cierran sobre el núcleo antes de liberar la onda.
   float gather=smoothstep(.22,1.46,released);
   float wave=smoothstep(1.38,2.46,released);
   float radius_px=length(q);
   float angle=atan(q.y,q.x+.0001);
   float orbit=angle*3.+released*3.5+radius_px*.31;
   float band=radius_px-(24.-15.*gather+3.*wave+2.*sin(orbit));
   float veil=exp(-band*band*.45)*pow(.5+.5*cos(orbit),3.);
   float ring=radius_px-mix(5.,31.,wave);
   float flare=exp(-ring*ring*.8)*sin(3.141593*wave);
   vec3 gold=mix(c,vec3(1.,.82,.46),.42);
   light+=gold*(veil*(.65-.34*wave)*smoothstep(.2,.6,released)+flare*.72);
   light+=c*halo*(.18*gather+.52*sin(3.141593*wave));
  }
  float drift=length(wake_offset);
  vec2 axis=wake_offset/max(.001,drift);
  float along=clamp(dot(q,axis)/max(.001,drift),0.,1.);
  vec2 delta=q-wake_offset*along;
  float width=3.8-2.8*along;
  light+=c*.62*exp(-dot(delta,delta)/(width*width))*(1.-along)*min(1.,drift*.1);
 }
 float radius=13.+14.*open-1.6*flash+.6*sin(t);
 float d=length(q)-radius;
 float end=1.-smoothstep(.28,.65,abs(q.y)/radius);
 float arc=end*(.86*exp(-d*d/.40)+.22*exp(-d*d/6.));
 if (released>=0.) arc*=targeted ? 1.-open : 0.;
 light+=c*arc*(.72+.35*open+.45*flash);
 light+=c*.35*flash*exp(-r/110.);
 // Con alfa cero el alma libre conserva la suma de luz original.
 float shade=0.;
 float opacity=COLOR.a;
 if (released<0.) {
  opacity*=smoothstep(.0,.09,age);
  float taper=1.-smoothstep(.36,.78,abs(q.y)/radius);
  float edge=abs(d);
  float stroke=1.-smoothstep(.24,.94,edge);
  shade=.65*exp(-r/138.);
  light+=taper*stroke*mix(c,vec3(1.),.24)*.58;
  float aura=exp(-r/370.)*(1.-smoothstep(576.,1296.,dot(q,q)));
  light+=c*(.14*exp(-r/86.)+aura*(.16+.045*sin(t)));
  float thread=spirit(q.yx/vec2(38.,16.),.42+.3*sin(t+1.4),.27);
  light+=mix(c,vec3(1.),.24)*(.38*thread+.18*flame);
 }
 COLOR=vec4(light,shade)*opacity;
}
