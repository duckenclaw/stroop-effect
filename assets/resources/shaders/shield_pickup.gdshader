// The comic look of a pickup with a glint of light that sweeps across it, as on polished metal.
shader_type spatial;

#include "res://assets/resources/shaders/toon_cel.gdshaderinc"

uniform vec3 glint_color : source_color = vec3(1.0, 0.95, 0.8);
uniform float glint_time = 1.6;  // seconds from one glint to the next
uniform float glint_width = 0.07;

varying vec3 place;

void vertex() {
	ball_dir = (MODELVIEW_MATRIX * vec4(VERTEX, 0.0)).xyz;
	place = VERTEX;
}

void fragment() {
	toon_fill(NORMAL, VIEW, UV, ALBEDO, EMISSION);
	float across = place.x * 0.8 + place.y;
	float glint = abs(across - mix(-0.9, 1.6, fract(TIME / glint_time)));
	// A wide band and a thin one behind it, with hard edges like the rest of the shading.
	float band = max(step(glint, glint_width), step(abs(glint - glint_width * 1.7), glint_width * 0.2));
	EMISSION += glint_color * band * 0.5;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
