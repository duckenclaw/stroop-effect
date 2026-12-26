// Pixels: the block comes apart into cubes, starting at the hit. A piece of the block disappears at
// the moment its cube in pixels_debris.gdshader takes over.
#include "res://assets/resources/shaders/destruction/destruction.gdshaderinc"

// The same as PIXEL_SIZE in destruction.gd, which builds the cubes.
const float PIXEL_SIZE = 0.27;

vec3 cell_size() {
	return 2.0 * half_size / max(round(2.0 * half_size / PIXEL_SIZE), vec3(1.0));
}

vec3 cell_of(vec3 spot) {
	return floor((spot + half_size * 0.9999) / cell_size());
}

// The progress at which a cube breaks loose.
float loose_at(vec3 cell) {
	vec3 middle = (cell + 0.5) * cell_size() - half_size;
	return 0.4 * clamp(distance(middle, hit_point) / reach, 0.0, 1.0) + 0.12 * hash(cell + 7.0);
}
