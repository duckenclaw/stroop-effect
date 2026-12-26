#include "res://assets/resources/shaders/destruction/pixels.gdshaderinc"

vec3 move(vec3 spot, inout vec3 normal) {
	return spot;
}

float remains(vec3 spot) {
	return loose_at(cell_of(spot)) - progress;
}

void paint(vec3 spot, bool front, inout vec3 albedo, inout vec3 emission) {
	if (!front) {
		albedo = vec3(0.0);
		emission *= 0.6;
	}
}
