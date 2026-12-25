// The new color rolling out over the track after a color change. Lies just above the ground and is
// measured in world units, so it stays round and stops at the track's edges.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, fog_disabled;

uniform vec3 tint : source_color = vec3(1.0);
uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform vec2 origin = vec2(0.0);      // world x and z of the pickup
uniform float reach = 18.0;
uniform float half_width = 3.5;

varying vec2 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	float radius = (1.0 - pow(1.0 - progress, 2.0)) * reach;
	float behind = radius - distance(world, origin);   // positive once the front has passed
	float front = exp(-pow(behind / 0.35, 2.0));
	float wake = step(0.0, behind) * exp(-behind * 0.45) * 0.45;
	ALBEDO = tint;
	ALPHA = (front + wake) * (1.0 - progress) * step(abs(world.x), half_width);
}
