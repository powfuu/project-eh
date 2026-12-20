shader_type canvas_item;

varying vec4 paint_tint;
uniform float floor_scroll;
uniform float wall_x;
uniform float wall_y;
uniform float candle_pulse;
uniform vec3 combat_light;
uniform vec4 combat_tint : source_color;
uniform int weather;
uniform float weather_strength;
uniform float weather_time;
uniform sampler2D masonry : source_color, filter_linear, repeat_disable;
uniform sampler2D sky_art : source_color, filter_linear, repeat_disable;
uniform vec2 sources[5];
varying float actor;
varying float dialogue;
varying float travel_piece;
varying float eva;
varying float rival;
varying float hearth;
varying float flask;
varying float ash_age;
varying vec2 ash_uv;
varying float ash_rank;
varying vec3 ash_color;
uniform sampler2D paving_art : source_color, filter_linear, repeat_disable;

void vertex() {
 // The creator already displays the painted travel palette directly.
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
 flask = step(11.9,UV.y);
 UV.y -= flask*12.0;
 hearth = step(7.9,UV.y);
 UV.y -= hearth*8.0;
 travel_piece = step(3.9,UV.y);
 UV.y -= travel_piece*4.0;
 dialogue = step(1.9,UV.y);
 UV.y -= dialogue*2.0;
 actor = step(1.9,UV.x);
 rival = step(5.9,UV.x);
 UV.x -= rival*4.0;
 eva = step(3.9,UV.x);
 UV.x -= (actor+eva)*2.0;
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

vec3 surface(vec3 stone, vec2 p, float screen_x, float light, float ridge) {
 if (weather==0) return stone;
 vec3 dry = stone;
 float t = weather_time;
 float fleck = seed(floor(p*vec2(0.75,1.5)));
 float patchiness = grain(p*vec2(0.009,0.028))*0.72+grain(p*vec2(0.047,0.13))*0.28;
 if (weather==1 || weather==6) {
  bool rain = weather==1;
  float pool = rain ? smoothstep(0.5,0.56,patchiness) : 0.78;
  vec2 cell = p/vec2(69.0,23.0);
  float h = seed(floor(cell));
  float age = fract(t*1.65+h*37.0);
  float d = length(fract(cell)-0.25-0.5*vec2(h,fract(h*13.0)));
  float ripple = rain ? (1.0-smoothstep(0.0,0.04,abs(d-age*0.24)))*(1.0-age) : 0.0;
  float wobble = rain ? sin(p.y*0.73+t*2.7)*1.6+ripple*8.0 : (patchiness-0.5)*7.0;
  float x = (screen_x-wall_x+wobble)/1.14;
  if (x<0.0) x+=1236.0;
  if (x>1672.0) x-=1184.0;
  vec2 coord = vec2(x,728.0-p.y*1.85+wobble);
  vec3 reflected = texture(masonry,coord/vec2(1672,941)).rgb;
  float window = smoothstep(0.08,0.65,reflected.g-reflected.r);
  reflected = mix(reflected,texture(sky_art,vec2(screen_x/1600.0,coord.y/850.0)).rgb,window);
  reflected += vec3(1.0,0.58,0.23)*candle_pulse*(1.0-smoothstep(0.0,48.0,length(coord-vec2(1520,510))));
  stone = mix(stone*(rain ? 0.82 : 1.0),reflected*vec3(0.74,0.87,1.0),pool*0.49);
  stone += vec3(0.55,0.79,1.0)*(ripple*(0.14+0.38*pool)+ridge*pool*0.12);
  if (!rain) {
   float frost = smoothstep(0.52,0.8,patchiness+fleck*0.11);
   stone += vec3(0.48,0.78,1.0)*(0.09+0.24*frost+0.14*ridge);
  }
 } else if (weather==4) {
  float snow = smoothstep(0.29,0.63,patchiness+fleck*0.06+0.28*exp(-p.y*0.042));
  stone = mix(stone,vec3(0.57,0.64,0.73)+0.085*fleck+0.13*light,snow*0.86);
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
 return max(surface(stone,vec2(world,depth),pixel.x,light,ridge)-0.045*seam,vec3(0.0));
}

vec3 weather_light(vec3 result, vec2 pos, float top, vec3 paint) {
 vec3 dry = result;
 float t = weather_time;
 if (weather==1) {
  float sheen = pow(max(0.0,sin(pos.x*0.32+pos.y*0.08-t*3.8)),12.0);
  result = result*vec3(0.78,0.83,0.91)+vec3(0.6,0.8,1.0)*(top*0.13+sheen*paint.g*0.18);
 } else if (weather==4 || weather==6) {
  result += vec3(0.68,0.84,1.0)*top*(weather==4 ? 0.36 : 0.23);
 } else if (weather==5) {
  result += vec3(1.0,0.36,0.09)*(0.06+0.035*sin(t*4.0+pos.x*0.05))*(1.0+top);
 } else if (weather==7) {
  result += mix(vec3(0.48,0.22,0.95),vec3(0.2,0.76,1.0),0.5+0.5*sin(pos.y*0.04+t))*top*0.34;
 } else {
  result *= 1.0+0.065*sin(t*(weather==3 ? 3.8 : 1.5)-pos.x*0.023);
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

void fragment() {
 vec2 size = round(1.0 / TEXTURE_PIXEL_SIZE);
 // Lower the black point of the masonry without dimming the windows.
 if (size.x == 1672.0 && size.y == 941.0) {
  vec2 pixel = UV*size;
  if (pixel.y >= 728.0) {
   COLOR = paint_tint*vec4(paving(pixel),1.0);
  } else {
   vec3 facade = texture(TEXTURE,UV).rgb;
   float green = max(0.0,facade.g-max(facade.r,facade.b));
   COLOR.a *= 1.0-smoothstep(0.025,0.85,green);
   COLOR.g = min(COLOR.g,max(COLOR.r,COLOR.b)+0.012);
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
 if (sprite && hearth<0.5 && eva<0.5 && travel_piece<0.5 && COLOR.a > 0.01) {
  vec2 dx = vec2(TEXTURE_PIXEL_SIZE.x, 0.0);
  vec2 dy = vec2(0.0, TEXTURE_PIXEL_SIZE.y);
  float edge = min(min(texture(TEXTURE,UV+dx).a,texture(TEXTURE,UV-dx).a),
                   min(texture(TEXTURE,UV+dy).a,texture(TEXTURE,UV-dy).a));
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
}
