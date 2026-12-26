shader_type canvas_item;
render_mode unshaded;

uniform sampler2D opened : hint_screen_texture, repeat_disable, filter_linear;
uniform float progress;
uniform float direction;

void fragment() {
 // La costura divide dos hojas de distinta anchura.
 vec2 p = UV * vec2(1600.0,900.0);
 float side = sign(p.x-1001.0);
 float width = side < 0.0 ? 969.0 : 567.0;
 float x = abs(p.x-1001.0)/width;
 float h = (p.y-450.0)/431.0;
 float t = smoothstep(0.0,1.0,progress);
 float lift = sin(PI*t);
 // La esquina inferior se adelanta y el canto traza un arco al levantarse.
 float angle = PI*t + lift*(0.14*h-0.045*h*h);
 float reach = cos(angle);
 float span = max(abs(reach),0.001);
 float along = clamp(x/span,0.0,1.0);
 float curl = lift*sin(PI*along);
 float paper_x = along-0.064*curl;
 float paper_y = h/(1.0+lift*(0.038*along+0.026*sin(PI*along)));
 vec2 sample_uv = vec2(1001.0+side*width*paper_x,450.0+431.0*paper_y)/vec2(1600.0,900.0);
 // La conversión local evita desplazar la impresión con barras o escalado.
 vec2 scale = SCREEN_PIXEL_SIZE/vec2(dFdx(UV.x),abs(dFdy(UV.y)));
 vec2 offset = (sample_uv-UV)*scale;
 vec3 current = textureLod(opened,SCREEN_UV,0.0).rgb;
 vec3 previous = texture(TEXTURE,UV).rgb;
 vec3 base = side*direction < 0.0 ? previous : current;
 float distance_px = (x-span)*width;
 bool turning = side*direction*reach > 0.0;
 float shadow = turning ? exp(-abs(distance_px)/max(1.0,65.0*lift)) : exp(-x*8.0);
 base *= 1.0-0.76*lift*shadow;
 if (turning && distance_px<1.0 && abs(paper_y)<1.0) {
  vec3 face = reach>0.0 ? texture(TEXTURE,sample_uv).rgb : textureLod(opened,SCREEN_UV+offset,0.0).rgb;
  float gleam = pow(max(0.0,sin(PI*along)),4.0);
  face *= 1.0-lift*(0.47-0.35*gleam);
  face += vec3(0.048,0.046,0.054)*lift*gleam;
  face += vec3(0.25,0.24,0.26)*lift*(1.0-smoothstep(0.0,2.1,abs(distance_px)));
  base = mix(base,face,1.0-smoothstep(-1.0,1.0,distance_px));
 }
 float bounds = 1.0-smoothstep(0.998,1.0,max(x,abs(h)));
 COLOR = vec4(base,bounds*COLOR.a);
}
