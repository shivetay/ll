shader_type canvas_item;

uniform int weather = 0;

void fragment() {
	vec2 uv = (floor(UV * vec2(640., 360.)) + 0.5) / vec2(640., 360.);
	vec3 room = texture(TEXTURE, uv).rgb;
	float light = smoothstep(0.39, 0.72, uv.x);
	if (weather == 1) {
		room *= mix(vec3(0.28, 0.48, 0.79), vec3(0.91, 0.77, 0.64), light);
	} else if (weather == 2) {
		room = mix(room, vec3(dot(room, vec3(0.3, 0.6, 0.1))), 0.5 * (1.0-light));
		room *= mix(vec3(0.55, 0.79, 0.86), vec3(0.94), light);
		vec2 pane = uv * vec2(1672., 941.);
		if (pane.x > 461. && pane.x < 687. && pane.y > 240. && pane.y < 470.
				&& mod(pane.x - 461., 59.) < 47.) {
			float stripe = floor((pane.x + pane.y * 0.22) / 4.);
			float seed = fract(sin(stripe * 17.) * 237.);
			float drop = mod(pane.y - TIME * (260. + seed * 120.) + seed * 315., 119.);
			room += vec3(0.21) * (1. - smoothstep(0., 23., drop));
		}
	}
	room *= 1. - 0.86 * smoothstep(0.74, 1., uv.y);
	COLOR = vec4(room, 1.);
}
