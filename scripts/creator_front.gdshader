shader_type canvas_item;
render_mode unshaded;
uniform sampler2D heads : source_color,filter_linear_mipmap,repeat_disable;
uniform sampler2D mark_mask : filter_linear,repeat_disable;
uniform bool mark_right;
uniform vec4 pigment : source_color;
uniform vec2 eye_origin;
uniform vec2 eye_anchor;
uniform vec4 bounds;
uniform int haircut;
uniform bool roots;
uniform vec4 streak : source_color;
uniform vec4 hair : source_color;
uniform vec4 iris : source_color;
uniform vec4 brow : source_color;
uniform vec3 complexion;
uniform vec4 figure;
uniform vec3 limbs;
uniform vec2 features;
uniform int lineage;
uniform float lip_height;
uniform vec4 bones;
uniform vec3 detail;
uniform bool close_view;
uniform bool dialogue_view;
uniform float idle_lift=0.;
uniform bool lateral_view;
uniform bool fitted;
uniform int garb = 4;
uniform sampler2D travel : source_color,filter_linear_mipmap,repeat_disable;

float band(float distance_to_center,float extent){
 return 1.0-smoothstep(0.0,extent,abs(distance_to_center));
}

float skin_neighbor(vec2 point){
 vec4 sample_color=textureLod(heads,point/vec2(1086.,1448.),0.);
 return smoothstep(.042,.102,sample_color.r-sample_color.g)*smoothstep(.34,.62,sample_color.r)*sample_color.a;
}

varying vec4 portrait_tint;

void vertex(){
 portrait_tint=COLOR;
}

// The profile hand and the bare thigh share one opaque skin layer.
// Follow the painted outline in BaseSaten pixels, including the fingertips.
float profile_hand(vec2 p){
 float y=p.y;
 float left=1065.+4.*(1.-smoothstep(448.,472.,y))
            +.04*max(y-491.,0.)+.31*max(y-509.,0.);
 float right=1099.+.47*clamp(y-448.,0.,16.)
             +3.*smoothstep(464.,480.,y)+1.2*smoothstep(488.,498.,y)
             -.54*clamp(y-500.,0.,9.)-.25*max(y-510.,0.);
 float edge=min(p.x-left,right-p.x);
 float tips=max(4.5-length(p-vec2(1075.,524.)),4.8-length(p-vec2(1081.,532.)));
 tips=max(tips,4.7-length(p-vec2(1089.5,537.)));
 tips=max(tips,4.7-length(p-vec2(1097.5,534.5)));
 float end_y=min(534.,524.+max(0.,(p.x-1074.)*1.14));
 edge=min(edge,max(end_y-y,tips));
 float wrist=y-453.+.23*(p.x-1084.);
 return smoothstep(-1.,1.,min(edge,wrist));
}

// Align the four painted openings to the nape in ViajeAnime pixels.
// The back rim goes behind the neck and the near rim goes in front.
vec4 profile_collar(vec2 point,vec4 throat){
 float shift=vec4(12.,8.,21.,17.)[garb];
 float slope=garb==3 ? .245 : .40;
 float rim=90.+slope*(point.x-1044.);
 float depth=rim-point.y;
 // Fade out the shift above the shoulder plate and down the front seam.
 float front=smoothstep(1040.,1110.,point.x);
 point.x+=shift*(1.-smoothstep(95.+15.*front,138.+48.*front,point.y));
 vec4 cloth=texture(travel,point/vec2(1448.,1086.));
 float skin=throat.a*smoothstep(-.7,.7,depth);
 throat.rgb*=mix(vec3(.59,.43,.40),vec3(1.),smoothstep(0.,6.,depth));
 float under=cloth.a*(1.-skin);
 return vec4((cloth.rgb*under+throat.rgb*skin)/max(.0001,skin+under),skin+under);
}

void fragment(){
 vec2 p=UV*vec2(2222.,3333.);
 // Keep the belt and soles fixed as the shoulders rise.
 p.y-=idle_lift*smoothstep(730.,1540.,p.y);
 // Keep the ribs fixed and raise the waist, easing out before the knees.
 float waist_lift=smoothstep(1030.,1430.,p.y)*(1.-smoothstep(1490.,2180.,p.y));
 p.y+=36.*waist_lift;
 float distance_x=abs(p.x-1128.);
 float arm=smoothstep(190.,245.,distance_x);
 float width=figure.x*band(p.y-1120.,620.);
 width+=mix(figure.y*band(p.y-917.,197.),0.,arm);
 width+=figure.w*band(p.y-1600.,420.)+limbs.y*band(p.y-2000.,470.);
 p.x=1128.+(p.x-1128.)/(1.+width);
 vec2 d=p-eye_anchor;
 vec2 eye=vec2(abs(d.x)-58.,d.y+sign(d.x)*5.);
 float lens=band(eye.x,49.)*band(eye.y,36.);
 p.x-=sign(d.x)*eye.x*bones.y*lens;
 p.y-=(eye.y*(bones.y+features.x)-bones.x*eye.x)*lens;
 p.x-=d.x*bones.z*band(d.y-92.,58.)*band(d.x,150.);
 p.y-=features.y*band(d.x,28.)*band(d.y-55.,28.);
 float brow_zone=band(eye.y+47.,23.)*band(eye.x,49.);
 p.y+=brow_zone*((detail.y+bones.x)*eye.x-detail.z*(eye.y+47.));
 if(lineage!=0 && !lateral_view){
  float chin=smoothstep(56.,122.,d.y)*(1.-smoothstep(134.,171.,d.y));
  p.x-=d.x*bones.z*chin*band(d.x,147.);
  float bridge=band(d.y-53.,32.)*band(d.x,37.);
  if(lineage==2){
   p.y+=10.*chin-6.*bridge;
   p.x-=d.x*(.28*bridge+.21*band(d.y-80.,26.)*band(d.x,63.));
  }else if(lineage==5){
   p.x-=d.x*.48*bridge;
   p.y-=4.*chin;
  }
 }
 vec2 body=(p-vec2(1145.,550.))*.51+vec2(512.,91.);
 if(lateral_view){
  body=(p-vec2(1145.,550.))*.504+vec2(499.,84.);
 }
 // Work in torso coordinates after the general build, between ribs and hips.
 float waist_y=fitted ? (lateral_view ? 441. : 435.) : 410.;
 float waist=band(body.y-waist_y,body.y<waist_y ? 60. : 102.);
 if(waist>0.){
  float offset=body.x-(lateral_view ? 514. : 512.);
  // The profile arm crosses the back. Only move the abdominal contour there.
  float mask=lateral_view ? smoothstep(25.,65.,offset)
                          : 1.-smoothstep(98.,119.,abs(offset));
  body.x-=offset*mask*(1.-1./(1.+figure.z*waist));
 }
 float tone=limbs.z/.126;
 float relief=0.;
 // Follow each painted sleeve in texture pixels, leaving the hand and pauldron fixed.
 if(body.y>220. && body.y<630.){
  float forearm=smoothstep(435.,605.,body.y);
  float elbow=smoothstep(320.,465.,body.y);
  float axis=lateral_view ? 473.-5.*elbow+27.*forearm : 137.+22.*elbow+33.*forearm;
  if(fitted){
   axis=lateral_view ? 480.+24.*forearm : 118.+54.*elbow+38.*forearm;
  }
  float side=lateral_view ? 1. : sign(body.x-512.);
  float local_x=(lateral_view ? body.x : abs(body.x-512.))-axis;
  float radius=mix(38.,24.,forearm);
  float span=smoothstep(220.,305.,body.y)*(1.-smoothstep(545.,630.,body.y));
  float weight=1.-smoothstep(1.25,2.1,abs(local_x)/radius);
  // Keep the inner sleeve seam against the bodice in the frontal view.
  float pivot=lateral_view ? 0. : -radius*.65*(1.-elbow);
  float stretch=1.+limbs.x*span*(1.-.25*forearm);
  float flex=band(body.y-316.,96.)+.56*band(body.y-489.,104.);
  stretch+=tone*.18*flex;
  float u=local_x/radius;
  relief=flex*(.12*band(u+.23,.62)-.21*band(u-.48,.42));
  body.x-=side*(local_x-pivot)*(1.-1./stretch)*weight;
 }
 // Keep the skirt fixed and taper each muscle before the knee and ankle.
 if(body.y>(fitted ? 640. : 1162.) && body.y<1290.){
  float thigh=band(body.y-785.,145.);
  float calf=band(body.y-1090.,188.);
  float flex=fitted ? thigh+.78*calf : .45*band(body.y-1226.,64.);
  float axis=lateral_view ? mix(512.,452.,smoothstep(755.,1080.,body.y))
                          : mix(83.,120.,smoothstep(810.,1100.,body.y));
  float x=(lateral_view ? body.x : abs(body.x-512.))-axis;
  float radius=lateral_view ? mix(82.,55.,calf) : mix(68.,51.,calf);
  float u=x/radius;
  float weight=1.-smoothstep(.98,1.35,abs(u));
  body.x-=(lateral_view ? 1. : sign(body.x-512.))*x*weight*flex*tone*.108;
  relief=flex*(.105*band(u+.19,.65)-.18*band(u-.47,.38));
 }
 // Narrow the throat below the jaw, easing back to the original collar seam.
 if(!lateral_view && body.y<132.){
  float offset=body.x-512.;
  float taper=band(body.y-100.,32.)*(1.-smoothstep(31.,46.,abs(offset)));
  body.x+=offset*.22*taper;
 }
 float lateral=abs(body.x-512.);
 vec4 c=vec4(0.);
 vec2 cloth_uv=vec2(0.);
 if(fitted){
  vec2 point=lateral_view ? vec2(1075.,59.)+(body-vec2(499.,84.))*vec2(.69,.6951)
                          : vec2(361.,61.)+(body-vec2(512.,91.))*vec2(.686,.6917);
  // Only the skin samples the extended throat above the collar.
  cloth_uv=point/vec2(1448.,1086.);
  if(lateral_view && point.y<124.){
   // Fit the painted throat to the profile, keeping the nape anchored.
   // Extend clean skin above the painted rim to overlap the portrait.
   point.y=max(point.y,78.);
   float join=garb<4 ? 1.-smoothstep(80.,124.,point.y) : 1.-smoothstep(102.,156.,body.y);
   float nape=1.-smoothstep(473.,485.,body.x);
   // The three close-cropped profiles expose a wider nape.
   float back=haircut>=8 ? 18. : 12.;
   point.x+=.69*(.50*max(body.x-470.,0.)-2.+back*nape)*join;
  }
  if(!lateral_view && lateral<39. && body.y<115.){
   point.y=max(point.y,76.);
  }
  if(lateral_view && garb==2 && point.y>436. && point.y<550.){
   point.x-=10.;
  }
  c=texture(TEXTURE,point/vec2(1448.,1086.));
  c.a*=smoothstep(62.,74.,body.y);
 }else if(!lateral_view && body.y<113. && lateral<35.){
  // Sample below the painted rim without stretching its bright edge.
  float edge=1.-smoothstep(30.,32.,lateral);
  float blend=smoothstep(104.,113.,body.y);
  float source_y=mix(109.+.12*(body.y-100.),body.y,blend);
  c=texture(TEXTURE,vec2(body.x,source_y)/vec2(1024.,1536.));
  c.a*=smoothstep(59.,67.,body.y)*mix(edge,1.,blend);
 }else if(body.y>=(lateral_view ? 80. : 89.)){
  c=texture(TEXTURE,body/vec2(1024.,1536.));
 }
 // Follow the inner seams of the standing collar and the curved neckline.
 float neck_width=mix(30.,19.,smoothstep(128.,137.,body.y));
 neck_width-=16.*clamp((body.y-137.)/47.,0.,1.);
 float neck=1.-smoothstep(neck_width-1.,neck_width+1.,lateral);
 float chest=smoothstep(183.,186.,body.y-.44*lateral)
  *(1.-smoothstep(260.,263.,body.y+.004*lateral*lateral))
  *(1.-smoothstep(73.,77.,lateral));
 float skin=max(neck*(1.-smoothstep(184.,188.,body.y)),chest);
 if((body.y>617. && body.y<762. && lateral>165.) || body.y>1162.){skin=1.;}
 if(lateral_view){
  // Blend exposed skin before the portrait ends. Keep the tunic edge crisp.
  float seam=107.+.002*(body.x-448.)*(body.x-448.);
  c.a*=fitted ? smoothstep(82.,104.,body.y) : smoothstep(seam-.3,seam+.5,body.y);
  skin=((body.y>620. && body.y<768. && lateral<36.) || body.y>1160.) ? 1. : 0.;
  if(!fitted && body.y>186. && body.y<250.){
   // Follow the slanted opening so skin dye stays off the tan collar and trim.
   float edge=max(537.,544.-.4*(body.y-190.));
   skin=smoothstep(edge-1.,edge+1.,body.x)*smoothstep(.50,.65,c.g);
  }
 }
 if(fitted){skin=smoothstep(.22,.46,c.g);}
 float warm=smoothstep(.03,.13,c.r-c.b)*smoothstep(.38,.62,c.r);
 // Normalize the painted midtones to the same skin swatch before tinting.
 vec3 swatch=complexion*vec3(255.,209.,171.);
 vec3 body_base=lateral_view ? vec3(247.,198.,172.) : vec3(248.,200.,173.);
 vec3 body_tint=fitted ? swatch/body_base : complexion;
 if(!fitted && !lateral_view && body.y<265.){
  // The tunic has a cooler painted skin base than the satin layer.
  // Follow the painted skin up to the collar instead of clipping it at the V.
  float opening=1.-smoothstep(76.,80.,lateral);
  float flesh=smoothstep(.035,.095,c.r-c.g)*smoothstep(.38,.62,c.r);
  skin=max(skin,opening*flesh);
  body_tint=swatch/vec3(249.,222.,200.);
 }
 if(lateral_view && fitted && body.y<186.){
  // Match AnimeProfile.portrait at the jaw and taper into the shoulder.
  float fade=1.-smoothstep(104.,186.,body.y);
  body_tint=mix(body_tint,swatch/vec3(250.,200.,175.),fade);
  float jaw=smoothstep(487.,515.,body.x)*(1.-smoothstep(93.,136.,body.y));
  body_tint*=1.-.24*jaw;
  skin=max(skin,fade);
  warm=max(warm,fade*smoothstep(.12,.38,c.r));
 }
 c.rgb*=mix(vec3(1.),body_tint,skin*warm);
 if(garb<4){
  vec2 atlas=cloth_uv*vec2(724.,543.);
  vec4 cloth=(lateral_view && atlas.y<93.) ? profile_collar(atlas*2.,c) : texture(travel,cloth_uv);
  if(lateral_view ? atlas.x<489. : atlas.x>277.){cloth=vec4(0.);}
  // The profile already includes the throat inside the collar.
  float exposed=lateral_view ? 0. : 1.-smoothstep(55.,70.,atlas.y);
  if(atlas.y>219. && atlas.y<275.){
   if(lateral_view && atlas.x>528. && atlas.x<563.){
    vec2 hand_pixel=atlas*2.-vec2(garb==2 ? 10. : 0.,0.);
    float hand=profile_hand(hand_pixel);
    cloth=mix(cloth,vec4(c.rgb,1.),hand*c.a);
   }else if(!lateral_view && abs(atlas.x-180.5)>59.){exposed=1.;}
  }
  float under=c.a*exposed*(1.-cloth.a);
  c=vec4((cloth.rgb*cloth.a+c.rgb*under)/max(.0001,cloth.a+under),cloth.a+under);
 }
 if(!lateral_view){
  float jaw_depth=body.y-(eye_anchor.y-442.)*.51+.49*(sqrt(lateral*lateral+64.)-8.);
  float contact=1.-smoothstep(106.,114.,jaw_depth);
  float shade=1.-smoothstep(105.,132.,jaw_depth);
  float side_shade=smoothstep(12.,30.,lateral)*band(body.y-118.,28.);
  float shadow=neck*(.52*contact+.35*shade+.13*side_shade);
  c.rgb*=mix(vec3(1.),vec3(.78,.60,.55),shadow);
  vec2 q=eye_origin+(p-eye_anchor)/1.40;
  // Exclude adjacent crowns without clipping the long locks on either side.
  bool neighbor=(haircut==5 && q.y>=760. && q.x<970.) ||
                (haircut==6 && q.y>=1108. && q.x>125. && q.x<255.) ||
                (haircut==8 && q.y<798. && q.x>=970.) ||
                (haircut==9 && q.y<1130. && abs(q.x-eye_origin.x)>70.);
  if(!neighbor && all(greaterThan(q,bounds.xy)) && all(lessThan(q,bounds.zw))){
   vec4 layer=texture(heads,q/vec2(1086.,1448.));
   // Replace the closed lip seam below the open mouth, before skin tint.
   // Work in atlas space so the jaw and nose sliders cannot expose it again.
   if(lineage==2 || lineage==3 || lineage==5){
    vec2 lip=q-eye_origin-vec2(1.,lip_height);
    if(abs(lip.y)<7. && abs(lip.x)<28.){
     vec2 cheek=eye_origin+vec2(sign(lip.x+0.001)*28.,lip.y+lip_height);
     float seam=(1.-smoothstep(4.,7.,abs(lip.y)))*(1.-smoothstep(23.,28.,abs(lip.x)));
     layer.rgb=mix(layer.rgb,textureLod(heads,cheek/vec2(1086.,1448.),0.).rgb,seam);
    }
   }
   vec3 base=layer.rgb;
   float flesh=smoothstep(.018,.105,base.r-base.b)*smoothstep(.25,.55,base.r);
   float socket=1.-smoothstep(.72,1.12,length(eye/vec2(45.,23.)));
   float sclera=smoothstep(.56,.85,base.g)*(1.-smoothstep(.02,.12,base.r-base.b));
   float exposed=flesh*(1.-socket*sclera);
   vec3 dyed=base*mix(vec3(1.),swatch/vec3(250.,227.,208.),exposed);
   // Preserve the warm ink along the jaw, ears and fringe when lifting dark hair.
   float ink=smoothstep(.031,.077,base.r-base.g);
   float coverage=smoothstep(.045,.105,base.g)*smoothstep(.80,.97,layer.a);
   float strands=(1.-smoothstep(.42,.58,base.g))*(1.-flesh)*(1.-socket);
   // Antialiasing can give the outline the same luminance as a strand.
   float boundary=0.;
   if(abs(d.x)<156. && d.y> -115. && d.y<165.){
    boundary=max(skin_neighbor(q+vec2(1.35,0.)),skin_neighbor(q-vec2(1.35,0.)));
    boundary=max(boundary,max(skin_neighbor(q+vec2(0.,1.35)),skin_neighbor(q-vec2(0.,1.35))));
   }
   strands*=coverage*(1.-ink)*(1.-boundary);
   strands*=1.-smoothstep(94.,128.,d.y)*band(d.x,85.);
   vec3 locks=base;
   if(hair.a>.5){
    locks=mix(hair.rgb*.13,hair.rgb,smoothstep(.02,.185,base.g));
    locks=mix(locks,mix(hair.rgb,vec3(1.),.45),smoothstep(.17,.5,base.g));
   }
   locks*=1.+detail.x*smoothstep(.09,.34,base.g);
   float highlight=smoothstep(.115,.245,base.g)*streak.a;
   if(roots){
    float radius=length((q-eye_origin+vec2(0.,151.))*vec2(.82,1.));
    float weight=(1.-smoothstep(32.,134.,radius))*streak.a;
    vec3 root_color=mix(streak.rgb*.13,streak.rgb,smoothstep(.02,.185,base.g));
    root_color=mix(root_color,mix(streak.rgb,vec3(1.),.45),smoothstep(.17,.5,base.g));
    locks=mix(locks,root_color,weight);
   }else{
    locks=mix(locks,mix(streak.rgb,vec3(1.),.24*smoothstep(.27,.5,base.g)),highlight);
   }
   dyed=mix(dyed,locks,strands);
   float eyebrow=brow_zone*smoothstep(.025,.10,base.r-base.b)*(1.-smoothstep(.19,.36,base.g));
   dyed=mix(dyed,brow.rgb*(.42+base.g),brow.a*eyebrow*coverage*(1.-.75*boundary)*(1.-smoothstep(.04,.10,abs(base.g-base.b))));
   float pupil=socket*smoothstep(.006,.045,min(base.g,base.b)-base.r);
   vec3 lens_color=mix(iris.rgb*min(1.35,base.g*1.35),vec3(1.),smoothstep(.76,1.,base.g));
   dyed=mix(dyed,lens_color,iris.a*pupil);
   if(lineage==2 || lineage==3 || lineage==4){
    // Retain the painted rim, reflections and selected iris hue.
    vec2 pupil_xy=eye/1.4;
    float glint=smoothstep(.72,.96,base.g);
    vec3 gleam=mix(iris.rgb*(.54+base.g),vec3(1.),glint);
    if(lineage==4){
     gleam=mix(gleam,vec3(.76,.97,1.),.38);
    }else{
     float slit=abs(pupil_xy.x)+.20*abs(pupil_xy.y);
     gleam=mix(vec3(.08,.035,.075),gleam,smoothstep(1.3,3.8,slit)+glint*.25);
     vec3 white=lineage==3 ? vec3(.16,.065,.115) : vec3(.98,.85,.46);
     dyed=mix(dyed,white,socket*sclera*(1.-pupil)*(1.-glint*.18));
    }
    dyed=mix(dyed,gleam,pupil);
   }
   if(pigment.a>0.){
    vec2 mark_offset=vec2(mark_right ? -d.x : d.x,d.y);
    vec2 uv_mark=((mark_offset-vec2(-58.,5.))/3.1+vec2(44.,35.))/vec2(72.,80.);
    float mask=texture(mark_mask,uv_mark).a;
    float cheek=1.-smoothstep(.83,1.,length((d-vec2(0.,6.))/vec2(96.,123.)));
    dyed=mix(dyed,pigment.rgb,pigment.a*mask*cheek*exposed*(1.-socket)*smoothstep(.7,.98,layer.a));
   }
   float alpha=layer.a+c.a*(1.-layer.a);
   c=vec4(mix(c.rgb*c.a,dyed,layer.a)/max(alpha,.00001),alpha);
  }
 }
 c.rgb*=1.+tone*relief;
 if(close_view){c.a*=1.-smoothstep(863.,1000.,p.y);}

 if(dialogue_view){
  float scale=min(1./(SCREEN_PIXEL_SIZE.x*1600.),1./(SCREEN_PIXEL_SIZE.y*900.));
  vec2 canvas=(SCREEN_UV-.5)/SCREEN_PIXEL_SIZE/scale+vec2(800.,450.);
  float x=(canvas.x-273.)/250.;
  c.a*=1.-smoothstep(668.,894.,canvas.y+86.*x*x);
 }
 COLOR=c*portrait_tint;
}
