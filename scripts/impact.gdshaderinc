// Cada pasada ocupa sólo el rectángulo de la huella o de la estela.
// t viene del reloj de combate para respetar pausa, impacto y cámara lenta.
float mist(vec2 uv) {
 return texture(air_noise,uv).r - 0.5;
}

uniform vec4 chapel_floor_tint : source_color = vec4(1.);
uniform vec4 road_floor_tint : source_color = vec4(1.);

vec4 shattered(sampler2D tiles,vec2 p, vec2 point, vec3 tint, float t, float key, bool rift) {
 vec2 uv = p*0.31+key;
 float rough = mist(uv)+0.4*mist(uv*4.0);
 float r = length(p)+rough*0.31;
 if (rift) {
  // Se abre de una punta a otra sin estirar las piedras ya rotas.
  float along = .5+.5*p.x;
  float front = mix(.23,1.04,min(1.,t*4.));
  float edge = max(abs(p.x)-.77,0.)/.23;
  r = length(vec2(edge,p.y+rough*.25))+rough*.16;
  float reveal = 1.-smoothstep(front-.06,front,along);
  r += 1.4*(1.-reveal);
  // El calor decae desde la llegada local del golpe. Al enfriarse,
  // todo el surco comparte el reloj de reparación de las demás losas.
  if (t<.5) {
   float travel = min(1.,4.*t);
   float cooling = max(0.,4.*t-1.);
   t = .5*clamp(.44*(travel-along)+cooling,0.,1.);
  }
 }
 float reach = rift ? 1. : 0.22+0.78*smoothstep(0.0,0.07,t);
 float fade = 1.0-smoothstep(reach*0.5,reach,r);
 // Dos celdas vecinas definen la junta partida. Cada losa tiene su propio
 // desplazamiento y una cara de fractura iluminada en el lado levantado.
 vec2 q = p*vec2(4.6,2.4)+key*7.0+rough*0.3;
 if (rift) q.x += p.x*5.;
 vec2 grid = floor(q);
 vec2 f = fract(q);
 vec2 slab = vec2(0.);
 float first = 8.0;
 float second = 8.0;
 for (int j=-1;j<=1;j++) {
  for (int i=-1;i<=1;i++) {
   vec2 cell = vec2(float(i),float(j));
   vec2 id = grid+cell;
   vec2 v = cell+0.1+0.8*vec2(seed(id),seed(id+10.17))-f;
   float d = dot(v,v);
   if (d<first) {
    second=first;
    first=d;
    slab=id;
   } else { second=min(second,d); }
  }
 }
 float gap = second-first;
 // El frente de restauración viaja desde el perímetro. Las piezas vecinas
 // se elevan y encajan con un pequeño desfase según su relieve.
 float repair = max(0.,2.*t-1.);
 float lift = seed(slab+16.0);
 float delay = .61*(1.-clamp(r,0.,1.))+.07*lift;
 float fit = smoothstep(delay,delay+.31,repair);
 float arch = 4.*fit*(1.-fit);
 float join = smoothstep(.18,.95,fit);
 float split = (0.024+0.18*max(0.0,0.73-r))*(0.6+0.65*seed(slab));
 split *= 1.-join;
 float aa = clamp(fwidth(gap)*0.46,0.012,0.08);
 float seam = (1.0-smoothstep(split,split+aa,gap))*(1.-join);
 float bevel = (1.0-seam)*(1.0-smoothstep(split+aa,split+aa+0.084,gap));
 vec2 offset = vec2(5.0*p.x,8.0*lift-3.0)*(1.0+2.2*exp(-t*15.0));
 offset = offset*(1.-fit)-vec2(1.7*p.x,3.+7.*lift)*arch;
 vec2 pixel = point-offset;
 pixel.y = 728.0+(pixel.y-wall_y-728.0*1.14+1.0)*(213.0/344.0);
 float shade = (0.47+0.6*lift)*smoothstep(-0.25,0.58,r+0.22*lift);
 // En el camino, dejar ver la textura y el clima de la propia calzada.
 bool road = point.x >= chapel_edge;
 vec3 ambient = road ? road_floor_tint.rgb : chapel_floor_tint.rgb;
 vec3 stone = road ? vec3(0.) : paving(tiles,pixel)*ambient;
 float rim = bevel*(0.25+lift)*smoothstep(0.0,0.6,r)*(1.-fit);
 vec3 rock = stone*mix(shade,1.,fit);
 rock += (stone*.65+ambient*.08)*rim;
 rock = mix(rock,ambient*vec3(0.037,0.029,0.067),seam);
 float heat = exp(-t*6.8)*(1.-smoothstep(.38,.5,t));
 rock += tint*heat*(seam*1.65+0.4*exp(-gap*4.0)+0.42*bevel);
 // Las fisuras finas se propagan más allá de la zona hundida.
 float angle = atan(p.y,p.x+.00001);
 float spoke = abs(sin(9.*angle+key+rough*3.1+sin(angle*5.0)*1.6));
 float crack = (1.-smoothstep(0.,.11+min(fwidth(spoke)*.56,.21),spoke));
 crack *= smoothstep(.34,.61,r)*(1.-smoothstep(.65*reach,reach,r));
 rock = mix(rock,ambient*vec3(.035,.024,.044)+heat*tint,crack);
 // Un hilo de luz recorre la junta y se apaga al recuperar el mosaico original.
 vec3 pearl = mix(tint,vec3(1.,.86,.57),.65);
 float glint = exp(-gap*9.)+.52*crack+.18*bevel;
 rock += pearl*arch*(.14+glint*1.35);
 float coverage = max(fade,crack)*(1.-smoothstep(.58,1.,fit));
 if (road) {
  float shadow = max(0.,1.-shade)*(1.-fit);
  float opacity = clamp(max(max(seam,crack),shadow)+.32*rim+heat+arch,0.,1.);
  rock += ambient*.13*rim;
  return vec4(rock/max(.001,opacity),coverage*opacity);
 }
 return vec4(rock,coverage);
}

vec4 pressure(vec2 p,vec3 ink,float t,float key,bool charge) {
 float r = length(p);
 float a = atan(p.y,p.x+0.00001);
 float w = mist(p*.29+key-t*.07);
 float amp = charge ? smoothstep(.01,.65,t) : 1.0-smoothstep(.22,1.,t);
 float radius = charge ? .79 : .15+.74*(1.-pow(1.-t,3.0));
 float d = r-radius+w*(charge ? .037 : .31);
 float spiral = sin(a*3.0-t*8.0+key);
 float streak = smoothstep(-.86,.19,spiral+1.8*w);
 float aa = max(fwidth(r),.007);
 float line = 1.0-smoothstep(.005,aa+.023,abs(d));
 float echo = 1.0-smoothstep(.002,aa+.011,abs(d+.095+.05*spiral));
 float rim = (line*streak+echo*(1.-streak))*.97;
 float haze = exp(-abs(d)*9.)*(.44+1.35*w);
 float flare = exp(-r*3.)*(charge ? t*t*2.9 : 3.2*exp(-t*6.));
 float edge = 1.-smoothstep(.88,1.,r);
 return vec4(mix(ink,vec3(1.,.99,.9),rim*.76+flare*.22),amp*edge*clamp(rim+haze+flare,0.,1.));
}

// Lenguas de fuego, velos del sello, niebla helada y polvo de impacto.
vec4 plume(vec2 uv,vec3 ink,float t,float key,float kind) {
 float x = uv.x*2.-1.;
 float y = 1.-uv.y;
 bool fire = kind<3.5;
 bool seal = kind>3.5 && kind<4.5;
 bool frost = kind>4.5 && kind<5.5;
 bool dust = kind>5.5;
 float h = y/(.13+.87*(1.-pow(1.-min(t*3.,1.),3.)));
 float flow = t*(fire ? 1.18 : .74);
 vec2 v = vec2(x*(dust || frost ? .44 : .22),y*.18-flow)+key;
 float curl = mist(v*.7);
 float folds = mist(v+vec2(curl*.084,0.));
 float wisps = mist(v*vec2(3.2,1.8)+folds*.13);
 float turbulence = folds+wisps*.46;
 float axis = x+curl*y*.91;
 float side = abs(axis);
 float silhouette = 1.-smoothstep(.48,.99,abs(x));
 float shape = 1.0-h-side*.47+turbulence*.9;
 float body = smoothstep(.0,.48,shape)*silhouette;
 float life = (1.-smoothstep(.2,1.,t))*smoothstep(-.01,.04,y);
 float core = clamp(1.-side*1.56-h*.97+turbulence*1.63-t*.49,0.,1.);
 float filament = smoothstep(.12,.25,shape)*(1.-smoothstep(.26,.32,shape));
 vec3 color = ink;
 float alpha;
 if (dust || frost) {
  float wave = (1.-pow(1.-min(t*2.6,1.),3.))*.65;
  float front = abs(side-wave+curl*.47);
  float foam = 1.-smoothstep(.0,.39,front+h*.29-turbulence*.65);
  float silk = exp(-abs(front+h*.23-.13-turbulence*.41)*29.);
  color = frost ? mix(ink,vec3(.94,1.,1.),foam+silk*.6) : mix(vec3(.41,.37,.42),ink,.32+foam*.55);
  alpha = body*(.23+foam*.68+silk*.6+filament*.28)*(dust ? .67 : 1.);
 } else if (seal) {
  float twist = cos(10.*y-10.*t);
  float orbit = abs(abs(x+wisps*.16)-(.36+y*.23)*abs(twist));
  float thread = exp(-orbit*34.);
  float veil = smoothstep(.04,.31,turbulence+(.54-h)*.27);
  color = mix(ink,vec3(.96,1.,1.),thread+.63*core);
  alpha = body*(.18+veil*.53+thread*.78+core*.48);
 } else {
  color = mix(vec3(.91,.18,.09),ink,smoothstep(.02,.31,core+filament*.12));
  color = mix(color,vec3(1.,.97,.7),smoothstep(.34,.8,core));
  alpha = body*(.19+smoothstep(.015,.38,core)*.8+filament*.4);
 }
 float base = exp(-y*12.-abs(x)*2.)*exp(-t*5.)*3.;
 return vec4(color+base*.49,clamp((alpha+base)*life,0.,1.)*(1.-smoothstep(.83,1.,y)));
}

// El frente del proyectil se sitúa en x=.8. La cola se abre y se deshace
// en corrientes en sentido contrario al avance.
vec4 comet(vec2 uv,vec3 ink,float t,float key,float kind) {
 float z = (.8-uv.x)*1.25;
 float y = uv.y*2.-1.;
 bool wave = kind>7.5 && kind<8.5;
 bool beam = kind>8.5;
 float trail = clamp(z,0.,1.);
 vec2 v = vec2(z*.23-t*.61,y*.147)+key;
 float a = mist(v);
 float b = mist(v*vec2(2.4,2.8)+a*.09);
 float curl = (a+b*.46)*(.21+trail*1.9);
 float center = y+curl;
 if (wave) center+=.27*sin(z*9.-t*12.)*trail;
 float crest = z-(wave ? y*y*.35 : 0.);
 float d = length(vec2(crest*5.7,y*(wave ? .46 : 1.)));
 float front = exp(-d*4.3);
 float path = exp(-abs(center)*7.);
 float filament = exp(-abs(center-.22*sin(z*15.-t*26.)*trail)*28.);
 float tail = (path*.93+filament*.74+exp(-abs(y)*3.)*.28);
 tail *= smoothstep(-.05,.05,crest)*(1.-smoothstep(.05,1.,trail));
 float edge = (1.-smoothstep(.72,1.,abs(y)))*smoothstep(-.25,-.1,z);
 float white = clamp(front*3.4+filament*.58+path*.47,0.,1.);
 float strength = beam ? 1.-smoothstep(.12,1.,t) : 1.;
 return vec4(mix(ink,vec3(1.,1.,.96),white),edge*strength*min(1.0,front*2.4+tail));
}

// Filamentos de aire arrastrados por la onda. Se separan en la cresta
// y pierden continuidad en vez de dejar una superficie opaca.
vec4 gust(vec2 uv,vec3 ink,float t,float key,bool spiral) {
 float x = 2.*uv.x-1.;
 float y = 1.-uv.y;
 float f = 1.-pow(1.-t,3.);
 float noise = mist(vec2(.26*x-t*.17,y*.17+t*.09)+key);
 float side = abs(x);
 float tip = .18+.79*f;
 float q = side/tip;
 float lift = q*q*q*(.21+.53*f);
 float path = y-.14-lift+.11*sin(4.*q)+noise*(.065+.34*f);
 float fade = (1.-smoothstep(.26,1.,t))*smoothstep(.0,.075,t);
 float brush = smoothstep(.0,.35,q)*(1.-smoothstep(.63,1.,q));
 float strength = 1.;
 if (spiral) {
  path = y-f*.92+.19*x-.14*x*x+noise*.1;
  brush = (1.-smoothstep(.31,.91,side))*.65;
  strength = .55;
 }
 float width = .005+brush*(spiral ? .016 : .059)*(1.-t);
 float core = 1.-smoothstep(.0,width+max(.004,fwidth(path)),abs(path));
 float veil = exp(-abs(path)*12.)*.67;
 float silk = exp(-abs(path+.053+.1*noise)*104.);
 float alpha = (veil+core+silk*.73)*brush*fade*(.88+.77*noise);
 alpha *= smoothstep(0.,.13,y)*(1.-smoothstep(.78,1.,y));
 return vec4(mix(ink,vec3(1.,.98,.86),core),clamp(alpha*strength,0.,1.));
}

vec4 impact_pixel(sampler2D tiles,vec2 uv,vec2 point,vec4 paint,float kind,float key) {
 vec2 p = uv*2.-1.;
 if (kind<.5 || kind>11.5) return shattered(tiles,p,point,paint.rgb,paint.a,key,kind>11.5);
 if (kind<2.5) return pressure(p,paint.rgb,paint.a,key,kind<1.5);
 if (kind<6.5) return plume(uv,paint.rgb,paint.a,key,kind);
 if (kind<9.5) return comet(uv,paint.rgb,paint.a,key,kind);
 return gust(uv,paint.rgb,paint.a,key,kind>10.5);
}
