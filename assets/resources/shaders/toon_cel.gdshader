// Anime-style cel shader: hard light bands, halftone dots at the shadow edge,
// stepped specular and a fresnel rim. Port of the NG_ToonCel node group from Blender.
//
// One shader, any color: set base_color per material (or per color in ColorUtil).
// Pair it with outline.gdshader for ink lines (outline material -> next_pass -> this).
shader_type spatial;

#include "res://assets/resources/shaders/toon_cel.gdshaderinc"

void vertex() {
	ball_dir = (MODELVIEW_MATRIX * vec4(VERTEX, 0.0)).xyz;
}

void fragment() {
	toon_fill(NORMAL, VIEW, UV, ALBEDO, EMISSION);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
