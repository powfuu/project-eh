shader_type canvas_item;
#include "res://scripts/background_ao.gdshaderinc"
#include "res://scripts/chapel_detail.gdshaderinc"

varying vec4 light_tint;

void vertex() {
 light_tint = COLOR;
}

void fragment() {
 vec3 base = texture(TEXTURE,UV).rgb;
 vec2 room = max(vec2(0.),min(UV-REGION_RECT.xy,REGION_RECT.xy+REGION_RECT.zw-UV)-TEXTURE_PIXEL_SIZE);
 float ao = soft_occlusion(TEXTURE,UV,min(room,TEXTURE_PIXEL_SIZE*6.),base,false);
 float focus = smoothstep(1.25,2.,room.y/TEXTURE_PIXEL_SIZE.y);
 vec3 branches = chapel_detail(TEXTURE,UV,TEXTURE_PIXEL_SIZE,base,1.65*focus);
 COLOR = light_tint*vec4(branches*(1.-.19*ao),1.);
}
