// Las dos láminas comparten el bosque del acueducto. Prolongar los troncos
// visibles bajo las flores pintadas, sin mover el plano con el viento.
vec3 distant_grove(sampler2D plate, vec2 p, vec3 wood, vec3 crown) {
 vec2 glade;
 float area;
 if (p.x>410. && p.x<665. && p.y<390.) {
  // El claro a la izquierda del árbol contiene dos troncos sin floración.
  glade=vec2(5.+(p.x-410.)*.65,391.+p.y*.55);
  area=smoothstep(410.,435.,p.x)*(1.-smoothstep(591.,665.,p.x));
  float depth=smoothstep(523.,645.,p.x);
  area*=1.-smoothstep(315.-depth*73.,390.-depth*76.,p.y);
  area*=smoothstep(112.,176.,p.y);
 } else if (p.x>688. && p.x<948. && p.y<247.) {
  // Segundo claro, visible entre los arcos del Refugio.
  glade=vec2(416.+(p.x-688.)*.46,378.+p.y*.62);
  area=smoothstep(688.,753.,p.x)*(1.-smoothstep(892.,948.,p.x));
  area*=smoothstep(10.,63.,p.y)*(1.-smoothstep(166.,247.,p.y));
 } else return crown;
 vec3 trees=textureLod(plate,glade/vec2(textureSize(plate,0)),0.).rgb;
 trees*=mix(vec3(.72,.71,.65),vec3(.92,.9,.86),smoothstep(115.,348.,p.y));
 // Conservar la madera y dejar flores en grupos, con claros entre ellos.
 float cluster=textureLod(air_noise,p*.0016,0.).r;
 float keep=smoothstep(.52,.63,.79*cluster+.21*crown.g);
 float opening=area*smoothstep(.26,.46,wood.b)*(1.-keep);
 return mix(crown,trees,opening);
}
