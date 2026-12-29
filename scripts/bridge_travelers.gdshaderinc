float traveler_line(vec2 p,vec2 a,vec2 b,float radius) {
 vec2 v=b-a;
 return length(p-a-v*clamp(dot(p-a,v)/dot(v,v),0.,1.))-radius;
}

float traveler_oval(vec2 p,vec2 center,vec2 radius) {
 return (length((p-center)/radius)-1.)*min(radius.x,radius.y);
}

float traveler_shape(vec2 p,int id,float stride,float wind,float phase) {
 int head=id%5;
 int gear=id/5;
 float width=5.4+float((id*3)%4)*.68;
 float lean=gear==1 ? 3. : 1.2;
 vec2 h=p-vec2(lean,5.5);
 float d=traveler_oval(h,vec2(.6,.4),vec2(4.5,5.6));
 d=min(d,traveler_line(h,vec2(0.,3.),vec2(-1.,9.),3.));
 if (head==0) {
  // Capucha con pico hacia la nuca.
  d=min(d,traveler_oval(h,vec2(-1.,0.),vec2(6.2,6.6)));
  d=min(d,traveler_line(h,vec2(-4.,-2.),vec2(-8.,6.),2.));
 } else if (head==1) {
  // Sombrero de junco.
  d=min(d,max(abs(h.x)-14.,max(-7.+abs(h.x)*.5-h.y,h.y-.08*h.x)));
 } else if (head==2) {
  d=min(d,length(h-vec2(-3.,-5.8))-3.5);
  d=min(d,traveler_line(h,vec2(-3.,-3.),vec2(-7.,6.),1.8));
 } else if (head==3) {
  d=min(d,traveler_line(h,vec2(-3.,-3.),vec2(-11.,-2.+wind),2.6));
  d=min(d,traveler_line(h,vec2(-11.,-2.+wind),vec2(-15.,8.+wind),1.9));
 } else {
  d=min(d,traveler_oval(h,vec2(-1.,-4.),vec2(7.,4.)));
  d=min(d,traveler_line(h,vec2(-8.,-3.),vec2(11.,-1.),1.6));
 }
 // Hombros, cintura y bajos de longitud desigual.
 float hem=38.+float((id*7)%13);
 float side=p.x-lean*(1.-p.y/30.);
 float flare=max(0.,p.y-24.);
 float coat=max(abs(side+flare*(.12-.08*wind))-width-.21*flare,
                max(10.+.42*abs(side)-p.y,p.y-hem+.32*side));
 d=min(d,coat);
 d=min(d,traveler_line(p,vec2(1.,16.),vec2(2.-stride*8.,37.),3.2));
 for (int i=0;i<2;i++) {
  float t=fract(phase/6.2831853+float(i)*.5);
  float swing=max(0.,(t-.5)*2.);
  float lift=sin(swing*3.14159265);
  float foot=11.22*(t<.5 ? 1.-4.*t : 2.*smoothstep(0.,1.,swing)-1.);
  vec2 knee=vec2(2.+foot*.5+lift*5.,55.-lift*2.);
  d=min(d,traveler_line(p,vec2(0.,35.),knee,3.8));
  vec2 ankle=vec2(foot,73.-lift*5.-1.65*stride*stride);
  d=min(d,traveler_line(p,knee,ankle,2.9));
  d=min(d,traveler_line(p,ankle,ankle+vec2(4.,1.-lift*2.),2.));
 }
 if (gear==0) {
  vec2 tip=vec2(-20.,16.+wind*6.+stride);
  d=min(d,traveler_line(p,vec2(1.,11.),vec2(-10.,12.),3.));
  d=min(d,traveler_line(p,vec2(-10.,12.),tip,1.7));
 } else if (gear==1) {
  float load=float(head);
  d=min(d,traveler_oval(p,vec2(-8.,21.),vec2(6.+load,10.+load)));
  if (head!=2) d=min(d,traveler_line(p,vec2(-13.-load,10.-load),vec2(-6.,10.-load),3.6));
  if (head>=3) d=min(d,traveler_line(p,vec2(-15.,22.),vec2(-18.,-3.),1.4));
 } else if (gear==2) {
  vec2 grip=vec2(13.+stride*3.,24.);
  d=min(d,traveler_line(p,vec2(2.,19.),grip,2.7));
  d=min(d,traveler_line(p,grip+vec2(1.,-26.),grip+vec2(-2.,53.),1.25));
  d=min(d,length(p-grip+vec2(-1.,26.))-2.8);
 } else if (gear==3) {
  if (head==0) {
   d=min(d,traveler_line(p,vec2(9.,25.),vec2(0.,-13.),1.1));
   d=min(d,traveler_line(p,vec2(1.,19.),vec2(9.,25.),2.6));
   d=min(d,max(traveler_oval(p,vec2(0.,-3.),vec2(23.,10.)),p.y+6.-p.x*.06));
  } else if (head==1) {
   d=min(d,abs(traveler_oval(p,vec2(-3.,23.),vec2(15.,26.)))-1.2);
   d=min(d,traveler_line(p,vec2(-4.,40.),vec2(-11.,0.),1.));
  } else if (head==2) {
   d=min(d,traveler_line(p,vec2(-5.,37.),vec2(-11.,-15.),1.1));
   d=min(d,max(abs(p.x+17.)-6.,abs(p.y+8.+wind*(p.x+11.)*.35)-5.));
  } else if (head==3) {
   d=min(d,max(abs(p.x+10.)-7.+.16*(p.y-12.),abs(p.y-22.)-11.));
   d=min(d,traveler_oval(p,vec2(-12.,10.),vec2(7.,5.)));
  } else {
   d=min(d,traveler_line(p,vec2(6.,38.),vec2(-10.,11.),3.));
   d=min(d,traveler_line(p,vec2(-10.,11.),vec2(-19.,-5.),1.6));
   d=min(d,traveler_line(p,vec2(-16.,15.),vec2(-4.,7.),1.6));
  }
 } else {
  // Percha con hatillo. El nudo sigue al hombro y la bolsa oscila debajo.
  d=min(d,traveler_line(p,vec2(12.,21.),vec2(-20.,3.),1.2));
  d=min(d,traveler_line(p,vec2(1.,22.),vec2(10.,20.),2.6));
  d=min(d,traveler_line(p,vec2(-18.,4.),vec2(-18.+stride,12.),1.4));
  d=min(d,traveler_oval(p,vec2(-18.+stride,15.),vec2(5.8,6.5)));
 }
 return d;
}

// El camino es continuo aunque cambie la altura de la mampostería.
float arcade_edge(float x) {
 if (x<731.) return 325.-.16*(x-660.);
 if (x<831.) return 303.-.08*(x-731.);
 if (x<870.) return 308.-.07*(x-831.);
 if (x<935.) return 312.-.095*(x-870.);
 if (x<1090.) return 284.-.095*(x-935.);
 return 269.-.18*(x-1090.);
}

// Bordes superiores de los tres listones en VallePuente, de poste a poste.
vec3 bridge_rails(float x) {
 vec3 a=vec3(503.,520.,538.);
 vec3 b=vec3(486.,503.,522.);
 vec3 c=vec3(465.,486.,511.);
 vec3 d=vec3(460.,479.,503.);
 vec3 e=vec3(458.,478.,501.);
 vec3 f=vec3(464.,483.,507.);
 vec3 g=vec3(478.,499.,520.);
 vec3 h=vec3(508.,526.,548.);
 if (x<495.) return mix(a,b,clamp((x-359.)/136.,0.,1.))-vec3(4.,2.,0.)*sin(clamp((x-359.)/136.,0.,1.)*3.14159265);
 if (x<591.) return mix(b-vec3(5.,4.,0.),c,(x-495.)/96.);
 if (x<670.) return mix(c,d,(x-591.)/79.);
 if (x<757.) return mix(d,e,(x-670.)/87.);
 if (x<835.) return mix(e,f,(x-757.)/78.);
 if (x<925.) return mix(f,g,(x-835.)/90.);
 return mix(g,h,clamp((x-925.)/116.,0.,1.));
}

vec3 bridge_stream(vec3 ink,vec2 b,bool high) {
 float start=high ? 657. : 346.;
 float end=high ? 1175. : 1050.;
 // Una ventana por viajero. Incluso con la salida más tardía queda tiempo para cruzar.
 float time=crossing.x+(high ? 17. : 0.);
 float slot=floor(time/34.);
 vec3 seed=fract((slot+(high ? 73. : 1.))*vec3(.1031,.1030,.0973));
 seed+=dot(seed,seed.yzx+33.33);
 vec3 choice=fract((seed.xxy+seed.yzz)*seed.zyx);
 float dir=choice.x<.5 ? 1. : -1.;
 float speed=(dir>0. ? 37. : 43.)*(high ? .68 : 1.);
 float travel=(time-slot*34.-choice.y*12.)*speed;
 float x=dir>0. ? start+travel : end-travel;
 float dx=(b.x-x)*dir;
 int id=int(choice.z*25.);
 float fade=smoothstep(0.,74.,min(x-start,end-x));
 if (fade<=0. || abs(dx)>26.) return ink;
 float scale=(high ? .51 : .85)+.024*float((id*7)%5);
 float visible=1.;
 float floor_y;
 float ground_delta=0.;
 if (high) {
  floor_y=346.-.115*(x-660.)+13.*smoothstep(786.,868.,x)*(1.-smoothstep(896.,1005.,x));
  visible=1.-smoothstep(-2.,0.,b.y-arcade_edge(b.x));
 } else {
  vec3 rail=bridge_rails(b.x);
  if (b.y>rail.z+1.) return ink;
  floor_y=bridge_rails(x).z+1.;
  ground_delta=rail.z+1.-floor_y;
  float post=min(min(abs(b.x-495.),abs(b.x-670.)),min(abs(b.x-925.),min(abs(b.x-359.),abs(b.x-1041.))));
  float baluster=min(min(abs(b.x-591.),abs(b.x-757.)),min(abs(b.x-835.),abs(b.x-396.)));
  baluster=min(baluster,abs(b.x-979.));
  float upper=smoothstep(8.,10.,b.y-rail.x)*(1.-smoothstep(-1.,1.,b.y-rail.y));
  float lower=smoothstep(8.,10.,b.y-rail.y)*(1.-smoothstep(-1.,1.,b.y-rail.z));
  visible=1.-smoothstep(-.5,1.,b.y-rail.x)+(upper+lower)*smoothstep(6.,8.,baluster);
  visible*=smoothstep(10.,13.,post+max(0.,rail.x-b.y-21.));
 }
 if (visible<=0.) return ink;
 // Un ciclo por dos pasos. El cuerpo baja al repartir el peso entre ambos pies.
 float phase=x*dir*.14/scale+float(id)*2.4;
 float stride=cos(phase);
 float drop=1.65*stride*stride;
 vec2 p=vec2(dx,b.y-floor_y)/scale+vec2(0.,76.-drop);
 p.y-=ground_delta*smoothstep(52.,70.,p.y)/scale;
 float wind=tanh(give.z*(.5*wind_pressure*dir+.23*sin(airflow+weather_time*2.7+x*.02)));
 float shape=traveler_shape(p,id,stride,wind,phase);
 float alpha=1.-smoothstep(-1.25,1.25,shape);
 vec3 wool=mix(vec3(.18,.17,.19),vec3(.38,.31,.25),smoothstep(2.,13.,-dx*dir));
 return mix(ink,wool,alpha*visible*crossing.y*(high ? .65 : .84)*fade);
}

vec3 bridge_walker(vec3 ink,vec2 b,bool high) {
 if (crossing.y<=0.) return ink;
 if (high) {
  if (b.x<630. || b.x>1202. || b.y<200. || b.y>327.) return ink;
 } else if (b.x<319. || b.x>1077. || b.y<397. || b.y>555.) return ink;
 return bridge_stream(ink,b,high);
}
