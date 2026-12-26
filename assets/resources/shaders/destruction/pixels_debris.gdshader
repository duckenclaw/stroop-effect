// The cubes of the Pixels effect. Every vertex knows the middle of its cube (UV and UV2.x), so one
// draw moves them all.
shader_type spatial;
render_mode world_vertex_coords;

#include "res://assets/resources/shaders/toon_cel.gdshaderinc"
#include "res://assets/resources/shaders/destruction/pixels.gdshaderinc"

uniform float blast = 1.9;  // how far cubes fly, in metres
uniform float lift = 0.9;
uniform float fall = 1.6;
uniform float ink = 0.09;  // the black edges, as a share of a cube

varying vec3 corner;  // -1 to 1 across the cube

vec3 spin(vec3 v, vec3 axis, float angle) {
	return mix(axis * dot(axis, v), v, cos(angle)) + cross(axis, v) * sin(angle);
}

void vertex() {
	vec3 middle = vec3(UV, UV2.x);
	vec3 cell = cell_of(middle);
	float start = loose_at(cell);
	float age = clamp((progress - start) / (1.0 - start), 0.0, 1.0);
	float luck = hash(cell + 3.0);

	vec3 from_middle = VERTEX - NODE_POSITION_WORLD - middle;
	corner = from_middle / (0.5 * cell_size());
	vec3 axis = normalize(vec3(hash(cell), hash(cell + 1.0), hash(cell + 2.0)) - 0.5);
	float angle = age * (3.0 + 5.0 * luck);
	from_middle = spin(from_middle, axis, angle);
	NORMAL = spin(NORMAL, axis, angle);

	vec3 away = middle - hit_point * 1.3;
	vec3 path = normalize(away + vec3(0.0, 0.3, -0.2)) * blast * (0.5 + luck) * ease_out(age);
	path.y += lift * age - fall * age * age;

	float shown = step(start, progress) * (1.0 - age * age);
	vec3 place = middle + path;
	VERTEX = NODE_POSITION_WORLD + place + from_middle * shown;
	ball_dir = mat3(VIEW_MATRIX) * from_middle;
}

void fragment() {
	toon_fill(NORMAL, VIEW, vec2(0.0), ALBEDO, EMISSION);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	// A point on a face is at the edge when a second axis is near its end too.
	vec3 near = step(vec3(1.0 - 2.0 * ink), abs(corner));
	if (near.x + near.y + near.z > 1.5) {
		ALBEDO = vec3(0.0);
		EMISSION = vec3(0.0);
	}
}
