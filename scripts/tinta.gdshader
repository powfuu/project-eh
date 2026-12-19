shader_type canvas_item;

// Keep authored scenery and Eva's illustrations untouched. Apply ink to
// equipment, articulated character pieces and their recoloured variants.
void fragment() {
 vec2 size = round(1.0 / TEXTURE_PIXEL_SIZE);
 // Lower the black point of the masonry without dimming the windows.
 if (size.x == 1672.0 && size.y == 941.0) {
  vec3 stone = max(COLOR.rgb - vec3(0.055), vec3(0.0));
  COLOR.rgb = stone * vec3(1.015, 1.045, 1.075) + vec3(0.005,0.006,0.009);
 }
 bool sprite = (size.x == 1254.0 || size.x == 1448.0 || size.x == 1269.0 ||
                size.x == 853.0 || size.x == 1122.0 || size.x == 1000.0 ||
                size.x == 2560.0 || size.x == 1920.0 ||
                (size.x == 1024.0 && size.y == 1536.0));
 if (sprite && COLOR.a > 0.01) {
  vec2 dx = vec2(TEXTURE_PIXEL_SIZE.x, 0.0);
  vec2 dy = vec2(0.0, TEXTURE_PIXEL_SIZE.y);
  float edge = min(min(texture(TEXTURE,UV+dx).a,texture(TEXTURE,UV-dx).a),
                   min(texture(TEXTURE,UV+dy).a,texture(TEXTURE,UV-dy).a));
  float lum = dot(COLOR.rgb,vec3(0.299,0.587,0.114));
  float light = smoothstep(0.36,0.44,lum);
  vec3 shade = mix(vec3(0.99,0.94,1.01),vec3(1.05,1.02,0.99),light);
  vec3 paint = COLOR.rgb * shade + vec3(0.025,0.009,0.018)*(1.0-light);
  COLOR.rgb = mix(paint,vec3(0.105,0.05,0.08),0.64*(1.0-smoothstep(0.0,0.65,edge)));
 }
}
