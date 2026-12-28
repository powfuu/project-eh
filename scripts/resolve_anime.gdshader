shader_type canvas_item;
render_mode unshaded, blend_disabled;

// Lanczos-2 para reducción exacta 2:1. Agrupar pares del mismo signo
// con el interpolador lineal de la GPU.
void fragment() {
 vec2 dx=vec2(TEXTURE_PIXEL_SIZE.x,0.);
 vec2 dy=vec2(0.,TEXTURE_PIXEL_SIZE.y);
 vec3 filtered=vec3(0.);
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
          -.05080337*(texture(TEXTURE,p-dx*2.67446).rgb+texture(TEXTURE,p+dx*2.67446).rgb);
  filtered+=row*(-.05080337);
 }
 {
  vec2 p=UV+dy*(-2.67446);
  vec3 row=.55080337*(texture(TEXTURE,p-dx*.71151).rgb+texture(TEXTURE,p+dx*.71151).rgb)
          -.05080337*(texture(TEXTURE,p-dx*2.67446).rgb+texture(TEXTURE,p+dx*2.67446).rgb);
  filtered+=row*(-.05080337);
 }
 vec3 base=texture(TEXTURE,UV).rgb;
 COLOR=vec4(base+clamp(filtered-base,vec3(-.055),vec3(.055)),1.);
}
