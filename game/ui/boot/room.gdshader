shader_type canvas_item;

uniform vec2 extent = vec2(1.0);
uniform int weather = 0;

void fragment() {
	vec2 scene = (UV - 0.5) * extent + 0.5;
	vec2 uv = (floor(scene * vec2(640., 360.)) + 0.5) / vec2(640., 360.);
	// Poza kadrem 16:9 kontynuuj fakturę krawędzi w cieniu.
	vec2 outside = max(abs(uv - 0.5) - 0.5, vec2(0.0));
	vec2 sample_uv = clamp(uv, 0.0, 1.0) - sign(uv - 0.5) * min(outside * 0.55, vec2(0.14));
	vec3 room = texture(TEXTURE, sample_uv).rgb;
	room *= 1.0 - 0.75 * smoothstep(0.0, 0.16, length(outside));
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
	room *= 1. - 0.86 * smoothstep(0.74, 1., UV.y);
	COLOR = vec4(room, 1.);
}
