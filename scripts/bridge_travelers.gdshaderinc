// Cada perfil combina un tocado y un equipo. -1 deja libre el puesto.
uniform ivec3 bridge_party;

float traveler_line(vec2 p,vec2 a,vec2 b,float radius) {
 vec2 v=b-a;
 return length(p-a-v*clamp(dot(p-a,v)/dot(v,v),0.,1.))-radius;
}

float traveler_oval(vec2 p,vec2 center,vec2 radius) {
 return (length((p-center)/radius)-1.)*min(radius.x,radius.y);
}

float traveler_shape(vec2 p,int id,float stride,float wind) {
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
 d=min(d,traveler_line(p,vec2(1.,16.),vec2(2.+stride*8.,37.),3.2));
 for (int i=0;i<2;i++) {
  float step_dir=i==0 ? stride : -stride;
  vec2 knee=vec2(2.+step_dir*6.,55.);
  d=min(d,traveler_line(p,vec2(0.,35.),knee,3.8));
  d=min(d,traveler_line(p,knee,vec2(step_dir*13.,76.),2.9));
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

float bridge_rail(float x) {
 float offset=x-736.;
 return 458.+offset*offset*(offset<0. ? .00032 : .00028);
}

vec3 bridge_walker(vec3 ink,vec2 b) {
 float along=(b.x-crossing.x)*crossing.y;
 if (crossing.z<=0. || along>28. || along< -142. || b.y<390. || b.y>550.) return ink;
 int slot=int(floor(.5-along/57.));
 int id=bridge_party[slot];
 if (id<0) return ink;
 float dx=along+57.*float(slot);
 float x=b.x-dx*crossing.y;
 float fade=smoothstep(0.,84.,min(x-346.,1050.-x));
 float y=b.y-bridge_rail(b.x);
 if (fade<=0. || abs(dx)>27. || y>43.) return ink;
 float post=min(min(abs(b.x-495.),abs(b.x-670.)),min(abs(b.x-925.),abs(b.x-359.)));
 float gaps=smoothstep(11.,13.,y)*(1.-smoothstep(17.,19.,y))
           +smoothstep(30.,32.,y)*(1.-smoothstep(40.,42.,y));
 float visible=1.-smoothstep(-3.,0.,y)+gaps*(1.-smoothstep(.015,.06,ink.r-ink.g));
 visible*=smoothstep(9.,12.,post+max(0.,-y-18.));
 if (visible<=0.) return ink;
 float scale=.95+.022*float((id*7)%5);
 float stride=sin(x*.128/scale*crossing.y+float(id)*2.4);
 vec2 p=vec2(dx,b.y-bridge_rail(x)-42.)/scale+vec2(0.,76.-1.4*stride*stride);
 float wind=tanh(give.z*(.5*wind_pressure*crossing.y+.23*sin(airflow+weather_time*2.7+x*.02)));
 float shape=traveler_shape(p,id,stride,wind);
 float alpha=1.-smoothstep(-1.25,1.25,shape);
 vec3 wool=mix(vec3(.18,.17,.19),vec3(.38,.31,.25),smoothstep(2.,13.,-dx*crossing.y));
 return mix(ink,wool,alpha*visible*crossing.z*fade);
}
