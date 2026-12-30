shader_type canvas_item;
#include "res://scripts/chapel_detail.gdshaderinc"
#include "res://scripts/background_ao.gdshaderinc"

varying vec4 paint_tint;
varying flat vec4 pass_flags;
uniform sampler2D mfu_anchors : filter_nearest, repeat_disable;
uniform sampler2D mfu_idle : source_color, filter_linear, repeat_disable;
uniform sampler2D mfu_views : source_color, filter_linear, repeat_disable;
uniform float mfu_foot_scale;
uniform vec3 mfu_world_shape;
uniform vec4 mfu_region;
uniform vec4 mfu_bounds;
uniform vec4 mfu_skin_world;
uniform vec4 mfu_skin_menu;
uniform bool mfu_dressed;
uniform vec3 mfu_tailoring;
uniform sampler2D mfu_garb : source_color,filter_linear_mipmap,repeat_disable;
uniform vec3 mfu_rim;
uniform vec4 mfu_iris_world;
uniform vec4 mfu_iris_menu;
uniform vec4 face_world;
uniform vec4 face_menu;
uniform vec4 features_world;
uniform vec4 features_menu;
uniform vec4 limbs_world;
uniform vec4 limbs_menu;
uniform vec4 brows_world;
uniform vec4 brows_menu;
uniform vec4 accent_world;
uniform vec4 accent_menu;
uniform float mfu_damage;
uniform bool strike_flash;
uniform float soul_turn;
uniform sampler2D soul_contours : filter_nearest, repeat_disable;
uniform vec3 mfu_preview_shape;
uniform float mfu_preview_breath;
varying flat vec2 mfu_cell;
varying flat float landscape_pass;
varying flat float scenery_kind;
uniform vec4 valley_stone : source_color = vec4(1.,1.,1.,0.);
uniform float land_scroll;
uniform vec3 valley_bank;
uniform vec2 crossing;
uniform float land_edge;
uniform bool refuge_edge;
uniform float chapel_edge = 1600.;
uniform int west_profile;
uniform int east_profile;
uniform sampler2D horizons : filter_linear, repeat_disable;
varying flat float floor_shadow;
varying flat float statue;
varying flat float valley_road;
uniform vec4 shadow_color : source_color = vec4(0.070588,0.058824,0.12549,1.0);
uniform float floor_scroll;
uniform float wall_x;
uniform float wall_y;
uniform float candle_pulse;
uniform vec3 combat_light;
uniform vec4 combat_tint : source_color;
uniform int weather;
uniform bool book_view = false;
uniform float weather_strength;
uniform float valley_finish = 1.;
uniform float weather_time;
uniform float wind_pressure;
uniform float airflow;
// Amplitud de hoja, rama, tela y metal. La fija world_weather.gd.
uniform vec4 give = vec4(1.);
uniform float sheet_light;
uniform float fire_x;
uniform float hearth_heat;
uniform float twilight;
uniform sampler2D air_noise : filter_linear, repeat_enable;
uniform sampler2D valley_cherry : source_color, filter_linear_mipmap;
uniform sampler2D masonry : source_color, filter_linear, repeat_disable;
uniform sampler2D woodland : source_color, filter_linear, repeat_disable;
uniform vec4 forest_rect;
uniform sampler2D sky_art : source_color, filter_linear, repeat_disable;
uniform vec2 sources[5];
// Agrupar las marcas de UV para respetar el límite de 16 varyings de GLES3.
varying vec3 actor_flags;
varying vec4 layer_flags;
varying vec4 ash_data; // xy: coordenadas locales, z: edad, w: piedra
varying vec3 ash_color;
uniform vec3 ash_palette[8];
uniform sampler2D paving_art : source_color, filter_linear, repeat_disable;
uniform bool chapel_cels = false;
uniform bool ash_chapel = false;
uniform bool painted_chapel = false;

// Bandas de UV de impact_art.gd, separadas de los atlas de personajes.
varying flat vec2 impact_pass;
varying vec2 impact_point;

uniform float root_world;
uniform float root_menu;
varying float strand_depth;

void vertex() {
 strand_depth=-1.;
 if (UV.x<=-510.9 && UV.x>=-712.1 && UV.y<0.) {
  vec2 bounds=ceil(-UV/vec2(2.,8.));
  UV+=bounds*vec2(2.,8.);
  float top=bounds.x-256.;
  strand_depth=2.+(mod(UV.y,2.)*100.-top)/max(1.,bounds.y-top);
  UV.x+=8.;
 }
 // El perfil ampliado de MFU también comienza en V=128.
 float soft_ink=float(UV.y>=127.9 && UV.y<131.1 && (UV.x<41.9 || UV.x>43.1));
 UV.y-=128.*soft_ink;
 if (soft_ink>.5 && UV.x>=134. && UV.x<135.) {
  UV.x-=128.;
  soft_ink=3.;
 }
 if (soft_ink>.5 && UV.x>=132. && UV.x<133.) {
  UV.x-=126.;
  soft_ink=2.;
 }
 // Las bandas U=122 y U=124 distinguen las tintas de Porteador y Prior.
 float crypt_ink=0.;
 if (UV.x>=125.9 && UV.x<127.1) {
  UV.x-=120.;
  crypt_ink=6.;
 } else if (UV.x>=121.9 && UV.x<125.1) {
  float prior=step(123.9,UV.x);
  UV.x-=116.+2.*prior;
  crypt_ink=4.+prior;
 }
 // U=34 reserva las vistas del Ratero sin afectar a los otros atlas de giro.
 float thief_turn=float(UV.x>=33.9 && UV.x<35.1);
 UV.x-=28.0*thief_turn;
 // U=36 identifica la piel del Homúnculo, también en el libro.
 float elder=float(UV.x>=37.9 && UV.x<39.1);
 UV.x-=32.0*elder;
 float far_paw=elder*step(1.5,UV.y);
 UV.y-=2.*far_paw;
 float homunculus=float(UV.x>=35.9 && UV.x<37.1);
 UV.x-=30.0*homunculus;
 mfu_cell=vec2(-1.);
 if (UV.x>=145.9 && UV.x<147.1) {
  mfu_cell.x=-7.;
  UV.x-=144.;
 }
 // El dash de katana usa regiones recortadas y comparte el velo de MFU.
 if (UV.x>=143.9 && UV.x<145.1) {
  mfu_cell.x=-6.;
  UV.x-=140.;
 }
 // U=136–143 para poses adicionales. U=126–135 pertenece a la cripta y los hechizos.
 if (UV.x>=135.9 && UV.x<143.1) {
  float extra_pose=floor((UV.x-135.9)*.5);
  float frame=floor((UV.y+.1)*.5);
  mfu_cell=vec2(11.+extra_pose,frame);
  UV-=vec2(132.+2.*extra_pose,2.*frame);
 }
 if (UV.x>=89.9 && UV.x<121.1) {
  float frame=floor((UV.x-89.9)*.5);
  mfu_cell=vec2(-5.,frame);
  UV.x-=86.+2.*frame;
 }
 if (UV.x>=85.9 && UV.x<89.1) {
  float braid=step(87.9,UV.x);
  mfu_cell.x=-3.-braid;
  UV-=vec2(78.+2.*braid,-2.);
 }
 if (UV.x>=83.9 && UV.x<85.1) {
  mfu_cell.x=-2.;
  UV.x-=80.;
 }
 // Las capas de impacto ocupan hasta U=33. MFU usa 40–61 en menús y 62–83 en juego.
 if (UV.x>=39.9 && UV.x<83.1) {
  float world=step(61.9,UV.x);
  vec2 tag=vec2(40.+22.*world,0.);
  mfu_cell=floor((UV-tag+.1)*.5);
  UV-=tag+2.*mfu_cell;
  // La celda frontal 48 usa la imagen del creador con el degradado de diálogo.
  if (mfu_cell.x==0. && mfu_cell.y==48.) {
   mfu_cell.y=24.;
   UV.y+=2.;
  }
  UV.x+=4.*world;
 }
 float mfu_hair=float(UV.x>=7.9 && UV.x<9.1);
 if (mfu_hair>0.5) {
  // La banda V=4 identifica solo el pelo del dash en el mundo.
  if (UV.y>=3.9) {
   mfu_hair=2.;
   UV.y-=2.;
  }
  UV-=UV.y>=1.9 ? vec2(4.,2.) : vec2(8.,0.);
 }
 impact_pass=vec2(-1.,0.);
 impact_point=VERTEX;
 // Banda exclusiva de los decorados exteriores. Viajeros y figuras conservan V original.
 scenery_kind=0.;
 bool cascade_tree=UV.x>=-4.1 && UV.x<=-2.9 && UV.y>=19.9 && UV.y<20.6;
 if (cascade_tree) UV.y-=8.;
 bool near_oak=UV.x>=-4.1 && UV.x<=-2.9 && UV.y>=17.9 && UV.y<18.6;
 if (near_oak) UV.y-=16.;
 bool far_oak=UV.x>=-4.1 && UV.x<=-2.9 && UV.y>=15.9 && UV.y<16.6;
 if (far_oak) UV.y-=12.;
 bool torii=UV.x>=-4.1 && UV.x<=-2.9 && UV.y>=13.9 && UV.y<15.1;
 if (torii) UV.y-=4.;
 bool valley_art=UV.x>=-4.1 && UV.x<=-2.9 && UV.y>=9.9 && UV.y<13.1;
 if (valley_art) UV.y-=8.;
 if (valley_art && UV.y>3.9 && UV.y<5.1) impact_point=(MODEL_MATRIX*vec4(VERTEX,0.,1.)).xy;
 if (UV.x>=-4.1 && UV.x<=-2.9 && UV.y>=1.9 && UV.y<9.1) {
  scenery_kind=floor((UV.y+.1)*.5);
  UV.y-=2.*scenery_kind;
  if (near_oak) scenery_kind+=.0625;
  if (far_oak) scenery_kind+=.125;
  if (valley_art) scenery_kind+=torii ? .5 : .25;
  if (cascade_tree) scenery_kind=2.375;
 }
 landscape_pass=float(UV.y < -0.75)+float(UV.y < -2.75)+float(UV.y < -4.75);
 UV.y+=landscape_pass*2.0;
 if (UV.x>=9.9) {
  impact_pass=floor((UV-vec2(9.9,-.1))*.5);
  UV-=vec2(10.,0.)+impact_pass*2.;
 }
 // The creator already displays the painted travel palette directly.
 // Banda de piedra de Landscape, común a figuras y fragmentos.
 float camp_variant=-1.;
 if (UV.x < -12.5) {
  camp_variant=floor((-UV.x-12.5)*.5);
  UV.x+=8.+2.*camp_variant;
 }
 statue = float(UV.x < -2.5)+float(UV.x < -4.5)+float(UV.x < -6.5)+float(UV.x < -8.5)+float(UV.x < -10.5);
 UV.x += statue>0.5 ? 2.+2.*statue : 0.;
 // V=2, calzada fija. V=4, hojas independientes con el mismo pigmento.
 valley_road=float(statue>4.5 && UV.y>1.5)+float(statue>4.5 && UV.y>3.5);
 if (valley_road>1.5) {
  // RG es el brazo de la hoja en reposo. Se conserva su longitud al inclinarlo.
  vec2 arm=(COLOR.rg-.5)*vec2(200.,-200.);
  vec2 root=VERTEX-arm;
  float h=length(arm);
  // Trece ondas anchas y setenta cortas cierran el ciclo de 74 metros.
  float along=root.x*TAU/(74.*84.);
  float phase=along*13.-airflow*1.72-weather_time*1.07;
  float lag=.009*h+.017*root.y;
  float ripple=sin(phase+lag)+.29*sin(phase*2.+lag*1.6+along*44.);
  // La hierba corta del borde lejano necesita más arco y flexiona antes.
  bool rear=root.y<0.;
  float swing=tanh(give.x*(.26*wind_pressure+.36*ripple));
  float arc=rear ? .70 : .58;
  // Evitar que una hoja ya inclinada cruce el suelo en un vendaval.
  if (arm.x*swing>0.) arc=min(arc,max(0.,-arm.y)/max(h,1.));
  float bend=arc*swing*smoothstep(0.,rear ? 9. : 30.,h);
  VERTEX=root+mat2(vec2(cos(bend),sin(bend)),vec2(-sin(bend),cos(bend)))*arm;
  impact_point=vec2((MODEL_MATRIX*vec4(VERTEX,0.,1.)).x,VERTEX.y);
  COLOR.rgb=vec3(COLOR.b*(1.33+.10*sin(phase+lag)));
 }
 UV.y-=2.*valley_road;
 floor_shadow = float(UV.x < -0.5);
 UV.x += 2.0 * floor_shadow;
 ash_data = vec4(0.0,0.0,-1.0,0.0);
 if (UV.y >= 15.9) {
  float ash_rank = floor((UV.y-16.0)*0.5);
  UV.y -= 16.0+2.0*ash_rank;
  ash_data.xy = VERTEX;
  // Bandas 16 y 17: silueta y partículas del mismo viaje en ambos sentidos.
  if (ash_rank == 16. || ash_rank == 17.) {
   ash_data.w = ash_rank - 14.;
   if (ash_rank == 17.) {
    vec2 sample_at=UV-vec2(2.,0.);
    float key=fract(dot(sample_at,vec2(137.43,91.17)));
    float start=.16+(.91-sample_at.y)*.86+.038*(key-.5);
    float t=clamp((COLOR.a-start)/(.22+.17*key),0.,1.);
    float angle=key*31.+4.2*t;
    float speed=fract(dot(sample_at,vec2(71.93,341.57)));
    vec2 drift=vec2((.12+.14*speed)*sin(angle),-.11-.81*speed*speed)*t;
    float radius=(.0028+.0052*key)*smoothstep(0.,.07,t)*(1.-smoothstep(.54,1.,t));
    VERTEX=sample_at+drift+VERTEX*radius*vec2(1.,1.25+t*speed*2.);
   }
  } else if (ash_rank >= 8.0 && ash_rank < 16.0) {
   // Al aparecer, el rango colorea solo la ceniza. El cuerpo ya trae su sombreado.
   ash_color = ash_palette[clamp(int(ash_rank)-8,0,7)];
  } else {
   // Al morir, todos los rangos se deshacen desde la cabeza hasta los pies.
   ash_data.y = 1.0 - ash_data.y;
   ash_data.w = 1.0;
   ash_color = COLOR.rgb;
   COLOR.rgb = vec3(1.0);
  }
  ash_data.z = COLOR.a;
  COLOR.a = 1.0;
 }
 float air_pass = step(13.9,UV.y);
 UV.y -= air_pass*14.0;
 float flask = step(11.9,UV.y);
 UV.y -= flask*12.0;
 float hearth = step(7.9,UV.y);
 UV.y -= hearth*8.0;
 float travel_piece = step(3.9,UV.y);
 UV.y -= travel_piece*4.0;
 float dialogue = step(1.9,UV.y);
 UV.y -= dialogue*2.0;
 float actor = step(1.9,UV.x);
 float rival = step(5.9,UV.x);
 UV.x -= rival*4.0;
 float eva = step(3.9,UV.x);
 UV.x -= (actor+eva)*2.0;
 actor_flags = vec3(actor, eva, rival+homunculus+2.*elder+.25*far_paw+3.*thief_turn+crypt_ink);
 layer_flags = vec4(dialogue, travel_piece, hearth, flask);
 pass_flags = vec4(soft_ink, mfu_hair, camp_variant, air_pass);
 paint_tint = COLOR;
}

float opening(float x, float a, float b) {
 return smoothstep(a,a+15.0,x)*(1.0-smoothstep(b-15.0,b,x));
}


float seed(vec2 p) {
 vec3 q = fract(p.xyx*vec3(0.1031,0.103,0.0973));
 q += dot(q,q.yzx+33.33);
 return fract((q.x+q.y)*q.z);
}

float grain(vec2 p) {
 vec2 i = floor(p);
 vec2 f = smoothstep(vec2(0.0),vec2(1.0),fract(p));
 return mix(mix(seed(i),seed(i+vec2(1,0)),f.x),mix(seed(i+vec2(0,1)),seed(i+1.0),f.x),f.y);
}

// Keep the light shafts fixed to the openings as the camera moves.
vec4 atmosphere(vec2 pixel) {
 vec2 wall = (pixel-vec2(wall_x,wall_y))/1.14;
 if (ash_chapel) {
  float drift = texture(air_noise,wall*vec2(.0016,.005)-vec2(weather_time*.009+airflow*.004,0.)).r;
  float veil = smoothstep(285.,565.,wall.y)*(1.-smoothstep(565.,768.,wall.y));
  // La pared del nicho corta la bruma entre los dos pilares.
  veil *= 1.-smoothstep(1310.,1350.,wall.x)+smoothstep(1668.,1708.,wall.x);
  return vec4(vec3(.69,.67,.71),veil*drift*.085*(1.-twilight));
 }
 if (wall.x<0.0) wall.x+=1236.0;
 if (wall.x>1672.0) wall.x-=1184.0;
 float x = wall.x+(wall.y-370.0)*0.46;
 float shafts = opening(x,751.0,851.0)+opening(x,874.0,1045.0)+opening(x,1068.0,1177.0);
 float streak = texture(air_noise,vec2(x*0.003,0.12)).r;
 float beam = shafts*(0.36+0.74*streak+0.47*smoothstep(0.61,0.64,streak));
 beam *= smoothstep(198.0,396.0,wall.y)*(1.0-smoothstep(423.0,755.0,wall.y));
 vec3 sun = mix(vec3(1.0,0.88,0.62),vec3(0.44,0.66,1.0),twilight);
 vec3 hue = sun;
 float rays = 0.18;
 if (weather==1) {
  hue=vec3(0.61,0.82,1.0);
  rays=0.052+sheet_light*0.38;
 } else if (weather==2) {
  hue=vec3(1.0,0.78,0.59);
  rays=0.24;
 } else if (weather==3) {
  hue=vec3(0.55,0.84,0.91);
  rays=0.087;
 } else if (weather==4) {
  hue=vec3(0.78,0.9,1.0);
 } else if (weather==5) {
  hue=vec3(1.0,0.34,0.105);
 } else if (weather==6) {
  hue=vec3(0.37,0.91,1.0);
  rays=0.24;
 } else if (weather==7) {
  hue=mix(vec3(0.26,0.87,1.0),vec3(0.68,0.36,1.0),smoothstep(750.0,1177.0,x));
  rays=0.16;
 }
 if (!painted_chapel) {
  // Penumbra ancha alrededor de las tres lancetas y polvo suspendido a contraluz.
  float penumbra = 1.-smoothstep(42.,324.,abs(x-956.));
  float veil = texture(air_noise,vec2(wall.x*.0014-airflow*.006,wall.y*.004+weather_time*.008)).r;
  float haze = smoothstep(316.,560.,wall.y)*(1.-smoothstep(560.,745.,wall.y));
  float halo = 1.-smoothstep(.0,1.,length((wall-vec2(962.,323.))/vec2(340.,316.)));
  beam = beam*(chapel_cels ? .94 : .74) + halo*.88 + penumbra*haze*(.32+.52*veil);
  beam += .44*(1.-smoothstep(.0,1.,length((wall-vec2(298.,476.))/vec2(262.,238.))));
 }
 float alpha = beam*mix(0.18,rays,weather_strength);
 alpha = alpha*(1.0-0.64*twilight)+sheet_light*0.14;
 return vec4(mix(sun,hue,weather_strength),alpha);
}

float ivy_leaf(vec2 p) {
 vec3 c=texture(masonry,p/vec2(1672.,941.)).rgb;
 return smoothstep(.055,.095,min(c.r,c.g)-c.b);
}

bool ivy(vec2 p, bool west) {
 // Los tallos en sombra son casi negros. Incluirlos junto al contorno de tinta.
 float stem=west ? mix(579.,550.,smoothstep(362.,435.,p.y)) : mix(1331.,1346.,smoothstep(201.,327.,p.y));
 if (west) stem+=5.*smoothstep(435.,452.,p.y);
 if (p.y<(west ? 456. : 350.) && abs(p.x-stem)<4.) return true;
 float m=max(ivy_leaf(p),max(ivy_leaf(p+vec2(2.,0.)),ivy_leaf(p-vec2(2.,0.))));
 return max(m,max(ivy_leaf(p+vec2(0.,2.)),ivy_leaf(p-vec2(0.,2.))))>.5;
}

// Una sola muestra para la silueta, su relieve y el clima. La piedra descubierta
// procede de la misma hilada, fuera de la hiedra pintada en Muro.png.
vec2 hanging_ivy(vec2 p, out bool leaf) {
 leaf=false;
 if (ash_chapel) return p;
 bool west=p.x>529. && p.x<608. && p.y>324. && p.y<462.;
 bool east=p.x>1305. && p.x<1366. && p.y>191. && p.y<354.;
 if (!west && !east) return p;
 // El bisel dorado del fuste comparte color con las hojas del capitel.
 if (chapel_cels && east && p.x < 1318.+12.*smoothstep(278.,300.,p.y)) return p;
 float hang=west ? smoothstep(328.,450.,p.y) : smoothstep(194.,347.,p.y);
 float wave=sin(weather_time*1.9-p.y*.035)+.32*sin(weather_time*4.3-p.y*.065);
 vec2 offset=vec2(wave*1.35+wind_pressure*1.6,.38*sin(weather_time*2.7-p.y*.04))*give.x*hang;
 vec2 q=p-clamp(offset,vec2(-7.),vec2(7.));
 leaf=ivy(q,west);
 if (leaf) return q;
 if (!ivy(p,west)) return p;
 return vec2((west ? 605. : 1359.)+mod(p.x,4.),p.y);
}

// La máscara del muro antiguo no incluye las cadenas del campanario.
float ash_window(vec2 pixel, vec3 key, float value) {
 float opening_mask = smoothstep(.03,.94,key.g-max(key.r,key.b));
 if (pixel.x < 455. && pixel.y < 248.) opening_mask *= smoothstep(.31,.52,value);
 return opening_mask;
}

vec3 surface(sampler2D facade_art, vec3 stone, vec2 p, float screen_x, float light, float ridge) {
 if (weather==0) return stone;
 vec3 dry = stone;
 float t = weather_time;
 float fleck = seed(floor(p*vec2(0.75,1.5)));
 vec2 plane = p/vec2(1340.0,398.0);
 float patchiness = 0.73*texture(air_noise,plane).r+0.27*texture(air_noise,plane*3.71).r;
 if (weather==1 || weather==6) {
  bool rain = weather==1;
  float pool = rain ? smoothstep(0.48,0.53,patchiness) : 0.78;
  float wave = texture(air_noise,plane*vec2(2.0,12.0)-vec2(airflow*0.12,t*0.18)).r;
  float wobble = rain ? (wave-0.5)*16.0 : (patchiness-0.5)*7.0;
  float x = (screen_x-wall_x+wobble)/1.14;
  if (ash_chapel && x < -624.) x = -12.-x;
  else if (x<0.0) x+=1236.0;
  if (x>1672.0) x-=1184.0;
  vec2 coord = vec2(x,728.0-p.y*1.85+wobble);
  bool reflected_leaf;
  coord=hanging_ivy(coord,reflected_leaf);
  vec3 reflected = texture(masonry,coord/vec2(1672,941)).rgb;
  if (ash_chapel) {
   vec3 facade = texture(facade_art,coord/vec2(1672,941)).rgb;
   vec2 outside = (vec2(screen_x+wobble,wall_y+coord.y*1.14)-forest_rect.xy)/forest_rect.zw;
   reflected = mix(facade,texture(woodland,outside).rgb*vec3(.900,.913,.916)*.86,ash_window(coord,reflected,facade.g));
  } else {
   float window = smoothstep(0.08,0.65,reflected.g-reflected.r);
   reflected = mix(reflected,texture(sky_art,vec2(screen_x/1600.0,coord.y/850.0)).rgb,window);
  }
  reflected += vec3(1.0,0.58,0.23)*candle_pulse*(1.0-smoothstep(0.0,48.0,length(coord-vec2(1520,510))));
  stone = mix(stone*(rain ? 0.82 : 1.0),reflected*vec3(0.74,0.87,1.0),pool*0.49);
  float rim = pool*(1.0-pool);
  stone += vec3(0.55,0.79,1.0)*(rim*0.31+pool*(0.12*ridge+sheet_light*0.29));
  if (rain) stone += vec3(0.43,0.72,1.0)*pool*0.28*smoothstep(0.69,0.81,wave);
  if (!rain) {
   float frost = smoothstep(0.45,0.7,patchiness);
   vec2 cut = abs(fract(plane*mat2(vec2(8.7,4.1),vec2(3.1,-6.8))+patchiness*0.28)-0.5);
   float facet = min(cut.x,cut.y);
   frost += (1.0-smoothstep(0.0,0.017,facet))*smoothstep(0.56,0.71,patchiness);
   stone += vec3(0.48,0.78,1.0)*(0.09+0.24*frost+0.14*ridge);
  }
 } else if (weather==4) {
  float heat = 1.0-smoothstep(42.0,167.0,length(vec2(screen_x-fire_x,(p.y-51.0)*1.8)));
  float bank = texture(air_noise,plane*vec2(0.54,0.49)).r;
  float drift = 0.7*bank+0.3*patchiness+0.36*exp(-p.y*0.035)-0.51*heat;
  drift -= 0.097*exp(-abs(p.y-51.0)*0.024);
  // Manto de borde limpio con dos planos: el canto en sombra y la nieve iluminada.
  float snow = smoothstep(0.461,0.469,drift);
  float crest = smoothstep(0.486,0.494,drift);
  vec3 powder = mix(vec3(0.36,0.46,0.61),vec3(0.57,0.68,0.85),crest);
  powder += vec3(0.05,0.055,0.06)*smoothstep(0.56,0.568,drift)+0.09*light;
  stone = mix(stone,powder,snow*0.93);
 } else if (weather==5) {
  stone += vec3(1.0,0.31,0.08)*smoothstep(0.55,0.83,patchiness)*(0.09+0.17*ridge)*(0.86+0.14*sin(t*3.0+p.x*0.025));
 } else if (weather==7) {
  float veil = 0.5+0.5*sin(p.x*0.009+p.y*0.037+t*0.56+patchiness*3.0);
  stone += mix(vec3(0.19,0.08,0.41),vec3(0.07,0.31,0.41),veil)*patchiness*0.64;
  stone += smoothstep(0.998,1.0,fleck)*(0.3+0.25*sin(t*2.0+p.x));
 } else {
  stone += vec3(1.0,0.82,0.49)*light*(0.035+0.035*sin(p.x*0.013-t*1.9));
 }
 return mix(dry,stone,weather_strength);
}

// Mirror the emitter across the contact line. A narrow second band
// catches the raised edges of the stone without blurring the ink.
float reflected_band(vec2 ground, vec2 emitter, float ridge) {
 vec2 ray = (ground - vec2(emitter.x,-emitter.y))*vec2(1.0,0.44);
 float r2 = dot(ray,ray);
 return (1.0-smoothstep(100.0,14400.0,r2))*0.065
      + (1.0-smoothstep(400.0,625.0,r2))*(0.035+0.12*ridge);
}

float contact_y() {
 return wall_y+728.0*1.14+50.0;
}

vec3 paving(sampler2D tiles, vec2 pixel) {
 // The contact line sits 51 canvas units below the back wall.
 float depth = (pixel.y-728.0)*344.0/213.0;
 // Todas las filas avanzan con el plano de los pies.
 float world = pixel.x+floor_scroll;
 // Compress the distant courses and stagger the joints between repeats.
 float course = depth/(196.0+0.44*depth);
 float tile = fract(world/1320.0+0.37*floor(course*5.0));
 vec2 uv = vec2(tile,course);
 vec2 footprint = vec2(0.0,0.28*fwidth(course));
 if (ash_chapel) {
  // Extender las losas por reflexión sin repetir el muro al mover la cámara.
  uv = vec2(1.-abs(mod(world/1672.,2.)-1.),(729.+depth*.61)/941.);
  footprint = vec2(0.);
 }
 vec3 stone = ash_chapel ? texture(tiles,uv).rgb : 0.5*(texture(paving_art,uv-footprint).rgb+texture(paving_art,uv+footprint).rgb);
 if (ash_chapel) stone = chapel_detail(tiles,uv,1./vec2(1672.,941.),stone,.72);
 vec2 lip_uv = uv-vec2(0.0,0.0016);
 float lip = ash_chapel ? texture(tiles,lip_uv).g : texture(paving_art,lip_uv).g;
 float ridge = smoothstep(0.024,0.105,stone.g-lip);
 float seam = smoothstep(0.025,0.11,lip-stone.g);
 // Raking light fans out from the three chapel windows.
 float x = ((pixel.x-800.0)/(1.0+depth*0.001)+800.0-wall_x+depth*0.52)/1.14;
 float rays = opening(x,750.0,852.0)+opening(x,878.0,1051.0)+opening(x,1074.0,1174.0);
 float light = rays*smoothstep(0.0,45.0,depth)*(1.0-smoothstep(110.0,340.0,depth));
 float glow = (1.0-smoothstep(0.0,125.0,abs(x-1520.0)))*exp(-depth*0.015);
 // Match the neutral masonry, keeping the window tint in the reflected light.
 float value = dot(stone,vec3(0.299,0.587,0.114));
 if (ash_chapel) {
  light *= .16;
  ridge *= .26;
  stone *= 1.07;
 } else if (painted_chapel) {
  float pool = 1.-smoothstep(80.,610.,abs(x-951.));
  stone = mix(vec3(value),stone,.72)*(.74+.44*pool);
  light = pool*.66;
  ridge *= .35;
 } else if (chapel_cels) {
  // Mantener la pizarra neutra en sombra y recoger el sol en los cantos.
  float spill = (1.-smoothstep(28.,466.,abs(x-940.)))*(1.-smoothstep(58.,275.,depth));
  stone = mix(vec3(value),stone,.46)*(.86+.21*spill);
  stone += vec3(.052,.042,.024)*light*smoothstep(.10,.19,value);
  light = .81*light + spill;
  ridge *= .60;
 } else {
  stone = mix(vec3(value),stone,0.23)*vec3(1.015,1.0,0.976);
  stone = (stone-0.25)*1.04+0.25;
  float spill = 1.-smoothstep(28.,466.,abs(x-940.));
  light = .55*light + spill*1.14*(1.-smoothstep(58.,275.,depth));
  stone *= .89+.19*spill;
  ridge *= .60;
 }
 stone *= 0.81+0.19*smoothstep(0.0,33.0,depth)-0.16*smoothstep(160.0,330.0,depth);
 stone += vec3(0.89,0.93,1.0)*(light*stone.g*0.28+ridge*(0.065+0.085*light));
 stone += vec3(1.0,0.58,0.26)*glow*(0.092+0.009*sin(TIME*5.2));
 vec2 ground = vec2(pixel.x,depth-51.0);
 vec3 reflection = vec3(.46,.22,.09)*hearth_heat*candle_pulse*
     reflected_band(ground,vec2(fire_x,-49.0),ridge);
 if (combat_light.z>0.001) {
  vec2 hit = combat_light.xy-vec2(0.0,contact_y());
  reflection += combat_tint.rgb*combat_light.z*reflected_band(ground,hit,ridge);
 }
 float wet = weather==1 ? weather_strength : 0.0;
 stone = surface(tiles,stone,vec2(world,depth),pixel.x,light,ridge);
 stone += reflection*(1.0-seam)*(1.0+wet)*smoothstep(0.0,24.0,depth);
 return max(stone-0.045*seam,vec3(0.0));
}

// Cada canal tiene su propio ritmo y deja una estela corta tras la gota.
float runoff(vec2 p) {
 float lane=floor(p.x/12.);
 float key=seed(vec2(lane,17.));
 float phase=fract(weather_time*(.26+.32*key)+key*27.);
 phase-=.105*sin(6.283185*phase);
 float y=(fract(p.y/(66.+30.*key)-phase+.5)-.5)*(66.+30.*key);
 float x=mod(p.x,12.)-2.-8.*key+.55*sin(p.y*.15+lane);
 float trail=smoothstep(-12.,0.,y)*(1.-smoothstep(0.,1.,y));
 float bead=1.-smoothstep(.42,1.36,length(vec2(x,y*.76)));
 return (.29*trail*(1.-smoothstep(.12,.94,abs(x)))+bead)*smoothstep(.08,.38,key);
}
float statue_runoff(vec2 p) {
 float lane=floor(p.x/14.);
 float key=seed(vec2(lane,17.));
 float speed=seed(vec2(lane,39.));
 float phase=fract(weather_time*(.18+.54*speed)+key*27.);
 phase-=(.045+.08*key)*sin(6.283185*phase);
 float y=(fract(p.y/(66.+30.*key)-phase+.5)-.5)*(66.+30.*key);
 float x=mod(p.x,14.)-2.5-9.*seed(vec2(lane,53.))+.72*sin(p.y*.15+lane);
 float trail=smoothstep(-12.,0.,y)*(1.-smoothstep(0.,1.,y));
 float bead=1.-smoothstep(0.,1.62,length(vec2(x,y*.76)));
 return (.18*trail*(1.-smoothstep(0.,1.18,abs(x)))+.66*bead)*smoothstep(.08,.38,key);
}

// La gota se acumula, vence la tensión superficial y deja una estela que se seca.
float surface_drop(vec2 p, float relief) {
 p.x+=.85*sin(p.y*.135)+.55*relief;
 p.y+=37.*seed(vec2(floor(p.x/14.),9.));
 vec2 tile=floor(p/vec2(14.,46.));
 float rate=seed(tile+13.);
 float clock=weather_time*(.39+.32*rate)+seed(tile+41.);
 float t=fract(clock);
 float key=seed(tile+vec2(floor(clock),71.));
 float slide=smoothstep(.22,.96,t*t);
 float fade=smoothstep(.02,.24,t)*(1.-smoothstep(.76,.99,t));
 vec2 q=mod(p,vec2(14.,46.))-vec2(3.+8.*key,4.+36.*slide);
 q.x+=.68*sin(p.y*.27+key*19.);
 float stretch=smoothstep(.15,.55,slide);
 vec2 bulb=q*vec2(1.,.84-.29*stretch);
 float body=1.-smoothstep(.62,1.66,length(bulb));
 float glint=1.-smoothstep(.16,1.08,length(bulb+vec2(.31,.43)));
 float tail=smoothstep(-3.-10.*stretch,0.,q.y)*(1.-smoothstep(-1.,0.,q.y));
 tail*=1.-smoothstep(.04,.84,abs(q.x));
 return fade*(.65+.35*rate)*(.39*body+.69*glint+.35*tail);
}

// El hielo se fija al dibujo de cada fragmento, incluso al girar y caer.
vec3 frozen_statue(vec3 base, vec2 pixel, float lip, float rim) {
 vec2 local=fract(pixel/512.);
 vec2 p=pixel*.45;
 float bank=texture(air_noise,p*.0024).r;
 float grain_ice=texture(air_noise,p*vec2(.011,.016)).r;
 float wing=smoothstep(.15,.43,abs(local.x-.5));
 float foot=smoothstep(.72,.93,local.y);
 float shelter=1.-smoothstep(.07,.24,length((local-vec2(.52,.38))*vec2(1.,1.35)));
 float depth=.68*bank+.32*grain_ice+.14*wing+.13*foot+.10*lip-.16*shelter;
 float glaze=smoothstep(.39,.61,depth);
 float crust=smoothstep(.57,.615,depth);
 vec2 planes=fract(mat2(vec2(.042,.019),vec2(.018,-.029))*p+bank*.64);
 float facet=step(planes.x,planes.y);
 float vein=(1.-smoothstep(.0,.046,abs(planes.x-planes.y)))*smoothstep(.45,.7,grain_ice);
 float sheen=smoothstep(.93,1.,sin(weather_time*1.35+p.x*.041+p.y*.027));
 vec3 ice=base*vec3(.69,.88,1.04)+vec3(.065,.17,.26);
 vec3 color=mix(base,ice,.65*glaze);
 color+=vec3(.56,.81,.97)*crust*(.09+.066*facet+.21*vein+.14*lip);
 color+=vec3(.77,.94,1.)*(rim*.23+lip*.085+sheen*(vein+.5*lip)*.28)*glaze;
 return color;
}

// La nieve se posa sobre los salientes. La escarcha conserva el dibujo interior.
vec3 winter_surface(vec3 base, vec2 p, float top, float relief, float stone) {
 float bank=texture(air_noise,p*vec2(.004,.006)).r;
 float exposed=max(top,relief*(.19+.23*stone));
 float cover=smoothstep(.35,.68,bank);
 if (weather==4) {
  p.y+=11.*seed(vec2(floor(p.x/12.),19.));
  vec2 tile=floor(p/12.);
  float key=seed(tile);
  float age=fract(weather_time*(.22+.16*key)+seed(tile+15.));
  float drift=1.-smoothstep(.0,.32,age);
  vec2 q=mod(p,12.)-vec2(2.+8.*key,6.+3.*seed(tile+7.));
  q+=vec2(1.7*drift,4.5*drift);
  float flake=(1.-smoothstep(.4,1.55,length(q)))*smoothstep(.0,.24,age)*(1.-smoothstep(.48,.98,age));
  float snow=exposed*(.40+.46*cover)+flake*(.12+.32*cover+.20*exposed)*smoothstep(.10,.51,key);
  return mix(base,vec3(.84,.91,.98),min(.86,snow));
 }
 vec2 cut=abs(fract(mat2(vec2(.047,.021),vec2(.018,-.036))*p+bank*.32)-.5);
 float seam=1.-smoothstep(.0,.043,min(cut.x,cut.y));
 float frost=smoothstep(.49,.71,bank+.12*exposed);
 float glimmer=smoothstep(.89,1.,sin(weather_time*1.7+p.x*.055+p.y*.032));
 float ice=.31*exposed+frost*(.045+stone*.19+seam*.14);
 return mix(base,vec3(.54,.77,.93),ice)+vec3(.65,.89,1.)*glimmer*exposed*.13;
}

// La nieve recoge el azul del cielo aunque el sol tiña el resto del dibujo.
vec3 snow_light() {
 vec3 light=valley_road>1.5 ? valley_stone.rgb : paint_tint.rgb;
 float value=dot(light,vec3(.299,.587,.114));
 return mix(light,value*vec3(.95,1.,1.10),.68);
}

// Nieve asentada en cabeza, hombros, alas y pliegues. Deja libre la piedra vertical.
vec3 statue_snow(vec3 base, float value, float over, float sky, float bank, float fine) {
 float cap=1.-smoothstep(.25,.65,sky);
 float fold=smoothstep(.05,.13,value-over)*smoothstep(.40,.50,.6*bank+.4*fine);
 float cover=max(.90*cap,.72*fold);
 vec3 powder=mix(vec3(.50,.61,.77),vec3(.90,.94,1.),smoothstep(.12,.42,value+.16*cap));
 return mix(base,powder*snow_light(),cover);
}

// Lo vivo de los fondos pintados: verdes y telas o follajes rojos.
float living(vec3 c) {
 float leaf=smoothstep(.015,.09,c.g-max(c.r*.97,c.b));
 return max(leaf,.7*smoothstep(.16,.30,c.r-max(c.g,c.b)));
}

// Desplazamiento en píxeles del arte. La ráfaga recorre el paisaje, no late en bloque.
vec2 sway(vec2 p, float amount) {
 float front=.55+.45*sin(p.x*.006-weather_time*1.15);
 float wave=sin(weather_time*2.1-p.x*.033+p.y*.021)+.42*sin(weather_time*4.7-p.x*.087+p.y*.05);
 return vec2(wave*(.45+front)+1.5*wind_pressure,.28*wave)*amount;
}

// Hoja a medio helar: conserva la nervadura y deja asomar su color.
vec3 frozen_leaf(vec3 c, vec2 p, float light) {
 if (weather!=4 && weather!=6) return c;
 float value=dot(c,vec3(.299,.587,.114));
 float bank=texture(air_noise,p*.0135).r;
 vec3 ice=mix(vec3(.17,.27,.37),vec3(.72,.86,.96),smoothstep(.10,.58,value));
 if (weather==4) ice=mix(ice,vec3(.87,.92,.98),light*.7);
 float cover=smoothstep(.30,.62,bank+.30*light);
 return mix(c,ice,weather_strength*cover*(weather==6 ? .72 : .62));
}

// Horizontes: el agua apaga el color, la nieve cuaja y el hielo vela sin tapar el dibujo.
vec3 horizon_weather(vec3 color, vec3 art, vec2 p, float crest, float leaf) {
 if (weather==1) {
  float value=dot(color,vec3(.299,.587,.114));
  float curtain=texture(air_noise,vec2(impact_point.x*.0011-airflow*.05,.3+impact_point.y*.0002)).r;
  vec3 wet=mix(color,vec3(value)*vec3(.82,.92,1.04),.36)*(.80+.16*curtain);
  return mix(color,wet,weather_strength);
 }
 if (weather!=4 && weather!=6) return color;
 float value=dot(art,vec3(.299,.587,.114));
 float bank=.64*texture(air_noise,p*vec2(.0013,.0024)).r+.36*texture(air_noise,p*vec2(.0067,.0098)).r;
 float water=smoothstep(.03,.12,art.b-art.r)*(1.-leaf);
 float lamp=smoothstep(.24,.40,art.r-art.b)*smoothstep(.80,.93,art.r)*(1.-leaf);
 float drift=bank+.20*leaf+.26*crest-.34*water-.5*lamp-.9*(1.-weather_strength);
 // Los huecos en sombra quedan a cubierto.
 drift-=.16*(1.-smoothstep(.07,.17,value));
 // Tres planos de nieve sobre el volumen pintado, sin degradado de niebla.
 float plane=.55*smoothstep(.13,.17,value)+.45*smoothstep(.33,.39,value);
 vec3 powder=mix(vec3(.31,.41,.57),vec3(.90,.94,1.),mix(plane,smoothstep(.08,.56,value),.45));
 if (weather==4) {
  float cover=.34*smoothstep(.36,.42,drift)+.48*smoothstep(.45,.49,drift);
  return mix(color,powder*snow_light(),cover);
 }
 float cover=.24*smoothstep(.36,.44,drift)+.24*smoothstep(.50,.55,drift);
 vec3 glaze=powder*vec3(.74,.92,1.04)*snow_light();
 float glint=smoothstep(.93,1.,sin(weather_time*1.35+p.x*.021+p.y*.013))*crest;
 return mix(color,glaze,cover)+vec3(.30,.42,.50)*glint*weather_strength;
}

// Caminos exteriores. p sigue el dibujo de la calzada y p.y crece hacia la cámara.
vec3 road_weather(sampler2D source_art, vec3 stone, vec2 p, float ridge) {
 if (weather==0 || (valley_road>.5 && (weather==2 || weather==3))) return stone;
 vec2 plane=p/vec2(1340.,398.);
 float patchiness=.73*texture(air_noise,plane).r+.27*texture(air_noise,plane*3.71).r;
 if (weather==1 || weather==6) {
  bool rain=weather==1;
  float pool=(rain ? smoothstep(.49,.54,patchiness) : .72)*smoothstep(4.,46.,p.y);
  if (valley_road>.5) {
   // El agua queda en las depresiones del sendero, sin reflejos de cielo en la hierba.
   float path=smoothstep(116.,179.,p.y)*(1.-smoothstep(325.,401.,p.y));
   pool*=path*(1.-.53*ridge)*smoothstep(.41,.62,patchiness);
  }
  float wave=texture(air_noise,plane*vec2(2.,12.)-vec2(airflow*.12,weather_time*.18)).r;
  float wobble=rain ? (wave-.5)*.05 : (patchiness-.5)*.03;
  vec3 sky=texture(sky_art,vec2(impact_point.x/1600.+wobble,.52-p.y*.00062+wobble)).rgb;
  vec3 wet=mix(stone*(rain ? .74 : .96),sky*vec3(.70,.84,1.),pool*(rain ? .46 : .30));
  wet+=vec3(.55,.79,1.)*(pool*(1.-pool)*.30+pool*(.10*ridge+sheet_light*.29));
  if (rain) wet+=vec3(.43,.72,1.)*pool*.24*smoothstep(.69,.81,wave);
  else {
   vec2 cut=abs(fract(plane*mat2(vec2(8.7,4.1),vec2(3.1,-6.8))+patchiness*.28)-.5);
   float crack=(1.-smoothstep(0.,.017,min(cut.x,cut.y)))*smoothstep(.56,.71,patchiness);
   wet+=vec3(.44,.70,.92)*(.07+.22*smoothstep(.45,.70,patchiness)+.34*crack+.12*ridge);
  }
  return mix(stone,wet,weather_strength);
 }
 if (weather==2 || weather==3) {
  // Rachas de polvo a ras de suelo.
  float dust=texture(air_noise,vec2(p.x/1340.-airflow*(weather==3 ? .55 : .16),p.y*.011)).r;
  return stone+vec3(.62,.55,.44)*smoothstep(.60,.78,dust)*(weather==3 ? .30 : .10)*weather_strength;
 }
 if (weather==4) return stone;
 return surface(source_art,stone,p,impact_point.x,0.,ridge);
}

// Manto del camino: canto en sombra, cara clara y las losas asomando bajo la capa fina.
vec3 road_snow(vec3 color, vec3 stone, vec2 p, float ridge) {
 vec2 plane=p/vec2(1340.,398.);
 float fine=texture(air_noise,plane*3.71).r;
 float drift=.52*texture(air_noise,plane*vec2(.54,.49)).r+.36*texture(air_noise,plane).r+.12*fine;
 drift+=.20*exp(-p.y*.030)+.05*ridge-.6*(1.-weather_strength);
 float value=dot(stone,vec3(.299,.587,.114));
 if (valley_road>.5) {
  // La nieve se conserva en las orillas y se pisa en el centro.
  drift-=.095*(1.-smoothstep(30.,130.,abs(p.y-245.)))+.038*(1.-ridge);
 }
 float thin=smoothstep(.43,.47,drift);
 float deep=smoothstep(.475,.487,drift);
 float bright=smoothstep(.505,.52,drift);
 vec3 powder=mix(vec3(.47,.58,.74),vec3(.80,.87,.97),.55*deep+.45*bright);
 powder+=(value-.32)*.26*(1.-.6*bright)+.05*smoothstep(.52,.60,fine);
 float glint=step(.9965,seed(floor(p*.6)))*(.5+.5*sin(weather_time*1.7+p.x*.3));
 float cover=.36*thin+.57*deep;
 if (valley_road>.5) cover*=valley_finish*weather_strength;
 return mix(color,(powder+.22*glint*bright)*snow_light(),cover);
}

vec3 weather_light(vec3 result, vec2 pos, float top, vec3 paint, vec2 surface, float glint) {
 vec3 dry = result;
 float t = weather_time;
 if (weather==1) {
  float film=texture(air_noise,surface*vec2(.016,.004)-vec2(0.,t*.026)).r;
  float shine=smoothstep(.43,.76,film);
  float water=surface_drop(surface,glint)*(.23+.10*shine+.07*glint);
  float specular=top*.115+glint*(.035+.15*shine)+shine*.075*paint.g;
  result=result*vec3(.83,.86,.92)+vec3(.73,.88,1.)*(water+specular+sheet_light*(top*.26+.08));
 } else if (weather==4 || weather==6) {
  result=winter_surface(result,surface,top,glint,0.);
 } else if (weather==5) {
  result += vec3(1.0,0.36,0.09)*(0.06+0.035*sin(t*4.0+pos.x*0.05))*(1.0+top);
 } else if (weather==7) {
  result += mix(vec3(0.48,0.22,0.95),vec3(0.2,0.76,1.0),0.5+0.5*sin(pos.y*0.04+t))*top*0.34;
 } else {
  result *= 0.96+0.08*texture(air_noise,pos*0.002-vec2(airflow*0.08,0.0)).r;
 }
 return mix(dry,result,weather_strength);
}

// Keep authored scenery and Eva's illustrations untouched. Apply ink to
// equipment, articulated character pieces and their recoloured variants.
// Distancia al canto superior de cada tronco delantero en el atlas de 540.
float log_edge(vec2 p, vec2 a, vec2 b) {
 vec2 axis=b-a;
 vec2 local=p-a;
 float along=clamp(dot(local,axis)/dot(axis,axis),0.,1.);
 return length(local-along*axis);
}

vec4 refuge_flame(vec2 uv) {
 float t=weather_time;
 float y=.76-uv.y;
 float h=max(y,0.);
 float x=uv.x-.5;
 // Dos escalas de turbulencia suben con el aire. La raíz permanece fija.
 vec2 flow=vec2(x*1.12,h*.58-t*.32);
 float roll=texture(air_noise,flow).r-.5;
 float curl=texture(air_noise,flow*2.35+vec2(.31,.18*t)).r-.5;
 float drift=h*(.19*wind_pressure+.14*sin(4.1*t-13.*h)+.38*roll);
 float u=x-drift-(.026+.13*h)*curl;
 float vapor=abs(u+.055*sin(18.*h-3.1*t)+.08*curl);
 float mist=(1.-smoothstep(.006,.095+.12*h,vapor))*smoothstep(.14,.31,h)
           *(1.-smoothstep(.34,.74,h))*clamp(.10+.23*roll+.13*curl,0.,.21);
 // El frente de combustión se abre, se corta y vuelve a unirse al ascender.
 float lift=h*(1.+.21*sin(5.3*t-10.*h)+.5*roll);
 float blade=.132-.244*lift-abs(u+.052-.21*h);
 float fork=.104-.221*lift-abs(u-.161+.16*h+.028*sin(6.7*t-17.*h));
 float lick=.087-.215*lift-abs(u+.222-.28*h);
 // Las llamas exteriores arden desde los extremos de la pila y convergen al subir.
 float left=.058-.202*lift-abs(u+.292-.37*h+.027*sin(5.1*t-19.*h));
 float right=.069-.197*lift-abs(u-.278+.31*h+.032*sin(7.4*t-15.*h));
 float field=max(max(blade,max(fork,lick)),max(left,right))+.043*curl+.028*roll;
 field=min(field,.68-h-.35*abs(u));
 float aa=clamp(.58*fwidth(field),.004,.016);
 float flame=smoothstep(-aa,aa,field)*smoothstep(-.012,.052,y+.05*roll);
 float heat=field-.058*h+.019*curl;
 vec3 tint=mix(vec3(.94,.28,.065),vec3(1.,.57,.14),smoothstep(-.009,.012,heat));
 tint=mix(tint,vec3(1.,.81,.36),smoothstep(.013,.023,heat));
 tint=mix(tint,vec3(1.,.95,.72),smoothstep(.038,.052,heat));
 float alpha=flame*(.62+.38*smoothstep(-.009,.018,heat));
 // La leña tapa el pie del fuego. Solo sus aristas reciben el reflejo.
 vec2 p=vec2(124.2,498.96)+vec2(x*1.34,-y*1.88)*133.17*hearth_heat;
 float diagonal=log_edge(p,vec2(99.,500.),vec2(123.,474.));
 float base=log_edge(p,vec2(112.,503.),vec2(149.,494.));
 float front=min(diagonal,base);
 float facing=diagonal<base ? p.x+p.y-598. : 503.-p.y-.243*(p.x-112.);
 float rim=(1.-smoothstep(.35,2.1,abs(front-4.6)))*smoothstep(0.,3.,facing);
 rim*=smoothstep(.43,.88,hearth_heat);
 alpha*=smoothstep(3.2,5.7,front);
 float cinder=texture(air_noise,p*.041).r+.13*sin(t*4.8+p.x*.39);
 float ember=smoothstep(.36,.69,cinder)*rim*.92;
 float bed=(1.-smoothstep(.008,.045,abs(y-.013+.034*roll)))
          *(1.-smoothstep(.10,.29,abs(x)))*smoothstep(.33,.64,cinder)*smoothstep(4.,6.,front);
 float coal=max(ember,bed)*hearth_heat;
 vec3 glow=mix(vec3(.88,.19,.04),vec3(1.,.68,.22),smoothstep(.55,.82,cinder));
 float halo=.31*(1.-smoothstep(.0,.072,abs(field)))*smoothstep(.02,.08,h)
           *(1.-smoothstep(.31,.60,h))*smoothstep(4.,8.,front);
 float light=max(max(alpha,coal),halo);
 vec3 fire=mix(coal>halo ? glow : vec3(.96,.36,.09),tint,smoothstep(.0,.32,alpha));
 return vec4(mix(vec3(.63,.59,.56),fire,smoothstep(.0,.14,light)),max(mist,light));
}

// Canal tallado en el mismo plano que el zócalo de la diosa.
vec3 hearth_stone(vec3 stone, vec3 timber, vec2 p, float wood) {
 vec2 q = p-vec2(124.,498.);
 float soot = 1.-smoothstep(32.,82.,length((q+vec2(0.,17.))*vec2(1.,.79)));
 stone *= 1.-.53*soot;
 vec3 charred = mix(timber,vec3(dot(timber,vec3(.3,.57,.13)))*vec3(.93,.92,1.08),.53);
 stone = mix(stone,charred*.71,wood);
 float x = abs(q.x);
 float ledge = q.y-9.+max(0.,x-36.)*.39;
 float edge = max(x-59.+max(ledge,0.)*.6,max(-ledge,ledge-10.));
 float seam = abs(mod(q.x+.34*ledge+13.,29.)-14.5);
 float top = 1.-smoothstep(1.8,3.2,ledge);
 vec3 lip = vec3(.115,.111,.14)+vec3(.106,.098,.113)*top;
 lip *= (.82+.18*step(x,36.))*(.55+.45*smoothstep(.15,1.6,seam));
 return mix(stone,lip,1.-smoothstep(-.45,.65,edge));
}

#include "res://scripts/impact.gdshaderinc"

float masonry_detail(vec3 center, vec3 adjacent) {
 float key = adjacent.g - max(adjacent.r, adjacent.b);
 float delta = dot(center - adjacent, vec3(0.299, 0.587, 0.114));
 return delta * (1.0 - smoothstep(0.012, 0.025, key));
}

// Trazos afilados en unidades del atlas lateral de MFU.
float mfu_scratch(vec2 p, float span, float slope, float width) {
 float taper=max(0.,1.-abs(p.x)/span);
 float d=abs(p.y+slope*p.x+.16*abs(p.x));
 return smoothstep(0.,.26,taper)*(1.-smoothstep(width*taper,width*taper+1.25,d));
}

vec3 mfu_skin_marks(vec3 base, vec2 arm, vec2 waist, vec2 thigh, float damage) {
 float early=smoothstep(.04,.38,damage);
 float deep=smoothstep(.32,.85,damage);
 float dist=min(length(arm),min(length(waist),length(thigh)));
 if (dist>15.) return base;
 float bruise=1.-smoothstep(2.,14.,dist);
 vec3 wine=vec3(.39,.065,.09)*paint_tint.rgb;
 base=mix(base,base*vec3(.73,.45,.48),early*bruise*.62);
 float nick=mfu_scratch(arm,6.,.45,.95);
 nick=max(nick,.65*mfu_scratch(arm-vec2(1.,3.5),4.5,.39,.62));
 float cut=mfu_scratch(waist,6.5,.35,1.15);
 cut=max(cut,.76*mfu_scratch(waist+vec2(2.,4.),5.,.42,.65));
 cut=max(cut,mfu_scratch(thigh,8.5,-.48,1.15));
 cut=max(cut,.66*mfu_scratch(thigh-vec2(2.,4.),6.,-.42,.7));
 return mix(base,wine,max(.82*early*nick,.94*deep*cut));
}

vec3 mfu_marks(vec3 base, vec2 q, vec2 cheek, float damage, vec2 pixel) {
 float dust=smoothstep(.0,.32,damage);
 float scrape=smoothstep(.20,.54,damage);
 float blood=smoothstep(.48,.78,damage);
 vec2 flank=q-vec2(-7.,38.);
 vec2 shoulder=q-vec2(-32.,-24.);
 if (mfu_cell.x==2. || mfu_cell.x==3. || mfu_cell.x==1. || mfu_cell.x==10.) {
  vec4 joints=vec4(186.,133.,193.,293.);
  vec2 waist=vec2(208.,185.);
  if (mfu_cell.x!=1.) {
   ivec2 key=ivec2(32+int(mfu_cell.y),int(mfu_cell.x)*3);
   joints=texelFetch(mfu_anchors,key,0);
   waist=texelFetch(mfu_anchors,key+ivec2(0,1),0).xy;
   cheek.y+=9.;
  }
  base=mfu_skin_marks(base,pixel-joints.xy,pixel-waist,pixel-joints.zw,damage);
  return mix(base,vec3(.42,.075,.105)*paint_tint.rgb,.77*scrape*mfu_scratch(cheek-vec2(11.,1.),5.5,.47,.68));
 }
 float grit=seed(floor(q*.45));
 float stain=min(length((flank+vec2(4.,4.))*vec2(.65,1.)),length(shoulder));
 float dirt=1.-smoothstep(5.,14.,stain+grit*5.);
 base=mix(base,base*vec3(.52,.39,.33),dust*dirt*(.32+.52*grit));
 float rub=mfu_scratch(shoulder,10.,.52,1.6);
 rub=max(rub,mfu_scratch(shoulder+vec2(2.,-5.),7.,.43,.9));
 float cut=mfu_scratch(flank,13.,.34,1.55);
 cut=max(cut,mfu_scratch(flank-vec2(4.,5.),7.,.42,.8));
 cut=max(cut,.84*mfu_scratch(cheek-vec2(11.,1.),5.5,.47,.68));
 vec3 wine=vec3(.42,.075,.105)*paint_tint.rgb;
 base=mix(base,wine,max(.72*dust*rub,.92*scrape*cut));
 vec2 drop=flank-vec2(-3.,4.);
 float spots=min(length(drop*vec2(1.,.52))-2.3,length(flank-vec2(6.,10.))-1.65);
 spots=min(spots,length((q-vec2(9.,10.))*vec2(.85,1.3))-3.6+grit*1.6);
 spots=min(spots,length(q-vec2(15.,5.))-1.55);
 return mix(base,wine*.79,blood*(1.-smoothstep(-.55,.8,spots)));
}

// Tonos del idle en sRGB. Conservar las transiciones del contorno y las sombras.
vec3 mfu_palette(vec3 rgb, float pose) {
 vec3 c=rgb*255.;
 if (c.r>205.) {
  float light=1.-smoothstep(6.,15.,distance(c,vec3(254.,232.,204.)));
  light=max(light,1.-smoothstep(4.,13.,distance(c,vec3(250.,235.,212.))));
  float shade=1.-smoothstep(6.,15.,distance(c,vec3(233.,181.,154.)));
  shade=max(shade,1.-smoothstep(4.,12.,distance(c,vec3(226.,183.,160.))));
  c=mix(c,vec3(254.,232.,204.),light);
  c=mix(c,vec3(233.,181.,154.),shade);
 } else if (c.b>c.g && c.r>c.b) {
  bool dark=pose==2. || pose==9.;
  vec3 cloth=dark ? vec3(119.,83.,93.) : vec3(140.,102.,112.);
  vec3 fold=dark ? vec3(98.,67.,78.) : vec3(121.,84.,91.);
  float base=1.-smoothstep(7.,17.,distance(c,cloth));
  float shadow=1.-smoothstep(6.,15.,distance(c,fold));
  c=mix(c,vec3(145.,107.,112.),base);
  c=mix(c,vec3(121.,84.,91.),shadow);
 }
 return c/255.;
}

// Tonos base de MFU-Idle.webp antes de aplicar la iluminación del escenario.
vec3 soul_idle_palette(vec3 rgb) {
 vec3 c=rgb*255.;
 float skin=1.-smoothstep(5.,20.,distance(c,vec3(254.,232.,204.)));
 float shade=1.-smoothstep(6.,19.,distance(c,vec3(233.,181.,154.)));
 float cloth=1.-smoothstep(7.,20.,distance(c,vec3(140.,102.,112.)));
 float fold=1.-smoothstep(6.,18.,distance(c,vec3(113.,76.,84.)));
 c=mix(c,vec3(250.,235.,212.),skin);
 c=mix(c,vec3(226.,183.,160.),shade);
 c=mix(c,vec3(147.,107.,114.),cloth);
 return mix(c,vec3(116.,81.,88.),fold)/255.;
}

// El rostro y los tonos de perfil se mantienen durante toda la pausa sentada.
vec4 mfu_rest(vec4 pixel, vec2 p, vec4 head) {
 vec2 axis=vec2(cos(head.w),sin(head.w));
 vec2 face=vec2(dot(p-head.xy,axis),dot(p-head.xy,vec2(-axis.y,axis.x))+23.);
 if (abs(face.x)<43. && face.y<40.) {
  vec4 idle=texture(mfu_idle,(vec2(197.,55.)+face)/vec2(textureSize(mfu_idle,0)));
  if (face.y<31. || face.x>10.) return vec4(mfu_palette(idle.rgb,1.),idle.a);
 }
 if (pixel.a<.01) return pixel;
 vec3 skin=vec3(254.,232.,204.)/255.;
 vec3 shade=vec3(233.,181.,154.)/255.;
 vec3 ink=vec3(119.,66.,51.)/255.;
 vec3 c=pixel.rgb;
 float cloth=smoothstep(.002,.026,c.b-c.g);
 vec3 fabric=mix(vec3(121.,84.,91.),vec3(145.,107.,112.),smoothstep(.36,.43,c.r))/255.;
 vec3 tone=mix(shade,skin,smoothstep(.70,.79,c.g));
 vec3 result=mix(ink,mix(tone,fabric,cloth),smoothstep(.27,cloth>.4 ? .38 : .68,c.r));
 return vec4(result,pixel.a);
}

// El relieve se mide en un cuadrado de 540 unidades, independiente del zoom.
float camp_break(float x,float damage) {
 float y=0.;
 if ((damage==2. || damage==4.) && x<238.) y=x<199. ? 167.-.31*x : max(56.,71.-1.2*(x-199.));
 if (damage>=3. && x>310.) y=min(131.+.39*(x-330.),2.9*(x-310.));
 float chip=abs(mod(x,37.)-18.5)*.62+abs(mod(x,61.)-30.5)*.34-11.;
 if (x>=199. && x<238.) chip=0.;
 return y>0. ? y+chip : 0.;
}

vec3 camp_growth(vec3 base,vec2 p,float age,float seed) {
 float patch=texture(air_noise,p*.004+seed).r;
 float grain=texture(air_noise,p*.019).r;
 float border=max(abs(p.x-265.)-95.,p.y-399.);
 float moss=smoothstep(.68-.09*age,.76-.09*age,.72*patch+.28*grain)*smoothstep(0.,60.,border);
 float side=step(270.,p.x);
 float y=p.y+seed*145.+side*49.;
 float x=mix(121.,411.,side)+32.*sin(y*.016)+9.*sin(y*.065)+2.*sin(y*.17);
 float dx=p.x-x;
 float vine=abs(dx)-1.9-.6*sin(y*.05);
 vec2 leaf=vec2(abs(dx)-5.,mod(y+step(0.,dx)*13.,27.)-13.5);
 float edge=min(vine,abs(leaf.x)*.84+abs(leaf.y-.72*leaf.x)*.58-3.8);
 float trail=1.-smoothstep(252.+age*72.,277.+age*72.,p.y);
 trail*=step(side,age-1.+mod(floor(seed*100.),2.));
 float light=dot(base,vec3(.3,.55,.15));
 vec3 green=mix(vec3(.16,.19,.125),vec3(.47,.48,.29),smoothstep(.34,.7,grain))*(.48+light);
 base=mix(base,green,moss*.84);
 base*=1.-.44*trail*(1.-smoothstep(0.,2.8,edge));
 return mix(base,green*(.82+.45*step(dx,0.)),trail*(1.-smoothstep(-.8,.7,edge)));
}

// Cicatriz afilada en el espacio de la piel. Se mueve con la malla.
float scar_cut(vec2 p, vec2 a, vec2 b, float width) {
 vec2 v=b-a;
 float t=clamp(dot(p-a,v)/dot(v,v),0.,1.);
 float r=width*(1.-abs(2.*t-1.));
 return 1.-smoothstep(r,r+1.25,length(p-a-t*v));
}

vec3 elder_coat(vec3 tex, vec2 p, bool profile, bool far_leg) {
 float l=dot(tex,vec3(.30,.59,.11));
 // Reservar las transiciones para los bordes entre rellenos del atlas.
 float level=l*255.;
 vec3 fur=mix(vec3(.065,.065,.082),vec3(.18,.19,.23),smoothstep(12.,18.,level));
 fur=mix(fur,vec3(.50,.525,.57),smoothstep(31.,37.,level));
 // En el perfil, las patas lejanas llevan un gris propio bajo la gola y el vientre.
 float edge=far_leg ? 60. : 39.;
 fur=mix(fur,vec3(.68,.695,.715),smoothstep(edge,edge+4.,level));
 fur=mix(fur,vec3(.83,.825,.80),smoothstep(77.,88.,level));
 // Mantener la trufa, las encías, los colmillos y la tinta de contorno.
 vec2 eye=vec2(1406.,502.);
 vec2 flank=vec2(725.,355.);
 float scale=1.;
 if (!profile) {
  eye=p.x<1020.?vec2(939.,357.):(p.x<1710.?vec2(1575.,343.):vec2(1950.,342.));
  scale=.73;
  flank=p.x<1020.?vec2(436.,254.):vec2(1330.,255.);
 }
 vec2 q=(p-eye)/scale;
 vec2 f=(p-flank)/scale;
 float wound=max(scar_cut(q,vec2(-7.,-82.),vec2(-15.,34.),7.8),
                  scar_cut(q,vec2(-12.,8.),vec2(-47.,72.),6.));
 wound=max(wound,scar_cut(q,vec2(-40.,-54.),vec2(-15.,-16.),3.8));
 if (profile || p.x<1710.) {
  wound=max(wound,scar_cut(f,vec2(-76.,74.),vec2(38.,-64.),10.));
  wound=max(wound,scar_cut(f,vec2(-30.,89.),vec2(74.,-58.),8.));
  wound=max(wound,scar_cut(f,vec2(28.,78.),vec2(94.,-35.),6.));
 }
 vec3 scar=mix(vec3(.23,.105,.13),vec3(.59,.325,.30),smoothstep(.12,.22,l));
 fur=mix(fur,scar,wound*smoothstep(.04,.09,l));
 float warm=smoothstep(.012,.065,tex.r-tex.b);
 vec3 gold=mix(vec3(.937,.725,.31),vec3(1.,.922,.667),smoothstep(.58,.93,tex.r))*clamp(tex.r*2.6,0.,1.);
 return mix(fur,mix(tex,gold,1.-smoothstep(15.,26.,length(q))),warm);
}

// Cada familia conserva su foco. La luz recorre la silueta desde él y
// los filamentos se separan de la masa antes de apagarse.
vec4 spell_cel(vec4 src, vec2 uv, vec4 dye, vec2 pass_id) {
 float tick=mod(pass_id.y,128.);
 float clip=floor(pass_id.y/128.);
 bool emerald=pass_id.x==59. && clip>=4.;
 if (emerald) clip-=4.;
 bool royal=pass_id.x==60.;
 vec3 flash=vec3(1.);
 vec3 black_ink=vec3(.009,.006,.023);
 if (pass_id.x==61.) {
  // Las reliquias mantienen la tinta del metal y el color de cada gema.
  float l=dot(src.rgb,vec3(.30,.59,.11));
  float plane=.02+.21*smoothstep(.13,.16,l)+.32*smoothstep(.32,.36,l)+.41*smoothstep(.56,.61,l);
  vec3 pigment=vec3(plane)+(src.rgb-vec3(l))*1.36;
  float shine=smoothstep(.42,.85,l)*(1.-smoothstep(.0,.049,abs(uv.y+.23*uv.x-1.25*tick/127.)));
  return vec4(mix(mix(black_ink,pigment,.92),flash,shine*.88),src.a)*dye;
 }
 if (pass_id.x==62.) return vec4(mix(vec3(1.,.028,.002),vec3(1.,.96,.14),src.g),src.a)*dye;
 vec2 cell=floor(uv*4.);
 vec2 p=uv*4.-cell;
 float t=tick/(royal ? 128. : 127.);
 bool fire=royal && (clip==0. || clip==2. || clip==3.);
 if (royal && clip==3.) t=min(tick/112.,1.);
 bool ice=!royal && clip==1.;
 bool stream=royal ? clip==0. : (clip==0. || clip==3.);
 bool vortex=royal && (clip==1. || clip==4.);
 bool steel=royal && clip==5.;
 vec2 root=stream ? vec2(.916,.78) : vec2(.5,.905);
 if (ice) root.y=.776;
 if (stream && !royal && clip==3.) root.y=.636;
 if (royal && clip==0.) root.y=.884;
 if (vortex) root=vec2(.5);
 if (royal && clip==3.) root.y=.81;
 vec2 q=p-root;
 float travel=stream ? -q.x : -q.y;
 float across=stream ? q.y : q.x;
 if (vortex) {
  travel=length(q);
  across=dot(q,vec2(cos(t*6.283),sin(t*6.283)));
 }
 float flow=travel*13.-t*18.85;
 float fold=sin(flow+across*6.)*.064+sin(flow*2.+across*13.)*.023;
 float filament=abs(across+fold*(.4+travel)-.09*travel);
 if (ice || steel) filament=abs(abs(across)-travel*.21);
 float line=1.-smoothstep(.004,.023+fwidth(filament)*.55,filament);
 float pulse=smoothstep(-.4,.94,cos(flow+across*4.));
 float value=max(src.r,max(src.g,src.b));
 if (royal) value=mix(value,dot(src.rgb,vec3(.3,.55,.15)),.32);
 float edge=clamp(fwidth(src.a)*.94,0.,1.);
 // El contraluz frío perfila el volumen. En las llamas el amarillo
 // ocupa el centro y la cresta del frente conserva el rojo del ataque.
 float energy=value*(.94+.23*pulse)+line*(.13+.24*pulse);
 vec3 hue=royal ? vec3(1.,.006,.095) : dye.rgb;
 vec3 shade=black_ink+hue*.055;
 vec3 middle=hue*hue*.49;
 vec3 core=mix(hue,flash,.68);
 if (fire) {
  energy+=.14*(1.-smoothstep(.15,.83,travel));
  middle=vec3(.78,.025,.003);
  hue=vec3(1.,.29,.005);
  core=vec3(1.,.89,.025);
 } else if (vortex || steel) {
  middle=vec3(.235,.001,.04);
  core=vec3(1.,.19,.25);
 } else if (emerald) {
  shade=vec3(.005,.056,.042);
  middle=vec3(.014,.47,.29);
  core=vec3(.56,1.,.83);
  flash=vec3(.87,1.,.94);
 } else if (hue.b>hue.r) {
  middle=mix(middle,vec3(.074,.05,.79),.55);
  core=mix(hue,vec3(.84,.98,1.),.78);
 }
 float w=clamp(fwidth(energy)*.2,.009,.038);
 vec3 ink=mix(shade,middle,smoothstep(.235-w,.235+w,energy));
 ink=mix(ink,hue,smoothstep(.42-w,.42+w,energy));
 ink=mix(ink,core,smoothstep(.62-w,.62+w,energy));
 ink=mix(ink,flash,smoothstep(.82,.92,energy)*.97);
 float rim=smoothstep(.09,.31,src.a)*(1.-smoothstep(.39,.75,src.a));
 ink=mix(ink,shade,edge*.65);
 ink=mix(ink,core,rim*(fire ? .19 : .61)*smoothstep(.18,.53,value));
 float coverage=mix(src.a,smoothstep(.105,.47,src.a),.74);
 // Chispas lanceoladas con salida escalonada y deriva lateral.
 vec2 lane=vec2(across,travel)*vec2(11.,4.);
 float seed=fract(floor(lane.x)*.618+clip*.31);
 lane.y-=t*(royal ? 2. : 3.)+seed*4.;
 vec2 spark=fract(lane)-.5;
 spark.x+=spark.y*(seed-.5)*.8;
 float fleck=1.-smoothstep(.46,1.,abs(spark.x)*9.+abs(spark.y)*3.9);
 fleck*=smoothstep(.08,.27,travel)*(1.-smoothstep(.49,.84,travel));
 fleck*=1.-smoothstep(.21,.45,abs(across));
 fleck*=smoothstep(.24,.83,seed)*(.45+.55*pulse);
 // Trazos largos en el avance y destello corto al abrir la cresta.
 float sweep=1.-smoothstep(.025,.15,abs(t-.37));
 float slash=abs(across+.064*travel+fold*.29);
 float streak=(1.-smoothstep(.002,.012+fwidth(slash),slash))*(1.-smoothstep(.04,.77,travel));
 if (stream) fleck+=streak*(.32+.51*sweep)*smoothstep(-.02,.04,travel);
 float halo=exp(-length(q*vec2(1.,1.4))*10.)*.46;
 if (ice || stream || (royal && clip==3.)) {
  vec2 flare=abs(q);
  float ray=max(.0,1.-flare.x*3.6-flare.y*81.)+max(.0,1.-flare.y*8.-flare.x*96.);
  fleck+=ray*sweep;
  ink=mix(ink,flash,clamp(ray*sweep,0.,1.));
 }
 // El filo avanza por un arco afinado en ambos extremos. La segunda
 // pasada se queda atrás y desaparece antes de cerrar el círculo.
 float cut=0.;
 if (vortex) {
  vec2 dir=vec2(cos(6.283*t),sin(6.283*t));
  float along=dot(q,dir);
  float taper=smoothstep(-.23,.29,along);
  float band=abs(length(q*vec2(1.,1.12))-(.27+.11*t+.13*along));
  if (clip==1.) taper=smoothstep(-.09,.29,q.x)*(1.-smoothstep(.34,.48,abs(q.y)));
  float aa=max(fwidth(band),.002);
  cut=taper*(1.-smoothstep(.004*taper,.019*taper+aa,band));
  halo=taper*.82*exp(-band*35.);
  fleck+=.56*taper*(1.-smoothstep(.0,.005+aa,abs(band-.047)));
 } else if (stream) {
  float arc=abs(across+.18*travel*(1.-travel)+.035*sin(flow)*travel);
  float taper=smoothstep(-.01,.07,travel)*(1.-smoothstep(.09,.86,travel));
  cut=taper*(1.-smoothstep(.003,.019*taper+fwidth(arc),arc));
  halo+=taper*exp(-arc*16.)*.72;
 } else if (!fire && !steel) {
  // Descarga quebrada en la envoltura de energía. La raíz queda fija.
  float kink=abs(fract(travel*5.7+t*2.)-.5)-.25;
  float bolt=abs(across+fold*(ice ? .35 : 1.)+travel*(.27*kink+.12*sin(flow*2.)));
  float reach=smoothstep(.0,.1,travel)*(1.-smoothstep(.38,ice ? .71 : .93,travel));
  if (ice) reach*=smoothstep(.04,.31,t)*(1.-smoothstep(.58,.93,t));
  cut=reach*(1.-smoothstep(.002,.011+fwidth(bolt)*.44,bolt));
  halo+=reach*exp(-bolt*21.)*.67;
 }
 if (steel) halo=0.;
 float accent=clamp(cut*(.78+sweep),0.,1.);
 if (fire) accent*=.48;
 ink=mix(ink,flash,accent);
 fleck+=accent;
 halo+=rim*.48;
 if (!royal) halo*=1.-smoothstep(.66,1.,t);
 float border=min(min(p.x,p.y),min(1.-p.x,1.-p.y));
 float veil=smoothstep(.003,.046,border);
 float glow=min(1.,halo+fleck)*veil*(1.-coverage);
 vec3 lit=mix(hue,flash,smoothstep(.13,.85,fleck));
 return vec4((ink*coverage+lit*glow)/max(.001,coverage+glow),min(1.,coverage+glow)*dye.a);
}

// Cuatro subpíxeles con su propio nivel de mipmap. Conservar la cobertura
// original en bordes transparentes para no mezclar tinta con el fondo.
vec4 actor_detail(vec4 base, vec2 span, vec4 p, vec4 q, vec4 r, vec4 s) {
 float strength=smoothstep(1.,2.,max(span.x,span.y));
 if (strength<=0. || base.a<.01) return base;
 float coverage=p.a+q.a+r.a+s.a;
 vec3 weighted=(p.rgb*p.a+q.rgb*q.a+r.rgb*r.a+s.rgb*s.a)/max(coverage,.0001);
 vec4 fine=vec4(weighted,coverage*.25);
 vec3 detail=fine.rgb-base.rgb;
 float contrast=max(max(abs(detail.r),abs(detail.g)),abs(detail.b));
 float gain=.65*(1.-smoothstep(.03,.16,contrast));
 vec3 ink=fine.rgb+clamp(detail*gain,vec3(-.035),vec3(.035));
 float opaque=smoothstep(.85,1.,min(base.a,fine.a));
 vec3 color=mix(weighted,clamp(ink,0.,1.),opaque);
 return vec4(mix(base.rgb,color,strength*smoothstep(.05,.7,fine.a)),base.a);
}

// La luz se agrupa antes del tinte horario. La tinta cae en la cara oscura del corte.
vec3 painted_planes(vec3 pigment, float value, float contour, float strength) {
 float middle=smoothstep(.235,.285,value);
 float light=smoothstep(.52,.59,value);
 float plane=.124+.211*middle+.302*light+.19*smoothstep(.72,.93,value);
 vec3 dye=pigment-vec3(value);
 vec3 shade=mix(vec3(.016,.022,.069),vec3(.055,.016,-.025),light);
 vec3 paint=vec3(mix(value,plane,.62))+dye*1.08+shade*(1.-middle+light);
 paint=mix(paint,vec3(.057,.061,.105),contour*.8);
 return mix(pigment,max(paint,vec3(.0)),strength);
}

#include "res://scripts/cherry_blossoms.gdshaderinc"
#include "res://scripts/distant_grove.gdshaderinc"

// Dos recortes de pétalos a escala de la copa. Cruzar las orientaciones
// evita repetir una hilera de flores a lo largo de la copa.
float cherry_relief(vec2 p) {
 vec2 a=mat2(vec2(.96,.28),vec2(-.28,.96))*p*.76;
 vec2 b=mat2(vec2(.79,-.49),vec2(.49,.79))*p*.76;
 vec2 uv_a=vec2(405.,765.)+abs(mod(a,vec2(212.,58.))-vec2(106.,29.));
 vec2 uv_b=vec2(169.,826.)+abs(mod(b,vec2(182.,62.))-vec2(91.,31.));
 float buds=textureLod(valley_cherry,uv_a/1254.,0.).g;
 float leaves=textureLod(valley_cherry,uv_b/1254.,0.).g;
 float group=smoothstep(.39,.61,texture(air_noise,p*.009).r);
 float relief=mix(buds,leaves,group);
 float under=mix(textureLod(valley_cherry,(uv_a-vec2(1.,2.))/1254.,0.).g,
     textureLod(valley_cherry,(uv_b-vec2(2.,1.))/1254.,0.).g,group);
 float tips=smoothstep(.84,.94,relief);
 float shade=smoothstep(.06,.22,under-relief);
 return .78+.18*smoothstep(.54,.79,relief)+.27*tips-.28*shade;
}

// Máscara elíptica de los efectos de agua y bruma.
float blossom(vec2 p, vec2 center, vec2 span) {
 vec2 q=(p-center)/span;
 return 1.-smoothstep(.06,1.,dot(q,q));
}

// Contorno de VallePuente en píxeles del original, incluida la boca elíptica.
float bronze_mask(vec2 p) {
 float dx=abs(p.x-1307.);
 float dome=length(vec2(dx/39.,(p.y-363.)/45.));
 float side=dx-39.-.055*(p.y-363.);
 float top=p.y<363. ? (dome-1.)*39. : side;
 float lip=length(vec2(dx/42.3,(p.y-419.)/8.7));
 return 1.-smoothstep(-.65,.55,p.y<419. ? top : (lip-1.)*12.);
}

// La corriente entra entre los apoyos y se abre hacia la orilla derecha.
float river_mask(vec2 p) {
 float far_edge=622.+24.*smoothstep(652.,996.,p.x)+16.*smoothstep(1020.,1235.,p.x);
 float shore=694.-9.*smoothstep(1020.,1240.,p.x);
 float water=smoothstep(far_edge,far_edge+5.,p.y)*(1.-smoothstep(shore-7.,shore,p.y));
 water*=smoothstep(627.,650.,p.x)*(1.-smoothstep(1250.,1300.,p.x));
 water*=smoothstep(0.,6.,p.x-593.-1.98*(p.y-602.));
 water*=smoothstep(.96,1.08,length((p-vec2(1023.,641.))/vec2(41.,15.)));
 water*=smoothstep(.95,1.08,length((p-vec2(1134.,649.))/vec2(43.,16.)));
 return water;
}

// Desde el cedro hasta la ribera, en coordenadas de ValleContinuo.
// Los ejes de las pilas están en 1440, 1830 y 2260. La cornisa es común.
vec4 meadow_arcade(vec2 p,vec3 art) {
 bool east=p.x>=1830.;
 float run=p.x-1440.;
 float bay=east ? (p.x-1830.)/430. : run/390.;
 float crest=208.-.151*run;
 float height=p.y-crest;
 float grit=texture(air_noise,p*.0028).r-.5;
 float coverage=smoothstep(-2.,1.,height+grit*10.);
 // Proyectar los sillares entre ejes completos, incluida la cara en sombra.
 float u=656.+320.*bay;
 float v=655.+(p.y-655.)*336./(655.-crest);
 float dx=(u-876.)/(u<876. ? 132. : 64.);
 float dy=max(0.,512.-v)/113.;
 float inner=(length(vec2(dx,dy))-1.)*100.;
 coverage*=smoothstep(-1.,1.,inner);
 if (height<36.+grit*18.) {
  u=945.+run*.26;
  v=291.-.157*(u-945.)+height*.79;
 }
 // La cara de la pila continúa hasta el estribo sin repetir hiladas.
 float shadow=0.;
 if (east && p.x>2260.) {
  float side=p.x-2260.;
  u=976.+side*.74;
  shadow=smoothstep(44.,48.,side)*(1.-smoothstep(80.,152.,side));
  // Prolongar la bóveda detrás del tronco de VallePuente hasta la copa.
  coverage*=1.-smoothstep(220.,250.,side);
 } else if (east && bay<.24) {
  // Conservar la otra mitad del pilar hasta la sombra del arco.
  float across=p.x-1830.;
  if (across<82.+grit*6. && height>36.+grit*18.) {
   u=976.+across*.9;
   v-=.15*across;
  }
 }
 // Los bordes opacos siguen el cedro, las flores y la línea de arbustos.
 // El cielo claro junto a la corteza pertenece al fondo del arco.
 float cedar=1479.+max(0.,p.y-332.)*.13;
 float edge=p.x-cedar;
 float sky=smoothstep(.22,.44,min(art.g,art.b));
 coverage*=smoothstep(-17.,-13.,edge)*max(sky,smoothstep(12.,17.,edge));
 float petal=.78+.36*smoothstep(118.,220.,p.y+grit*24.);
 coverage*=1.-smoothstep(petal-.07,petal+.075,art.b)*smoothstep(8.,25.,edge+grit*18.);
 float ground=mix(644.,514.,smoothstep(1730.,2220.,p.x));
 coverage*=1.-smoothstep(ground-2.,ground+1.,p.y+grit*36.);
 return vec4(u,v,coverage,shadow);
}

// Los dos saltos pintados conservan su nacimiento bajo la piedra y su pie en la bruma.
vec3 aqueduct_water(vec3 art,vec2 p) {
 bool west=p.x<1000.;
 float drop=p.y-(west ? 409. : 386.);
 float axis=west ? 831.-.043*drop : 1197.-.009*drop;
 float x=p.x-axis;
 float mask=(1.-smoothstep(6.,west ? 13. : 11.,abs(x)))
            *smoothstep(0.,12.,drop)*(1.-smoothstep(542.,626.,p.y));
 if (mask>0.) {
  float flight=sqrt(max(drop,0.)+.1);
  float spray=texture(air_noise,vec2(x*.061,flight*.21-weather_time*.82)).r;
  float thread=texture(air_noise,vec2(x*.12,flight*.12-weather_time*.49)).r;
  art+=vec3(.69,.82,.92)*mask*((spray-.5)*.32+(thread-.5)*.24);
 }
 return art;
}

// Silueta a contraluz detrás del pasamanos y sus postes.
#include "res://scripts/bridge_travelers.gdshaderinc"


// Catmull-Rom en cruz. Agrupar las dos muestras centrales por eje y
// normalizar los cinco pesos para conservar la luz en superficies lisas.
vec4 woodland_sample(sampler2D sheet, vec2 at, vec2 dimensions) {
 vec2 p=at*dimensions-.5;
 vec2 f=fract(p);
 vec2 a=-.5*f*(1.-f)*(1.-f);
 vec2 b=-.5*f*f*(1.-f);
 vec2 mid=1.-a-b;
 vec2 center=floor(p)+.5;
 vec2 uv=(center+(.5*f+2.*f*f-1.5*f*f*f)/mid)/dimensions;
 vec2 lo=(center-1.)/dimensions;
 vec2 hi=(center+2.)/dimensions;
 vec4 sum=texture(sheet,uv)*mid.x*mid.y;
 sum+=mid.y*(a.x*texture(sheet,vec2(lo.x,uv.y))+b.x*texture(sheet,vec2(hi.x,uv.y)));
 sum+=mid.x*(a.y*texture(sheet,vec2(uv.x,lo.y))+b.y*texture(sheet,vec2(uv.x,hi.y)));
 return clamp(sum/(mid.x+mid.y-mid.x*mid.y),vec4(0.),vec4(1.));
}

vec2 mfu_idle_point(vec2 p,vec3 figure,bool dressed) {
 // El brazo cruza la cintura en el perfil. Mantener su eje al variar el talle.
 float trunk=smoothstep(96.,132.,p.y)*(1.-smoothstep(259.,375.,p.y));
 p.x=192.+(p.x-192.)/(1.+figure.x*trunk*.62);
 float waist_y=dressed ? 196. : 201.;
 float waist=smoothstep(waist_y-32.,waist_y,p.y)*(1.-smoothstep(waist_y,waist_y+47.,p.y));
 float belly=smoothstep(196.,217.,p.x);
 p.x=195.+(p.x-195.)/(1.+figure.z*waist*belly*1.22);
 // El volumen parte de la caja torácica y conserva la raíz del tirante.
 float center=dressed ? 151. : 149.;
 float volume=figure.y;
 float cup=smoothstep(-45.,-1.,p.y-center)*(1.-smoothstep(22.,44.,p.y-center));
 float projection=smoothstep(202.,246.+volume*9.,p.x);
 float travel=volume<0. ? 18. : 12.;
 float height=smoothstep(-36.,-4.,p.y-center)*(1.-smoothstep(29.,53.,p.y-center));
 p.y-=volume*(p.y-center+8.)*.13*height*smoothstep(198.,219.,p.x);
 p.x-=travel*volume*cup*projection;
 return p;
}

vec2 mfu_shape_offset(vec2 q,vec3 figure,vec2 pose) {
 float side=pose.x==0. ? 0. : 1.;
 if (pose.x==9.) side=1.-2.*smoothstep(2.,8.,pose.y);
 // Trasladar el patrón de reposo al eje del torso de cada fotograma.
 if (abs(side)==1.) {
  vec2 local=q*vec2(side,1.)+vec2(218.,146.);
  vec2 delta=local-mfu_idle_point(local,figure,false);
  float mask=1.-smoothstep(54.,92.,abs(local.x-192.));
  return delta*vec2(side,1.)*mask;
 }
 if (side==0.) {
  float trunk=smoothstep(-54.,4.,q.y)*(1.-smoothstep(121.,212.,q.y));
  float x=q.x/(1.+figure.x*.65*trunk);
  float waist=smoothstep(26.,44.,q.y)*(1.-smoothstep(44.,81.,q.y));
  float core=1.-smoothstep(34.,53.,abs(x));
  x/=1.+figure.z*waist*core;
  float cup=smoothstep(-43.,-15.,q.y)*(1.-smoothstep(16.,40.,q.y));
  float extent=1.-smoothstep(40.,61.,abs(x));
  float volume=figure.y*cup*extent;
  float y=q.y-(q.y+12.)*volume*(figure.y<0. ? .24 : .18);
  x-=x*figure.y*(figure.y<0. ? .155 : .10)*(1.-smoothstep(40.,89.,abs(x)))*smoothstep(-51.,-13.,q.y)*(1.-smoothstep(12.,44.,q.y));
  return q-vec2(x,y);
 }
 float front=1.-abs(side);
 float width=q.x+side*25.;
 float build=(1.-smoothstep(55.,126.,abs(width)))*smoothstep(-32.,35.,q.y)*(1.-smoothstep(130.,222.,q.y));
 float waist=figure.z*(1.-smoothstep(8.,56.,abs(q.y-48.)));
 float breadth=figure.x+waist;
 vec2 shift=vec2(width*build*breadth/(1.+breadth),0.);
 float bust=1.-smoothstep(.44,1.,length(q/vec2(80.,51.)));
 float profile=smoothstep(-26.,12.,q.x*side);
 float span=mix(profile,1.-smoothstep(28.,53.,abs(q.x)),front);
 shift+=vec2(side*17.+q.x*(.15+.09*front),q.y*.27)*figure.y*bust*span;
 return shift;
}

float mfu_zone(vec2 point,vec2 radius) {
 return 1.-smoothstep(.15,1.,length(point/radius));
}

// Coordenadas locales de la cabeza, independientes del zoom y de la dirección.
vec2 mfu_sculpt(vec2 p,bool front,vec4 shape,vec4 style,out float brow) {
 vec2 d=vec2(0.);
 float mirror=front ? sign(p.x) : 1.;
 if (front) p.x=abs(p.x);
 // La oreja humana forma parte de la piel. Mantener fija la unión con la cara.
 if (style.w!=0.) {
  vec2 ear=p-(front ? vec2(42.,-9.) : vec2(-4.,-8.));
  vec2 radius=front ? vec2(15.,26.) : vec2(13.,16.);
  float mask=1.-smoothstep(.48,1.,length(ear/radius));
  d+=style.w*mask*(ear+vec2(front ? 5. : -3.,0.))*vec2(.21,.23);
 }
 vec2 eye=p-(front ? vec2(20.,-19.) : vec2(19.,-12.));
 float scale=front ? 1. : .45;
 eye/=scale;
 vec2 arch=eye+vec2(0.,13.);
 brow=mfu_zone(arch,vec2(21.,7.));
 d.y+=brow*scale*(style.y==1. ? -1.6 : (style.y==2. ? .21*arch.x : (style.y==3. ? .34*arch.y : 0.)));
 vec2 size=vec2(.13,.18)*shape.z;
 size.y+=style.x==1. ? -.18 : (style.x==2. ? .22 : 0.);
 d+=scale*mfu_zone(eye,vec2(24.,13.))*(eye*size+vec2(0.,style.x==1. ? -.11*eye.x : 0.));
 vec2 nose=p-(front ? vec2(0.,1.) : vec2(29.,-5.));
 d+=shape.y*mfu_zone(nose,vec2(15.,14.)*scale)*(front ? vec2(.23*nose.x,2.4) : vec2(1.65,0.));
 vec2 lip=p-(front ? vec2(0.,16.) : vec2(25.,3.));
 d.x+=style.z*mfu_zone(lip,vec2(19.,9.)*scale)*(front ? lip.x*.23 : -1.1);
 d.x+=shape.w*mfu_zone(p-(front ? vec2(37.,-2.) : vec2(24.,-2.)),front ? vec2(21.,20.) : vec2(10.,7.))*(front ? 3.6 : .85);
 d.x+=shape.x*mfu_zone(p-(front ? vec2(24.,18.) : vec2(21.,11.)),front ? vec2(22.,20.) : vec2(11.,8.))*(front ? 4. : 1.8);
 return d*vec2(mirror,1.);
}

vec2 mfu_build(vec2 p,bool front,vec4 build) {
 float x=front ? abs(p.x-160.) : p.x;
 float hip=front ? x-58. : x-169.;
 float arm=front ? x-90. : x-188.;
 float thigh=front ? x-34. : x-192.;
 float dx=build.x*(front ? 5. : -4.)*mfu_zone(vec2(hip,p.y-(front ? 394. : 244.)),front ? vec2(42.,82.) : vec2(28.,38.));
 dx+=build.y*.28*arm*mfu_zone(vec2(arm,p.y-(front ? 269. : 179.)),front ? vec2(34.,115.) : vec2(21.,62.));
 dx+=build.z*.21*thigh*mfu_zone(vec2(thigh,p.y-(front ? 473. : 285.)),front ? vec2(63.,126.) : vec2(49.,61.));
 return vec2(front ? sign(p.x-160.)*dx : dx,0.);
}

// Sombras de volumen en coordenadas del dibujo, después de ajustar las proporciones.
float muscle_plane(float distance_to_edge,float width,float along,float extent) {
 float edge=smoothstep(-1.6,1.2,distance_to_edge)*(1.-smoothstep(0.,width,distance_to_edge));
 return edge*(1.-smoothstep(.25,1.,abs(along)/extent));
}

float mfu_definition(vec2 p,bool front,bool stationary) {
 float x=front ? abs(p.x-160.) : p.x;
 float y=p.y;
 float shade=0.;
 if (front) {
  if (y>284. && y<394. && x<54.) {
   float t=y-335.;
   float ridge=22.+.004*t*t;
   shade=muscle_plane(x-ridge,12.,t,46.);
   shade+=.48*muscle_plane(x-.3,4.,t+11.,30.);
   float arch=.018*(x-9.)*(x-9.);
   shade+=.78*muscle_plane(y-316.+arch,8.,x-12.,13.);
   shade+=.66*muscle_plane(y-339.+arch,7.,x-12.,13.);
   shade+=.86*muscle_plane(y-387.+.81*x,9.,x-31.,21.);
  }
  shade+=muscle_plane(y-233.+.8*(x-72.),11.,x-73.,14.);
  shade+=.86*muscle_plane(74.+.13*(y-262.)-x,10.,y-264.,42.);
  shade+=.8*muscle_plane(x-60.+.003*(y-461.)*(y-461.),14.,y-460.,80.);
  shade+=.65*muscle_plane(39.-x+.12*(y-499.),10.,y-504.,53.);
  shade+=.68*muscle_plane(x-61.+.002*(y-674.)*(y-674.),11.,y-675.,66.);
 } else {
  shade=muscle_plane(216.-x+.09*(y-196.)+.015*(y-196.)*(y-196.),7.,y-195.,21.);
  if (stationary) {
   shade+=muscle_plane(y-141.+.55*(x-188.),8.,x-188.,14.);
   shade+=.82*muscle_plane(190.-x+.14*(y-155.)-.014*(y-161.)*(y-161.),7.,y-163.,20.);
   shade+=.86*muscle_plane(x-206.+.003*(y-278.)*(y-278.),10.,y-286.,46.);
   shade+=.75*muscle_plane(183.-x-.18*(y-388.),8.,y-387.,35.);
  }
 }
 return min(1.,shade);
}

// Pliegue dibujado en la celda del Oráculo. La arista se quiebra al
// abrirse la tela y los dos planos se estrechan hasta la misma punta.
vec3 oracle_fold(vec3 base, vec2 p, vec2 a, vec2 b, float width, float bend, vec3 cloth) {
 vec2 axis=b-a;
 float t=dot(p-a,axis)/dot(axis,axis);
 if (t<=0. || t>=1.) return base;
 float span=min(t/.32,(1.-t)/.68);
 float x=dot(p-a,normalize(vec2(-axis.y,axis.x)))-bend*span;
 float w=width*min(t/.22,(1.-t)/.54);
 float aa=1.15;
 float crease=width*(.36*span-.52*min(t/.58,(1.-t)/.42));
 float face=smoothstep(-aa,aa,x-crease);
 vec3 panel=cloth*mix(.25,.55,face);
 float ridge=smoothstep(.0,aa,x-crease-w*(.15+.62*span));
 panel=mix(panel,cloth*.94,ridge);
 panel=mix(panel,base*.42,smoothstep(w-2.,w,abs(x)));
 return mix(base,panel,1.-smoothstep(w-aa,w+aa,abs(x)));
}

void fragment() {
 float soft_ink = pass_flags.x;
 float mfu_hair = pass_flags.y;
 float camp_variant = pass_flags.z;
 float air_pass = pass_flags.w;
 float dialogue = layer_flags.x;
 float travel_piece = layer_flags.y;
 float hearth = layer_flags.z;
 float flask = layer_flags.w;
 float actor = actor_flags.x;
 float eva = actor_flags.y;
 float rival = actor_flags.z;
 vec2 size = round(1.0 / TEXTURE_PIXEL_SIZE);
 vec2 edge_uv=UV;
 if (actor>.5 && dialogue<.5 && rival<.5 && mfu_cell.x==-1. && floor_shadow<.5) {
  COLOR=paint_tint*actor_detail(texture(TEXTURE,UV),fwidth(UV)*size,
   texture(TEXTURE,UV+.25*(dFdx(UV)+dFdy(UV)),-1.),
   texture(TEXTURE,UV-.25*(dFdx(UV)+dFdy(UV)),-1.),
   texture(TEXTURE,UV+.25*(dFdx(UV)-dFdy(UV)),-1.),
   texture(TEXTURE,UV-.25*(dFdx(UV)-dFdy(UV)),-1.));
 }
 vec2 rain_coord=UV*size*(rival>.5 ? .54 : .28);
 // Eva frontal usa 24 celdas con la misma postura de apoyo.
 if (eva>.5 && size==vec2(2560.,2640.)) rain_coord=mod(UV*size,vec2(320.,880.))*.28;
 // Las tres vistas comparten la planta del pie. La cabeza inicia el giro.
 if (actor>.5 && size==vec2(1667.,943.) && UV.x<.8) {
  vec2 p=UV*size-vec2(1160.,0.);
  float phase=abs(soul_turn);
  float t=phase+.12*sin(3.141593*phase)*(.65-smoothstep(80.,660.,p.y));
  float side=soul_turn<0. ? -1. : 1.;
  bool rear=t>=.5;
  float f=clamp(2.*t-(rear ? 1. : 0.),0.,1.);
  int row=int(p.y);
  vec4 mid=texelFetch(soul_contours,ivec2(1,row),0);
  vec4 src=rear ? mid : texelFetch(soul_contours,ivec2(0,row),0);
  vec4 dst=rear ? texelFetch(soul_contours,ivec2(2,row),0) : mid;
  if (rear && side<0.) dst=-dst.wzyx;
  // La carga pasa de un pie al otro mientras la pelvis sigue a los hombros.
  float stride=sin(3.141593*phase);
  p.x-=stride*(8.*sin(phase*3.141593)-13.*smoothstep(480.,850.,p.y));
  vec4 bounds=mix(src,dst,f);
  bool left=p.x<(bounds.y+bounds.z)*.5;
  vec2 a=src.xw;
  vec2 b=dst.xw;
  if (p.y>535.) {
   a=left ? src.xy : src.zw;
   b=left ? dst.xy : dst.zw;
  }
  vec2 span=mix(a,b,f);
  float pos=(p.x-span.x)/max(1.,span.y-span.x);
  float u=(rear ? 1160. : 823.)+clamp(mix(a.x,a.y,pos),-150.,150.);
  float v=(rear ? 1502. : 1160.)+(rear ? side : 1.)*clamp(mix(b.x,b.y,pos),-150.,150.);
  // Seguir el brazo visible desde el hombro hasta la mano.
  float arm=smoothstep(163.,222.,p.y)*(1.-smoothstep(485.,548.,p.y));
  float elbow=smoothstep(247.,490.,p.y);
  float mid_arm=clamp(41.+57.*elbow,mid.x+5.,max(mid.x+5.,mid.w-5.));
  float joint0=rear ? mid_arm : 4.+12.*elbow;
  float joint1=rear ? 78.+44.*elbow : mid_arm;
  float joint=mix(joint0,joint1,f);
  float along=(p.x-joint)/max(1.,p.x<joint ? joint-span.x : span.y-joint);
  float x0=joint0+along*(p.x<joint ? joint0-a.x : a.y-joint0);
  float x1=joint1+along*(p.x<joint ? joint1-b.x : b.y-joint1);
  u=mix(u,(rear ? 1160. : 823.)+clamp(x0,-150.,150.),arm);
  v=mix(v,(rear ? 1502. : 1160.)+(rear ? side : 1.)*clamp(x1,-150.,150.),arm);
  float w=smoothstep(.35,.65,f);
  vec2 first=vec2(u,p.y)/size;
  vec2 second=vec2(v,p.y)/size;
  vec4 c0=texture(TEXTURE,first);
  vec4 c1=texture(TEXTURE,second);
  float alpha=mix(c0.a,c1.a,w);
  vec3 rgb=mix(c0.rgb*c0.a,c1.rgb*c1.a,w)/max(alpha,.0001);
  float coverage=mix(alpha,smoothstep(.38,.62,alpha),smoothstep(.0,.18,min(w,1.-w)));
  coverage*=smoothstep(-1.,0.,min(p.x-span.x,span.y-p.x));
  COLOR=paint_tint*vec4(soul_idle_palette(rgb),coverage);
  edge_uv=w<.5 ? first : second;
 } else if (actor>.5 && size==vec2(1667.,943.)) {
  vec4 pickup=texture(TEXTURE,UV);
  COLOR=paint_tint*vec4(soul_idle_palette(pickup.rgb),pickup.a);
 }
 if (mfu_cell.x==-5.) {
  float f=mfu_cell.y;
  float t=smoothstep(0.,15.,f);
  vec2 p=UV*vec2(192.,512.)-vec2(96.,23.);
  float dip=sin(3.141593*t);
  p.y-=5.*dip*(1.-smoothstep(220.,446.,p.y));
  float torso=smoothstep(63.,103.,p.y)*(1.-smoothstep(210.,287.,p.y));
  float waist=1.-smoothstep(0.,46.,abs(p.y-172.));
  p.x/=1.+torso*(mfu_world_shape.x+waist*mfu_world_shape.z);
  if (f<4. || (f<7. && p.y<78.)) {
   p.x+=t*17.;
   p.x/=1.+(1.-smoothstep(5.,46.,abs(p.y-117.)))*smoothstep(2.,40.,p.x)*(.22*mfu_world_shape.y-.45*t);
   vec4 idle=texture(mfu_idle,(p+vec2(192.,23.))/vec2(textureSize(mfu_idle,0)));
   COLOR=paint_tint*vec4(mfu_palette(idle.rgb,1.),idle.a);
  } else {
   float src=f<5. ? 0. : (f<7. ? 1. : (f<9. ? 2. : (f<11. ? 3. : 4.)));
   float leg=smoothstep(227.,323.,p.y);
   float radius=src==0. ? 32. : (src==1. ? 36. : (src==2. ? 49. : (src==3. ? 53. : 62.)));
   float spread=src==0. ? 20. : (src==1. ? 26. : (src==2. ? 40. : (src==3. ? 44. : 51.)));
   float target=mix(30.,64.,t);
   float center=(1.-t)*7.-5.*dip;
   p.x-=center;
   if (f<7.) {
    float profile=smoothstep(78.,103.,p.y)*(1.-smoothstep(122.,157.,p.y));
    p.x/=1.+profile*smoothstep(2.,33.,p.x)*(.32*(7.-f)/3.+.16*mfu_world_shape.y);
   }
   p.x*=mix(.92,mix(radius/target,spread/mix(21.,55.,t),leg),smoothstep(64.,104.,p.y));
   p.x+=mix(0.,src<2. ? -8. : (src<4. ? -4. : 0.),leg);
   vec2 local=vec2(160.,862.)+vec2(p.x,p.y-469.)*(829./469.);
   vec2 coord=(vec2(src*320.,0.)+clamp(local,vec2(.5),vec2(319.5,879.5)))/size;
   edge_uv=coord;
   vec4 turn=texture(TEXTURE,coord);
   COLOR=paint_tint*vec4(mfu_palette(turn.rgb,9.),turn.a);
  }
 }
 if (mfu_cell.x==-2.) {
  vec2 rear=UV*size;
  rear.x+=(rear.x-502.)*.19*smoothstep(816.,1310.,rear.y);
  rear.x+=17.*smoothstep(684.,1090.,rear.y);
  rear.y+=9.*(1.-smoothstep(190.,520.,rear.y));
  float trunk=smoothstep(265.,370.,rear.y)*(1.-smoothstep(558.,800.,rear.y));
  float waist=1.-smoothstep(0.,138.,abs(rear.y-488.));
  float core=1.-smoothstep(112.,169.,abs(rear.x-478.));
  rear.x-=trunk*core*(rear.x-478.)*(mfu_world_shape.x+waist*mfu_world_shape.z);
  // El eje de la nuca pasa por el cuello. Usar solo la mitad sin rostro.
  if (rear.y<246.) rear.x=478.-abs(rear.x-478.)+25.*(1.-smoothstep(148.,208.,rear.y));
  edge_uv=rear*TEXTURE_PIXEL_SIZE;
  vec4 back=texture(TEXTURE,edge_uv);
  COLOR=paint_tint*vec4(mfu_palette(back.rgb,9.),min(1.,back.a*1.013));
 }
 if (mfu_cell.x==-2. && mfu_damage>0. && COLOR.a>.5) {
  vec2 p=UV*size;
  COLOR.rgb=mfu_skin_marks(COLOR.rgb,(p-vec2(552.,315.))*.34,(p-vec2(467.,477.))*.27,(p-vec2(552.,745.))*.34,mfu_damage);
 }
 float garment_mask=0.;
 float definition=0.;
 float brow=0.;
 vec4 build=actor>.5 ? limbs_world : limbs_menu;
 if ((mfu_cell.x==-7. || (mfu_cell.x==-6. && paint_tint.a>=.999))) {
  ivec2 key=ivec2(mfu_region.z==0. ? 0 : int(mfu_region.w),textureSize(mfu_anchors,0).y*3/4+max(1,int(mfu_region.z)));
  vec4 torso=texelFetch(mfu_anchors,key,0);
  mat2 basis=mat2(vec2(torso.w,-torso.z),torso.zw);
  if (mfu_region.z==0.) {
   float a=mfu_region.w;
   basis=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
   torso.xy=vec2(197.,56.)+basis*vec2(21.,90.);
  }
  vec2 local=2.*(UV*size-mfu_region.xy);
  vec2 q=transpose(basis)*(local-torso.xy);
  vec2 shift=basis*mfu_shape_offset(q,mfu_world_shape,vec2(max(1.,mfu_region.z),mfu_region.w))*.5;
  if (mfu_region.z==1.) shift=.5*(local-mfu_idle_point(local,mfu_world_shape,false));
  vec4 skull=texelFetch(mfu_anchors,ivec2(key.x,max(1,int(mfu_region.z))*3),0);
  shift+=.5*basis*(mfu_sculpt(transpose(basis)*(local-skull.xy),false,face_world,features_world,brow)+mfu_build(q+vec2(218.,146.),false,build));
  definition=mfu_definition(transpose(basis)*(local-2.*shift-torso.xy)+vec2(218.,146.),false,mfu_region.z==1.);
  edge_uv=clamp(UV*size-shift,mfu_bounds.xy+.5,mfu_bounds.zw-.5)/size;
  COLOR=paint_tint*texture(TEXTURE,edge_uv);
 }
 if (mfu_cell.x>=0.) {
  bool portrait=mfu_cell.x==0. && mfu_cell.y>=24.;
  bool fitting=mfu_cell.x==1. && mfu_cell.y>=64.;
  ivec2 key=ivec2(int(mfu_cell.y)-(portrait ? 24 : (fitting ? 64 : 0)),3*int(mfu_cell.x));
  vec4 head=texelFetch(mfu_anchors,key,0);
  vec4 feet=texelFetch(mfu_anchors,key+ivec2(0,1),0);
  vec4 cell=texelFetch(mfu_anchors,key+ivec2(0,2),0);
  vec2 p=fitting ? vec2(130.,0.)+UV*vec2(150.,512.) : (portrait ? UV*cell.zw : UV*size-cell.xy);
  vec3 figure=actor>0.5 ? mfu_world_shape : mfu_preview_shape;
  bool customized=mfu_cell.x!=1. && any(notEqual(figure,vec3(0.)));
  bool marked=actor>.5 && mfu_damage>0.;
  vec2 marks=vec2(0.);
  vec2 cheek=vec2(0.);
  if (customized || marked || mfu_cell.x>1.) {
   vec4 torso=texelFetch(mfu_anchors,ivec2(key.x,textureSize(mfu_anchors,0).y*3/4+int(mfu_cell.x)),0);
   mat2 basis=mat2(vec2(torso.w,-torso.z),torso.zw);
   vec2 q=transpose(basis)*(p-torso.xy)/head.z;
   if (mfu_cell.x>1.) p-=basis*mfu_build(q+vec2(218.,146.),false,build);
   marks=q;
   cheek=transpose(basis)*(p-head.xy)/head.z;
   if (customized) {
    p-=basis*mfu_shape_offset(q,figure,mfu_cell)*head.z;
   }
  }
  if (fitting) {
   // Mantener cabeza, brazo y apoyos en su eje. La ropa usa la misma muestra.
   p.x-=(head.x-197.)*(1.-smoothstep(95.,230.,p.y));
   p=mfu_idle_point(p,figure,mfu_dressed);
  } else if (mfu_cell.x==1.) {
   p=mfu_idle_point(p,figure,false);
  }
  bool frontal=mfu_cell.x==0.;
  vec2 delta=p-head.xy;
  mat2 axes=mat2(vec2(cos(head.w),sin(head.w)),vec2(-sin(head.w),cos(head.w)));
  float unit=frontal ? 1. : max(.25,head.z);
  p-=axes*mfu_sculpt(transpose(axes)*delta/unit,frontal,actor>.5 ? face_world : face_menu,actor>.5 ? features_world : features_menu,brow)*unit;
  if (mfu_cell.x<=1.) p-=mfu_build(p,frontal,build);
  if (!frontal) definition=mfu_definition(mfu_cell.x==1. ? p : marks+vec2(218.,146.),false,mfu_cell.x==1.);
  vec2 sample_pos=p;
  vec2 coord=cell.xy+clamp(p,vec2(.5),cell.zw-.5);
  rain_coord=p*(cell.w>700. ? .26 : .46);
  edge_uv=fitting ? (p-vec2(130.,0.))/vec2(150.,512.) : coord/size;
  vec4 pixel=texture(TEXTURE,edge_uv);
  if (mfu_cell.x==11.) {
   // Integrar la cobertura de tinta sin arrastrar el color de los texeles transparentes.
   vec2 d=max(vec2(.38)*TEXTURE_PIXEL_SIZE,.27*fwidth(edge_uv));
   vec4 a=texture(TEXTURE,edge_uv+d);
   vec4 b=texture(TEXTURE,edge_uv-d);
   vec4 c=texture(TEXTURE,edge_uv+vec2(d.x,-d.y));
   vec4 e=texture(TEXTURE,edge_uv-vec2(d.x,-d.y));
   float sum=a.a+b.a+c.a+e.a;
   vec3 ink=(a.rgb*a.a+b.rgb*b.a+c.rgb*c.a+e.rgb*e.a)/max(sum,.001);
   // Conservar los trazos finos entre dedos y reforzar el borde sobre fondos claros.
   float outline=1.-smoothstep(.55,1.,sum*.25);
   vec3 stroke=min(min(a.rgb,b.rgb),min(c.rgb,e.rgb));
   float detail=smoothstep(.22,.62,ink.g-stroke.g)*smoothstep(3.8,4.,sum);
   pixel.rgb=mix(pixel.rgb,ink,.48+.52*outline);
   pixel.rgb=mix(pixel.rgb,stroke,.27*detail);
   pixel.rgb=mix(pixel.rgb,vec3(.105,.066,.085),.68*outline);
   pixel.a=mix(pixel.a,sum*.25,.8);
   // Unificar el borde exterior de la cadera sin difuminar la mano ni las costuras.
   if (p.x<160. && p.y>244. && p.y<291. && mfu_cell.y>=12.) {
    vec2 along=vec2(0.,2.25*TEXTURE_PIXEL_SIZE.y);
    vec4 up=texture(TEXTURE,edge_uv-along);
    vec4 down=texture(TEXTURE,edge_uv+along);
    float weight=.52*smoothstep(244.,255.,p.y)*(1.-smoothstep(278.,291.,p.y));
    float alpha=.5*(up.a+down.a);
    vec3 line=(up.rgb*up.a+down.rgb*down.a)/max(.001,2.*alpha);
    pixel.rgb=mix(pixel.rgb,line,weight*alpha);
    pixel.a=mix(pixel.a,alpha,weight);
   }
  } else if (actor>.5 && mfu_cell.x>0.) pixel=actor_detail(texture(TEXTURE,edge_uv),fwidth(edge_uv)*size,
   texture(TEXTURE,edge_uv+.25*(dFdx(edge_uv)+dFdy(edge_uv)),-1.),
   texture(TEXTURE,edge_uv-.25*(dFdx(edge_uv)+dFdy(edge_uv)),-1.),
   texture(TEXTURE,edge_uv+.25*(dFdx(edge_uv)-dFdy(edge_uv)),-1.),
   texture(TEXTURE,edge_uv-.25*(dFdx(edge_uv)-dFdy(edge_uv)),-1.));
  if (mfu_cell.x==0.) {
   // Conservar la respiración de la vista frontal y anclar las plantas al suelo.
   vec2 drift=(head.xy-vec2(160.,113.1))*(1.-smoothstep(185.,850.,p.y));
   definition=mfu_definition(p-drift,true,true);
   vec2 local=p-drift-vec2(160.,867.);
   if (portrait) {
    if (dialogue<.5) {
     // El cuello acompaña la inspiración sin modificar las facciones.
     float chest=smoothstep(128.,202.,p.y)*(1.-smoothstep(235.,380.,p.y));
     float lift=1.65*(1.-smoothstep(220.,420.,p.y))+3.85*chest;
     local.y+=lift*mfu_preview_breath;
     local.x-=local.x*.008*chest*mfu_preview_breath;
    }
    // El dibujo ocupa 2966 px de alto, con los pies en la fila 3284.
    vec2 art=local*(2966./839.)+vec2(1111.,3285.);
    edge_uv=art*TEXTURE_PIXEL_SIZE;
    pixel=texture(TEXTURE,clamp(edge_uv,vec2(0.),vec2(1.)));
   } else {
    vec2 front_px=local*(923./839.)+vec2(166.,936.);
    vec2 front_uv=clamp(front_px,vec2(.5),vec2(332.,942.))/vec2(textureSize(mfu_views,0));
    pixel=texture(mfu_views,front_uv);
    if (actor>.5) {
     vec2 a=(dFdx(front_uv)+dFdy(front_uv))*.25;
     vec2 b=(dFdx(front_uv)-dFdy(front_uv))*.25;
     pixel=.25*(texture(mfu_views,front_uv+a)+texture(mfu_views,front_uv-a)
               +texture(mfu_views,front_uv+b)+texture(mfu_views,front_uv-b));
    }
   }
  }
  if (mfu_dressed && actor<.5 && dialogue<.5 && mfu_cell.x<=1.) {
   bool front=mfu_cell.x==0.;
   vec2 neck=front ? vec2(160.,146.) : vec2(194.,92.);
   float hem=front ? 867. : 492.;
   vec2 local=(p-neck)*(mfu_tailoring.z-mfu_tailoring.y)/(hem-neck.y);
   vec2 q=mfu_tailoring.xy+local;
   vec4 suit=texture(mfu_garb,q/vec2(textureSize(mfu_garb,0)));
   if ((front && q.x>680.) || (!front && q.x<680.)) suit=vec4(0.);
   if (front) {
    // Dejar la nuca del cuello detrás de la piel y la costura delantera encima.
    float x=abs(local.x);
    float radius=x/mfu_rim.x;
    float lip=mfu_rim.y-mfu_rim.z*radius*radius;
    float width=32.5+max(0.,local.y+3.)*.25;
    float inside=(1.-smoothstep(width-1.,width+1.,x))*(1.-smoothstep(lip-1.,lip+1.,local.y));
    float join=smoothstep(-7.,4.,local.y);
    suit.a*=1.-inside*pixel.a;
    pixel.a*=mix(1.,inside,join);
   } else {
    // La mandíbula se prolonga por delante del cuello en la vista lateral.
    if (local.y>20.) pixel=vec4(0.);
    else if (local.y>0. && abs(local.x)>38.) pixel.a*=1.-smoothstep(7.,15.,local.y);
   }
   garment_mask=suit.a;
   if (suit.a>0.) pixel=vec4(mix(pixel.rgb,suit.rgb,suit.a),max(pixel.a,suit.a));
  }
  COLOR=paint_tint*pixel;
  bool stride=mfu_cell.x==2. || mfu_cell.x==3. || mfu_cell.x==10.;
  // En locomoción los límites los marca cada articulación, incluso al levantar la pierna.
  if (marked && COLOR.a>.5 && (stride || mfu_cell.x==1. || (abs(marks.x)<125. && marks.y<95.))) {
   vec2 face=stride ? sample_pos-head.xy : cheek;
   COLOR.rgb=mfu_marks(COLOR.rgb,marks,face,mfu_damage,sample_pos);
  }
 }
 // Aislar la piel cálida y el iris turquesa de la ropa y la tinta.
 if (mfu_cell.x>=0. || mfu_cell.x==-2. || mfu_cell.x<=-5. || (actor>.5 && size==vec2(1667.,943.))) {
  vec4 skin=actor>.5 ? mfu_skin_world : mfu_skin_menu;
  vec4 iris=actor>.5 ? mfu_iris_world : mfu_iris_menu;
  vec3 c=COLOR.rgb/max(paint_tint.rgb,vec3(.001));
  float warm=smoothstep(.008,.045,c.r-c.g)*smoothstep(.0,.04,c.g-c.b)*smoothstep(.32,.68,c.r);

  vec3 dyed=c*skin.rgb/vec3(.9804,.9216,.8314);
  vec3 result=mix(c,dyed,warm*skin.a);
  result*=1.-vec3(.13,.23,.27)*definition*warm*(.5+.5*build.w);
  float eye=smoothstep(.04,.18,min(c.b,c.g)-c.r);
  result=mix(result,iris.rgb*c.g/.78,eye*iris.a);
  vec3 brow_tone=actor>.5 ? brows_world.rgb : brows_menu.rgb;
  result=mix(result,brow_tone*.69,brow*(1.-smoothstep(.16,.42,c.g)));
  COLOR.rgb=mix(result,c,garment_mask)*paint_tint.rgb;
 }
 vec2 art_uv=UV;
 int vista=landscape_pass>1.5 && landscape_pass<2.5 ? east_profile : west_profile;
 bool linde=landscape_pass>.5 && vista==1 && size==vec2(1536.,1024.);
 if (linde) art_uv.x=mod((impact_point.x+land_scroll)*(500./694.),1328.)/size.x;
 bool bank_view=valley_bank.z>0. && vista==24 && landscape_pass>.5 && size==vec2(1817.,866.);
 bool poniente=landscape_pass>.5 && vista==25 && size==vec2(2172.,724.);
 bool continuous=bank_view || (vista==24 && landscape_pass>.5 && size==vec2(4096.,850.));
 vec2 valley_px=bank_view ? valley_bank.xy+UV*size*valley_bank.z : UV*size;
 float glints=0.;
 float bronze=1.;
 vec2 reveal_uv=UV;
 if (bank_view) {
  vec2 px=UV*size;
  if (px.y>315. && px.y<438. && px.x>1248. && px.x<1346.) {
   // Giro rígido alrededor del herraje, independientemente de la cámara.
   vec2 pivot=vec2(1306.,318.);
   // El labio queda a la izquierda de la jamba incluso con viento de frente.
   float angle=.042*tanh(give.w*(.58*sin(weather_time*1.95)+.56*wind_pressure));
   float c=cos(angle), sn=sin(angle);
   vec2 local=pivot+mat2(vec2(c,-sn),vec2(sn,c))*(px-pivot+vec2(9.,0.));
   if (bronze_mask(vec2(1307.,373.)+(px-vec2(1307.,373.))*vec2(.95,.97))>0. || bronze_mask(local)>0.) {
    bronze=bronze_mask(local);
    art_uv=vec2(min(local.x,1345.),local.y)/size;
    // Continuar el poste posterior y los árboles bajo el travesaño.
    reveal_uv=(px.x<1272. || (px.x<1307. && px.y<385.) ? vec2(1262.,px.y) :
     px.y<329. ? vec2(1338.,320.) : vec2(min(px.x,1343.),430.+mod(px.y,6.)))/size;
   }
  }
  if (px.y>620. && px.y<700. && px.x>620. && px.x<1300.) {
   float water=river_mask(px);
   if (water>0.) {
    float t=weather_time;
    float speed=.6+.4*min(give.x,1.8);
    vec2 q=px*vec2(.0031,.046);
    float r=texture(air_noise,q-vec2(t*.075+airflow*.008,t*.19)).r;
    float v=texture(air_noise,q*vec2(.53,.71)+vec2(-t*.047,t*.092)).r;
    float ripple=(r-.5)+.57*(v-.5);
    vec2 reflected=px+vec2(12.,4.5)*ripple*speed;
    art_uv+=water*river_mask(reflected)*(reflected-px)/size;
    glints=water*speed*(.16*ripple+.38*smoothstep(.62,.78,.55*r+.45*v));
   }
  }
 } else if (!continuous && (landscape_pass>.5 && !linde && !poniente || (statue>4.5 && valley_road<.5))) {
  // Interpolar el movimiento entre zonas, no según el color de cada píxel.
  // Así la tinta y el interior de la hoja viajan juntos incluso con vendaval.
  vec2 p=UV*size;
  vec2 grid=p/12.;
  vec2 f=smoothstep(vec2(0.),vec2(1.),fract(grid));
  vec2 cell=floor(grid)*12.+.5;
  float a=living(texture(TEXTURE,cell/size).rgb);
  float b=living(texture(TEXTURE,(cell+vec2(12.,0.))/size).rgb);
  float c=living(texture(TEXTURE,(cell+vec2(0.,12.))/size).rgb);
  float d=living(texture(TEXTURE,(cell+12.)/size).rgb);
  float weight=mix(mix(a,b,f.x),mix(c,d,f.x),f.y);
  if (weight>0.) {
   float amplitude=landscape_pass>.5 ? .00085 : .0007;
   vec2 shift=sway(p,give.x*size.y*amplitude);
   // Limitar la pendiente para que el dibujo no se pliegue sobre sí mismo.
   shift*=3.5/sqrt(12.25+dot(shift,shift));
   // Desvanecer el desplazamiento antes de entrar en la fila vecina del atlas.
   int row_profile=landscape_pass>1.5 && landscape_pass<2.5 ? east_profile : west_profile;
   float rows=landscape_pass>.5 ? (row_profile>=24 ? 1. : 2.) : (size.x>3000. ? 1. : 4.);
   vec2 border=(.5-abs(fract(UV*vec2(1.,rows))-.5))*size/vec2(1.,rows);
   art_uv+=shift*weight*smoothstep(vec2(0.),vec2(9.),border)/size;
  }
 }
 // Lower the black point of the masonry without dimming the windows.
 if (landscape_pass>0.5) {
  // Moving light follows the distant terrain. Keep architectural edges still.
  vec2 p=continuous ? valley_px : impact_point+vec2(land_scroll,0.);
  float shaft=p.x+0.38*p.y;
  float veil=texture(air_noise,vec2(shaft*0.00094-weather_time*0.014,0.42+weather_time*0.009)).r;
  float sun=smoothstep(0.52,0.57,veil)+0.4*smoothstep(0.68,0.70,veil);
  if (continuous) sun=smoothstep(.43,.64,veil)+.4*smoothstep(.64,.81,veil);
  vec4 landscape_sample=texture(TEXTURE,art_uv);
  if (poniente || continuous) landscape_sample=woodland_sample(TEXTURE,art_uv,size);
  if (bronze<1.) landscape_sample=mix(texture(TEXTURE,reveal_uv),landscape_sample,bronze);
  // Fondo tras la piedra y el puente de madera. Un único desplazamiento
  // rígido por plano, sin animar la textura con el viento.
  vec3 fixed_art=landscape_sample.rgb;
  float distant=0.;
  vec2 far_uv=art_uv;
  if (poniente) {
   // Ojivas de Poniente. El bosque lejano pasa detrás de los parteluces.
   vec2 arch=UV*size-vec2(105.,116.);
   if (arch.x>192. && arch.x<253. && arch.y>207. && arch.y<296.) {
    float dx=abs(arch.x-(arch.x<225. ? 205. : 242.));
    float top=211.+1.52*dx;
    distant=(1.-smoothstep(8.,10.,dx))*smoothstep(top,top+2.,arch.y)
            *(1.-smoothstep(292.,295.,arch.y));
    float scroll=arch.x-(impact_point.x-800.)*(499./750.);
    far_uv=vec2(1620.+arch.x-.23*scroll,arch.y+96.)/size;
   }
  }
  // Un mismo avance en Linde y a poniente del portal. Las columnas enlazan
  // con las hojas del tramo siguiente, sin invertir el dibujo en cada vuelta.
  if (linde) {
   vec2 wood=art_uv*size-vec2(0.,512.);
   float seam=17.+7.*sin(wood.y*.035)+4.*sin(wood.y*.12);
   float cover=1.-smoothstep(seam-1.,seam+1.,wood.x);
   if (cover>0.) {
    vec3 last=texture(TEXTURE,art_uv+vec2(1328.,0.)/size).rgb;
    landscape_sample.rgb=mix(landscape_sample.rgb,last,cover);
   }
   // Los huecos del claustro dejan ver la arboleda al otro lado.
   if (wood.x>1130. && wood.x<1300. && wood.y>202. && wood.y<380.) {
    bool small=wood.x<1200.;
    float x=small ? 1168. : (wood.x<1257. ? 1243. : 1275.);
    float sill=small ? 370. : 355.-(wood.x-1242.)*.18;
    float half_width=small ? 8. : 10.;
    float top=(small ? 289. : 225.)+abs(wood.x-x)*1.8;
    distant=(1.-smoothstep(half_width-1.,half_width+1.,abs(wood.x-x)))*
      smoothstep(top,top+6.,wood.y)*(1.-smoothstep(sill-5.,sill,wood.y));
    float shift=wood.x-(impact_point.x-800.)*(500./694.)-1215.;
    far_uv=vec2(1002.+.47*(wood.x-1215.)-.095*shift,512.+265.+(wood.y-220.)*.72)/size;
   }
  }
  if (distant>0.) {
   vec3 trees=texture(TEXTURE,far_uv).rgb;
   if (linde) trees=mix(trees,vec3(.69,.85,.96),.19);
   else if (poniente) trees=mix(trees,vec3(.82,.80,.69),.23);
   landscape_sample.rgb=mix(landscape_sample.rgb,trees,distant);
  }
  if (continuous && !bank_view && p.x>735. && p.x<1278. && p.y>380. && p.y<630.) {
   landscape_sample.rgb=aqueduct_water(fixed_art,p);
  }
  vec4 arcade=vec4(0.);
  if (continuous && !bank_view && p.x>1430. && p.x<2510. && p.y>48. && p.y<665.) {
   arcade=meadow_arcade(p,fixed_art);
   if (arcade.z>0.) {
    vec3 stone=texture(TEXTURE,arcade.xy*TEXTURE_PIXEL_SIZE).rgb;
    // Suavizar sólo el encuentro entre las caras en sombra de la bóveda.
    if (p.x>1902. && p.x<1924. && arcade.y>355.) {
     float across=p.x-1830.;
     float v=655.+(p.y-655.)*336./(447.+.151*(p.x-1440.));
     vec2 a=vec2(976.+across*.9,v-.15*across);
     vec2 b=vec2(656.+320.*across/430.,v);
     stone=mix(texture(TEXTURE,a/size).rgb,texture(TEXTURE,b/size).rgb,smoothstep(72.,94.,across));
    }
    landscape_sample.rgb=mix(landscape_sample.rgb,stone,arcade.z);
   }
  }
  COLOR=paint_tint*landscape_sample;
  if (bank_view) {
   // La ribera nace tras la corteza. La frontera no depende de la cámara.
   vec2 b=UV*size;
   // Perfil izquierdo de VallePuente desde las flores hasta la raíz.
   if (b.x<300.) {
    // Seguir la horquilla, el ensanchamiento de la corteza y el arranque de la raíz.
    float bark=190.+73.*(1.-smoothstep(0.,168.,b.y));
    bark-=9.*smoothstep(216.,267.,b.y);
    bark-=14.*smoothstep(263.,329.,b.y);
    bark-=.25*clamp(b.y-341.,0.,120.);
    bark-=5.*smoothstep(461.,498.,b.y);
    bark-=.33*clamp(b.y-498.,0.,106.);
    bark-=.49*clamp(b.y-604.,0.,85.);
    float crown=1.-smoothstep(150.,215.,b.y);
    float root_flare=smoothstep(614.,676.,b.y);
    float feather=2.5+20.*crown+28.*root_flare;
    COLOR.a*=smoothstep(-feather,feather,b.x-bark);
   }
  }
  if (poniente) {
   // Perfil del tronco que oculta el encuentro de los dos bosques.
   float bark=28.+11.*sin(p.y*.012)+26.*(texture(air_noise,UV*vec2(9.,6.)).r-.5);
   COLOR.a*=smoothstep(bark-1.,bark+1.,UV.x*size.x);
  }
  bool east = landscape_pass>1.5 && landscape_pass<2.5;
  if (landscape_pass>1.5) {
   float border=impact_point.x-land_edge;
   if (!refuge_edge) border+=0.12*(impact_point.y-350.)+52.*(veil-.5);
   float cover=refuge_edge ? step(0.,border) : smoothstep(-8.,8.,border);
   if (!refuge_edge && west_profile>=24 && west_profile<=26) {
    // El plano de atrás permanece opaco durante todo el cruce.
    float mist=texture(air_noise,vec2(border,impact_point.y)*.0014).r;
    cover=smoothstep(-440.,440.,border+180.*(mist-.5));
    COLOR.a*=east ? cover : 1.-step(440.,border+180.*(mist-.5));
   } else {
    COLOR.a*=east ? cover : 1.-step(8.,border);
   }
  }
  vec3 art=landscape_sample.rgb;
  int profile=east ? east_profile : west_profile;
  if (profile>0) {
   vec2 dims=vec2(textureSize(horizons,0));
   float ridge=texture(horizons,(vec2(art_uv.x*(dims.x-1.),float(profile))+.5)/dims).r;
   float height=profile>=24 ? art_uv.y : fract(art_uv.y*2.);
   float haze=profile>=24 ? .018 : .055;
   float light=dot(art,vec3(.299,.587,.114));
   // The original valley masks cut through the cherry canopy on the new plates.
   bool canopy=profile>=24 && profile<=26;
   if (!canopy && ridge>0.) COLOR.a*=smoothstep(-haze,haze,height-ridge+haze*(.65-light));
   sun*=1.-twilight;
  }
  vec3 base=COLOR.rgb;
  float luma=dot(base,vec3(0.299,0.587,0.114));
  vec3 hue=mix(vec3(1.,0.83,0.55),vec3(0.47,0.66,1.),twilight);
  bool woodland_view=continuous || poniente || linde;
  vec2 d=TEXTURE_PIXEL_SIZE*(woodland_view ? 1. : 1.35);
  vec3 flank=(texture(TEXTURE,art_uv+d).rgb+texture(TEXTURE,art_uv-d).rgb)*.5;
  if (woodland_view) {
   vec2 cross_d=vec2(d.x,-d.y);
   flank=.5*flank+.25*(texture(TEXTURE,art_uv+cross_d).rgb+texture(TEXTURE,art_uv-cross_d).rgb);
  }
  flank=mix(flank,art,distant);
  if (bronze<1.) flank=mix(texture(TEXTURE,reveal_uv).rgb,flank,bronze);
  if (arcade.z>0.) {
   vec2 at=arcade.xy*TEXTURE_PIXEL_SIZE;
   vec3 adjacent=(texture(TEXTURE,at+d).rgb+texture(TEXTURE,at-d).rgb)*.5;
   if (p.x>1902. && p.x<1924. && arcade.y>355.) adjacent=art;
   flank=mix(flank,adjacent,arcade.z);
  }
  vec3 edge=clamp((art-flank)*paint_tint.rgb,vec3(-.15),vec3(.15));
  // Conservar la pincelada. La corrección de luminancia se atenúa en
  // siluetas de alto contraste para evitar halos en flores y dovelas.
  float relief=dot(art-flank,vec3(.299,.587,.114));
  float gain=((continuous || poniente) ? .46 : (linde ? .94 : .38))*(1.-smoothstep(.045,.16,abs(relief)));
  vec3 flat_art=clamp(art+vec3(clamp(relief*gain,-.052,.052)),vec3(0.),vec3(1.));
  float level=dot(flat_art,vec3(.299,.587,.114));
  float line=smoothstep(.045,.15,-edge.g);
  vec3 ink=painted_planes(flat_art,level,line,woodland_view ? .42 : .67);
  // Veladura fría en la distancia y luces cálidas en los claros.
  ink=mix(ink,vec3(.245,.275,.397),.12*(1.-smoothstep(.38,.8,level)));
  if (continuous) {
   // La luz atraviesa la misma bruma desde las cascadas hasta el claro.
   float clearing=smoothstep(1480.,2030.,p.x);
   float lit=smoothstep(.39,.86,level);
   float shade=lit*smoothstep(1250.,1490.,p.x)*(1.-clearing)*(1.-arcade.z);
   ink*=mix(vec3(1.),vec3(.68,.77,.88),shade);
   if (!bank_view && p.x>610. && p.x<1280. && p.y<615.) {
    // Los claros fríos entre troncos quedan en penumbra, salvo el agua.
    float axis=p.x<1000. ? 831.-.043*(p.y-409.) : 1197.-.009*(p.y-386.);
    float shade_gap=smoothstep(.02,.095,fixed_art.b-fixed_art.r)
      *smoothstep(.42,.63,level)*smoothstep(610.,730.,p.x)
      *(1.-smoothstep(1250.,1280.,p.x))*(1.-smoothstep(525.,615.,p.y));
    shade_gap*=1.-smoothstep(355.,393.,p.y)*(1.-smoothstep(12.,20.,abs(p.x-axis)));
    ink=mix(ink,vec3(.43,.47,.49),.69*shade_gap);
   }
   if (!bank_view && p.y<505. && p.x<2220.) {
    // La copa lejana conserva el borde pintado sin el perfil de tinta del primer plano.
    float flowers=smoothstep(.32,.66,fixed_art.b)*(1.-arcade.z);
    flowers*=(1.-smoothstep(378.,505.,p.y))*(1.-smoothstep(2080.,2220.,p.x));
    flowers*=1.-smoothstep(.0,.08,fixed_art.b-fixed_art.r);
    // La nieve se deposita en la copa sin dibujar un anillo alrededor del recorte.
    if (weather==4 || weather==6) edge.g*=1.-.94*flowers;
    float light=texture(air_noise,p*.008).r;
    if (textureSize(valley_cherry,0).x==2048) {
     if (flowers>.001) {
      vec3 petals=cherry_paint(p,vec3(weather_time,wind_pressure,give.y),fixed_art);
      ink=mix(ink,petals*mix(.89,1.04,light),flowers);
     }
     if (arcade.z==0.) ink=distant_grove(TEXTURE,p,fixed_art,ink);
    } else {
    // Ramas pintadas del cerezo de Poniente, orientadas hacia cada tronco.
    bool west_tree=p.x<950.;
    vec2 crown=west_tree ? vec2(296.+(p.x-425.)*.69,655.+p.y*.95)
                         : vec2(304.+(1450.-p.x)*.63,681.+p.y*.89);
    float reach=(1.-smoothstep(268.,302.,abs(crown.x-306.)))*(1.-smoothstep(970.,1010.,crown.y));
    vec4 spray=texture(valley_cherry,clamp(crown,vec2(4.,640.),vec2(612.,1010.))/1254.);
    vec3 petals=mix(vec3(.68,.49,.53),vec3(.95,.78,.74),smoothstep(.26,.73,light));
    vec3 detail=spray.rgb*vec3(1.04,.91,.94)*mix(.79,1.08,light);
    petals=mix(petals,detail,spray.a*reach*.95);
    if (flowers>.01) petals*=cherry_relief(p);
    ink=mix(ink,ink*petals,flowers);
    }
   }
   float vapor=blossom(p,vec2(1510.,592.),vec2(466.,135.));
   ink=mix(ink,vec3(.69,.69,.68),vapor*smoothstep(.22,.52,level)*.22);
   if (arcade.z>0.) {
    ink*=1.-.26*arcade.w*arcade.z;
    float mist=.055+.13*smoothstep(495.,657.,p.y);
    ink=mix(ink,vec3(.76,.71,.62),mist*arcade.z);
   }
   if (bank_view) {
    vec2 b=UV*size;
    if (b.x>300. && b.x<1050. && b.y<430.) {
     // Mantener la continuidad de cada tronco hasta los huecos de la barandilla.
     float grove=smoothstep(300.,410.,b.x)*(1.-smoothstep(930.,1050.,b.x));
     grove*=1.-smoothstep(365.,430.,b.y);
     float light=texture(air_noise,b*.008).r;
     float bloom=smoothstep(.70,.89,fixed_art.b);
     vec3 petals=ink*mix(vec3(.79,.67,.67),vec3(.99,.90,.85),light);
     if (bloom*grove>.01) {
      if (textureSize(valley_cherry,0).x==2048) petals=cherry_paint(b+vec2(2100.,0.),vec3(weather_time,wind_pressure,give.y),ink)*mix(.89,1.04,light);
      else petals*=cherry_relief(p);
     }
     float haze=smoothstep(.40,.68,fixed_art.g)*smoothstep(180.,370.,b.y);
     vec3 wood=mix(ink,vec3(.66,.65,.59),.22*haze);
     ink=mix(ink,mix(wood,petals,bloom),grove);
    }
   }
   if (bank_view) ink=bridge_walker(ink+vec3(.86,.82,.71)*glints,UV*size,false);
   else ink=bridge_walker(ink,valley_px,true);
  }
  bool valley_view=profile>=24 && profile<=26;
  if (valley_view && (weather==1 || weather==4 || weather==6)) sun*=1.-weather_strength;
  // Mantener las muestras dentro de cada fila del atlas.
  float rows = profile>=24 ? 1. : 2.;
  float margin = (.5-abs(fract(art_uv.y*rows)-.5))/rows;
  vec2 radius = TEXTURE_PIXEL_SIZE*(size.y/rows*.012);
  radius.y = min(radius.y,max(0.,margin-TEXTURE_PIXEL_SIZE.y));
  float ao = soft_occlusion(TEXTURE,art_uv,radius,art,false);
  if (arcade.z>0.) ao=mix(ao,soft_occlusion(TEXTURE,arcade.xy*TEXTURE_PIXEL_SIZE,radius,art,false),arcade.z);
  COLOR.rgb=ink*(1.-.23*ao)*paint_tint.rgb+hue*sun*(.02+.09*luma);
  vec3 dry_view=COLOR.rgb;
  if (weather==1) {
   float gleam=smoothstep(.025,.135,edge.g)*smoothstep(.42,.69,veil);
   COLOR.rgb=mix(COLOR.rgb,COLOR.rgb*vec3(.86,.9,.95)+vec3(.06,.09,.13)*gleam,weather_strength);
  } else if (weather==4 || weather==6) {
   float crest=smoothstep(.04,.14,edge.g)*smoothstep(.36,.66,veil);
   COLOR.rgb+=vec3(.12,.16,.19)*crest*weather_strength*(weather==4 ? 1. : .45);
  }
  if (weather==1 || weather==4 || weather==6) COLOR.rgb=horizon_weather(COLOR.rgb,art,continuous ? valley_px*(724./850.) : art_uv*size*(724./min(size.y,1312.)),smoothstep(.02,.13,edge.g),living(art));
  if (valley_view && (weather==1 || weather==4 || weather==6)) {
   float cover=valley_finish;
   if (weather!=1) {
    // Dejar el dibujo de arcos y cortezas entre los bordes expuestos.
    cover*=weather_strength*mix(.36,1.,smoothstep(.02,.12,edge.g));
   }
   COLOR.rgb=mix(dry_view,COLOR.rgb,cover);
  }
 } else if (mfu_hair>0.5) {
  vec2 hair_coord=UV;
  if (mfu_cell.x<=-3.) {
   vec2 p=UV*vec2(188.,200.)-vec2(94.,0.);
   // Centrar la nuca conservando una sola trenza.
   float tail=smoothstep(35.,90.,p.y);
   float x=mix(182.,166.,tail)-abs(p.x);
   if (mfu_cell.x==-4.) {
    // La coronilla se cierra sobre la nuca y deja una única trenza central.
    float nape=smoothstep(45.,80.,p.y);
    if (p.y>51.-.28*abs(p.x) && abs(p.x)<mix(19.,12.,tail)) {
     x=165.-16.*smoothstep(52.,115.,p.y)+p.x;
    } else {
     if (p.y>85.) discard;
     x=182.-abs(p.x)*(1.+.74*nape);
     p.y-=14.*nape;
    }
   }
   hair_coord=vec2(x,p.y)*TEXTURE_PIXEL_SIZE;
  }
  vec4 strand=texture(TEXTURE,hair_coord);
  if (mfu_cell.x<=-3.) COLOR.a=paint_tint.a*strand.a;
  float value=dot(strand.rgb,vec3(.299,.587,.114));
  vec3 dye=paint_tint.rgb;
  vec4 accent=actor>.5 ? accent_world : accent_menu;
  float weight=smoothstep(.16,.42,value);
  if (accent.a<0.) {
   float coverage=actor>.5 ? root_world : root_menu;
   float blend=min(.08,min(coverage,1.-coverage));
   float depth=strand_depth==-1. ? hair_coord.y : strand_depth-2.;
   weight=blend>0. ? 1.-smoothstep(coverage-blend,coverage+blend,depth) : coverage;
  }
  dye=mix(dye,accent.rgb,weight*abs(accent.a));
  vec3 shadow=mix(vec3(.026,.019,.045),dye*.43,smoothstep(.03,.12,value));
  vec3 base=mix(shadow,dye,smoothstep(.12,.25,value));
  vec3 shine=mix(dye,vec3(.97,.96,1.),.62);
  COLOR.rgb=mix(base,shine,smoothstep(.27,.72,value));
 } else if (impact_pass.x>=59. && impact_pass.x<=62.) {
  // U=128 hechizos, 130 Patriarca, 132 reliquias, 134 ascuas.
  vec4 src=texture(TEXTURE,UV);
  // Intercalar por cobertura sin sumar dos siluetas transparentes.
  if (impact_pass.x<=60.) {
   float clip=floor(impact_pass.y/128.);
   float tick=mod(impact_pass.y,128.);
   vec2 cell=floor(UV*4.);
   float index=cell.x+4.*cell.y;
   float next=min(index+1.,index<8. ? 7. : 15.);
   float phase=tick*7./127.;
   if (impact_pass.x==60.) {
    bool cycle=clip==0. || clip==2.;
    if (cycle) next=mod(index+1.,16.);
    if (clip==1.) next=mod(index+1.,8.);
    phase=tick/(cycle ? 8. : 16.);
   }
   vec2 origin=vec2(mod(next,4.),floor(next*.25));
   vec4 other=texture(TEXTURE,UV+(origin-cell)*.25);
   float k=fract(phase);
   float a=mix(src.a,other.a,k);
   src=vec4(mix(src.rgb*src.a,other.rgb*other.a,k)/max(a,.001),a);
  }
  COLOR=spell_cel(src,UV,paint_tint,impact_pass);
 } else if (impact_pass.x>=0.) {
  COLOR=impact_pixel(TEXTURE,UV,impact_point,paint_tint,impact_pass.x,impact_pass.y*.173);
 } else if (air_pass > 0.5) {
  COLOR = atmosphere(UV*vec2(1600.0,900.0));
  COLOR.a *= 1.-smoothstep(chapel_edge-40.,chapel_edge,impact_point.x);
 } else if (floor_shadow > 0.5) {
  float height = clamp(2.0 * paint_tint.r - 0.5, 0.0, 1.0);
  float blur = smoothstep(0.66, 0.98, height);
  vec4 coords = vec4(UV, paint_tint.gb);
  vec4 dx = dFdx(coords);
  vec4 dy = dFdy(coords);
  float mask = COLOR.a;
  if (blur > 0.0) {
   float radius = 1.45 * blur / (900.0 * SCREEN_PIXEL_SIZE.y);
   float sum = 0.0;
   for (int y = -2; y <= 2; y++) {
    for (int x = -2; x <= 2; x++) {
     vec4 tap = coords + radius * (float(x) * dx + float(y) * dy);
     if (all(greaterThanEqual(tap.zw,vec2(0.0))) && all(lessThanEqual(tap.zw,vec2(1.0)))) {
      float weight = exp(-0.5 * float(x*x + y*y));
      sum += weight * textureLod(TEXTURE,tap.xy,0.0).a;
     }
    }
   }
   mask = sum * 0.16210282 * paint_tint.a;
  }
  COLOR = vec4(shadow_color.rgb, mask * mix(1.0, 0.24, height));
 } else if (size.x == 1672.0 && size.y == 941.0) {
  vec2 pixel = UV*size;
  if (pixel.y >= 728.0) {
   // La capilla incluye las losas. Usar su textura directa evita solapar el mapa normal en GLES3.
   vec3 floor_color = paving(TEXTURE,pixel);
   COLOR = paint_tint*vec4(floor_color,1.0);
  } else {
   bool leaf;
   pixel=hanging_ivy(pixel,leaf);
   vec2 wall_uv=pixel*TEXTURE_PIXEL_SIZE;
   vec4 wall_sample=texture(TEXTURE,wall_uv);
   if (ash_chapel) wall_sample.rgb=chapel_detail(TEXTURE,wall_uv,TEXTURE_PIXEL_SIZE,wall_sample.rgb,.82);
   COLOR=paint_tint*wall_sample;
   vec3 facade=wall_sample.rgb;
   if (ash_chapel) {
    vec3 key = texture(masonry,wall_uv).rgb;
    COLOR.a *= 1.-ash_window(pixel,key,facade.g);
    // Evitar que asome el cielo original en las aristas del arco.
    if (pixel.x > 455.) {
     float fringe = smoothstep(.10,.24,facade.g-key.g);
     COLOR.rgb = paint_tint.rgb*mix(facade,key,fringe);
    }
   }
   if (leaf && (weather==1 || weather==4 || weather==6)) {
    float light=smoothstep(.02,.14,facade.g-texture(TEXTURE,wall_uv-vec2(1.,4.)*TEXTURE_PIXEL_SIZE).g);
    if (weather==1) facade=mix(facade,facade*vec3(.74,.84,.86)+vec3(.30,.38,.42)*light,weather_strength);
    facade=frozen_leaf(facade,pixel*3.,light);
    COLOR.rgb=paint_tint.rgb*facade;
   }
   float green = max(0.0,facade.g-max(facade.r,facade.b));
   COLOR.a *= 1.0-smoothstep(painted_chapel ? .13 : .025,.85,green);
   if (!painted_chapel || green>.13) COLOR.g = min(COLOR.g,max(COLOR.r,COLOR.b)+0.012);
   if (!ash_chapel && !painted_chapel && green < 0.012 && pixel.y < 726.0) {
    vec2 step_uv = TEXTURE_PIXEL_SIZE * 1.35;
    float detail = masonry_detail(facade, texture(TEXTURE, wall_uv + vec2(step_uv.x, 0.0)).rgb)
                 + masonry_detail(facade, texture(TEXTURE, wall_uv - vec2(step_uv.x, 0.0)).rgb)
                 + masonry_detail(facade, texture(TEXTURE, wall_uv + vec2(0.0, step_uv.y)).rgb)
                 + masonry_detail(facade, texture(TEXTURE, wall_uv - vec2(0.0, step_uv.y)).rgb);
    float rim = smoothstep(.16,.60,facade.r)*(1.-smoothstep(188.,452.,abs(pixel.x-940.)));
    if (chapel_cels) {
     COLOR.rgb += paint_tint.rgb*(clamp(detail*.06,-.015,.015)+rim*vec3(.106,.092,.068));
    } else {
     COLOR.rgb += paint_tint.rgb*(clamp(-detail*.115,-.032,.032)+rim*vec3(.135,.113,.083));
    }
   }
   COLOR.rgb += vec3(0.21,0.29,0.39)*sheet_light*(0.14+facade.r);
   if (weather==1 && COLOR.a>.01) {
    vec4 previous=texture(TEXTURE,wall_uv-vec2(0.,2.)*TEXTURE_PIXEL_SIZE);
    float lip=max(1.-previous.a,smoothstep(.035,.21,facade.g-previous.g));
    float film=texture(air_noise,pixel*vec2(.009,.0016)-vec2(0.,weather_time*.009)).r;
    float shine=smoothstep(.43,.74,film);
    float water=lip*(.09+.18*shine)+shine*(.025+.11*runoff(pixel*.64));
    COLOR.rgb=mix(COLOR.rgb,COLOR.rgb*vec3(.79,.84,.9)+vec3(.64,.82,1.)*water,weather_strength);
   }
   if (weather==4 || weather==6) {
    vec3 above = texture(TEXTURE,wall_uv-vec2(0.0,0.004)).rgb;
    float lip = smoothstep(0.08,0.32,max(facade.r-above.r,above.g-above.r));
    vec3 cold= winter_surface(COLOR.rgb,pixel,lip,0.,.32);
    COLOR.rgb=mix(COLOR.rgb,cold,weather_strength*(.36+.64*lip));
   }
  }
  if (ash_chapel) {
   // Medir la piedra antes del tinte horario para conservar el contraste de noche.
   float luminance = dot(COLOR.rgb/max(paint_tint.rgb,vec3(.001)),vec3(.299,.587,.114));
   // Curva en S con pivote en la piedra media y extremos protegidos.
   float tone = clamp(luminance,0.,1.);
   float gain = 1.+1.8*(tone-.39)*(1.-tone)*smoothstep(.0,.18,tone);
   // Conservar la curva de la piedra y reducir el contraste alrededor del gris medio.
   float v = tone*gain;
   float graded = 1.5*v-.19;
   if (v<.19) graded = .095*pow(v/.19,3.);
   if (v>.60) graded = 1.-.29*exp(-1.5*(v-.60)/.29);
   COLOR.rgb *= vec3(1.,.99,.98)*mix(.38,graded,.85)/max(tone,.001);
  } else if (painted_chapel) {
   float luminance = dot(COLOR.rgb,vec3(.27,.58,.15));
   COLOR.rgb = mix(vec3(luminance),COLOR.rgb,.82)*vec3(.95,.94,1.0);
  } else if (chapel_cels) {
   if (pixel.y < 728.) {
    float v = dot(COLOR.rgb,vec3(.299,.587,.114))/max(.05,paint_tint.g);
    vec3 fill = mix(vec3(.024,.027,.039),vec3(.027,.025,.032),smoothstep(.07,.20,v));
    fill = mix(fill,vec3(.125,.106,.086),smoothstep(.21,.41,v));
    float sky = smoothstep(0.,.75,pixel.y/728.)*(1.-smoothstep(.30,.64,v));
    COLOR.rgb = COLOR.rgb*.76 + paint_tint.rgb*(fill + sky*vec3(.008,.010,.013));
   }
  } else {
   vec3 stone = max(COLOR.rgb - vec3(0.055), vec3(0.0));
   COLOR.rgb = stone * vec3(1.015, 1.045, 1.075) + vec3(0.005,0.006,0.009);
  }
 }
 // Ajustar las tintas de las láminas a los planos del perfil antes
 // de aplicar la luz de sala. Se conservan el metal, los ojos y la gema.
 if (rival==1. && size==vec2(1223.,1286.) && COLOR.a>.01) {
  // El perfil trae un filete gris claro. Conservar el acero y la luz del ojo.
  vec2 pixel=UV*size;
  bool dagger=pixel.x<300. && pixel.y>715. && pixel.y<825.;
  if (!dagger) {
   vec3 ink=texture(TEXTURE,UV).rgb;
   float line=smoothstep(.28,.50,ink.b)*smoothstep(-.055,.0,ink.b-ink.r);
   COLOR.rgb=mix(COLOR.rgb,vec3(.18,.155,.16)*paint_tint.rgb,line);
  }
 }
 bool beast_turn=rival>1.5 && rival<2.5 && size==vec2(2172.,724.);
 if (rival>6.5) {
  // Carcelero. Tres planos de hierro con líneas oscuras y remaches de luz.
  vec3 ink=texture(TEXTURE,UV).rgb;
  float v=dot(ink,vec3(.30,.59,.11));
  vec3 iron=mix(vec3(.054,.045,.066),vec3(.19,.178,.211),smoothstep(.119,.155,v));
  iron=mix(iron,vec3(.378,.36,.397),smoothstep(.265,.294,v));
  iron=mix(iron,vec3(.67,.636,.608),smoothstep(.47,.515,v));
  float warm=smoothstep(.047,.105,ink.r-ink.g);
  vec3 dyed=mix(vec3(.17,.072,.077),vec3(.48,.195,.176),smoothstep(.18,.212,v));
  dyed=mix(dyed,vec3(.70,.51,.31),smoothstep(.32,.363,v));
  COLOR.rgb=mix(mix(iron,dyed,warm),ink,.15)*paint_tint.rgb;
 } else if (rival>5.5) {
  // Musgo seco en tres planos. El hueso, el ojo y el filo reciben luz cálida.
  vec3 ink=texture(TEXTURE,UV).rgb;
  float leaf=smoothstep(.03,.16,min(ink.g,ink.r)-ink.b)*smoothstep(-.075,.012,ink.g-ink.r);
  float value=dot(ink,vec3(.30,.59,.11));
  vec3 moss=mix(vec3(.085,.085,.075),vec3(.24,.26,.145),smoothstep(.12,.43,value));
  moss=mix(moss,vec3(.45,.46,.265),smoothstep(.44,.69,value));
  moss+=max(value-.69,0.)*vec3(.74,.67,.59);
  vec3 relic=mix(ink,vec3(value),.28)*vec3(.81,.79,.78);
  float ember=smoothstep(.38,.57,ink.r-ink.g);
  COLOR.rgb=mix(mix(relic,ink,ember),moss,leaf)*paint_tint.rgb;
 } else if (rival>4.5) {
  // Conservar los planos originales de hueso, tela y metal del rango F.
  COLOR=texture(TEXTURE,UV,-.8)*paint_tint;
  if (COLOR.a<.01) discard;
 } else if (rival>3.5 && COLOR.a>.01) {
  vec3 ink=texture(TEXTURE,UV).rgb*255.;
  vec3 cloth=mix(vec3(52.,45.,45.),vec3(68.,57.,56.),smoothstep(56.,64.,ink.r));
  cloth=mix(vec3(18.,17.,17.),cloth,smoothstep(27.,47.,ink.r));
  vec3 skin=mix(vec3(74.,70.,61.),vec3(126.,119.,100.),smoothstep(87.,123.,ink.r));
  vec3 pigment=mix(cloth,skin,smoothstep(5.,14.,ink.g-ink.b));
  pigment=mix(pigment,vec3(98.,60.,60.),smoothstep(20.,36.,ink.r-ink.g));
  COLOR.rgb=mix(pigment,ink,smoothstep(139.,164.,ink.r))*paint_tint.rgb/255.;
 } else if (beast_turn && COLOR.a>.01) {
  vec3 ink=texture(TEXTURE,UV).rgb*255.;
  vec3 shell=mix(vec3(64.,51.,73.),vec3(86.,66.,98.),smoothstep(70.,80.,ink.r));
  shell=mix(vec3(19.,13.,20.),shell,smoothstep(30.,58.,ink.r));
  shell=mix(shell,vec3(171.,153.,181.),smoothstep(105.,168.,ink.r));
  float violet=(1.-smoothstep(1.,9.,ink.r-ink.b))*(1.-smoothstep(182.,202.,ink.r));
  COLOR.rgb=mix(ink,shell,violet)*paint_tint.rgb/255.;
 } else if (rival>2.5 && floor_shadow<.5 && COLOR.a>.01) {
  COLOR.rgb=elder_coat(texture(TEXTURE,UV).rgb,UV*size,size.x<1800.,rival>3.125)*paint_tint.rgb;
 }
 bool sprite = beast_turn || ((rival<3.5 && size.x == 1254.0) || size.x == 1448.0 || size.x == 1269.0 ||
                size.x == 853.0 || size.x == 1122.0 || size.x == 1000.0 ||
                size.x == 2560.0 || size.x == 1920.0 ||
                (size.x == 1024.0 && size.y == 1536.0));
 if (flask > 0.5) {
  // Retain the glass, metalwork and specular highlights of the four fill levels.
  vec3 glass = texture(TEXTURE,UV).rgb;
  float liquid = smoothstep(.055,.24,glass.r-max(glass.g,glass.b));
  float light = clamp(glass.r*.88+glass.g*.55,0.,1.);
  vec3 amber = mix(vec3(.39,.17,.035),vec3(1.,.69,.13),smoothstep(.15,.64,light));
  amber = mix(amber,vec3(1.,.97,.72),smoothstep(.64,.99,light));
  COLOR.rgb = mix(glass,amber,liquid)*paint_tint.rgb;
 }
 if (hearth > 0.5) COLOR = refuge_flame(UV);
 if (floor_shadow < 0.5 && sprite && hearth<0.5 && eva<0.5 && travel_piece<0.5 && COLOR.a > 0.01) {
  vec2 dx = vec2(TEXTURE_PIXEL_SIZE.x, 0.0);
  vec2 dy = vec2(0.0, TEXTURE_PIXEL_SIZE.y);
  float edge = min(min(texture(TEXTURE,edge_uv+dx).a,texture(TEXTURE,edge_uv-dx).a),
                   min(texture(TEXTURE,edge_uv+dy).a,texture(TEXTURE,edge_uv-dy).a));
  float lum = dot(COLOR.rgb,vec3(0.299,0.587,0.114));
  float light = smoothstep(0.36,0.44,lum);
  vec3 shade = mix(vec3(0.99,0.94,1.01),vec3(1.05,1.02,0.99),light);
  vec3 paint = COLOR.rgb * shade + vec3(0.025,0.009,0.018)*(1.0-light);
  if (rival > 1.5) {
   // La ilustración ya tiene sombras recortadas. Dar luz violeta a
   // los planos oscuros sin volver a escalonarlos ni teñir la gema.
   float violet = smoothstep(-.045,.012,COLOR.b-COLOR.r);
   float dark = 1.-smoothstep(.10,.52,lum);
   vec2 eye = UV*size-vec2(835.,340.);
   float socket = beast_turn ? 0. : 1.-smoothstep(.45,1.,length(vec2(eye.x,eye.y-.76*eye.x)/vec2(56.,29.)));
   // Conservar la tinta del contorno y limitar el violeta a los medios tonos.
   float plane = smoothstep(.025,.16,lum)*(1.-smoothstep(.42,.70,lum));
   paint = COLOR.rgb + violet*(vec3(.035,.033,.057)*dark
                         +vec3(.004,.009,.041)*plane+socket*dark*vec3(.063,.053,.088));
   // Suavizar el esmalte de las crestas sólo por encima del ojo.
   float crest = 1.-smoothstep(270.,302.,UV.y*size.y*(beast_turn ? 2.2 : 1.));
   float glint = smoothstep(.40,.68,lum)*crest;
   paint = mix(paint,paint*vec3(.54,.54,.69),glint);
   if (rival<2.5) {
    // Misma quitina en el perfil y las vistas de giro. Ojo y gema
    // conservan el rojo que anticipa el ataque.
    float ruby=smoothstep(.06,.30,paint.r-paint.b);
    float ash=dot(paint,vec3(.30,.59,.11));
    vec3 shell=mix(paint,vec3(ash),.32)*vec3(.85,.82,.84);
    paint=mix(shell,paint,ruby);
   }
  } else if (rival > 0.5) {
   // Sombras frías, planos de luz limpios y reflejos reservados al filo.
   float band = 0.115 + 0.19*smoothstep(0.19,0.235,lum) + 0.31*smoothstep(0.4,0.46,lum);
   float accent = smoothstep(0.58,0.79,max(COLOR.r,max(COLOR.g,COLOR.b)));
   vec3 cel = COLOR.rgb*clamp(band/max(lum,0.015),0.68,1.28);
   cel = mix(vec3(0.063,0.047,0.094),cel,smoothstep(0.025,0.12,lum));
   paint = mix(cel,paint,0.18+0.78*accent);
  }
  COLOR.rgb = mix(paint,vec3(0.105,0.05,0.08),0.64*(1.0-smoothstep(0.0,0.65,edge)));
 }
 if (statue>4.5) {
  bool valley=valley_road>.5;
  vec4 road_sample=texture(TEXTURE,art_uv);
  if (valley_road==1.) road_sample=woodland_sample(TEXTURE,art_uv,size);
  COLOR.a=paint_tint.a*road_sample.a;
  vec3 stone=road_sample.rgb;
  if (valley && art_uv.y<.25) {
   // La silueta sigue las briznas y queda anclada al dibujo al mover la cámara.
   float tuft=texture(air_noise,art_uv*vec2(5.,.85)).r;
   float blade=texture(air_noise,art_uv*vec2(21.,2.)).r;
   float lip=.12+.09*(tuft-.5)+.055*(blade-.5)-.055*(stone.g-.32);
   COLOR.a*=smoothstep(lip-.018,lip+.018,art_uv.y);
  }
  float relief=stone.g-texture(TEXTURE,art_uv-vec2(0.,3.)*TEXTURE_PIXEL_SIZE).g;
  float ridge=smoothstep(.03,.14,relief);
  // La calzada se repite en espejo. El clima sigue el terreno para no delatar la unión.
  vec2 ground=vec2(mod(impact_point.x+floor_scroll,134000.),valley ? art_uv.y*583. : fract(art_uv.y*4.)*544.);
  if (valley_road>1.5) {
   // Los brotes lejanos reciben la luz del musgo y los cercanos arraigan en sombra.
   bool rear=impact_point.y<0.;
   // Proyectar el depósito de nieve en las mismas bandas que la calzada.
   float band=rear ? mix(.001,.25,(impact_point.y+118.)/56.) : mix(.71,.999,(impact_point.y-116.)/194.);
   ground.y=583.*clamp(band,0.,1.);
   if (rear) stone=mix(stone,vec3(.39,.38,.16),.55);
  }
  float value=dot(stone,vec3(.299,.587,.114));
  float joint=smoothstep(.035,.13,-relief);
  stone=painted_planes(stone,value,joint,valley_road>1.5 ? .24 : .82);
  float facet=(valley ? smoothstep(.34,.76,ridge) : step(.55,ridge))*smoothstep(.17,.48,value);
  stone+=vec3(.085,.074,.054)*facet;
  stone*=1.-.26*smoothstep(75.,255.,ground.y);
  vec3 surface_color=road_weather(TEXTURE,stone,ground,ridge);
  if (valley) surface_color=mix(stone,surface_color,valley_finish);
  COLOR.rgb=paint_tint.rgb*surface_color;
  if (valley_road>1.5) COLOR.rgb*=road_floor_tint.rgb;
  if (weather==4) COLOR.rgb=road_snow(COLOR.rgb,stone,ground,ridge);
 } else if (statue>3.5) {
  // La piedra interior conserva el grano, sin repetir el dibujo exterior.
  float grain=texture(TEXTURE,UV).g;
  COLOR.rgb=paint_tint.rgb*(.82+.28*grain);
 } else if (statue>1.5) {
  vec2 span=clamp(fwidth(UV)*size*.48,vec2(.85),vec2(2.2))*TEXTURE_PIXEL_SIZE;
  vec4 soft=(texture(TEXTURE,UV+span)+texture(TEXTURE,UV-span)
            +texture(TEXTURE,UV+vec2(span.x,-span.y))+texture(TEXTURE,UV-vec2(span.x,-span.y)))*.25;
  vec4 ink=texture(TEXTURE,UV);
  vec4 stone=mix(ink,soft,.65)*paint_tint;
  float value=dot(stone.rgb,vec3(.299,.587,.114));
  float planes=.146+.186*smoothstep(.205,.264,value)+.196*smoothstep(.378,.438,value);
  stone.rgb*=mix(1.,clamp(planes/max(value,.01),.66,1.33),.84);
  stone.rgb*=.72+.28*smoothstep(.085,.19,ink.g);
  if (camp_variant>=0.) {
   vec2 p=UV*540.;
   float damage=mod(camp_variant,5.);
   float wood=step(p.x,182.)*step(449.,p.y)*smoothstep(.02,.07,ink.r-ink.b);
   stone.rgb*=vec3(1.11,1.19,1.08);
   if (p.x<210. && p.y>375.) stone.rgb=hearth_stone(stone.rgb,ink.rgb,p,wood);
   float cut=camp_break(p.x,damage);
   if (p.y<cut) discard;
   if (cut>0.) stone.rgb*=1.+.38*(1.-smoothstep(2.,7.,p.y-cut));
   // Reponer el plano del ala tras el antebrazo perdido.
   if (damage==1. || damage==4.) {
    float joint=272.+.23*(p.x-204.)+abs(mod(p.x,13.)-6.5);
    vec2 a=p-vec2(212.,270.);
    vec2 b=p-vec2(194.,304.);
    vec2 c=p-vec2(141.,344.);
    float arm=min(length(a-vec2(-18.,34.)*clamp(dot(a,vec2(-18.,34.))/1480.,0.,1.))-14.,
                  length(b-vec2(-53.,40.)*clamp(dot(b,vec2(-53.,40.))/4409.,0.,1.))-16.);
    arm=min(arm,length((c+vec2(26.,0.))*vec2(.45,1.))-17.);
    if (arm<0. && p.y>joint) {
     vec3 wing=texture(TEXTURE,(p-vec2(41.,78.))/540.).rgb;
     stone.rgb=mix(wing*vec3(.69,.75,.73),stone.rgb,smoothstep(-2.,0.,arm));
     if (p.y<joint+5.) stone.rgb=vec3(.39,.37,.42);
    }
   }
   float age=floor(camp_variant/5.);
   if (age>0.) stone.rgb=mix(camp_growth(stone.rgb,p,age,camp_variant*.137),stone.rgb,wood);
  } else {
   float shade=dot(stone.rgb,vec3(.299,.587,.114));
   stone.rgb=mix(vec3(.137,.133,.165),vec3(.275,.27,.31),smoothstep(.10,.33,shade))
             +vec3(.11,.11,.12)*smoothstep(.33,.56,shade);
   stone.rgb*=smoothstep(.0,.105,shade);
  }
  if (valley_stone.a>0.) {
   float light=dot(stone.rgb,vec3(.299,.587,.114));
   vec3 mineral=mix(stone.rgb,light*vec3(1.05,1.,.88),.68);
   mineral*=mix(vec3(1.),valley_stone.rgb,.62);
   stone.rgb=mix(stone.rgb,mineral,valley_stone.a);
  }
  COLOR=stone;
 }
 if (scenery_kind>.5) {
  bool crown=scenery_kind>1.5 && scenery_kind<2.5;
  bool grove=crown && fract(scenery_kind)>.1;
  bool oak=scenery_kind==2.125 || scenery_kind==1.0625;
  // La copa ampliada necesita recuperar también la cobertura de las ramitas.
  float magnify=1.-smoothstep(.85,1.55,max(length(dFdx(UV)*size),length(dFdy(UV)*size)));
  float foliage=crown ? magnify : 0.;
  vec2 brush=TEXTURE_PIXEL_SIZE*(1.+.45*foliage);
  vec4 raw_art=texture(TEXTURE,UV);
  if ((crown || oak) && magnify>0.) {
   vec4 fine=woodland_sample(TEXTURE,UV,size);
   raw_art=mix(raw_art,fine,magnify*smoothstep(.15,.85,raw_art.a));
  }
  vec2 across=vec2(brush.x,-brush.y);
  vec4 nw=texture(TEXTURE,UV-brush);
  vec4 se=texture(TEXTURE,UV+brush);
  vec4 ne=texture(TEXTURE,UV+across);
  vec4 sw=texture(TEXTURE,UV-across);
  vec4 pair=nw+se+ne+sw;
  if (foliage>0.) {
   float coverage=raw_art.a+.68*(raw_art.a-pair.a*.25);
   float contour=grove ? smoothstep(.08,.72,mix(raw_art.a,coverage,.42)) : smoothstep(.15,.69,coverage);
   COLOR.a=mix(COLOR.a,paint_tint.a*contour,.94*foliage);
  }
  vec3 mean=mix(raw_art.rgb,pair.rgb*.25,smoothstep(3.,4.,pair.a));
  float detail=dot(raw_art.rgb-mean,vec3(.299,.587,.114));
  float gain=(crown || oak ? .86 : .45)*(1.-smoothstep(.045,.16,abs(detail)));
  vec3 pigment=clamp(raw_art.rgb+vec3(clamp(detail*gain,-.048,.048))*raw_art.a,vec3(0.),vec3(1.));
  if (foliage>0.) {
   float relief=dot(raw_art.rgb-pair.rgb*.25,vec3(.299,.587,.114));
   float accent=clamp((grove ? 1.32 : 1.55)*relief,-.095,.095)*smoothstep(.7,2.8,pair.a);
   pigment=mix(pigment,clamp(raw_art.rgb+vec3(accent),vec3(0.),vec3(1.)),foliage);
   // El detalle viaja con cada pieza. Conservar la luz del dibujo y los huecos entre ramas.
   if ((scenery_kind==2.25 || scenery_kind==2.375) && textureSize(valley_cherry,0).x==2048) {
    float petals=smoothstep(.35,.68,raw_art.b)*smoothstep(.48,.82,raw_art.a);
    if (petals>0.) {
     vec2 local=UV*size;
     vec2 flower_uv=1.-abs(mod(local*(3.25/2048.)+vec2(.24,.13),2.)-1.);
     vec3 bloom=textureLod(valley_cherry,flower_uv,0.).rgb;
     float light=dot(bloom,vec3(.30,.59,.11));
     vec3 pattern=vec3((light-.62)*.78)+.16*(bloom-vec3(light));
     pigment=clamp(pigment+pattern*petals*foliage,vec3(0.),vec3(1.));
     if (scenery_kind==2.375) {
      // Separar los pétalos de la madera cálida sin borrar las sombras del racimo.
      float flower=smoothstep(.35,.57,raw_art.b)*(1.-smoothstep(.15,.32,raw_art.r-raw_art.b));
      vec3 rose=mix(vec3(.45,.37,.40),vec3(.99,.96,.93),light);
      rose+=vec3(.62*(raw_art.g-.68)+accent);
      pigment=mix(pigment,clamp(rose,vec3(0.),vec3(1.)),flower*foliage);
     }
    }
   }
  }
  float value=dot(pigment,vec3(.299,.587,.114));
  float line=max(smoothstep(.05,.17,mean.g-raw_art.g),1.-smoothstep(2.,3.8,pair.a));
  vec3 paint=painted_planes(pigment,value,line,.94);
  if (crown) {
   float leaf=smoothstep(.008,.066,pigment.g-pigment.r);
   vec3 canopy=mix(vec3(.074,.131,.157),vec3(.196,.327,.258),smoothstep(.19,.235,value));
   canopy=mix(canopy,vec3(.538,.619,.323),smoothstep(.405,.46,value));
   paint=mix(paint,canopy,leaf*.68*(1.-line));
  } else if (scenery_kind>2.5) {
   float cloth=smoothstep(.08,.27,pigment.r-pigment.g)*(1.-smoothstep(.33,.46,fract(UV.y*2.)));
   vec3 dye=scenery_kind>3.5 ? vec3(.34,.49,.69) : vec3(.55,.21,.32);
   paint=mix(paint,dye*value*1.62,cloth);
  }
  if (oak) paint=mix(pigment,paint,.56);
  if (scenery_kind==2.125) {
   paint=mix(paint,vec3(.39,.54,.66),.34+.23*smoothstep(.31,.49,UV.y));
  } else if (fract(scenery_kind)>.1) {
   // El último pilar del Refugio oculta los cerezos del Valle al cruzar el umbral.
   if (crown && refuge_edge) {
    // Poniente queda a la izquierda de su jamba y el Valle a la derecha.
    COLOR.a *= floor_scroll<0. ? 1.-step(land_edge,impact_point.x) : step(chapel_edge,impact_point.x);
   }
   paint=mix(grove ? pigment : raw_art.rgb,paint,.16);
   if (scenery_kind==1.5) {
    paint*=mix(vec3(1.),vec3(.56,.51,.48),smoothstep(.79,.985,UV.y));
   }
  }
  // En el Valle, retirar el mate claro del recorte sin apagar los brillos interiores.
  if ((scenery_kind==2.25 || scenery_kind==2.375) && floor_scroll>0.) {
   // Solo el mate semitransparente. Una ramita opaca puede tener aire a ambos lados.
   float edge=1.-smoothstep(.08,.46,raw_art.a);
   float rim=edge*smoothstep(.58,.85,min(raw_art.r,min(raw_art.g,raw_art.b)));
   COLOR.a*=1.-rim;
  }
  COLOR.rgb=paint*paint_tint.rgb;
 }
 bool rubble=statue>2.5 && statue<4.5;
 if (statue>.5 && statue<4.5 && (weather==1 || weather==4 || weather==6 || (rubble && weather!=0))) {
  vec2 stone_pos=UV*size*.48;
  // La gravedad sigue el eje vertical aunque cada cascote gire al caer.
  if (statue>1.5) {
   vec2 cell_id=camp_variant>=0. ? vec2(camp_variant,0.) : floor(UV*size/512.);
   stone_pos=impact_point*86.+cell_id*vec2(79.,113.)+vec2(cell_id.y*43.,cell_id.x*29.);
  }
  // Seguir la vertical del mundo incluso al girar las caras de la fractura.
  vec2 up=vec2(.8,2.4);
  if (rubble) {
   vec2 axis=dFdy(UV)*size*sign(dFdy(SCREEN_UV.y));
   up=axis*(3.4/max(.001,length(axis)));
  }
  vec4 above=texture(TEXTURE,UV-up*TEXTURE_PIXEL_SIZE);
  float ridge=smoothstep(.09,.29,texture(TEXTURE,UV).g-above.g);
  float lip=max(1.-above.a,ridge*.53);
  if (rubble) {
   vec2 p=impact_point*86.;
   float high=smoothstep(.03,.46,-impact_point.y);
   float deposit=texture(air_noise,p*.0045).r;
   float cap=smoothstep(.46,.64,deposit+.14*high+.18*lip);
   vec3 base=COLOR.rgb;
   vec3 tone=base;
   if (weather==6) {
    float rim=1.-texture(TEXTURE,UV-up*2.*TEXTURE_PIXEL_SIZE).a;
    tone=frozen_statue(base,UV*size,lip,rim);
    tone+=vec3(.09,.17,.22)*cap*(.32+.68*lip);
   } else if (weather==4) {
    tone=winter_surface(base,stone_pos,1.-above.a,ridge,1.);
    tone=mix(tone,vec3(.73,.82,.92),cap*(.09+.18*high+.30*lip));
   } else if (weather==1) {
    float stream=statue_runoff(p*vec2(1.05,.68)+vec2(1.7*deposit,0.));
    float wet=texture(air_noise,p*vec2(.007,.03)-vec2(0.,weather_time*.11)).r;
    float sheen=smoothstep(.5,.75,wet)*(.16+.21*(1.-high));
    tone=base*vec3(.77,.83,.9)+vec3(.68,.85,1.)*(lip*(.13+sheen)+.37*stream+.25*sheen);
   } else if (weather==5) {
    tone+=vec3(1.,.36,.09)*(.045+.035*sin(weather_time*4.+p.x*.05))*(1.-high+lip);
   } else if (weather==7) {
    tone+=mix(vec3(.48,.22,.95),vec3(.2,.76,1.),deposit)*lip*(.15+.09*sin(p.x*.04+weather_time));
   } else {
    tone*=.96+.08*texture(air_noise,p*.003-vec2(airflow*.08,0.)).r;
   }
   COLOR.rgb=mix(base,tone,weather_strength);
  } else if (weather==6 && statue>1.5) {
   float rim=1.-texture(TEXTURE,UV-vec2(2.,6.)*TEXTURE_PIXEL_SIZE).a;
   COLOR.rgb=mix(COLOR.rgb,frozen_statue(COLOR.rgb,UV*size,lip,rim),weather_strength);
  } else if (weather!=1) {
   vec3 cold=winter_surface(COLOR.rgb,stone_pos,1.-above.a,ridge,statue>1.5 ? 1. : .42);
   // Follaje de árboles, flores y ruinas: la nieve cuaja en los planos que miran arriba.
   vec3 raw=texture(TEXTURE,UV).rgb;
   float leaf=statue<1.5 ? living(raw) : 0.;
   if (statue<1.5 && (weather==4 || weather==6)) {
    float value=dot(raw,vec3(.299,.587,.114));
    // Un muestreo más alto encuentra los planos y cantos que miran al cielo.
    vec4 over=texture(TEXTURE,UV-vec2(2.,9.)*TEXTURE_PIXEL_SIZE);
    float crown=max(smoothstep(.02,.15,value-dot(over.rgb,vec3(.299,.587,.114))),1.-over.a);
    float perch=max(leaf,.88*crown);
    float bank=texture(air_noise,stone_pos*.0062).r;
    float pile=bank+.55*smoothstep(.10,.42,value)-.30+.24*crown*(1.-leaf);
    vec3 rime=mix(vec3(.30,.41,.55),vec3(.88,.93,1.),smoothstep(.07,.45,value))*snow_light();
    if (weather==6) rime*=vec3(.76,.93,1.04);
    float cover=weather==4 ? .30*smoothstep(.26,.34,pile)+.52*smoothstep(.42,.47,pile) : .30*smoothstep(.26,.36,pile)+.28*smoothstep(.45,.51,pile);
    cold=mix(cold,rime,cover*perch);
   }
   if (statue>1.5 && weather==4) {
    vec3 luma=vec3(.299,.587,.114);
    float bank=texture(air_noise,stone_pos*.0045).r;
    float fine=texture(air_noise,stone_pos*.021+vec2(.37,.11)).r;
    // Cada figura ocupa una celda de 512 px: no leer la de encima.
    float room=camp_variant>=0. ? (UV.y-camp_break(UV.x*540.,mod(camp_variant,5.))/540.)*size.y : mod(UV.y*size.y,512.);
    float depth=6.+30.*smoothstep(.30,.68,.65*bank+.35*fine);
    if (camp_variant>=0.) depth*=size.y/512.;
    float sky=room>depth ? texture(TEXTURE,UV-vec2(2.,depth)*TEXTURE_PIXEL_SIZE).a : 0.;
    float over=dot(texture(TEXTURE,UV-vec2(3.,min(12.,room))*TEXTURE_PIXEL_SIZE).rgb,luma);
    cold=statue_snow(cold,dot(raw,luma),over,sky,bank,fine);
   }
   // El borde semitransparente no acumula nieve, así no aparece un halo.
   COLOR.rgb=mix(COLOR.rgb,cold,weather_strength*smoothstep(.45,.95,texture(TEXTURE,UV).a));
  } else {
  float film=texture(air_noise,stone_pos*vec2(.013,.003)-vec2(0.,weather_time*.017)).r;
  float shine=smoothstep(.38,.72,film);
  float water;
  if (statue>1.5) {
   vec2 path=stone_pos*vec2(1.05,.55)+vec2(1.8*(film-.5),0.);
   float rivulet=statue_runoff(path)+.56*statue_runoff(path*vec2(.81,1.18)+vec2(31.,18.));
   water=lip*(.055+.13*shine)+rivulet*(.29+.14*shine);
  } else {
   water=lip*(.055+.16*shine)+surface_drop(stone_pos,lip)*(.20+.10*shine);
  }
  vec3 wet_stone=COLOR.rgb*vec3(.81,.85,.91)+vec3(.7,.86,1.)*(water+.022*shine);
  COLOR.rgb=mix(COLOR.rgb,wet_stone,weather_strength);
  }
 }
 if (actor>0.5 || dialogue>0.5) {
  float scale = min(1.0/(SCREEN_PIXEL_SIZE.x*1600.0),1.0/(SCREEN_PIXEL_SIZE.y*900.0));
  vec2 canvas = (SCREEN_UV-0.5)/SCREEN_PIXEL_SIZE/scale+vec2(800.0,450.0);
  if (dialogue>0.5) {
   float x = (canvas.x-273.0)/250.0;
   COLOR.a *= 1.0-smoothstep(668.0,894.0,canvas.y+86.0*x*x);
  } else {
   vec2 pos = (canvas-vec2(wall_x,wall_y))/1.14;
   // Use the same screen-space silhouette for the chapel and the impact light.
   vec2 dx = dFdx(UV)*scale;
   vec2 dy = dFdy(UV)*scale*sign(dFdy(SCREEN_UV.y));
   vec3 paint = COLOR.rgb;
   vec3 result = paint*vec3(0.83,0.84,0.89);
   for (int i=0;i<5;i++) {
    vec2 delta = sources[i]-pos;
    bool fire = i==3;
    float energy = 1.0-smoothstep(fire ? 20.0 : 55.0,fire ? 235.0 : 318.0,abs(delta.x));
    if (energy<=0.0) continue;
    vec2 dir = normalize(vec2(delta.x,delta.y*0.52-0.01));
    vec2 step_uv = dx*dir.x+dy*dir.y;
    float rim = 1.0-texture(TEXTURE,UV+step_uv*2.0).a;
    float wrap = 1.0-texture(TEXTURE,UV+step_uv*7.0).a;
    vec3 color = fire ? vec3(1.0,0.54,0.22) : vec3(0.74,0.86,1.0);
    float falloff = fire ? candle_pulse*(1.0-smoothstep(45.0,220.0,abs(delta.y))) : 1.0-smoothstep(340.0,510.0,abs(delta.y));
    result += color*energy*falloff*(paint*(fire ? 0.53 : 0.32)+(1.0-eva)*(0.16*rim+0.055*wrap));
   }
   // Single diffuse bounce from the paving. Trace down and towards
   // the hearth, then evaluate the incident light at the intersection.
   float height = contact_y()-canvas.y;
   if (height>0.0 && height<265.0 && COLOR.a>0.05) {
    float slope = clamp((fire_x-canvas.x)/300.0,-0.55,0.55);
    float ground_x = canvas.x+slope*height;
    float warmth = candle_pulse*(1.0-smoothstep(32.0,245.0,abs(ground_x-fire_x)));
    vec3 bounce = mix(vec3(0.92,0.89,0.82),vec3(0.37,0.52,0.82),twilight)*0.065;
    bounce += vec3(0.23,0.103,0.04)*warmth;
    float exposed = 1.0-texture(TEXTURE,UV+2.5*(dy+dx*slope)).a;
    float fade = 1.0-smoothstep(24.0,265.0,height);
    result += bounce*fade*(paint+0.48*smoothstep(0.3,0.65,exposed));
   }
   // Evitar que el contraluz de sala dibuje un segundo borde sobre el metal.
   if (rival==5.) result=mix(paint,result,.62);
   if (weather!=0 && COLOR.a>.01) {
    float top = 1.0-texture(TEXTURE,edge_uv-dy*2.2).a;
    float glint=0.;
    if (weather==1 || weather==4 || weather==6) {
     // El relieve interior también recoge luz en los brazos y pliegues.
     vec4 adjacent=texture(TEXTURE,edge_uv-dx*1.6-dy*1.2);
     float ridge=texture(TEXTURE,edge_uv).g-adjacent.g;
     glint=max((1.-adjacent.a)*.65,smoothstep(.025,.16,ridge));
    }
    result = weather_light(result,pos,top,paint,rain_coord,glint);
   }
   // El borde superior del Ratero recoge también la luz de sala.
   if (rival==1. && size==vec2(1223.,1286.) && UV.y*size.y<365. && COLOR.a>.01) {
    float above=texture(TEXTURE,UV-vec2(0.,9.)*TEXTURE_PIXEL_SIZE).a;
    float exposed=1.-smoothstep(.05,.95,above);
    result=mix(result,min(result,vec3(.17,.14,.14)*paint_tint.rgb),exposed);
   }
   COLOR.rgb = result;
   if (combat_light.z > 0.001) {
    vec2 ray = combat_light.xy-canvas;
    float reach = length(ray);
    vec2 dir = ray/max(reach,1.0);
    vec2 offset = dx*dir.x+dy*dir.y;
    float edge = 1.0-texture(TEXTURE,UV+offset*3.0).a;
    float energy = combat_light.z*(1.0-smoothstep(12.0,224.0,reach));
    COLOR.rgb += combat_tint.rgb*energy*(0.5*edge+0.46*COLOR.rgb+0.075);
   }
  }
 }
 if (ash_data.w>1.5) {
  vec4 pose=texture(TEXTURE,UV);
  vec3 gold=vec3(1.,.78,.41);
  vec3 pearl=vec3(1.,.985,.93);
  if (ash_data.w>2.5) {
   float r=length(ash_data.xy);
   COLOR=vec4(mix(pearl,gold,smoothstep(.18,.72,r)),pose.a*(1.-smoothstep(.22,1.,r)));
  } else {
   float noise=grain(UV*40.)*.065+grain(UV*156.)*.045-.055;
   float d=.16+(.91-UV.y)*.86+noise-ash_data.z;
   vec3 rim=mix(pearl,gold,smoothstep(.0,.046,d));
   COLOR=vec4(mix(rim,pose.rgb,smoothstep(.028,.088,d)),pose.a*smoothstep(-.01,.012,d));
  }
 } else if (ash_data.z >= 0.0) {
  vec2 ash_uv = ash_data.xy;
  float ash_age = ash_data.z;
  float ash_stone = ash_data.w;
  // La orientación del frente se fija en el vértice según la fase.
  vec2 p = ash_uv * vec2(16.0,9.0);
  float powder = 0.22*grain(p) + 0.09*grain(p*3.7) + 0.035*grain(p*13.0);
  float d = (1.0-ash_uv.y)*0.65 + powder - mix(-0.06,1.02,ash_age/0.82);
  if (ash_stone > 0.5) {
   // Conservar los planos de luz de la piel y tallar vetas en el grano local.
   float relief = dot(COLOR.rgb, vec3(0.299,0.587,0.114));
   vec2 cut = ash_uv*vec2(8.0,10.0) + (powder-0.17)*1.6;
   vec2 planes = abs(fract(vec2(cut.x+cut.y*.47,cut.y-cut.x*.33))-.5);
   float seam = min(planes.x,planes.y)+.11*abs(planes.x-planes.y);
   float crack = (1.0-smoothstep(.04,.081,seam))*smoothstep(.10,.21,powder);
   float bevel = smoothstep(.045,.075,seam)*(1.0-smoothstep(.075,.12,seam));
   float grit = grain(p*24.0)-0.5;
   float shade = clamp(.14+.72*relief+.64*(powder-.17)+.105*grit+.15*bevel-.28*crack,.025,.89);
   vec3 rock = mix(vec3(.045,.052,.066),vec3(.85,.86,.88),shade);
   float progress = clamp(ash_age/.105,0.0,1.0);
   float wave = progress*1.16-length(ash_uv-vec2(.5,.46))-.11-(powder-.17)*.72;
   float solid = smoothstep(-.05,.07,wave)*smoothstep(.0,.1,progress);
   float glint = (1.0-smoothstep(.0,.095,abs(wave)))*sin(progress*3.14159);
   float spark = crack*smoothstep(.0,.14,wave)*(1.0-smoothstep(.16,.42,wave))*(1.0-smoothstep(.82,1.,progress));
   COLOR.rgb = mix(COLOR.rgb,rock,solid);
   COLOR.rgb = mix(COLOR.rgb,mix(ash_color,vec3(1.),.38),clamp(.78*glint+spark,0.,1.));
   d = mix(1.0,d,smoothstep(0.105,0.15,ash_age));
   // Solo el borde que se desprende toma el color del rango.
   COLOR.rgb = mix(ash_color,COLOR.rgb,smoothstep(0.0,0.034,d));
  } else {
   float rim = 1.0-smoothstep(0.0,0.046,abs(d));
   vec3 coal = mix(ash_color*0.075,COLOR.rgb,smoothstep(0.012,0.061,d));
   vec3 fire = mix(ash_color,mix(ash_color,vec3(1.0),0.66),rim*rim);
   COLOR.rgb = mix(coal,fire,rim);
  }
  COLOR.a *= smoothstep(-0.015,0.002,d);
 }
 // El cuerpo conserva el contorno incluso en el punto de máxima transparencia.
 if ((mfu_cell.x==6. || mfu_cell.x==-6. || mfu_hair>1.5) && actor>.5 && paint_tint.a<.999) {
  vec2 d=TEXTURE_PIXEL_SIZE*4.;
  float inner=min(texture(TEXTURE,edge_uv+vec2(d.x,0.)).a,texture(TEXTURE,edge_uv-vec2(d.x,0.)).a);
  inner=min(inner,min(texture(TEXTURE,edge_uv+vec2(0.,d.y)).a,texture(TEXTURE,edge_uv-vec2(0.,d.y)).a));
  float rim=1.-inner;
  bool echo=paint_tint.a<.5;
  float veil=echo ? 1. : clamp((1.-paint_tint.a)/.48,0.,1.);
  float light=dot(COLOR.rgb,vec3(.30,.59,.11));
  vec3 pearl=mix(vec3(.48,.65,.79),vec3(1.,.985,.93),clamp(rim+light*.65,0.,1.));
  COLOR.rgb=mix(COLOR.rgb,pearl,veil);
  COLOR.a*=echo ? .44+.56*rim : mix(1.,.17+.77*rim,veil)/paint_tint.a;
 }
 // Murciélago de sangre. Suavizar las luces frías sin apagar el granate ni el ojo.
 if (rival==1. && size==vec2(622.,569.) && floor_shadow<.5) {
  float shine=smoothstep(.22,.62,min(COLOR.g,COLOR.b));
  float ivory=smoothstep(.015,.10,COLOR.r-COLOR.b);
  COLOR.rgb*=1.-shine*mix(.40,.16,ivory);
 }
 // Hiladora. Marfil compartido entre el cabello y el cráneo.
 if (soft_ink>2.5 && COLOR.a>.01 && floor_shadow<.5) {
  vec2 q=UV*size-vec2(5.,621.);
  vec3 base=texture(TEXTURE,UV).rgb;
  float l=dot(base,vec3(.299,.587,.114));
  float v=.12*l+.35*smoothstep(.13,.185,l)+.32*smoothstep(.26,.32,l)+.21*smoothstep(.53,.61,l);
  vec3 satin=mix(vec3(.045,.033,.062),vec3(.42,.34,.49),v);
  vec3 bone=mix(vec3(.09,.06,.092),vec3(.86,.78,.71),v);
  vec3 dye=mix(satin,bone,smoothstep(.31,.5,l));
  if (base.r-base.g>.055 && q.y>355. && q.y<551. && q.x>221. && q.x<359. && l<.42)
   dye=mix(vec3(.087,.025,.054),vec3(.46,.13,.21),v);
  // Mantener las sombras originales del cráneo y de cada mechón. La
  // luminancia filtrada de la textura varía con la escala de la cámara.
  float ivory=(1.-smoothstep(165.,208.,q.y))*(1.-smoothstep(360.,393.,q.x));
  vec3 hair=base*vec3(1.,1.02,1.08)+vec3(.015,.012,.026);
  dye=mix(dye,hair,ivory);
  if ((q.x>445. && q.y<265.) || (q.x>328. && q.y<51.)) {
   dye=mix(vec3(.054,.039,.08),vec3(.58,.54,.69),v);
   dye+=vec3(.16,.11,.21)*smoothstep(.59,.65,l);
  }
  // Capelina de luto. Los pliegues convergen en el broche del cuello.
  if (q.x<288. && q.y>157. && q.y<244. && q.x>121.) {
   dye=oracle_fold(dye,q,vec2(262,174),vec2(133,232),24.,8.,vec3(.38,.29,.45));
   dye=oracle_fold(dye,q,vec2(263,174),vec2(197,243),21.,6.,vec3(.42,.34,.49));
   dye=oracle_fold(dye,q,vec2(262,174),vec2(251,233),13.,3.,vec3(.46,.35,.47));
   float clasp=length(q-vec2(260,177));
   if (clasp<10.) dye=clasp>7. ? vec3(.67,.51,.31) : vec3(.23,.05,.13);
  }
  if (q.y>357. && q.x<269.) {
   dye=oracle_fold(dye,q,vec2(245,360),vec2(130,483),22.,-8.,vec3(.43,.34,.49));
   dye=oracle_fold(dye,q,vec2(258,359),vec2(189,545),17.,8.,vec3(.37,.28,.44));
  }
  vec2 socket=q-vec2(342.,123.);
  if (length(socket)<10.) {
   float ember=abs(socket.x)*1.8+abs(socket.y)*.58;
   dye=mix(dye,vec3(.029,.006,.046),1.-smoothstep(5.,10.,length(socket)));
   dye=mix(dye,vec3(1.,.065,.31),1.-smoothstep(1.,5.,ember));
   dye+=vec3(.55,.65,.56)*(1.-smoothstep(.4,2.,ember));
  }
  COLOR.rgb=dye*paint_tint.rgb;
 }
 else if (soft_ink>1.5 && COLOR.a>.01 && floor_shadow<.5) {
  vec2 q=UV*size-vec2(631.,630.);
  vec3 original=texture(TEXTURE,UV).rgb;
  // Recuperar el tono del material a ambos lados de los trazos finos.
  // El alfa de la silueta se conserva incluso en las puntas de los juncos.
  vec3 weights=vec3(.299,.587,.114);
  float source_luma=dot(original,weights);
  float sum=0.;
  float coverage=0.;
  float light=0.;
  for(int i=0;i<8;i++){
   float angle=float(i)*.785398;
   vec2 step_uv=vec2(cos(angle),sin(angle))*TEXTURE_PIXEL_SIZE;
   vec4 near_texel=textureLod(TEXTURE,UV+step_uv*3.2,0.);
   float value=dot(near_texel.rgb,weights);
   sum+=value*near_texel.a;
   coverage+=near_texel.a;
   light=max(light,value*near_texel.a);
  }
  float local=sum/max(.001,coverage);
  float line=1.-smoothstep(.045,.24,source_luma);
  float l=mix(source_luma,local,.40);
  // Tres valores por material, con el color propio del Oráculo.
  float mid=smoothstep(.14,.18,l);
  float high=smoothstep(.31,.36,l);
  float edge=smoothstep(.055,.15,source_luma-local)*smoothstep(.24,.42,light);
  float v=.12*l+.35*mid+.32*high+.21*edge;
  vec3 graphite=vec3(.425,.419,.406);
  vec3 olive=vec3(.635,.605,.445);
  vec3 peat=mix(vec3(.077,.076,.087),graphite,v);
  vec3 reeds=mix(vec3(.093,.094,.084),olive,v);
  vec3 wine=mix(vec3(.12,.078,.073),vec3(.505,.305,.237),v);
  vec3 ivory=mix(vec3(.155,.134,.119),vec3(.948,.877,.763),v);
  vec3 dye=mix(reeds,peat,smoothstep(222.,280.,q.y+q.x*.10));
  if (q.x<140. || (q.y<147. && q.x<370.)) dye=reeds;
  float fold=q.x+.29*(q.y-254.)+4.*sin(q.y*.057);
  float sash=smoothstep(247.,264.,q.y)*(1.-smoothstep(508.,549.,q.y));
  sash*=smoothstep(177.,185.,fold)*(1.-smoothstep(224.,239.,fold));
  vec3 brass=mix(vec3(.136,.104,.078),vec3(.77,.638,.439),v);
  dye=mix(dye,wine,sash);
  dye=mix(dye,brass,sash*(1.-smoothstep(1.,3.,abs(fold-218.))));
  if (q.y<184. && q.x>365. && q.x<434. && original.r>original.g*1.35) dye=wine;
  float bone=smoothstep(.34,.51,l);
  if (q.x>435. || (q.x>361. && q.y<135.) ||
      (q.x>113. && q.x<182. && q.y>208. && q.y<421.) ||
      (q.x>325. && q.y>373.)) bone=max(bone,smoothstep(.16,.33,l));
  float feet=smoothstep(514.,560.,q.y)*(1.-smoothstep(122.,178.,q.x));
  bone=max(bone,feet*smoothstep(.16,.33,l));
  vec3 pigment=mix(dye,ivory,bone);
  // Mantener la tinta del atlas en las juntas y las fibras a contraluz.
  pigment*=1.-.55*line*smoothstep(.045,.19,local-source_luma);
  float trim=(1.-smoothstep(5.,7.5,coverage))*smoothstep(.09,.26,light);
  pigment=mix(pigment,dye*1.35,trim*.46*mid*(1.-bone));
  if (q.y<260. && q.x<310.) {
   pigment=oracle_fold(pigment,q,vec2(211,144),vec2(98,209),20.,-6.,olive);
   pigment=oracle_fold(pigment,q,vec2(263,106),vec2(149,173),21.,7.,olive);
   pigment=oracle_fold(pigment,q,vec2(264,107),vec2(195,232),17.,8.,olive);
   pigment=oracle_fold(pigment,q,vec2(266,108),vec2(232,246),12.,3.,olive);
   pigment=oracle_fold(pigment,q,vec2(265,108),vec2(302,187),9.,-3.,olive);
   pigment=oracle_fold(pigment,q,vec2(184,151),vec2(62,222),13.,5.,olive);
  } else if (q.y>260. && q.x<115.) {
   pigment=oracle_fold(pigment,q,vec2(110,262),vec2(53,420),11.,5.,olive);
   pigment=oracle_fold(pigment,q,vec2(110,293),vec2(89,438),9.,2.,olive);
  } else if (q.y>310. && q.x<400.) {
   pigment=oracle_fold(pigment,q,vec2(316,362),vec2(192,598),23.,-21.,graphite);
   pigment=oracle_fold(pigment,q,vec2(332,369),vec2(244,574),14.,-10.,graphite);
   pigment=oracle_fold(pigment,q,vec2(283,319),vec2(397,390),10.,-3.,graphite);
   pigment=oracle_fold(pigment,q,vec2(197,400),vec2(158,567),14.,-6.,graphite);
   pigment=oracle_fold(pigment,q,vec2(209,318),vec2(244,484),9.,-5.,olive);
   pigment=oracle_fold(pigment,q,vec2(221,321),vec2(224,510),8.,2.,olive);
  }
  // Antifaz votivo bajo la raíz de la corona, con un único ojo de ámbar verde.
  vec2 face=q-vec2(403.,95.);
  face.y+=.41*face.x;
  float veil=abs(face.y)+.22*abs(face.x);
  float rim=1.-smoothstep(12.,14.,veil);
  vec3 band=mix(vec3(.091,.080,.075),brass,smoothstep(8.,10.,veil));
  pigment=mix(pigment,band,rim*smoothstep(-29.,-20.,face.x)*(1.-smoothstep(13.,19.,face.x)));
  float pupil=abs(face.x)*.82+abs(face.y)*1.45;
  pigment=mix(pigment,vec3(.83,1.,.51),1.-smoothstep(3.,8.,pupil));
  COLOR.rgb=pigment*paint_tint.rgb;
 }
 else if (soft_ink>.5 && COLOR.a>.01 && floor_shadow<.5) {
  vec3 weights=vec3(.299,.587,.114);
  vec3 base=texture(TEXTURE,UV).rgb;
  float lum=dot(base,weights);
  if (lum<.29) {
   vec3 sum=vec3(0.);
   float weight=0.;
   float edge=0.;
   vec2 radius=TEXTURE_PIXEL_SIZE*clamp(fwidth(UV)*size,vec2(1.),vec2(3.));
   for(int i=0;i<12;i++){
    float angle=float(i)*2.39996;
    vec4 s=textureLod(TEXTURE,UV+vec2(cos(angle),sin(angle))*radius*(1.15+float(i)*.21),0.);
    float k=dot(s.rgb,weights)*s.a;
    sum+=s.rgb*k;
    weight+=k;
    edge=max(edge,1.-s.a);
   }
   vec3 ink=sum/max(.001,weight);
   float contrast=smoothstep(.03,.24,dot(ink,weights)-lum);
   float amt=(1.-smoothstep(.085,.29,lum))*max(edge*.83,contrast*.48);
   vec3 local=clamp(ink*.52+vec3(.055,.05,.05),vec3(.12),vec3(.34));
   COLOR.rgb+=max(local-base,vec3(0.))*amt*paint_tint.rgb;
  }
 }
 if (rival>.5 && min(paint_tint.r,min(paint_tint.g,paint_tint.b))>5.) COLOR.rgb=vec3(1.);
 if (strike_flash && actor>.5 && rival<.5 && dialogue<.5 && floor_shadow<.5) COLOR.rgb=vec3(1.);
 if (book_view && all(equal(paint_tint.rgb,vec3(0.)))) COLOR.rgb=vec3(0.);
}
