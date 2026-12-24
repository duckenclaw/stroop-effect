// The track: dark and matte, with lane lines and cross-stripes that make speed readable.
//
// Works in block-local units. Stripes repeat every stripe_spacing from the block's center, so the
// 15 and 20 unit blocks join without a seam as long as both half-lengths are a multiple of it.
shader_type spatial;
render_mode unshaded;

uniform vec3 base_color : source_color = vec3(0.13, 0.12, 0.22);
uniform vec3 stripe_color : source_color = vec3(0.19, 0.17, 0.3);
uniform vec3 lane_color : source_color = vec3(0.42, 0.37, 0.56);
uniform vec3 edge_color : source_color = vec3(0.86, 0.68, 0.74);
uniform vec3 sheen_color : source_color = vec3(0.62, 0.41, 0.49);
uniform float sheen_strength : hint_range(0.0, 1.0) = 0.35;
uniform float stripe_spacing = 2.5;
uniform float stripe_width = 0.5;
uniform float lane_offset = 1.0;     // the gaps between lanes sit at x = +-1
uniform float lane_width = 0.05;
uniform float half_width = 3.5;
uniform float edge_width = 0.1;

varying vec2 local;

void vertex() {
	local = VERTEX.xz;
}

// Coverage of a line of `width` at distance `d` from its center. Lines thinner than a pixel fade
// out instead of shimmering.
float line(float d, float width, float pixel) {
	float w = max(width, pixel);
	return (1.0 - smoothstep(w * 0.5 - pixel * 0.5, w * 0.5 + pixel * 0.5, d)) * width / w;
}

void fragment() {
	vec2 pixel = max(fwidth(local), vec2(1e-4));

	float to_stripe = abs(fract(local.y / stripe_spacing + 0.5) - 0.5) * stripe_spacing;
	float stripe = line(to_stripe, stripe_width, pixel.y);
	// Once a pixel spans a whole period, settle on the average.
	stripe = mix(stripe, stripe_width / stripe_spacing, smoothstep(0.3, 1.0, pixel.y / stripe_spacing));

	float x = abs(local.x);
	vec3 color = mix(base_color, stripe_color, stripe);

	float grazing = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	color = mix(color, sheen_color, grazing * sheen_strength);

	color = mix(color, lane_color, line(abs(x - lane_offset), lane_width, pixel.x));
	float glow = smoothstep(half_width - 0.7, half_width, x);
	color = mix(color, edge_color, glow * glow * 0.3);
	color = mix(color, edge_color, line(half_width - x, edge_width * 2.0, pixel.x));

	ALBEDO = color;
}
