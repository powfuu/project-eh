vec3 cherry_paint(vec2 p, vec3 wind, vec3 forest) {
 // Recuperar el trazo de las copas claras sin trasladar el rosa del atlas.
 float value=dot(forest,vec3(.299,.587,.114));
 vec2 tile=mat2(vec2(.95,.31),vec2(-.31,.95))*p*(5.6/2048.);
 vec2 uv=1.-abs(mod(tile+vec2(.14,.08),2.)-1.);
 float stroke=textureLod(valley_cherry,uv,0.).g;
 // El dibujo se pierde en sombra. Solo las puntas iluminadas llegan a marfil.
 float light=smoothstep(.61,.96,value);
 vec3 base=forest-max(value-.49,0.)*vec3(.55,.58,.64);
 float tips=smoothstep(.56,.94,stroke);
 base+=vec3(.96,.98,1.)*light*(.12*(stroke-.6)+.14*(tips-.34));
 // Racimos independientes sobre la copa fija. El anclaje es el extremo del tallo.
 vec2 row=p;
 row.x+=mod(floor(p.y/56.),2.)*32.;
 vec2 cell=floor(row/vec2(64.,56.));
 float seed=fract(dot(cell,vec2(.61803,.41421)));
 if (fract(seed*13.)<.4) return base;
 vec2 joint=vec2(28.+8.*seed,12.+5.*fract(seed*7.));
 vec2 delta=mod(row,vec2(64.,56.))-joint;
 float phase=wind.x*1.72+seed*6.283;
 float angle=.34*tanh(wind.z*(wind.y*.75+.51*sin(phase)+.17*sin(phase*1.87)));
 vec2 axis=vec2(cos(angle),sin(angle));
 vec2 local=mat2(axis,vec2(-axis.y,axis.x))*delta;
 vec2 offset=local-vec2(0.,14.);
 float radius=length(offset*vec2(.78,1.));
 if (radius<13.) {
  // Recorte del atlas con escala y orientación propias, sin mover el fondo.
  vec2 center=seed<.5 ? vec2(124.,95.) : vec2(213.,137.);
  vec2 point=center+offset*vec2(seed<.33 ? -4. : 4.,4.);
  float detail=textureLod(valley_cherry,point/2048.,0.).g;
  float mask=1.-smoothstep(6.,13.,radius);
  base*=1.+.18*(detail-.65)*mask;
 }
 return base;
}
