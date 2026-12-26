shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D profile : filter_linear, repeat_disable;
uniform sampler2D noise_field : filter_linear, repeat_enable;
uniform vec4 form;
uniform float variant;

float segment(vec2 point,vec2 a,vec2 b) {
 vec2 axis=b-a;
 return length(point-a-axis*clamp(dot(point-a,axis)/dot(axis,axis),0.,1.));
}

void fragment() {
 vec2 p=UV*540.;
 float top=texture(profile,vec2(UV.x,.5)).r;
 vec4 rock=texture(TEXTURE,UV);
 if (p.y<top || rock.a<.001) discard;
 if (form.x>=3. && p.y>103. && p.y<186.) {
  float hair=199.+min(22.,(p.y-103.)*.40);
  if (p.x<hair && p.x<221.-.52*(p.y-158.)) discard;
 }
 if (form.x==3. && p.x<184. && p.y>359.-.005*(p.x-117.)*(p.x-117.) && p.y<431.-.83*(p.x-92.)) discard;
 if (form.x==4. && p.y>185. && p.y<338.) {
  float fracture=200.+min(41.,(p.y-185.)*.68)-max(0.,p.y-293.)*.92;
  if (p.x<fracture+abs(mod(p.y,23.)-11.5)*.54) discard;
 }
 float seed=variant*.173;
 float grain=texture(noise_field,p*.017+seed).r;
 float patch=texture(noise_field,p*.0016+seed).r;
 float wear=form.x+form.y;
 bool wood=p.x<181. && p.y>447. && rock.r>rock.b+.035;
 if (form.z>0. && p.x<244.) {
  float arm=min(segment(p,vec2(218.,213.),vec2(208.,294.))-16.,
                segment(p,vec2(204.,294.),vec2(138.,344.))-16.);
  arm=min(arm,length((p-vec2(119.,344.))*vec2(.45,1.))-17.);
  float joint=p.y-form.z-.29*(p.x-210.)-abs(mod(p.x,15.)-7.5);
  if (arm<0. && joint>0.) {
   vec3 plane=texture(TEXTURE,(p-vec2(47.,87.))/540.).rgb;
   rock.rgb=mix(plane*.61,rock.rgb,smoothstep(-3.,0.,arm));
   if (joint<6.) rock.rgb=vec3(.58,.54,.56);
  }
 }
 if (top>0. && p.y-top<7.+4.*grain) {
  rock.rgb*=mix(1.48,.67,step(4.+grain*3.,p.y-top));
 }
 // Las grietas se abren en planos distintos de la falda y el pedestal.
 if (wear>=2. && !wood && p.y>166.) {
  vec2 q=vec2(p.x+.42*p.y,p.y-.17*p.x);
  float line=q.x+19.*abs(fract(q.y/71.+seed)-.5)+9.*abs(fract(q.y/25.)-.5);
  float crack=mod(line+seed*82.,153.-8.*wear);
  float width=(.8+.41*wear)*smoothstep(.31,.53,patch);
  if (crack<width) rock.rgb*=.32;
  else if (crack<width*1.6) rock.rgb*=1.33;
  if (wear>5. && grain>.68 && patch>.57) rock.rgb*=.44;
 }
 float age=form.w;
 float shade=dot(rock.rgb,vec3(.3,.57,.13));
 float face=smoothstep(39.,92.,length((p-vec2(264.,117.))*vec2(1.24,.88)));
 float moss=smoothstep(.79-.36*age,.87-.36*age,patch*.88+grain*.12);
 vec3 green=mix(vec3(.16,.18,.12),vec3(.45,.46,.30),smoothstep(.24,.76,grain))*(.49+shade);
 if (!wood) {
  rock.rgb=mix(rock.rgb,green,face*moss*.94);
  for (int i=0;i<13;i++) {
   float n=float(i);
   if (n>=floor(age*13.)) break;
   float origin=61.+mod(n*157.+variant*37.,417.);
   float y=p.y+seed*150.+n*31.;
   float dx=p.x-origin-27.*sin(.018*y+n)-7.*sin(.061*y)-2.*sin(.15*y);
   float end=252.+mod(n*123.+variant*47.,266.);
   float strength=face*(1.-smoothstep(end-30.,end,p.y));
   float thick=(1.5+mod(n,3.)+age*1.3)*(1.-.52*p.y/540.);
   float vine=abs(dx)-thick;
   vec2 leaf=vec2(abs(dx)-6.,mod(y+step(0.,dx)*16.,32.)-16.);
   float edge=min(vine,abs(leaf.x)*.83+abs(leaf.y-.72*leaf.x)*.61-4.3);
   rock.rgb*=1.-.58*strength*(1.-smoothstep(0.,3.4,edge));
   vec3 dye=vine<0. ? vec3(.42,.36,.23) : green*1.27;
   rock.rgb=mix(rock.rgb,dye*(.77+.53*step(dx,0.)),strength*(1.-smoothstep(-.8,.7,edge)));
  }
 }
 COLOR=rock;
}
