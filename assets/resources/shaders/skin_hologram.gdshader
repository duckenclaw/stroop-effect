// Player skin: a projection made of scan lines, with a bright sweep running up it and a glowing edge.
// Only brightness changes; the hue is always base_color's. See cosmetics.gd.
shader_type spatial;
render_mode unshaded;

uniform vec4 base_color : source_color = vec4(0.18, 0.42, 0.85, 1.0);
uniform float line_count = 11.0;      // scan lines per metre
uniform float line_speed = 0.5;       // metres per second, upwards
uniform float line_darkness : hint_range(0.0, 1.0) = 0.6;
uniform float sweep_time = 2.2;       // seconds between two sweeps
uniform float sweep_width = 0.14;     // metres
uniform float rim_strength = 1.1;

varying vec3 local_position;

void vertex() {
	local_position = VERTEX;
}

void fragment() {
	// Every face gets its own brightness, or the cube would look flat without lights.
	vec3 world_normal = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	float shade = 0.75 + 0.35 * world_normal.y;

	float scan = fract(local_position.y * line_count - TIME * line_speed * line_count);
	shade *= 1.0 - line_darkness * step(0.55, scan);

	float sweep = mix(-0.8, 0.8, fract(TIME / sweep_time));
	shade += 0.8 * (1.0 - smoothstep(0.0, sweep_width, abs(local_position.y - sweep)));

	float facing = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	shade += rim_strength * smoothstep(0.45, 0.9, facing);

	ALBEDO = base_color.rgb * shade;
}
