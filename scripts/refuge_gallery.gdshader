shader_type canvas_item;

uniform sampler2D air_noise : repeat_enable, filter_linear;
uniform int layer;
uniform int weather;
uniform float weather_strength;
uniform float weather_time;
uniform float pressure;
uniform vec4 give;
varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec2 p = UV;
	float t = weather_time;
	if (layer == 1) {
		// El vuelo termina en el dobladillo. No desplazar los pilares.
		float dist = min(abs(p.x - 0.229), abs(p.x - 0.774));
		float cloth = (1.0 - smoothstep(0.013, 0.023, dist)) * smoothstep(0.32, 0.82, p.y);
		p.x -= cloth * (0.0025 * pressure + 0.0007 * give.z * sin(2.4*t - p.y*7.0));
	} else if (layer == 2) {
		float leaf = (1.0 - smoothstep(0.13, 0.54, p.y)) * smoothstep(0.0, 0.08, p.y);
		float tip = smoothstep(0.22, 0.93, p.x);
		float cord = smoothstep(0.55, 0.82, p.y) * (1.0 - smoothstep(0.82, 0.88, p.y));
		cord *= 1.0 - smoothstep(0.04, 0.076, abs(p.x-0.18));
		p.x -= leaf * (0.005 * pressure + 0.0014 * give.x * sin(2.0*t - 14.0*p.x + 5.0*p.y));
		p.y += leaf * tip * (0.009 * pressure + 0.003 * give.y * sin(1.7*t - 5.0*p.x));
		p.x -= cord * (0.007 * pressure + 0.002 * give.z * sin(2.8*t - p.y*5.0));
	} else if (layer == 3) {
		float tail = (1.0-smoothstep(0.01, 0.135, p.x)) * smoothstep(0.4, 0.61, p.y);
		p.y += tail * (0.012 * pressure + 0.005 * give.z * sin(2.6*t + 19.0*p.x));
	}
	vec4 art = texture(TEXTURE, p);
	vec3 color = art.rgb;
	if (layer == 0) {
		// La bruma corre sólo entre las sierras, dejando quietas las torres.
		float veil = texture(air_noise, p*vec2(1.3, 5.0) - vec2(t*0.012 + pressure*0.04, 0.0)).r;
		float fog = smoothstep(0.49, 0.81, p.y) * smoothstep(0.41, 0.61, veil);
		color = mix(color, vec3(0.74,0.77,0.95), fog * (0.13+0.18*weather_strength));
		if (weather == 1 || weather == 4 || weather == 6) {
			color = mix(color, vec3(dot(color,vec3(0.3,0.59,0.11))) * vec3(0.79,0.88,1.02), 0.67*weather_strength);
		}
	} else if (weather == 1 || weather == 4 || weather == 6) {
		vec4 above = texture(TEXTURE, p-vec2(0.0, 4.0)*TEXTURE_PIXEL_SIZE);
		float edge = smoothstep(0.025, 0.14, color.g - above.g*above.a);
		float noise = texture(air_noise, p * vec2(5.0, 3.0)).r;
		float cold = smoothstep(0.45,0.53,noise + 0.24*edge) * smoothstep(0.06,0.25,color.g);
		if (weather == 1) {
			color = mix(color, color*vec3(0.72,0.81,0.91) + vec3(0.23,0.28,0.35)*edge*noise, weather_strength);
		} else {
			vec3 frost = weather == 4 ? vec3(0.92,0.95,1.0) : vec3(0.56,0.82,0.97);
			color = mix(color, frost*(color.g+0.24+0.36*edge), cold * 0.78 * weather_strength);
		}
	}
	color *= tint.rgb;
	if (layer == 3) {
		float forge = 1.0 - smoothstep(0.016,0.15,length((p-vec2(0.78,0.78))*vec2(1.5,1.0)));
		float lamp = 1.0 - smoothstep(0.01,0.09,length((p-vec2(0.195,0.6))*vec2(1.5,1.0)));
		float fire = (forge + lamp) * (0.9 + 0.06*sin(5.1*t) + 0.04*sin(8.7*t));
		color += fire * ((1.0-tint.rgb)*art.rgb + vec3(0.17,0.063,0.012));
	}
	COLOR = vec4(color, art.a*tint.a);
}
