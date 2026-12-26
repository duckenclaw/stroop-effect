// Burn: a ragged hole eats through the block from the hit, charring what it is about to reach.
#include "res://assets/resources/shaders/destruction/destruction.gdshaderinc"

uniform float ember_width = 0.1;
uniform float char_width = 0.3;
uniform float raggedness = 0.12;
uniform vec3 ember_color : source_color = vec3(0.2, 0.5, 1.0);

vec3 move(vec3 spot, inout vec3 normal) {
	return spot;
}

float remains(vec3 spot) {
	float hole = ease_out(progress) * (reach + raggedness * 2.0) - raggedness;
	return distance(spot, hit_point) - hole + noise(spot * 6.0) * raggedness;
}

vec3 neon(float strength) {
	float glow = strength * strength;
	float core = glow * glow;
	return pow(ember_color, vec3(4.0)) * glow + ember_color * core + vec3(core * core);
}

void paint(vec3 spot, bool front, inout vec3 albedo, inout vec3 emission) {
	float left = remains(spot);
	float burnt = 1.0 - smoothstep(ember_width, ember_width + char_width, left);
	albedo *= 1.0 - burnt;
	emission *= 1.0 - burnt;
	emission += neon(clamp(1.0 - left / ember_width, 0.0, 1.0)) * 2.0;
	if (!front) {
		albedo = vec3(0.0);
		emission = neon(0.86) * 1.5;
	}
}
