shader_type canvas_item;

varying vec4 paint_tint;
varying flat float mfu_hair;
uniform sampler2D mfu_anchors : filter_nearest, repeat_disable;
uniform float mfu_foot_scale;
uniform vec3 mfu_world_shape;
uniform float mfu_damage;
uniform vec3 mfu_preview_shape;
varying flat vec2 mfu_cell;
varying flat float landscape_pass;
uniform float land_scroll;
uniform float land_edge;
uniform bool refuge_edge;
uniform float chapel_edge = 1600.;
uniform int west_profile;
uniform int east_profile;
uniform sampler2D horizons : filter_linear, repeat_disable;
varying flat float floor_shadow;
uniform vec4 shadow_color : source_color = vec4(0.070588,0.058824,0.12549,1.0);
uniform float floor_scroll;
uniform float wall_x;
uniform float wall_y;
uniform float candle_pulse;
uniform vec3 combat_light;
uniform vec4 combat_tint : source_color;
uniform int weather;
uniform float weather_strength;
uniform float weather_time;
uniform float wind_pressure;
uniform float airflow;
uniform float sheet_light;
uniform float fire_x;
uniform float twilight;
uniform sampler2D air_noise : filter_linear, repeat_enable;
uniform sampler2D masonry : source_color, filter_linear, repeat_disable;
uniform sampler2D sky_art : source_color, filter_linear, repeat_disable;
uniform vec2 sources[5];
// Agrupar las marcas de UV para respetar el límite de 16 varyings de GLES3.
varying vec3 actor_flags;
varying vec4 layer_flags;
varying flat float air_pass;
varying float ash_age;
varying vec2 ash_uv;
varying float ash_rank;
varying vec3 ash_color;
uniform sampler2D paving_art : source_color, filter_linear, repeat_disable;

// Bandas de UV de impact_art.gd, separadas de los atlas de personajes.
varying flat vec2 impact_pass;
varying vec2 impact_point;

void vertex() {
 mfu_cell=vec2(-1.);
 // Las capas de impacto ocupan hasta U=33. MFU usa 40–61 en menús y 62–83 en juego.
 if (UV.x>=39.9 && UV.x<83.1) {
  float world=step(61.9,UV.x);
  vec2 tag=vec2(40.+22.*world,0.);
  mfu_cell=floor((UV-tag+.1)*.5);
  UV-=tag+2.*mfu_cell;
  UV.x+=4.*world;
 }
 mfu_hair=float(UV.x>=7.9 && UV.x<9.1);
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
 landscape_pass=float(UV.y < -0.75)+float(UV.y < -2.75)+float(UV.y < -4.75);
 UV.y+=landscape_pass*2.0;
 if (UV.x>=9.9) {
  impact_pass=floor((UV-vec2(9.9,-.1))*.5);
  UV-=vec2(10.,0.)+impact_pass*2.;
 }
 // The creator already displays the painted travel palette directly.
 floor_shadow = float(UV.x < -0.5);
 UV.x += 2.0 * floor_shadow;
 ash_age = -1.0;
 if (UV.y >= 15.9) {
  ash_rank = floor((UV.y-16.0)*0.5);
  UV.y -= 16.0+2.0*ash_rank;
  ash_uv = VERTEX;
  ash_color = COLOR.rgb;
  COLOR.rgb = vec3(1.0);
  ash_age = COLOR.a;
  COLOR.a = 1.0;
 }
 air_pass = step(13.9,UV.y);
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
 actor_flags = vec3(actor, eva, rival);
 layer_flags = vec4(dialogue, travel_piece, hearth, flask);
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
 float alpha = beam*mix(0.18,rays,weather_strength);
 alpha = alpha*(1.0-0.64*twilight)+sheet_light*0.14;
 return vec4(mix(sun,hue,weather_strength),alpha);
}

vec3 surface(vec3 stone, vec2 p, float screen_x, float light, float ridge) {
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
  if (x<0.0) x+=1236.0;
  if (x>1672.0) x-=1184.0;
  vec2 coord = vec2(x,728.0-p.y*1.85+wobble);
  vec3 reflected = texture(masonry,coord/vec2(1672,941)).rgb;
  float window = smoothstep(0.08,0.65,reflected.g-reflected.r);
  reflected = mix(reflected,texture(sky_art,vec2(screen_x/1600.0,coord.y/850.0)).rgb,window);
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
  float drift = 0.55*bank+0.45*patchiness+0.36*exp(-p.y*0.035)-0.51*heat;
  drift -= 0.097*exp(-abs(p.y-51.0)*0.024);
  float snow = smoothstep(0.449,0.486,drift);
  float crest = smoothstep(0.484,0.511,drift);
  vec3 powder = mix(vec3(0.41,0.53,0.64),vec3(0.76,0.83,0.92),smoothstep(0.45,0.68,drift));
  powder += 0.091*crest+0.04*fleck+0.11*light;
  stone = mix(stone,powder,snow*(0.6+0.2*crest));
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

vec3 paving(vec2 pixel) {
 // The contact line sits 51 canvas units below the back wall.
 float depth = (pixel.y-728.0)*344.0/213.0;
 float scale = 1.0+(depth-51.0)*0.00155;
 float world = 800.0+floor_scroll+(pixel.x-800.0)/scale;
 // Compress the distant courses and stagger the joints between repeats.
 float course = depth/(196.0+0.44*depth);
 float tile = fract(world/1320.0+0.37*floor(course*5.0));
 vec2 uv = vec2(tile,course);
 vec2 footprint = vec2(0.0,0.28*fwidth(course));
 vec3 stone = 0.5*(texture(paving_art,uv-footprint).rgb+texture(paving_art,uv+footprint).rgb);
 float lip = texture(paving_art,uv-vec2(0.0,0.0016)).g;
 float ridge = smoothstep(0.024,0.105,stone.g-lip);
 float seam = smoothstep(0.025,0.11,lip-stone.g);
 // Raking light fans out from the three chapel windows.
 float x = ((pixel.x-800.0)/(1.0+depth*0.001)+800.0-wall_x+depth*0.52)/1.14;
 float rays = opening(x,750.0,852.0)+opening(x,878.0,1051.0)+opening(x,1074.0,1174.0);
 float light = rays*smoothstep(0.0,45.0,depth)*(1.0-smoothstep(110.0,340.0,depth));
 float glow = (1.0-smoothstep(0.0,125.0,abs(x-1520.0)))*exp(-depth*0.015);
 // Match the neutral masonry, keeping the window tint in the reflected light.
 float value = dot(stone,vec3(0.299,0.587,0.114));
 stone = mix(vec3(value),stone,0.23)*vec3(1.015,1.0,0.976);
 stone = (stone-0.25)*1.16+0.25;
 stone *= 0.81+0.19*smoothstep(0.0,33.0,depth)-0.16*smoothstep(160.0,330.0,depth);
 stone += vec3(0.89,0.93,1.0)*(light*stone.g*0.28+ridge*(0.065+0.085*light));
 stone += vec3(1.0,0.58,0.26)*glow*(0.092+0.009*sin(TIME*5.2));
 vec2 ground = vec2(pixel.x,depth-51.0);
 vec3 reflection = vec3(1.0,0.48,0.19)*candle_pulse*
     reflected_band(ground,vec2(fire_x,-49.0),ridge);
 if (combat_light.z>0.001) {
  vec2 hit = combat_light.xy-vec2(0.0,contact_y());
  reflection += combat_tint.rgb*combat_light.z*reflected_band(ground,hit,ridge);
 }
 float wet = weather==1 ? weather_strength : 0.0;
 stone = surface(stone,vec2(world,depth),pixel.x,light,ridge);
 stone += reflection*(1.0-seam)*(1.0+wet)*smoothstep(0.0,24.0,depth);
 return max(stone-0.045*seam,vec3(0.0));
}

vec3 weather_light(vec3 result, vec2 pos, float top, vec3 paint) {
 vec3 dry = result;
 float t = weather_time;
 if (weather==1) {
  float sheen = pow(max(0.0,sin(pos.x*0.32+pos.y*0.08-t*3.8)),12.0);
  result = result*vec3(0.78,0.83,0.91)+vec3(0.6,0.8,1.0)*(top*0.13+sheet_light*(top*0.26+0.08)+sheen*paint.g*0.18);
 } else if (weather==4 || weather==6) {
  result += vec3(0.68,0.84,1.0)*top*(weather==4 ? 0.36 : 0.23);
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
// Curved flame silhouettes taper as the hot gases rise.
float flame(vec2 p, float height, float width, float phase, float bend) {
 float h = clamp(p.y/height,0.0,1.0);
 float wave = sin(phase-7.0*h)+0.4*sin(1.7*phase-12.0*h);
 float axis = h*(bend+0.078*wave);
 float radius = width*(1.0-h)*(1.0+0.23*sin(phase-10.0*h));
 return min(radius-abs(p.x-axis),height-p.y);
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

float mfu_arm_distance(vec2 p, vec2 a, vec2 b) {
 vec2 axis=b-a;
 return length(p-a-axis*clamp(dot(p-a,axis)/max(1.,dot(axis,axis)),0.,1.));
}

vec3 mfu_marks(vec3 base, vec2 q, vec2 cheek, float damage, vec2 pixel) {
 float dust=smoothstep(.0,.32,damage);
 float scrape=smoothstep(.20,.54,damage);
 float blood=smoothstep(.48,.78,damage);
 vec2 flank=q-vec2(-7.,38.);
 vec2 shoulder=q-vec2(-32.,-24.);
 float visible=1.;
 float graze=0.;
 if (mfu_cell.x==2. || mfu_cell.x==3.) {
  ivec2 key=ivec2(32+int(mfu_cell.y),textureSize(mfu_anchors,0).y*3/4+int(mfu_cell.x));
  vec4 arm=texelFetch(mfu_anchors,key,0);
  vec2 joint=pixel-cheek+vec2(-19.,40.);
  float cover=min(mfu_arm_distance(pixel,joint,arm.xy),mfu_arm_distance(pixel,arm.xy,arm.zw));
  visible=smoothstep(10.,14.,cover);
  vec2 upper=normalize(arm.xy-joint);
  shoulder=transpose(mat2(vec2(upper.y,-upper.x),upper))*(pixel-joint)-vec2(0.,8.);
  vec2 fore=normalize(arm.zw-arm.xy);
  vec2 local=transpose(mat2(vec2(fore.y,-fore.x),fore))*(pixel-arm.xy)-vec2(0.,25.);
  graze=mfu_scratch(local,5.5,.68,1.15);
  cheek.y+=9.;
 }
 float grit=seed(floor(q*.45));
 float stain=min(length((flank+vec2(4.,4.))*vec2(.65,1.))+16.*(1.-visible),length(shoulder));
 float dirt=1.-smoothstep(5.,14.,stain+grit*5.);
 base=mix(base,base*vec3(.52,.39,.33),dust*dirt*(.32+.52*grit));
 float rub=mfu_scratch(shoulder,10.,.52,1.6);
 rub=max(rub,mfu_scratch(shoulder+vec2(2.,-5.),7.,.43,.9));
 float cut=mfu_scratch(flank,13.,.34,1.55);
 cut=max(cut,mfu_scratch(flank-vec2(4.,5.),7.,.42,.8));
 cut=max(cut*visible,.86*graze);
 cut=max(cut,.84*mfu_scratch(cheek-vec2(11.,1.),5.5,.47,.68));
 vec3 wine=vec3(.42,.075,.105)*paint_tint.rgb;
 base=mix(base,wine,max(.72*dust*rub,.92*scrape*cut));
 vec2 drop=flank-vec2(-3.,4.);
 float spots=min(length(drop*vec2(1.,.52))-2.3,length(flank-vec2(6.,10.))-1.65);
 spots=min(spots,length((q-vec2(9.,10.))*vec2(.85,1.3))-3.6+grit*1.6);
 spots=min(spots,length(q-vec2(15.,5.))-1.55);
 return mix(base,wine*.79,blood*visible*(1.-smoothstep(-.55,.8,spots)));
}

void fragment() {
 float dialogue = layer_flags.x;
 float travel_piece = layer_flags.y;
 float hearth = layer_flags.z;
 float flask = layer_flags.w;
 float actor = actor_flags.x;
 float eva = actor_flags.y;
 float rival = actor_flags.z;
 vec2 size = round(1.0 / TEXTURE_PIXEL_SIZE);
 vec2 edge_uv=UV;
 if (mfu_cell.x>=0.) {
  ivec2 key=ivec2(int(mfu_cell.y),3*int(mfu_cell.x));
  vec4 head=texelFetch(mfu_anchors,key,0);
  vec4 feet=texelFetch(mfu_anchors,key+ivec2(0,1),0);
  vec4 cell=texelFetch(mfu_anchors,key+ivec2(0,2),0);
  vec2 p=UV*size-cell.xy;
  vec3 figure=actor>0.5 ? mfu_world_shape : mfu_preview_shape;
  bool customized=any(notEqual(figure,vec3(0.)));
  bool marked=actor>.5 && mfu_damage>0.;
  vec2 marks=vec2(0.);
  vec2 cheek=vec2(0.);
  if (customized || marked) {
   vec4 torso=texelFetch(mfu_anchors,ivec2(key.x,textureSize(mfu_anchors,0).y*3/4+int(mfu_cell.x)),0);
   mat2 basis=mat2(vec2(torso.w,-torso.z),torso.zw);
   vec2 q=transpose(basis)*(p-torso.xy)/head.z;
   marks=q;
   cheek=transpose(basis)*(p-head.xy)/head.z;
   if (customized) {
   float side=mfu_cell.x==0. ? 0. : 1.;
   if (mfu_cell.x==9.) side=1.-2.*smoothstep(2.,8.,mfu_cell.y);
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
   p-=basis*shift*head.z;
   }
  }
  vec2 skull=p-head.xy;
  float radius=length(skull/head.z+vec2(0.,mfu_cell.x==5. ? 0. : 19.));
  float weight=1.-smoothstep(33.,55.,radius);
  vec2 a=p-feet.xy;
  vec2 b=p-feet.zw;
  // Sumar influencias locales sin duplicar la punta cuando se cruzan los pies.
  vec2 reach=vec2(all(equal(feet.xy,feet.zw)) ? .62 : .8,1.)/head.z;
  vec2 support=1.-smoothstep(vec2(31.),vec2(66.),vec2(length(a*reach),length(b*reach)));
  vec2 foot=(a*support.x+b*support.y)/max(1.,support.x+support.y);
  // Trote, salto y voltereta ya tienen pies de 62 px y cráneo de 60 px a escala de perfil.
  bool compact=mfu_cell.x==2. || mfu_cell.x==4. || mfu_cell.x==5. || mfu_cell.x==6.;
  vec2 head_scale=compact ? vec2(.965,.92) : vec2(head.w);
  if (mfu_cell.x==0.) head_scale=vec2(1.,.98);
  vec2 foot_shift=compact || mfu_cell.x==0. ? vec2(0.) : foot*vec2(1./mfu_foot_scale-1.,.1);
  // El idle lateral ya incorpora las proporciones de cabeza y pies en el PNG.
  vec2 sample_pos=mfu_cell.x==1. ? p : p+skull*(1./head_scale-1.)*weight+foot_shift;
  vec2 coord=cell.xy+clamp(sample_pos,vec2(.5),cell.zw-.5);
  if (customized || mfu_cell.x==6.) edge_uv=coord*TEXTURE_PIXEL_SIZE;
  COLOR=paint_tint*texture(TEXTURE,coord*TEXTURE_PIXEL_SIZE);
  if (marked && COLOR.a>.5 && abs(marks.x)<110. && marks.y<95.) {
   vec2 face=(mfu_cell.x==2. || mfu_cell.x==3.) ? sample_pos-head.xy : cheek;
   COLOR.rgb=mfu_marks(COLOR.rgb,marks,face,mfu_damage,sample_pos);
  }
 }
 // Lower the black point of the masonry without dimming the windows.
 if (landscape_pass>0.5) {
  // Moving light follows the distant terrain. Keep architectural edges still.
  vec2 p=impact_point+vec2(land_scroll,0.);
  float shaft=p.x+0.38*p.y;
  float veil=texture(air_noise,vec2(shaft*0.00094-weather_time*0.014,0.42+weather_time*0.009)).r;
  float sun=smoothstep(0.52,0.57,veil)+0.4*smoothstep(0.68,0.70,veil);
  bool east = landscape_pass>1.5 && landscape_pass<2.5;
  if (landscape_pass>1.5) {
   float border=impact_point.x-land_edge;
   if (!refuge_edge) border+=0.12*(impact_point.y-350.)+52.*(veil-.5);
   float cover=refuge_edge ? step(0.,border) : smoothstep(-8.,8.,border);
   COLOR.a*=east ? cover : 1.-step(8.,border);
  }
  int profile=east ? east_profile : west_profile;
  if (profile>0) {
   vec2 dims=vec2(textureSize(horizons,0));
   float ridge=texture(horizons,(vec2(UV.x*(dims.x-1.),float(profile))+.5)/dims).r;
   float height=profile>=24 ? UV.y : fract(UV.y*2.);
   float haze=profile>=24 ? .018 : .055;
   float light=dot(texture(TEXTURE,UV).rgb,vec3(.299,.587,.114));
   if (ridge>0.) COLOR.a*=smoothstep(-haze,haze,height-ridge+haze*(.65-light));
   sun*=1.-twilight;
  }
  vec3 base=COLOR.rgb;
  float luma=dot(base,vec3(0.299,0.587,0.114));
  vec3 hue=mix(vec3(1.,0.83,0.55),vec3(0.47,0.66,1.),twilight);
  float planes=0.84+0.10*smoothstep(0.21,0.25,luma)+0.10*smoothstep(0.52,0.56,luma);
  vec3 ink=mix(vec3(luma),base,0.79)*planes;
  vec2 d=TEXTURE_PIXEL_SIZE*0.85;
  vec3 around=texture(TEXTURE,UV+d).rgb+texture(TEXTURE,UV-d).rgb;
  vec3 edge=clamp(base*2.-around*paint_tint.rgb,vec3(-0.15),vec3(0.15));
  COLOR.rgb=ink+0.24*edge+hue*sun*(0.025+0.11*luma);
 } else if (mfu_hair>0.5) {
  float value=dot(texture(TEXTURE,UV).rgb,vec3(.299,.587,.114));
  vec3 dye=paint_tint.rgb;
  vec3 shadow=mix(vec3(.026,.019,.045),dye*.43,smoothstep(.03,.12,value));
  vec3 base=mix(shadow,dye,smoothstep(.12,.25,value));
  vec3 shine=mix(dye,vec3(.97,.96,1.),.62);
  COLOR.rgb=mix(base,shine,smoothstep(.27,.72,value));
 } else if (impact_pass.x>=0.) {
  COLOR=impact_pixel(UV,impact_point,paint_tint,impact_pass.x,impact_pass.y*.173);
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
   COLOR = paint_tint*vec4(paving(pixel),1.0);
  } else {
   vec3 facade = texture(TEXTURE,UV).rgb;
   float green = max(0.0,facade.g-max(facade.r,facade.b));
   COLOR.a *= 1.0-smoothstep(0.025,0.85,green);
   COLOR.g = min(COLOR.g,max(COLOR.r,COLOR.b)+0.012);
   if (green < 0.012 && pixel.y < 726.0) {
    vec2 step_uv = TEXTURE_PIXEL_SIZE * 1.35;
    float detail = masonry_detail(facade, texture(TEXTURE, UV + vec2(step_uv.x, 0.0)).rgb)
                 + masonry_detail(facade, texture(TEXTURE, UV - vec2(step_uv.x, 0.0)).rgb)
                 + masonry_detail(facade, texture(TEXTURE, UV + vec2(0.0, step_uv.y)).rgb)
                 + masonry_detail(facade, texture(TEXTURE, UV - vec2(0.0, step_uv.y)).rgb);
    COLOR.rgb += paint_tint.rgb * clamp(detail * 0.21, -0.035, 0.035);
   }
   COLOR.rgb += vec3(0.21,0.29,0.39)*sheet_light*(0.14+facade.r);
   if (weather==4 || weather==6) {
    vec3 above = texture(TEXTURE,UV-vec2(0.0,0.004)).rgb;
    float lip = smoothstep(0.08,0.32,max(facade.r-above.r,above.g-above.r));
   lip *= 0.37+0.62*texture(air_noise,UV*3.0).r;
    COLOR.rgb += vec3(0.42,0.54,0.63)*lip*weather_strength;
   }
  }
  vec3 stone = max(COLOR.rgb - vec3(0.055), vec3(0.0));
  COLOR.rgb = stone * vec3(1.015, 1.045, 1.075) + vec3(0.005,0.006,0.009);
 }
 bool sprite = (size.x == 1254.0 || size.x == 1448.0 || size.x == 1269.0 ||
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
 if (hearth > 0.5) {
  float t = weather_time*5.2;
  vec2 p = vec2(UV.x-0.5,0.76-UV.y);
  p.x -= 0.21*wind_pressure*max(p.y,0.0);
  float body = flame(p,0.62+0.075*sin(t)+0.04*sin(1.8*t),0.205,t,0.12);
  float left = flame(p+vec2(0.13,0.0),0.36+0.08*sin(t*1.3),0.112,t+2.1,0.035);
  float right = flame(p-vec2(0.12,0.0),0.44+0.09*cos(t*1.1),0.115,t+4.0,0.085);
  float d = max(body,max(left,right));
  float aa = max(fwidth(d),0.004);
  float mask = smoothstep(-aa,aa,d)*smoothstep(-0.02,0.065,p.y);
  vec3 fire = mix(vec3(0.85,0.22,0.075),vec3(1.0,0.55,0.13),smoothstep(0.012,0.012+aa,d));
  fire = mix(fire,vec3(1.0,0.88,0.48),smoothstep(0.043,0.043+aa,d-0.10*p.y));
  fire = mix(fire,vec3(1.0,0.97,0.81),smoothstep(0.08,0.08+aa,d-0.18*p.y));
  float logs = COLOR.a*(1.0-smoothstep(0.02,0.11,p.y));
  COLOR = vec4(mix(COLOR.rgb,fire,mask/max(0.001,mask+logs*(1.0-mask))),mask+logs*(1.0-mask));
 }
 if (floor_shadow < 0.5 && sprite && hearth<0.5 && eva<0.5 && travel_piece<0.5 && COLOR.a > 0.01) {
  vec2 dx = vec2(TEXTURE_PIXEL_SIZE.x, 0.0);
  vec2 dy = vec2(0.0, TEXTURE_PIXEL_SIZE.y);
  float edge = min(min(texture(TEXTURE,edge_uv+dx).a,texture(TEXTURE,edge_uv-dx).a),
                   min(texture(TEXTURE,edge_uv+dy).a,texture(TEXTURE,edge_uv-dy).a));
  float lum = dot(COLOR.rgb,vec3(0.299,0.587,0.114));
  float light = smoothstep(0.36,0.44,lum);
  vec3 shade = mix(vec3(0.99,0.94,1.01),vec3(1.05,1.02,0.99),light);
  vec3 paint = COLOR.rgb * shade + vec3(0.025,0.009,0.018)*(1.0-light);
  if (rival > 0.5) {
   // Sombras frías, planos de luz limpios y reflejos reservados al filo.
   float band = 0.115 + 0.19*smoothstep(0.19,0.235,lum) + 0.31*smoothstep(0.4,0.46,lum);
   float accent = smoothstep(0.58,0.79,max(COLOR.r,max(COLOR.g,COLOR.b)));
   vec3 cel = COLOR.rgb*clamp(band/max(lum,0.015),0.68,1.28);
   cel = mix(vec3(0.063,0.047,0.094),cel,smoothstep(0.025,0.12,lum));
   paint = mix(cel,paint,0.18+0.78*accent);
  }
  COLOR.rgb = mix(paint,vec3(0.105,0.05,0.08),0.64*(1.0-smoothstep(0.0,0.65,edge)));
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
   if (weather!=0) {
    float top = 1.0-texture(TEXTURE,UV-dy*2.2).a;
    result = weather_light(result,pos,top,paint);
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
 if (ash_age >= 0.0) {
  vec2 d = ash_uv-vec2(0.5,0.42);
  float wave = 0.1+0.62*abs(length(d)-0.34);
  if (ash_rank<0.5) wave = 0.09+0.43*ash_uv.y;
  else if (ash_rank<1.5) wave = 0.1+0.69*length(d);
  else if (ash_rank<2.5) wave = 0.08+0.47*(1.0-ash_uv.y);
  else if (ash_rank<3.5) wave = 0.08+0.47*abs(d.x+d.y);
  else if (ash_rank<4.5) wave = 0.1+0.46*abs(d.y-d.x);
  else if (ash_rank<5.5) wave = 0.08+0.8*min(abs(d.x),abs(d.y));
  else if (ash_rank<6.5) wave = 0.1+0.78*max(abs(d.x),abs(d.y));
  vec2 local = UV*size;
  float breakup = (grain(local*0.075)-0.5)*0.09+(seed(floor(local*0.34))-0.5)*0.07;
  float edge_time = wave+breakup-ash_age;
  float rim = 1.0-smoothstep(0.0,0.105,abs(edge_time));
  float charge = smoothstep(0.0,0.1,ash_age);
  float relief = clamp(dot(COLOR.rgb,vec3(0.3,0.59,0.11))*1.6,0.0,1.0);
  vec3 imprint = ash_color*(0.30+0.65*relief);
  COLOR.rgb = mix(COLOR.rgb,imprint,charge*0.86);
  COLOR.rgb = mix(COLOR.rgb,ash_color,rim);
  COLOR.a *= smoothstep(-0.02,0.015,edge_time);
 }
 // El cuerpo conserva el contorno incluso en el punto de máxima transparencia.
 if ((mfu_cell.x==6. || mfu_hair>1.5) && actor>.5 && paint_tint.a<.999) {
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
}
