shader_type canvas_item;
#include "res://scripts/chapel_detail.gdshaderinc"

uniform sampler2D clouds : source_color, filter_linear, repeat_disable;
uniform sampler2D air_noise : filter_linear, repeat_enable;
// Desplazamiento relativo de las nubes, recorrido del viento y relámpago.
uniform vec4 sky;
varying vec4 daylight;

void vertex() {
 daylight = COLOR;
}

void fragment() {
 // Igualar los medios tonos del bosque original antes de aplicar la luz horaria.
 vec3 wood = chapel_detail(TEXTURE,UV,TEXTURE_PIXEL_SIZE,texture(TEXTURE,UV).rgb,.85)*vec3(.900,.913,.916);
 float value = dot(wood,vec3(.299,.587,.114));
 vec2 high = UV+sky.xy;
 float flow = sky.z;
 vec2 cloud_uv = vec2(.5+(high.x-.5)*.86,high.y*1.52);
 cloud_uv.x -= .025*sin(flow*.035);
 vec3 overcast = texture(clouds,cloud_uv).rgb;
 // El cielo se abre sólo entre ramas y se pierde bajo las copas.
 float gaps = smoothstep(.49,.69,value)*(1.-smoothstep(.24,.53,UV.y));
 vec3 far = mix(vec3(value),wood,.62)*vec3(.88,.87,.88);
 vec3 light = overcast*vec3(.94,.93,.89)+vec3(.035,.035,.04);
 vec3 view = mix(far,light,.76*gaps);
 // Dos bancos de bruma se desplazan sin arrastrar los troncos.
 float low = texture(air_noise,UV*vec2(1.65,5.6)-vec2(flow*.013,0.)).r;
 float wisps = texture(air_noise,UV*vec2(3.2,13.)-vec2(flow*.031,0.)).r;
 float bank = smoothstep(.20,.61,UV.y+.16*(low-.5));
 float veil = bank*(.24+.32*smoothstep(.31,.69,low*.7+wisps*.3));
 view = mix(view,vec3(.635,.63,.66),veil);
 COLOR = vec4(view,1.)*daylight;
 COLOR.rgb += vec3(.20,.26,.38)*sky.w*(.14+gaps);
}
