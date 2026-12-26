// Draws a block in its usual look while an effect takes it apart. Include it after the effect, which
// provides:
//   vec3 move(vec3 spot, inout vec3 normal)    where a point of the block is by now
//   float remains(vec3 spot)                   below 0 the point is gone, small values are the edge
//   void paint(vec3 spot, bool front, inout vec3 albedo, inout vec3 emission)
//                                              colors the edge, and the inside where `front` is false
#include "res://assets/resources/shaders/toon_cel.gdshaderinc"

varying vec3 spot;

void vertex() {
	spot = VERTEX - NODE_POSITION_WORLD;
	ball_dir = mat3(VIEW_MATRIX) * spot;
	VERTEX = NODE_POSITION_WORLD + move(spot, NORMAL);
}

void fragment() {
	if (remains(spot) < 0.0) {
		discard;
	}
	vec3 albedo;
	vec3 emission;
	toon_fill(NORMAL, VIEW, UV, albedo, emission);
	paint(spot, FRONT_FACING, albedo, emission);
	ALBEDO = albedo;
	EMISSION = emission;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
