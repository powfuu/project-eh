shader_type canvas_item;

uniform vec4 portrait_rect;
uniform bool fitted;
uniform sampler2D undyed : source_color, filter_linear, repeat_disable;
uniform vec2 profile_eye;
uniform vec2 anchor;

void fragment() {
 // Portrait and garment share the creator's 2222 x 3333 reference frame.
 vec2 p = portrait_rect.xy + UV * portrait_rect.zw;
 vec2 body = (p - vec2(1145.,550.)) * .504 + vec2(499.,84.);
 // Blend into BaseSaten below the jaw. The original tunic has its own hard edge.
 float rim = 107. + .002 * (body.x-448.) * (body.x-448.);
 float throat = fitted ? smoothstep(112.,124.,body.y) : smoothstep(rim,rim+1.,body.y);
 // Classify locks before dye so platinum hair and dark skin use the same mask.
 vec2 local = (p-anchor)/1.4;
 if(throat>0.){
  vec2 atlas = (profile_eye+local)/vec2(1086.,1448.);
  vec4 src = textureLod(undyed,atlas,0.);
  float lock = src.a*(1.-smoothstep(.05,.125,src.r-src.b));
  // Exclude the ink along the cropped bottom edge of the painted throat.
  if(local.y>110. && local.x< -49. && local.x> -154.){
   lock *= textureLod(undyed,atlas+vec2(0.,2./1448.),0.).a;
  }
  float jaw = smoothstep(517.,527.,body.x)*(1.-smoothstep(102.,114.,local.y));
  COLOR.a *= 1.-throat*(1.-jaw)*(1.-lock);
 }
}
