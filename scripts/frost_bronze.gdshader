shader_type canvas_item;

// Bronce y paño de la capilla bajo la nieve o el hielo. Sin invierno, el dibujo queda intacto.
uniform sampler2D air_noise : filter_linear, repeat_enable;
uniform int weather;
uniform float weather_strength;
uniform float weather_time;
uniform bool aged = false;

varying vec4 tint;

void vertex() {
 tint = COLOR;
}

// Altura del saliente en Campana.png: x centro, y caída lateral, z semiancho.
float ledge(vec2 p, vec3 arc) {
 float x = clamp((p.x-583.)/arc.z,-1.,1.);
 return p.y-arc.x-arc.y*(1.-sqrt(1.-x*x));
}

// Montículos redondeados: ondas largas que dejan tramos de moldura al descubierto.
float mound(float x, float key) {
 float wave = .5+.27*sin(x*.019+key*2.1)+.17*sin(x*.043+key*5.3)+.09*sin(x*.097+key*3.7);
 return smoothstep(.22,.85,wave);
}

// Nieve asentada sobre un saliente, con el borde superior ondulado.
float bank(float d, float height) {
 return smoothstep(-height-1.5,-height+1.5,d)*(1.-smoothstep(0.,3.,d))*smoothstep(1.,4.,height);
}

// El hielo avanza desde los extremos, como en las estatuas, y carga el costado derecho.
float bell_reach(vec2 p) {
 float half_width = mix(268.,474.,smoothstep(190.,800.,p.y));
 float u = (p.x-583.)/half_width;
 float right = smoothstep(.18,.98,u);
 float left = smoothstep(.44,1.02,-u);
 float skirt = smoothstep(540.,730.,p.y-92.*u*u);
 float reach = .03+.54*right+.54*left+.13*skirt*(.55+.45*u);
 float mouth = smoothstep(0.,10.,ledge(p,vec3(706.,108.,470.)));
 // Dentro de la boca solo se hiela el borde inferior.
 float rim = length((p-vec2(583.,825.))/vec2(474.,132.));
 reach = mix(reach,-.15+.56*smoothstep(.76,1.,rim)+.14*right,mouth);
 // El badajo recibe el frío por la derecha y por debajo.
 vec2 q = (p-vec2(586.,833.))/70.;
 float ball = 1.-smoothstep(.97,1.03,length(q));
 float stem = step(560.,p.x)*step(p.x,611.)*step(p.y,790.)*mouth;
 reach = mix(reach,.29+.12*smoothstep(560.,611.,p.x),stem);
 return mix(reach,.30+.34*dot(q,vec2(.80,.42)),ball);
}

void fragment() {
 vec4 art = texture(TEXTURE,UV);
 if (aged) {
  float luma = dot(art.rgb,vec3(.30,.59,.11));
  art.rgb = mix(vec3(luma),art.rgb,UV.x>.70 ? .64 : .43)*.67 + vec3(.105,.098,.092);
  art.rgb = mix(vec3(.38),max(vec3(.015), (art.rgb-.38)*1.5+.38),.85);
 }
 COLOR = tint*art;
 if ((weather==4 || weather==6) && weather_strength>0. && art.a>.01) {
  vec2 px = TEXTURE_PIXEL_SIZE;
  vec2 p = UV/px;
  bool ice = weather==6;
  bool cloth = p.x>1180.;
  float value = dot(art.rgb,vec3(.299,.587,.114));
  float ridge = smoothstep(.05,.20,art.g-texture(TEXTURE,UV-vec2(0.,5.)*px).g);
  float rim = 1.-min(texture(TEXTURE,UV+vec2(6.,-3.)*px).a,texture(TEXTURE,UV-vec2(6.,3.)*px).a);
  // De noche el hielo recoge luz fría, igual que las estatuas y los cantos del muro.
  vec3 moon = mix(tint.rgb,vec3(1.),.42);
  vec3 color = art.rgb*tint.rgb;
  float grow = weather_strength;

  if (cloth) {
   // El paño solo se escarcha en el nudo, los cantos y las puntas.
   float weave = texture(air_noise,p*vec2(.0046,.0030)+.37).r;
   float reach = .02+.50*smoothstep(520.,930.,p.y)+.30*(1.-smoothstep(125.,205.,p.y))+.20*rim;
   float frost = smoothstep(.10,.46,reach+1.1*(weave-.5))*smoothstep(.055,.20,value);
   vec3 rime = mix(vec3(.24,.34,.46),vec3(.66,.80,.92),smoothstep(.12,.55,value));
   color = mix(color,rime*moon,.66*frost);
  } else {
   float broad = texture(air_noise,p*vec2(.0021,.0026)).r;
   float fine = texture(air_noise,p*vec2(.0083,.0105)+.37).r;
   float grit = texture(air_noise,p*.027+.61).r;
   // El contorno se hiela antes que el interior.
   float edge = 1.-.5*(texture(TEXTURE,UV+vec2(26.,0.)*px).a+texture(TEXTURE,UV-vec2(26.,0.)*px).a);
   float depth = bell_reach(p)+.18*edge+1.35*(.54*broad+.34*fine+.12*grit-.5)-(ice ? 0. : .07)-.8*(1.-grow);

   // Tres planos limpios: velo frío, costra pálida y cristal iluminado.
   float veil = smoothstep(.10,.36,depth);
   float crust = smoothstep(.37,.43,depth);
   float crystal = smoothstep(.62,.67,depth);
   // Conservar las líneas de tinta y el volumen pintado bajo la costra.
   float ink = smoothstep(.055,.20,value);
   vec3 cold = art.rgb*vec3(.72,.89,1.03)+vec3(.035,.085,.13);
   vec3 plate = mix(vec3(.22,.33,.45),vec3(.61,.76,.88),smoothstep(.12,.62,value));
   plate += vec3(.10,.12,.12)*crystal;
   color = mix(art.rgb,cold,.70*veil);
   color = mix(color,plate,crust*ink*.74);
   float sheen = smoothstep(.93,1.,sin(weather_time*1.35+p.x*.018+p.y*.012));
   color += vec3(.42,.56,.64)*max(ridge*.55,rim*.7)*veil*(.34+.26*crust+.24*sheen);
   color *= mix(tint.rgb,mix(tint.rgb,vec3(1.),.46),max(.22*veil,crust*ink));
   // La placa crece desde los bordes durante el cambio de clima.
   grow = smoothstep(0.,.35,weather_strength);
  }

  if (weather==4) {
   // El manto sigue la silueta y descansa sobre las molduras.
   float broad = texture(air_noise,p*vec2(.0021,.0026)).r;
   float grit = texture(air_noise,p*.027+.61).r;
   float height = (12.+20.*mound(p.x,1.))*weather_strength*(cloth ? .55 : 1.);
   float snow = smoothstep(.35,.65,1.-texture(TEXTURE,UV-vec2(0.,height)*px).a);
   float lit = smoothstep(.35,.65,1.-texture(TEXTURE,UV-vec2(0.,height*.55)*px).a);
   if (!cloth) {
    vec3 arcs[4] = vec3[](vec3(214.,92.,280.),vec3(262.,92.,290.),vec3(563.,92.,396.),vec3(626.,92.,420.));
    for (int i=0;i<4;i++) {
     float drift = (7.+20.*smoothstep(-.25,.75,(p.x-583.)/arcs[i].z))*mound(p.x*.8,float(i)*1.7)*weather_strength;
     drift *= .72+.56*broad;
     float d = ledge(p,arcs[i])+2.5*(grit-.5);
     snow = max(snow,bank(d,drift));
     lit = max(lit,bank(d+drift*.42,drift*.58));
    }
   }
   vec3 night = mix(tint.rgb,vec3(1.),.50);
   color = mix(color,night*mix(vec3(.50,.62,.78),vec3(.84,.91,.98),lit),snow*.94);
  }
  COLOR.rgb = mix(COLOR.rgb,color,grow);
 }
}
