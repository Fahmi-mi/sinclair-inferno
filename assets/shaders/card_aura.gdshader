shader_type canvas_item;

uniform vec4 core_color : source_color = vec4(1.0, 0.3, 0.1, 1.0);
uniform vec4 outer_color : source_color = vec4(1.0, 0.7, 0.1, 1.0);
uniform float speed : hint_range(0.1, 6.0) = 2.0;
uniform vec2 flow_direction = vec2(0.0, -1.0);
uniform float noise_scale : hint_range(1.0, 16.0) = 5.5;
uniform float aura_thickness : hint_range(0.05, 0.45) = 0.22;
uniform float corner_radius : hint_range(0.0, 0.3) = 0.08;
uniform float pulse_strength : hint_range(0.0, 0.5) = 0.15;
uniform float intensity : hint_range(0.5, 3.0) = 1.4;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float amp = 0.5;
	for (int i = 0; i < 4; i++) {
		v += amp * value_noise(p);
		p = p * 2.03 + vec2(13.7, 7.3);
		amp *= 0.5;
	}
	return v;
}

float rounded_box_sdf(vec2 p, vec2 half_size, float r) {
	vec2 q = abs(p) - half_size + vec2(r);
	return length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - r;
}

void fragment() {
	vec2 p = UV - vec2(0.5);

	// Matches a 124x172 card centered inside a 22px-padded rect (168x216)
	vec2 card_half = vec2(0.37, 0.40);
	float dist = rounded_box_sdf(p, card_half, corner_radius);

	vec2 noise_uv = UV * noise_scale + flow_direction * (TIME * speed);
	float n1 = fbm(noise_uv);
	float n2 = fbm(noise_uv * 1.75 - flow_direction * (TIME * speed * 0.55));
	float combined_noise = mix(n1, n2, 0.45);

	float pulse = 1.0 + sin(TIME * speed * 2.2) * pulse_strength;
	float noisy_dist = dist - (combined_noise - 0.35) * aura_thickness * 0.85;

	float outer_glow = 1.0 - smoothstep(0.0, aura_thickness * pulse, max(noisy_dist, 0.0));
	vec2 edge_fade = smoothstep(vec2(0.0), vec2(0.08), UV) * smoothstep(vec2(0.0), vec2(0.08), vec2(1.0) - UV);
	float edge_mask = edge_fade.x * edge_fade.y;

	float rim = exp(-abs(dist) * 26.0) * (0.75 + 0.45 * combined_noise);

	float alpha = clamp((outer_glow * (0.55 + 0.65 * combined_noise) + rim * 0.9) * edge_mask * intensity, 0.0, 1.0);
	vec3 col = mix(outer_color.rgb, core_color.rgb, clamp(rim + outer_glow * 0.55, 0.0, 1.0));

	COLOR = vec4(col, alpha * core_color.a);
}
