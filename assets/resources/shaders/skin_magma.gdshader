// Player skin: a dark crust broken into plates, with light glowing through the cracks.
// Only brightness changes; the hue is always base_color's. See cosmetics.gd.
shader_type spatial;
render_mode unshaded;

uniform vec4 base_color : source_color = vec4(0.88, 0.2, 0.23, 1.0);
uniform float plate_count = 2.6;      // plates per metre
uniform float drift_speed = 0.35;
uniform float crack_width : hint_range(0.0, 0.5) = 0.09;
uniform float crust_brightness : hint_range(0.0, 1.0) = 0.5;
uniform float glow_strength = 1.7;
uniform float pulse_time = 1.6;       // seconds

varying vec3 local_position;

void vertex() {
	local_position = VERTEX;
}

vec3 hash(vec3 p) {
	p = vec3(dot(p, vec3(127.1, 311.7, 74.7)), dot(p, vec3(269.5, 183.3, 246.1)), dot(p, vec3(113.5, 271.9, 124.6)));
	return fract(sin(p) * 43758.5453);
}

// Distance to the nearest plate and to the one after it. Where they are equal, two plates meet.
vec2 plates(vec3 p) {
	vec3 cell = floor(p);
	vec3 inside = fract(p);
	vec2 nearest = vec2(8.0);
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			for (int z = -1; z <= 1; z++) {
				vec3 neighbor = vec3(float(x), float(y), float(z));
				vec3 center = 0.5 + 0.35 * sin(TIME * drift_speed + 6.2831 * hash(cell + neighbor));
				float d = length(neighbor + center - inside);
				if (d < nearest.x) {
					nearest = vec2(d, nearest.x);
				} else if (d < nearest.y) {
					nearest.y = d;
				}
			}
		}
	}
	return nearest;
}

void fragment() {
	vec2 d = plates(local_position * plate_count + 10.0);
	float edge = d.y - d.x;
	float crack = 1.0 - step(crack_width, edge);
	float heat = 1.0 - smoothstep(crack_width, crack_width * 4.0, edge);

	vec3 world_normal = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	float crust = crust_brightness * (0.8 + 0.4 * world_normal.y);
	float pulse = 0.85 + 0.15 * sin(TIME * 6.2831 / pulse_time);

	ALBEDO = base_color.rgb * mix(crust + 0.5 * heat * pulse, glow_strength * pulse, crack);
}
