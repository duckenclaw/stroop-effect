// Slice: one slanted cut through the hit, then the halves tip apart and shrink away. The block is
// drawn twice, once for each `side`.
#include "res://assets/resources/shaders/destruction/destruction.gdshaderinc"

uniform float gap = 1.0;  // how far each half moves, in metres
uniform float tip = 0.55;  // how far each half turns, in radians
uniform float slant = 0.42;
uniform float edge_width = 0.05;

vec3 cut_normal() {
	return normalize(vec3(1.0, slant, 0.0));
}

// The cut goes through the hit, but never so close to an end that one half is only a sliver.
vec3 cut_point() {
	float end = max(half_size.x - 0.5, 0.0);
	return vec3(clamp(hit_point.x, -end, end), 0.0, 0.0);
}

vec3 move(vec3 spot, inout vec3 normal) {
	float apart = ease_out(progress);
	// The middle of this half.
	vec3 pivot = vec3(0.5 * (cut_point().x + side * half_size.x), 0.0, 0.0);
	// Long halves turn less, and rise so that no corner dips into the track.
	float angle = -side * tip * apart / max(half_size.x, 1.0);
	mat2 turn = mat2(vec2(cos(angle), sin(angle)), vec2(-sin(angle), cos(angle)));
	vec3 arm = spot - pivot;
	arm.xy = turn * arm.xy;
	normal.xy = turn * normal.xy;
	arm *= 1.0 - smoothstep(0.55, 1.0, progress);
	return pivot + arm + vec3(side * gap, (0.15 + 0.15 * side) * gap, 0.0) * apart
			+ vec3(0.0, abs(sin(angle)) * half_size.x * 0.6, 0.0);
}

float remains(vec3 spot) {
	return side * dot(spot - cut_point(), cut_normal());
}

void paint(vec3 spot, bool front, inout vec3 albedo, inout vec3 emission) {
	if (!front) {
		// Seen through the cut, the far walls in one flat color pass for a solid cut face.
		albedo = vec3(0.0);
		emission = vec3(1.0, 0.98, 0.9);
	} else if (remains(spot) < edge_width) {
		albedo = vec3(0.0);
		emission = vec3(1.6);
	}
}
