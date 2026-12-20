shader_type canvas_item;

uniform float wind_time;
uniform float pressure;
uniform float force = 1.0;
varying vec4 tint;
varying float phase;

void vertex() {
 tint = COLOR;
 // Tree scale stays constant as the camera travels.
 phase = length(MODEL_MATRIX[0].xy)*8.0;
}

void fragment() {
 float crown = 1.0-smoothstep(0.03,0.69,UV.y);
 float gust = wind_time*0.92+phase-UV.y*1.6;
 float sway = sin(gust)+0.26*sin(gust*2.35+UV.x*17.0);
 float tips = sin(wind_time*2.5+UV.x*42.0+UV.y*8.0);
 vec2 drift = vec2((3.5*sway+0.85*tips)/2172.0,0.55*tips/724.0);
 COLOR = tint * texture(TEXTURE, UV + crown*crown*(drift*force-vec2(pressure*0.006,0.0)));
}
