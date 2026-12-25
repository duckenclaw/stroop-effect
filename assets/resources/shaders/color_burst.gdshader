// The flash of a color change: a hot core, a shock ring and light rays on one camera-facing quad.
// Driven by `progress`, 0 at the pickup and 1 when it has faded out completely.
shader_type spatial;
render_mode unshaded, blend_add, depth_test_disabled, depth_draw_never, cull_disabled, fog_disabled;

uniform vec3 tint : source_color = vec3(1.0);
uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform float ray_count = 7.0;

void vertex() {
	float size = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * size, INV_VIEW_MATRIX[1] * size,
			INV_VIEW_MATRIX[2] * size, MODEL_MATRIX[3]);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float angle = atan(p.y, p.x);
	float grow = 1.0 - pow(1.0 - progress, 3.0);   // fast at first, then settles
	float fade = (1.0 - progress) * (1.0 - progress);

	float core = exp(-r * r * mix(22.0, 7.0, grow)) * fade;
	float ring = exp(-pow((r - grow * 0.8) / mix(0.04, 0.09, grow), 2.0)) * fade;
	float beams = pow(abs(cos(angle * ray_count * 0.5 + progress)), 24.0)
			+ 0.5 * pow(abs(cos(angle * ray_count - progress * 2.0)), 24.0);
	float rays = beams * smoothstep(grow * 0.95, 0.0, r) * fade;

	float glow = (core * 0.9 + ring * 0.9 + rays * 0.7) * smoothstep(1.0, 0.8, r);
	ALBEDO = mix(tint, vec3(1.0), clamp(core * core + ring * 0.25, 0.0, 1.0));
	ALPHA = clamp(glow, 0.0, 1.0);
}
