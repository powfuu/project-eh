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
 float rim = fitted ? 105. : 107. + .00155 * pow(abs(body.x-453.),2.);
 // Keep the jaw and loose locks in front. Blend only the throat into the collar.
 // Classify before dye. Platinum locks and very dark complexions must
 // follow exactly the same silhouette as the natural colours.
 vec2 local = (p-anchor)/1.4;
 vec4 src = textureLod(undyed,(profile_eye+local)/vec2(1086.,1448.),0.);
 float lock = src.a*(1.-smoothstep(.036,.105,src.r-src.g));
 // A warm outline at the bottom of the neck belongs behind the collar.
 float warm = smoothstep(.05,.14,COLOR.r-COLOR.g)*smoothstep(.43,.69,COLOR.r);
 lock *= 1.-warm*smoothstep(104.,120.,local.y);
 float jaw = smoothstep(489.,511.,body.x)*(1.-smoothstep(102.,114.,local.y));
 float throat = smoothstep(rim-5.,rim+1.,body.y)*(1.-jaw);
 COLOR.a *= 1.-throat*(1.-lock);
}
