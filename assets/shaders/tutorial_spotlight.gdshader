shader_type canvas_item;

uniform vec2 rect_size = vec2(1152.0, 648.0);
uniform vec2 hole_center = vec2(576.0, 324.0);
uniform int shape : hint_enum("Circle", "Rounded Rect") = 0;
uniform float hole_radius : hint_range(0.0, 2000.0) = 120.0;
uniform vec2 hole_size = vec2(260.0, 180.0);
uniform float corner_radius : hint_range(0.0, 500.0) = 24.0;
uniform float feather : hint_range(0.0, 300.0) = 32.0;

float rounded_box_sdf(vec2 p, vec2 half_size, float r) {
	float clamped_r = min(r, min(half_size.x, half_size.y));
	vec2 q = abs(p) - half_size + vec2(clamped_r);
	return length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - clamped_r;
}

void fragment() {
	vec2 pixel_pos = UV * rect_size;
	vec2 delta = pixel_pos - hole_center;

	float dist;
	if (shape == 0) {
		dist = length(delta) - hole_radius;
	} else {
		dist = rounded_box_sdf(delta, hole_size * 0.5, corner_radius);
	}

	float alpha_mask = smoothstep(0.0, max(feather, 0.001), dist);
	COLOR.a *= alpha_mask;
}
