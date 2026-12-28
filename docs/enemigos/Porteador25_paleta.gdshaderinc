// Muestra de color para el bestiario. Funciones de referencia, fuera de la escena de juego.
// En el Porteador se parte del texel original del atlas Cripta_corte antes de la luz.
// En el Prior y el Homúnculo se parte del color de sala tras el sombreado de la figura.
// El tinte acompaña los vértices en todo el recorrido de la pose.
float cord(vec2 p, vec2 a, vec2 b, float thick) {
 vec2 axis=b-a;
 float t=clamp(dot(p-a,axis)/dot(axis,axis),0.,1.);
 return 1.-smoothstep(thick-2.,thick+2.,length(p-a-axis*t));
}
vec3 porter_ink(vec3 source, vec2 p) {
 vec3 c=255.*source;
 float light=dot(c,vec3(.30,.59,.11));
 float line=smoothstep(25.,48.,light);
 vec3 wool=mix(vec3(27.,27.,34.),vec3(57.,75.,79.),smoothstep(27.,64.,light));
 wool+=vec3(.80,.98,1.)*max(0.,light-64.);
 vec3 leather=c*vec3(1.13,.97,.81);
 vec3 strap=c*vec3(1.09,1.02,.86);
 vec3 flesh=mix(vec3(67.,60.,46.),vec3(170.,158.,121.),smoothstep(52.,136.,light));
 flesh+=vec3(.98,.94,1.)*max(0.,light-136.);
 vec3 brass=mix(vec3(48.,32.,26.),vec3(126.,89.,56.),smoothstep(29.,103.,light));
 brass=mix(brass,vec3(189.,144.,91.),smoothstep(100.,140.,light));
 brass=mix(brass,vec3(248.,211.,162.),smoothstep(144.,212.,light));
 vec3 rag=c*vec3(1.34,.85,.89);
 float pack=1.-smoothstep(171.,193.,p.x);
 pack=max(pack,1.-smoothstep(301.,317.,p.x+.54*(p.y-174.)));
 pack*=1.-smoothstep(166.,178.,p.y);
 pack=max(pack,(1.-smoothstep(190.,205.,p.x))*(1.-smoothstep(275.,302.,p.y)));
 pack=max(pack,(1.-smoothstep(151.,175.,p.x))*(1.-smoothstep(387.,424.,p.y)));
 pack=max(pack,cord(p,vec2(247.,76.),vec2(341.,124.),25.));
 pack=max(pack,cord(p,vec2(267.,64.),vec2(338.,119.),27.));
 float boot=step(320.,p.x)*smoothstep(497.,515.,p.y);
 boot=max(boot,(1.-smoothstep(118.,144.,p.x))*smoothstep(509.,532.,p.y));
 float bag=cord(p,vec2(243.,345.),vec2(231.,368.),24.);
 float belt=max(cord(p,vec2(216.,299.),vec2(252.,314.),10.),cord(p,vec2(252.,314.),vec2(348.,235.),10.));
 belt=max(belt,cord(p,vec2(224.,320.),vec2(277.,321.),6.));
 float knot=max(cord(p,vec2(270.,162.),vec2(310.,183.),10.),cord(p,vec2(310.,183.),vec2(329.,241.),9.));
 float wrap=max(cord(p,vec2(155.,382.),vec2(147.,415.),17.),cord(p,vec2(383.,519.),vec2(373.,536.),16.));
 float arm=cord(p,vec2(261.,242.),vec2(193.,286.),14.);
 arm=max(arm,cord(p,vec2(193.,286.),vec2(158.,373.),14.));
 arm=max(arm,cord(p,vec2(354.,293.),vec2(365.,320.),13.));
 arm=max(arm,cord(p,vec2(365.,320.),vec2(424.,301.),17.));
 arm=max(arm,cord(p,vec2(474.,301.),vec2(489.,293.),16.));
 arm=max(arm,cord(p,vec2(131.,447.),vec2(158.,448.),39.));
 float leg=cord(p,vec2(203.,490.),vec2(117.,526.),19.);
 leg=max(leg,cord(p,vec2(370.,412.),vec2(410.,436.),17.));
 leg=max(leg,cord(p,vec2(410.,436.),vec2(380.,506.),17.));
 float face=cord(p,vec2(417.,195.),vec2(409.,218.),20.);
 float brass_area=max(cord(p,vec2(566.,259.),vec2(591.,253.),55.),cord(p,vec2(527.,272.),vec2(528.,279.),22.));
 brass_area=max(brass_area,cord(p,vec2(122.,92.),vec2(126.,165.),65.));
 brass_area=max(brass_area,cord(p,vec2(78.,264.),vec2(80.,275.),28.));
 brass_area=max(brass_area,cord(p,vec2(259.,138.),vec2(260.,161.),28.));
 brass_area=max(brass_area,cord(p,vec2(137.,301.),vec2(133.,346.),20.));
 float wood=max(pack,max(bag,max(boot,belt)));
 wood=max(wood,smoothstep(415.,431.,p.x)*smoothstep(250.,266.,p.y));
 vec3 base=mix(wool,leather,wood);
 base=mix(base,strap,max(knot,smoothstep(4.,12.,c.g-c.b)*smoothstep(68.,100.,light)));
 base=mix(base,brass,brass_area);
 float skin=max(arm,leg)*smoothstep(0.,6.,(c.g-c.b)-.6*(c.r-c.g)+5.);
 base=mix(base,flesh,skin);
 base=mix(base,strap,wrap);
 base=mix(base,c+vec3(48.,41.,14.),face*smoothstep(52.,130.,light));
 if (p.x<258. && p.y<461.) base=mix(base,rag,smoothstep(13.,29.,c.r-c.g-.85*(c.g-c.b)));
 if (distance(p,vec2(416.,190.))<5.) base=c*vec3(1.14,.92,.72);
 return clamp(mix(c,base,line)/255.,0.,1.);
}

vec3 prior_ink(vec3 moss) {
 float leaf=smoothstep(.03,.24,moss.g-moss.b)*smoothstep(-.03,.026,moss.g-moss.r)*(1.-smoothstep(.19,.32,moss.b));
 return mix(moss*vec3(.85,.84,.83),moss*vec3(.72,.80,.97),leaf);
}

vec3 homunculus_ink(vec3 shell) {
 float ruby=smoothstep(.04,.31,shell.r-shell.b);
 return shell*mix(vec3(.84,.83,.86),vec3(1.),ruby);
}
