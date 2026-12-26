// The black outline of a block while an effect takes it apart. See block.gdshaderinc.
uniform vec4 outline_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float outline_thickness : hint_range(0.0, 0.1) = 0.03;

varying vec3 spot;

void vertex() {
	spot = VERTEX - NODE_POSITION_WORLD;
	vec3 normal = NORMAL;
	VERTEX = NODE_POSITION_WORLD + move(spot, normal) + normal * outline_thickness;
}

void fragment() {
	if (remains(spot) < 0.0) {
		discard;
	}
	ALBEDO = vec3(0.0);
	EMISSION = outline_color.rgb;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
