shader_type canvas_item;
render_mode unshaded, blend_disabled;

// Lanczos-2 para reducción exacta 2:1. Agrupar pares del mismo signo
// con el interpolador lineal de la GPU.
void fragment() {
 vec2 dx=vec2(TEXTURE_PIXEL_SIZE.x,0.);
 vec2 dy=vec2(0.,TEXTURE_PIXEL_SIZE.y);
 vec3 filtered=vec3(0.);
 vec2 corner=TEXTURE_PIXEL_SIZE*2.67446;
 vec3 nw=texture(TEXTURE,UV-corner).rgb;
 vec3 ne=texture(TEXTURE,UV+vec2(corner.x,-corner.y)).rgb;
 vec3 sw=texture(TEXTURE,UV+vec2(-corner.x,corner.y)).rgb;
 vec3 se=texture(TEXTURE,UV+corner).rgb;
 {
  vec2 p=UV+dy*(0.71151);
  vec3 row=.55080337*(texture(TEXTURE,p-dx*.71151).rgb+texture(TEXTURE,p+dx*.71151).rgb)
          -.05080337*(texture(TEXTURE,p-dx*2.67446).rgb+texture(TEXTURE,p+dx*2.67446).rgb);
  filtered+=row*(.55080337);
 }
 {
  vec2 p=UV+dy*(-0.71151);
  vec3 row=.55080337*(texture(TEXTURE,p-dx*.71151).rgb+texture(TEXTURE,p+dx*.71151).rgb)
          -.05080337*(texture(TEXTURE,p-dx*2.67446).rgb+texture(TEXTURE,p+dx*2.67446).rgb);
  filtered+=row*(.55080337);
 }
 {
  vec2 p=UV+dy*(2.67446);
  vec3 row=.55080337*(texture(TEXTURE,p-dx*.71151).rgb+texture(TEXTURE,p+dx*.71151).rgb)
          -.05080337*(sw+se);
  filtered+=row*(-.05080337);
 }
 {
  vec2 p=UV+dy*(-2.67446);
  vec3 row=.55080337*(texture(TEXTURE,p-dx*.71151).rgb+texture(TEXTURE,p+dx*.71151).rgb)
          -.05080337*(nw+ne);
  filtered+=row*(-.05080337);
 }
 vec3 base=texture(TEXTURE,UV).rgb;
 vec3 ink=base+clamp(filtered-base,vec3(-.055),vec3(.055));
 // Reutilizar las esquinas de Lanczos solo en rellenos de muy bajo contraste.
 vec3 high=max(ink,max(max(nw,ne),max(sw,se)));
 vec3 low=min(ink,min(min(nw,ne),min(sw,se)));
 vec3 spread=high-low;
 float contrast=max(spread.r,max(spread.g,spread.b));
 float fill=.72*(1.-smoothstep(.015,.048,contrast));
 COLOR=vec4(mix(ink,(nw+ne+sw+se)*.25,fill),1.);
}
