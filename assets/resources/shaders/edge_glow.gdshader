// A glow around the edges of the screen. The middle, where obstacles appear, stays untouched.
shader_type canvas_item;
render_mode blend_add, unshaded;

uniform vec3 tint : source_color = vec3(1.0);
uniform float strength : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 p = abs(UV * 2.0 - 1.0);
	float edge = smoothstep(0.65, 1.3, length(p * p));
	COLOR = vec4(tint, edge * strength);
}
